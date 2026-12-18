import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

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

  Map<String, dynamic> toJson() => {
        'type': 'bubble_payload',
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
      };

  factory CompanionBubblePayload.fromJson(Map<String, dynamic> json) {
    return CompanionBubblePayload(
      interactionId: (json['interactionId'] as num?)?.toInt() ?? 0,
      personaId: (json['personaId'] as String?) ?? 'gentle_female',
      petId: (json['petId'] as String?) ?? 'gentle_female',
      petImagePath:
          (json['petImagePath'] as String?) ?? 'assets/pets/gentle_female/idle.png',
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
    );
  }
}

class CompanionUserAction {
  const CompanionUserAction({
    required this.action,
    this.interactionId = 0,
    this.microActionType,
  });

  final String action; // 'tap_pet' | 'loved' | 'dismissed' | 'micro_action' | 'closed'
  final int interactionId;
  final String? microActionType;

  Map<String, dynamic> toJson() => {
        'type': 'user_action',
        'action': action,
        'interactionId': interactionId,
        'microActionType': microActionType,
      };

  factory CompanionUserAction.fromJson(Map<String, dynamic> json) {
    return CompanionUserAction(
      action: (json['action'] as String?) ?? 'tap_pet',
      interactionId: (json['interactionId'] as num?)?.toInt() ?? 0,
      microActionType: json['microActionType'] as String?,
    );
  }
}

abstract class CompanionDisplayAdapter {
  Future<bool> isOverlaySupported();
  Future<bool> hasOverlayPermission();
  Future<bool> requestOverlayPermission();
  Future<bool> isOverlayActive();
  Future<void> startOverlay(CompanionBubblePayload initialState);
  Future<void> stopOverlay();
  Future<void> showMessage(
    CompanionBubblePayload payload, {
    required bool sendToOverlay,
  });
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
  Future<void> startOverlay(CompanionBubblePayload initialState) async {
    if (!await hasOverlayPermission()) return;
    final active = await FlutterOverlayWindow.isActive();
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
        overlayTitle: 'ReDawn Pet đang đồng hành',
        overlayContent: 'Chạm vào nhân vật để trò chuyện hoặc kéo xuống để ẩn',
        dismissConfig: const OverlayDismissConfig(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
    await FlutterOverlayWindow.shareData(jsonEncode(initialState.toJson()));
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
