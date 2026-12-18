import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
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
    await _plugin.initialize(settings: initSettings);
    _initialized = true;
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
    await ensureInitialized();
    final avatarBytes = await loadPetAvatarBytes(
      petId: petId,
      petImagePath: petImagePath,
      isCustomPetFile: isCustomPetFile,
    );
    final smallIcon = notificationSmallIconForPet(petId);

    final androidDetails = AndroidNotificationDetails(
      'redawn_companion_channel',
      'ReDawn Bạn đồng hành',
      channelDescription: 'Thông báo nhẹ nhàng mang biểu tượng Pet bạn đã chọn',
      importance: Importance.high,
      priority: Priority.high,
      icon: smallIcon,
      largeIcon:
          avatarBytes != null ? ByteArrayAndroidBitmap(avatarBytes) : null,
      color: accentColor,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      ),
    );
  }
}
