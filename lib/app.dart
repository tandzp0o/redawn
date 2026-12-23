import 'dart:async';
import 'dart:io';
import 'package:alarm/utils/alarm_set.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/alarm/alarm_ring_screen.dart';
import 'package:redawn/features/alarm/alarm_screen.dart';
import 'package:redawn/features/companion/companion_screen.dart';
import 'package:redawn/features/home/home_screen.dart';
import 'package:redawn/features/onboarding/onboarding_screen.dart';
import 'package:redawn/features/theme_studio/theme_studio_screen.dart';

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
          return _MainShell(themeConfig: themeConfig);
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

  @override
  void initState() {
    super.initState();
    // Refresh built-in sprite keys (talk_small, talk_mid, wave) on upgrades and
    // initialize orchestrator + overlay sync on start.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(appDatabaseProvider).syncBuiltinPersonasAndPets();
      await ref.read(companionOrchestratorProvider).syncIdleOverlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgPath = widget.themeConfig.backgroundImagePath;
    final hasBgImage = bgPath != null && bgPath.isNotEmpty;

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
              items: const [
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
