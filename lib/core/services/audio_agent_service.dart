import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';

enum EffectiveOutputMode { textOnly, soundOnly, both }

class AudioAgentService {
  AudioAgentService() {
    _initTts();
  }

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  bool _ttsInitialized = false;
  bool _isBriefingPlaying = false;

  bool get isBriefingPlaying => _isBriefingPlaying;

  Future<void> _initTts() async {
    if (_ttsInitialized) return;
    try {
      await _tts.setLanguage('vi-VN');
      await _tts.awaitSpeakCompletion(true);
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _tts.setQueueMode(1);
      }
      _ttsInitialized = true;
    } catch (_) {}
  }

  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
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
        // Note: without platform-specific ringer-mode channel, we preserve user choice
        // when headset is connected and keep normal playback otherwise.
        if (hasHeadset) return parsed;
      } catch (_) {}
    }
    return parsed;
  }

  Future<void> playCozySfx(String assetPath) async {
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setAsset(assetPath);
      await _sfxPlayer.setVolume(0.55);
      await _sfxPlayer.play();
    } catch (_) {}
  }

  Future<void> speakPersonaLine({
    required String text,
    required String personaId,
    double? customRate,
    double? customPitch,
  }) async {
    await _initTts();
    await _configureAudioSession();
    final persona = builtinPersonas.firstWhere(
      (p) => p.id == personaId,
      orElse: () => builtinPersonas.first,
    );
    try {
      await _tts.stop();
      await _tts.setSpeechRate(customRate ?? persona.speechRate);
      await _tts.setPitch(customPitch ?? persona.speechPitch);
      await _tts.setVolume(1.0);
      await _tts.speak(text);
    } catch (_) {}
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
