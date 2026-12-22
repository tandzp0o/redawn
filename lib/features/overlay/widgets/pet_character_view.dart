import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:material_ui/material_ui.dart';

/// Living Animated Pet Engine (cross-platform pure Flutter for Android + iOS).
///
/// Features:
/// - Smooth idle breathing, bobbing & subtle sway tailored by [animationStyle]:
///   `'gentle' | 'bouncy' | 'poised' | 'cool' | 'cat_playful'`.
/// - Natural randomized eye blinking when at rest (`blinkImagePath`).
/// - Real-time audio-synced lip-sync (`isSpeaking`): cycles between [imagePath]
///   (closed mouth) and [talkImagePath] (open mouth) with subtle speech nod,
///   and SNAPS IMMEDIATELY back to closed-mouth [imagePath] the moment audio ends.
/// - Native animated `.gif` / `.webp` custom pet playback (`Image.file` with
///   `gaplessPlayback: true`).
class PetCharacterView extends StatefulWidget {
  const PetCharacterView({
    super.key,
    required this.imagePath,
    this.talkImagePath,
    this.blinkImagePath,
    this.isCustomFile = false,
    this.size = 96,
    this.opacity = 1.0,
    this.isSpeaking = false,
    this.animationStyle = 'gentle',
    this.enableLifeMotion = true,
  });

  final String imagePath;
  final String? talkImagePath;
  final String? blinkImagePath;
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
  late final AnimationController _breathCtrl;
  final Random _rng = Random();
  Timer? _blinkTimer;
  Timer? _blinkResetTimer;
  Timer? _lipSyncTimer;

  bool _isBlinking = false;
  bool _mouthOpen = false;
  String? _lastPrecachedKey;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
      vsync: this,
      duration: _breathDurationFor(widget.animationStyle),
    );
    if (widget.enableLifeMotion) {
      _breathCtrl.repeat(reverse: true);
      _scheduleNextBlink();
    }
    if (widget.isSpeaking) {
      _startLipSync();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheFrames();
  }

  @override
  void didUpdateWidget(covariant PetCharacterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationStyle != widget.animationStyle) {
      _breathCtrl.duration = _breathDurationFor(widget.animationStyle);
      if (widget.enableLifeMotion && !_breathCtrl.isAnimating) {
        _breathCtrl.repeat(reverse: true);
      }
    }
    if (oldWidget.enableLifeMotion != widget.enableLifeMotion) {
      if (widget.enableLifeMotion) {
        _breathCtrl.repeat(reverse: true);
        _scheduleNextBlink();
      } else {
        _breathCtrl.stop();
        _blinkTimer?.cancel();
        _blinkResetTimer?.cancel();
        if (_isBlinking) setState(() => _isBlinking = false);
      }
    }
    if (oldWidget.isSpeaking != widget.isSpeaking) {
      if (widget.isSpeaking) {
        _startLipSync();
      } else {
        _stopLipSync();
      }
    }
    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.talkImagePath != widget.talkImagePath ||
        oldWidget.blinkImagePath != widget.blinkImagePath) {
      _precacheFrames();
    }
  }

  Duration _breathDurationFor(String style) {
    return switch (style) {
      'bouncy' => const Duration(milliseconds: 1950),
      'cat_playful' => const Duration(milliseconds: 2150),
      'cool' => const Duration(milliseconds: 3400),
      'poised' => const Duration(milliseconds: 3100),
      _ => const Duration(milliseconds: 2700),
    };
  }

  void _precacheFrames() {
    if (widget.isCustomFile) return;
    final key =
        '${widget.imagePath}|${widget.talkImagePath ?? ''}|${widget.blinkImagePath ?? ''}';
    if (key == _lastPrecachedKey) return;
    _lastPrecachedKey = key;
    for (final path in [
      widget.imagePath,
      if (widget.talkImagePath != null && widget.talkImagePath!.isNotEmpty)
        widget.talkImagePath!,
      if (widget.blinkImagePath != null && widget.blinkImagePath!.isNotEmpty)
        widget.blinkImagePath!,
    ]) {
      unawaited(
        precacheImage(AssetImage(path), context).catchError((_) {}),
      );
    }
  }

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();
    if (!widget.enableLifeMotion) return;
    final hasBlink = !widget.isCustomFile &&
        widget.blinkImagePath != null &&
        widget.blinkImagePath!.isNotEmpty;
    if (!hasBlink) return;

    final delayMs = 2700 + _rng.nextInt(2600);
    _blinkTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      if (widget.isSpeaking) {
        _scheduleNextBlink();
        return;
      }
      setState(() => _isBlinking = true);
      _blinkResetTimer?.cancel();
      _blinkResetTimer = Timer(
        Duration(milliseconds: 120 + _rng.nextInt(55)),
        () {
          if (!mounted) return;
          setState(() => _isBlinking = false);
          _scheduleNextBlink();
        },
      );
    });
  }

  void _startLipSync() {
    _lipSyncTimer?.cancel();
    _blinkResetTimer?.cancel();
    if (_isBlinking) {
      _isBlinking = false;
    }
    final hasTalk = !widget.isCustomFile &&
        widget.talkImagePath != null &&
        widget.talkImagePath!.isNotEmpty;
    if (!hasTalk) {
      setState(() => _mouthOpen = true);
      return;
    }
    setState(() => _mouthOpen = true);
    void scheduleTick() {
      if (!mounted || !widget.isSpeaking) return;
      // Slightly varied syllable cadence looks more natural than a metronome.
      final ms = _mouthOpen ? (135 + _rng.nextInt(95)) : (90 + _rng.nextInt(70));
      _lipSyncTimer = Timer(Duration(milliseconds: ms), () {
        if (!mounted || !widget.isSpeaking) return;
        setState(() => _mouthOpen = !_mouthOpen);
        scheduleTick();
      });
    }

    scheduleTick();
  }

  void _stopLipSync() {
    _lipSyncTimer?.cancel();
    _lipSyncTimer = null;
    if (_mouthOpen && mounted) {
      setState(() => _mouthOpen = false);
    }
    if (widget.enableLifeMotion) {
      _scheduleNextBlink();
    }
  }

  String _activeAssetPath() {
    if (widget.isSpeaking &&
        _mouthOpen &&
        widget.talkImagePath != null &&
        widget.talkImagePath!.isNotEmpty) {
      return widget.talkImagePath!;
    }
    if (!widget.isSpeaking &&
        _isBlinking &&
        widget.blinkImagePath != null &&
        widget.blinkImagePath!.isNotEmpty) {
      return widget.blinkImagePath!;
    }
    return widget.imagePath;
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blinkResetTimer?.cancel();
    _lipSyncTimer?.cancel();
    _breathCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget img;
    if (widget.isCustomFile && widget.imagePath.isNotEmpty) {
      img = ClipRRect(
        borderRadius: BorderRadius.circular(widget.size * 0.24),
        child: Image.file(
          File(widget.imagePath),
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => Image.asset(
            'assets/pets/gentle_female/idle.png',
            width: widget.size,
            height: widget.size,
            fit: BoxFit.contain,
            gaplessPlayback: true,
          ),
        ),
      );
    } else {
      final path = _activeAssetPath();
      img = Image.asset(
        path,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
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

    if (!widget.enableLifeMotion) {
      return AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: widget.opacity.clamp(0.35, 1.0),
        child: img,
      );
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: widget.opacity.clamp(0.35, 1.0),
      child: AnimatedBuilder(
        animation: _breathCtrl,
        builder: (context, child) {
          final wave = sin(_breathCtrl.value * pi);
          final sway = sin(_breathCtrl.value * pi * 2 - pi / 2);

          final double bobAmp;
          final double scaleYBase;
          final double rotAmp;
          switch (widget.animationStyle) {
            case 'bouncy':
              bobAmp = 4.2;
              scaleYBase = 0.022;
              rotAmp = 0.022;
              break;
            case 'cat_playful':
              bobAmp = 3.8;
              scaleYBase = 0.025;
              rotAmp = 0.032;
              break;
            case 'cool':
              bobAmp = 1.6;
              scaleYBase = 0.011;
              rotAmp = 0.008;
              break;
            case 'poised':
              bobAmp = 2.0;
              scaleYBase = 0.014;
              rotAmp = 0.010;
              break;
            default:
              bobAmp = 2.8;
              scaleYBase = 0.017;
              rotAmp = 0.015;
          }

          final speakPop = widget.isSpeaking ? 1.032 : 1.0;
          final speakNod = (widget.isSpeaking && _mouthOpen) ? -2.2 : 0.0;
          final speakTilt = (widget.isSpeaking && _mouthOpen) ? 0.012 : 0.0;

          return Transform.translate(
            offset: Offset(0, -wave * bobAmp + speakNod),
            child: Transform.rotate(
              angle: sway * rotAmp + speakTilt,
              alignment: Alignment.bottomCenter,
              child: Transform.scale(
                scaleX: (1.0 - wave * scaleYBase * 0.35) * speakPop,
                scaleY: (1.0 + wave * scaleYBase) * speakPop,
                alignment: Alignment.bottomCenter,
                child: child,
              ),
            ),
          );
        },
        child: img,
      ),
    );
  }
}
