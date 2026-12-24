import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

class OverlayTodoItem {
  const OverlayTodoItem({
    required this.id,
    required this.title,
    this.effortTag = 'normal',
    this.isCompleted = false,
  });

  final int id;
  final String title;
  final String effortTag;
  final bool isCompleted;

  OverlayTodoItem copyWith({bool? isCompleted}) => OverlayTodoItem(
        id: id,
        title: title,
        effortTag: effortTag,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'effortTag': effortTag,
        'isCompleted': isCompleted,
      };

  factory OverlayTodoItem.fromJson(Map<String, dynamic> json) {
    return OverlayTodoItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      effortTag: (json['effortTag'] as String?) ?? 'normal',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }
}

class CompanionBubblePayload {
  const CompanionBubblePayload({
    required this.interactionId,
    required this.personaId,
    required this.petId,
    required this.petImagePath,
    required this.isCustomPetFile,
    required this.text,
    required this.triggerReason,
    required this.explanation,
    required this.bubbleBgHex,
    required this.bubbleBorderHex,
    required this.bubbleTextHex,
    required this.primaryHex,
    required this.bubbleBorderWidth,
    required this.bubbleFontFamily,
    required this.edgeSide,
    required this.overlaySize,
    required this.overlayOpacity,
    this.microActionLabel,
    this.microActionType,
    this.autoHideSeconds = 8,
    this.showBubble = true,
    this.personaName = 'ReDawn',
    this.petName = 'Linh',
    this.soundEnabled = true,
    this.speechRate = 0.46,
    this.speechPitch = 1.0,
    this.voiceGender = 'female',
    this.voiceId = 'vn_ngoc_huyen',
    this.voiceName = 'Ngọc Huyền',
    this.strictVoiceLock = true,
    this.studioPersonaId,
    this.preferredVariant,
    this.audioAssetPath,
    this.sfxCuePath,
    this.playAudioInOverlay = false,
    this.animationStyle = 'gentle',
    this.talkSmallImagePath,
    this.talkMidImagePath,
    this.talkImagePath,
    this.blinkImagePath,
    this.waveImagePath,
    this.winkImagePath,
    this.lipSyncEnvelope = '',
    this.lipSyncFrameMs = 33,
    this.lipSyncStartedAtMs = 0,
    this.petMediaType = 'sprite',
    this.isSpeaking = false,
    this.topTodos = const [],
    this.fallbackLines = const [],
    this.focusDoneLine = 'Hết giờ tập trung rồi, nghỉ tay một chút nhé.',
    this.overlayNotificationTitle = 'ReDawn Pet đang đồng hành',
    this.overlayNotificationContent = 'Chạm vào nhân vật để mở menu nhanh',
  });

  final int interactionId;
  final String personaId;
  final String petId;
  final String petImagePath;
  final bool isCustomPetFile;
  final String text;
  final String triggerReason;
  final String explanation;
  final String bubbleBgHex;
  final String bubbleBorderHex;
  final String bubbleTextHex;
  final String primaryHex;
  final double bubbleBorderWidth;
  final String bubbleFontFamily;
  final String edgeSide; // 'left' | 'right'
  final double overlaySize;
  final double overlayOpacity;
  final String? microActionLabel;
  final String? microActionType; // 'reschedule_light' | 'focus_one' | 'open_briefing'
  final int autoHideSeconds;
  final bool showBubble;
  final String personaName;
  final String petName;
  final bool soundEnabled;
  final double speechRate;
  final double speechPitch;
  final String voiceGender;
  final String voiceId;
  final String voiceName;
  final bool strictVoiceLock;
  final String? studioPersonaId;
  final String? preferredVariant;
  final String? audioAssetPath;
  final String? sfxCuePath;
  final bool playAudioInOverlay;
  final String animationStyle;
  final String? talkSmallImagePath;
  final String? talkMidImagePath;
  final String? talkImagePath;
  final String? blinkImagePath;
  final String? waveImagePath;
  final String? winkImagePath;
  final String lipSyncEnvelope;
  final int lipSyncFrameMs;
  final int lipSyncStartedAtMs;
  final String petMediaType; // 'sprite' | 'gif' | 'static'
  final bool isSpeaking;
  final List<OverlayTodoItem> topTodos;
  final List<String> fallbackLines;
  final String focusDoneLine;
  final String overlayNotificationTitle;
  final String overlayNotificationContent;

  Map<String, dynamic> toJson({String messageType = 'bubble_payload'}) => {
        'type': messageType,
        'interactionId': interactionId,
        'personaId': personaId,
        'petId': petId,
        'petImagePath': petImagePath,
        'isCustomPetFile': isCustomPetFile,
        'text': text,
        'triggerReason': triggerReason,
        'explanation': explanation,
        'bubbleBgHex': bubbleBgHex,
        'bubbleBorderHex': bubbleBorderHex,
        'bubbleTextHex': bubbleTextHex,
        'primaryHex': primaryHex,
        'bubbleBorderWidth': bubbleBorderWidth,
        'bubbleFontFamily': bubbleFontFamily,
        'edgeSide': edgeSide,
        'overlaySize': overlaySize,
        'overlayOpacity': overlayOpacity,
        'microActionLabel': microActionLabel,
        'microActionType': microActionType,
        'autoHideSeconds': autoHideSeconds,
        'showBubble': showBubble,
        'personaName': personaName,
        'petName': petName,
        'soundEnabled': soundEnabled,
        'speechRate': speechRate,
        'speechPitch': speechPitch,
        'voiceGender': voiceGender,
        'voiceId': voiceId,
        'voiceName': voiceName,
        'strictVoiceLock': strictVoiceLock,
        if (studioPersonaId != null) 'studioPersonaId': studioPersonaId,
        if (preferredVariant != null) 'preferredVariant': preferredVariant,
        if (audioAssetPath != null) 'audioAssetPath': audioAssetPath,
        if (sfxCuePath != null) 'sfxCuePath': sfxCuePath,
        'playAudioInOverlay': playAudioInOverlay,
        'animationStyle': animationStyle,
        'talkSmallImagePath': talkSmallImagePath,
        'talkMidImagePath': talkMidImagePath,
        'talkImagePath': talkImagePath,
        'blinkImagePath': blinkImagePath,
        'waveImagePath': waveImagePath,
        'winkImagePath': winkImagePath,
        'lipSyncEnvelope': lipSyncEnvelope,
        'lipSyncFrameMs': lipSyncFrameMs,
        'lipSyncStartedAtMs': lipSyncStartedAtMs,
        'petMediaType': petMediaType,
        'isSpeaking': isSpeaking,
        'topTodos': topTodos.map((t) => t.toJson()).toList(),
        'fallbackLines': fallbackLines,
        'focusDoneLine': focusDoneLine,
        'overlayNotificationTitle': overlayNotificationTitle,
        'overlayNotificationContent': overlayNotificationContent,
      };

  factory CompanionBubblePayload.fromJson(Map<String, dynamic> json) {
    final rawTodos = (json['topTodos'] as List<dynamic>?) ?? const [];
    final rawLines = (json['fallbackLines'] as List<dynamic>?) ?? const [];
    return CompanionBubblePayload(
      interactionId: (json['interactionId'] as num?)?.toInt() ?? 0,
      personaId: (json['personaId'] as String?) ?? 'gentle_female',
      petId: (json['petId'] as String?) ?? 'gentle_female',
      petImagePath: (json['petImagePath'] as String?) ??
          'assets/pets/gentle_female/idle.png',
      isCustomPetFile: (json['isCustomPetFile'] as bool?) ?? false,
      text: (json['text'] as String?) ?? '',
      triggerReason: (json['triggerReason'] as String?) ?? 'tap_random',
      explanation: (json['explanation'] as String?) ?? '',
      bubbleBgHex: (json['bubbleBgHex'] as String?) ?? '#FFFFFF',
      bubbleBorderHex: (json['bubbleBorderHex'] as String?) ?? '#2F2621',
      bubbleTextHex: (json['bubbleTextHex'] as String?) ?? '#2F2621',
      primaryHex: (json['primaryHex'] as String?) ?? '#D97B59',
      bubbleBorderWidth:
          (json['bubbleBorderWidth'] as num?)?.toDouble() ?? 1.8,
      bubbleFontFamily: (json['bubbleFontFamily'] as String?) ?? 'PatrickHand',
      edgeSide: (json['edgeSide'] as String?) ?? 'right',
      overlaySize: (json['overlaySize'] as num?)?.toDouble() ?? 1.0,
      overlayOpacity: (json['overlayOpacity'] as num?)?.toDouble() ?? 0.92,
      microActionLabel: json['microActionLabel'] as String?,
      microActionType: json['microActionType'] as String?,
      autoHideSeconds: (json['autoHideSeconds'] as num?)?.toInt() ?? 8,
      showBubble: (json['showBubble'] as bool?) ?? true,
      personaName: (json['personaName'] as String?) ?? 'ReDawn',
      petName: (json['petName'] as String?) ?? 'Linh',
      soundEnabled: (json['soundEnabled'] as bool?) ?? true,
      speechRate: (json['speechRate'] as num?)?.toDouble() ?? 0.46,
      speechPitch: (json['speechPitch'] as num?)?.toDouble() ?? 1.0,
      voiceGender: (json['voiceGender'] as String?) ?? 'female',
      voiceId: (json['voiceId'] as String?) ?? 'vn_ngoc_huyen',
      voiceName: (json['voiceName'] as String?) ?? 'Ngọc Huyền',
      strictVoiceLock: (json['strictVoiceLock'] as bool?) ?? true,
      studioPersonaId: json['studioPersonaId'] as String?,
      preferredVariant: json['preferredVariant'] as String?,
      audioAssetPath: json['audioAssetPath'] as String?,
      sfxCuePath: json['sfxCuePath'] as String?,
      playAudioInOverlay: (json['playAudioInOverlay'] as bool?) ?? false,
      animationStyle: (json['animationStyle'] as String?) ?? 'gentle',
      talkSmallImagePath: json['talkSmallImagePath'] as String?,
      talkMidImagePath: json['talkMidImagePath'] as String?,
      talkImagePath: json['talkImagePath'] as String?,
      blinkImagePath: json['blinkImagePath'] as String?,
      waveImagePath: json['waveImagePath'] as String?,
      winkImagePath: json['winkImagePath'] as String?,
      lipSyncEnvelope: (json['lipSyncEnvelope'] as String?) ?? '',
      lipSyncFrameMs: (json['lipSyncFrameMs'] as num?)?.toInt() ?? 33,
      lipSyncStartedAtMs: (json['lipSyncStartedAtMs'] as num?)?.toInt() ?? 0,
      petMediaType: (json['petMediaType'] as String?) ?? 'sprite',
      isSpeaking: (json['isSpeaking'] as bool?) ?? false,
      topTodos: rawTodos
          .whereType<Map>()
          .map((m) => OverlayTodoItem.fromJson(Map<String, dynamic>.from(m)))
          .toList(),
      fallbackLines: rawLines.map((e) => e.toString()).toList(),
      focusDoneLine: (json['focusDoneLine'] as String?) ??
          'Hết giờ tập trung rồi, nghỉ tay một chút nhé.',
      overlayNotificationTitle:
          (json['overlayNotificationTitle'] as String?) ??
              'ReDawn Pet đang đồng hành',
      overlayNotificationContent:
          (json['overlayNotificationContent'] as String?) ??
              'Chạm vào nhân vật để mở menu nhanh',
    );
  }
}

class CompanionUserAction {
  const CompanionUserAction({
    required this.action,
    this.interactionId = 0,
    this.microActionType,
    this.todoId,
    this.moodCode,
    this.soundEnabled,
    this.replayText,
  });

  /// Supported actions:
  /// 'tap_pet' | 'speak_brief' | 'replay_audio' | 'complete_todo' | 'mood_checkin' |
  /// 'toggle_sound' | 'open_app' | 'hide_overlay' | 'loved' | 'dismissed' |
  /// 'micro_action' | 'closed' | 'stop_audio'
  final String action;
  final int interactionId;
  final String? microActionType;
  final int? todoId;
  final String? moodCode;
  final bool? soundEnabled;
  final String? replayText;

  Map<String, dynamic> toJson() => {
        'type': 'user_action',
        'action': action,
        'interactionId': interactionId,
        'microActionType': microActionType,
        'todoId': todoId,
        'moodCode': moodCode,
        'soundEnabled': soundEnabled,
        if (replayText != null) 'replayText': replayText,
      };

  factory CompanionUserAction.fromJson(Map<String, dynamic> json) {
    return CompanionUserAction(
      action: (json['action'] as String?) ?? 'tap_pet',
      interactionId: (json['interactionId'] as num?)?.toInt() ?? 0,
      microActionType: json['microActionType'] as String?,
      todoId: (json['todoId'] as num?)?.toInt(),
      moodCode: json['moodCode'] as String?,
      soundEnabled: json['soundEnabled'] as bool?,
      replayText: json['replayText'] as String?,
    );
  }
}

abstract class CompanionDisplayAdapter {
  Future<bool> isOverlaySupported();
  Future<bool> hasOverlayPermission();
  Future<bool> requestOverlayPermission();
  Future<bool> isOverlayActive();
  Future<void> startOverlay(
    CompanionBubblePayload initialState, {
    bool preserveCurrentUi = false,
  });
  Future<void> stopOverlay();
  Future<void> showMessage(
    CompanionBubblePayload payload, {
    required bool sendToOverlay,
  });
  Future<void> bringMainAppToFront();
  Stream<CompanionBubblePayload?> get inAppBubbleStream;
  Stream<CompanionUserAction> get userActions;
}

class HybridCompanionDisplayAdapter implements CompanionDisplayAdapter {
  HybridCompanionDisplayAdapter() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _overlaySub = FlutterOverlayWindow.overlayListener.listen((raw) {
        try {
          final decoded = raw is String
              ? jsonDecode(raw) as Map<String, dynamic>
              : Map<String, dynamic>.from(raw as Map);
          if (decoded['type'] == 'user_action') {
            _actionController.add(CompanionUserAction.fromJson(decoded));
          }
        } catch (_) {}
      });
    }
  }

  static const MethodChannel _launcherChannel =
      MethodChannel('com.redawn.app/launcher');

  final _inAppController =
      StreamController<CompanionBubblePayload?>.broadcast();
  final _actionController = StreamController<CompanionUserAction>.broadcast();
  StreamSubscription<dynamic>? _overlaySub;

  @override
  Stream<CompanionBubblePayload?> get inAppBubbleStream =>
      _inAppController.stream;

  @override
  Stream<CompanionUserAction> get userActions => _actionController.stream;

  @override
  Future<bool> isOverlaySupported() async {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  @override
  Future<bool> hasOverlayPermission() async {
    if (!await isOverlaySupported()) return false;
    return FlutterOverlayWindow.isPermissionGranted();
  }

  @override
  Future<bool> requestOverlayPermission() async {
    if (!await isOverlaySupported()) return false;
    final res = await FlutterOverlayWindow.requestPermission();
    return res ?? false;
  }

  @override
  Future<bool> isOverlayActive() async {
    if (!await isOverlaySupported()) return false;
    return FlutterOverlayWindow.isActive();
  }

  @override
  Future<void> startOverlay(
    CompanionBubblePayload initialState, {
    bool preserveCurrentUi = false,
  }) async {
    if (!await hasOverlayPermission()) return;
    final active = await FlutterOverlayWindow.isActive();
    final notifIcon = notificationSmallIconForPet(initialState.petId);
    if (!active) {
      final compactW = (92 * initialState.overlaySize).round().clamp(72, 130);
      final compactH = (104 * initialState.overlaySize).round().clamp(84, 150);
      await FlutterOverlayWindow.showOverlay(
        height: compactH,
        width: compactW,
        alignment: initialState.edgeSide == 'left'
            ? OverlayAlignment.centerLeft
            : OverlayAlignment.centerRight,
        flag: OverlayFlag.defaultFlag,
        enableDrag: true,
        positionGravity: PositionGravity.auto,
        overlayTitle: initialState.overlayNotificationTitle,
        overlayContent: initialState.overlayNotificationContent,
        notificationIcon: notifIcon,
        dismissConfig: const OverlayDismissConfig(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 350));
    } else {
      await FlutterOverlayWindow.updateNotification(
        title: initialState.overlayNotificationTitle,
        content: initialState.overlayNotificationContent,
        icon: notifIcon,
      );
    }
    await FlutterOverlayWindow.shareData(
      jsonEncode(
        initialState.toJson(
          messageType:
              (active && preserveCurrentUi) ? 'sync_state' : 'bubble_payload',
        ),
      ),
    );
  }

  @override
  Future<void> stopOverlay() async {
    if (!await isOverlaySupported()) return;
    if (await FlutterOverlayWindow.isActive()) {
      await FlutterOverlayWindow.closeOverlay();
    }
  }

  @override
  Future<void> showMessage(
    CompanionBubblePayload payload, {
    required bool sendToOverlay,
  }) async {
    if (payload.showBubble) {
      _inAppController.add(payload);
    }
    if (sendToOverlay && await isOverlayActive()) {
      await FlutterOverlayWindow.shareData(jsonEncode(payload.toJson()));
    }
  }

  @override
  Future<void> bringMainAppToFront() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _launcherChannel.invokeMethod('bringToFront');
    } catch (_) {}
  }

  /// Broadcasts real-time audio lip-sync state & 30fps viseme envelope to the
  /// floating Overlay Pet so its mouth follows exact vowels/pauses at 60fps.
  Future<void> broadcastSpeakingState(
    bool isSpeaking, {
    String envelope = '',
    int frameMs = 33,
    int startedAtMs = 0,
  }) async {
    if (!await isOverlayActive()) return;
    try {
      await FlutterOverlayWindow.shareData(
        jsonEncode({
          'type': 'speaking_state',
          'isSpeaking': isSpeaking,
          'envelope': envelope,
          'frameMs': frameMs,
          'startedAtMs': startedAtMs,
        }),
      );
    } catch (_) {}
  }

  void emitInAppAction(CompanionUserAction action) {
    _actionController.add(action);
  }

  void clearInAppBubble() {
    _inAppController.add(null);
  }

  void dispose() {
    _overlaySub?.cancel();
    _inAppController.close();
    _actionController.close();
  }
}
