import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';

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
  AudioAgentService({OfflineAiVoiceService? offlineAiVoice})
      : offlineAiVoice = offlineAiVoice ?? OfflineAiVoiceService() {
    _tts.setCompletionHandler(() {
      _completeActiveSpeech();
    });
    _tts.setCancelHandler(() {
      _completeActiveSpeech();
    });
    _tts.setErrorHandler((msg) {
      _lastTtsError = msg?.toString() ?? 'Unknown TTS error';
      _completeActiveSpeech();
    });
    unawaited(ensureTtsReady());
  }

  final OfflineAiVoiceService offlineAiVoice;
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
  bool _ttsReady = false;
  bool _isBriefingPlaying = false;
  String _activeEngine = '';
  String _activeLocale = 'vi-VN';
  String? _lastTtsError;
  List<Map<String, String>> _viVoices = const [];

  bool get isBriefingPlaying => _isBriefingPlaying;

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
    final persona = builtinPersonas.firstWhere(
      (p) => p.id == personaId,
      orElse: () => builtinPersonas.first,
    );

    // Priority 1: Built-in offline Vietnamese AI voice (sherpa_onnx Piper VITS).
    // Works on every device including China-ROM Android without Google TTS.
    if (await offlineAiVoice.isModelInstalled()) {
      try {
        await _tts.stop().timeout(_ttsCallTimeout);
      } catch (_) {}
      final wavPath = await offlineAiVoice.synthesizeToWavFile(
        text: text,
        personaSpeechRate: customRate ?? persona.speechRate,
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
            await playDone.timeout(_maxSpeechWait, onTimeout: () => _voicePlayer.playerState);
          } else {
            unawaited(_voicePlayer.play());
          }
          return true;
        } catch (e) {
          _lastTtsError = e.toString();
        }
      }
    }

    // Priority 2: Fallback to Android/iOS system TTS.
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

      final res = await _tts.speak(text).timeout(_ttsCallTimeout);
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
    if (await offlineAiVoice.isModelInstalled()) {
      await offlineAiVoice.refreshStatus();
      return const TtsDiagnosticReport(
        isInitialized: true,
        hasVietnamese: true,
        engineName: 'sherpa_onnx (Offline AI)',
        selectedVoice: 'Piper VITS vi_VN-vais1000-medium-int8',
        availableViVoiceCount: 1,
        message:
            'Đã sẵn sàng giọng AI tiếng Việt offline tích hợp sẵn trong app — hoạt động trên mọi máy kể cả ROM nội địa không có Google!',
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
        ? 'Sẵn sàng giọng tiếng Việt hệ thống (${_viVoices.length} giọng offline, engine: $engineLabel). Bạn vẫn có thể tải gói giọng AI (~22 MB) để nghe tự nhiên hơn.'
        : 'Máy chưa có giọng đọc tiếng Việt offline (thường gặp ở ROM nội địa). Bấm nút "Tải giọng AI tiếng Việt (~22 MB)" ngay bên dưới để tải và dùng luôn trong app — không cần Google TTS!';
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
  }) async {
    final report = await inspectTtsStatus(personaId: personaId);
    final spoken = await speakPersonaLine(
      text: sampleText,
      personaId: personaId,
      waitForCompletion: false,
    );
    final statusMsg = spoken
        ? '${report.message} Đã gửi lệnh phát thử câu thoại mẫu.'
        : '${report.message}${_lastTtsError != null ? ' (Không phát được: $_lastTtsError)' : ' Không phát được âm thanh thử.'}';
    return TtsDiagnosticReport(
      isInitialized: report.isInitialized,
      hasVietnamese: report.hasVietnamese && _lastTtsError == null,
      engineName: report.engineName,
      selectedVoice: report.selectedVoice,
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
    String userPronoun = 'bạn',
    required void Function(String currentSubtitle) onSubtitle,
    required VoidCallback onCompleted,
  }) async {
    _isBriefingPlaying = true;
    await _configureAudioSession();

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
        await speakPersonaLine(
          text: greeting,
          personaId: personaId,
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
        await speakPersonaLine(
          text: todoText,
          personaId: personaId,
          waitForCompletion: true,
        );
      } else {
        await Future<void>.delayed(const Duration(seconds: 4));
      }

      if (!_isBriefingPlaying) return;
      onSubtitle(closing);
      if (soundEnabled) {
        await speakPersonaLine(
          text: closing,
          personaId: personaId,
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
    _completeActiveSpeech();
    _voicePlayer.dispose();
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    offlineAiVoice.dispose();
    try {
      _tts.stop();
    } catch (_) {}
  }
}
