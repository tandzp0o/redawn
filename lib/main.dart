import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/app.dart';
import 'package:redawn/core/adapters/alarm_engine_adapter.dart';
import 'package:redawn/core/services/desktop_window_service.dart';
import 'package:redawn/features/overlay/overlay_app.dart';

/// Entry point for Android's floating Pet Overlay isolate.
@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OverlayPetApp());
}

Future<void> _initNotificationsSafely() async {
  if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
    return;
  }
  final plugin = FlutterLocalNotificationsPlugin();
  const darwinSettings = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );
  try {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notif_redawn'),
        iOS: darwinSettings,
      ),
    );
  } catch (e) {
    debugPrint('ReDawn notification init (ic_notif_redawn) failed: $e');
    try {
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: darwinSettings,
        ),
      );
    } catch (e2) {
      debugPrint('ReDawn notification init fallback failed: $e2');
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enable native audio playback for just_audio on Windows Desktop (keeps
  // Android & iOS completely untouched with zero APK overhead).
  if (!kIsWeb && Platform.isWindows) {
    try {
      JustAudioMediaKit.title = 'ReDawn';
      JustAudioMediaKit.ensureInitialized(
        windows: true,
        linux: false,
        android: false,
        iOS: false,
        macOS: false,
      );
    } catch (e) {
      debugPrint('ReDawn JustAudioMediaKit init failed: $e');
    }
  }

  try {
    final alarmEngine = AlarmEngineAdapter();
    await alarmEngine.init();
  } catch (e) {
    debugPrint('ReDawn alarmEngine init failed: $e');
  }

  await _initNotificationsSafely();

  runApp(
    const ProviderScope(
      child: ReDawnApp(),
    ),
  );

  if (DesktopWindowService.isSupported) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DesktopWindowService.instance.configureInitialWindow();
    });
  }
}
