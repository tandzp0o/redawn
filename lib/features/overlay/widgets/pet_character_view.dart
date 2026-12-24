import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Smooth 24fps Anchored Anime Companion (pure Flutter, Android + iOS + Windows).
///
/// Rendering priority:
/// 1. **User-uploaded custom pet file** (`.gif` / `.webp` / `.png`) via `Image.file`.
/// 2. **Genuine 24fps seamless ping-pong RGBA Animated WebP loops** (`idle_loop.webp`
///    and `talk_loop.webp`) generated straight from the original Google Flow
///    `Veo 3.1 - Lite` videos — smooth natural 1.0× speed breathing, blinking,
///    hand gestures, and mouth movement with ZERO strobing/fast-forwarding!
/// 3. **Graceful static sprite stack fallback** if a pet folder doesn't contain
///    the `.webp` loop files (e.g. in isolated widget tests).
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

  @override
  State<PetCharacterView> createState() => _PetCharacterViewState();
}

class _PetCharacterViewState extends State<PetCharacterView>
    with SingleTickerProviderStateMixin {
  static const List<int> _fallbackCadence = [
    1, 2, 3, 2, 1, 2, 3, 2, 0, 1, 3, 2, 1, 0, 2, 3, 1, 2,
  ];

  late final Ticker _ticker;
  final Random _rng = Random();
  Timer? _blinkTimer;
  Timer? _blinkResetTimer;
  Timer? _waveTimer;
  Timer? _waveResetTimer;

  // Frame slot indices for fallback static sprite IndexedStack:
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
  bool _webpUnavailableForCurrentPet = false;
  String? _lastPrecachedKey;
  String? _lastPetDir;

  String? get _petDir {
    if (widget.isCustomFile || !widget.imagePath.startsWith('assets/pets/')) {
      return null;
    }
    final slash = widget.imagePath.lastIndexOf('/');
    if (slash <= 0) return null;
    return widget.imagePath.substring(0, slash);
  }

  String? get _idleLoopPath {
    final dir = _petDir;
    return dir != null ? '$dir/idle_loop.webp' : null;
  }

  String? get _talkLoopPath {
    final dir = _petDir;
    return dir != null ? '$dir/talk_loop.webp' : null;
  }

  bool get _useSmoothWebp =>
      !widget.isCustomFile &&
      widget.enableLifeMotion &&
      !_webpUnavailableForCurrentPet &&
      _idleLoopPath != null &&
      _talkLoopPath != null;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _lastPetDir = _petDir;
    if (widget.enableLifeMotion && !_useSmoothWebp) {
      _scheduleNextBlink();
      _scheduleNextWave();
    }
    if (widget.isSpeaking && !_useSmoothWebp) {
      _beginSpeakingFallback();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheAllLayers();
  }

  @override
  void didUpdateWidget(covariant PetCharacterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextDir = _petDir;
    if (nextDir != _lastPetDir) {
      _lastPetDir = nextDir;
      _webpUnavailableForCurrentPet = false;
    }

    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.talkSmallImagePath != widget.talkSmallImagePath ||
        oldWidget.talkMidImagePath != widget.talkMidImagePath ||
        oldWidget.talkImagePath != widget.talkImagePath ||
        oldWidget.blinkImagePath != widget.blinkImagePath ||
        oldWidget.waveImagePath != widget.waveImagePath ||
        oldWidget.winkImagePath != widget.winkImagePath) {
      _precacheAllLayers();
    }

    if (_useSmoothWebp) {
      _cancelFallbackTimers();
      if (_ticker.isActive) _ticker.stop();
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
  }

  void _cancelFallbackTimers() {
    _blinkTimer?.cancel();
    _blinkResetTimer?.cancel();
    _waveTimer?.cancel();
    _waveResetTimer?.cancel();
  }

  void _precacheAllLayers() {
    if (widget.isCustomFile) return;
    final key = [
      widget.imagePath,
      _idleLoopPath ?? '',
      _talkLoopPath ?? '',
      widget.talkSmallImagePath ?? '',
      widget.talkMidImagePath ?? '',
      widget.talkImagePath ?? '',
      widget.blinkImagePath ?? '',
      widget.waveImagePath ?? '',
      widget.winkImagePath ?? '',
    ].join('|');
    if (key == _lastPrecachedKey) return;
    _lastPrecachedKey = key;

    if (_idleLoopPath != null && _talkLoopPath != null) {
      unawaited(
        precacheImage(AssetImage(_idleLoopPath!), context).catchError((_) {}),
      );
      unawaited(
        precacheImage(AssetImage(_talkLoopPath!), context).catchError((_) {}),
      );
    }
    for (final p in _uniqueStaticAssetPaths()) {
      unawaited(precacheImage(AssetImage(p), context).catchError((_) {}));
    }
  }

  List<String> _uniqueStaticAssetPaths() {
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
    return set.toList();
  }

  void _beginSpeakingFallback() {
    _blinkResetTimer?.cancel();
    _isBlinking = false;
    _speakFallbackStartMs = DateTime.now().millisecondsSinceEpoch;
    _lastVisemeSwitchMs = 0;

    if (!_ticker.isActive && !widget.isCustomFile) {
      _ticker.start();
    }
    _recomputeSlot(updateState: true);
  }

  void _stopSpeakingFallback() {
    if (_ticker.isActive) {
      _ticker.stop();
    }
    _currentViseme = 0;
    _lastVisemeSwitchMs = 0;
    if (widget.enableLifeMotion) {
      _scheduleNextBlink();
      _scheduleNextWave();
    }
    _recomputeSlot(updateState: true);
  }

  void _onTick(Duration _) {
    if (!mounted || !widget.isSpeaking || widget.isCustomFile || _useSmoothWebp) {
      if (_ticker.isActive) _ticker.stop();
      return;
    }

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
      final elapsed = max(0, nowMs - _speakFallbackStartMs);
      final step = (elapsed ~/ 135) % _fallbackCadence.length;
      desired = _fallbackCadence[step];
    }

    desired = _mapToAvailableViseme(desired);

    // Calmer 95ms minimum viseme hold for fallback static PNG mode so mouth
    // never flickers or feels fast-forwarded.
    final sinceSwitch = nowMs - _lastVisemeSwitchMs;
    if (desired != _currentViseme &&
        (sinceSwitch >= 95 || _lastVisemeSwitchMs == 0)) {
      _currentViseme = desired;
      _lastVisemeSwitchMs = nowMs;
      _recomputeSlot(updateState: true);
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
    if (!widget.enableLifeMotion || !_hasValidBlink || _useSmoothWebp) return;

    final delayMs = 2800 + _rng.nextInt(2600);
    _blinkTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || _useSmoothWebp) return;
      if (widget.isSpeaking || _isWaving || _isWinking) {
        _scheduleNextBlink();
        return;
      }
      _isBlinking = true;
      _recomputeSlot(updateState: true);
      _blinkResetTimer?.cancel();
      _blinkResetTimer = Timer(
        Duration(milliseconds: 140 + _rng.nextInt(45)),
        () {
          if (!mounted) return;
          _isBlinking = false;
          _recomputeSlot(updateState: true);
          _scheduleNextBlink();
        },
      );
    });
  }

  void _scheduleNextWave() {
    _waveTimer?.cancel();
    if (!widget.enableLifeMotion ||
        (!_hasValidWave && !_hasValidWink) ||
        _useSmoothWebp) {
      return;
    }

    final delayMs = 7000 + _rng.nextInt(4200);
    _waveTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || _useSmoothWebp) return;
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
    _recomputeSlot(updateState: true);
    _waveResetTimer?.cancel();
    _waveResetTimer = Timer(Duration(milliseconds: durationMs), () {
      if (!mounted) return;
      _isWaving = false;
      _recomputeSlot(updateState: true);
    });
  }

  void _triggerBriefWink({required int durationMs}) {
    if (!_hasValidWink) return;
    _isWaving = false;
    _isWinking = true;
    _recomputeSlot(updateState: true);
    _waveResetTimer?.cancel();
    _waveResetTimer = Timer(Duration(milliseconds: durationMs), () {
      if (!mounted) return;
      _isWinking = false;
      _recomputeSlot(updateState: true);
    });
  }

  void _recomputeSlot({required bool updateState}) {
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

  @override
  void dispose() {
    _cancelFallbackTimers();
    _ticker.dispose();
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

  Widget _buildWebpLoopSlot(String assetPath) {
    return Image.asset(
      assetPath,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) {
        if (!_webpUnavailableForCurrentPet) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_webpUnavailableForCurrentPet) {
              setState(() {
                _webpUnavailableForCurrentPet = true;
                if (widget.enableLifeMotion) {
                  _scheduleNextBlink();
                  _scheduleNextWave();
                }
                if (widget.isSpeaking) {
                  _beginSpeakingFallback();
                }
              });
            }
          });
        }
        return _buildAssetSlot(widget.imagePath);
      },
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
    } else if (_useSmoothWebp) {
      // Smooth 1.0x 24fps boomerang RGBA Animated WebP loops extracted straight
      // from Google Flow Veo 3.1 - Lite videos! Both stay hot in GPU cache.
      body = SizedBox(
        width: widget.size,
        height: widget.size,
        child: IndexedStack(
          index: widget.isSpeaking ? 1 : 0,
          alignment: Alignment.bottomCenter,
          children: [
            _buildWebpLoopSlot(_idleLoopPath!),
            _buildWebpLoopSlot(_talkLoopPath!),
          ],
        ),
      );
    } else {
      body = SizedBox(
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

    return RepaintBoundary(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: widget.opacity.clamp(0.35, 1.0),
        child: body,
      ),
    );
  }
}
