import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/adapters/companion_display_adapter.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/overlay/widgets/comic_speech_bubble.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';

enum _OverlayMode { idle, bubble, menu }

/// Standalone lightweight Flutter app for Android's overlay isolate.
/// Never accesses Drift SQLite directly; communicates via shareData/overlayListener.
class OverlayPetApp extends StatefulWidget {
  const OverlayPetApp({super.key});

  @override
  State<OverlayPetApp> createState() => _OverlayPetAppState();
}

class _OverlayPetAppState extends State<OverlayPetApp> {
  static const MethodChannel _launcherChannel =
      MethodChannel('com.redawn.app/launcher');

  final Random _rng = Random();
  final VoiceClipRegistry _clipRegistry = VoiceClipRegistry();
  final AudioPlayer _overlayPlayer = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: false,
  );
  final AudioPlayer _overlaySfxPlayer = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: false,
  );
  StreamSubscription<dynamic>? _sub;
  StreamSubscription<PlayerState>? _playerSub;
  Timer? _collapseTimer;
  Timer? _fallbackTimer;
  Timer? _focusTimer;
  FlutterTts? _localTts;
  bool _localTtsReady = false;
  bool _overlayAudioSessionReady = false;
  List<Map<String, String>> _overlayViVoices = const [];

  CompanionBubblePayload? _payload;
  List<OverlayTodoItem> _cachedTodos = const [];
  _OverlayMode _mode = _OverlayMode.idle;
  int _menuTab = 0; // 0 = Tiện ích, 1 = Việc
  bool _showMoodPicker = false;
  bool _isLoved = false;
  bool _soundEnabled = true;
  bool _isSpeaking = false;
  String _lipSyncEnvelope = '';
  int _lipSyncFrameMs = 33;
  int _lipSyncStartedAtMs = 0;
  int _payloadEpoch = 0;

  // Built-in Focus timer inside overlay
  int _focusRemainingSec = 0;
  bool _focusRunning = false;
  bool _focusIsBreak = false;

  @override
  void initState() {
    super.initState();
    unawaited(_clipRegistry.ensureLoaded());
    _playerSub = _overlayPlayer.playerStateStream.listen((state) {
      final active = state.playing &&
          state.processingState != ProcessingState.completed &&
          state.processingState != ProcessingState.idle;
      if (!active && _isSpeaking && mounted) {
        setState(() {
          _isSpeaking = false;
          _lipSyncEnvelope = '';
          _lipSyncStartedAtMs = 0;
        });
      }
    });
    _sub = FlutterOverlayWindow.overlayListener.listen((raw) {
      try {
        final decoded = raw is String
            ? jsonDecode(raw) as Map<String, dynamic>
            : Map<String, dynamic>.from(raw as Map);
        if (decoded['type'] == 'bubble_payload') {
          final next = CompanionBubblePayload.fromJson(decoded);
          _applyPayload(next);
        } else if (decoded['type'] == 'sync_state') {
          final next = CompanionBubblePayload.fromJson(decoded);
          _applySilentStateSync(next);
        } else if (decoded['type'] == 'speaking_state') {
          final speaking = (decoded['isSpeaking'] as bool?) ?? false;
          final env = (decoded['envelope'] as String?) ?? '';
          final fMs = (decoded['frameMs'] as num?)?.toInt() ?? 33;
          final startMs = (decoded['startedAtMs'] as num?)?.toInt() ?? 0;
          // Do not clobber active local Overlay playback with idle echoes from Main.
          if (!speaking && _overlayPlayer.playing) {
            return;
          }
          if (mounted) {
            setState(() {
              _isSpeaking = speaking;
              _lipSyncEnvelope = speaking ? env : '';
              _lipSyncFrameMs = fMs;
              _lipSyncStartedAtMs = speaking ? startMs : 0;
            });
          }
        }
      } catch (_) {}
    });
  }

  void _applySilentStateSync(CompanionBubblePayload next) {
    if (!mounted) return;
    setState(() {
      _payload = _payload == null
          ? next
          : CompanionBubblePayload(
              interactionId: _payload!.interactionId,
              personaId: next.personaId,
              petId: next.petId,
              petImagePath: next.petImagePath,
              isCustomPetFile: next.isCustomPetFile,
              text: _payload!.text,
              triggerReason: _payload!.triggerReason,
              explanation: _payload!.explanation,
              bubbleBgHex: next.bubbleBgHex,
              bubbleBorderHex: next.bubbleBorderHex,
              bubbleTextHex: next.bubbleTextHex,
              primaryHex: next.primaryHex,
              bubbleBorderWidth: next.bubbleBorderWidth,
              bubbleFontFamily: next.bubbleFontFamily,
              edgeSide: next.edgeSide,
              overlaySize: next.overlaySize,
              overlayOpacity: next.overlayOpacity,
              microActionLabel: _payload!.microActionLabel,
              microActionType: _payload!.microActionType,
              autoHideSeconds: next.autoHideSeconds,
              showBubble: _payload!.showBubble,
              personaName: next.personaName,
              petName: next.petName,
              soundEnabled: next.soundEnabled,
              speechRate: next.speechRate,
              speechPitch: next.speechPitch,
              voiceGender: next.voiceGender,
              voiceId: next.voiceId,
              voiceName: next.voiceName,
              strictVoiceLock: next.strictVoiceLock,
              studioPersonaId: next.studioPersonaId,
              preferredVariant: next.preferredVariant,
              audioAssetPath: next.audioAssetPath,
              sfxCuePath: next.sfxCuePath,
              playAudioInOverlay: false,
              animationStyle: next.animationStyle,
              talkSmallImagePath: next.talkSmallImagePath,
              talkMidImagePath: next.talkMidImagePath,
              talkImagePath: next.talkImagePath,
              blinkImagePath: next.blinkImagePath,
              waveImagePath: next.waveImagePath,
              winkImagePath: next.winkImagePath,
              lipSyncEnvelope: _lipSyncEnvelope,
              lipSyncFrameMs: _lipSyncFrameMs,
              lipSyncStartedAtMs: _lipSyncStartedAtMs,
              petMediaType: next.petMediaType,
              isSpeaking: _isSpeaking,
              topTodos: next.topTodos,
              fallbackLines: next.fallbackLines,
              focusDoneLine: next.focusDoneLine,
              overlayNotificationTitle: next.overlayNotificationTitle,
              overlayNotificationContent: next.overlayNotificationContent,
            );
      _cachedTodos = next.topTodos;
      _soundEnabled = next.soundEnabled;
    });
    if (_mode == _OverlayMode.idle) {
      unawaited(_resizeForCurrentMode());
    }
  }

  Future<void> _applyPayload(CompanionBubblePayload next) async {
    _payloadEpoch++;
    _fallbackTimer?.cancel();
    _collapseTimer?.cancel();

    final openBubble = next.showBubble && next.text.trim().isNotEmpty;
    if (!mounted) return;
    setState(() {
      _payload = next;
      _cachedTodos = next.topTodos;
      _soundEnabled = next.soundEnabled;
      _isLoved = false;
      _showMoodPicker = false;
      _isSpeaking = next.isSpeaking;
      _lipSyncEnvelope = next.lipSyncEnvelope;
      _lipSyncFrameMs = next.lipSyncFrameMs;
      _lipSyncStartedAtMs = next.lipSyncStartedAtMs;
      if (openBubble) {
        _mode = _OverlayMode.bubble;
      } else if (_mode == _OverlayMode.bubble) {
        _mode = _OverlayMode.idle;
      }
    });

    if (openBubble) {
      await _resizeForCurrentMode();
      _collapseTimer = Timer(
        Duration(seconds: next.autoHideSeconds.clamp(5, 14)),
        () => _setMode(_OverlayMode.idle),
      );
    } else {
      await _resizeForCurrentMode();
    }

    if (next.playAudioInOverlay && _soundEnabled) {
      await _clipRegistry.ensureLoaded();
      final asset = next.audioAssetPath ??
          _clipRegistry.findClipForVoice(
            voiceProfileById(next.voiceId),
            text: next.text,
            triggerReason: next.triggerReason,
            preferredVariant: next.preferredVariant,
          );
      if (asset != null) {
        unawaited(_playOverlayAsset(asset, sfxCuePath: next.sfxCuePath));
      }
    }
  }

  Future<void> _ensureOverlayAudioSession() async {
    if (_overlayAudioSessionReady) return;
    try {
      final session = await AudioSession.instance.timeout(
        const Duration(seconds: 2),
      );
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
          .timeout(const Duration(seconds: 2));
      await session.setActive(true).timeout(const Duration(seconds: 2));
      _overlayAudioSessionReady = true;
    } catch (_) {}
  }

  Future<void> _playOverlaySfx(String assetPath) async {
    try {
      await _overlaySfxPlayer.stop();
      await _overlaySfxPlayer.setAsset(assetPath);
      await _overlaySfxPlayer.setVolume(0.5);
      await _overlaySfxPlayer.play();
    } catch (_) {}
  }

  Future<void> _playOverlayAsset(String assetPath, {String? sfxCuePath}) async {
    try {
      await _ensureOverlayAudioSession();
      await _clipRegistry.ensureLoaded();
      if (sfxCuePath != null && sfxCuePath.isNotEmpty) {
        unawaited(_playOverlaySfx(sfxCuePath));
      } else {
        unawaited(_playOverlaySfx('assets/audio/sfx/bubble_pop.wav'));
      }
      await _overlayPlayer.stop();
      await _overlayPlayer.setAsset(assetPath);
      await _overlayPlayer.setVolume(1.0);
      final env = _clipRegistry.envelopeForAsset(assetPath);
      final startMs = DateTime.now().millisecondsSinceEpoch;
      if (mounted) {
        setState(() {
          _isSpeaking = true;
          _lipSyncEnvelope = env;
          _lipSyncFrameMs = _clipRegistry.lipSyncFrameMs;
          _lipSyncStartedAtMs = startMs;
        });
      }
      unawaited(_overlayPlayer.play());
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSpeaking = false;
          _lipSyncEnvelope = '';
          _lipSyncStartedAtMs = 0;
        });
      }
    }
  }

  Future<void> _stopOverlayAudio() async {
    if (mounted && _isSpeaking) {
      setState(() {
        _isSpeaking = false;
        _lipSyncEnvelope = '';
        _lipSyncStartedAtMs = 0;
      });
    }
    try {
      await _overlayPlayer.stop();
    } catch (_) {}
    try {
      await _localTts?.stop();
    } catch (_) {}
  }

  Future<void> _setMode(_OverlayMode target) async {
    _collapseTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _mode = target;
      if (target != _OverlayMode.menu) {
        _showMoodPicker = false;
      }
    });
    await _resizeForCurrentMode();
  }

  Future<void> _resizeForCurrentMode() async {
    final scale = (_payload?.overlaySize ?? 1.0).clamp(0.8, 1.3);
    switch (_mode) {
      case _OverlayMode.idle:
        final hasTimer = _focusRemainingSec > 0;
        final w = (92 * scale).round().clamp(76, 132);
        final h = ((hasTimer ? 124 : 104) * scale).round().clamp(84, 164);
        await FlutterOverlayWindow.resizeOverlay(w, h, true);
        break;
      case _OverlayMode.bubble:
        final s = scale.clamp(0.85, 1.15);
        await FlutterOverlayWindow.resizeOverlay(
          (332 * s).round(),
          (204 * s).round(),
          true,
        );
        break;
      case _OverlayMode.menu:
        final s = scale.clamp(0.88, 1.12);
        await FlutterOverlayWindow.resizeOverlay(
          (336 * s).round(),
          (312 * s).round(),
          true,
        );
        break;
    }
  }

  Future<void> _sendAction(CompanionUserAction action) async {
    try {
      await FlutterOverlayWindow.shareData(jsonEncode(action.toJson()));
    } catch (_) {}
  }

  Future<void> _speakOffline(String text, {String reason = 'tap_random'}) async {
    final current = _payload;
    if (!_soundEnabled || text.trim().isEmpty) return;

    // Priority 1: Play bundled Studio/sample `.m4a` DIRECTLY inside the Overlay
    // Isolate so audio works 100% reliably even when Main app is backgrounded
    // or paused, while staying strictly locked to ONE single voice!
    if (current != null) {
      await _clipRegistry.ensureLoaded();
      final voice = voiceProfileById(current.voiceId);
      final directAsset = (reason == current.triggerReason &&
              text.trim() == current.text.trim() &&
              current.audioAssetPath != null)
          ? current.audioAssetPath
          : _clipRegistry.findClipForVoice(
              voice,
              text: text,
              triggerReason: reason,
              preferredVariant: current.preferredVariant,
            );
      if (directAsset != null) {
        final sfx = VoiceClipRegistry.catSfxCueForVoice(
          voice: voice,
          text: text,
        );
        await _playOverlayAsset(directAsset, sfxCuePath: sfx);
        return;
      }

      // Pure ONNX voice (or unlocked mode without Studio clip): route to Main Isolate.
      if (current.strictVoiceLock) {
        unawaited(
          _sendAction(
            CompanionUserAction(
              action: 'replay_audio',
              replayText: text,
            ),
          ),
        );
        return;
      }
    }
    try {
      final tts = _localTts ??= FlutterTts();
      if (!_localTtsReady) {
        await tts.awaitSpeakCompletion(false).timeout(const Duration(seconds: 2));
        await tts.setLanguage('vi-VN').timeout(const Duration(seconds: 2));
        try {
          final rawVoices = await tts.getVoices.timeout(const Duration(seconds: 2));
          if (rawVoices is List) {
            _overlayViVoices =
                AudioAgentService.filterInstalledLocalViVoices(rawVoices);
          }
        } catch (_) {}
        _localTtsReady = true;
      }
      final chosen = AudioAgentService.pickInstalledLocalViVoice(
        _overlayViVoices,
        voiceGender: current?.voiceGender ?? 'female',
      );
      if (chosen != null) {
        try {
          await tts.setVoice(chosen).timeout(const Duration(seconds: 2));
        } catch (_) {}
      }
      await tts
          .setSpeechRate(current?.speechRate ?? 0.46)
          .timeout(const Duration(seconds: 2));
      await tts
          .setPitch(current?.speechPitch ?? 1.0)
          .timeout(const Duration(seconds: 2));
      await tts.stop().timeout(const Duration(seconds: 2));
      await tts.speak(text).timeout(const Duration(seconds: 3));
    } catch (_) {}
  }

  void _showOfflineBubble(String text, {String reason = 'tap_random'}) {
    final current = _payload;
    if (current == null || !mounted) return;
    final synthetic = CompanionBubblePayload(
      interactionId: 0,
      personaId: current.personaId,
      petId: current.petId,
      petImagePath: current.petImagePath,
      isCustomPetFile: current.isCustomPetFile,
      text: text,
      triggerReason: reason,
      explanation: 'Phản hồi nhanh từ Pet Overlay',
      bubbleBgHex: current.bubbleBgHex,
      bubbleBorderHex: current.bubbleBorderHex,
      bubbleTextHex: current.bubbleTextHex,
      primaryHex: current.primaryHex,
      bubbleBorderWidth: current.bubbleBorderWidth,
      bubbleFontFamily: current.bubbleFontFamily,
      edgeSide: current.edgeSide,
      overlaySize: current.overlaySize,
      overlayOpacity: current.overlayOpacity,
      personaName: current.personaName,
      petName: current.petName,
      soundEnabled: _soundEnabled,
      speechRate: current.speechRate,
      speechPitch: current.speechPitch,
      voiceGender: current.voiceGender,
      voiceId: current.voiceId,
      voiceName: current.voiceName,
      strictVoiceLock: current.strictVoiceLock,
      studioPersonaId: current.studioPersonaId,
      preferredVariant: current.preferredVariant,
      animationStyle: current.animationStyle,
      talkSmallImagePath: current.talkSmallImagePath,
      talkMidImagePath: current.talkMidImagePath,
      talkImagePath: current.talkImagePath,
      blinkImagePath: current.blinkImagePath,
      waveImagePath: current.waveImagePath,
      winkImagePath: current.winkImagePath,
      petMediaType: current.petMediaType,
      isSpeaking: false,
      topTodos: _cachedTodos,
      fallbackLines: current.fallbackLines,
      focusDoneLine: current.focusDoneLine,
      showBubble: true,
    );
    _applyPayload(synthetic);
    // Always speak directly inside Overlay Isolate using the locked Studio voice
    // (or unlocked fallback TTS when user turned off strict lock).
    unawaited(_speakOffline(text, reason: reason));
  }

  void _requestWithOfflineFallback({
    required CompanionUserAction action,
    required String Function() fallbackTextBuilder,
  }) {
    final startEpoch = _payloadEpoch;
    _fallbackTimer?.cancel();
    unawaited(_sendAction(action));
    // Give main isolate enough time (~2s) to run Studio/ONNX audio without
    // hijacking playback with robotic device TTS.
    _fallbackTimer = Timer(const Duration(milliseconds: 2100), () {
      if (!mounted || _payloadEpoch != startEpoch) return;
      _showOfflineBubble(fallbackTextBuilder());
    });
  }

  String _pickRandomFallbackLine() {
    final lines = _payload?.fallbackLines ?? const <String>[];
    if (lines.isNotEmpty) {
      return lines[_rng.nextInt(lines.length)];
    }
    return 'Mình vẫn đang đồng hành cùng bạn đây.';
  }

  String _buildLocalBriefingText() {
    final pending = _cachedTodos.where((t) => !t.isCompleted).toList();
    if (pending.isEmpty) {
      return 'Hôm nay chưa còn đầu việc nào chưa xong. Nghỉ ngơi nhẹ nhàng nhé.';
    }
    final titles = pending.take(3).map((t) => t.title).join(', ');
    return 'Bạn còn ${pending.length} việc chưa xong: $titles.';
  }

  void _startFocusTimer({required int minutes, required bool isBreak}) {
    _focusTimer?.cancel();
    setState(() {
      _focusRemainingSec = minutes * 60;
      _focusRunning = true;
      _focusIsBreak = isBreak;
    });
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (!_focusRunning) return;
      if (_focusRemainingSec <= 1) {
        _focusTimer?.cancel();
        final doneText = _focusIsBreak
            ? 'Hết giờ nghỉ ngắn rồi, quay lại nhịp nhẹ nhàng nào.'
            : (_payload?.focusDoneLine ??
                'Hết giờ tập trung rồi, nghỉ tay một chút nhé.');
        setState(() {
          _focusRemainingSec = 0;
          _focusRunning = false;
        });
        _showOfflineBubble(doneText, reason: 'focus_done');
      } else {
        setState(() => _focusRemainingSec--);
      }
    });
  }

  void _togglePauseFocus() {
    setState(() => _focusRunning = !_focusRunning);
  }

  void _stopFocus() {
    _focusTimer?.cancel();
    setState(() {
      _focusRemainingSec = 0;
      _focusRunning = false;
    });
    _resizeForCurrentMode();
  }

  Future<void> _openMainApp() async {
    unawaited(_sendAction(const CompanionUserAction(action: 'open_app')));
    try {
      await _launcherChannel.invokeMethod('bringToFront');
    } catch (_) {}
    await _setMode(_OverlayMode.idle);
  }

  Future<void> _hideOverlay() async {
    _focusTimer?.cancel();
    _collapseTimer?.cancel();
    _fallbackTimer?.cancel();
    await _stopOverlayAudio();
    await _sendAction(const CompanionUserAction(action: 'hide_overlay'));
    await FlutterOverlayWindow.closeOverlay();
  }

  String _fmtMmSs(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    _fallbackTimer?.cancel();
    _focusTimer?.cancel();
    _sub?.cancel();
    _playerSub?.cancel();
    _overlayPlayer.dispose();
    _overlaySfxPlayer.dispose();
    _localTts?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _payload;
    final scale = (p?.overlaySize ?? 1.0).clamp(0.8, 1.3);
    final petSize = 80.0 * scale;
    final imagePath = p?.petImagePath ?? 'assets/pets/gentle_female/idle.png';
    final isCustom = p?.isCustomPetFile ?? false;
    final edgeLeft = (p?.edgeSide ?? 'right') == 'left';

    final primary = parseHexColor(p?.primaryHex ?? '#D97B59');
    final bubbleBg = parseHexColor(p?.bubbleBgHex ?? '#FFFFFF');
    final bubbleBorder = parseHexColor(p?.bubbleBorderHex ?? '#2F2621');
    final bubbleText = parseHexColor(p?.bubbleTextHex ?? '#2F2621');

    final petTapTarget = GestureDetector(
      onTap: () {
        if (_mode == _OverlayMode.menu) {
          _setMode(_OverlayMode.idle);
        } else {
          _setMode(_OverlayMode.menu);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PetCharacterView(
            imagePath: imagePath,
            talkSmallImagePath: p?.talkSmallImagePath,
            talkMidImagePath: p?.talkMidImagePath,
            talkImagePath: p?.talkImagePath,
            blinkImagePath: p?.blinkImagePath,
            waveImagePath: p?.waveImagePath,
            winkImagePath: p?.winkImagePath,
            lipSyncEnvelope: _lipSyncEnvelope,
            lipSyncFrameMs: _lipSyncFrameMs,
            lipSyncStartedAtMs: _lipSyncStartedAtMs,
            isCustomFile: isCustom,
            size: petSize,
            opacity: _mode != _OverlayMode.idle
                ? 1.0
                : (p?.overlayOpacity ?? 0.92),
            isSpeaking: _isSpeaking,
            animationStyle: p?.animationStyle ?? 'gentle',
          ),
          if (_focusRemainingSec > 0 && _mode == _OverlayMode.idle)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: bubbleBorder, width: 1),
              ),
              child: Text(
                _fmtMmSs(_focusRemainingSec),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );

    Widget content;
    if (_mode == _OverlayMode.menu) {
      final menuCard = _buildMenuCard(
        p: p,
        primary: primary,
        bubbleBg: bubbleBg,
        bubbleBorder: bubbleBorder,
        bubbleText: bubbleText,
      );
      content = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (edgeLeft) ...[
            petTapTarget,
            const SizedBox(width: 4),
            Flexible(child: menuCard),
          ] else ...[
            Flexible(child: menuCard),
            const SizedBox(width: 4),
            petTapTarget,
          ],
        ],
      );
    } else if (_mode == _OverlayMode.bubble && p != null) {
      final bubble = Flexible(
        child: ComicSpeechBubble(
          text: p.text,
          backgroundColor: bubbleBg,
          borderColor: bubbleBorder,
          textColor: bubbleText,
          accentColor: primary,
          borderWidth: p.bubbleBorderWidth,
          fontFamily: p.bubbleFontFamily,
          tailSide: edgeLeft ? BubbleTailSide.left : BubbleTailSide.right,
          maxWidth: 222,
          microActionLabel: p.microActionLabel,
          isLoved: _isLoved,
          isSpeaking: _isSpeaking,
          glassMode: p.bubbleBorderWidth < 2.25,
          voiceBadgeLabel: p.voiceName,
          onLove: p.interactionId > 0
              ? () {
                  setState(() => _isLoved = true);
                  _sendAction(
                    CompanionUserAction(
                      action: 'loved',
                      interactionId: p.interactionId,
                    ),
                  );
                }
              : null,
          onSpeak: () => _speakOffline(p.text, reason: p.triggerReason),
          onStop: () {
            unawaited(_stopOverlayAudio());
            _sendAction(const CompanionUserAction(action: 'stop_audio'));
          },
          onMenu: () => _setMode(_OverlayMode.menu),
          onMicroAction: p.microActionType != null
              ? () {
                  _sendAction(
                    CompanionUserAction(
                      action: 'micro_action',
                      interactionId: p.interactionId,
                      microActionType: p.microActionType,
                    ),
                  );
                  _setMode(_OverlayMode.idle);
                }
              : null,
          onDismiss: () {
            if (p.interactionId > 0) {
              _sendAction(
                CompanionUserAction(
                  action: 'dismissed',
                  interactionId: p.interactionId,
                ),
              );
            }
            _setMode(_OverlayMode.idle);
          },
        ),
      );

      content = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (edgeLeft) ...[
            petTapTarget,
            const SizedBox(width: 4),
            bubble,
          ] else ...[
            bubble,
            const SizedBox(width: 4),
            petTapTarget,
          ],
        ],
      );
    } else {
      content = petTapTarget;
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildRedawnThemeData(
        RedawnThemeConfig(
          id: 'overlay_runtime',
          name: 'Overlay',
          version: 1,
          isDark: bubbleBg.computeLuminance() < 0.32,
          background: '#00000000',
          surface: p?.bubbleBgHex ?? '#FFFFFF',
          surfaceVariant: p?.bubbleBgHex ?? '#F3ECE0',
          primary: p?.primaryHex ?? '#D97B59',
          onPrimary: '#FFFFFF',
          secondary: p?.primaryHex ?? '#7A9E7E',
          textPrimary: p?.bubbleTextHex ?? '#2F2621',
          textSecondary: p?.bubbleTextHex ?? '#7A6C63',
          bubbleBackground: p?.bubbleBgHex ?? '#FFFFFF',
          bubbleBorder: p?.bubbleBorderHex ?? '#2F2621',
          bubbleText: p?.bubbleTextHex ?? '#2F2621',
        ),
      ),
      home: Material(
        color: Colors.transparent,
        child: Align(
          alignment: edgeLeft ? Alignment.bottomLeft : Alignment.bottomRight,
          child: content,
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required CompanionBubblePayload? p,
    required Color primary,
    required Color bubbleBg,
    required Color bubbleBorder,
    required Color bubbleText,
  }) {
    final pendingTodos = _cachedTodos.where((t) => !t.isCompleted).toList();
    final isGlass = (p?.bubbleBorderWidth ?? 1.8) < 2.25;

    return GlassBubbleSurface(
      tintColor: bubbleBg,
      highlightColor: primary,
      borderRadius: 24,
      blurSigma: isGlass ? 18 : 0,
      enableBlur: isGlass,
      padding: const EdgeInsets.all(11),
      child: SizedBox(
        width: 214,
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p?.petName ?? 'ReDawn Pet',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: bubbleText,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  final next = !_soundEnabled;
                  setState(() => _soundEnabled = next);
                  _sendAction(
                    CompanionUserAction(
                      action: 'toggle_sound',
                      soundEnabled: next,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    _soundEnabled
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    size: 16,
                    color: _soundEnabled
                        ? primary
                        : bubbleText.withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              InkWell(
                onTap: () => _setMode(_OverlayMode.idle),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: bubbleText.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _tabPill(
                  label: 'Tiện ích',
                  active: _menuTab == 0,
                  primary: primary,
                  textColor: bubbleText,
                  onTap: () => setState(() => _menuTab = 0),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _tabPill(
                  label: 'Việc (${pendingTodos.length})',
                  active: _menuTab == 1,
                  primary: primary,
                  textColor: bubbleText,
                  onTap: () => setState(() {
                    _menuTab = 1;
                    _showMoodPicker = false;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 196),
            child: SingleChildScrollView(
              child: _menuTab == 0
                  ? _buildToolsTab(
                      primary: primary,
                      textColor: bubbleText,
                      borderColor: bubbleBorder,
                    )
                  : _buildTodosTab(
                      pendingTodos: pendingTodos,
                      primary: primary,
                      textColor: bubbleText,
                      borderColor: bubbleBorder,
                    ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _tabPill({
    required String label,
    required bool active,
    required Color primary,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? primary.withValues(alpha: 0.16)
              : textColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? primary : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? primary : textColor.withValues(alpha: 0.78),
          ),
        ),
      ),
    );
  }

  Widget _buildToolsTab({
    required Color primary,
    required Color textColor,
    required Color borderColor,
  }) {
    if (_showMoodPicker) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tâm trạng hiện tại?',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          _moodChipButton(
            label: '☀️ Ổn áp',
            textColor: textColor,
            primary: primary,
            onTap: () => _requestWithOfflineFallback(
              action: const CompanionUserAction(
                action: 'mood_checkin',
                moodCode: 'energized',
              ),
              fallbackTextBuilder: _pickRandomFallbackLine,
            ),
          ),
          const SizedBox(height: 5),
          _moodChipButton(
            label: '🌀 Hơi rối',
            textColor: textColor,
            primary: primary,
            onTap: () => _requestWithOfflineFallback(
              action: const CompanionUserAction(
                action: 'mood_checkin',
                moodCode: 'overwhelmed',
              ),
              fallbackTextBuilder: _pickRandomFallbackLine,
            ),
          ),
          const SizedBox(height: 5),
          _moodChipButton(
            label: '🪫 Cạn pin',
            textColor: textColor,
            primary: primary,
            onTap: () => _requestWithOfflineFallback(
              action: const CompanionUserAction(
                action: 'mood_checkin',
                moodCode: 'low_battery',
              ),
              fallbackTextBuilder: _pickRandomFallbackLine,
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () => setState(() => _showMoodPicker = false),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
                  'Quay lại',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_focusRemainingSec > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            margin: const EdgeInsets.only(bottom: 7),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: primary.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.timer_rounded, size: 15, color: primary),
                const SizedBox(width: 5),
                Text(
                  '${_focusIsBreak ? 'Nghỉ' : 'Focus'} ${_fmtMmSs(_focusRemainingSec)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: _togglePauseFocus,
                  child: Icon(
                    _focusRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 18,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: _stopFocus,
                  child: Icon(
                    Icons.stop_rounded,
                    size: 18,
                    color: textColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
        Row(
          children: [
            Expanded(
              child: _actionTile(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Trò chuyện',
                primary: primary,
                textColor: textColor,
                borderColor: borderColor,
                onTap: () => _requestWithOfflineFallback(
                  action: const CompanionUserAction(action: 'tap_pet'),
                  fallbackTextBuilder: _pickRandomFallbackLine,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _actionTile(
                icon: Icons.record_voice_over_outlined,
                label: 'Đọc việc',
                primary: primary,
                textColor: textColor,
                borderColor: borderColor,
                onTap: () => _requestWithOfflineFallback(
                  action: const CompanionUserAction(action: 'speak_brief'),
                  fallbackTextBuilder: _buildLocalBriefingText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _actionTile(
                icon: Icons.timer_outlined,
                label: _focusRemainingSec > 0 ? 'Nghỉ 5p' : 'Focus 25p',
                primary: primary,
                textColor: textColor,
                borderColor: borderColor,
                onTap: () {
                  if (_focusRemainingSec > 0) {
                    _startFocusTimer(minutes: 5, isBreak: true);
                  } else {
                    _startFocusTimer(minutes: 25, isBreak: false);
                  }
                },
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _actionTile(
                icon: Icons.mood_rounded,
                label: 'Tâm trạng',
                primary: primary,
                textColor: textColor,
                borderColor: borderColor,
                onTap: () => setState(() => _showMoodPicker = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _actionTile(
                icon: Icons.open_in_new_rounded,
                label: 'Mở app',
                primary: primary,
                textColor: textColor,
                borderColor: borderColor,
                onTap: _openMainApp,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _actionTile(
                icon: Icons.visibility_off_outlined,
                label: 'Ẩn Pet',
                primary: primary,
                textColor: textColor,
                borderColor: borderColor,
                onTap: _hideOverlay,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodosTab({
    required List<OverlayTodoItem> pendingTodos,
    required Color primary,
    required Color textColor,
    required Color borderColor,
  }) {
    if (pendingTodos.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Không còn việc pending nào hôm nay.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: textColor.withValues(alpha: 0.72),
              ),
            ),
          ),
          InkWell(
            onTap: _openMainApp,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Mở ReDawn để thêm việc',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: pendingTodos.take(4).map((todo) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: InkWell(
            onTap: () {
              setState(() {
                _cachedTodos = _cachedTodos
                    .map(
                      (t) => t.id == todo.id ? t.copyWith(isCompleted: true) : t,
                    )
                    .toList();
              });
              _sendAction(
                CompanionUserAction(action: 'complete_todo', todoId: todo.id),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: textColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor.withValues(alpha: 0.18)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      todo.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String label,
    required Color primary,
    required Color textColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: textColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: borderColor.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moodChipButton({
    required String label,
    required Color textColor,
    required Color primary,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
