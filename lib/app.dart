import 'dart:async';
import 'dart:io';
import 'package:alarm/utils/alarm_set.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/providers/app_providers.dart';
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
    // Initialize orchestrator & sync overlay on start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(companionOrchestratorProvider).syncIdleOverlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgPath = widget.themeConfig.backgroundImagePath;
    final hasBgImage = bgPath != null && bgPath.isNotEmpty;

    return Stack(
      children: [
        if (hasBgImage)
          Positioned.fill(
            child: Opacity(
              opacity: widget.themeConfig.backgroundOpacity.clamp(0.05, 0.45),
              child: Image.file(
                File(bgPath),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: context.redawn.background),
              ),
            ),
          ),
        Scaffold(
          backgroundColor:
              hasBgImage ? Colors.transparent : context.redawn.background,
          body: IndexedStack(
            index: _tabIndex,
            children: _pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.wb_sunny_outlined),
                selectedIcon: Icon(Icons.wb_sunny_rounded),
                label: 'Hôm nay',
              ),
              NavigationDestination(
                icon: Icon(Icons.alarm_outlined),
                selectedIcon: Icon(Icons.alarm_rounded),
                label: 'Báo thức',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_outline_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Đồng hành',
              ),
              NavigationDestination(
                icon: Icon(Icons.palette_outlined),
                selectedIcon: Icon(Icons.palette_rounded),
                label: 'Giao diện',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
