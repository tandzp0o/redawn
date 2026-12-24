import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:redawn/core/services/voice_catalog.dart';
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

class OfflineVoicePack {
  const OfflineVoicePack({
    required this.id,
    required this.displayName,
    required this.subtitle,
    required this.roleHint,
    required this.approxSizeMb,
    required this.folderName,
    required this.onnxFileName,
    required this.isArchive,
    required this.primaryUrl,
    this.tokensUrl,
    required this.licenseNote,
  });

  final String id;
  final String displayName;
  final String subtitle;
  final String roleHint;
  final int approxSizeMb;
  final String folderName;
  final String onnxFileName;
  final bool isArchive;
  final String primaryUrl;
  final String? tokensUrl;
  final String licenseNote;
}

class ProsodyChunk {
  const ProsodyChunk({
    required this.text,
    required this.pauseAfterMs,
  });

  final String text;
  final int pauseAfterMs;
}

class PersonaProsodyConfig {
  const PersonaProsodyConfig({
    required this.speed,
    required this.noiseScale,
    required this.noiseScaleW,
    required this.silenceScale,
    required this.sentencePauseMs,
    required this.dashPauseMs,
    required this.commaPauseMs,
  });

  final double speed;
  final double noiseScale;
  final double noiseScaleW;
  final double silenceScale;
  final int sentencePauseMs;
  final int dashPauseMs;
  final int commaPauseMs;
}

/// Verified multi-voice catalog for `sherpa_onnx` 2.0.4.
/// NOTE: `vits-piper-vi_VN-25hours_single-low-int8` is intentionally excluded because
/// its tokens.txt is missing tone digits `0..9` (causes dropped Vietnamese tones) and
/// it is actually a 16 kHz female voice (213 Hz).
const List<OfflineVoicePack> kOfflineVoicePacks = [
  OfflineVoicePack(
    id: 'vais1000_int8',
    displayName: 'Nữ sáng (Nhẹ · Nhanh)',
    subtitle: 'VAIS-1000 int8 · 22 kHz · ~232 Hz',
    roleHint: 'Hợp Na & Mèo Mochi',
    approxSizeMb: 21,
    folderName: 'vits-piper-vi_VN-vais1000-medium-int8',
    onnxFileName: 'vi_VN-vais1000-medium.onnx',
    isArchive: true,
    primaryUrl:
        'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-vi_VN-vais1000-medium-int8.tar.bz2',
    licenseNote: 'CC BY 4.0',
  ),
  OfflineVoicePack(
    id: 'altotram',
    displayName: 'Nữ trầm ấm (Studio FP32)',
    subtitle: 'Altotram · 22 kHz · ~188 Hz · nhanh 4×',
    roleHint: 'Hợp Linh — Dịu dàng',
    approxSizeMb: 61,
    folderName: 'vits-piper-vi_VN-altotram-medium',
    onnxFileName: 'vi_VN-altotram-medium.onnx',
    isArchive: false,
    primaryUrl:
        'https://huggingface.co/vnhellboy/vietnamese-piper-voices/resolve/main/vits-piper-vi_VN-altotram-medium/vi_VN-altotram-medium.onnx',
    tokensUrl:
        'https://huggingface.co/vnhellboy/vietnamese-piper-voices/resolve/main/vits-piper-vi_VN-altotram-medium/tokens.txt',
    licenseNote: 'Phi thương mại (VoxCPM2/Lessac)',
  ),
  OfflineVoicePack(
    id: 'diemdam',
    displayName: 'Nam điềm đạm (Studio FP32)',
    subtitle: 'Điềm Đạm · 22 kHz · ~121 Hz · nhanh 4×',
    roleHint: 'Hợp Quản gia Sebastian',
    approxSizeMb: 61,
    folderName: 'vits-piper-vi_VN-diemdam-medium',
    onnxFileName: 'vi_VN-diemdam-medium.onnx',
    isArchive: false,
    primaryUrl:
        'https://huggingface.co/vnhellboy/vietnamese-piper-voices/resolve/main/vits-piper-vi_VN-diemdam-medium/vi_VN-diemdam-medium.onnx',
    tokensUrl:
        'https://huggingface.co/vnhellboy/vietnamese-piper-voices/resolve/main/vits-piper-vi_VN-diemdam-medium/tokens.txt',
    licenseNote: 'Phi thương mại (VoxCPM2/Lessac)',
  ),
  OfflineVoicePack(
    id: 'tramvang',
    displayName: 'Nam trầm vang (Studio FP32)',
    subtitle: 'Trầm Vang · 22 kHz · ~103 Hz · nhanh 4×',
    roleHint: 'Hợp Tổng tài Minh Triết',
    approxSizeMb: 61,
    folderName: 'vits-piper-vi_VN-tramvang-medium',
    onnxFileName: 'vi_VN-tramvang-medium.onnx',
    isArchive: false,
    primaryUrl:
        'https://huggingface.co/vnhellboy/vietnamese-piper-voices/resolve/main/vits-piper-vi_VN-tramvang-medium/vi_VN-tramvang-medium.onnx',
    tokensUrl:
        'https://huggingface.co/vnhellboy/vietnamese-piper-voices/resolve/main/vits-piper-vi_VN-tramvang-medium/tokens.txt',
    licenseNote: 'Phi thương mại (VoxCPM2/Lessac)',
  ),
];

const Map<String, List<String>> kPersonaPackPreference = {
  'gentle_female': ['altotram', 'vais1000_int8', 'diemdam', 'tramvang'],
  'cheerful_female': ['vais1000_int8', 'altotram', 'diemdam', 'tramvang'],
  'attentive_butler': ['diemdam', 'tramvang', 'altotram', 'vais1000_int8'],
  'cold_ceo_male': ['tramvang', 'diemdam', 'altotram', 'vais1000_int8'],
  'mochi_cat': ['vais1000_int8', 'altotram', 'diemdam', 'tramvang'],
};

const Map<String, PersonaProsodyConfig> kPersonaProsody = {
  'gentle_female': PersonaProsodyConfig(
    speed: 0.96,
    noiseScale: 0.667,
    noiseScaleW: 0.80,
    silenceScale: 0.34,
    sentencePauseMs: 280,
    dashPauseMs: 200,
    commaPauseMs: 110,
  ),
  'cheerful_female': PersonaProsodyConfig(
    speed: 1.07,
    noiseScale: 0.72,
    noiseScaleW: 0.85,
    silenceScale: 0.28,
    sentencePauseMs: 230,
    dashPauseMs: 170,
    commaPauseMs: 90,
  ),
  'attentive_butler': PersonaProsodyConfig(
    speed: 0.95,
    noiseScale: 0.60,
    noiseScaleW: 0.72,
    silenceScale: 0.36,
    sentencePauseMs: 300,
    dashPauseMs: 220,
    commaPauseMs: 120,
  ),
  'cold_ceo_male': PersonaProsodyConfig(
    speed: 0.91,
    noiseScale: 0.56,
    noiseScaleW: 0.68,
    silenceScale: 0.42,
    sentencePauseMs: 340,
    dashPauseMs: 250,
    commaPauseMs: 135,
  ),
  'mochi_cat': PersonaProsodyConfig(
    speed: 1.06,
    noiseScale: 0.74,
    noiseScaleW: 0.88,
    silenceScale: 0.26,
    sentencePauseMs: 220,
    dashPauseMs: 165,
    commaPauseMs: 90,
  ),
};

class _WorkerInitArgs {
  _WorkerInitArgs({
    required this.replyPort,
    required this.modelPath,
    required this.tokensPath,
    required this.lexiconPath,
    required this.ruleFstsPath,
    required this.noiseScale,
    required this.noiseScaleW,
    required this.silenceScale,
  });

  final SendPort replyPort;
  final String modelPath;
  final String tokensPath;
  final String lexiconPath;
  final String ruleFstsPath;
  final double noiseScale;
  final double noiseScaleW;
  final double silenceScale;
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
        noiseScale: args.noiseScale,
        noiseScaleW: args.noiseScaleW,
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
        silenceScale: args.silenceScale,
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
      final speed = (message['speed'] as num).toDouble();
      final outputPath = message['outputPath'] as String;
      final chunksRaw = message['chunks'] as List<dynamic>? ?? const [];
      try {
        final merged = <double>[];
        var sampleRate = 0;
        for (var i = 0; i < chunksRaw.length; i++) {
          final item = chunksRaw[i] as Map;
          final text = (item['text'] as String? ?? '').trim();
          final pauseAfterMs = (item['pauseAfterMs'] as num?)?.toInt() ?? 0;
          if (text.isEmpty) continue;

          final audio = tts!.generate(text: text, sid: 0, speed: speed);
          if (audio.samples.isEmpty || audio.sampleRate <= 0) continue;
          sampleRate = audio.sampleRate;

          final chunkSamples = audio.samples;
          // 8 ms soft cosine-like ramp prevents clicks between stitched clauses.
          final fadeLen = (sampleRate * 0.008).round().clamp(1, chunkSamples.length ~/ 2);
          for (var j = 0; j < chunkSamples.length; j++) {
            var s = chunkSamples[j];
            if (j < fadeLen) {
              s *= j / fadeLen;
            } else if (j >= chunkSamples.length - fadeLen) {
              s *= (chunkSamples.length - 1 - j) / fadeLen;
            }
            merged.add(s);
          }
          if (pauseAfterMs > 0 && i < chunksRaw.length - 1) {
            final gapSamples = (sampleRate * pauseAfterMs / 1000.0).round();
            for (var g = 0; g < gapSamples; g++) {
              merged.add(0.0);
            }
          }
        }

        if (merged.isEmpty || sampleRate <= 0) {
          args.replyPort.send({
            'id': id,
            'ok': false,
            'error': 'Generated empty audio samples',
          });
          return;
        }

        final ok = sherpa_onnx.writeWave(
          filename: outputPath,
          samples: Float32List.fromList(merged),
          sampleRate: sampleRate,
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
  final fileBytes = await File(archivePath).readAsBytes();
  final lower = archivePath.toLowerCase();

  Archive archive;
  if (lower.endsWith('.tar.bz2') || lower.endsWith('.tbz2')) {
    final tarBytes = BZip2Decoder().decodeBytes(fileBytes);
    archive = TarDecoder().decodeBytes(tarBytes);
  } else if (lower.endsWith('.tar.gz') || lower.endsWith('.tgz')) {
    final tarBytes = GZipDecoder().decodeBytes(fileBytes);
    archive = TarDecoder().decodeBytes(tarBytes);
  } else if (lower.endsWith('.zip')) {
    archive = ZipDecoder().decodeBytes(fileBytes);
  } else {
    await extractFileToDisk(archivePath, outputDir, throwOnError: true);
    return;
  }

  for (final entry in archive) {
    final safeParts = entry.name
        .split(RegExp(r'[\\/]'))
        .where((s) => s.isNotEmpty && s != '.' && s != '..')
        .toList();
    if (safeParts.isEmpty) continue;
    final destPath = p.joinAll([outputDir, ...safeParts]);
    if (entry.isFile) {
      final outFile = File(destPath);
      await outFile.parent.create(recursive: true);
      await outFile.writeAsBytes(entry.content, flush: true);
    } else {
      await Directory(destPath).create(recursive: true);
    }
  }
}

/// Top-level wrapper so `Isolate.run` never captures an instance `this`
/// (which holds unsendable `ReceivePort` / `Completer` / `ValueNotifier` fields).
Future<void> _extractInBackground(String archivePath, String outputDir) {
  return Isolate.run(
    () => _extractArchiveInIsolate([archivePath, outputDir]),
  );
}

/// Manages multi-voice offline Vietnamese TTS via `sherpa_onnx` 2.0.4:
/// - Shared `lexicon-vi.txt` + `vietnamese_tn.fst`
/// - Per-persona distinct ONNX voices (Female bright, Female alto, Male calm, Male deep)
/// - Vietnamese prosody normalization + clause-level pause stitching
/// Works on all Android devices including China-ROM phones without Google TTS.
class OfflineAiVoiceService {
  OfflineAiVoiceService() {
    unawaited(refreshStatus());
  }

  static const String modelFolderName = 'vits-piper-vi_VN-vais1000-medium-int8';
  static const String modelFileName = 'vi_VN-vais1000-medium.onnx';
  static const String lexiconUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/lexicon-vi.txt';
  static const String tnArchiveUrl =
      'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vietnamese-tn.tar.bz2';

  static OfflineVoicePack packById(String id) {
    return kOfflineVoicePacks.firstWhere(
      (pack) => pack.id == id,
      orElse: () => kOfflineVoicePacks.first,
    );
  }

  static PersonaProsodyConfig prosodyForPersona(String personaId) {
    return kPersonaProsody[personaId] ?? kPersonaProsody['gentle_female']!;
  }

  /// Picks the best installed ONNX voice pack for [personaId] from [installedIds].
  static String? selectPackForPersona(
    String personaId,
    Set<String> installedIds,
  ) {
    if (installedIds.isEmpty) return null;
    final prefs =
        kPersonaPackPreference[personaId] ?? kPersonaPackPreference['gentle_female']!;
    for (final id in prefs) {
      if (installedIds.contains(id)) return id;
    }
    return installedIds.first;
  }

  /// Strict Voice Sync pack selector for a specific [VoiceProfile].
  ///
  /// When [strictLock] is `true` (default), ONLY [voice.onnxPackId] is returned
  /// if installed — returning `null` instead of ever falling back to a different
  /// gender/timbre voice (`installedIds.first`).
  static String? selectPackForVoice(
    VoiceProfile voice,
    Set<String> installedIds, {
    bool strictLock = true,
  }) {
    if (installedIds.contains(voice.onnxPackId)) {
      return voice.onnxPackId;
    }
    if (strictLock) return null;
    final sameGenderIds = kOfflineVoicePacks
        .where((pack) => installedIds.contains(pack.id))
        .where((pack) {
      final isMale = pack.id == 'diemdam' || pack.id == 'tramvang';
      return voice.gender == 'male' ? isMale : !isMale;
    }).map((e) => e.id);
    if (sameGenderIds.isNotEmpty) return sameGenderIds.first;
    return null;
  }

  /// Aggregate status (compatible with single-banner listeners).
  final ValueNotifier<OfflineVoiceStatus> statusNotifier = ValueNotifier(
    const OfflineVoiceStatus(state: OfflineVoiceState.notInstalled),
  );

  /// Per-pack status map for the multi-voice studio manager.
  final ValueNotifier<Map<String, OfflineVoiceStatus>> packStatusesNotifier =
      ValueNotifier(
    {
      for (final pack in kOfflineVoicePacks)
        pack.id: const OfflineVoiceStatus(state: OfflineVoiceState.notInstalled),
    },
  );

  OfflineVoiceStatus get status => statusNotifier.value;
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  Isolate? _workerIsolate;
  ReceivePort? _workerReplyPort;
  SendPort? _workerSendPort;
  String? _activeWorkerPackId;
  String? _activeWorkerToneKey;
  Future<bool>? _engineLoadFuture;
  int _nextReqId = 1;
  final Map<int, Completer<String?>> _pendingReqs = {};
  final Set<String> _cancelledPacks = {};
  String? _lastWorkerError;

  @visibleForTesting
  static Future<void> extractArchiveInBackground(
    String archivePath,
    String outputDir,
  ) {
    return _extractInBackground(archivePath, outputDir);
  }

  /// Maps FlutterTTS persona rate (~0.43..0.52) to sherpa_onnx speed (~0.85..1.18).
  static double mapPersonaRateToSherpaSpeed(double personaSpeechRate) {
    return (personaSpeechRate / 0.47).clamp(0.82, 1.18);
  }

  /// Strips emojis/symbols and maps common loanwords/abbreviations missing from
  /// `lexicon-vi.txt` so Piper VITS pronounces Vietnamese smoothly.
  static String sanitizeTextForTts(String raw) {
    var s = raw
        .replaceAll(RegExp(r'[~`*_#<>\[\]{}|\\]'), ' ')
        .replaceAll(
          RegExp(
            r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]',
            unicode: true,
          ),
          '',
        );

    final replacements = <RegExp, String>{
      RegExp(r'\bReDawn\b', caseSensitive: false): 'ri đon',
      RegExp(r'\bMochi\b', caseSensitive: false): 'mô chi',
      RegExp(r'\bSebastian\b', caseSensitive: false): 'sê bát ti ân',
      RegExp(r'\bMorning\b', caseSensitive: false): 'chào buổi sáng',
      RegExp(r'\bBriefing\b', caseSensitive: false): 'điểm tin sáng',
      RegExp(r'\bTo-?do\b', caseSensitive: false): 'việc cần làm',
      RegExp(r'\bFocus\b', caseSensitive: false): 'tập trung',
      RegExp(r'\bAlarm\b', caseSensitive: false): 'báo thức',
      RegExp(r'\bVIP\b', caseSensitive: false): 'vi ai pi',
      RegExp(r'\bchill\b', caseSensitive: false): 'chiu',
      RegExp(r'\bmood\b', caseSensitive: false): 'mút',
      RegExp(r'\bding\s+dong\b', caseSensitive: false): 'đinh đong',
      RegExp(r'\bGrừ\s+rừ\b', caseSensitive: false): 'rừ rừ',
      RegExp(r'\bGrừ\b', caseSensitive: false): 'gừ',
      RegExp(r'\bÊy\b', caseSensitive: false): 'ê',
      RegExp(r'\b(\d+)\s*p\b', caseSensitive: false): r'$1 phút',
      RegExp(r'%'): ' phần trăm',
      RegExp(r'(\d)\s*đ\b'): r'$1 đồng',
    };
    replacements.forEach((pattern, repl) {
      s = s.replaceAllMapped(pattern, (m) {
        if (repl.contains(r'$1') && m.groupCount >= 1) {
          return repl.replaceAll(r'$1', m.group(1) ?? '');
        }
        return repl;
      });
    });

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Splits Vietnamese text into natural spoken clauses with explicit silence gaps
  /// so Piper VITS breathes on sentences, dashes, ellipses, and long commas.
  static List<ProsodyChunk> prepareVietnameseProsodyChunks(
    String rawText, {
    String personaId = 'gentle_female',
  }) {
    final prosody = prosodyForPersona(personaId);
    final normalized = sanitizeTextForTts(
      rawText
          .replaceAll('?!', '?')
          .replaceAll('!?', '!')
          .replaceAll('...', ' … ')
          .replaceAll('—', ' — ')
          .replaceAll('–', ' — '),
    );
    if (normalized.isEmpty) return const [];

    final tokenPattern = RegExp(r'([^.!?…—;:]+)|([.!?]+|…|—|[;:])');
    final chunks = <ProsodyChunk>[];
    var buffer = StringBuffer();

    void flush(int pauseMs) {
      final text = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
      buffer = StringBuffer();
      if (text.isEmpty) return;
      // Avoid standalone ultra-short fragments unless it's the only content.
      if (text.length < 4 && chunks.isNotEmpty) {
        final prev = chunks.removeLast();
        chunks.add(ProsodyChunk(text: '${prev.text} $text', pauseAfterMs: pauseMs));
      } else {
        chunks.add(ProsodyChunk(text: text, pauseAfterMs: pauseMs));
      }
    }

    for (final m in tokenPattern.allMatches(normalized)) {
      final seg = m.group(1);
      final punct = m.group(2);
      if (seg != null) {
        final trimmed = seg.trim();
        if (trimmed.isEmpty) continue;
        // Split very long comma-separated clauses so voice doesn't rush flatly.
        if (trimmed.length > 68 && trimmed.contains(',')) {
          final parts = trimmed.split(',');
          for (var i = 0; i < parts.length; i++) {
            final part = parts[i].trim();
            if (part.isEmpty) continue;
            if (buffer.isNotEmpty) buffer.write(' ');
            buffer.write(part);
            if (i < parts.length - 1 && buffer.length >= 26) {
              buffer.write(',');
              flush(prosody.commaPauseMs);
            } else if (i < parts.length - 1) {
              buffer.write(',');
            }
          }
        } else {
          if (buffer.isNotEmpty) buffer.write(' ');
          buffer.write(trimmed);
        }
      } else if (punct != null) {
        if (punct == '…' || punct == '—') {
          flush(prosody.dashPauseMs);
        } else if (punct == ';' || punct == ':') {
          buffer.write(punct);
          flush(prosody.commaPauseMs + 40);
        } else {
          buffer.write(punct[0]);
          flush(prosody.sentencePauseMs);
        }
      }
    }
    flush(0);
    if (chunks.isNotEmpty && chunks.last.pauseAfterMs != 0) {
      final last = chunks.removeLast();
      chunks.add(ProsodyChunk(text: last.text, pauseAfterMs: 0));
    }
    return chunks;
  }

  Future<Directory> _voicesRootDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'redawn_voices'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<bool> _hasSharedLexicon(Directory root) async {
    final lexicon = File(p.join(root.path, 'lexicon-vi.txt'));
    return await lexicon.exists() && await lexicon.length() > 10000;
  }

  Future<bool> isPackInstalled(String packId) async {
    if (!isSupported) return false;
    try {
      final pack = packById(packId);
      final root = await _voicesRootDir();
      final modelDir = Directory(p.join(root.path, pack.folderName));
      final onnx = File(p.join(modelDir.path, pack.onnxFileName));
      final tokens = File(p.join(modelDir.path, 'tokens.txt'));
      return await onnx.exists() &&
          await onnx.length() > 1000000 &&
          await tokens.exists() &&
          await _hasSharedLexicon(root);
    } catch (_) {
      return false;
    }
  }

  Future<Set<String>> installedPackIds() async {
    if (!isSupported) return const {};
    final ids = <String>{};
    for (final pack in kOfflineVoicePacks) {
      if (await isPackInstalled(pack.id)) {
        ids.add(pack.id);
      }
    }
    return ids;
  }

  Future<bool> isModelInstalled() async {
    return (await installedPackIds()).isNotEmpty;
  }

  Future<double?> _estimatePackMb(OfflineVoicePack pack) async {
    try {
      final root = await _voicesRootDir();
      final f = File(p.join(root.path, pack.folderName, pack.onnxFileName));
      if (!await f.exists()) return null;
      return (await f.length()) / (1024 * 1024);
    } catch (_) {
      return null;
    }
  }

  void _setPackStatus(String packId, OfflineVoiceStatus next) {
    final updated = Map<String, OfflineVoiceStatus>.from(packStatusesNotifier.value);
    updated[packId] = next;
    packStatusesNotifier.value = updated;
    _recomputeAggregateStatus(updated);
  }

  void _recomputeAggregateStatus(Map<String, OfflineVoiceStatus> map) {
    for (final st in map.values) {
      if (st.isBusy) {
        statusNotifier.value = st;
        return;
      }
    }
    final readyCount = map.values.where((s) => s.isReady).length;
    if (readyCount > 0) {
      final totalMb = map.values
          .where((s) => s.isReady)
          .fold<double>(0.0, (sum, s) => sum + (s.installedSizeMb ?? 0.0));
      statusNotifier.value = OfflineVoiceStatus(
        state: OfflineVoiceState.ready,
        progress: 1.0,
        stageLabel:
            'Đã cài $readyCount/${kOfflineVoicePacks.length} giọng đọc động offline (${totalMb.toStringAsFixed(0)} MB)',
        installedSizeMb: totalMb,
      );
      return;
    }
    for (final st in map.values) {
      if (st.state == OfflineVoiceState.error) {
        statusNotifier.value = st;
        return;
      }
    }
    statusNotifier.value = const OfflineVoiceStatus(
      state: OfflineVoiceState.notInstalled,
      stageLabel: 'Chưa tải gói giọng đọc động ONNX',
    );
  }

  Future<void> refreshStatus() async {
    if (!isSupported) return;
    final nextMap = Map<String, OfflineVoiceStatus>.from(packStatusesNotifier.value);
    for (final pack in kOfflineVoicePacks) {
      if (nextMap[pack.id]?.isBusy == true) continue;
      final ok = await isPackInstalled(pack.id);
      if (ok) {
        final mb = await _estimatePackMb(pack);
        nextMap[pack.id] = OfflineVoiceStatus(
          state: OfflineVoiceState.ready,
          progress: 1.0,
          stageLabel: 'Sẵn sàng (${mb?.toStringAsFixed(0) ?? pack.approxSizeMb} MB)',
          installedSizeMb: mb,
        );
      } else {
        nextMap[pack.id] = OfflineVoiceStatus(
          state: OfflineVoiceState.notInstalled,
          stageLabel: 'Chưa tải (~${pack.approxSizeMb} MB)',
        );
      }
    }
    packStatusesNotifier.value = nextMap;
    _recomputeAggregateStatus(nextMap);
  }

  void cancelDownload([String? packId]) {
    if (packId != null) {
      _cancelledPacks.add(packId);
    } else {
      for (final p in kOfflineVoicePacks) {
        _cancelledPacks.add(p.id);
      }
    }
  }

  /// Backward-compatible single-button download: installs the lightweight starter pack.
  Future<bool> downloadAndInstall({String packId = 'vais1000_int8'}) {
    return downloadAndInstallPack(packId);
  }

  /// Downloads the recommended 3-voice FP32 Studio character set
  /// (Linh Altotram + Sebastian Điềm Đạm + Minh Triết Trầm Vang).
  Future<bool> downloadRecommendedCharacterPack() async {
    var allOk = true;
    for (final id in const ['altotram', 'diemdam', 'tramvang']) {
      if (!await isPackInstalled(id)) {
        final ok = await downloadAndInstallPack(id);
        if (!ok) allOk = false;
      }
    }
    return allOk;
  }

  Future<bool> downloadAndInstallPack(String packId) async {
    if (!isSupported) return false;
    final pack = packById(packId);
    if (packStatusesNotifier.value[pack.id]?.isBusy == true) return false;

    _cancelledPacks.remove(pack.id);
    final root = await _voicesRootDir();
    final packDir = Directory(p.join(root.path, pack.folderName));
    final tmpArchive = File(p.join(root.path, '${pack.id}_tmp.tar.bz2'));
    final tmpTnArchive = File(p.join(root.path, 'tn_tmp.tar.bz2'));
    final lexiconFile = File(p.join(root.path, 'lexicon-vi.txt'));

    try {
      _setPackStatus(
        pack.id,
        OfflineVoiceStatus(
          state: OfflineVoiceState.downloading,
          progress: 0.02,
          stageLabel: 'Đang kết nối tải ${pack.displayName}...',
        ),
      );

      if (pack.isArchive) {
        await _downloadFileWithProgress(
          url: pack.primaryUrl,
          destination: tmpArchive,
          packId: pack.id,
          onProgress: (frac, recvMb, totalMb) {
            final label = totalMb > 0
                ? 'Đang tải ${pack.displayName}: ${recvMb.toStringAsFixed(1)}/${totalMb.toStringAsFixed(1)} MB'
                : 'Đang tải ${pack.displayName}: ${recvMb.toStringAsFixed(1)} MB';
            _setPackStatus(
              pack.id,
              OfflineVoiceStatus(
                state: OfflineVoiceState.downloading,
                progress: 0.02 + frac * 0.76,
                stageLabel: label,
              ),
            );
          },
        );
        if (_cancelledPacks.contains(pack.id)) {
          await _safeDelete(tmpArchive);
          await refreshStatus();
          return false;
        }
        _setPackStatus(
          pack.id,
          OfflineVoiceStatus(
            state: OfflineVoiceState.extracting,
            progress: 0.80,
            stageLabel: 'Đang giải nén ${pack.displayName}...',
          ),
        );
        if (await packDir.exists()) {
          await packDir.delete(recursive: true);
        }
        await extractArchiveInBackground(tmpArchive.path, root.path);
        await _safeDelete(tmpArchive);
      } else {
        if (!await packDir.exists()) {
          await packDir.create(recursive: true);
        }
        final onnxDest = File(p.join(packDir.path, pack.onnxFileName));
        final tokensDest = File(p.join(packDir.path, 'tokens.txt'));

        await _downloadFileWithProgress(
          url: pack.primaryUrl,
          destination: onnxDest,
          packId: pack.id,
          timeout: const Duration(seconds: 120),
          onProgress: (frac, recvMb, totalMb) {
            final label = totalMb > 0
                ? 'Đang tải ${pack.displayName}: ${recvMb.toStringAsFixed(1)}/${totalMb.toStringAsFixed(1)} MB'
                : 'Đang tải ${pack.displayName}: ${recvMb.toStringAsFixed(1)} MB';
            _setPackStatus(
              pack.id,
              OfflineVoiceStatus(
                state: OfflineVoiceState.downloading,
                progress: 0.02 + frac * 0.78,
                stageLabel: label,
              ),
            );
          },
        );
        if (_cancelledPacks.contains(pack.id)) {
          await _safeDelete(onnxDest);
          await refreshStatus();
          return false;
        }
        if (pack.tokensUrl != null) {
          await _downloadFileWithProgress(
            url: pack.tokensUrl!,
            destination: tokensDest,
            packId: pack.id,
            timeout: const Duration(seconds: 30),
          );
        }
      }

      if (_cancelledPacks.contains(pack.id)) {
        await refreshStatus();
        return false;
      }

      // Shared lexicon-vi.txt is REQUIRED by sherpa_onnx v2.0+ (espeak dataDir ignored).
      if (!await _hasSharedLexicon(root)) {
        _setPackStatus(
          pack.id,
          const OfflineVoiceStatus(
            state: OfflineVoiceState.downloading,
            progress: 0.87,
            stageLabel: 'Đang tải bộ từ điển phát âm tiếng Việt...',
          ),
        );
        await _downloadFileWithProgress(
          url: lexiconUrl,
          destination: lexiconFile,
          packId: pack.id,
          timeout: const Duration(seconds: 45),
        );
        if (!await _hasSharedLexicon(root)) {
          throw StateError(
            'Tải từ điển phát âm tiếng Việt (lexicon-vi.txt) chưa hoàn tất.',
          );
        }
      }

      // Optional shared Vietnamese text normalization FST (dates, numbers, currency).
      final tnFst = File(p.join(root.path, 'vietnamese-tn', 'vietnamese_tn.fst'));
      if (!await tnFst.exists()) {
        try {
          await _downloadFileWithProgress(
            url: tnArchiveUrl,
            destination: tmpTnArchive,
            packId: pack.id,
            timeout: const Duration(seconds: 30),
          );
          if (!_cancelledPacks.contains(pack.id)) {
            await extractArchiveInBackground(tmpTnArchive.path, root.path);
          }
          await _safeDelete(tmpTnArchive);
        } catch (_) {
          await _safeDelete(tmpTnArchive);
        }
      }

      if (!await isPackInstalled(pack.id)) {
        throw StateError('Thiếu tệp mô hình hoặc từ điển của ${pack.displayName}.');
      }

      _setPackStatus(
        pack.id,
        OfflineVoiceStatus(
          state: OfflineVoiceState.extracting,
          progress: 0.96,
          stageLabel: 'Đang khởi động ${pack.displayName}...',
        ),
      );

      final loaded = await ensureEngineLoaded(
        packId: pack.id,
        personaId: switch (pack.id) {
          'altotram' => 'gentle_female',
          'diemdam' => 'attentive_butler',
          'tramvang' => 'cold_ceo_male',
          _ => 'cheerful_female',
        },
      );
      if (!loaded) {
        final detail = _lastWorkerError != null ? ' ($_lastWorkerError)' : '';
        throw StateError('Không khởi tạo được ${pack.displayName}$detail');
      }

      final mb = await _estimatePackMb(pack);
      _setPackStatus(
        pack.id,
        OfflineVoiceStatus(
          state: OfflineVoiceState.ready,
          progress: 1.0,
          stageLabel: 'Sẵn sàng (${mb?.toStringAsFixed(0) ?? pack.approxSizeMb} MB)',
          installedSizeMb: mb,
        ),
      );
      return true;
    } catch (e) {
      await _safeDelete(tmpArchive);
      await _safeDelete(tmpTnArchive);
      _setPackStatus(
        pack.id,
        OfflineVoiceStatus(
          state: OfflineVoiceState.error,
          progress: 0.0,
          stageLabel: 'Tải chưa thành công, bấm để thử lại',
          errorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  Future<void> _downloadFileWithProgress({
    required String url,
    required File destination,
    required String packId,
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
      await for (final chunk
          in response.stream.timeout(const Duration(seconds: 30))) {
        if (_cancelledPacks.contains(packId)) {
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

  Future<bool> ensureEngineLoaded({
    String? packId,
    String personaId = 'gentle_female',
  }) async {
    final installed = await installedPackIds();
    final chosenPackId = (packId != null && installed.contains(packId))
        ? packId
        : selectPackForPersona(personaId, installed);
    if (chosenPackId == null) return false;

    final prosody = prosodyForPersona(personaId);
    final toneKey =
        '${prosody.noiseScale}_${prosody.noiseScaleW}_${prosody.silenceScale}';

    if (_workerSendPort != null &&
        _activeWorkerPackId == chosenPackId &&
        _activeWorkerToneKey == toneKey) {
      return true;
    }
    if (_engineLoadFuture != null) {
      await _engineLoadFuture;
      if (_workerSendPort != null &&
          _activeWorkerPackId == chosenPackId &&
          _activeWorkerToneKey == toneKey) {
        return true;
      }
    }

    _stopWorker();
    _engineLoadFuture = _spawnWorker(chosenPackId, prosody, toneKey).whenComplete(() {
      _engineLoadFuture = null;
    });
    return _engineLoadFuture!;
  }

  Future<bool> _spawnWorker(
    String packId,
    PersonaProsodyConfig prosody,
    String toneKey,
  ) async {
    if (!await isPackInstalled(packId)) return false;
    _lastWorkerError = null;
    try {
      final pack = packById(packId);
      final root = await _voicesRootDir();
      final modelDir = p.join(root.path, pack.folderName);
      final modelPath = p.join(modelDir, pack.onnxFileName);
      final tokensPath = p.join(modelDir, 'tokens.txt');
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
          lexiconPath: lexiconPath,
          ruleFstsPath: ruleFstsPath,
          noiseScale: prosody.noiseScale,
          noiseScaleW: prosody.noiseScaleW,
          silenceScale: prosody.silenceScale,
        ),
      );

      final sendPort = await initCompleter.future.timeout(
        const Duration(seconds: 25),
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
      _activeWorkerPackId = packId;
      _activeWorkerToneKey = toneKey;
      return true;
    } catch (e) {
      _lastWorkerError = e.toString();
      _stopWorker();
      return false;
    }
  }

  /// Synthesizes expressive, clause-paused Vietnamese speech using the best
  /// installed ONNX voice pack for [personaId]. Returns WAV path or null.
  Future<String?> synthesizeToWavFile({
    required String text,
    double? personaSpeechRate,
    String personaId = 'gentle_female',
    String? packIdOverride,
  }) async {
    final chunks = prepareVietnameseProsodyChunks(text, personaId: personaId);
    if (chunks.isEmpty) return null;

    final loaded = await ensureEngineLoaded(
      packId: packIdOverride,
      personaId: personaId,
    );
    if (!loaded || _workerSendPort == null) return null;

    final prosody = prosodyForPersona(personaId);
    final tempDir = await getTemporaryDirectory();
    final reqId = _nextReqId++;
    final outPath = p.join(tempDir.path, 'redawn_tts_line_${reqId % 2}.wav');
    final completer = Completer<String?>();
    _pendingReqs[reqId] = completer;

    final speed = personaSpeechRate != null
        ? mapPersonaRateToSherpaSpeed(personaSpeechRate)
        : prosody.speed;

    _workerSendPort!.send({
      'id': reqId,
      'speed': speed,
      'outputPath': outPath,
      'chunks': chunks
          .map((c) => {'text': c.text, 'pauseAfterMs': c.pauseAfterMs})
          .toList(),
    });

    try {
      return await completer.future.timeout(const Duration(seconds: 20));
    } catch (_) {
      _pendingReqs.remove(reqId);
      return null;
    }
  }

  Future<void> deletePack(String packId) async {
    final pack = packById(packId);
    if (_activeWorkerPackId == pack.id) {
      _stopWorker();
    }
    try {
      final root = await _voicesRootDir();
      final dir = Directory(p.join(root.path, pack.folderName));
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
    await refreshStatus();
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
    _activeWorkerPackId = null;
    _activeWorkerToneKey = null;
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
    packStatusesNotifier.dispose();
  }
}
