import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/features/radio/radio_audio_registry.dart';
import 'package:redawn/features/radio/radio_catalog.dart';

/// Real-time audio-driven anime lip-sync payload broadcast to UI & Overlay Isolate.
class LipSyncSnapshot {
  const LipSyncSnapshot({
    this.isSpeaking = false,
    this.envelope = '',
    this.frameMs = 33,
    this.startedAtEpochMs = 0,
  });

  static const LipSyncSnapshot idle = LipSyncSnapshot();

  final bool isSpeaking;
  final String envelope;
  final int frameMs;
  final int startedAtEpochMs;

  int visemeAt(int nowEpochMs) {
    if (!isSpeaking) return 0;
    if (envelope.isEmpty || frameMs <= 0 || startedAtEpochMs <= 0) {
      return -1; // -1 signals fallback anime syllable pattern
    }
    final elapsed = nowEpochMs - startedAtEpochMs;
    if (elapsed < 0) return 0;
    final idx = elapsed ~/ frameMs;
    if (idx >= envelope.length) return 0;
    final code = envelope.codeUnitAt(idx) - 48; // '0'..'3'
    return code.clamp(0, 3);
  }
}

enum EffectiveOutputMode { textOnly, soundOnly, both }

class TtsDiagnosticReport {
  const TtsDiagnosticReport({
    required this.isInitialized,
    required this.hasVietnamese,
    required this.engineName,
    required this.selectedVoice,
    required this.availableViVoiceCount,
    required this.message,
  });

  final bool isInitialized;
  final bool hasVietnamese;
  final String engineName;
  final String selectedVoice;
  final int availableViVoiceCount;
  final String message;
}

class AudioAgentService {
  AudioAgentService({
    OfflineAiVoiceService? offlineAiVoice,
    VoiceClipRegistry? clipRegistry,
    RadioAudioRegistry? radioRegistry,
  })  : offlineAiVoice = offlineAiVoice ?? OfflineAiVoiceService(),
        clipRegistry = clipRegistry ?? VoiceClipRegistry(),
        radioRegistry = radioRegistry ?? RadioAudioRegistry() {
    _tts.setCompletionHandler(() {
      _ttsSpeaking = false;
      _syncSpeakingFlag();
      _completeActiveSpeech();
    });
    _tts.setCancelHandler(() {
      _ttsSpeaking = false;
      _syncSpeakingFlag();
      _completeActiveSpeech();
    });
    _tts.setErrorHandler((msg) {
      _lastTtsError = msg?.toString() ?? 'Unknown TTS error';
      _ttsSpeaking = false;
      _syncSpeakingFlag();
      _completeActiveSpeech();
    });
    _voicePlayerSub = _voicePlayer.playerStateStream.listen((state) {
      final active = state.playing &&
          state.processingState != ProcessingState.completed &&
          state.processingState != ProcessingState.idle;
      _playerSpeaking = active;
      _syncSpeakingFlag();
    });
    unawaited(this.clipRegistry.ensureLoaded());
    unawaited(this.radioRegistry.ensureLoaded());
    unawaited(ensureTtsReady());
  }

  final OfflineAiVoiceService offlineAiVoice;
  final VoiceClipRegistry clipRegistry;
  final RadioAudioRegistry radioRegistry;
  static const Duration _ttsCallTimeout = Duration(seconds: 3);
  static const Duration _setEngineTimeout = Duration(seconds: 4);
  static const Duration _maxSpeechWait = Duration(seconds: 20);

  // Disable just_audio auto interruption/session activation so short SFX &
  // ducked BGM never steal audio focus away from voice playback.
  final AudioPlayer _bgmPlayer = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: false,
  );
  final AudioPlayer _sfxPlayer = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: false,
  );
  final AudioPlayer _voicePlayer = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: false,
  );
  final FlutterTts _tts = FlutterTts();

  Future<bool>? _initFuture;
  Completer<void>? _speechCompleter;
  StreamSubscription<PlayerState>? _voicePlayerSub;
  final ValueNotifier<bool> isSpeakingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<LipSyncSnapshot> lipSyncNotifier =
      ValueNotifier<LipSyncSnapshot>(LipSyncSnapshot.idle);
  final ValueNotifier<String?> activePreviewVoiceIdNotifier =
      ValueNotifier<String?>(null);
  final ValueNotifier<int> radioCueIndexNotifier = ValueNotifier<int>(0);
  final ValueNotifier<double> radioProgressNotifier = ValueNotifier<double>(0.0);
  final ValueNotifier<List<String>> radioSubtitleLinesNotifier =
      ValueNotifier<List<String>>(const []);
  StreamSubscription<Duration>? _radioPositionSub;
  final StreamController<bool> _speakingController =
      StreamController<bool>.broadcast();
  final StreamController<LipSyncSnapshot> _lipSyncController =
      StreamController<LipSyncSnapshot>.broadcast();
  String _activeEnvelope = '';
  int _activeFrameMs = 33;
  int _activeStartedAtMs = 0;
  bool _playerSpeaking = false;
  bool _ttsSpeaking = false;
  bool _ttsReady = false;
  bool _isBriefingPlaying = false;
  bool _isRadioPlaying = false;
  String _activeEngine = '';
  String _activeLocale = 'vi-VN';
  String? _lastTtsError;
  List<Map<String, String>> _viVoices = const [];

  bool get isBriefingPlaying => _isBriefingPlaying;
  bool get isRadioPlaying => _isRadioPlaying;
  bool get isSpeaking => isSpeakingNotifier.value;
  LipSyncSnapshot get lipSync => lipSyncNotifier.value;
  Stream<bool> get speakingStream => _speakingController.stream;
  Stream<LipSyncSnapshot> get lipSyncStream => _lipSyncController.stream;

  void _syncSpeakingFlag({String? envelope, int? frameMs}) {
    final next = _playerSpeaking || _ttsSpeaking;
    if (next) {
      if (envelope != null) {
        _activeEnvelope = envelope;
        _activeFrameMs = frameMs ?? 33;
        _activeStartedAtMs = DateTime.now().millisecondsSinceEpoch;
      } else if (_activeStartedAtMs == 0) {
        _activeStartedAtMs = DateTime.now().millisecondsSinceEpoch;
      }
    } else {
      _activeEnvelope = '';
      _activeStartedAtMs = 0;
    }

    final snapshot = next
        ? LipSyncSnapshot(
            isSpeaking: true,
            envelope: _activeEnvelope,
            frameMs: _activeFrameMs,
            startedAtEpochMs: _activeStartedAtMs,
          )
        : LipSyncSnapshot.idle;

    final snapChanged = lipSyncNotifier.value.isSpeaking != snapshot.isSpeaking ||
        lipSyncNotifier.value.startedAtEpochMs != snapshot.startedAtEpochMs ||
        lipSyncNotifier.value.envelope != snapshot.envelope;
    if (snapChanged) {
      lipSyncNotifier.value = snapshot;
      if (!_lipSyncController.isClosed) {
        _lipSyncController.add(snapshot);
      }
    }

    if (isSpeakingNotifier.value != next) {
      isSpeakingNotifier.value = next;
      if (!_speakingController.isClosed) {
        _speakingController.add(next);
      }
    }
    if (!next && activePreviewVoiceIdNotifier.value != null) {
      activePreviewVoiceIdNotifier.value = null;
    }
  }

  /// Extracts a compact 30fps `'0123...'` viseme string from a local PCM WAV file
  /// (used for `sherpa_onnx` dynamic speech) in `< 2ms` with zero native plugins.
  static Future<String> computeWavVisemeEnvelope(
    String wavPath, {
    int frameMs = 33,
  }) async {
    try {
      final bytes = await File(wavPath).readAsBytes();
      if (bytes.length < 44) return '';
      final bd = ByteData.sublistView(bytes);
      // Locate 'fmt ' and 'data' chunks safely.
      var sampleRate = 22050;
      var bitsPerSample = 16;
      var channels = 1;
      var dataStart = 44;
      var dataLen = bytes.length - 44;
      var offset = 12;
      while (offset + 8 <= bytes.length) {
        final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
        final size = bd.getUint32(offset + 4, Endian.little);
        if (id == 'fmt ' && offset + 24 <= bytes.length) {
          channels = bd.getUint16(offset + 10, Endian.little).clamp(1, 8);
          sampleRate = bd.getUint32(offset + 12, Endian.little).clamp(8000, 96000);
          bitsPerSample = bd.getUint16(offset + 22, Endian.little);
        } else if (id == 'data') {
          dataStart = offset + 8;
          dataLen = math.min(size, bytes.length - dataStart);
          break;
        }
        offset += 8 + size + (size.isOdd ? 1 : 0);
      }
      final bytesPerSample = (bitsPerSample ~/ 8).clamp(1, 4);
      final frameStride = channels * bytesPerSample;
      final totalSamples = dataLen ~/ frameStride;
      final samplesPerFrame = (sampleRate * frameMs / 1000).round().clamp(1, totalSamples + 1);
      final nFrames = totalSamples ~/ samplesPerFrame;
      if (nFrames <= 0) return '';

      final rms = List<double>.filled(nFrames, 0.0);
      for (var i = 0; i < nFrames; i++) {
        var sumSq = 0.0;
        final baseSample = i * samplesPerFrame;
        for (var s = 0; s < samplesPerFrame; s++) {
          final byteIdx = dataStart + (baseSample + s) * frameStride;
          double sampleVal;
          if (bitsPerSample == 16 && byteIdx + 2 <= bytes.length) {
            sampleVal = bd.getInt16(byteIdx, Endian.little) / 32768.0;
          } else if (bitsPerSample == 32 && byteIdx + 4 <= bytes.length) {
            sampleVal = bd.getFloat32(byteIdx, Endian.little);
          } else {
            sampleVal = 0.0;
          }
          sumSq += sampleVal * sampleVal;
        }
        rms[i] = math.sqrt(sumSq / samplesPerFrame + 1e-12);
      }

      final smooth = List<double>.filled(nFrames, 0.0);
      for (var i = 0; i < nFrames; i++) {
        final prev = i > 0 ? smooth[i - 1] : 0.0;
        final alpha = rms[i] > prev ? 0.72 : 0.48;
        smooth[i] = prev * (1.0 - alpha) + rms[i] * alpha;
      }
      final sorted = List<double>.from(smooth)..sort();
      final peak = sorted[((sorted.length - 1) * 0.96).round()];
      if (peak < 0.012) return '0' * nFrames;
      final gate = math.max(0.014, peak * 0.14);

      final out = List<int>.filled(nFrames, 0);
      for (var i = 0; i < nFrames; i++) {
        final e = smooth[i];
        if (e < gate) {
          out[i] = 0;
        } else {
          final norm = ((e - gate) / math.max(1e-5, peak - gate)).clamp(0.0, 1.0);
          out[i] = norm < 0.30 ? 1 : (norm < 0.70 ? 2 : 3);
        }
      }
      for (var i = 1; i < nFrames - 1; i++) {
        if (out[i - 1] == out[i + 1] && out[i] != out[i - 1]) {
          out[i] = out[i - 1];
        }
      }
      out[nFrames - 1] = 0;
      return out.join();
    } catch (_) {
      return '';
    }
  }

  void _completeActiveSpeech() {
    final c = _speechCompleter;
    if (c != null && !c.isCompleted) {
      c.complete();
    }
    _speechCompleter = null;
  }

  /// Filters Android TTS voices down to **locally installed** Vietnamese voices.
  /// Excludes network-only voices (`network_required == '1'`) and voices marked
  /// `notInstalled` in `features` to prevent silent failures on Android.
  static List<Map<String, String>> filterInstalledLocalViVoices(
    List<dynamic> rawVoices,
  ) {
    final result = <Map<String, String>>[];
    for (final item in rawVoices) {
      if (item is! Map) continue;
      final name = item['name']?.toString() ?? '';
      final locale = item['locale']?.toString() ?? '';
      if (name.isEmpty || !locale.toLowerCase().startsWith('vi')) continue;

      final networkRequired = item['network_required']?.toString() ?? '0';
      if (networkRequired == '1') continue;

      final features = (item['features']?.toString() ?? '').toLowerCase();
      if (features.contains('notinstalled')) continue;

      result.add({
        'name': name,
        'locale': locale,
        'gender': item['gender']?.toString() ?? '',
      });
    }
    return result;
  }

  /// Picks a gender-matched locally installed Vietnamese voice, falling back to
  /// the first installed local voice or null if none exist.
  static Map<String, String>? pickInstalledLocalViVoice(
    List<Map<String, String>> localViVoices, {
    required String voiceGender,
  }) {
    if (localViVoices.isEmpty) return null;
    final wantMale = voiceGender.toLowerCase() == 'male';
    for (final v in localViVoices) {
      final g = (v['gender'] ?? '').toLowerCase();
      final n = (v['name'] ?? '').toLowerCase();
      if (wantMale) {
        if ((g.contains('male') && !g.contains('female')) ||
            n.contains('-vic') ||
            n.contains('-vid') ||
            n.contains('-vif') ||
            n.contains('male')) {
          return {'name': v['name']!, 'locale': v['locale']!};
        }
      } else {
        if (g.contains('female') ||
            n.contains('-gft') ||
            n.contains('-via') ||
            n.contains('-vie') ||
            n.contains('female')) {
          return {'name': v['name']!, 'locale': v['locale']!};
        }
      }
    }
    final first = localViVoices.first;
    return {'name': first['name']!, 'locale': first['locale']!};
  }

  Future<bool> ensureTtsReady() {
    if (_ttsReady) return Future.value(true);
    if (_initFuture != null) return _initFuture!;
    _initFuture = _performTtsInit().whenComplete(() {
      _initFuture = null;
    });
    return _initFuture!;
  }

  Future<bool> _checkVietnameseAvailability() async {
    try {
      final okViVn =
          await _tts.isLanguageAvailable('vi-VN').timeout(_ttsCallTimeout);
      if (okViVn == true || okViVn == 1) {
        _activeLocale = 'vi-VN';
        return true;
      }
      final okVi =
          await _tts.isLanguageAvailable('vi').timeout(_ttsCallTimeout);
      if (okVi == true || okVi == 1) {
        _activeLocale = 'vi';
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> _performTtsInit() async {
    try {
      // Keep awaitSpeakCompletion(false): in flutter_tts 4.2.5 Android plugin,
      // onError never completes speakResult, causing await speak() to hang forever.
      try {
        await _tts.awaitSpeakCompletion(false).timeout(_ttsCallTimeout);
      } catch (_) {}

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        try {
          await _tts.setQueueMode(0).timeout(_ttsCallTimeout); // QUEUE_FLUSH
        } catch (_) {}

        try {
          final defEngine = await _tts.getDefaultEngine.timeout(_ttsCallTimeout);
          _activeEngine = defEngine?.toString() ?? '';
        } catch (_) {}
      }

      var viAvailable = await _checkVietnameseAvailability();

      // Only switch engine if Vietnamese is NOT available on the default engine
      // and Google TTS is installed, avoiding unnecessary engine teardowns.
      if (!viAvailable &&
          !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android &&
          _activeEngine != 'com.google.android.tts') {
        try {
          final enginesRaw = await _tts.getEngines.timeout(_ttsCallTimeout);
          final engines = (enginesRaw is List)
              ? enginesRaw.map((e) => e.toString()).toList()
              : const <String>[];
          if (engines.contains('com.google.android.tts')) {
            await _tts
                .setEngine('com.google.android.tts')
                .timeout(_setEngineTimeout);
            _activeEngine = 'com.google.android.tts';
            await _tts.awaitSpeakCompletion(false).timeout(_ttsCallTimeout);
            await _tts.setQueueMode(0).timeout(_ttsCallTimeout);
            viAvailable = await _checkVietnameseAvailability();
          }
        } catch (e) {
          _lastTtsError = e.toString();
        }
      }

      try {
        await _tts.setLanguage(_activeLocale).timeout(_ttsCallTimeout);
      } catch (_) {}

      try {
        final rawVoices = await _tts.getVoices.timeout(_ttsCallTimeout);
        if (rawVoices is List) {
          _viVoices = filterInstalledLocalViVoices(rawVoices);
        } else {
          _viVoices = const [];
        }
      } catch (_) {
        _viVoices = const [];
      }

      _ttsReady = viAvailable || _viVoices.isNotEmpty;
      return _ttsReady;
    } catch (e) {
      _lastTtsError = e.toString();
      _ttsReady = false;
      return false;
    }
  }

  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance.timeout(_ttsCallTimeout);
      await session
          .configure(
            const AudioSessionConfiguration(
              avAudioSessionCategory: AVAudioSessionCategory.playback,
              avAudioSessionCategoryOptions:
                  AVAudioSessionCategoryOptions.duckOthers,
              avAudioSessionMode: AVAudioSessionMode.spokenAudio,
              androidAudioAttributes: AndroidAudioAttributes(
                contentType: AndroidAudioContentType.speech,
                usage: AndroidAudioUsage.media,
              ),
              androidAudioFocusGainType:
                  AndroidAudioFocusGainType.gainTransientMayDuck,
              androidWillPauseWhenDucked: false,
            ),
          )
          .timeout(_ttsCallTimeout);
      await session.setActive(true).timeout(_ttsCallTimeout);
    } catch (_) {}
  }

  Future<EffectiveOutputMode> resolveOutputMode({
    required String configuredMode,
    required bool autoTextOnSilent,
  }) async {
    final parsed = switch (configuredMode) {
      'text_only' => EffectiveOutputMode.textOnly,
      'sound_only' => EffectiveOutputMode.soundOnly,
      _ => EffectiveOutputMode.both,
    };

    if (parsed == EffectiveOutputMode.textOnly) {
      return EffectiveOutputMode.textOnly;
    }

    if (autoTextOnSilent) {
      try {
        final session = await AudioSession.instance.timeout(_ttsCallTimeout);
        final devices = await session.getDevices().timeout(_ttsCallTimeout);
        final hasHeadset = devices.any(
          (d) {
            final name = d.type.toString();
            return name.contains('wired') || name.contains('bluetooth');
          },
        );
        if (hasHeadset) return parsed;
      } catch (_) {}
    }
    return parsed;
  }

  Future<void> playCozySfx(String assetPath) async {
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setAsset(assetPath);
      await _sfxPlayer.setVolume(0.45);
      await _sfxPlayer.play();
    } catch (_) {}
  }

  /// Plays any bundled audio asset on the dedicated voice player (preview chips).
  Future<bool> playAssetFile(String assetPath) async {
    await _configureAudioSession();
    await clipRegistry.ensureLoaded();
    try {
      await _tts.stop().timeout(_ttsCallTimeout);
    } catch (_) {}
    _ttsSpeaking = false;
    try {
      await _voicePlayer.stop();
      await _voicePlayer.setAsset(assetPath);
      await _voicePlayer.setVolume(1.0);
      _playerSpeaking = true;
      _syncSpeakingFlag(
        envelope: clipRegistry.envelopeForAsset(assetPath),
        frameMs: clipRegistry.lipSyncFrameMs,
      );
      unawaited(_voicePlayer.play());
      return true;
    } catch (e) {
      _lastTtsError = e.toString();
      _playerSpeaking = false;
      _syncSpeakingFlag();
      return false;
    }
  }

  /// Stops any currently playing voice preview without disturbing BGM.
  Future<void> stopVoicePreview() async {
    _playerSpeaking = false;
    _ttsSpeaking = false;
    activePreviewVoiceIdNotifier.value = null;
    _syncSpeakingFlag();
    try {
      await _voicePlayer.stop();
    } catch (_) {}
    try {
      await _tts.stop().timeout(_ttsCallTimeout);
    } catch (_) {}
  }

  /// Plays a 1-tap preview for any [VoiceProfile] in the unified catalog.
  Future<bool> previewVoice(VoiceProfile voice) async {
    await stopVoicePreview();
    await _configureAudioSession();
    await clipRegistry.ensureLoaded();
    activePreviewVoiceIdNotifier.value = voice.id;

    final assetPath = clipRegistry.sampleAssetForVoice(voice);
    if (assetPath != null) {
      if (voice.sfxCueOnMeow) {
        unawaited(playCozySfx('assets/audio/sfx/cat_meow.wav'));
        await Future<void>.delayed(const Duration(milliseconds: 220));
      }
      final ok = await playAssetFile(assetPath);
      if (!ok) activePreviewVoiceIdNotifier.value = null;
      return ok;
    }

    // Pure ONNX voice: synthesize a short natural greeting if installed.
    final installed = await offlineAiVoice.installedPackIds();
    final exactPack = OfflineAiVoiceService.selectPackForVoice(
      voice,
      installed,
      strictLock: true,
    );
    if (exactPack != null) {
      final sampleText = voice.gender == 'male'
          ? 'Chào bạn, mình luôn sẵn sàng đồng hành cùng bạn hôm nay.'
          : 'Chào bạn nha, hôm nay cứ nhẹ nhàng từng bước thôi nhé.';
      final wavPath = await offlineAiVoice.synthesizeToWavFile(
        text: sampleText,
        personaId: voice.studioPersonaId ?? 'gentle_female',
        personaSpeechRate: voice.speechRate,
        packIdOverride: exactPack,
      );
      if (wavPath != null) {
        final ok = await playLocalWavFile(wavPath);
        if (!ok) activePreviewVoiceIdNotifier.value = null;
        return ok;
      }
    }

    activePreviewVoiceIdNotifier.value = null;
    unawaited(playCozySfx('assets/audio/sfx/bubble_pop.wav'));
    return false;
  }

  Future<bool> _playVoiceAsset(
    String assetPath, {
    required bool waitForCompletion,
  }) async {
    try {
      await _tts.stop().timeout(_ttsCallTimeout);
    } catch (_) {}
    _ttsSpeaking = false;
    try {
      await _voicePlayer.stop();
      await _voicePlayer.setAsset(assetPath);
      await _voicePlayer.setVolume(1.0);
      _playerSpeaking = true;
      _syncSpeakingFlag(
        envelope: clipRegistry.envelopeForAsset(assetPath),
        frameMs: clipRegistry.lipSyncFrameMs,
      );
      if (waitForCompletion) {
        final playDone = _voicePlayer.playerStateStream.firstWhere(
          (s) => s.processingState == ProcessingState.completed,
        );
        unawaited(_voicePlayer.play());
        await playDone.timeout(
          _maxSpeechWait,
          onTimeout: () => _voicePlayer.playerState,
        );
        _playerSpeaking = false;
        _syncSpeakingFlag();
      } else {
        unawaited(_voicePlayer.play());
      }
      return true;
    } catch (e) {
      _lastTtsError = e.toString();
      _playerSpeaking = false;
      _syncSpeakingFlag();
      return false;
    }
  }

  Future<bool> _playVoiceFile(
    String wavPath, {
    required bool waitForCompletion,
  }) async {
    try {
      await _tts.stop().timeout(_ttsCallTimeout);
    } catch (_) {}
    _ttsSpeaking = false;
    try {
      final env = await computeWavVisemeEnvelope(wavPath);
      await _voicePlayer.stop();
      await _voicePlayer.setFilePath(wavPath);
      await _voicePlayer.setVolume(1.0);
      _playerSpeaking = true;
      _syncSpeakingFlag(envelope: env, frameMs: 33);
      if (waitForCompletion) {
        final playDone = _voicePlayer.playerStateStream.firstWhere(
          (s) => s.processingState == ProcessingState.completed,
        );
        unawaited(_voicePlayer.play());
        await playDone.timeout(
          _maxSpeechWait,
          onTimeout: () => _voicePlayer.playerState,
        );
        _playerSpeaking = false;
        _syncSpeakingFlag();
      } else {
        unawaited(_voicePlayer.play());
      }
      return true;
    } catch (e) {
      _lastTtsError = e.toString();
      _playerSpeaking = false;
      _syncSpeakingFlag();
      return false;
    }
  }

  /// Strict single-voice speaker: guarantees the selected [voice] NEVER mixes
  /// two different speakers/engines for the same character when
  /// [strictVoiceLock] is `true`:
  /// - Studio voices (`vn_*`): ONLY bundled clips under `voice.studioPersonaId`
  ///   (exact match -> same-voice trigger clip). NEVER jumps to ONNX/Google TTS.
  /// - Pure ONNX voices (`onnx_*`): ONLY `voice.onnxPackId`.
  /// - VoxCPM2 audition samples: ONLY `voice.previewAssetPath`.
  Future<bool> speakWithVoice({
    required String text,
    required VoiceProfile voice,
    required String personaId,
    String triggerReason = 'tap_random',
    String? preferredVariant,
    bool strictVoiceLock = true,
    bool allowTriggerFallback = true,
    double? customRate,
    double? customPitch,
    bool waitForCompletion = false,
  }) async {
    if (text.trim().isEmpty) return false;
    _lastTtsError = null;
    await _configureAudioSession();
    await clipRegistry.ensureLoaded();

    final catCue = VoiceClipRegistry.catSfxCueForVoice(
      voice: voice,
      text: text,
    );
    if (catCue != null) {
      unawaited(playCozySfx(catCue));
    }

    // Priority 1: Studio clip strictly belonging to `voice.studioPersonaId`.
    if (voice.studioPersonaId != null) {
      final studioAsset = clipRegistry.findClipForVoice(
        voice,
        text: text,
        triggerReason: triggerReason,
        preferredVariant: preferredVariant,
        allowTriggerFallback: strictVoiceLock ? allowTriggerFallback : false,
      );
      if (studioAsset != null) {
        return _playVoiceAsset(
          studioAsset,
          waitForCompletion: waitForCompletion,
        );
      }
      // Strict Voice Lock for Studio voices: NEVER fall through to a different
      // speaker (ONNX Altotram/VAIS/DiemDam/TramVang or device FlutterTts)!
      if (strictVoiceLock) {
        unawaited(playCozySfx('assets/audio/sfx/bubble_pop.wav'));
        return false;
      }
    }

    // VoxCPM2 sample voice under strict lock: never mix with ONNX or device TTS.
    if (voice.isAuditionSampleOnly && strictVoiceLock) {
      if (voice.previewAssetPath != null && voice.previewAssetPath!.isNotEmpty) {
        return _playVoiceAsset(
          voice.previewAssetPath!,
          waitForCompletion: waitForCompletion,
        );
      }
      unawaited(playCozySfx('assets/audio/sfx/bubble_pop.wav'));
      return false;
    }

    // Priority 2: Paired `sherpa_onnx` dynamic model (`voice.onnxPackId`).
    final installed = await offlineAiVoice.installedPackIds();
    final chosenPackId = OfflineAiVoiceService.selectPackForVoice(
      voice,
      installed,
      strictLock: strictVoiceLock,
    );
    if (chosenPackId != null) {
      final wavPath = await offlineAiVoice.synthesizeToWavFile(
        text: text,
        personaId: voice.studioPersonaId ?? personaId,
        personaSpeechRate: customRate ?? voice.speechRate,
        packIdOverride: chosenPackId,
      );
      if (wavPath != null) {
        return _playVoiceFile(
          wavPath,
          waitForCompletion: waitForCompletion,
        );
      }
    }

    // Priority 3 (unlocked fallback): same-voice Studio clip if available.
    if (voice.studioPersonaId != null && allowTriggerFallback) {
      final sameVoiceClip = clipRegistry.findTriggerClipForStudioPersona(
        studioPersonaId: voice.studioPersonaId!,
        triggerReason: triggerReason,
        preferredVariant: preferredVariant,
      );
      if (sameVoiceClip != null) {
        return _playVoiceAsset(
          sameVoiceClip.asset,
          waitForCompletion: waitForCompletion,
        );
      }
    }

    if (voice.isAuditionSampleOnly && voice.previewAssetPath != null) {
      return _playVoiceAsset(
        voice.previewAssetPath!,
        waitForCompletion: waitForCompletion,
      );
    }

    if (strictVoiceLock) {
      unawaited(playCozySfx('assets/audio/sfx/bubble_pop.wav'));
      return false;
    }

    // Priority 4 (only when user turned OFF Strict Voice Lock): gender-matched system TTS.
    return _speakSystemTtsFallback(
      text: text,
      voiceGender: voice.gender,
      rate: customRate ?? voice.speechRate,
      pitch: customPitch ?? voice.speechPitch,
      waitForCompletion: waitForCompletion,
    );
  }

  Future<bool> _speakSystemTtsFallback({
    required String text,
    required String voiceGender,
    required double rate,
    required double pitch,
    required bool waitForCompletion,
  }) async {
    final ready = await ensureTtsReady();
    Completer<void>? completer;
    try {
      _completeActiveSpeech();
      await _voicePlayer.stop();
      _playerSpeaking = false;
      await _tts.stop().timeout(_ttsCallTimeout);
      await _tts.setLanguage(_activeLocale).timeout(_ttsCallTimeout);

      final chosenVoice = pickInstalledLocalViVoice(
        _viVoices,
        voiceGender: voiceGender,
      );
      if (chosenVoice != null) {
        try {
          await _tts.setVoice(chosenVoice).timeout(_ttsCallTimeout);
        } catch (_) {}
      }

      await _tts.setSpeechRate(rate).timeout(_ttsCallTimeout);
      await _tts.setPitch(pitch).timeout(_ttsCallTimeout);
      await _tts.setVolume(1.0).timeout(_ttsCallTimeout);

      if (waitForCompletion) {
        completer = Completer<void>();
        _speechCompleter = completer;
      }

      final speakText = OfflineAiVoiceService.sanitizeTextForTts(text);
      _ttsSpeaking = true;
      _syncSpeakingFlag();
      final res = await _tts
          .speak(speakText.isEmpty ? text : speakText)
          .timeout(_ttsCallTimeout);
      if (res != 1) {
        _ttsSpeaking = false;
        _syncSpeakingFlag();
      }
      if (waitForCompletion && completer != null) {
        if (res == 1) {
          await completer.future.timeout(
            _maxSpeechWait,
            onTimeout: () {
              _ttsSpeaking = false;
              _syncSpeakingFlag();
              _completeActiveSpeech();
            },
          );
        } else {
          _completeActiveSpeech();
        }
      }
      return res == 1 || (ready && _lastTtsError == null);
    } catch (e) {
      _lastTtsError = e.toString();
      _ttsSpeaking = false;
      _syncSpeakingFlag();
      _completeActiveSpeech();
      return false;
    }
  }

  /// Plays a synthesized local WAV file cleanly on the dedicated voice player.
  Future<bool> playLocalWavFile(String wavPath) async {
    await _configureAudioSession();
    try {
      await _tts.stop().timeout(_ttsCallTimeout);
    } catch (_) {}
    _ttsSpeaking = false;
    try {
      final env = await computeWavVisemeEnvelope(wavPath);
      await _voicePlayer.stop();
      await _voicePlayer.setFilePath(wavPath);
      await _voicePlayer.setVolume(1.0);
      _playerSpeaking = true;
      _syncSpeakingFlag(envelope: env, frameMs: 33);
      unawaited(_voicePlayer.play());
      return true;
    } catch (e) {
      _lastTtsError = e.toString();
      _playerSpeaking = false;
      _syncSpeakingFlag();
      return false;
    }
  }

  /// Plays a bundled studio voice preview clip for [personaId] (plus cat SFX for Mochi).
  Future<bool> playStudioSample(String personaId) async {
    await _configureAudioSession();
    await clipRegistry.ensureLoaded();
    final sample = clipRegistry.sampleClipForPersona(personaId);
    if (sample == null) return false;
    final cue = personaId == 'mochi_cat' ? 'assets/audio/sfx/cat_meow.wav' : null;
    if (cue != null) {
      unawaited(playCozySfx(cue));
      await Future<void>.delayed(const Duration(milliseconds: 280));
    }
    return playAssetFile(sample.asset);
  }

  Future<bool> speakPersonaLine({
    required String text,
    required String personaId,
    double? customRate,
    double? customPitch,
    bool waitForCompletion = false,
  }) async {
    if (text.trim().isEmpty) return false;
    _lastTtsError = null;
    await _configureAudioSession();
    await clipRegistry.ensureLoaded();
    final persona = builtinPersonas.firstWhere(
      (p) => p.id == personaId,
      orElse: () => builtinPersonas.first,
    );

    // Subtle cat meow / purr SFX cue for Mèo Mochi Hoàng Thượng.
    final catCue = VoiceClipRegistry.catSfxCueForText(
      personaId: personaId,
      text: text,
    );
    if (catCue != null) {
      unawaited(playCozySfx(catCue));
    }

    // Priority 1: Bundled expressive studio voice clip (VieNeu-TTS v3 Turbo).
    // Instant 0ms synthesis, 5 distinct character voices, natural breathing & prosody.
    final studioAsset = clipRegistry.findClipAsset(
      personaId: personaId,
      text: text,
    );
    if (studioAsset != null) {
      try {
        await _tts.stop().timeout(_ttsCallTimeout);
      } catch (_) {}
      try {
        await _voicePlayer.stop();
        await _voicePlayer.setAsset(studioAsset);
        await _voicePlayer.setVolume(1.0);
        if (waitForCompletion) {
          final playDone = _voicePlayer.playerStateStream.firstWhere(
            (s) => s.processingState == ProcessingState.completed,
          );
          unawaited(_voicePlayer.play());
          await playDone.timeout(
            _maxSpeechWait,
            onTimeout: () => _voicePlayer.playerState,
          );
        } else {
          unawaited(_voicePlayer.play());
        }
        return true;
      } catch (e) {
        _lastTtsError = e.toString();
      }
    }

    // Priority 2: Built-in multi-voice offline Vietnamese AI TTS (sherpa_onnx 2.0.4).
    // Handles dynamic counts, custom nicknames, and To-do titles with per-persona voice.
    if (await offlineAiVoice.isModelInstalled()) {
      try {
        await _tts.stop().timeout(_ttsCallTimeout);
      } catch (_) {}
      final wavPath = await offlineAiVoice.synthesizeToWavFile(
        text: text,
        personaId: personaId,
        personaSpeechRate: customRate,
      );
      if (wavPath != null) {
        try {
          await _voicePlayer.stop();
          await _voicePlayer.setFilePath(wavPath);
          await _voicePlayer.setVolume(1.0);
          if (waitForCompletion) {
            final playDone = _voicePlayer.playerStateStream.firstWhere(
              (s) => s.processingState == ProcessingState.completed,
            );
            unawaited(_voicePlayer.play());
            await playDone.timeout(
              _maxSpeechWait,
              onTimeout: () => _voicePlayer.playerState,
            );
          } else {
            unawaited(_voicePlayer.play());
          }
          return true;
        } catch (e) {
          _lastTtsError = e.toString();
        }
      }
    }

    // Priority 3: Fallback to Android/iOS system TTS.
    final ready = await ensureTtsReady();

    Completer<void>? completer;
    try {
      _completeActiveSpeech();
      await _voicePlayer.stop();
      await _tts.stop().timeout(_ttsCallTimeout);
      await _tts.setLanguage(_activeLocale).timeout(_ttsCallTimeout);

      final chosenVoice = pickInstalledLocalViVoice(
        _viVoices,
        voiceGender: persona.voiceGender,
      );
      if (chosenVoice != null) {
        try {
          await _tts.setVoice(chosenVoice).timeout(_ttsCallTimeout);
        } catch (_) {}
      }

      await _tts
          .setSpeechRate(customRate ?? persona.speechRate)
          .timeout(_ttsCallTimeout);
      await _tts
          .setPitch(customPitch ?? persona.speechPitch)
          .timeout(_ttsCallTimeout);
      await _tts.setVolume(1.0).timeout(_ttsCallTimeout);

      if (waitForCompletion) {
        completer = Completer<void>();
        _speechCompleter = completer;
      }

      final speakText = OfflineAiVoiceService.sanitizeTextForTts(text);
      final res = await _tts.speak(speakText.isEmpty ? text : speakText).timeout(_ttsCallTimeout);
      if (waitForCompletion && completer != null) {
        if (res == 1) {
          await completer.future.timeout(
            _maxSpeechWait,
            onTimeout: () => _completeActiveSpeech(),
          );
        } else {
          _completeActiveSpeech();
        }
      }
      return res == 1 || (ready && _lastTtsError == null);
    } catch (e) {
      _lastTtsError = e.toString();
      _completeActiveSpeech();
      return false;
    }
  }

  Future<TtsDiagnosticReport> inspectTtsStatus({
    String personaId = 'gentle_female',
  }) async {
    _lastTtsError = null;
    await clipRegistry.ensureLoaded();
    final installedIds = await offlineAiVoice.installedPackIds();
    final studioMeta = VoiceClipRegistry.metaForPersona(personaId);
    if (installedIds.isNotEmpty) {
      await offlineAiVoice.refreshStatus();
      final chosenId =
          OfflineAiVoiceService.selectPackForPersona(personaId, installedIds)!;
      final chosenPack = OfflineAiVoiceService.packById(chosenId);
      return TtsDiagnosticReport(
        isInitialized: true,
        hasVietnamese: true,
        engineName: 'VieNeu Studio + sherpa_onnx (${installedIds.length} gói)',
        selectedVoice: '${studioMeta.studioVoiceName} / ${chosenPack.displayName}',
        availableViVoiceCount: installedIds.length,
        message:
            'Sẵn sàng giọng biểu cảm Studio (${clipRegistry.clipCount} clip) cho 5 nhân vật + giọng đọc động ${chosenPack.displayName} cho To-do & ngày giờ!',
      );
    }

    _ttsReady = false;
    final ready = await ensureTtsReady();
    final persona = builtinPersonas.firstWhere(
      (p) => p.id == personaId,
      orElse: () => builtinPersonas.first,
    );
    final chosen = pickInstalledLocalViVoice(
      _viVoices,
      voiceGender: persona.voiceGender,
    );
    final hasLocalVi = _viVoices.isNotEmpty;
    final engineLabel =
        _activeEngine.isEmpty ? 'Hệ thống mặc định' : _activeEngine;
    final baseMsg = hasLocalVi
        ? '5 nhân vật đã có sẵn ${clipRegistry.clipCount} clip giọng Studio (VieNeu-TTS v3 Turbo). Ngoài ra máy có ${_viVoices.length} giọng tiếng Việt hệ thống để đọc To-do. Tải thêm gói sherpa_onnx bên dưới để có đủ giọng Nam/Nữ trầm ấm riêng từng nhân vật.'
        : '5 nhân vật đã có sẵn ${clipRegistry.clipCount} clip giọng Studio (VieNeu-TTS v3 Turbo) hoạt động ngay offline! Để đọc luôn tiêu đề To-do, ngày tháng & tên riêng bằng đúng giọng nhân vật (không cần Google TTS), hãy tải gói sherpa_onnx bên dưới.';
    final errSuffix = _lastTtsError != null ? ' (Chi tiết: $_lastTtsError)' : '';
    return TtsDiagnosticReport(
      isInitialized: ready,
      hasVietnamese: hasLocalVi,
      engineName: engineLabel,
      selectedVoice: chosen?['name'] ?? 'Chưa có giọng vi-VN',
      availableViVoiceCount: _viVoices.length,
      message: '$baseMsg$errSuffix',
    );
  }

  Future<TtsDiagnosticReport> speakDiagnosticSample({
    required String personaId,
    required String sampleText,
    VoiceProfile? voiceProfile,
    bool strictVoiceLock = true,
  }) async {
    final report = await inspectTtsStatus(personaId: personaId);
    final effectiveVoice =
        voiceProfile ?? voiceProfileById(defaultVoiceIdForPersona(personaId));
    final spoken = await speakWithVoice(
      text: sampleText,
      voice: effectiveVoice,
      personaId: personaId,
      triggerReason: 'tap_random',
      strictVoiceLock: strictVoiceLock,
      waitForCompletion: false,
    );
    final statusMsg = spoken
        ? '${report.message} Đã phát thử đúng giọng ${effectiveVoice.shortName}.'
        : '${report.message}${_lastTtsError != null ? ' (Không phát được: $_lastTtsError)' : ' Không phát được âm thanh thử.'}';
    return TtsDiagnosticReport(
      isInitialized: report.isInitialized,
      hasVietnamese: report.hasVietnamese && _lastTtsError == null,
      engineName: report.engineName,
      selectedVoice: effectiveVoice.displayName,
      availableViVoiceCount: report.availableViVoiceCount,
      message: statusMsg,
    );
  }

  /// Plays the 3-layer Morning Briefing:
  /// Lo-fi ducked BGM (14%) + Greeting + Dynamic Date & Top 1-3 To-dos + Closing.
  Future<void> playMorningBriefing({
    required String greeting,
    required List<Todo> topTodos,
    required String closing,
    required String personaId,
    required bool soundEnabled,
    VoiceProfile? voiceProfile,
    bool strictVoiceLock = true,
    String userPronoun = 'bạn',
    required void Function(String currentSubtitle) onSubtitle,
    required VoidCallback onCompleted,
  }) async {
    _isBriefingPlaying = true;
    await _configureAudioSession();
    final effectiveVoice =
        voiceProfile ?? voiceProfileById(defaultVoiceIdForPersona(personaId));

    try {
      if (soundEnabled) {
        await _bgmPlayer.setAsset('assets/audio/bgm/cozy_lofi_pad.wav');
        await _bgmPlayer.setLoopMode(LoopMode.one);
        await _bgmPlayer.setVolume(0.14);
        unawaited(_bgmPlayer.play());
      }

      if (!_isBriefingPlaying) return;
      onSubtitle(greeting);
      if (soundEnabled) {
        await speakWithVoice(
          text: greeting,
          voice: effectiveVoice,
          personaId: personaId,
          triggerReason: 'morning_greeting',
          strictVoiceLock: strictVoiceLock,
          waitForCompletion: true,
        );
      } else {
        await Future<void>.delayed(const Duration(seconds: 4));
      }

      if (!_isBriefingPlaying) return;
      final todoText = buildTodayTodoSpeech(
        topTodos,
        userPronoun: userPronoun,
      );
      onSubtitle(todoText);
      if (soundEnabled) {
        final spokeTodo = await speakWithVoice(
          text: todoText,
          voice: effectiveVoice,
          personaId: personaId,
          triggerReason: 'morning_briefing_todo',
          strictVoiceLock: strictVoiceLock,
          allowTriggerFallback: false,
          waitForCompletion: true,
        );
        if (!spokeTodo) {
          // Hold subtitle smoothly so locked Studio voices never jump to a
          // second speaker mid-briefing.
          await Future<void>.delayed(const Duration(seconds: 4));
        }
      } else {
        await Future<void>.delayed(const Duration(seconds: 4));
      }

      if (!_isBriefingPlaying) return;
      onSubtitle(closing);
      if (soundEnabled) {
        await speakWithVoice(
          text: closing,
          voice: effectiveVoice,
          personaId: personaId,
          triggerReason: 'closing',
          strictVoiceLock: strictVoiceLock,
          waitForCompletion: true,
        );
      } else {
        await Future<void>.delayed(const Duration(seconds: 3));
      }
    } finally {
      await stopAll();
      onCompleted();
    }
  }

  /// Starts a soft looping stereo BGM track (bundled `.m4a` or user's local file).
  Future<bool> startRadioBgm({
    required String assetPath,
    String? customFilePath,
    double volume = 0.24,
  }) async {
    await _configureAudioSession();
    try {
      await _bgmPlayer.stop();
      if (customFilePath != null &&
          customFilePath.trim().isNotEmpty &&
          await File(customFilePath).exists()) {
        await _bgmPlayer.setFilePath(customFilePath);
      } else {
        await _bgmPlayer.setAsset(assetPath);
      }
      await _bgmPlayer.setLoopMode(LoopMode.one);
      await _bgmPlayer.setVolume(volume.clamp(0.0, 0.7));
      unawaited(_bgmPlayer.play());
      return true;
    } catch (e) {
      _lastTtsError = e.toString();
      return false;
    }
  }

  Future<void> setRadioBgmVolume(double volume) async {
    try {
      await _bgmPlayer.setVolume(volume.clamp(0.0, 0.7));
    } catch (_) {}
  }

  Future<void> stopRadioBgm() async {
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }

  /// Plays a continuous 20-28s Motivational Mini-Radio episode with cozy looping
  /// stereo BGM and millisecond-exact subtitle sync driven directly by
  /// `_voicePlayer.positionStream` (zero polling jank, zero full-screen rebuilds).
  Future<void> playRadioEpisode({
    required RadioEpisode episode,
    required String personaId,
    required VoiceProfile voiceProfile,
    required bool strictVoiceLock,
    required bool soundEnabled,
    required String bgmAssetPath,
    String? customBgmPath,
    double bgmVolume = 0.24,
    String? preferredVariant,
    required VoidCallback onCompleted,
  }) async {
    await stopAll();
    _isRadioPlaying = true;
    radioCueIndexNotifier.value = 0;
    radioProgressNotifier.value = 0.0;
    radioSubtitleLinesNotifier.value = episode.lines;

    await _configureAudioSession();
    await clipRegistry.ensureLoaded();
    await radioRegistry.ensureLoaded();

    try {
      if (soundEnabled) {
        await startRadioBgm(
          assetPath: bgmAssetPath,
          customFilePath: customBgmPath,
          volume: bgmVolume,
        );
        // Warm 0.9s musical intro before voice enters (Morning Radio feel).
        await Future<void>.delayed(const Duration(milliseconds: 900));
      }
      if (!_isRadioPlaying) return;

      // Priority 1: Pre-rendered continuous 20-28s Studio Radio `.m4a` with
      // millisecond-exact sentence cues from `radio_manifest.json`.
      final studioEntry = soundEnabled
          ? radioRegistry.findEpisode(
              studioPersonaId: voiceProfile.studioPersonaId,
              episodeId: episode.id,
              allowPersonaFallback: !strictVoiceLock,
            )
          : null;

      if (studioEntry != null) {
        final cueTexts = studioEntry.cues.isNotEmpty
            ? studioEntry.cues.map((c) => c.text).toList()
            : episode.lines;
        radioSubtitleLinesNotifier.value = cueTexts;
        final totalMs = studioEntry.durationMs > 0
            ? studioEntry.durationMs
            : 22000;

        await _radioPositionSub?.cancel();
        _radioPositionSub = _voicePlayer.positionStream.listen((pos) {
          if (!_isRadioPlaying) return;
          final ms = pos.inMilliseconds;
          final nextCue = studioEntry.cueIndexAt(ms);
          if (radioCueIndexNotifier.value != nextCue) {
            radioCueIndexNotifier.value = nextCue;
          }
          final nextFrac = (ms / totalMs).clamp(0.0, 0.99);
          if ((nextFrac - radioProgressNotifier.value).abs() >= 0.008) {
            radioProgressNotifier.value = nextFrac;
          }
        });

        await _playVoiceAsset(studioEntry.asset, waitForCompletion: true);
        await _radioPositionSub?.cancel();
        _radioPositionSub = null;
      } else if (soundEnabled &&
          voiceProfile.studioPersonaId == null &&
          !voiceProfile.isAuditionSampleOnly) {
        // Priority 2: Pure dynamic ONNX voice — synthesize full transcript into
        // ONE seamless WAV file so playback stays continuous with zero gaps!
        final installed = await offlineAiVoice.installedPackIds();
        final chosenPackId = OfflineAiVoiceService.selectPackForVoice(
          voiceProfile,
          installed,
          strictLock: strictVoiceLock,
        );
        final fullText = episode.lines.join(' ');
        final wavPath = chosenPackId != null
            ? await offlineAiVoice.synthesizeToWavFile(
                text: fullText,
                personaId: personaId,
                personaSpeechRate: voiceProfile.speechRate,
                packIdOverride: chosenPackId,
              )
            : null;
        if (wavPath != null && _isRadioPlaying) {
          final charTotals =
              episode.lines.map((l) => math.max(10, l.length)).toList();
          final allChars = charTotals.fold<int>(0, (s, v) => s + v);
          await _radioPositionSub?.cancel();
          _radioPositionSub = _voicePlayer.positionStream.listen((pos) {
            if (!_isRadioPlaying) return;
            final durMs = _voicePlayer.duration?.inMilliseconds ?? 22000;
            final frac = (pos.inMilliseconds / math.max(1, durMs)).clamp(0.0, 0.99);
            if ((frac - radioProgressNotifier.value).abs() >= 0.008) {
              radioProgressNotifier.value = frac;
            }
            var acc = 0.0;
            var cueIdx = episode.lines.length - 1;
            for (var i = 0; i < charTotals.length; i++) {
              acc += charTotals[i] / allChars;
              if (frac < acc) {
                cueIdx = i;
                break;
              }
            }
            if (radioCueIndexNotifier.value != cueIdx) {
              radioCueIndexNotifier.value = cueIdx;
            }
          });
          await _playVoiceFile(wavPath, waitForCompletion: true);
          await _radioPositionSub?.cancel();
          _radioPositionSub = null;
        } else {
          await _paceRadioSilently(episode.lines);
        }
      } else {
        // Silent / text-only reading pace (or audition sample with no full radio track).
        await _paceRadioSilently(episode.lines);
      }

      if (_isRadioPlaying) {
        final linesCount = radioSubtitleLinesNotifier.value.length;
        if (linesCount > 0) {
          radioCueIndexNotifier.value = linesCount - 1;
        }
        radioProgressNotifier.value = 1.0;
        // Gentle 1.8s BGM outro fade-out.
        if (soundEnabled) {
          for (var step = 5; step >= 1 && _isRadioPlaying; step--) {
            await setRadioBgmVolume(bgmVolume * (step / 6));
            await Future<void>.delayed(const Duration(milliseconds: 300));
          }
        }
      }
    } finally {
      await _radioPositionSub?.cancel();
      _radioPositionSub = null;
      await stopAll();
      onCompleted();
    }
  }

  Future<void> _paceRadioSilently(List<String> lines) async {
    final total = math.max(1, lines.length);
    for (var i = 0; i < lines.length && _isRadioPlaying; i++) {
      radioCueIndexNotifier.value = i;
      final wordCount =
          lines[i].split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
      final holdMs = (2800 + wordCount * 165).clamp(3600, 6200);
      const tickMs = 80;
      var elapsed = 0;
      while (elapsed < holdMs && _isRadioPlaying) {
        await Future<void>.delayed(const Duration(milliseconds: tickMs));
        elapsed += tickMs;
        final frac = ((i + elapsed / holdMs) / total).clamp(0.0, 0.99);
        radioProgressNotifier.value = frac;
      }
    }
  }

  static String buildTodayTodoSpeech(
    List<Todo> topTodos, {
    String userPronoun = 'bạn',
  }) {
    final now = DateTime.now();
    const weekdays = [
      '',
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];
    final datePart =
        'Hôm nay là ${weekdays[now.weekday]}, ngày ${now.day} tháng ${now.month}.';
    if (topTodos.isEmpty) {
      return '$datePart Hiện chưa có đầu việc nào được ghi chú, $userPronoun có thể tận hưởng buổi sáng nhẹ nhàng.';
    }
    final items = topTodos.take(3).map((t) => t.title).join(', ');
    return '$datePart Các việc quan trọng hôm nay gồm: $items.';
  }

  Future<void> stopAll() async {
    _isBriefingPlaying = false;
    _isRadioPlaying = false;
    await _radioPositionSub?.cancel();
    _radioPositionSub = null;
    _playerSpeaking = false;
    _ttsSpeaking = false;
    activePreviewVoiceIdNotifier.value = null;
    _syncSpeakingFlag();
    _completeActiveSpeech();
    try {
      await _voicePlayer.stop();
    } catch (_) {}
    try {
      await _tts.stop().timeout(_ttsCallTimeout);
    } catch (_) {}
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }

  void dispose() {
    _voicePlayerSub?.cancel();
    _radioPositionSub?.cancel();
    _completeActiveSpeech();
    isSpeakingNotifier.dispose();
    lipSyncNotifier.dispose();
    activePreviewVoiceIdNotifier.dispose();
    radioCueIndexNotifier.dispose();
    radioProgressNotifier.dispose();
    radioSubtitleLinesNotifier.dispose();
    _speakingController.close();
    _lipSyncController.close();
    _voicePlayer.dispose();
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    offlineAiVoice.dispose();
    try {
      _tts.stop();
    } catch (_) {}
  }
}
