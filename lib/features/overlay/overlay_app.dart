import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:redawn/core/adapters/companion_display_adapter.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/overlay/widgets/comic_speech_bubble.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';

/// Standalone lightweight Flutter app for Android's overlay isolate.
/// Never accesses Drift SQLite directly; communicates via shareData/overlayListener.
class OverlayPetApp extends StatefulWidget {
  const OverlayPetApp({super.key});

  @override
  State<OverlayPetApp> createState() => _OverlayPetAppState();
}

class _OverlayPetAppState extends State<OverlayPetApp> {
  StreamSubscription<dynamic>? _sub;
  Timer? _collapseTimer;
  CompanionBubblePayload? _payload;
  bool _isExpanded = false;
  bool _isLoved = false;

  @override
  void initState() {
    super.initState();
    _sub = FlutterOverlayWindow.overlayListener.listen((raw) {
      try {
        final decoded = raw is String
            ? jsonDecode(raw) as Map<String, dynamic>
            : Map<String, dynamic>.from(raw as Map);
        if (decoded['type'] == 'bubble_payload') {
          final next = CompanionBubblePayload.fromJson(decoded);
          _applyPayload(next);
        }
      } catch (_) {}
    });
  }

  Future<void> _applyPayload(CompanionBubblePayload next) async {
    _collapseTimer?.cancel();
    setState(() {
      _payload = next;
      _isLoved = false;
      _isExpanded = next.showBubble && next.text.trim().isNotEmpty;
    });

    if (_isExpanded) {
      final w = (328 * next.overlaySize.clamp(0.85, 1.15)).round();
      final h = (176 * next.overlaySize.clamp(0.85, 1.15)).round();
      await FlutterOverlayWindow.resizeOverlay(w, h, true);
      _collapseTimer = Timer(
        Duration(seconds: next.autoHideSeconds.clamp(5, 14)),
        () => _collapseToIdle(),
      );
    } else {
      await _collapseToIdle();
    }
  }

  Future<void> _collapseToIdle() async {
    _collapseTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _isExpanded = false;
    });
    final sizeScale = _payload?.overlaySize ?? 1.0;
    final w = (92 * sizeScale).round().clamp(72, 130);
    final h = (104 * sizeScale).round().clamp(84, 150);
    await FlutterOverlayWindow.resizeOverlay(w, h, true);
  }

  Future<void> _sendAction(CompanionUserAction action) async {
    await FlutterOverlayWindow.shareData(jsonEncode(action.toJson()));
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _payload;
    final scale = (p?.overlaySize ?? 1.0).clamp(0.8, 1.3);
    final petSize = 84.0 * scale;
    final imagePath = p?.petImagePath ?? 'assets/pets/gentle_female/idle.png';
    final isCustom = p?.isCustomPetFile ?? false;
    final edgeLeft = (p?.edgeSide ?? 'right') == 'left';

    final petWidget = GestureDetector(
      onTap: () {
        if (_isExpanded) {
          _collapseToIdle();
        } else {
          _sendAction(const CompanionUserAction(action: 'tap_pet'));
        }
      },
      child: PetCharacterView(
        imagePath: imagePath,
        isCustomFile: isCustom,
        size: petSize,
        opacity: _isExpanded ? 1.0 : (p?.overlayOpacity ?? 0.92),
        isSpeaking: _isExpanded,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Material(
        color: Colors.transparent,
        child: Align(
          alignment: edgeLeft ? Alignment.bottomLeft : Alignment.bottomRight,
          child: _isExpanded && p != null
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (edgeLeft) ...[
                      petWidget,
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: ComicSpeechBubble(
                        text: p.text,
                        backgroundColor: parseHexColor(p.bubbleBgHex),
                        borderColor: parseHexColor(p.bubbleBorderHex),
                        textColor: parseHexColor(p.bubbleTextHex),
                        accentColor: parseHexColor(p.primaryHex),
                        borderWidth: p.bubbleBorderWidth,
                        fontFamily: p.bubbleFontFamily,
                        tailSide: edgeLeft
                            ? BubbleTailSide.left
                            : BubbleTailSide.right,
                        maxWidth: 222,
                        microActionLabel: p.microActionLabel,
                        isLoved: _isLoved,
                        onLove: () {
                          setState(() => _isLoved = true);
                          _sendAction(
                            CompanionUserAction(
                              action: 'loved',
                              interactionId: p.interactionId,
                            ),
                          );
                        },
                        onMicroAction: p.microActionType != null
                            ? () {
                                _sendAction(
                                  CompanionUserAction(
                                    action: 'micro_action',
                                    interactionId: p.interactionId,
                                    microActionType: p.microActionType,
                                  ),
                                );
                                _collapseToIdle();
                              }
                            : null,
                        onDismiss: () {
                          _sendAction(
                            CompanionUserAction(
                              action: 'dismissed',
                              interactionId: p.interactionId,
                            ),
                          );
                          _collapseToIdle();
                        },
                      ),
                    ),
                    if (!edgeLeft) ...[
                      const SizedBox(width: 4),
                      petWidget,
                    ],
                  ],
                )
              : petWidget,
        ),
      ),
    );
  }
}
