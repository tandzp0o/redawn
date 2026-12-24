import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/features/overlay/widgets/pet_motion_director.dart';

/// Modular 6-Clip + Three-Kingdoms 2.5D ("ảnh 3D / FOS") Anime Companion View.
///
/// Rendering hierarchy:
/// 1. **User-uploaded custom pet file** (`.gif` / `.webp` / `.png`) via `Image.file`.
/// 2. **Separated 6-clip modular WebP performance engine** (`seg_idle_breath`,
///    `seg_blink`, `seg_smile`, `seg_head_tilt`, `seg_hand_action`, `seg_talk_loop`)
///    choreographed by [PetMotionController] with 110ms crossfades, breath-pause
///    lip-sync closing, and a **60fps 2.5D perspective parallax rig** (grounded
///    at `Alignment.bottomCenter`).
/// 3. **Graceful static 7-slot sprite fallback** while segments load on frame 1
///    or in headless widget tests without bundled WebP files.
class PetCharacterView extends StatefulWidget {
  const PetCharacterView({
    super.key,
    required this.imagePath,
    this.talkSmallImagePath,
    this.talkMidImagePath,
    this.talkImagePath,
    this.blinkImagePath,
    this.waveImagePath,
    this.winkImagePath,
    this.lipSyncEnvelope = '',
    this.lipSyncFrameMs = 33,
    this.lipSyncStartedAtMs = 0,
    this.isCustomFile = false,
    this.size = 96,
    this.opacity = 1.0,
    this.isSpeaking = false,
    this.animationStyle = 'gentle',
    this.enableLifeMotion = true,
    this.emotionTag = 'neutral',
    this.enableThreeKingdoms3dEffect = true,
    this.showAmbientAura = false,
  });

  final String imagePath;
  final String? talkSmallImagePath;
  final String? talkMidImagePath;
  final String? talkImagePath;
  final String? blinkImagePath;
  final String? waveImagePath;
  final String? winkImagePath;
  final String lipSyncEnvelope;
  final int lipSyncFrameMs;
  final int lipSyncStartedAtMs;
  final bool isCustomFile;
  final double size;
  final double opacity;
  final bool isSpeaking;
  final String animationStyle;
  final bool enableLifeMotion;

  /// Optional emotion hint (`'greeting'`, `'comforting'`, `'happy'`, `'strict'`, etc.)
  /// used by [PetMotionController] to trigger matching one-shot gestures.
  final String emotionTag;

  /// Enables smooth 60fps pseudo-3D card parallax orbit & hover/touch tilt.
  final bool enableThreeKingdoms3dEffect;

  /// Enables subtle warm rim glow & drifting light motes (for Hero & Radio stages).
  /// Kept `false` on floating Android/Desktop overlays so cutouts remain pure.
  final bool showAmbientAura;

  @override
  State<PetCharacterView> createState() => _PetCharacterViewState();
}

class _PetCharacterViewState extends State<PetCharacterView>
    with SingleTickerProviderStateMixin {
  static const List<int> _fallbackCadence = [
    1, 2, 3, 2, 1, 2, 3, 2, 0, 1, 3, 2, 1, 0, 2, 3, 1, 2,
  ];

  late final Ticker _ticker;
  late final PetMotionController _director;
  final math.Random _rng = math.Random();
  Timer? _blinkTimer;
  Timer? _blinkResetTimer;
  Timer? _waveTimer;
  Timer? _waveResetTimer;

  // Modular segment state.
  String? _loadedPetDir;
  String? _loadingPetDir;
  DecodedPetClipSet? _clipSet;
  bool _segmentsUnavailable = false;
  int _lastTickMicros = 0;
  double _orbitSeconds = 0.0;
  final ValueNotifier<int> _paintTick = ValueNotifier<int>(0);

  // Smooth spring-damped pointer tilt (-1..1).
  double _targetTiltX = 0.0;
  double _targetTiltY = 0.0;
  double _currentTiltX = 0.0;
  double _currentTiltY = 0.0;

  // Fallback static sprite IndexedStack state:
  // 0 = idle, 1 = talk_small, 2 = talk_mid, 3 = talk_open,
  // 4 = blink, 5 = wave, 6 = wink
  int _activeSlot = 0;
  int _currentViseme = 0;
  int _lastVisemeSwitchMs = 0;
  int _speakFallbackStartMs = 0;
  bool _isBlinking = false;
  bool _isWaving = false;
  bool _isWinking = false;
  bool _preferWinkNext = false;
  String? _lastPrecachedKey;

  String? get _petDir {
    if (widget.isCustomFile || !widget.imagePath.startsWith('assets/pets/')) {
      return null;
    }
    final slash = widget.imagePath.lastIndexOf('/');
    if (slash <= 0) return null;
    return widget.imagePath.substring(0, slash);
  }

  bool get _canUseModularSegments =>
      !widget.isCustomFile &&
      widget.enableLifeMotion &&
      !_segmentsUnavailable &&
      _petDir != null;

  bool get _hasLoadedModular => _canUseModularSegments && _clipSet != null;

  @override
  void initState() {
    super.initState();
    _director = PetMotionController(animationStyle: widget.animationStyle);
    _ticker = createTicker(_onTick);
    _ensureSegmentsLoaded();
    _syncTickerMode();
    if (!_hasLoadedModular && widget.enableLifeMotion) {
      _scheduleNextBlink();
      _scheduleNextWave();
      if (widget.isSpeaking) {
        _beginSpeakingFallback();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheFallbackSprites();
  }

  @override
  void didUpdateWidget(covariant PetCharacterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _director.animationStyle = widget.animationStyle;

    final nextDir = _petDir;
    if (nextDir != _loadedPetDir && nextDir != _loadingPetDir) {
      _segmentsUnavailable = false;
      _releaseCurrentClipSet();
      _ensureSegmentsLoaded();
    }

    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.talkSmallImagePath != widget.talkSmallImagePath ||
        oldWidget.talkMidImagePath != widget.talkMidImagePath ||
        oldWidget.talkImagePath != widget.talkImagePath ||
        oldWidget.blinkImagePath != widget.blinkImagePath ||
        oldWidget.waveImagePath != widget.waveImagePath ||
        oldWidget.winkImagePath != widget.winkImagePath) {
      _precacheFallbackSprites();
    }

    if (oldWidget.emotionTag != widget.emotionTag) {
      _director.notifyEmotionTagChanged(
        widget.emotionTag,
        isSpeaking: widget.isSpeaking,
      );
    }

    if (_hasLoadedModular) {
      _cancelFallbackTimers();
      _syncTickerMode();
      return;
    }

    if (oldWidget.enableLifeMotion != widget.enableLifeMotion) {
      if (widget.enableLifeMotion) {
        _scheduleNextBlink();
        _scheduleNextWave();
      } else {
        _cancelFallbackTimers();
        _isBlinking = false;
        _isWaving = false;
        _isWinking = false;
        _stopSpeakingFallback();
      }
    }

    final envelopeRestarted = widget.isSpeaking &&
        (oldWidget.lipSyncStartedAtMs != widget.lipSyncStartedAtMs ||
            oldWidget.lipSyncEnvelope != widget.lipSyncEnvelope);

    if (oldWidget.isSpeaking != widget.isSpeaking || envelopeRestarted) {
      if (widget.isSpeaking) {
        _beginSpeakingFallback();
      } else {
        _stopSpeakingFallback();
      }
    }
    _syncTickerMode();
  }

  void _syncTickerMode() {
    final needTicker = !widget.isCustomFile &&
        widget.enableLifeMotion &&
        (_hasLoadedModular ||
            widget.isSpeaking ||
            widget.enableThreeKingdoms3dEffect);
    if (needTicker) {
      if (!_ticker.isActive) {
        _lastTickMicros = 0;
        _ticker.start();
      }
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _releaseCurrentClipSet() {
    final prevDir = _loadedPetDir;
    _loadedPetDir = null;
    _clipSet = null;
    _director.attachClips(null);
    if (prevDir != null) {
      PetSegmentCache.release(prevDir);
    }
  }

  void _ensureSegmentsLoaded() {
    final dir = _petDir;
    if (dir == null || widget.isCustomFile || !widget.enableLifeMotion) return;
    if (PetSegmentCache.isMarkedUnavailable(dir)) {
      _segmentsUnavailable = true;
      return;
    }

    final syncHit = PetSegmentCache.acquireSync(dir);
    if (syncHit != null) {
      _loadedPetDir = dir;
      _clipSet = syncHit;
      _director.attachClips(syncHit);
      _cancelFallbackTimers();
      return;
    }

    _loadingPetDir = dir;
    unawaited(
      PetSegmentCache.acquire(dir).then((loaded) {
        if (!mounted || _petDir != dir) {
          if (loaded != null) PetSegmentCache.release(dir);
          return;
        }
        _loadingPetDir = null;
        if (loaded == null) {
          setState(() {
            _segmentsUnavailable = true;
            if (widget.enableLifeMotion) {
              _scheduleNextBlink();
              _scheduleNextWave();
            }
            if (widget.isSpeaking) {
              _beginSpeakingFallback();
            }
          });
          return;
        }
        setState(() {
          _loadedPetDir = dir;
          _clipSet = loaded;
          _director.attachClips(loaded);
          _cancelFallbackTimers();
        });
        _syncTickerMode();
      }),
    );
  }

  void _cancelFallbackTimers() {
    _blinkTimer?.cancel();
    _blinkResetTimer?.cancel();
    _waveTimer?.cancel();
    _waveResetTimer?.cancel();
  }

  void _precacheFallbackSprites() {
    if (widget.isCustomFile) return;
    final key = [
      widget.imagePath,
      widget.talkSmallImagePath ?? '',
      widget.talkMidImagePath ?? '',
      widget.talkImagePath ?? '',
      widget.blinkImagePath ?? '',
      widget.waveImagePath ?? '',
      widget.winkImagePath ?? '',
    ].join('|');
    if (key == _lastPrecachedKey) return;
    _lastPrecachedKey = key;

    final set = <String>{widget.imagePath};
    for (final opt in [
      widget.talkSmallImagePath,
      widget.talkMidImagePath,
      widget.talkImagePath,
      widget.blinkImagePath,
      widget.waveImagePath,
      widget.winkImagePath,
    ]) {
      if (opt != null && opt.isNotEmpty) set.add(opt);
    }
    for (final p in set) {
      unawaited(precacheImage(AssetImage(p), context).catchError((_) {}));
    }
  }

  void _beginSpeakingFallback() {
    _blinkResetTimer?.cancel();
    _isBlinking = false;
    _speakFallbackStartMs = DateTime.now().millisecondsSinceEpoch;
    _lastVisemeSwitchMs = 0;
    _recomputeFallbackSlot(updateState: true);
    _syncTickerMode();
  }

  void _stopSpeakingFallback() {
    _currentViseme = 0;
    _lastVisemeSwitchMs = 0;
    if (widget.enableLifeMotion && !_hasLoadedModular) {
      _scheduleNextBlink();
      _scheduleNextWave();
    }
    _recomputeFallbackSlot(updateState: true);
    _syncTickerMode();
  }

  void _onTick(Duration elapsed) {
    if (!mounted || widget.isCustomFile || !widget.enableLifeMotion) {
      if (_ticker.isActive) _ticker.stop();
      return;
    }

    final nowMicros = elapsed.inMicroseconds;
    final dtMs = _lastTickMicros == 0
        ? 16
        : ((nowMicros - _lastTickMicros) ~/ 1000).clamp(1, 64);
    _lastTickMicros = nowMicros;

    var needsRepaint = false;

    if (widget.enableThreeKingdoms3dEffect) {
      _orbitSeconds += dtMs / 1000.0;
      const damp = 0.14;
      _currentTiltX += (_targetTiltX - _currentTiltX) * damp;
      _currentTiltY += (_targetTiltY - _currentTiltY) * damp;
      needsRepaint = true;
    }

    if (_hasLoadedModular) {
      final changed = _director.tick(
        dtMs: dtMs,
        isSpeaking: widget.isSpeaking,
        emotionTag: widget.emotionTag,
        lipSyncEnvelope: widget.lipSyncEnvelope,
        lipSyncFrameMs: widget.lipSyncFrameMs,
        lipSyncStartedAtMs: widget.lipSyncStartedAtMs,
        nowEpochMs: DateTime.now().millisecondsSinceEpoch,
      );
      if (changed) needsRepaint = true;
    } else if (widget.isSpeaking) {
      _tickSpeakingFallback();
    }

    if (needsRepaint) {
      _paintTick.value = (_paintTick.value + 1) & 0x3FFFFFFF;
    }
  }

  void _tickSpeakingFallback() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    int desired;
    final hasEnvelope = widget.lipSyncEnvelope.isNotEmpty &&
        widget.lipSyncFrameMs > 0 &&
        widget.lipSyncStartedAtMs > 0;

    if (hasEnvelope) {
      final elapsed = nowMs - widget.lipSyncStartedAtMs;
      if (elapsed < 0) {
        desired = 0;
      } else {
        final idx = elapsed ~/ widget.lipSyncFrameMs;
        if (idx >= widget.lipSyncEnvelope.length) {
          desired = 0;
        } else {
          desired = (widget.lipSyncEnvelope.codeUnitAt(idx) - 48).clamp(0, 3);
        }
      }
    } else {
      final elapsed = math.max(0, nowMs - _speakFallbackStartMs);
      final step = (elapsed ~/ 135) % _fallbackCadence.length;
      desired = _fallbackCadence[step];
    }

    desired = _mapToAvailableViseme(desired);
    final sinceSwitch = nowMs - _lastVisemeSwitchMs;
    if (desired != _currentViseme &&
        (sinceSwitch >= 95 || _lastVisemeSwitchMs == 0)) {
      _currentViseme = desired;
      _lastVisemeSwitchMs = nowMs;
      _recomputeFallbackSlot(updateState: true);
    }
  }

  int _mapToAvailableViseme(int v) {
    if (v <= 0) return 0;
    if (v == 1) {
      if (widget.talkSmallImagePath?.isNotEmpty == true) return 1;
      if (widget.talkMidImagePath?.isNotEmpty == true) return 2;
      if (widget.talkImagePath?.isNotEmpty == true) return 3;
      return 0;
    }
    if (v == 2) {
      if (widget.talkMidImagePath?.isNotEmpty == true) return 2;
      if (widget.talkImagePath?.isNotEmpty == true) return 3;
      if (widget.talkSmallImagePath?.isNotEmpty == true) return 1;
      return 0;
    }
    if (widget.talkImagePath?.isNotEmpty == true) return 3;
    if (widget.talkMidImagePath?.isNotEmpty == true) return 2;
    if (widget.talkSmallImagePath?.isNotEmpty == true) return 1;
    return 0;
  }

  bool get _hasValidBlink =>
      !widget.isCustomFile &&
      widget.blinkImagePath != null &&
      widget.blinkImagePath!.isNotEmpty;

  bool get _hasValidWave =>
      !widget.isCustomFile &&
      widget.waveImagePath != null &&
      widget.waveImagePath!.isNotEmpty;

  bool get _hasValidWink =>
      !widget.isCustomFile &&
      widget.winkImagePath != null &&
      widget.winkImagePath!.isNotEmpty;

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();
    if (!widget.enableLifeMotion || !_hasValidBlink || _hasLoadedModular) return;

    final delayMs = 2800 + _rng.nextInt(2600);
    _blinkTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || _hasLoadedModular) return;
      if (widget.isSpeaking || _isWaving || _isWinking) {
        _scheduleNextBlink();
        return;
      }
      _isBlinking = true;
      _recomputeFallbackSlot(updateState: true);
      _blinkResetTimer?.cancel();
      _blinkResetTimer = Timer(
        Duration(milliseconds: 140 + _rng.nextInt(45)),
        () {
          if (!mounted) return;
          _isBlinking = false;
          _recomputeFallbackSlot(updateState: true);
          _scheduleNextBlink();
        },
      );
    });
  }

  void _scheduleNextWave() {
    _waveTimer?.cancel();
    if (!widget.enableLifeMotion ||
        (!_hasValidWave && !_hasValidWink) ||
        _hasLoadedModular) {
      return;
    }

    final delayMs = 7000 + _rng.nextInt(4200);
    _waveTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || _hasLoadedModular) return;
      if (!widget.isSpeaking && !_isBlinking) {
        if (_hasValidWink && (!_hasValidWave || _preferWinkNext)) {
          _triggerBriefWink(durationMs: 750);
          _preferWinkNext = false;
        } else if (_hasValidWave) {
          _triggerBriefWave(durationMs: 850);
          _preferWinkNext = true;
        }
      }
      _scheduleNextWave();
    });
  }

  void _triggerBriefWave({required int durationMs}) {
    if (!_hasValidWave) return;
    _isWinking = false;
    _isWaving = true;
    _recomputeFallbackSlot(updateState: true);
    _waveResetTimer?.cancel();
    _waveResetTimer = Timer(Duration(milliseconds: durationMs), () {
      if (!mounted) return;
      _isWaving = false;
      _recomputeFallbackSlot(updateState: true);
    });
  }

  void _triggerBriefWink({required int durationMs}) {
    if (!_hasValidWink) return;
    _isWaving = false;
    _isWinking = true;
    _recomputeFallbackSlot(updateState: true);
    _waveResetTimer?.cancel();
    _waveResetTimer = Timer(Duration(milliseconds: durationMs), () {
      if (!mounted) return;
      _isWinking = false;
      _recomputeFallbackSlot(updateState: true);
    });
  }

  void _recomputeFallbackSlot({required bool updateState}) {
    int next;
    if (widget.isSpeaking && _currentViseme > 0) {
      next = _currentViseme;
    } else if (_isBlinking && _hasValidBlink) {
      next = 4;
    } else if (_isWaving && _hasValidWave && !widget.isSpeaking) {
      next = 5;
    } else if (_isWinking && _hasValidWink && !widget.isSpeaking) {
      next = 6;
    } else {
      next = 0;
    }
    if (next != _activeSlot) {
      if (updateState && mounted) {
        setState(() => _activeSlot = next);
      } else {
        _activeSlot = next;
      }
    }
  }

  void _updatePointerTilt(Offset localPosition) {
    if (!widget.enableThreeKingdoms3dEffect || widget.size <= 0) return;
    final nx = ((localPosition.dx / widget.size) * 2.0 - 1.0).clamp(-1.0, 1.0);
    final ny = ((localPosition.dy / widget.size) * 2.0 - 1.0).clamp(-1.0, 1.0);
    _targetTiltX = nx;
    _targetTiltY = ny;
  }

  void _resetPointerTilt() {
    _targetTiltX = 0.0;
    _targetTiltY = 0.0;
  }

  @override
  void dispose() {
    _cancelFallbackTimers();
    _releaseCurrentClipSet();
    _ticker.dispose();
    _paintTick.dispose();
    super.dispose();
  }

  Widget _buildAssetSlot(String? candidate) {
    final path = (candidate != null && candidate.isNotEmpty)
        ? candidate
        : widget.imagePath;
    return Image.asset(
      path,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => Image.asset(
        widget.imagePath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => Image.asset(
          'assets/pets/gentle_female/idle.png',
          width: widget.size,
          height: widget.size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildFallbackSpriteStack() {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: IndexedStack(
        index: _activeSlot,
        alignment: Alignment.bottomCenter,
        children: [
          _buildAssetSlot(widget.imagePath), // 0: closed rest
          _buildAssetSlot(widget.talkSmallImagePath), // 1: narrow 'e/i'
          _buildAssetSlot(widget.talkMidImagePath), // 2: round 'o/u'
          _buildAssetSlot(widget.talkImagePath), // 3: wide open 'a'
          _buildAssetSlot(widget.blinkImagePath), // 4: blink eyes
          _buildAssetSlot(widget.waveImagePath), // 5: anchored hand wave
          _buildAssetSlot(widget.winkImagePath), // 6: playful wink / bow
        ],
      ),
    );
  }

  Widget _buildThreeKingdomsStage(Widget heroChild, {required bool isModular}) {
    final use3d = widget.enableLifeMotion && widget.enableThreeKingdoms3dEffect;
    if (!use3d && !isModular) return heroChild;

    final animatedBody = ValueListenableBuilder<int>(
      valueListenable: _paintTick,
      builder: (context, _, _) {
        final yaw = use3d
            ? (math.sin(_orbitSeconds * 1.15) * 0.036 + _currentTiltX * 0.085)
            : 0.0;
        final pitch = use3d
            ? (math.cos(_orbitSeconds * 0.85) * 0.018 - _currentTiltY * 0.068)
            : 0.0;
        final breatheScale =
            use3d ? (1.0 + math.sin(_orbitSeconds * 1.6) * 0.007) : 1.0;

        final parallaxX =
            use3d ? (math.sin(_orbitSeconds * 1.15) * 0.45 + _currentTiltX) : 0.0;
        final parallaxY =
            use3d ? (math.cos(_orbitSeconds * 0.85) * 0.35 + _currentTiltY) : 0.0;

        final matrix = Matrix4.identity();
        if (use3d) {
          matrix
            ..setEntry(3, 2, 0.0016)
            ..rotateX(pitch)
            ..rotateY(yaw)
            ..scaleByDouble(breatheScale, breatheScale, 1.0, 1.0);
        }

        final layer = SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // Optional warm aura glow ONLY on Hero / Radio stages (never on overlays).
              if (widget.showAmbientAura)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFFD8A8).withValues(alpha: 0.22),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.72],
                      ),
                    ),
                  ),
                ),

              // Back Depth Shadow Plane (Three-Kingdoms 2.5D card separation).
              if (use3d && isModular && _director.currentImage != null)
                Transform.translate(
                  offset: Offset(-parallaxX * 4.5, 3.0 - parallaxY * 3.0),
                  child: CustomPaint(
                    size: Size(widget.size, widget.size),
                    painter: PetSegmentPainter(
                      currentImage: _director.currentImage,
                      isDepthShadow: true,
                    ),
                  ),
                ),

              // Mid Hero Character Plane.
              if (isModular)
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: PetSegmentPainter(
                    currentImage: _director.currentImage,
                    previousImage: _director.previousImage,
                    crossfadeProgress: _director.crossfadeProgress,
                  ),
                )
              else
                heroChild,

              // Foreground Floating Light Motes (Hero / Radio stage only).
              if (widget.showAmbientAura)
                IgnorePointer(
                  child: CustomPaint(
                    size: Size(widget.size, widget.size),
                    painter: PetAmbientMotesPainter(
                      phaseSeconds: _orbitSeconds,
                      parallaxX: parallaxX,
                      parallaxY: parallaxY,
                    ),
                  ),
                ),
            ],
          ),
        );

        return use3d
            ? Transform(
                alignment: Alignment.bottomCenter,
                transform: matrix,
                child: layer,
              )
            : layer;
      },
    );

    if (!use3d) return animatedBody;

    return MouseRegion(
      opaque: false,
      onHover: (e) => _updatePointerTilt(e.localPosition),
      onExit: (_) => _resetPointerTilt(),
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerMove: (e) => _updatePointerTilt(e.localPosition),
        onPointerUp: (_) => _resetPointerTilt(),
        onPointerCancel: (_) => _resetPointerTilt(),
        child: animatedBody,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (widget.isCustomFile && widget.imagePath.isNotEmpty) {
      body = ClipRRect(
        borderRadius: BorderRadius.circular(widget.size * 0.24),
        child: Image.file(
          File(widget.imagePath),
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => _buildAssetSlot(null),
        ),
      );
    } else if (_hasLoadedModular) {
      body = _buildThreeKingdomsStage(
        const SizedBox.shrink(),
        isModular: true,
      );
    } else {
      body = _buildThreeKingdomsStage(
        _buildFallbackSpriteStack(),
        isModular: false,
      );
    }

    return RepaintBoundary(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: widget.opacity.clamp(0.35, 1.0),
        child: body,
      ),
    );
  }
}
