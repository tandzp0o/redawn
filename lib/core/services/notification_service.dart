import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static bool get _supportsMobileNotifications =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> ensureInitialized() async {
    if (_initialized || !_supportsMobileNotifications) return;
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notif_redawn'),
          iOS: darwinSettings,
        ),
      );
      _initialized = true;
    } catch (_) {
      try {
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: darwinSettings,
          ),
        );
        _initialized = true;
      } catch (_) {}
    }
  }

  Future<Uint8List?> loadPetAvatarBytes({
    required String petId,
    required String petImagePath,
    required bool isCustomPetFile,
  }) async {
    try {
      if (isCustomPetFile) {
        final file = File(petImagePath);
        if (await file.exists()) {
          return await file.readAsBytes();
        }
      }
      final avatarAsset = builtinAvatarAssetForPet(petId);
      if (avatarAsset != null) {
        final data = await rootBundle.load(avatarAsset);
        return data.buffer.asUint8List();
      }
      final fallback = await rootBundle.load(petImagePath);
      return fallback.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> showCompanionNotification({
    required int id,
    required String title,
    required String body,
    required String petId,
    required String petImagePath,
    required bool isCustomPetFile,
    required Color accentColor,
  }) async {
    if (!_supportsMobileNotifications) return;
    await ensureInitialized();
    final avatarBytes = await loadPetAvatarBytes(
      petId: petId,
      petImagePath: petImagePath,
      isCustomPetFile: isCustomPetFile,
    );
    final smallIcon = notificationSmallIconForPet(petId);
    final largeIconBitmap =
        avatarBytes != null ? ByteArrayAndroidBitmap(avatarBytes) : null;

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    );

    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'redawn_companion_channel',
            'ReDawn Bạn đồng hành',
            channelDescription:
                'Thông báo nhẹ nhàng mang biểu tượng Pet bạn đã chọn',
            importance: Importance.high,
            priority: Priority.high,
            icon: smallIcon,
            largeIcon: largeIconBitmap,
            color: accentColor,
          ),
          iOS: darwinDetails,
        ),
      );
    } on PlatformException {
      // Retry with default notification icon while keeping Pet largeIcon.
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'redawn_companion_channel',
            'ReDawn Bạn đồng hành',
            channelDescription:
                'Thông báo nhẹ nhàng mang biểu tượng Pet bạn đã chọn',
            importance: Importance.high,
            priority: Priority.high,
            largeIcon: largeIconBitmap,
            color: accentColor,
          ),
          iOS: darwinDetails,
        ),
      );
    }
  }
}
