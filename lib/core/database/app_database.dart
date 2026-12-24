import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/tables.dart';
import 'package:redawn/core/theme/builtin_themes.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfiles,
    DailyRoutineBlocks,
    Alarms,
    Todos,
    MoodCheckins,
    PersonalBaselines,
    BehavioralEvents,
    CompanionInteractions,
    InstalledThemes,
    InstalledPersonas,
    InstalledPets,
    VoiceClips,
    ChatMessages,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'redawn_local'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedInitialData();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(userProfiles, userProfiles.userGender);
            await m.addColumn(userProfiles, userProfiles.userAge);
            await m.addColumn(userProfiles, userProfiles.useCustomPronouns);
            await syncBuiltinPersonasAndPets();
          }
          if (from < 3) {
            await m.addColumn(
              userProfiles,
              userProfiles.petCustomizationsJson,
            );
            await syncBuiltinThemesAndCatalog();
          }
          if (from < 4) {
            await m.createTable(chatMessages);
            await m.addColumn(userProfiles, userProfiles.radioBgmId);
            await m.addColumn(userProfiles, userProfiles.customBgmPath);
            await m.addColumn(userProfiles, userProfiles.radioBgmVolume);
            await syncBuiltinPersonasAndPets();
          }
        },
        beforeOpen: (details) async {
          if (!details.wasCreated) {
            await syncBuiltinPersonasAndPets();
          }
        },
      );

  Future<void> syncBuiltinThemesAndCatalog() async {
    for (final t in builtinThemes) {
      await into(installedThemes).insert(
        InstalledThemesCompanion.insert(
          id: t.id,
          name: t.name,
          isBuiltin: const Value(true),
          configJson: t.toJsonString(),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
    await syncBuiltinPersonasAndPets();
  }

  Future<void> syncBuiltinPersonasAndPets() async {
    for (final p in builtinPersonas) {
      await into(installedPersonas).insert(
        InstalledPersonasCompanion.insert(
          id: p.id,
          name: p.name,
          roleType: p.roleType,
          voiceGender: p.voiceGender,
          isBuiltin: const Value(true),
          configJson: encodePersonaConfig(p),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }

    for (final pet in builtinPets) {
      await into(installedPets).insert(
        InstalledPetsCompanion.insert(
          id: pet.id,
          name: pet.name,
          isBuiltin: const Value(true),
          configJson: encodePetConfig(pet),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  }

  Future<void> _seedInitialData() async {
    await into(userProfiles).insert(
      const UserProfilesCompanion(id: Value(1)),
      mode: InsertMode.insertOrIgnore,
    );

    await applyRoutinePreset('office');

    for (final t in builtinThemes) {
      await into(installedThemes).insert(
        InstalledThemesCompanion.insert(
          id: t.id,
          name: t.name,
          isBuiltin: const Value(true),
          configJson: t.toJsonString(),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }

    await syncBuiltinPersonasAndPets();

    await _seedDefaultBaselines();
  }

  Future<void> _seedDefaultBaselines() async {
    final defaults = <String, double>{
      'avg_wake_minute': 405.0, // 06:45
      'avg_last_active_minute': 1350.0, // 22:30
      'avg_snooze_count': 1.0,
      'avg_daily_completion_rate': 0.65,
      'avg_daily_task_count': 4.0,
    };
    for (final entry in defaults.entries) {
      await into(personalBaselines).insert(
        PersonalBaselinesCompanion.insert(
          metricKey: entry.key,
          emaValue: entry.value,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  Future<void> applyRoutinePreset(String presetKey) async {
    final blocks = routinePresets[presetKey] ?? routinePresets['office']!;
    await delete(dailyRoutineBlocks).go();
    await batch((b) {
      b.insertAll(
        dailyRoutineBlocks,
        blocks
            .map(
              (blk) => DailyRoutineBlocksCompanion.insert(
                dayType: blk.dayType,
                blockType: blk.blockType,
                label: blk.label,
                startMinute: blk.startMinute,
                endMinute: blk.endMinute,
                strictDnd: Value(blk.strictDnd),
              ),
            )
            .toList(),
      );
    });
  }

  Stream<UserProfile> watchProfile() {
    return (select(userProfiles)..where((t) => t.id.equals(1))).watchSingle();
  }

  Future<UserProfile> getProfile() async {
    return (select(userProfiles)..where((t) => t.id.equals(1))).getSingle();
  }

  Future<void> updateProfile(UserProfilesCompanion companion) async {
    await (update(userProfiles)..where((t) => t.id.equals(1)))
        .write(companion.copyWith(updatedAt: Value(DateTime.now())));
  }

  Stream<List<DailyRoutineBlock>> watchRoutineBlocks() {
    return (select(dailyRoutineBlocks)
          ..orderBy([
            (t) => OrderingTerm(expression: t.dayType),
            (t) => OrderingTerm(expression: t.startMinute),
          ]))
        .watch();
  }

  Future<List<DailyRoutineBlock>> getRoutineBlocks() {
    return (select(dailyRoutineBlocks)
          ..orderBy([(t) => OrderingTerm(expression: t.startMinute)]))
        .get();
  }

  Stream<List<Todo>> watchAllTodos() {
    return (select(todos)
          ..orderBy([
            (t) => OrderingTerm(expression: t.isCompleted),
            (t) => OrderingTerm(
                  expression: t.priority,
                  mode: OrderingMode.desc,
                ),
            (t) => OrderingTerm(expression: t.dueDate),
            (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .watch();
  }

  Future<List<Todo>> getAllTodos() {
    return (select(todos)
          ..orderBy([
            (t) => OrderingTerm(expression: t.isCompleted),
            (t) => OrderingTerm(
                  expression: t.priority,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();
  }

  Stream<List<Alarm>> watchAlarms() {
    return (select(alarms)
          ..orderBy([
            (t) => OrderingTerm(expression: t.hour),
            (t) => OrderingTerm(expression: t.minute),
          ]))
        .watch();
  }

  Stream<List<InstalledTheme>> watchThemes() {
    return (select(installedThemes)
          ..orderBy([
            (t) => OrderingTerm(expression: t.isBuiltin, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.installedAt),
          ]))
        .watch();
  }

  Stream<List<InstalledPersona>> watchPersonas() {
    return (select(installedPersonas)
          ..orderBy([
            (t) => OrderingTerm(expression: t.isBuiltin, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.installedAt),
          ]))
        .watch();
  }

  Stream<List<InstalledPet>> watchPets() {
    return (select(installedPets)
          ..orderBy([
            (t) => OrderingTerm(expression: t.isBuiltin, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.installedAt),
          ]))
        .watch();
  }

  Stream<List<CompanionInteraction>> watchRecentInteractions({int limit = 40}) {
    return (select(companionInteractions)
          ..orderBy([
            (t) => OrderingTerm(expression: t.shownAt, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .watch();
  }

  Stream<List<ChatMessage>> watchChatMessages({
    required String petId,
    int limit = 80,
  }) {
    return (select(chatMessages)
          ..where((t) => t.petId.equals(petId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.asc),
          ])
          ..limit(limit))
        .watch();
  }

  Future<int> insertChatMessage(ChatMessagesCompanion row) {
    return into(chatMessages).insert(row);
  }

  Future<void> clearChatHistory({String? petId}) async {
    if (petId != null) {
      await (delete(chatMessages)..where((t) => t.petId.equals(petId))).go();
    } else {
      await delete(chatMessages).go();
    }
  }

  Future<void> resetEmpathyLearning() async {
    await delete(behavioralEvents).go();
    await delete(companionInteractions).go();
    await delete(personalBaselines).go();
    await _seedDefaultBaselines();
  }

  Future<void> wipeAllUserData() async {
    await transaction(() async {
      await delete(todos).go();
      await delete(alarms).go();
      await delete(moodCheckins).go();
      await delete(behavioralEvents).go();
      await delete(companionInteractions).go();
      await delete(chatMessages).go();
      await delete(personalBaselines).go();
      await delete(dailyRoutineBlocks).go();
      await (delete(installedThemes)..where((t) => t.isBuiltin.equals(false)))
          .go();
      await (delete(installedPets)..where((t) => t.isBuiltin.equals(false)))
          .go();
      await (delete(installedPersonas)..where((t) => t.isBuiltin.equals(false)))
          .go();
      await delete(userProfiles).go();
      await _seedInitialData();
    });
  }

  Future<String> exportBackupJson() async {
    final profile = await getProfile();
    final routine = await getRoutineBlocks();
    final allTodos = await getAllTodos();
    final allAlarms = await select(alarms).get();
    final moods = await select(moodCheckins).get();
    final customThemes = await (select(installedThemes)
          ..where((t) => t.isBuiltin.equals(false)))
        .get();
    final customPets = await (select(installedPets)
          ..where((t) => t.isBuiltin.equals(false)))
        .get();
    final personas = await select(installedPersonas).get();

    final map = {
      'schemaVersion': 4,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': {
        'nickname': profile.nickname,
        'userPronoun': profile.userPronoun,
        'companionPronoun': profile.companionPronoun,
        'userGender': profile.userGender,
        'userAge': profile.userAge,
        'useCustomPronouns': profile.useCustomPronouns,
        'chronotype': profile.chronotype,
        'outputMode': profile.outputMode,
        'autoTextOnSilent': profile.autoTextOnSilent,
        'activeThemeId': profile.activeThemeId,
        'activePersonaId': profile.activePersonaId,
        'activePetId': profile.activePetId,
        'petCustomizationsJson': profile.petCustomizationsJson,
        'overlaySize': profile.overlaySize,
        'overlayOpacity': profile.overlayOpacity,
        'overlayEdgeSide': profile.overlayEdgeSide,
        'quietModeEnabled': profile.quietModeEnabled,
        'radioBgmId': profile.radioBgmId,
        'customBgmPath': profile.customBgmPath,
        'radioBgmVolume': profile.radioBgmVolume,
      },
      'routine': routine
          .map(
            (r) => {
              'dayType': r.dayType,
              'blockType': r.blockType,
              'label': r.label,
              'startMinute': r.startMinute,
              'endMinute': r.endMinute,
              'strictDnd': r.strictDnd,
              'isEnabled': r.isEnabled,
            },
          )
          .toList(),
      'todos': allTodos
          .map(
            (t) => {
              'title': t.title,
              'note': t.note,
              'dueDate': t.dueDate?.toIso8601String(),
              'priority': t.priority,
              'effortTag': t.effortTag,
              'isCompleted': t.isCompleted,
              'rescheduleCount': t.rescheduleCount,
              'completedAt': t.completedAt?.toIso8601String(),
            },
          )
          .toList(),
      'alarms': allAlarms
          .map(
            (a) => {
              'label': a.label,
              'hour': a.hour,
              'minute': a.minute,
              'repeatDaysJson': a.repeatDaysJson,
              'isEnabled': a.isEnabled,
              'ringtoneAsset': a.ringtoneAsset,
              'personaId': a.personaId,
              'readTodosAfter': a.readTodosAfter,
              'snoozeMinutes': a.snoozeMinutes,
              'volume': a.volume,
              'fadeInSeconds': a.fadeInSeconds,
            },
          )
          .toList(),
      'moods': moods
          .map(
            (m) => {
              'moodCode': m.moodCode,
              'note': m.note,
              'createdAt': m.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'customThemes': customThemes
          .map((t) => {'id': t.id, 'name': t.name, 'configJson': t.configJson})
          .toList(),
      'customPets': customPets
          .map((p) => {'id': p.id, 'name': p.name, 'configJson': p.configJson})
          .toList(),
      'personas': personas
          .map(
            (p) => {
              'id': p.id,
              'name': p.name,
              'roleType': p.roleType,
              'voiceGender': p.voiceGender,
              'isBuiltin': p.isBuiltin,
              'configJson': p.configJson,
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  Future<void> importBackupJson(String raw) async {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    await transaction(() async {
      final p = map['profile'] as Map<String, dynamic>?;
      if (p != null) {
        await updateProfile(
          UserProfilesCompanion(
            nickname: Value((p['nickname'] as String?) ?? 'Bạn'),
            userPronoun: Value((p['userPronoun'] as String?) ?? 'bạn'),
            companionPronoun:
                Value((p['companionPronoun'] as String?) ?? 'mình'),
            userGender:
                Value((p['userGender'] as String?) ?? 'unspecified'),
            userAge: Value((p['userAge'] as num?)?.toInt() ?? 22),
            useCustomPronouns:
                Value((p['useCustomPronouns'] as bool?) ?? false),
            chronotype: Value((p['chronotype'] as String?) ?? 'balanced'),
            outputMode: Value((p['outputMode'] as String?) ?? 'both'),
            autoTextOnSilent: Value((p['autoTextOnSilent'] as bool?) ?? true),
            activeThemeId:
                Value((p['activeThemeId'] as String?) ?? 'warm_cream'),
            activePersonaId:
                Value((p['activePersonaId'] as String?) ?? 'gentle_female'),
            activePetId:
                Value((p['activePetId'] as String?) ?? 'gentle_female'),
            petCustomizationsJson: Value(
              (p['petCustomizationsJson'] as String?) ?? '{}',
            ),
            overlaySize:
                Value((p['overlaySize'] as num?)?.toDouble() ?? 1.0),
            overlayOpacity:
                Value((p['overlayOpacity'] as num?)?.toDouble() ?? 0.92),
            overlayEdgeSide:
                Value((p['overlayEdgeSide'] as String?) ?? 'right'),
            quietModeEnabled:
                Value((p['quietModeEnabled'] as bool?) ?? false),
            radioBgmId: Value((p['radioBgmId'] as String?) ?? 'morning_piano'),
            customBgmPath: Value(p['customBgmPath'] as String?),
            radioBgmVolume:
                Value((p['radioBgmVolume'] as num?)?.toDouble() ?? 0.28),
            onboardingCompleted: const Value(true),
          ),
        );
      }

      final rList = map['routine'] as List<dynamic>?;
      if (rList != null && rList.isNotEmpty) {
        await delete(dailyRoutineBlocks).go();
        for (final item in rList.cast<Map<String, dynamic>>()) {
          await into(dailyRoutineBlocks).insert(
            DailyRoutineBlocksCompanion.insert(
              dayType: item['dayType'] as String,
              blockType: item['blockType'] as String,
              label: item['label'] as String,
              startMinute: (item['startMinute'] as num).toInt(),
              endMinute: (item['endMinute'] as num).toInt(),
              strictDnd: Value((item['strictDnd'] as bool?) ?? false),
              isEnabled: Value((item['isEnabled'] as bool?) ?? true),
            ),
          );
        }
      }

      final tList = map['todos'] as List<dynamic>?;
      if (tList != null) {
        await delete(todos).go();
        for (final item in tList.cast<Map<String, dynamic>>()) {
          await into(todos).insert(
            TodosCompanion.insert(
              title: item['title'] as String,
              note: Value(item['note'] as String?),
              dueDate: Value(
                item['dueDate'] != null
                    ? DateTime.tryParse(item['dueDate'] as String)
                    : null,
              ),
              priority: Value((item['priority'] as num?)?.toInt() ?? 2),
              effortTag: Value((item['effortTag'] as String?) ?? 'normal'),
              isCompleted: Value((item['isCompleted'] as bool?) ?? false),
              rescheduleCount:
                  Value((item['rescheduleCount'] as num?)?.toInt() ?? 0),
              completedAt: Value(
                item['completedAt'] != null
                    ? DateTime.tryParse(item['completedAt'] as String)
                    : null,
              ),
            ),
          );
        }
      }

      final ctList = map['customThemes'] as List<dynamic>?;
      if (ctList != null) {
        for (final item in ctList.cast<Map<String, dynamic>>()) {
          await into(installedThemes).insert(
            InstalledThemesCompanion.insert(
              id: item['id'] as String,
              name: item['name'] as String,
              isBuiltin: const Value(false),
              isCustom: const Value(true),
              configJson: item['configJson'] as String,
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      final perList = map['personas'] as List<dynamic>?;
      if (perList != null) {
        for (final item in perList.cast<Map<String, dynamic>>()) {
          await into(installedPersonas).insert(
            InstalledPersonasCompanion.insert(
              id: item['id'] as String,
              name: item['name'] as String,
              roleType: item['roleType'] as String,
              voiceGender: item['voiceGender'] as String,
              isBuiltin: Value((item['isBuiltin'] as bool?) ?? false),
              configJson: item['configJson'] as String,
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      final cpList = map['customPets'] as List<dynamic>?;
      if (cpList != null) {
        await (delete(installedPets)..where((t) => t.isBuiltin.equals(false)))
            .go();
        for (final item in cpList.cast<Map<String, dynamic>>()) {
          await into(installedPets).insert(
            InstalledPetsCompanion.insert(
              id: item['id'] as String,
              name: item['name'] as String,
              isBuiltin: const Value(false),
              isCustom: const Value(true),
              configJson: item['configJson'] as String,
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      final aList = map['alarms'] as List<dynamic>?;
      if (aList != null) {
        await delete(alarms).go();
        for (final item in aList.cast<Map<String, dynamic>>()) {
          await into(alarms).insert(
            AlarmsCompanion.insert(
              label: Value((item['label'] as String?) ?? 'Báo thức'),
              hour: (item['hour'] as num).toInt().clamp(0, 23),
              minute: (item['minute'] as num).toInt().clamp(0, 59),
              repeatDaysJson:
                  Value((item['repeatDaysJson'] as String?) ?? '[]'),
              isEnabled: Value((item['isEnabled'] as bool?) ?? true),
              ringtoneAsset: Value(
                (item['ringtoneAsset'] as String?) ??
                    'assets/audio/rings/morning_chime.wav',
              ),
              personaId: Value(item['personaId'] as String?),
              readTodosAfter: Value((item['readTodosAfter'] as bool?) ?? true),
              snoozeMinutes:
                  Value((item['snoozeMinutes'] as num?)?.toInt() ?? 5),
              volume: Value((item['volume'] as num?)?.toDouble() ?? 0.85),
              fadeInSeconds:
                  Value((item['fadeInSeconds'] as num?)?.toInt() ?? 8),
            ),
          );
        }
      }

      final mList = map['moods'] as List<dynamic>?;
      if (mList != null) {
        await delete(moodCheckins).go();
        for (final item in mList.cast<Map<String, dynamic>>()) {
          final parsedDate = item['createdAt'] != null
              ? DateTime.tryParse(item['createdAt'] as String)
              : null;
          await into(moodCheckins).insert(
            MoodCheckinsCompanion.insert(
              moodCode: (item['moodCode'] as String?) ?? 'calm',
              note: Value(item['note'] as String?),
              createdAt: parsedDate != null
                  ? Value(parsedDate)
                  : const Value.absent(),
            ),
          );
        }
      }
    });
  }
}
