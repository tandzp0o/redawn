import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/adapters/alarm_engine_adapter.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

class AlarmScreen extends ConsumerWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.redawn;
    final alarmsAsync = ref.watch(alarmsProvider);
    final alarms = alarmsAsync.asData?.value ?? const <Alarm>[];

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: GlassFloatingNavBar.fabMarginFor(context),
        child: FloatingActionButton.extended(
          onPressed: () => _openAlarmEditor(context, ref),
          icon: const Icon(Icons.alarm_add_rounded),
          label: const Text('Thêm báo thức'),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            GlassFloatingNavBar.clearanceFor(context, withFab: true),
          ),
          children: [
            Text(
              'Báo thức buổi sáng',
              style: TextStyle(
                fontFamily: t.displayFontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sau khi tắt chuông, bạn đồng hành có thể chào buổi sáng và đọc các đầu việc hôm nay.',
              style: TextStyle(fontSize: 13.5, color: t.textSecondary),
            ),
            const SizedBox(height: 16),
            if (alarms.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.wb_twilight_rounded,
                          size: 42, color: t.primary),
                      const SizedBox(height: 10),
                      const Text(
                        'Chưa có báo thức nào',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bấm "Thêm báo thức" để tạo chuông đánh thức nhẹ nhàng mỗi sáng.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: t.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...alarms.map((alarm) => _AlarmCard(
                    alarm: alarm,
                    onEdit: () => _openAlarmEditor(context, ref, existing: alarm),
                  )),
          ],
        ),
      ),
    );
  }

  Future<void> _openAlarmEditor(
    BuildContext context,
    WidgetRef ref, {
    Alarm? existing,
  }) async {
    var time = existing != null
        ? TimeOfDay(hour: existing.hour, minute: existing.minute)
        : const TimeOfDay(hour: 6, minute: 45);
    final labelCtrl =
        TextEditingController(text: existing?.label ?? 'Thức dậy nhẹ nhàng');
    final days = existing != null
        ? AlarmEngineAdapter.decodeRepeatDays(existing.repeatDaysJson).toSet()
        : <int>{1, 2, 3, 4, 5};
    final ringtoneOptions = const [
      'assets/audio/rings/morning_chime.wav',
      'assets/audio/rings/soft_piano.wav',
    ];
    var ringtone = ringtoneOptions.contains(existing?.ringtoneAsset)
        ? existing!.ringtoneAsset
        : ringtoneOptions.first;
    final validPersonaIds = builtinPersonas.map((p) => p.id).toSet();
    var personaId = (existing?.personaId != null &&
            validPersonaIds.contains(existing!.personaId))
        ? existing.personaId
        : null;
    var readTodos = existing?.readTodosAfter ?? true;
    var snoozeMin = const [3, 5, 10, 15].contains(existing?.snoozeMinutes)
        ? existing!.snoozeMinutes
        : 5;

    const dayLabels = [
      (1, 'T2'),
      (2, 'T3'),
      (3, 'T4'),
      (4, 'T5'),
      (5, 'T6'),
      (6, 'T7'),
      (7, 'CN'),
    ];

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setSheetState) {
              return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          existing == null
                              ? 'Tạo báo thức mới'
                              : 'Chỉnh sửa báo thức',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (existing != null)
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              final db = ref.read(appDatabaseProvider);
                              await ref
                                  .read(alarmEngineProvider)
                                  .cancelAlarm(existing.id);
                              await (db.delete(db.alarms)
                                    ..where((r) => r.id.equals(existing.id)))
                                  .go();
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: time,
                        );
                        if (picked != null) {
                          setSheetState(() => time = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(ctx)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: labelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nhãn báo thức',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Lặp lại',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: dayLabels.map((d) {
                        final selected = days.contains(d.$1);
                        return FilterChip(
                          label: Text(d.$2),
                          selected: selected,
                          onSelected: (v) {
                            setSheetState(() {
                              if (v) {
                                days.add(d.$1);
                              } else {
                                days.remove(d.$1);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: ringtone,
                      decoration: const InputDecoration(labelText: 'Nhạc chuông'),
                      items: const [
                        DropdownMenuItem(
                          value: 'assets/audio/rings/morning_chime.wav',
                          child: Text('Chuông Kalimba Buổi Sáng'),
                        ),
                        DropdownMenuItem(
                          value: 'assets/audio/rings/soft_piano.wav',
                          child: Text('Piano Rhodes Ấm Áp'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setSheetState(() => ringtone = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      initialValue: personaId,
                      decoration: const InputDecoration(
                        labelText: 'Giọng chào buổi sáng',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Theo Bạn đồng hành hiện tại'),
                        ),
                        ...builtinPersonas.map(
                          (p) => DropdownMenuItem<String?>(
                            value: p.id,
                            child: Text(p.name),
                          ),
                        ),
                      ],
                      onChanged: (v) => setSheetState(() => personaId = v),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Đọc To-do sau khi tắt báo thức'),
                      value: readTodos,
                      onChanged: (v) => setSheetState(() => readTodos = v),
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Thời gian báo lại (Snooze):',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: snoozeMin,
                          items: const [3, 5, 10, 15]
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text('$m phút'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setSheetState(() => snoozeMin = v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final db = ref.read(appDatabaseProvider);
                          final engine = ref.read(alarmEngineProvider);
                          final sortedDays = days.toList()..sort();
                          final daysJson = jsonEncode(sortedDays);
                          final label = labelCtrl.text.trim().isEmpty
                              ? 'Báo thức'
                              : labelCtrl.text.trim();

                          final profile = await db.getProfile();
                          final notifIcon = notificationSmallIconForPet(
                            profile.activePetId,
                          );
                          final accent = parseHexColor(
                            ref.read(activeThemeConfigProvider).primary,
                          );

                          if (existing == null) {
                            final newId = await db.into(db.alarms).insert(
                                  AlarmsCompanion.insert(
                                    label: Value(label),
                                    hour: time.hour,
                                    minute: time.minute,
                                    repeatDaysJson: Value(daysJson),
                                    ringtoneAsset: Value(ringtone),
                                    personaId: Value(personaId),
                                    readTodosAfter: Value(readTodos),
                                    snoozeMinutes: Value(snoozeMin),
                                  ),
                                );
                            final created = await (db.select(db.alarms)
                                  ..where((r) => r.id.equals(newId)))
                                .getSingle();
                            await engine.scheduleAlarm(
                              created,
                              notificationIcon: notifIcon,
                              iconColor: accent,
                            );
                          } else {
                            await (db.update(db.alarms)
                                  ..where((r) => r.id.equals(existing.id)))
                                .write(
                              AlarmsCompanion(
                                label: Value(label),
                                hour: Value(time.hour),
                                minute: Value(time.minute),
                                repeatDaysJson: Value(daysJson),
                                ringtoneAsset: Value(ringtone),
                                personaId: Value(personaId),
                                readTodosAfter: Value(readTodos),
                                snoozeMinutes: Value(snoozeMin),
                                isEnabled: const Value(true),
                              ),
                            );
                            final updated = await (db.select(db.alarms)
                                  ..where((r) => r.id.equals(existing.id)))
                                .getSingle();
                            await engine.scheduleAlarm(
                              updated,
                              notificationIcon: notifIcon,
                              iconColor: accent,
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Lưu báo thức'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    } finally {
      Future<void>.delayed(
        const Duration(milliseconds: 350),
        labelCtrl.dispose,
      );
    }
  }
}

class _AlarmCard extends ConsumerWidget {
  const _AlarmCard({required this.alarm, required this.onEdit});

  final Alarm alarm;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.redawn;
    final days = AlarmEngineAdapter.decodeRepeatDays(alarm.repeatDaysJson);
    final timeStr =
        '${alarm.hour.toString().padLeft(2, '0')}:${alarm.minute.toString().padLeft(2, '0')}';
    const dayNames = {
      1: 'T2',
      2: 'T3',
      3: 'T4',
      4: 'T5',
      5: 'T6',
      6: 'T7',
      7: 'CN',
    };
    final daysText = days.isEmpty
        ? 'Một lần'
        : days.length == 7
            ? 'Hằng ngày'
            : days.map((d) => dayNames[d] ?? '').join(', ');

    final activeVoice = ref.watch(activeVoiceProfileProvider);
    final voiceLabel = alarm.personaId != null
        ? voiceProfileById(defaultVoiceIdForPersona(alarm.personaId!)).shortName
        : '${activeVoice.shortName} (theo Pet)';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassBubbleSurface(
        borderRadius: 24,
        onTap: onEdit,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontFamily: t.displayFontFamily,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: alarm.isEnabled ? t.textPrimary : t.textSecondary,
                    ),
                  ),
                  Text(
                    '${alarm.label} · $daysText',
                    style: TextStyle(
                      fontSize: 13,
                      color: t.textSecondary,
                    ),
                  ),
                  if (alarm.readTodosAfter) ...[
                    const SizedBox(height: 5),
                    GlassPillBadge(
                      tintColor: t.primary.withValues(alpha: 0.12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lock_outline_rounded,
                              size: 11, color: t.primary),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Giọng: $voiceLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.8,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              value: alarm.isEnabled,
              onChanged: (val) async {
                final db = ref.read(appDatabaseProvider);
                final engine = ref.read(alarmEngineProvider);
                await (db.update(db.alarms)
                      ..where((r) => r.id.equals(alarm.id)))
                    .write(AlarmsCompanion(isEnabled: Value(val)));
                final updated = await (db.select(db.alarms)
                      ..where((r) => r.id.equals(alarm.id)))
                    .getSingle();
                final profile = await db.getProfile();
                await engine.scheduleAlarm(
                  updated,
                  notificationIcon:
                      notificationSmallIconForPet(profile.activePetId),
                  iconColor: t.primary,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
