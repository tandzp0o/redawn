import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/adapters/companion_display_adapter.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/desktop_window_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/chat/companion_chat_screen.dart';
import 'package:redawn/features/overlay/widgets/comic_speech_bubble.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/radio/radio_player_screen.dart';

enum _DesktopOverlayMode { idle, bubble, menu }

/// True transparent frameless Windows Desktop Pet Overlay — mirrors Android's
/// `OverlayPetApp` 1:1:
/// - **Idle:** ONLY the cut-out animated Pet/Character floating on the desktop
///   (zero rectangular card, zero title bar, zero shadow box!).
/// - **Bubble:** Pet + manga/glass `ComicSpeechBubble` with directional tail
///   pointing directly at the Pet, auto-collapsing back to idle.
/// - **Menu:** Pet + compact `Tiện ích / Việc` glass popover (right-click or
///   hover button).
class DesktopOverlayPetShell extends ConsumerStatefulWidget {
  const DesktopOverlayPetShell({
    super.key,
    required this.themeConfig,
  });

  final RedawnThemeConfig themeConfig;

  @override
  ConsumerState<DesktopOverlayPetShell> createState() =>
      _DesktopOverlayPetShellState();
}

class _DesktopOverlayPetShellState
    extends ConsumerState<DesktopOverlayPetShell> {
  _DesktopOverlayMode _mode = _DesktopOverlayMode.idle;
  int _menuTab = 0; // 0 = Tiện ích, 1 = Việc
  bool _isLoved = false;
  bool _isHovering = false;
  int _lastBubbleInteractionId = -1;
  Timer? _collapseTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncWindowSizeForMode();
    });
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    super.dispose();
  }

  String _edgeSide() {
    return ref.read(userProfileProvider).asData?.value.overlayEdgeSide ??
        'right';
  }

  double _overlayScale() {
    return (ref.read(userProfileProvider).asData?.value.overlaySize ?? 1.0)
        .clamp(0.8, 1.3);
  }

  void _syncWindowSizeForMode() {
    final scale = _overlayScale();
    final edge = _edgeSide();
    final Size target = switch (_mode) {
      _DesktopOverlayMode.idle => Size(
          (176 * scale).roundToDouble(),
          (206 * scale).roundToDouble(),
        ),
      _DesktopOverlayMode.bubble => Size(
          (436 * scale).roundToDouble(),
          (268 * scale).roundToDouble(),
        ),
      _DesktopOverlayMode.menu => Size(
          (424 * scale).roundToDouble(),
          (348 * scale).roundToDouble(),
        ),
    };
    DesktopWindowService.instance.setOverlayCanvasSize(
      target,
      edgeSide: edge,
    );
  }

  void _setMode(_DesktopOverlayMode next, {bool autoCollapse = false}) {
    _collapseTimer?.cancel();
    if (!mounted) return;
    setState(() => _mode = next);
    _syncWindowSizeForMode();
    if (autoCollapse && next == _DesktopOverlayMode.bubble) {
      _collapseTimer = Timer(const Duration(seconds: 9), () {
        if (mounted && _mode == _DesktopOverlayMode.bubble) {
          final speaking = ref.read(audioAgentProvider).isSpeaking;
          if (speaking) {
            _setMode(_DesktopOverlayMode.bubble, autoCollapse: true);
          } else {
            _setMode(_DesktopOverlayMode.idle);
          }
        }
      });
    }
  }

  Future<void> _speakQuickGreeting() async {
    setState(() => _isLoved = false);
    _setMode(_DesktopOverlayMode.bubble, autoCollapse: true);
    await ref.read(companionOrchestratorProvider).triggerCompanion(
          triggerReason: 'tap_random',
          explanation: 'Bạn vừa chạm vào Pet nổi trên Desktop',
          expression: 'happy',
          bypassGuardrails: true,
          sendToOverlay: false,
        );
  }

  Future<void> _openMainRoute(Widget page) async {
    await DesktopWindowService.instance.exitMiniPetMode();
    if (!mounted) return;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => page),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).asData?.value;
    final pets =
        ref.watch(petsProvider).asData?.value ?? const <InstalledPet>[];
    final todos = ref.watch(todosProvider).asData?.value ?? const <Todo>[];
    final bubble = ref.watch(inAppBubbleProvider).asData?.value;
    final activeVoice = ref.watch(activeVoiceProfileProvider);
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final audio = ref.read(audioAgentProvider);
    final orchestrator = ref.read(companionOrchestratorProvider);

    final edgeLeft = (profile?.overlayEdgeSide ?? 'right') == 'left';
    final scale = (profile?.overlaySize ?? 1.0).clamp(0.8, 1.3);
    final petSize = (150 * scale).clamp(118.0, 196.0);
    final themeCfg = widget.themeConfig;
    final primary = parseHexColor(themeCfg.primary);
    final bubbleBg = parseHexColor(themeCfg.bubbleBackground);
    final bubbleBorder = parseHexColor(themeCfg.bubbleBorder);
    final bubbleText = parseHexColor(themeCfg.bubbleText);

    // Pop bubble automatically whenever a brand-new message arrives.
    if (bubble != null &&
        bubble.text.trim().isNotEmpty &&
        bubble.interactionId != _lastBubbleInteractionId) {
      _lastBubbleInteractionId = bubble.interactionId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _isLoved = false);
          _setMode(_DesktopOverlayMode.bubble, autoCollapse: true);
        }
      });
    }

    final activePet = profile == null
        ? null
        : pets.where((p) => p.id == profile.activePetId).firstOrNull;
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final petName = activeCustom.customDisplayName?.trim().isNotEmpty == true
        ? activeCustom.customDisplayName!.trim()
        : (activePet?.name ?? 'ReDawn Pet');

    final petWidget = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) => DesktopWindowService.instance.startDragging(),
      onTap: () {
        if (_mode == _DesktopOverlayMode.menu) {
          _setMode(_DesktopOverlayMode.idle);
        } else {
          unawaited(_speakQuickGreeting());
        }
      },
      onSecondaryTap: () {
        _setMode(
          _mode == _DesktopOverlayMode.menu
              ? _DesktopOverlayMode.idle
              : _DesktopOverlayMode.menu,
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
        child: SizedBox(
          width: petSize + 10,
          height: petSize + 24,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              ValueListenableBuilder<LipSyncSnapshot>(
                valueListenable: audio.lipSyncNotifier,
                builder: (context, lipSync, _) {
                  return PetCharacterView(
                    imagePath: activePet != null
                        ? CompanionOrchestrator.resolvePetImagePathSync(
                            petRow: activePet,
                            expression: 'idle',
                          )
                        : 'assets/pets/gentle_female/idle.png',
                    talkSmallImagePath: activePet?.isCustom == true
                        ? null
                        : sprites['talk_small'],
                    talkMidImagePath: activePet?.isCustom == true
                        ? null
                        : sprites['talk_mid'],
                    talkImagePath:
                        activePet?.isCustom == true ? null : sprites['talk'],
                    blinkImagePath:
                        activePet?.isCustom == true ? null : sprites['blink'],
                    waveImagePath:
                        activePet?.isCustom == true ? null : sprites['wave'],
                    winkImagePath:
                        activePet?.isCustom == true ? null : sprites['wink'],
                    lipSyncEnvelope: lipSync.envelope,
                    lipSyncFrameMs: lipSync.frameMs,
                    lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                    isCustomFile: activePet?.isCustom ?? false,
                    size: petSize,
                    opacity: profile?.overlayOpacity ?? 1.0,
                    isSpeaking: lipSync.isSpeaking,
                    animationStyle: activeCustom.animationStyle ??
                        defaultAnimationStyleForPet(
                          profile?.activePetId ?? 'gentle_female',
                        ),
                  );
                },
              ),
              // Subtle hover controls pill (appears ONLY when mouse hovers Pet)
              if (_isHovering && _mode == _DesktopOverlayMode.idle)
                Positioned(
                  top: 0,
                  right: edgeLeft ? null : 2,
                  left: edgeLeft ? 2 : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: bubbleBg.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MiniHoverBtn(
                          icon: Icons.grid_view_rounded,
                          tooltip: 'Menu nhanh',
                          color: bubbleText,
                          onTap: () => _setMode(_DesktopOverlayMode.menu),
                        ),
                        _MiniHoverBtn(
                          icon: Icons.open_in_full_rounded,
                          tooltip: 'Mở cửa sổ lớn',
                          color: primary,
                          onTap: () =>
                              DesktopWindowService.instance.exitMiniPetMode(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    Widget content;
    if (_mode == _DesktopOverlayMode.menu) {
      final menuCard = _buildMenuCard(
        petName: petName,
        todos: todos,
        primary: primary,
        bubbleBg: bubbleBg,
        bubbleBorder: bubbleBorder,
        bubbleText: bubbleText,
        soundEnabled: (profile?.outputMode ?? 'both') != 'text_only',
        isGlass: themeCfg.bubbleBorderWidth < 2.25,
      );
      content = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: edgeLeft
            ? [petWidget, const SizedBox(width: 6), menuCard]
            : [menuCard, const SizedBox(width: 6), petWidget],
      );
    } else if (_mode == _DesktopOverlayMode.bubble) {
      final text = bubble?.text.trim().isNotEmpty == true
          ? bubble!.text
          : 'Chào bạn nha! Hôm nay mình đi nhẹ nhàng từng bước thôi nhé.';
      final bubbleWidget = ValueListenableBuilder<bool>(
        valueListenable: audio.isSpeakingNotifier,
        builder: (context, speaking, _) {
          return ComicSpeechBubble(
            text: text,
            backgroundColor: bubbleBg,
            borderColor: bubbleBorder,
            textColor: bubbleText,
            accentColor: primary,
            borderWidth: themeCfg.bubbleBorderWidth,
            fontFamily: themeCfg.bubbleFontFamily,
            tailSide:
                edgeLeft ? BubbleTailSide.left : BubbleTailSide.right,
            isLoved: _isLoved,
            isSpeaking: speaking,
            voiceBadgeLabel: activeVoice.shortName,
            maxWidth: 236,
            onLove: () {
              setState(() => _isLoved = !_isLoved);
              if (bubble != null) {
                unawaited(
                  ref
                      .read(empathyEngineProvider)
                      .recordFeedback(bubble.interactionId, 'loved'),
                );
              }
            },
            onSpeak: () async {
              if (profile == null) return;
              _setMode(_DesktopOverlayMode.bubble, autoCollapse: true);
              await audio.speakWithVoice(
                text: text,
                voice: activeVoice,
                personaId: profile.activePersonaId,
                triggerReason: bubble?.triggerReason ?? 'tap_random',
                strictVoiceLock: activeCustom.strictVoiceLock,
              );
            },
            onStop: () => unawaited(audio.stopVoicePreview()),
            onMenu: () => _setMode(_DesktopOverlayMode.menu),
            onDismiss: () => _setMode(_DesktopOverlayMode.idle),
            microActionLabel: bubble?.microActionLabel,
            onMicroAction: bubble?.microActionType == 'reschedule_light'
                ? () async {
                    final moved = await orchestrator.rescheduleLightTasks();
                    if (!mounted) return;
                    _setMode(_DesktopOverlayMode.bubble, autoCollapse: true);
                    unawaited(
                      orchestrator.triggerCompanion(
                        triggerReason: 'tap_random',
                        explanation: 'Đã dời việc nhẹ từ Pet Desktop',
                        expression: 'comforting',
                        bypassGuardrails: true,
                        customTextOverride: moved > 0
                            ? 'Đã dời $moved việc nhẹ sang ngày mai giúp bạn rồi nhé!'
                            : 'Hiện không có việc nhẹ nào để dời — bạn cứ nghỉ một chút nhé.',
                        sendToOverlay: false,
                      ),
                    );
                  }
                : null,
          );
        },
      );
      content = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: edgeLeft
            ? [petWidget, const SizedBox(width: 4), bubbleWidget]
            : [bubbleWidget, const SizedBox(width: 4), petWidget],
      );
    } else {
      content = petWidget;
    }

    // 100% transparent root canvas — NO LiquidGlassBackdrop, NO rectangular box!
    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: edgeLeft ? Alignment.bottomLeft : Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
          child: content,
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String petName,
    required List<Todo> todos,
    required Color primary,
    required Color bubbleBg,
    required Color bubbleBorder,
    required Color bubbleText,
    required bool soundEnabled,
    required bool isGlass,
  }) {
    final pending = todos.where((t) => !t.isCompleted).toList();
    return GlassBubbleSurface(
      tintColor: bubbleBg,
      highlightColor: primary,
      borderRadius: 22,
      blurSigma: isGlass ? 16 : 0,
      enableBlur: isGlass,
      padding: const EdgeInsets.all(10),
      child: SizedBox(
        width: 214,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    petName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: bubbleText,
                    ),
                  ),
                ),
                _MiniHoverBtn(
                  icon: soundEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  tooltip: soundEnabled ? 'Tắt tiếng' : 'Bật tiếng',
                  color: soundEnabled
                      ? primary
                      : bubbleText.withValues(alpha: 0.45),
                  onTap: () {
                    ref.read(companionDisplayProvider).emitInAppAction(
                          const CompanionUserAction(action: 'toggle_sound'),
                        );
                  },
                ),
                _MiniHoverBtn(
                  icon: Icons.close_rounded,
                  tooltip: 'Thu gọn về Pet',
                  color: bubbleText.withValues(alpha: 0.65),
                  onTap: () => _setMode(_DesktopOverlayMode.idle),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _tabBtn(
                    'Tiện ích',
                    _menuTab == 0,
                    primary,
                    bubbleText,
                    () => setState(() => _menuTab = 0),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _tabBtn(
                    'Việc (${pending.length})',
                    _menuTab == 1,
                    primary,
                    bubbleText,
                    () => setState(() => _menuTab = 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 210),
              child: SingleChildScrollView(
                child: _menuTab == 0
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _menuAction(
                            icon: Icons.chat_bubble_outline_rounded,
                            label: 'Nói lời động viên',
                            primary: primary,
                            textColor: bubbleText,
                            onTap: () => unawaited(_speakQuickGreeting()),
                          ),
                          _menuAction(
                            icon: Icons.radio_rounded,
                            label: 'Mở Đài phát thanh 20s',
                            primary: primary,
                            textColor: bubbleText,
                            onTap: () => _openMainRoute(
                              const RadioPlayerScreen(),
                            ),
                          ),
                          _menuAction(
                            icon: Icons.forum_rounded,
                            label: 'Tâm sự cùng Pet',
                            primary: primary,
                            textColor: bubbleText,
                            onTap: () => _openMainRoute(
                              const CompanionChatScreen(),
                            ),
                          ),
                          _menuAction(
                            icon: Icons.open_in_full_rounded,
                            label: 'Mở cửa sổ lớn',
                            primary: primary,
                            textColor: bubbleText,
                            onTap: () => DesktopWindowService.instance
                                .exitMiniPetMode(),
                          ),
                        ],
                      )
                    : pending.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'Không còn việc nào đang chờ ✨',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: bubbleText.withValues(alpha: 0.72),
                              ),
                            ),
                          )
                        : Column(
                            children: pending.take(6).map((todo) {
                              return InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  ref
                                      .read(companionDisplayProvider)
                                      .emitInAppAction(
                                        CompanionUserAction(
                                          action: 'complete_todo',
                                          todoId: todo.id,
                                        ),
                                      );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.radio_button_unchecked_rounded,
                                        size: 16,
                                        color: primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          todo.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: bubbleText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(
    String label,
    bool active,
    Color primary,
    Color textColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? primary.withValues(alpha: 0.18)
              : textColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? primary : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.2,
            fontWeight: FontWeight.w700,
            color: active ? primary : textColor.withValues(alpha: 0.78),
          ),
        ),
      ),
    );
  }

  Widget _menuAction({
    required IconData icon,
    required String label,
    required Color primary,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        child: Row(
          children: [
            Icon(icon, size: 16, color: primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniHoverBtn extends StatelessWidget {
  const _MiniHoverBtn({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}
