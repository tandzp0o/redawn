import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/app.dart';
import 'package:redawn/core/adapters/alarm_engine_adapter.dart';
import 'package:redawn/features/overlay/overlay_app.dart';

/// Entry point for Android's floating Pet Overlay isolate.
@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OverlayPetApp());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final alarmEngine = AlarmEngineAdapter();
  await alarmEngine.init();

  const androidSettings =
      AndroidInitializationSettings('@drawable/ic_notif_redawn');
  const darwinSettings = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );
  const initSettings = InitializationSettings(
    android: androidSettings,
    iOS: darwinSettings,
  );
  await FlutterLocalNotificationsPlugin().initialize(settings: initSettings);

  runApp(
    const ProviderScope(
      child: ReDawnApp(),
    ),
  );
}
