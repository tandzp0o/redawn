import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/services/app_update_service.dart';

void main() {
  group('AppUpdateService', () {
    test('AppUpdateService version stays strictly synchronized with pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final match = RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)', multiLine: true)
          .firstMatch(pubspec);
      expect(match, isNotNull);
      expect(AppUpdateService.currentVersion, match!.group(1));
      expect(AppUpdateService.currentBuildNumber, int.parse(match.group(2)!));
    });

    test('SemVer comparison accurately detects newer beta and stable versions', () {
      expect(
        AppUpdateService.isNewerVersion(
          'v0.8.2-beta',
          localVersion: '0.8.1',
          localIsPrerelease: true,
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isNewerVersion(
          'v0.8.1',
          localVersion: '0.8.1',
          localIsPrerelease: true,
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isNewerVersion(
          'v1.0.0',
          localVersion: '0.8.1',
          localIsPrerelease: true,
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isNewerVersion(
          'v0.8.1-beta',
          localVersion: '0.8.1',
          localIsPrerelease: true,
        ),
        isFalse,
      );
      expect(
        AppUpdateService.isNewerVersion(
          'v0.8.0-beta',
          localVersion: '0.8.1',
          localIsPrerelease: true,
        ),
        isFalse,
      );
      expect(
        AppUpdateService.isNewerVersion(
          'v0.8.1-beta',
          localVersion: '0.8.1',
          localIsPrerelease: false,
        ),
        isFalse,
      );
    });

    test('selectBestAssetForPlatform matches Android ABIs and Windows x64 zip', () {
      const assets = [
        ReleaseAssetInfo(
          name: 'app-arm64-v8a-release.apk',
          downloadUrl: 'https://example.com/arm64.apk',
          sizeBytes: 76000000,
        ),
        ReleaseAssetInfo(
          name: 'app-armeabi-v7a-release.apk',
          downloadUrl: 'https://example.com/v7a.apk',
          sizeBytes: 65000000,
        ),
        ReleaseAssetInfo(
          name: 'ReDawn-v0.8.2-beta-windows-x64.zip',
          downloadUrl: 'https://example.com/win.zip',
          sizeBytes: 52000000,
        ),
      ];

      final arm64 = AppUpdateService.selectBestAssetForPlatform(
        assets,
        platform: 'android',
        androidSupportedAbis: const ['arm64-v8a', 'armeabi-v7a'],
      );
      expect(arm64?.name, 'app-arm64-v8a-release.apk');

      final v7a = AppUpdateService.selectBestAssetForPlatform(
        assets,
        platform: 'android',
        androidSupportedAbis: const ['armeabi-v7a'],
      );
      expect(v7a?.name, 'app-armeabi-v7a-release.apk');

      final win = AppUpdateService.selectBestAssetForPlatform(
        assets,
        platform: 'windows',
      );
      expect(win?.name, 'ReDawn-v0.8.2-beta-windows-x64.zip');
    });

    test('parseLatestReleaseForPlatform ignores drafts and chooses highest valid release', () {
      final rawReleases = [
        {
          'tag_name': 'v0.9.9-beta',
          'draft': true,
          'prerelease': true,
          'name': 'Draft should be ignored',
          'body': '',
          'assets': [
            {
              'name': 'ReDawn-v0.9.9-beta-windows-x64.zip',
              'browser_download_url': 'https://example.com/draft.zip',
              'size': 50000000,
            }
          ],
        },
        {
          'tag_name': 'v0.8.0-beta',
          'draft': false,
          'prerelease': true,
          'name': 'Older release',
          'body': 'Old notes',
          'assets': [
            {
              'name': 'ReDawn-v0.8.0-beta-windows-x64.zip',
              'browser_download_url': 'https://example.com/080.zip',
              'size': 51000000,
            }
          ],
        },
        {
          'tag_name': 'v0.8.2-beta',
          'draft': false,
          'prerelease': true,
          'name': 'ReDawn v0.8.2-beta',
          'body': 'New cool stuff',
          'assets': [
            {
              'name': 'ReDawn-v0.8.2-beta-windows-x64.zip',
              'browser_download_url': 'https://example.com/082.zip',
              'size': 52000000,
            },
            {
              'name': 'app-arm64-v8a-release.apk',
              'browser_download_url': 'https://example.com/082.apk',
              'size': 76000000,
            },
          ],
        },
      ];

      final latestWin = AppUpdateService.parseLatestReleaseForPlatform(
        rawReleases,
        platform: 'windows',
      );
      expect(latestWin?.tagName, 'v0.8.2-beta');
      expect(latestWin?.asset.name, 'ReDawn-v0.8.2-beta-windows-x64.zip');

      final latestAndroid = AppUpdateService.parseLatestReleaseForPlatform(
        rawReleases,
        platform: 'android',
        androidSupportedAbis: const ['arm64-v8a'],
      );
      expect(latestAndroid?.tagName, 'v0.8.2-beta');
      expect(latestAndroid?.asset.name, 'app-arm64-v8a-release.apk');
    });
  });
}
