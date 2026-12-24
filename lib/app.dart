import 'dart:async';
import 'dart:io';
import 'package:alarm/utils/alarm_set.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/desktop_window_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/alarm/alarm_ring_screen.dart';
import 'package:redawn/features/alarm/alarm_screen.dart';
import 'package:redawn/features/chat/companion_chat_screen.dart';
import 'package:redawn/features/companion/companion_screen.dart';
import 'package:redawn/features/home/home_screen.dart';
import 'package:redawn/features/onboarding/onboarding_screen.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/radio/radio_player_screen.dart';
import 'package:redawn/features/theme_studio/theme_studio_screen.dart';
import 'package:window_manager/window_manager.dart' show DragToMoveArea;

class ReDawnApp extends ConsumerStatefulWidget {
  const ReDawnApp({super.key});

  @override
  ConsumerState<ReDawnApp> createState() => _ReDawnAppState();
}

class _ReDawnAppState extends ConsumerState<ReDawnApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  StreamSubscription<AlarmSet>? _alarmRingSub;
  final Set<int> _shownRingIds = <int>{};

  @override
  void initState() {
    super.initState();
    _alarmRingSub =
        ref.read(alarmEngineProvider).ringingStream.listen((alarmSet) async {
      for (final a in alarmSet.alarms) {
        if (_shownRingIds.contains(a.id)) continue;
        _shownRingIds.add(a.id);

        final db = ref.read(appDatabaseProvider);
        final row = await (db.select(db.alarms)
              ..where((r) => r.id.equals(a.id)))
            .getSingleOrNull();

        if (DesktopWindowService.instance.isMiniPetMode) {
          await DesktopWindowService.instance.exitMiniPetMode();
        }

        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => AlarmRingScreen(
              alarmId: a.id,
              label: row?.label ?? a.notificationSettings.title,
              snoozeMinutes: row?.snoozeMinutes ?? 5,
              readTodosAfter: row?.readTodosAfter ?? true,
              personaIdOverride: row?.personaId,
            ),
          ),
        ).whenComplete(() {
          _shownRingIds.remove(a.id);
        });
      }
    });
  }

  @override
  void dispose() {
    _alarmRingSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeConfig = ref.watch(activeThemeConfigProvider);
    final profileAsync = ref.watch(userProfileProvider);

    return MaterialApp(
      navigatorKey: _navKey,
      title: 'ReDawn',
      debugShowCheckedModeBanner: false,
      theme: buildRedawnThemeData(themeConfig),
      home: profileAsync.when(
        data: (profile) {
          if (!profile.onboardingCompleted) {
            return const OnboardingScreen();
          }
          return ValueListenableBuilder<bool>(
            valueListenable:
                DesktopWindowService.instance.isMiniPetModeNotifier,
            builder: (context, isMiniPet, _) {
              if (isMiniPet) {
                return _DesktopMiniPetShell(themeConfig: themeConfig);
              }
              return _MainShell(themeConfig: themeConfig);
            },
          );
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (err, _) => Scaffold(
          body: Center(child: Text('Lỗi khởi tạo: $err')),
        ),
      ),
    );
  }
}

class _MainShell extends ConsumerStatefulWidget {
  const _MainShell({required this.themeConfig});

  final RedawnThemeConfig themeConfig;

  @override
  ConsumerState<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<_MainShell> {
  int _tabIndex = 0;

  static const _pages = [
    HomeScreen(),
    AlarmScreen(),
    CompanionScreen(),
    ThemeStudioScreen(),
  ];

  static const _navItems = [
    GlassNavItem(
      icon: Icons.wb_sunny_outlined,
      activeIcon: Icons.wb_sunny_rounded,
      label: 'Hôm nay',
    ),
    GlassNavItem(
      icon: Icons.alarm_outlined,
      activeIcon: Icons.alarm_rounded,
      label: 'Báo thức',
    ),
    GlassNavItem(
      icon: Icons.favorite_outline_rounded,
      activeIcon: Icons.favorite_rounded,
      label: 'Đồng hành',
    ),
    GlassNavItem(
      icon: Icons.palette_outlined,
      activeIcon: Icons.palette_rounded,
      label: 'Giao diện',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Refresh built-in sprite keys (talk_small, talk_mid, wave, wink) on upgrades
    // and initialize orchestrator + overlay sync on start.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(appDatabaseProvider).syncBuiltinPersonasAndPets();
      await ref.read(companionOrchestratorProvider).syncIdleOverlay();
      // Silent online update check after startup settles (zero popup if offline).
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          unawaited(
            ref.read(appUpdateServiceProvider).checkForUpdates(silent: true),
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final bgPath = widget.themeConfig.backgroundImagePath;
    final hasBgImage = bgPath != null && bgPath.isNotEmpty;
    final useDesktopRail = GlassFloatingNavBar.usesDesktopRail(context);

    return LiquidGlassBackdrop(
      isDark: widget.themeConfig.isDark,
      child: Stack(
        children: [
          if (hasBgImage)
            Positioned.fill(
              child: Opacity(
                opacity: widget.themeConfig.backgroundOpacity.clamp(0.05, 0.45),
                child: Image.file(
                  File(bgPath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          if (useDesktopRail)
            Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: Row(
                  children: [
                    _buildDesktopSidebar(context, t),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 960),
                          child: IndexedStack(
                            index: _tabIndex,
                            children: _pages,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: IndexedStack(
                index: _tabIndex,
                children: _pages,
              ),
              bottomNavigationBar: GlassFloatingNavBar(
                currentIndex: _tabIndex,
                onTap: (idx) => setState(() => _tabIndex = idx),
                items: _navItems,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar(BuildContext context, RedawnThemeTokens t) {
    final profile = ref.watch(userProfileProvider).asData?.value;
    final pets = ref.watch(petsProvider).asData?.value ?? const <InstalledPet>[];
    final voice = ref.watch(activeVoiceProfileProvider);
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final audio = ref.read(audioAgentProvider);
    final activePet = profile == null
        ? null
        : pets.where((p) => p.id == profile.activePetId).firstOrNull;
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final petName = activeCustom.customDisplayName?.trim().isNotEmpty == true
        ? activeCustom.customDisplayName!.trim()
        : (activePet?.name ?? 'Linh');

    return Container(
      width: 232,
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
      child: GlassBubbleSurface(
        enableBlur: true,
        blurSigma: 20,
        borderRadius: 28,
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/branding/redawn_logo.png',
                    width: 34,
                    height: 34,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Icon(Icons.wb_sunny_rounded, color: t.primary),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ReDawn',
                        style: TextStyle(
                          fontFamily: t.displayFontFamily,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        'Desktop Cozy Studio',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Mini Live Pet Preview inside Sidebar
            GestureDetector(
              onTap: () => ref.read(companionOrchestratorProvider).triggerCompanion(
                    triggerReason: 'tap_random',
                    explanation: 'Chạm Pet trên thanh điều hướng Desktop',
                    expression: 'happy',
                    bypassGuardrails: true,
                    sendToOverlay: false,
                  ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: t.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: t.primary.withValues(alpha: 0.16),
                  ),
                ),
                child: Column(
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
                          talkImagePath: activePet?.isCustom == true
                              ? null
                              : sprites['talk'],
                          blinkImagePath: activePet?.isCustom == true
                              ? null
                              : sprites['blink'],
                          waveImagePath: activePet?.isCustom == true
                              ? null
                              : sprites['wave'],
                          winkImagePath: activePet?.isCustom == true
                              ? null
                              : sprites['wink'],
                          lipSyncEnvelope: lipSync.envelope,
                          lipSyncFrameMs: lipSync.frameMs,
                          lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                          isCustomFile: activePet?.isCustom ?? false,
                          size: 76,
                          isSpeaking: lipSync.isSpeaking,
                          animationStyle: activeCustom.animationStyle ??
                              defaultAnimationStyleForPet(
                                profile?.activePetId ?? 'gentle_female',
                              ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      petName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      voice.shortName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Primary 4 Navigation Tabs
            ...List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final selected = _tabIndex == i;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _tabIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? t.primary.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 20,
                            color: selected ? t.primary : t.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: selected ? t.primary : t.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const Divider(height: 18),
            // Quick Direct Feature Shortcuts
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const RadioPlayerScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.radio_rounded, size: 17),
                label: const Text('Đài phát thanh 20s'),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CompanionChatScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.forum_rounded, size: 17),
                label: const Text('Tâm sự cùng Pet'),
              ),
            ),
            const Spacer(),
            if (DesktopWindowService.isSupported)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () =>
                      DesktopWindowService.instance.enterMiniPetMode(),
                  icon: const Icon(Icons.picture_in_picture_alt_rounded, size: 17),
                  label: const Text('Pet Mini luôn nổi'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Compact Always-on-Top Floating Pet Widget for Windows Desktop (mirrors
/// Android's floating Pet Overlay with 60fps lip-sync, drag-anywhere header,
/// comic bubble, and 1-click jump back to full window / Radio / Chat).
class _DesktopMiniPetShell extends ConsumerWidget {
  const _DesktopMiniPetShell({required this.themeConfig});

  final RedawnThemeConfig themeConfig;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.redawn;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final pets = ref.watch(petsProvider).asData?.value ?? const <InstalledPet>[];
    final bubble = ref.watch(inAppBubbleProvider).asData?.value;
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final audio = ref.read(audioAgentProvider);
    final orchestrator = ref.read(companionOrchestratorProvider);

    final activePet = profile == null
        ? null
        : pets.where((p) => p.id == profile.activePetId).firstOrNull;
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final petName = activeCustom.customDisplayName?.trim().isNotEmpty == true
        ? activeCustom.customDisplayName!.trim()
        : (activePet?.name ?? 'ReDawn Pet');

    final header = Row(
      children: [
        Icon(Icons.drag_indicator_rounded, size: 16, color: t.textSecondary),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            petName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: t.textPrimary,
            ),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Mở lại cửa sổ lớn',
          onPressed: () => DesktopWindowService.instance.exitMiniPetMode(),
          icon: const Icon(Icons.open_in_full_rounded, size: 16),
        ),
      ],
    );

    return LiquidGlassBackdrop(
      isDark: themeConfig.isDark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsets.all(10),
          child: GlassBubbleSurface(
            enableBlur: true,
            blurSigma: 20,
            borderRadius: 24,
            highlighted: true,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(
              children: [
                if (DesktopWindowService.isSupported)
                  DragToMoveArea(child: header)
                else
                  header,
                const SizedBox(height: 4),
                Expanded(
                  child: GestureDetector(
                    onTap: () => orchestrator.triggerCompanion(
                      triggerReason: 'tap_random',
                      explanation: 'Chạm vào Pet Mini Desktop',
                      expression: 'happy',
                      bypassGuardrails: true,
                      sendToOverlay: false,
                    ),
                    child: Center(
                      child: ValueListenableBuilder<LipSyncSnapshot>(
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
                            talkImagePath: activePet?.isCustom == true
                                ? null
                                : sprites['talk'],
                            blinkImagePath: activePet?.isCustom == true
                                ? null
                                : sprites['blink'],
                            waveImagePath: activePet?.isCustom == true
                                ? null
                                : sprites['wave'],
                            winkImagePath: activePet?.isCustom == true
                                ? null
                                : sprites['wink'],
                            lipSyncEnvelope: lipSync.envelope,
                            lipSyncFrameMs: lipSync.frameMs,
                            lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                            isCustomFile: activePet?.isCustom ?? false,
                            size: 132,
                            isSpeaking: lipSync.isSpeaking,
                            animationStyle: activeCustom.animationStyle ??
                                defaultAnimationStyleForPet(
                                  profile?.activePetId ?? 'gentle_female',
                                ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: t.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    (bubble?.text.trim().isNotEmpty == true)
                        ? bubble!.text
                        : 'Chạm vào mình để nghe một lời động viên nhỏ nhé ✨',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: t.bubbleFontFamily,
                      fontSize: 13.5,
                      height: 1.32,
                      color: t.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton.filledTonal(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Nói một câu động viên',
                      onPressed: () => orchestrator.triggerCompanion(
                        triggerReason: 'tap_random',
                        explanation: 'Động viên từ Pet Mini Desktop',
                        expression: 'happy',
                        bypassGuardrails: true,
                        sendToOverlay: false,
                      ),
                      icon: const Icon(Icons.chat_bubble_rounded, size: 17),
                    ),
                    IconButton.filledTonal(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Mở Đài phát thanh 20s',
                      onPressed: () async {
                        await DesktopWindowService.instance.exitMiniPetMode();
                        if (context.mounted) {
                          unawaited(
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const RadioPlayerScreen(),
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.radio_rounded, size: 17),
                    ),
                    IconButton.filledTonal(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Mở phòng Tâm sự',
                      onPressed: () async {
                        await DesktopWindowService.instance.exitMiniPetMode();
                        if (context.mounted) {
                          unawaited(
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CompanionChatScreen(),
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.forum_rounded, size: 17),
                    ),
                    IconButton.filled(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Phóng to lại',
                      onPressed: () =>
                          DesktopWindowService.instance.exitMiniPetMode(),
                      icon: const Icon(Icons.open_in_full_rounded, size: 17),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
