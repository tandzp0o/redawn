import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

enum OfflineVoiceState { notInstalled, downloading, extracting, ready, error }

class OfflineVoiceStatus {
  const OfflineVoiceStatus({
    required this.state,
    this.progress = 0.0,
    this.stageLabel = '',
    this.errorMessage,
    this.installedSizeMb,
  });

  final OfflineVoiceState state;
  final double progress;
  final String stageLabel;
  final String? errorMessage;
  final double? installedSizeMb;

  bool get isReady => state == OfflineVoiceState.ready;
  bool get isBusy =>
      state == OfflineVoiceState.downloading ||
      state == OfflineVoiceState.extracting;
}

class _SynthesizeRequest {
  _SynthesizeRequest({
    required this.id,
    required this.text,
    required this.speed,
    required this.outputPath,
  });

  final int id;
  final String text;
  final double speed;
  final String outputPath;
}

class _WorkerInitArgs {
  _WorkerInitArgs({
    required this.replyPort,
    required this.modelPath,
    required this.tokensPath,
    required this.dataDir,
    required this.lexiconPath,
    required this.ruleFstsPath,
  });

  final SendPort replyPort;
  final String modelPath;
  final String tokensPath;
  final String dataDir;
  final String lexiconPath;
  final String ruleFstsPath;
}

void _ttsWorkerEntry(_WorkerInitArgs args) {
  final commandPort = ReceivePort();
  sherpa_onnx.OfflineTts? tts;
  try {
    sherpa_onnx.initBindings();
    final hasLexicon =
        args.lexiconPath.isNotEmpty && File(args.lexiconPath).existsSync();
    final hasRuleFsts =
        args.ruleFstsPath.isNotEmpty && File(args.ruleFstsPath).existsSync();

    sherpa_onnx.OfflineTts buildConfig({required bool useRuleFsts}) {
      final vitsConfig = sherpa_onnx.OfflineTtsVitsModelConfig(
        model: args.modelPath,
        tokens: args.tokensPath,
        lexicon: hasLexicon ? args.lexiconPath : '',
        noiseScale: 0.667,
        noiseScaleW: 0.8,
        lengthScale: 1.0,
      );
      final config = sherpa_onnx.OfflineTtsConfig(
        model: sherpa_onnx.OfflineTtsModelConfig(
          vits: vitsConfig,
          numThreads: 2,
          provider: 'cpu',
          debug: false,
        ),
        ruleFsts: (useRuleFsts && hasRuleFsts) ? args.ruleFstsPath : '',
        maxNumSentences: 1,
      );
      return sherpa_onnx.OfflineTts(config);
    }

    if (hasRuleFsts) {
      try {
        tts = buildConfig(useRuleFsts: true);
      } catch (_) {
        tts = buildConfig(useRuleFsts: false);
      }
    } else {
      tts = buildConfig(useRuleFsts: false);
    }

    args.replyPort.send(commandPort.sendPort);
  } catch (e) {
    args.replyPort.send('INIT_ERROR:$e');
    commandPort.close();
    return;
  }

  commandPort.listen((message) {
    if (message == 'DISPOSE') {
      try {
        tts?.free();
      } catch (_) {}
      commandPort.close();
      return;
    }
    if (message is Map) {
      final id = message['id'] as int;
      final text = message['text'] as String;
      final speed = (message['speed'] as num).toDouble();
      final outputPath = message['outputPath'] as String;
      try {
        final audio = tts!.generate(text: text, sid: 0, speed: speed);
        if (audio.samples.isEmpty || audio.sampleRate <= 0) {
          args.replyPort.send({
            'id': id,
            'ok': false,
            'error': 'Generated empty audio samples',
          });
          return;
        }
        final ok = sherpa_onnx.writeWave(
          filename: outputPath,
          samples: audio.samples,
          sampleRate: audio.sampleRate,
        );
        args.replyPort.send({
          'id': id,
          'ok': ok,
          'path': outputPath,
        });
      } catch (e) {
        args.replyPort.send({
          'id': id,
          'ok': false,
          'error': e.toString(),
        });
      }
    }
  });
}

Future<void> _extractArchiveInIsolate(List<String> paths) async {
  final archivePath = paths[0];
  final outputDir = paths[1];
  await extractFileToDisk(archivePath, outputDir, throwOnError: true);
}

/// Top-level wrapper so `Isolate.run` never captures an instance `this`
/// (which holds unsendable `ReceivePort` / `Completer` / `ValueNotifier` fields).
Future<void> _extractInBackground(String archivePath, String outputDir) {
  return Isolate.run(
    () => _extractArchiveInIsolate([archivePath, outputDir]),
  );
}

/// Manages 1-tap download, extraction, storage, and background-isolate synthesis
/// for the open-source offline Vietnamese Piper VITS model via `sherpa_onnx`.
/// Works on all Android devices including China-ROM phones without Google TTS.
class OfflineAiVoiceService {
  OfflineAiVoiceService() {
    unawaited(refreshStatus());
  }

  static const String modelFolderName = 'vits-piper-vi_VN-vais1000-medium-int8';
  static const String modelFileName = 'vi_VN-vais1000-medium.onnx';
  static const String modelArchiveUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-vi_VN-vais1000-medium-int8.tar.bz2';
  static const String lexiconUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-vi.txt';
  static const String tnArchiveUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vietnamese-tn.tar.bz2';

  final ValueNotifier<OfflineVoiceStatus> statusNotifier = ValueNotifier(
    const OfflineVoiceStatus(state: OfflineVoiceState.notInstalled),
  );

  OfflineVoiceStatus get status => statusNotifier.value;
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Isolate? _workerIsolate;
  ReceivePort? _workerReplyPort;
  SendPort? _workerSendPort;
  Future<bool>? _engineLoadFuture;
  int _nextReqId = 1;
  final Map<int, Completer<String?>> _pendingReqs = {};
  bool _downloadCancelled = false;
  String? _lastWorkerError;

  @visibleForTesting
  static Future<void> extractArchiveInBackground(
    String archivePath,
    String outputDir,
  ) {
    return _extractInBackground(archivePath, outputDir);
  }

  /// Maps FlutterTTS persona rate (~0.43..0.52) to sherpa_onnx speed (~0.85..1.15).
  static double mapPersonaRateToSherpaSpeed(double personaSpeechRate) {
    return (personaSpeechRate / 0.47).clamp(0.82, 1.18);
  }

  /// Strips emojis / decorative symbols so Piper VITS reads Vietnamese smoothly.
  static String sanitizeTextForTts(String raw) {
    return raw
        .replaceAll(RegExp(r'[~`*_#<>\[\]{}|\\]'), ' ')
        .replaceAll(
          RegExp(
            r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]',
            unicode: true,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<Directory> _voicesRootDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'redawn_voices'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<bool> isModelInstalled() async {
    if (!isSupported) return false;
    try {
      final root = await _voicesRootDir();
      final modelDir = Directory(p.join(root.path, modelFolderName));
      final onnx = File(p.join(modelDir.path, modelFileName));
      final tokens = File(p.join(modelDir.path, 'tokens.txt'));
      final lexicon = File(p.join(root.path, 'lexicon-vi.txt'));
      // sherpa_onnx v2.0+ ignores espeak dataDir and requires lexicon-vi.txt.
      return await onnx.exists() &&
          await onnx.length() > 1000000 &&
          await tokens.exists() &&
          await lexicon.exists() &&
          await lexicon.length() > 10000;
    } catch (_) {
      return false;
    }
  }

  Future<double?> _estimateInstalledMb() async {
    try {
      final root = await _voicesRootDir();
      final modelFile = File(p.join(root.path, modelFolderName, modelFileName));
      if (!await modelFile.exists()) return null;
      final bytes = await modelFile.length();
      return bytes / (1024 * 1024);
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshStatus() async {
    if (statusNotifier.value.isBusy) return;
    final installed = await isModelInstalled();
    if (installed) {
      final mb = await _estimateInstalledMb();
      statusNotifier.value = OfflineVoiceStatus(
        state: OfflineVoiceState.ready,
        progress: 1.0,
        stageLabel: 'Đã sẵn sàng giọng AI tiếng Việt offline',
        installedSizeMb: mb,
      );
    } else {
      statusNotifier.value = const OfflineVoiceStatus(
        state: OfflineVoiceState.notInstalled,
        stageLabel: 'Chưa tải gói giọng AI (~22 MB)',
      );
    }
  }

  void cancelDownload() {
    _downloadCancelled = true;
  }

  Future<bool> downloadAndInstall() async {
    if (!isSupported) return false;
    if (statusNotifier.value.isBusy) return false;

    _downloadCancelled = false;
    final root = await _voicesRootDir();
    final tmpModelArchive = File(p.join(root.path, 'model_tmp.tar.bz2'));
    final tmpTnArchive = File(p.join(root.path, 'tn_tmp.tar.bz2'));
    final lexiconFile = File(p.join(root.path, 'lexicon-vi.txt'));

    try {
      statusNotifier.value = const OfflineVoiceStatus(
        state: OfflineVoiceState.downloading,
        progress: 0.02,
        stageLabel: 'Đang kết nối tải giọng AI (~22 MB)...',
      );

      await _downloadFileWithProgress(
        url: modelArchiveUrl,
        destination: tmpModelArchive,
        onProgress: (fraction, receivedMb, totalMb) {
          final label = totalMb > 0
              ? 'Đang tải giọng AI: ${receivedMb.toStringAsFixed(1)}/${totalMb.toStringAsFixed(1)} MB'
              : 'Đang tải giọng AI: ${receivedMb.toStringAsFixed(1)} MB';
          statusNotifier.value = OfflineVoiceStatus(
            state: OfflineVoiceState.downloading,
            progress: 0.02 + fraction * 0.78,
            stageLabel: label,
          );
        },
      );

      if (_downloadCancelled) {
        await _safeDelete(tmpModelArchive);
        await refreshStatus();
        return false;
      }

      statusNotifier.value = const OfflineVoiceStatus(
        state: OfflineVoiceState.extracting,
        progress: 0.82,
        stageLabel: 'Đang giải nén giọng đọc offline...',
      );

      final existingDir = Directory(p.join(root.path, modelFolderName));
      if (await existingDir.exists()) {
        await existingDir.delete(recursive: true);
      }

      await extractArchiveInBackground(tmpModelArchive.path, root.path);
      await _safeDelete(tmpModelArchive);

      if (_downloadCancelled) {
        await refreshStatus();
        return false;
      }

      // lexicon-vi.txt is REQUIRED by sherpa_onnx v2.0+ (espeak dataDir ignored).
      statusNotifier.value = const OfflineVoiceStatus(
        state: OfflineVoiceState.downloading,
        progress: 0.87,
        stageLabel: 'Đang tải bộ từ điển phát âm tiếng Việt...',
      );
      await _downloadFileWithProgress(
        url: lexiconUrl,
        destination: lexiconFile,
        timeout: const Duration(seconds: 45),
      );
      if (_downloadCancelled) {
        await refreshStatus();
        return false;
      }
      if (!await lexiconFile.exists() || await lexiconFile.length() <= 10000) {
        throw StateError('Tải từ điển phát âm tiếng Việt (lexicon-vi.txt) chưa hoàn tất.');
      }

      // Optional Vietnamese text normalization FST for dates/numbers/currency.
      try {
        await _downloadFileWithProgress(
          url: tnArchiveUrl,
          destination: tmpTnArchive,
          timeout: const Duration(seconds: 30),
        );
        if (!_downloadCancelled) {
          await extractArchiveInBackground(tmpTnArchive.path, root.path);
        }
        await _safeDelete(tmpTnArchive);
      } catch (_) {
        await _safeDelete(tmpTnArchive);
      }

      if (!await isModelInstalled()) {
        throw StateError('Thiếu tệp mô hình hoặc từ điển sau khi giải nén.');
      }

      statusNotifier.value = const OfflineVoiceStatus(
        state: OfflineVoiceState.extracting,
        progress: 0.96,
        stageLabel: 'Đang khởi động giọng AI offline...',
      );

      _stopWorker();
      final loaded = await ensureEngineLoaded();
      if (!loaded) {
        final detail =
            _lastWorkerError != null ? ' ($_lastWorkerError)' : '';
        throw StateError(
          'Không khởi tạo được engine sherpa_onnx trên máy này$detail',
        );
      }

      final mb = await _estimateInstalledMb();
      statusNotifier.value = OfflineVoiceStatus(
        state: OfflineVoiceState.ready,
        progress: 1.0,
        stageLabel: 'Đã sẵn sàng giọng AI tiếng Việt offline',
        installedSizeMb: mb,
      );
      return true;
    } catch (e) {
      await _safeDelete(tmpModelArchive);
      await _safeDelete(tmpTnArchive);
      statusNotifier.value = OfflineVoiceStatus(
        state: OfflineVoiceState.error,
        progress: 0.0,
        stageLabel: 'Tải chưa thành công, bấm để thử lại',
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> _downloadFileWithProgress({
    required String url,
    required File destination,
    void Function(double fraction, double receivedMb, double totalMb)? onProgress,
    Duration timeout = const Duration(seconds: 90),
  }) async {
    final client = http.Client();
    IOSink? sink;
    try {
      final request = http.Request('GET', Uri.parse(url));
      final response = await client.send(request).timeout(timeout);
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode} khi tải $url');
      }
      final totalBytes = response.contentLength ?? 0;
      var receivedBytes = 0;

      sink = destination.openWrite();
      await for (final chunk in response.stream.timeout(const Duration(seconds: 30))) {
        if (_downloadCancelled) {
          break;
        }
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (onProgress != null) {
          final frac = totalBytes > 0
              ? (receivedBytes / totalBytes).clamp(0.0, 1.0)
              : 0.5;
          onProgress(
            frac,
            receivedBytes / (1024 * 1024),
            totalBytes / (1024 * 1024),
          );
        }
      }
      await sink.flush();
      await sink.close();
      sink = null;
    } finally {
      await sink?.close();
      client.close();
    }
  }

  Future<bool> ensureEngineLoaded() {
    if (_workerSendPort != null) return Future.value(true);
    if (_engineLoadFuture != null) return _engineLoadFuture!;
    _engineLoadFuture = _spawnWorker().whenComplete(() {
      _engineLoadFuture = null;
    });
    return _engineLoadFuture!;
  }

  Future<bool> _spawnWorker() async {
    if (!await isModelInstalled()) return false;
    _lastWorkerError = null;
    try {
      final root = await _voicesRootDir();
      final modelDir = p.join(root.path, modelFolderName);
      final modelPath = p.join(modelDir, modelFileName);
      final tokensPath = p.join(modelDir, 'tokens.txt');
      final dataDir = p.join(modelDir, 'espeak-ng-data');
      final lexiconPath = p.join(root.path, 'lexicon-vi.txt');
      final ruleFstsPath = p.join(root.path, 'vietnamese-tn', 'vietnamese_tn.fst');

      final replyPort = ReceivePort();
      final initCompleter = Completer<SendPort?>();

      replyPort.listen((msg) {
        if (!initCompleter.isCompleted) {
          if (msg is SendPort) {
            initCompleter.complete(msg);
          } else {
            _lastWorkerError = msg?.toString() ?? 'Unknown worker init error';
            initCompleter.complete(null);
          }
          return;
        }
        if (msg is Map) {
          final id = msg['id'] as int?;
          final ok = (msg['ok'] as bool?) ?? false;
          final path = msg['path'] as String?;
          if (id != null) {
            final c = _pendingReqs.remove(id);
            c?.complete(ok ? path : null);
          }
        }
      });

      final isolate = await Isolate.spawn(
        _ttsWorkerEntry,
        _WorkerInitArgs(
          replyPort: replyPort.sendPort,
          modelPath: modelPath,
          tokensPath: tokensPath,
          dataDir: dataDir,
          lexiconPath: lexiconPath,
          ruleFstsPath: ruleFstsPath,
        ),
      );

      final sendPort = await initCompleter.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () => null,
      );
      if (sendPort == null) {
        _lastWorkerError ??= 'Timed out waiting for TTS worker isolate';
        isolate.kill(priority: Isolate.immediate);
        replyPort.close();
        return false;
      }

      _workerIsolate = isolate;
      _workerReplyPort = replyPort;
      _workerSendPort = sendPort;
      return true;
    } catch (e) {
      _lastWorkerError = e.toString();
      _stopWorker();
      return false;
    }
  }

  /// Synthesizes Vietnamese speech to a temporary WAV file inside a background
  /// isolate so the UI thread never stutters. Returns the WAV path or null.
  Future<String?> synthesizeToWavFile({
    required String text,
    required double personaSpeechRate,
  }) async {
    final clean = sanitizeTextForTts(text);
    if (clean.isEmpty) return null;

    final loaded = await ensureEngineLoaded();
    if (!loaded || _workerSendPort == null) return null;

    final tempDir = await getTemporaryDirectory();
    final reqId = _nextReqId++;
    final outPath = p.join(tempDir.path, 'redawn_tts_line_${reqId % 2}.wav');
    final req = _SynthesizeRequest(
      id: reqId,
      text: clean,
      speed: mapPersonaRateToSherpaSpeed(personaSpeechRate),
      outputPath: outPath,
    );
    final completer = Completer<String?>();
    _pendingReqs[reqId] = completer;

    _workerSendPort!.send({
      'id': req.id,
      'text': req.text,
      'speed': req.speed,
      'outputPath': req.outputPath,
    });

    try {
      return await completer.future.timeout(const Duration(seconds: 15));
    } catch (_) {
      _pendingReqs.remove(reqId);
      return null;
    }
  }

  Future<void> deleteInstalledModel() async {
    _stopWorker();
    try {
      final root = await _voicesRootDir();
      if (await root.exists()) {
        await root.delete(recursive: true);
      }
    } catch (_) {}
    await refreshStatus();
  }

  void _stopWorker() {
    try {
      _workerSendPort?.send('DISPOSE');
    } catch (_) {}
    _workerSendPort = null;
    _workerIsolate?.kill(priority: Isolate.immediate);
    _workerIsolate = null;
    _workerReplyPort?.close();
    _workerReplyPort = null;
    for (final c in _pendingReqs.values) {
      if (!c.isCompleted) c.complete(null);
    }
    _pendingReqs.clear();
  }

  Future<void> _safeDelete(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  void dispose() {
    _stopWorker();
    statusNotifier.dispose();
  }
}
