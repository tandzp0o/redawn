import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:window_manager/window_manager.dart';

/// Manages Windows/macOS/Linux native window sizing, rounded corners, and the
/// Always-on-Top compact "Pet Mini góc màn hình" mode (equivalent to Android's
/// floating Pet Overlay). Complete no-op on Android/iOS/Web.
class DesktopWindowService {
  DesktopWindowService._();

  static final DesktopWindowService instance = DesktopWindowService._();

  static bool get isSupported =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  final ValueNotifier<bool> isMiniPetModeNotifier = ValueNotifier<bool>(false);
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

  Future<void> enterMiniPetMode() async {
    final win = _currentWindow();
    if (win == null) {
      isMiniPetModeNotifier.value = true;
      return;
    }
    try {
      final cur = win.size.toSize();
      if (cur.width >= 600 && cur.height >= 480) {
        _lastNormalSize = cur;
      }
      if (win.isMaximized) {
        win.unmaximize();
      }
      win.minimumSize = const Size(276, 344).toNative();
      win.setSize(const Size(304, 386).toNative(), false);
      win.isAlwaysOnTop = true;
      win.titleBarStyle = TitleBarStyle.hidden;
      win.setCornerPreference(WindowCornerPreference.round);
      isMiniPetModeNotifier.value = true;
    } catch (e) {
      debugPrint('DesktopWindowService.enterMiniPetMode: $e');
    }
  }

  Future<void> exitMiniPetMode() async {
    final win = _currentWindow();
    if (win == null) {
      isMiniPetModeNotifier.value = false;
      return;
    }
    try {
      win.isAlwaysOnTop = false;
      win.titleBarStyle = TitleBarStyle.normal;
      win.minimumSize = const Size(820, 620).toNative();
      win.setSize(_lastNormalSize.toNative(), false);
      win.center();
      win.focus();
      isMiniPetModeNotifier.value = false;
    } catch (e) {
      debugPrint('DesktopWindowService.exitMiniPetMode: $e');
    }
  }

  Future<void> toggleMiniPetMode() async {
    if (isMiniPetMode) {
      await exitMiniPetMode();
    } else {
      await enterMiniPetMode();
    }
  }
}
