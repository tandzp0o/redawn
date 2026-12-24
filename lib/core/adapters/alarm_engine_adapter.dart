import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:alarm/alarm.dart' as alarm_pkg;
import 'package:alarm/utils/alarm_set.dart';
import 'package:flutter/foundation.dart';
import 'package:redawn/core/database/app_database.dart';

class AlarmEngineAdapter {
  static bool get _supportsNativeAlarm =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  final StreamController<AlarmSet> _desktopRingingController =
      StreamController<AlarmSet>.broadcast();
  final Map<int, alarm_pkg.AlarmSettings> _desktopScheduled = {};
  Timer? _desktopTicker;

  Future<void> init() async {
    if (_supportsNativeAlarm) {
      await alarm_pkg.Alarm.init();
      return;
    }
    _ensureDesktopTicker();
  }

  void _ensureDesktopTicker() {
    _desktopTicker ??= Timer.periodic(const Duration(seconds: 3), (_) {
      if (_desktopScheduled.isEmpty) return;
      final now = DateTime.now();
      final due = <alarm_pkg.AlarmSettings>[];
      for (final entry in _desktopScheduled.entries.toList()) {
        if (!entry.value.dateTime.isAfter(now)) {
          due.add(entry.value);
          _desktopScheduled.remove(entry.key);
        }
      }
      if (due.isNotEmpty && !_desktopRingingController.isClosed) {
        _desktopRingingController.add(AlarmSet(due));
      }
    });
  }

  Stream<AlarmSet> get ringingStream => _supportsNativeAlarm
      ? alarm_pkg.Alarm.ringing
      : _desktopRingingController.stream;

  Future<void> _setAlarm(alarm_pkg.AlarmSettings settings) async {
    if (_supportsNativeAlarm) {
      await alarm_pkg.Alarm.set(alarmSettings: settings);
    } else {
      _ensureDesktopTicker();
      _desktopScheduled[settings.id] = settings;
    }
  }

  Future<void> scheduleAlarm(
    Alarm alarmRow, {
    String? notificationIcon,
    Color? iconColor,
    String? bodyOverride,
  }) async {
    if (!alarmRow.isEnabled) {
      await cancelAlarm(alarmRow.id);
      return;
    }

    final nextRing = computeNextRingDateTime(
      hour: alarmRow.hour,
      minute: alarmRow.minute,
      repeatDays: decodeRepeatDays(alarmRow.repeatDaysJson),
      now: DateTime.now(),
    );

    final settings = alarm_pkg.AlarmSettings(
      id: alarmRow.id,
      dateTime: nextRing,
      assetAudioPath: alarmRow.ringtoneAsset,
      loopAudio: true,
      vibrate: true,
      warningNotificationOnKill: defaultTargetPlatform == TargetPlatform.iOS,
      androidFullScreenIntent: true,
      androidAlarmClock: true,
      androidSnoozeDuration: Duration(minutes: alarmRow.snoozeMinutes),
      volumeSettings: alarmRow.fadeInSeconds > 0
          ? alarm_pkg.VolumeSettings.fade(
              volume: alarmRow.volume,
              fadeDuration: Duration(seconds: alarmRow.fadeInSeconds),
            )
          : alarm_pkg.VolumeSettings.fixed(volume: alarmRow.volume),
      notificationSettings: alarm_pkg.NotificationSettings(
        title: alarmRow.label,
        body: bodyOverride ?? 'Chạm để tắt chuông & nghe ReDawn chào buổi sáng',
        stopButton: 'Tắt báo thức',
        androidSnoozeButton: 'Hoãn ${alarmRow.snoozeMinutes} phút',
        icon: notificationIcon ?? 'ic_notif_redawn',
        iconColor: iconColor,
      ),
    );

    await _setAlarm(settings);
  }

  Future<void> scheduleQuickTestAlarm({
    int id = 9999,
    Duration delay = const Duration(seconds: 10),
    String ringtoneAsset = 'assets/audio/rings/morning_chime.wav',
    String? notificationIcon,
    Color? iconColor,
    String? bodyOverride,
  }) async {
    final target = DateTime.now().add(delay);
    final settings = alarm_pkg.AlarmSettings(
      id: id,
      dateTime: target,
      assetAudioPath: ringtoneAsset,
      loopAudio: true,
      vibrate: true,
      androidFullScreenIntent: true,
      androidAlarmClock: true,
      androidSnoozeDuration: const Duration(minutes: 5),
      volumeSettings: alarm_pkg.VolumeSettings.fade(
        volume: 0.75,
        fadeDuration: const Duration(seconds: 3),
      ),
      notificationSettings: alarm_pkg.NotificationSettings(
        title: 'Test Báo thức ReDawn',
        body: bodyOverride ?? 'Chạm để tắt chuông & mở Morning Briefing',
        stopButton: 'Tắt báo thức',
        androidSnoozeButton: 'Hoãn 5 phút',
        icon: notificationIcon ?? 'ic_notif_redawn',
        iconColor: iconColor,
      ),
    );
    await _setAlarm(settings);
  }

  Future<void> snoozeAlarm({
    required int id,
    required String label,
    required int snoozeMinutes,
    String ringtoneAsset = 'assets/audio/rings/morning_chime.wav',
    double volume = 0.85,
    String? notificationIcon,
    Color? iconColor,
  }) async {
    final target = DateTime.now().add(Duration(minutes: snoozeMinutes));
    final settings = alarm_pkg.AlarmSettings(
      id: id,
      dateTime: target,
      assetAudioPath: ringtoneAsset,
      loopAudio: true,
      vibrate: true,
      warningNotificationOnKill: defaultTargetPlatform == TargetPlatform.iOS,
      androidFullScreenIntent: true,
      androidAlarmClock: true,
      androidSnoozeDuration: Duration(minutes: snoozeMinutes),
      volumeSettings: alarm_pkg.VolumeSettings.fade(
        volume: volume,
        fadeDuration: const Duration(seconds: 5),
      ),
      notificationSettings: alarm_pkg.NotificationSettings(
        title: '$label (Hoãn ${snoozeMinutes}p)',
        body: 'Chạm để tắt chuông & nghe ReDawn chào buổi sáng',
        stopButton: 'Tắt báo thức',
        androidSnoozeButton: 'Hoãn $snoozeMinutes phút',
        icon: notificationIcon ?? 'ic_notif_redawn',
        iconColor: iconColor,
      ),
    );
    await _setAlarm(settings);
  }

  Future<void> stopAlarm(int id) async {
    if (_supportsNativeAlarm) {
      await alarm_pkg.Alarm.stop(id);
    } else {
      _desktopScheduled.remove(id);
    }
  }

  Future<void> cancelAlarm(int id) async {
    await stopAlarm(id);
  }

  Future<void> stopAllAlarms() async {
    if (_supportsNativeAlarm) {
      await alarm_pkg.Alarm.stopAll();
    } else {
      _desktopScheduled.clear();
    }
  }

  static List<int> decodeRepeatDays(String raw) {
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => (e as num).toInt()).toList();
    } catch (_) {
      return const [];
    }
  }

  static DateTime computeNextRingDateTime({
    required int hour,
    required int minute,
    required List<int> repeatDays,
    required DateTime now,
  }) {
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);
    if (repeatDays.isEmpty) {
      if (!candidate.isAfter(now)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      return candidate;
    }

    for (var offset = 0; offset <= 7; offset++) {
      final d = candidate.add(Duration(days: offset));
      if (repeatDays.contains(d.weekday) && d.isAfter(now)) {
        return d;
      }
    }
    return candidate.add(const Duration(days: 1));
  }
}
