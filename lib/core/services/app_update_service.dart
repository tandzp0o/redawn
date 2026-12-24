import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum AppUpdateStage {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  readyToInstall,
  installing,
  needsPermission,
  error,
}

class ReleaseAssetInfo {
  const ReleaseAssetInfo({
    required this.name,
    required this.downloadUrl,
    required this.sizeBytes,
  });

  final String name;
  final String downloadUrl;
  final int sizeBytes;
}

class AppReleaseInfo {
  const AppReleaseInfo({
    required this.tagName,
    required this.version,
    required this.isPrerelease,
    required this.title,
    required this.notes,
    required this.htmlUrl,
    required this.publishedAt,
    required this.asset,
  });

  final String tagName;
  final String version;
  final bool isPrerelease;
  final String title;
  final String notes;
  final String htmlUrl;
  final DateTime? publishedAt;
  final ReleaseAssetInfo asset;

  double get assetSizeMb => asset.sizeBytes / (1024 * 1024);
}

class AppUpdateStatus {
  const AppUpdateStatus({
    this.stage = AppUpdateStage.idle,
    this.release,
    this.progress = 0.0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.downloadedFilePath,
    this.message,
    this.dismissedInBanner = false,
  });

  final AppUpdateStage stage;
  final AppReleaseInfo? release;
  final double progress;
  final int downloadedBytes;
  final int totalBytes;
  final String? downloadedFilePath;
  final String? message;
  final bool dismissedInBanner;

  bool get isBusy =>
      stage == AppUpdateStage.checking ||
      stage == AppUpdateStage.downloading ||
      stage == AppUpdateStage.installing;

  AppUpdateStatus copyWith({
    AppUpdateStage? stage,
    AppReleaseInfo? release,
    bool clearRelease = false,
    double? progress,
    int? downloadedBytes,
    int? totalBytes,
    String? downloadedFilePath,
    String? message,
    bool clearMessage = false,
    bool? dismissedInBanner,
  }) {
    return AppUpdateStatus(
      stage: stage ?? this.stage,
      release: clearRelease ? null : (release ?? this.release),
      progress: progress ?? this.progress,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedFilePath: downloadedFilePath ?? this.downloadedFilePath,
      message: clearMessage ? null : (message ?? this.message),
      dismissedInBanner: dismissedInBanner ?? this.dismissedInBanner,
    );
  }
}

/// Cross-platform OTA self-updater powered by public GitHub Releases
/// (`tandzp0o/redawn`) — zero telemetry, zero external backend, supports:
/// - **Android:** automatic ABI detection (`arm64-v8a` / `armeabi-v7a` / `x86_64`),
///   streamed `.apk` download, and native Package Installer launch via FileProvider.
/// - **Windows:** streamed `-windows-x64.zip` download, `ZipDecoder` extraction,
///   atomic self-replacement of the install folder, and automatic relaunch!
class AppUpdateService {
  AppUpdateService({http.Client? client}) : clientOverride = client;

  /// Must stay strictly aligned with `pubspec.yaml` (`version: 0.9.5+17`).
  /// Enforced by unit test `app_update_service_test.dart`.
  static const String currentVersion = '0.9.5';
  static const int currentBuildNumber = 17;
  static const bool currentIsPrerelease = true;
  static const String currentTagLabel = 'v$currentVersion-beta';
  static const String githubRepo = 'tandzp0o/redawn';
  static const String releasesApiUrl =
      'https://api.github.com/repos/$githubRepo/releases?per_page=12';

  static const MethodChannel _androidUpdaterChannel =
      MethodChannel('com.redawn.app/updater');

  final http.Client? clientOverride;
  http.Client? _activeDownloadClient;
  bool _cancelRequested = false;

  final ValueNotifier<AppUpdateStatus> statusNotifier =
      ValueNotifier<AppUpdateStatus>(const AppUpdateStatus());

  AppUpdateStatus get status => statusNotifier.value;

  static bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isWindows);

  void dismissBanner() {
    statusNotifier.value = status.copyWith(dismissedInBanner: true);
  }

  /// Parses `v0.8.1-beta`, `0.9.0`, `v1.2.3+45` cleanly into comparable fields.
  static ({int major, int minor, int patch, bool isPrerelease, String suffix})
      parseSemVer(String rawTag) {
    var cleaned = rawTag.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    final plusIdx = cleaned.indexOf('+');
    if (plusIdx >= 0) cleaned = cleaned.substring(0, plusIdx);

    var isPre = false;
    var suffix = '';
    final dashIdx = cleaned.indexOf('-');
    if (dashIdx >= 0) {
      isPre = true;
      suffix = cleaned.substring(dashIdx + 1).toLowerCase();
      cleaned = cleaned.substring(0, dashIdx);
    }

    final parts = cleaned.split('.');
    int partAt(int i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0;
    return (
      major: partAt(0),
      minor: partAt(1),
      patch: partAt(2),
      isPrerelease: isPre,
      suffix: suffix,
    );
  }

  /// Returns `true` iff [remoteTag] is strictly newer than [localVersion].
  static bool isNewerVersion(
    String remoteTag, {
    String localVersion = currentVersion,
    bool localIsPrerelease = currentIsPrerelease,
  }) {
    final r = parseSemVer(remoteTag);
    final l = parseSemVer(
      localIsPrerelease && !localVersion.contains('-')
          ? '$localVersion-beta'
          : localVersion,
    );

    if (r.major != l.major) return r.major > l.major;
    if (r.minor != l.minor) return r.minor > l.minor;
    if (r.patch != l.patch) return r.patch > l.patch;

    // Same X.Y.Z: stable release (non-prerelease) is newer than beta/alpha.
    if (l.isPrerelease && !r.isPrerelease) return true;
    if (!l.isPrerelease && r.isPrerelease) return false;
    if (l.isPrerelease && r.isPrerelease) {
      return r.suffix.compareTo(l.suffix) > 0;
    }
    return false;
  }

  /// Selects the right binary asset from a GitHub Release for Android or Windows.
  static ReleaseAssetInfo? selectBestAssetForPlatform(
    List<ReleaseAssetInfo> assets, {
    required String platform, // 'android' | 'windows'
    List<String> androidSupportedAbis = const ['arm64-v8a', 'armeabi-v7a'],
  }) {
    if (assets.isEmpty) return null;

    if (platform == 'windows') {
      for (final a in assets) {
        final lower = a.name.toLowerCase();
        if (lower.endsWith('-windows-x64.zip') ||
            (lower.contains('windows') && lower.endsWith('.zip'))) {
          return a;
        }
      }
      return null;
    }

    if (platform == 'android') {
      // Match device primary ABI first (`app-arm64-v8a-release.apk`, etc.)
      for (final abi in androidSupportedAbis) {
        final target = abi.toLowerCase();
        for (final a in assets) {
          final lower = a.name.toLowerCase();
          if (lower.endsWith('.apk') && lower.contains(target)) {
            return a;
          }
        }
      }
      // Fallback: universal release APK or first APK.
      for (final a in assets) {
        final lower = a.name.toLowerCase();
        if (lower == 'app-release.apk' || lower.endsWith('.apk')) {
          return a;
        }
      }
    }
    return null;
  }

  /// Parses GitHub `/releases` JSON array and returns the highest-version
  /// non-draft release containing an asset for [platform].
  static AppReleaseInfo? parseLatestReleaseForPlatform(
    List<dynamic> rawReleases, {
    required String platform,
    List<String> androidSupportedAbis = const ['arm64-v8a', 'armeabi-v7a'],
  }) {
    AppReleaseInfo? best;
    for (final item in rawReleases) {
      if (item is! Map) continue;
      if (item['draft'] == true) continue;
      final tag = item['tag_name']?.toString().trim() ?? '';
      if (tag.isEmpty) continue;

      final rawAssets = (item['assets'] as List<dynamic>?) ?? const [];
      final parsedAssets = <ReleaseAssetInfo>[];
      for (final ra in rawAssets) {
        if (ra is! Map) continue;
        final name = ra['name']?.toString() ?? '';
        final url = ra['browser_download_url']?.toString() ?? '';
        final size = (ra['size'] as num?)?.toInt() ?? 0;
        if (name.isNotEmpty && url.isNotEmpty) {
          parsedAssets.add(
            ReleaseAssetInfo(name: name, downloadUrl: url, sizeBytes: size),
          );
        }
      }

      final chosen = selectBestAssetForPlatform(
        parsedAssets,
        platform: platform,
        androidSupportedAbis: androidSupportedAbis,
      );
      if (chosen == null) continue;

      final parsedVer = parseSemVer(tag);
      final candidate = AppReleaseInfo(
        tagName: tag,
        version: '${parsedVer.major}.${parsedVer.minor}.${parsedVer.patch}',
        isPrerelease: (item['prerelease'] == true) || parsedVer.isPrerelease,
        title: (item['name']?.toString().trim().isNotEmpty == true)
            ? item['name'].toString().trim()
            : 'ReDawn $tag',
        notes: item['body']?.toString().trim() ?? '',
        htmlUrl: item['html_url']?.toString() ??
            'https://github.com/$githubRepo/releases/tag/$tag',
        publishedAt: DateTime.tryParse(item['published_at']?.toString() ?? ''),
        asset: chosen,
      );

      if (best == null ||
          isNewerVersion(
            candidate.tagName,
            localVersion: best.tagName,
            localIsPrerelease: best.isPrerelease,
          )) {
        best = candidate;
      }
    }
    return best;
  }

  Future<List<String>> _getAndroidSupportedAbis() async {
    if (kIsWeb || !Platform.isAndroid) return const ['arm64-v8a'];
    try {
      final res =
          await _androidUpdaterChannel.invokeMethod<List<dynamic>>('getSupportedAbis');
      if (res != null && res.isNotEmpty) {
        return res.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return const ['arm64-v8a', 'armeabi-v7a'];
  }

  /// Checks GitHub Releases for a newer version. When [silent] is `true`,
  /// network errors or up-to-date states stay quiet without popping errors.
  Future<AppReleaseInfo?> checkForUpdates({bool silent = false}) async {
    if (!isSupportedPlatform) {
      if (!silent) {
        statusNotifier.value = const AppUpdateStatus(
          stage: AppUpdateStage.upToDate,
          message: 'Nền tảng hiện tại chưa hỗ trợ tự cập nhật trực tiếp.',
        );
      }
      return null;
    }

    if (status.stage == AppUpdateStage.downloading ||
        status.stage == AppUpdateStage.installing) {
      return status.release;
    }

    if (!silent) {
      statusNotifier.value = status.copyWith(
        stage: AppUpdateStage.checking,
        clearMessage: true,
      );
    }

    final httpClient = clientOverride ?? http.Client();
    final ownsClient = clientOverride == null;
    try {
      final resp = await httpClient
          .get(
            Uri.parse(releasesApiUrl),
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'ReDawn-Updater/$currentVersion',
            },
          )
          .timeout(const Duration(seconds: 12));

      if (resp.statusCode != 200) {
        if (!silent) {
          statusNotifier.value = AppUpdateStatus(
            stage: AppUpdateStage.error,
            message:
                'Không kiểm tra được bản cập nhật (HTTP ${resp.statusCode}). Hãy kiểm tra kết nối mạng.',
          );
        }
        return null;
      }

      final decoded = jsonDecode(resp.body);
      if (decoded is! List) {
        if (!silent) {
          statusNotifier.value = const AppUpdateStatus(
            stage: AppUpdateStage.error,
            message: 'Phản hồi danh sách bản phát hành không hợp lệ.',
          );
        }
        return null;
      }

      final platformKey = Platform.isWindows ? 'windows' : 'android';
      final abis = Platform.isAndroid
          ? await _getAndroidSupportedAbis()
          : const <String>[];

      final latest = parseLatestReleaseForPlatform(
        decoded,
        platform: platformKey,
        androidSupportedAbis: abis,
      );

      if (latest != null && isNewerVersion(latest.tagName)) {
        statusNotifier.value = AppUpdateStatus(
          stage: AppUpdateStage.available,
          release: latest,
          dismissedInBanner: false,
          message:
              'Có bản mới ${latest.tagName} (${latest.assetSizeMb.toStringAsFixed(1)} MB) sẵn sàng tải về!',
        );
        return latest;
      }

      statusNotifier.value = AppUpdateStatus(
        stage: AppUpdateStage.upToDate,
        release: latest,
        message: 'Bạn đang dùng phiên bản mới nhất ($currentTagLabel).',
      );
      return null;
    } catch (e) {
      if (!silent) {
        statusNotifier.value = AppUpdateStatus(
          stage: AppUpdateStage.error,
          message: 'Không thể kết nối máy chủ cập nhật (đang offline hoặc mất mạng).',
        );
      }
      return null;
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  void cancelDownload() {
    _cancelRequested = true;
    _activeDownloadClient?.close();
    _activeDownloadClient = null;
  }

  /// Downloads the update package for the current platform and immediately
  /// starts the native install / self-update flow.
  Future<bool> downloadAndInstallUpdate([AppReleaseInfo? targetRelease]) async {
    final release = targetRelease ?? status.release;
    if (release == null || !isSupportedPlatform) return false;

    _cancelRequested = false;
    final asset = release.asset;

    try {
      final updateDir = await _resolveUpdateDirectory();
      if (!await updateDir.exists()) {
        await updateDir.create(recursive: true);
      }
      final destFile = File(p.join(updateDir.path, asset.name));
      final tmpFile = File('${destFile.path}.part');

      // Reuse already-downloaded intact package if user is retrying install
      // after granting Android "Install Unknown Apps" permission!
      final alreadyDownloaded = await destFile.exists() &&
          (asset.sizeBytes <= 0 ||
              await destFile.length() == asset.sizeBytes);

      if (!alreadyDownloaded) {
        if (await tmpFile.exists()) await tmpFile.delete();
        statusNotifier.value = AppUpdateStatus(
          stage: AppUpdateStage.downloading,
          release: release,
          progress: 0.0,
          downloadedBytes: 0,
          totalBytes: asset.sizeBytes,
          message: 'Đang tải ${asset.name}...',
        );

        final client = http.Client();
        _activeDownloadClient = client;
        try {
          final request = http.Request('GET', Uri.parse(asset.downloadUrl))
            ..headers['User-Agent'] = 'ReDawn-Updater/$currentVersion';
          final streamed =
              await client.send(request).timeout(const Duration(seconds: 25));
          if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
            throw Exception('HTTP ${streamed.statusCode}');
          }

          final total = streamed.contentLength ?? asset.sizeBytes;
          final sink = tmpFile.openWrite();
          var received = 0;
          var lastEmit = DateTime.fromMillisecondsSinceEpoch(0);

          try {
            await for (final chunk in streamed.stream) {
              if (_cancelRequested) {
                throw const _DownloadCancelledException();
              }
              sink.add(chunk);
              received += chunk.length;
              final now = DateTime.now();
              if (now.difference(lastEmit).inMilliseconds >= 120) {
                lastEmit = now;
                final frac = total > 0 ? (received / total).clamp(0.0, 0.99) : 0.0;
                statusNotifier.value = AppUpdateStatus(
                  stage: AppUpdateStage.downloading,
                  release: release,
                  progress: frac,
                  downloadedBytes: received,
                  totalBytes: total,
                  message:
                      'Đang tải ${(received / (1024 * 1024)).toStringAsFixed(1)} / ${(total / (1024 * 1024)).toStringAsFixed(1)} MB...',
                );
              }
            }
            await sink.flush();
          } finally {
            await sink.close();
          }

          if (received < 512 * 1024) {
            throw Exception('Tệp tải về bị thiếu dung lượng ($received bytes)');
          }
          if (await destFile.exists()) await destFile.delete();
          await tmpFile.rename(destFile.path);
        } finally {
          client.close();
          if (identical(_activeDownloadClient, client)) {
            _activeDownloadClient = null;
          }
        }
      }

      statusNotifier.value = AppUpdateStatus(
        stage: AppUpdateStage.readyToInstall,
        release: release,
        progress: 1.0,
        downloadedFilePath: destFile.path,
        message: 'Đã tải xong! Đang chuẩn bị cài đặt ${release.tagName}...',
      );

      return await installDownloadedFile(destFile.path, release);
    } on _DownloadCancelledException {
      statusNotifier.value = AppUpdateStatus(
        stage: AppUpdateStage.available,
        release: release,
        message: 'Đã hủy tải bản cập nhật.',
      );
      return false;
    } catch (e) {
      statusNotifier.value = AppUpdateStatus(
        stage: AppUpdateStage.error,
        release: release,
        message: 'Tải hoặc cài đặt bản cập nhật thất bại: $e',
      );
      return false;
    }
  }

  Future<bool> installDownloadedFile(
    String filePath,
    AppReleaseInfo release,
  ) async {
    statusNotifier.value = status.copyWith(
      stage: AppUpdateStage.installing,
      downloadedFilePath: filePath,
      message: Platform.isWindows
          ? 'Đang giải nén & cập nhật ReDawn Desktop (ứng dụng sẽ tự khởi động lại)...'
          : 'Đang mở trình cài đặt Android cho ${release.tagName}...',
    );

    if (Platform.isAndroid) {
      final res = await _androidUpdaterChannel.invokeMethod<String>(
        'installApk',
        {'path': filePath},
      );
      if (res == 'needs_permission') {
        statusNotifier.value = AppUpdateStatus(
          stage: AppUpdateStage.needsPermission,
          release: release,
          downloadedFilePath: filePath,
          progress: 1.0,
          message:
              'Hãy bật "Cho phép cài đặt từ nguồn này" cho ReDawn trong Cài đặt Android vừa mở, sau đó quay lại bấm "Cài đặt ngay".',
        );
        return false;
      }
      statusNotifier.value = AppUpdateStatus(
        stage: AppUpdateStage.readyToInstall,
        release: release,
        downloadedFilePath: filePath,
        progress: 1.0,
        message: 'Đã mở bộ cài đặt Android. Xác nhận "Cập nhật" để hoàn tất!',
      );
      return true;
    }

    if (Platform.isWindows) {
      return _applyWindowsSelfUpdate(filePath, release);
    }
    return false;
  }

  Future<Directory> _resolveUpdateDirectory() async {
    if (Platform.isAndroid) {
      final cacheDir = await getTemporaryDirectory();
      return Directory(p.join(cacheDir.path, 'redawn_updates'));
    }
    final tempDir = await getTemporaryDirectory();
    return Directory(p.join(tempDir.path, 'ReDawnUpdate'));
  }

  /// Extracts the downloaded Windows portable `.zip` and spawns a detached
  /// PowerShell helper that waits for this process to exit, atomically swaps
  /// the binaries in the current app folder, and relaunches `redawn.exe`.
  Future<bool> _applyWindowsSelfUpdate(
    String zipFilePath,
    AppReleaseInfo release,
  ) async {
    final updateRoot = Directory(p.dirname(zipFilePath));
    final extractDir = Directory(p.join(updateRoot.path, 'extracted'));
    if (await extractDir.exists()) {
      await extractDir.delete(recursive: true);
    }
    await extractDir.create(recursive: true);

    // Extract zip in background isolate so UI stays smooth.
    await compute(_extractZipIsolate, (zipFilePath, extractDir.path));

    // Locate the folder inside extracted/ that actually contains redawn.exe.
    final payloadDir = await _locateWindowsPayloadDir(extractDir);
    if (payloadDir == null) {
      throw Exception('Không tìm thấy redawn.exe bên trong gói cập nhật .zip');
    }

    final currentExePath = Platform.resolvedExecutable;
    final installDir = p.dirname(currentExePath);
    final currentPid = pid;

    final scriptFile = File(p.join(updateRoot.path, 'apply_update.ps1'));
    final psScript = '''
\$ErrorActionPreference = 'SilentlyContinue'
\$targetPid = $currentPid
\$sourceDir = '${payloadDir.path.replaceAll("'", "''")}'
\$installDir = '${installDir.replaceAll("'", "''")}'
\$exePath = '${currentExePath.replaceAll("'", "''")}'
\$cleanupRoot = '${updateRoot.path.replaceAll("'", "''")}'

for (\$i = 0; \$i -lt 40; \$i++) {
  if (-not (Get-Process -Id \$targetPid -ErrorAction SilentlyContinue)) { break }
  Start-Sleep -Milliseconds 300
}
Start-Sleep -Milliseconds 400

Copy-Item -Path (Join-Path \$sourceDir '*') -Destination \$installDir -Recurse -Force
Start-Process -FilePath \$exePath -WorkingDirectory \$installDir
Start-Sleep -Seconds 2
Remove-Item -Path \$cleanupRoot -Recurse -Force -ErrorAction SilentlyContinue
''';
    await scriptFile.writeAsString(psScript, encoding: utf8);

    await Process.start(
      'powershell.exe',
      [
        '-NoProfile',
        '-ExecutionPolicy',
        'Bypass',
        '-WindowStyle',
        'Hidden',
        '-File',
        scriptFile.path,
      ],
      mode: ProcessStartMode.detached,
    );

    // Exit cleanly so the detached script can overwrite DLLs and relaunch.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    exit(0);
  }

  static Future<Directory?> _locateWindowsPayloadDir(Directory root) async {
    final direct = File(p.join(root.path, 'redawn.exe'));
    if (await direct.exists()) return root;
    await for (final entity in root.list()) {
      if (entity is Directory) {
        final nested = File(p.join(entity.path, 'redawn.exe'));
        if (await nested.exists()) return entity;
      }
    }
    return null;
  }

  static void _extractZipIsolate((String, String) args) {
    final (zipPath, outDir) = args;
    final bytes = File(zipPath).readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(bytes);
    for (final file in archive) {
      final outPath = p.join(outDir, file.name);
      if (file.isFile) {
        final f = File(outPath);
        f.parent.createSync(recursive: true);
        f.writeAsBytesSync(file.content as List<int>);
      } else {
        Directory(outPath).createSync(recursive: true);
      }
    }
  }

  void dispose() {
    cancelDownload();
    statusNotifier.dispose();
  }
}

class _DownloadCancelledException implements Exception {
  const _DownloadCancelledException();
}
