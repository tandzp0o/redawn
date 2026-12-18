import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';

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
  AudioAgentService() {
    unawaited(ensureTtsReady());
  }

  // Disable just_audio auto interruption/session activation so short SFX &
  // ducked BGM never steal audio focus away from FlutterTts.
  final AudioPlayer _bgmPlayer = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: false,
  );
  final AudioPlayer _sfxPlayer = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: false,
  );
  final FlutterTts _tts = FlutterTts();

  Future<bool>? _initFuture;
  bool _ttsReady = false;
  bool _isBriefingPlaying = false;
  String _activeEngine = '';
  String _activeLocale = 'vi-VN';
  List<Map<String, String>> _viVoices = const [];

  bool get isBriefingPlaying => _isBriefingPlaying;

  Future<bool> ensureTtsReady() {
    if (_ttsReady) return Future.value(true);
    if (_initFuture != null) return _initFuture!;
    _initFuture = _performTtsInit().whenComplete(() {
      _initFuture = null;
    });
    return _initFuture!;
  }

  Future<bool> _performTtsInit() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        try {
          final enginesRaw = await _tts.getEngines;
          final engines = (enginesRaw is List)
              ? enginesRaw.map((e) => e.toString()).toList()
              : const <String>[];
          if (engines.contains('com.google.android.tts')) {
            await _tts.setEngine('com.google.android.tts');
            _activeEngine = 'com.google.android.tts';
          } else {
            final defEngine = await _tts.getDefaultEngine;
            _activeEngine = defEngine?.toString() ?? '';
          }
        } catch (_) {}

        try {
          await _tts.setQueueMode(0); // QUEUE_FLUSH so rapid taps never jam
        } catch (_) {}
      }

      await _tts.awaitSpeakCompletion(true);

      bool viAvailable = false;
      try {
        final okViVn = await _tts.isLanguageAvailable('vi-VN');
        if (okViVn == true || okViVn == 1) {
          _activeLocale = 'vi-VN';
          viAvailable = true;
        } else {
          final okVi = await _tts.isLanguageAvailable('vi');
          if (okVi == true || okVi == 1) {
            _activeLocale = 'vi';
            viAvailable = true;
          }
        }
      } catch (_) {}

      await _tts.setLanguage(_activeLocale);

      try {
        final rawVoices = await _tts.getVoices;
        if (rawVoices is List) {
          final parsed = <Map<String, String>>[];
          for (final item in rawVoices) {
            if (item is Map) {
              final name = item['name']?.toString() ?? '';
              final locale = item['locale']?.toString() ?? '';
              if (name.isNotEmpty &&
                  locale.toLowerCase().startsWith('vi')) {
                parsed.add({
                  'name': name,
                  'locale': locale,
                  'gender': item['gender']?.toString() ?? '',
                });
              }
            }
          }
          _viVoices = parsed;
        }
      } catch (_) {}

      _ttsReady = viAvailable || _viVoices.isNotEmpty;
      return _ttsReady;
    } catch (_) {
      _ttsReady = false;
      return false;
    }
  }

  Map<String, String>? _pickVoiceForGender(String voiceGender) {
    if (_viVoices.isEmpty) return null;
    final wantMale = voiceGender.toLowerCase() == 'male';
    for (final v in _viVoices) {
      final g = v['gender']!.toLowerCase();
      final n = v['name']!.toLowerCase();
      if (wantMale) {
        if (g.contains('male') && !g.contains('female')) {
          return {'name': v['name']!, 'locale': v['locale']!};
        }
        // Google Android TTS Vietnamese male voices commonly use -vic/-vid/-vif
        if (n.contains('-vic') || n.contains('-vid') || n.contains('male')) {
          return {'name': v['name']!, 'locale': v['locale']!};
        }
      } else {
        if (g.contains('female')) {
          return {'name': v['name']!, 'locale': v['locale']!};
        }
        if (n.contains('-via') || n.contains('-vie') || n.contains('female')) {
          return {'name': v['name']!, 'locale': v['locale']!};
        }
      }
    }
    final first = _viVoices.first;
    return {'name': first['name']!, 'locale': first['locale']!};
  }

  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(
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
      );
      await session.setActive(true);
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
        final session = await AudioSession.instance;
        final devices = await session.getDevices();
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
  }) async {
    if (text.trim().isEmpty) return false;
    final ready = await ensureTtsReady();
    await _configureAudioSession();
    final persona = builtinPersonas.firstWhere(
      (p) => p.id == personaId,
      orElse: () => builtinPersonas.first,
    );
    try {
      await _tts.stop();
      await _tts.setLanguage(_activeLocale);
      final chosenVoice = _pickVoiceForGender(persona.voiceGender);
      if (chosenVoice != null) {
        try {
          await _tts.setVoice(chosenVoice);
        } catch (_) {}
      }
      await _tts.setSpeechRate(customRate ?? persona.speechRate);
      await _tts.setPitch(customPitch ?? persona.speechPitch);
      await _tts.setVolume(1.0);
      final res = await _tts.speak(text);
      return ready || res == 1;
    } catch (_) {
      return false;
    }
  }

  Future<TtsDiagnosticReport> inspectTtsStatus({
    String personaId = 'gentle_female',
  }) async {
    _ttsReady = false;
    final ready = await ensureTtsReady();
    final persona = builtinPersonas.firstWhere(
      (p) => p.id == personaId,
      orElse: () => builtinPersonas.first,
    );
    final chosen = _pickVoiceForGender(persona.voiceGender);
    final hasVi = _viVoices.isNotEmpty || ready;
    final msg = hasVi
        ? 'Sẵn sàng giọng tiếng Việt (${_viVoices.length} giọng${_activeEngine.isNotEmpty ? ', $_activeEngine' : ''}).'
        : 'Chưa phát hiện gói giọng đọc tiếng Việt (vi-VN) trên máy. Hãy cài/bật "Nhận dạng & Tổng hợp lời nói của Google" trong Cài đặt Android → Ngôn ngữ & Nhập liệu → Chuyển văn bản thành giọng nói.';
    return TtsDiagnosticReport(
      isInitialized: ready,
      hasVietnamese: hasVi,
      engineName: _activeEngine.isEmpty ? 'Hệ thống mặc định' : _activeEngine,
      selectedVoice: chosen?['name'] ?? 'Mặc định ($_activeLocale)',
      availableViVoiceCount: _viVoices.length,
      message: msg,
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
    );
    return TtsDiagnosticReport(
      isInitialized: report.isInitialized,
      hasVietnamese: report.hasVietnamese || spoken,
      engineName: report.engineName,
      selectedVoice: report.selectedVoice,
      availableViVoiceCount: report.availableViVoiceCount,
      message: spoken
          ? '${report.message} Đã phát thử câu thoại mẫu.'
          : report.message,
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
        await speakPersonaLine(text: greeting, personaId: personaId);
      } else {
        await Future<void>.delayed(const Duration(seconds: 4));
      }

      if (!_isBriefingPlaying) return;
      final todoText = buildTodayTodoSpeech(topTodos);
      onSubtitle(todoText);
      if (soundEnabled) {
        await speakPersonaLine(text: todoText, personaId: personaId);
      } else {
        await Future<void>.delayed(const Duration(seconds: 4));
      }

      if (!_isBriefingPlaying) return;
      onSubtitle(closing);
      if (soundEnabled) {
        await speakPersonaLine(text: closing, personaId: personaId);
      } else {
        await Future<void>.delayed(const Duration(seconds: 3));
      }
    } finally {
      await stopAll();
      onCompleted();
    }
  }

  static String buildTodayTodoSpeech(List<Todo> topTodos) {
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
      return '$datePart Hiện chưa có đầu việc nào được ghi chú, bạn có thể tận hưởng buổi sáng nhẹ nhàng.';
    }
    final items = topTodos.take(3).map((t) => t.title).join(', ');
    return '$datePart Các việc quan trọng hôm nay gồm: $items.';
  }

  Future<void> stopAll() async {
    _isBriefingPlaying = false;
    try {
      await _tts.stop();
    } catch (_) {}
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }

  void dispose() {
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    _tts.stop();
  }
}
