import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/alarm/morning_briefing_screen.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';

class AlarmRingScreen extends ConsumerStatefulWidget {
  const AlarmRingScreen({
    super.key,
    required this.alarmId,
    required this.label,
    required this.snoozeMinutes,
    required this.readTodosAfter,
    this.personaIdOverride,
  });

  final int alarmId;
  final String label;
  final int snoozeMinutes;
  final bool readTodosAfter;
  final String? personaIdOverride;

  @override
  ConsumerState<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends ConsumerState<AlarmRingScreen> {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  Future<void> _snooze() async {
    final engine = ref.read(alarmEngineProvider);
    final empathy = ref.read(empathyEngineProvider);
    await engine.stopAlarm(widget.alarmId);
    await empathy.logBehaviorEvent('ALARM_SNOOZE', scoreDelta: 15);
    final profile = await ref.read(appDatabaseProvider).getProfile();
    await engine.scheduleQuickTestAlarm(
      id: widget.alarmId,
      delay: Duration(minutes: widget.snoozeMinutes),
      notificationIcon: notificationSmallIconForPet(profile.activePetId),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _dismiss() async {
    final engine = ref.read(alarmEngineProvider);
    final empathy = ref.read(empathyEngineProvider);
    await engine.stopAlarm(widget.alarmId);
    await empathy.logBehaviorEvent('ALARM_ON_TIME', scoreDelta: -10);

    if (!mounted) return;
    if (widget.readTodosAfter) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MorningBriefingScreen(
            personaIdOverride: widget.personaIdOverride,
          ),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final pets = ref.watch(petsProvider).asData?.value ?? const [];
    final orchestrator = ref.read(companionOrchestratorProvider);

    final activePet = pets.where((p) => p.id == profile?.activePetId).firstOrNull;
    final timeStr =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: t.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: t.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                timeStr,
                style: TextStyle(
                  fontFamily: t.displayFontFamily,
                  fontSize: 64,
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              FutureBuilder<String>(
                future: orchestrator.resolvePetImagePath(
                  petRow: activePet,
                  expression: 'idle',
                ),
                builder: (context, snap) {
                  return PetCharacterView(
                    imagePath:
                        snap.data ?? 'assets/pets/gentle_female/idle.png',
                    isCustomFile: activePet?.isCustom ?? false,
                    size: 168,
                    isSpeaking: true,
                  );
                },
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _snooze,
                      icon: const Icon(Icons.snooze_rounded),
                      label: Text('Hoãn ${widget.snoozeMinutes}p'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _dismiss,
                      icon: const Icon(Icons.wb_sunny_rounded),
                      label: const Text('Tắt & Chào ngày mới'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
