import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

/// Manages Windows/macOS/Linux native window sizing, per-pixel transparent
/// frameless Always-on-Top Pet + Manga Comic Bubble overlay mode (mirrors
/// Android's floating Pet Overlay), and edge-anchored resizing so the Pet stays
/// completely stationary when its speech bubble pops open.
class DesktopWindowService {
  DesktopWindowService._();

  static final DesktopWindowService instance = DesktopWindowService._();

  static bool get isSupported =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  final ValueNotifier<bool> isMiniPetModeNotifier = ValueNotifier<bool>(false);
  Rect _savedNormalBounds = const Rect.fromLTWH(80, 60, 1180, 740);
  Size _lastNormalSize = const Size(1180, 740);

  bool get isMiniPetMode => isMiniPetModeNotifier.value;

  Window? _currentWindow() {
    if (!isSupported) return null;
    try {
      return WindowManager.instance.getCurrent();
    } catch (_) {
      return null;
    }
  }

  Future<void> configureInitialWindow() async {
    final win = _currentWindow();
    if (win == null) return;
    try {
      win.title = 'ReDawn — Bạn đồng hành & Đài phát thanh';
      win.minimumSize = const Size(820, 620).toNative();
      win.setCornerPreference(WindowCornerPreference.round);
    } catch (e) {
      debugPrint('DesktopWindowService.configureInitialWindow: $e');
    }
  }

  Future<void> enterMiniPetMode({
    String edgeSide = 'right',
    double scale = 1.0,
  }) async {
    final win = _currentWindow();
    if (win == null) {
      isMiniPetModeNotifier.value = true;
      return;
    }
    try {
      if (!isMiniPetMode) {
        final curBounds = win.bounds.toRect();
        if (curBounds.width >= 600 && curBounds.height >= 480) {
          _savedNormalBounds = curBounds;
          _lastNormalSize = curBounds.size;
        }
      }
      if (win.isMaximized) {
        win.unmaximize();
      }

      final clampedScale = scale.clamp(0.8, 1.3);
      final compactW = (176 * clampedScale).roundToDouble();
      final compactH = (206 * clampedScale).roundToDouble();

      // True transparent frameless floating Pet window on Windows DWM
      // (NO box frame, NO border, NO drop shadow rectangle!).
      win.isResizable = false;
      win.minimumSize = const Size(120, 130).toNative();
      win.setFrameless(true);
      win.hasShadow = false;
      win.backgroundColor = const Color(0x00000000).toNative();
      win.isAlwaysOnTop = true;

      // Anchor near bottom-right (or bottom-left) corner of current window.
      final cur = win.bounds.toRect();
      final double left = edgeSide == 'left'
          ? cur.left + 16
          : cur.right - compactW - 16;
      final double top = cur.bottom - compactH - 16;

      win.bounds = Rect.fromLTWH(left, top, compactW, compactH).toNative();
      isMiniPetModeNotifier.value = true;
    } catch (e) {
      debugPrint('DesktopWindowService.enterMiniPetMode: $e');
      isMiniPetModeNotifier.value = true;
    }
  }

  /// Resizes the transparent overlay canvas while keeping the Pet's anchored
  /// bottom corner fixed in place so popping out the manga speech bubble or
  /// quick menu NEVER makes the Pet jump sideways!
  void setOverlayCanvasSize(
    Size nextSize, {
    required String edgeSide,
  }) {
    final win = _currentWindow();
    if (win == null || !isMiniPetMode) return;
    try {
      final cur = win.bounds.toRect();
      final double newLeft = edgeSide == 'left'
          ? cur.left
          : cur.right - nextSize.width;
      final double newTop = cur.bottom - nextSize.height;
      win.bounds = Rect.fromLTWH(
        newLeft,
        newTop,
        nextSize.width,
        nextSize.height,
      ).toNative();
    } catch (e) {
      debugPrint('DesktopWindowService.setOverlayCanvasSize: $e');
    }
  }

  void startDragging() {
    final win = _currentWindow();
    if (win == null) return;
    try {
      win.startDragging();
    } catch (_) {}
  }

  Future<void> exitMiniPetMode() async {
    final win = _currentWindow();
    if (win == null) {
      isMiniPetModeNotifier.value = false;
      return;
    }
    try {
      win.isAlwaysOnTop = false;
      win.setFrameless(false);
      win.titleBarStyle = TitleBarStyle.normal;
      win.hasShadow = true;
      win.backgroundColor = const Color(0xFFFAF6F0).toNative();
      win.isResizable = true;
      win.minimumSize = const Size(820, 620).toNative();
      if (_savedNormalBounds.width >= 600 &&
          _savedNormalBounds.height >= 480) {
        win.bounds = _savedNormalBounds.toNative();
      } else {
        win.setSize(_lastNormalSize.toNative(), false);
        win.center();
      }
      win.focus();
      isMiniPetModeNotifier.value = false;
    } catch (e) {
      debugPrint('DesktopWindowService.exitMiniPetMode: $e');
      isMiniPetModeNotifier.value = false;
    }
  }

  Future<void> toggleMiniPetMode({
    String edgeSide = 'right',
    double scale = 1.0,
  }) async {
    if (isMiniPetMode) {
      await exitMiniPetMode();
    } else {
      await enterMiniPetMode(edgeSide: edgeSide, scale: scale);
    }
  }
}
