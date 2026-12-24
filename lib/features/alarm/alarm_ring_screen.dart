import 'dart:async';
import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/adapters/alarm_engine_adapter.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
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
    final db = ref.read(appDatabaseProvider);
    final engine = ref.read(alarmEngineProvider);
    final empathy = ref.read(empathyEngineProvider);
    final accent = parseHexColor(ref.read(activeThemeConfigProvider).primary);
    await engine.stopAlarm(widget.alarmId);
    await empathy.logBehaviorEvent('ALARM_SNOOZE', scoreDelta: 15);
    final profile = await db.getProfile();
    final row = await (db.select(db.alarms)
          ..where((r) => r.id.equals(widget.alarmId)))
        .getSingleOrNull();
    await engine.snoozeAlarm(
      id: widget.alarmId,
      label: row?.label ?? widget.label,
      snoozeMinutes: widget.snoozeMinutes,
      ringtoneAsset:
          row?.ringtoneAsset ?? 'assets/audio/rings/morning_chime.wav',
      volume: row?.volume ?? 0.85,
      notificationIcon: notificationSmallIconForPet(profile.activePetId),
      iconColor: accent,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _dismiss() async {
    final db = ref.read(appDatabaseProvider);
    final engine = ref.read(alarmEngineProvider);
    final empathy = ref.read(empathyEngineProvider);
    final accent = parseHexColor(ref.read(activeThemeConfigProvider).primary);
    await engine.stopAlarm(widget.alarmId);
    await empathy.logBehaviorEvent('ALARM_ON_TIME', scoreDelta: -10);

    // Reschedule recurring alarms or turn off one-shot alarms in SQLite.
    final row = await (db.select(db.alarms)
          ..where((r) => r.id.equals(widget.alarmId)))
        .getSingleOrNull();
    if (row != null) {
      final repeatDays = AlarmEngineAdapter.decodeRepeatDays(row.repeatDaysJson);
      if (repeatDays.isNotEmpty && row.isEnabled) {
        final profile = await db.getProfile();
        await engine.scheduleAlarm(
          row,
          notificationIcon: notificationSmallIconForPet(profile.activePetId),
          iconColor: accent,
        );
      } else if (repeatDays.isEmpty && row.isEnabled) {
        await (db.update(db.alarms)..where((r) => r.id.equals(row.id)))
            .write(const AlarmsCompanion(isEnabled: Value(false)));
      }
    }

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
    final activePet = pets.where((p) => p.id == profile?.activePetId).firstOrNull;
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final isCustom = activePet?.isCustom ?? false;
    final timeStr =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      body: LiquidGlassBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                GlassBubbleSurface(
                  enableBlur: true,
                  borderRadius: 32,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 22,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        timeStr,
                        style: TextStyle(
                          fontFamily: t.displayFontFamily,
                          fontSize: 64,
                          fontWeight: FontWeight.w700,
                          color: t.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PetCharacterView(
                        imagePath: CompanionOrchestrator.resolvePetImagePathSync(
                          petRow: activePet,
                          expression: 'idle',
                        ),
                        talkSmallImagePath:
                            isCustom ? null : sprites['talk_small'],
                        talkMidImagePath: isCustom ? null : sprites['talk_mid'],
                        talkImagePath: isCustom ? null : sprites['talk'],
                        blinkImagePath: isCustom ? null : sprites['blink'],
                        waveImagePath: isCustom ? null : sprites['wave'],
                        winkImagePath: isCustom ? null : sprites['wink'],
                        isCustomFile: isCustom,
                        size: 168,
                        isSpeaking: false,
                        animationStyle: activeCustom.animationStyle ??
                            defaultAnimationStyleForPet(
                              profile?.activePetId ?? 'gentle_female',
                            ),
                      ),
                    ],
                  ),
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
                        label: const Text(
                          'Tắt & Chào ngày mới',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
