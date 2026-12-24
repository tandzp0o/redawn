import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Separated modular animation clips extracted per character so mouth motion,
/// eye blinks, warm smiles, empathetic head tilts, and hand/arm gestures play
/// independently and stitch cleanly without repetitive 2-second full-body loops.
enum PetClipKind {
  idleBreath('seg_idle_breath.webp', isLooping: true),
  blink('seg_blink.webp', isLooping: false),
  smile('seg_smile.webp', isLooping: false),
  headTilt('seg_head_tilt.webp', isLooping: false),
  handAction('seg_hand_action.webp', isLooping: false),
  talkLoop('seg_talk_loop.webp', isLooping: true);

  const PetClipKind(this.fileName, {required this.isLooping});

  final String fileName;
  final bool isLooping;

  String assetPathFor(String petDir) => '$petDir/segments/$fileName';
}

/// Decoded RGBA frame sequence for one modular WebP clip.
class DecodedPetClip {
  const DecodedPetClip({
    required this.kind,
    required this.frames,
    required this.frameDurationsMs,
    required this.totalDurationMs,
  });

  final PetClipKind kind;
  final List<ui.Image> frames;
  final List<int> frameDurationsMs;
  final int totalDurationMs;

  bool get isValid => frames.isNotEmpty;

  int frameIndexAt(int elapsedMs) {
    if (frames.length <= 1 || totalDurationMs <= 0) return 0;
    final t = kind.isLooping
        ? (elapsedMs % totalDurationMs)
        : elapsedMs.clamp(0, totalDurationMs - 1);
    var acc = 0;
    for (var i = 0; i < frameDurationsMs.length; i++) {
      acc += frameDurationsMs[i];
      if (t < acc) return i;
    }
    return frames.length - 1;
  }

  void dispose() {
    for (final img in frames) {
      img.dispose();
    }
  }
}

class DecodedPetClipSet {
  const DecodedPetClipSet({
    required this.petDir,
    required this.clips,
  });

  final String petDir;
  final Map<PetClipKind, DecodedPetClip> clips;

  DecodedPetClip? operator [](PetClipKind kind) => clips[kind];

  bool get hasCoreClips =>
      clips[PetClipKind.idleBreath]?.isValid == true &&
      clips[PetClipKind.talkLoop]?.isValid == true;

  void dispose() {
    for (final clip in clips.values) {
      clip.dispose();
    }
  }
}

/// Reference-counted LRU cache of decoded modular WebP clip sets (`maxPets = 3`).
///
/// Decoding directly via `rootBundle.load` + `ui.instantiateImageCodec` avoids
/// Flutter `ImageCache`'s shared `MultiFrameImageStreamCompleter`, guaranteeing
/// exact frame-0 resets on one-shot gestures and clean dual-frame crossfades.
class PetSegmentCache {
  PetSegmentCache._();

  static const int maxCachedPets = 3;

  static final LinkedHashMap<String, DecodedPetClipSet> _cache =
      LinkedHashMap<String, DecodedPetClipSet>();
  static final Map<String, int> _refCounts = <String, int>{};
  static final Map<String, Future<DecodedPetClipSet?>> _inFlight =
      <String, Future<DecodedPetClipSet?>>{};
  static final Set<String> _unavailableDirs = <String>{};

  static bool isMarkedUnavailable(String petDir) =>
      _unavailableDirs.contains(petDir);

  /// Clears cached unavailable marks (useful in tests or hot reload).
  static void resetUnavailable() => _unavailableDirs.clear();

  static DecodedPetClipSet? acquireSync(String petDir) {
    final existing = _cache.remove(petDir);
    if (existing == null) return null;
    _cache[petDir] = existing;
    _refCounts[petDir] = (_refCounts[petDir] ?? 0) + 1;
    return existing;
  }

  static Future<DecodedPetClipSet?> acquire(String petDir) async {
    if (_unavailableDirs.contains(petDir)) return null;

    final hit = acquireSync(petDir);
    if (hit != null) return hit;

    final pending = _inFlight[petDir];
    if (pending != null) {
      final resolved = await pending;
      if (resolved != null) {
        _refCounts[petDir] = (_refCounts[petDir] ?? 0) + 1;
      }
      return resolved;
    }

    final future = _loadPetSet(petDir);
    _inFlight[petDir] = future;
    try {
      final loaded = await future;
      if (loaded != null) {
        _cache[petDir] = loaded;
        _refCounts[petDir] = (_refCounts[petDir] ?? 0) + 1;
        _evictIfNeeded();
      } else {
        _unavailableDirs.add(petDir);
      }
      return loaded;
    } finally {
      _inFlight.remove(petDir);
    }
  }

  static void release(String petDir) {
    final next = (_refCounts[petDir] ?? 0) - 1;
    if (next <= 0) {
      _refCounts.remove(petDir);
      _evictIfNeeded();
    } else {
      _refCounts[petDir] = next;
    }
  }

  static void _evictIfNeeded() {
    if (_cache.length <= maxCachedPets) return;
    final keysToCheck = _cache.keys.toList();
    for (final key in keysToCheck) {
      if (_cache.length <= maxCachedPets) break;
      if ((_refCounts[key] ?? 0) > 0) continue;
      final removed = _cache.remove(key);
      removed?.dispose();
    }
  }

  static Future<DecodedPetClipSet?> _loadPetSet(String petDir) async {
    final map = <PetClipKind, DecodedPetClip>{};
    try {
      for (final kind in PetClipKind.values) {
        final clip = await _decodeSingleClip(petDir, kind);
        if (clip != null && clip.isValid) {
          map[kind] = clip;
        }
      }
      final set = DecodedPetClipSet(petDir: petDir, clips: map);
      if (!set.hasCoreClips) {
        set.dispose();
        return null;
      }
      return set;
    } catch (_) {
      for (final clip in map.values) {
        clip.dispose();
      }
      return null;
    }
  }

  static Future<DecodedPetClip?> _decodeSingleClip(
    String petDir,
    PetClipKind kind,
  ) async {
    ui.Codec? codec;
    final frames = <ui.Image>[];
    final durations = <int>[];
    try {
      final data = await rootBundle.load(kind.assetPathFor(petDir));
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      codec = await ui.instantiateImageCodec(bytes);
      final count = codec.frameCount;
      var total = 0;
      for (var i = 0; i < count; i++) {
        final frameInfo = await codec.getNextFrame();
        frames.add(frameInfo.image);
        final rawMs = frameInfo.duration.inMilliseconds;
        final ms = rawMs > 0 ? rawMs : 42; // 24fps default
        durations.add(ms);
        total += ms;
      }
      return DecodedPetClip(
        kind: kind,
        frames: frames,
        frameDurationsMs: durations,
        totalDurationMs: total > 0 ? total : frames.length * 42,
      );
    } catch (_) {
      for (final f in frames) {
        f.dispose();
      }
      return null;
    } finally {
      codec?.dispose();
    }
  }
}

/// Real-time choreography director that stitches separated one-shot gesture
/// clips (`blink`, `smile`, `headTilt`, `handAction`) with calm `idleBreath`
/// and isolated mouth/face `talkLoop` based on audio lip-sync & emotion tags.
class PetMotionController {
  PetMotionController({
    required this.animationStyle,
    math.Random? random,
  }) : _rng = random ?? math.Random();

  static const int crossfadeDurationMs = 110;
  static const int silenceMouthCloseMs = 165;
  static const int pauseBlinkThresholdMs = 260;

  String animationStyle;
  final math.Random _rng;

  DecodedPetClipSet? _clipSet;
  PetClipKind _activeClip = PetClipKind.idleBreath;
  int _clipElapsedMs = 0;
  int _lastFrameIdx = 0;

  ui.Image? _prevImage;
  int _crossfadeElapsedMs = crossfadeDurationMs;

  int _nextBlinkInMs = 3200;
  bool _pendingDoubleBlink = false;
  int _nextMicroActInMs = 8800;
  PetClipKind? _lastMicroAct;

  bool _wasSpeaking = false;
  int _speechElapsedMs = 0;
  int _silenceRunMs = 0;
  int _nextSpeechGestureAtMs = 7800;
  bool _didEntryGestureForUtterance = false;
  int _entryGestureHoldMs = 0;
  String _lastEmotionTag = 'neutral';

  PetClipKind get activeClip => _activeClip;
  ui.Image? get previousImage =>
      _crossfadeElapsedMs < crossfadeDurationMs ? _prevImage : null;

  double get crossfadeProgress =>
      (_crossfadeElapsedMs / crossfadeDurationMs).clamp(0.0, 1.0);

  ui.Image? get currentImage {
    final set = _clipSet;
    if (set == null) return null;
    // Closed-mouth calm anchor frame during silence pauses inside speech.
    if (_wasSpeaking &&
        _activeClip == PetClipKind.talkLoop &&
        _silenceRunMs >= silenceMouthCloseMs) {
      final idle = set[PetClipKind.idleBreath];
      if (idle != null && idle.isValid) return idle.frames.first;
    }
    final clip = set[_activeClip] ?? set[PetClipKind.idleBreath];
    if (clip == null || !clip.isValid) return null;
    final idx = _lastFrameIdx.clamp(0, clip.frames.length - 1);
    return clip.frames[idx];
  }

  void attachClips(DecodedPetClipSet? clipSet) {
    _clipSet = clipSet;
    _activeClip = PetClipKind.idleBreath;
    _clipElapsedMs = 0;
    _lastFrameIdx = 0;
    _prevImage = null;
    _crossfadeElapsedMs = crossfadeDurationMs;
    _scheduleNextBlink();
    _scheduleNextMicroAct();
  }

  void notifyEmotionTagChanged(String emotionTag, {required bool isSpeaking}) {
    final normalized = emotionTag.toLowerCase().trim();
    if (normalized == _lastEmotionTag) return;
    _lastEmotionTag = normalized;
    if (normalized == 'neutral' || _clipSet == null) return;

    final gesture = _gestureForEmotion(normalized);
    if (gesture != null && !isSpeaking) {
      _switchTo(gesture);
    }
  }

  /// Advances director state by [dtMs] milliseconds.
  /// Returns `true` when the rendered frame or crossfade alpha changed.
  bool tick({
    required int dtMs,
    required bool isSpeaking,
    required String emotionTag,
    required String lipSyncEnvelope,
    required int lipSyncFrameMs,
    required int lipSyncStartedAtMs,
    required int nowEpochMs,
  }) {
    final set = _clipSet;
    if (set == null || !set.hasCoreClips || dtMs <= 0) return false;

    final clampedDt = dtMs.clamp(1, 80);
    final prevImgBefore = currentImage;
    final prevCrossfade = crossfadeProgress;

    if (_crossfadeElapsedMs < crossfadeDurationMs) {
      _crossfadeElapsedMs =
          (_crossfadeElapsedMs + clampedDt).clamp(0, crossfadeDurationMs);
    }

    // Detect speaking edge transitions.
    if (isSpeaking && !_wasSpeaking) {
      _wasSpeaking = true;
      _speechElapsedMs = 0;
      _silenceRunMs = 0;
      _nextSpeechGestureAtMs = 7500 + _rng.nextInt(2500);
      _didEntryGestureForUtterance = false;
      _entryGestureHoldMs = 0;
      final entry = _gestureForEmotion(emotionTag.toLowerCase().trim());
      if (entry != null && set[entry]?.isValid == true) {
        _didEntryGestureForUtterance = true;
        _entryGestureHoldMs = entry == PetClipKind.handAction ? 760 : 620;
        _switchTo(entry);
      } else {
        _switchTo(PetClipKind.talkLoop);
      }
    } else if (!isSpeaking && _wasSpeaking) {
      _wasSpeaking = false;
      _silenceRunMs = 0;
      _speechElapsedMs = 0;
      final closing = (animationStyle == 'cool' || emotionTag == 'strict')
          ? PetClipKind.blink
          : PetClipKind.smile;
      if (set[closing]?.isValid == true) {
        _switchTo(closing);
      } else {
        _switchTo(PetClipKind.idleBreath);
      }
      _scheduleNextBlink();
      _scheduleNextMicroAct();
    }

    _clipElapsedMs += clampedDt;

    if (isSpeaking) {
      _tickSpeaking(
        dtMs: clampedDt,
        lipSyncEnvelope: lipSyncEnvelope,
        lipSyncFrameMs: lipSyncFrameMs,
        lipSyncStartedAtMs: lipSyncStartedAtMs,
        nowEpochMs: nowEpochMs,
      );
    } else {
      _tickIdle(dtMs: clampedDt);
    }

    final clip = set[_activeClip] ?? set[PetClipKind.idleBreath]!;
    if (!clip.kind.isLooping && _clipElapsedMs >= clip.totalDurationMs) {
      // One-shot finished: return to talkLoop if speaking, else idleBreath.
      if (isSpeaking) {
        _switchTo(PetClipKind.talkLoop);
      } else {
        _switchTo(PetClipKind.idleBreath);
        if (_pendingDoubleBlink) {
          _pendingDoubleBlink = false;
          _nextBlinkInMs = 175 + _rng.nextInt(60);
        }
      }
    }

    final activeClipObj = set[_activeClip] ?? set[PetClipKind.idleBreath]!;
    final shouldFreezeMouth = _wasSpeaking &&
        _activeClip == PetClipKind.talkLoop &&
        _silenceRunMs >= silenceMouthCloseMs;
    if (!shouldFreezeMouth) {
      _lastFrameIdx = activeClipObj.frameIndexAt(_clipElapsedMs);
    }

    final imgAfter = currentImage;
    return !identical(prevImgBefore, imgAfter) ||
        (prevCrossfade - crossfadeProgress).abs() > 0.005;
  }

  void _tickIdle({required int dtMs}) {
    if (_activeClip != PetClipKind.idleBreath) return;

    _nextBlinkInMs -= dtMs;
    if (_nextBlinkInMs <= 0) {
      final hasBlink = _clipSet?[PetClipKind.blink]?.isValid == true;
      if (hasBlink) {
        _switchTo(PetClipKind.blink);
        _pendingDoubleBlink = _rng.nextInt(100) < 18;
      }
      _scheduleNextBlink();
      return;
    }

    _nextMicroActInMs -= dtMs;
    if (_nextMicroActInMs <= 0) {
      final pick = _pickWeightedIdleMicroAct();
      if (pick != null) {
        _lastMicroAct = pick;
        _switchTo(pick);
      }
      _scheduleNextMicroAct();
    }
  }

  void _tickSpeaking({
    required int dtMs,
    required String lipSyncEnvelope,
    required int lipSyncFrameMs,
    required int lipSyncStartedAtMs,
    required int nowEpochMs,
  }) {
    _speechElapsedMs += dtMs;

    final viseme = _resolveViseme(
      lipSyncEnvelope: lipSyncEnvelope,
      lipSyncFrameMs: lipSyncFrameMs,
      lipSyncStartedAtMs: lipSyncStartedAtMs,
      nowEpochMs: nowEpochMs,
    );

    if (viseme == 0) {
      _silenceRunMs += dtMs;
    } else {
      _silenceRunMs = 0;
    }

    // If playing an opening gesture, smoothly hand off to mouth talk loop
    // once the gesture completes its greeting beat and voiced audio is live.
    if (_didEntryGestureForUtterance &&
        _activeClip != PetClipKind.talkLoop &&
        !_activeClip.isLooping) {
      if (_clipElapsedMs >= _entryGestureHoldMs && viseme > 0) {
        _didEntryGestureForUtterance = false;
        _switchTo(PetClipKind.talkLoop);
      }
      return;
    }

    // Trigger natural blink or subtle emotional gesture during longer pauses
    // (especially effective in 20-30s continuous Radio broadcasts!).
    if (_activeClip == PetClipKind.talkLoop) {
      if (_speechElapsedMs >= _nextSpeechGestureAtMs &&
          _silenceRunMs >= 140) {
        _nextSpeechGestureAtMs = _speechElapsedMs + 8200 + _rng.nextInt(2600);
        final gesture = _rng.nextBool()
            ? PetClipKind.headTilt
            : PetClipKind.smile;
        if (_clipSet?[gesture]?.isValid == true) {
          _switchTo(gesture);
          return;
        }
      }
      if (_silenceRunMs >= pauseBlinkThresholdMs && _nextBlinkInMs <= 0) {
        if (_clipSet?[PetClipKind.blink]?.isValid == true) {
          _switchTo(PetClipKind.blink);
          _scheduleNextBlink();
          return;
        }
      } else {
        _nextBlinkInMs -= dtMs;
      }
    }
  }

  int _resolveViseme({
    required String lipSyncEnvelope,
    required int lipSyncFrameMs,
    required int lipSyncStartedAtMs,
    required int nowEpochMs,
  }) {
    if (lipSyncEnvelope.isNotEmpty &&
        lipSyncFrameMs > 0 &&
        lipSyncStartedAtMs > 0) {
      final elapsed = nowEpochMs - lipSyncStartedAtMs;
      if (elapsed < 0) return 0;
      final idx = elapsed ~/ lipSyncFrameMs;
      if (idx >= lipSyncEnvelope.length) return 0;
      return (lipSyncEnvelope.codeUnitAt(idx) - 48).clamp(0, 3);
    }
    // Natural fallback cadence with brief 220ms breath pause every 3.4s.
    final phase = _speechElapsedMs % 3400;
    return phase >= 3180 ? 0 : 2;
  }

  void _switchTo(PetClipKind next) {
    final set = _clipSet;
    if (set == null || set[next]?.isValid != true) return;
    if (next == _activeClip && next.isLooping) return;

    _prevImage = currentImage;
    _crossfadeElapsedMs = _prevImage != null ? 0 : crossfadeDurationMs;
    _activeClip = next;
    _clipElapsedMs = 0;
    _lastFrameIdx = 0;
  }

  PetClipKind? _gestureForEmotion(String tag) {
    return switch (tag) {
      'greeting' ||
      'happy' ||
      'proud' ||
      'cheering' ||
      'small_joy' ||
      'morning_checkin' ||
      'gratitude' =>
        PetClipKind.handAction,
      'comforting' ||
      'listening' ||
      'sad' ||
      'stress' ||
      'burnout' ||
      'loneliness' ||
      'self_doubt' ||
      'overthinking' ||
      'relationship' ||
      'anxiety_future' ||
      'tired' ||
      'insomnia' ||
      'night_reflection' ||
      'strict' ||
      'need_discipline' =>
        PetClipKind.headTilt,
      'warm' || 'calm' || 'procrastinate' || 'radio' => PetClipKind.smile,
      _ => null,
    };
  }

  PetClipKind? _pickWeightedIdleMicroAct() {
    final set = _clipSet;
    if (set == null) return null;

    final weighted = switch (animationStyle) {
      'bouncy' || 'cat_playful' => const [
          PetClipKind.smile,
          PetClipKind.handAction,
          PetClipKind.headTilt,
          PetClipKind.smile,
        ],
      'cool' => const [
          PetClipKind.headTilt,
          PetClipKind.handAction,
          PetClipKind.headTilt,
        ],
      'poised' => const [
          PetClipKind.headTilt,
          PetClipKind.smile,
          PetClipKind.handAction,
        ],
      _ => const [
          PetClipKind.headTilt,
          PetClipKind.smile,
          PetClipKind.headTilt,
          PetClipKind.handAction,
        ],
    };

    final candidates = weighted
        .where((k) => set[k]?.isValid == true && k != _lastMicroAct)
        .toList();
    if (candidates.isEmpty) {
      final any = weighted.where((k) => set[k]?.isValid == true).toList();
      if (any.isEmpty) return null;
      return any[_rng.nextInt(any.length)];
    }
    return candidates[_rng.nextInt(candidates.length)];
  }

  void _scheduleNextBlink() {
    _nextBlinkInMs = 2800 + _rng.nextInt(2600);
  }

  void _scheduleNextMicroAct() {
    _nextMicroActInMs = 8000 + _rng.nextInt(5500);
  }
}

/// Renders one modular `ui.Image` frame (or dual-frame alpha crossfade during
/// the 110ms transition window) bottom-anchored with zero GPU waste.
class PetSegmentPainter extends CustomPainter {
  const PetSegmentPainter({
    required this.currentImage,
    this.previousImage,
    this.crossfadeProgress = 1.0,
    this.isDepthShadow = false,
  });

  final ui.Image? currentImage;
  final ui.Image? previousImage;
  final double crossfadeProgress;
  final bool isDepthShadow;

  @override
  void paint(Canvas canvas, Size size) {
    final img = currentImage;
    if (img == null || size.isEmpty) return;

    final dst = _fitContainBottomCenter(
      Size(img.width.toDouble(), img.height.toDouble()),
      size,
    );
    final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());

    if (isDepthShadow) {
      final shadowPaint = Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = const ui.ColorFilter.mode(
          Color(0x28000000),
          BlendMode.srcIn,
        );
      canvas.drawImageRect(img, src, dst, shadowPaint);
      return;
    }

    final prev = previousImage;
    if (prev != null && crossfadeProgress < 0.995) {
      final prevSrc =
          Rect.fromLTWH(0, 0, prev.width.toDouble(), prev.height.toDouble());
      final prevDst = _fitContainBottomCenter(
        Size(prev.width.toDouble(), prev.height.toDouble()),
        size,
      );
      final ease = Curves.easeOut.transform(crossfadeProgress.clamp(0.0, 1.0));

      final prevPaint = Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, (1.0 - ease).clamp(0.0, 1.0));
      canvas.drawImageRect(prev, prevSrc, prevDst, prevPaint);

      final currPaint = Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, ease.clamp(0.0, 1.0));
      canvas.drawImageRect(img, src, dst, currPaint);
      return;
    }

    canvas.drawImageRect(
      img,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  Rect _fitContainBottomCenter(Size input, Size output) {
    final scale = math.min(output.width / input.width, output.height / input.height);
    final w = input.width * scale;
    final h = input.height * scale;
    final dx = (output.width - w) * 0.5;
    final dy = output.height - h;
    return Rect.fromLTWH(dx, dy, w, h);
  }

  @override
  bool shouldRepaint(covariant PetSegmentPainter oldDelegate) {
    return !identical(oldDelegate.currentImage, currentImage) ||
        !identical(oldDelegate.previousImage, previousImage) ||
        (oldDelegate.crossfadeProgress - crossfadeProgress).abs() > 0.005 ||
        oldDelegate.isDepthShadow != isDepthShadow;
  }
}

/// Delicate floating bokeh light motes rendered ONLY on Cinema/Hero stages
/// (`showAmbientAura == true`), giving the dynamic 2.5D Three-Kingdoms hero
/// card depth without putting any backdrop box on transparent overlays.
class PetAmbientMotesPainter extends CustomPainter {
  const PetAmbientMotesPainter({
    required this.phaseSeconds,
    required this.parallaxX,
    required this.parallaxY,
  });

  final double phaseSeconds;
  final double parallaxX;
  final double parallaxY;

  static const _motes = [
    (x: 0.16, y: 0.24, r: 3.1, speed: 0.55, drift: 0.0),
    (x: 0.84, y: 0.18, r: 2.5, speed: 0.72, drift: 1.4),
    (x: 0.78, y: 0.56, r: 3.6, speed: 0.44, drift: 2.8),
    (x: 0.22, y: 0.62, r: 2.3, speed: 0.63, drift: 4.1),
    (x: 0.50, y: 0.12, r: 2.1, speed: 0.80, drift: 5.2),
    (x: 0.89, y: 0.74, r: 2.8, speed: 0.51, drift: 3.3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final m in _motes) {
      final bobY = math.sin(phaseSeconds * m.speed + m.drift) * 6.0;
      final swayX = math.cos(phaseSeconds * m.speed * 0.8 + m.drift) * 4.5;
      final twinkle =
          (0.35 + 0.45 * (0.5 + 0.5 * math.sin(phaseSeconds * 1.4 + m.drift)))
              .clamp(0.15, 0.82);
      final center = Offset(
        size.width * m.x + swayX + parallaxX * 5.0,
        size.height * m.y + bobY + parallaxY * 4.0,
      );
      final paint = Paint()
        ..color = const Color(0xFFFFE5B8).withValues(alpha: twinkle * 0.65)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      canvas.drawCircle(center, m.r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant PetAmbientMotesPainter oldDelegate) {
    return (oldDelegate.phaseSeconds - phaseSeconds).abs() > 0.015 ||
        (oldDelegate.parallaxX - parallaxX).abs() > 0.01 ||
        (oldDelegate.parallaxY - parallaxY).abs() > 0.01;
  }
}
