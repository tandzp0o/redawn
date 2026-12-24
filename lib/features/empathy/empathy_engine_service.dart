import 'dart:convert';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

class TriggerDecision {
  const TriggerDecision({
    required this.triggerReason,
    required this.text,
    required this.explanation,
    required this.expression,
    required this.fatigueScore,
    this.microActionLabel,
    this.microActionType,
  });

  final String triggerReason;
  final String text;
  final String explanation;
  final String expression; // 'idle' | 'comforting' | 'happy' | 'cheering' | 'strict'
  final int fatigueScore;
  final String? microActionLabel;
  final String? microActionType;
}

class EmpathyEngineService {
  EmpathyEngineService(this._db);

  final AppDatabase _db;
  final Random _rng = Random();
  final Map<String, List<int>> _recentLineIndices = {};

  static const double emaAlpha = 0.2;

  /// Pure EMA calculation for testing & updates.
  static double nextEma(double previous, double currentValue,
      {double alpha = emaAlpha}) {
    return (alpha * currentValue) + ((1.0 - alpha) * previous);
  }

  /// Checks whether [now] falls within any enabled routine block of [blockType].
  static DailyRoutineBlock? findActiveBlock(
    DateTime now,
    List<DailyRoutineBlock> blocks,
  ) {
    final isWeekend =
        now.weekday == DateTime.saturday || now.weekday == DateTime.sunday;
    final preferredDay = isWeekend ? 'weekend' : 'weekday';
    var dayBlocks =
        blocks.where((b) => b.dayType == preferredDay && b.isEnabled).toList();
    if (dayBlocks.isEmpty) {
      dayBlocks =
          blocks.where((b) => b.dayType == 'weekday' && b.isEnabled).toList();
    }

    final minuteOfDay = now.hour * 60 + now.minute;
    for (final b in dayBlocks) {
      if (b.startMinute <= b.endMinute) {
        if (minuteOfDay >= b.startMinute && minuteOfDay < b.endMinute) {
          return b;
        }
      } else {
        // Overnight block e.g. 23:00 -> 06:45
        if (minuteOfDay >= b.startMinute || minuteOfDay < b.endMinute) {
          return b;
        }
      }
    }
    return null;
  }

  static bool isInStrictDnd(DateTime now, List<DailyRoutineBlock> blocks) {
    final active = findActiveBlock(now, blocks);
    return active != null && active.strictDnd;
  }

  /// Checks if [now] is at least [thresholdMinutes] past the user's scheduled sleep start.
  static bool isLateNightOvertime(
    DateTime now,
    List<DailyRoutineBlock> blocks, {
    int thresholdMinutes = 45,
  }) {
    final isWeekend =
        now.weekday == DateTime.saturday || now.weekday == DateTime.sunday;
    final preferredDay = isWeekend ? 'weekend' : 'weekday';
    var sleepBlocks = blocks
        .where((b) =>
            b.dayType == preferredDay &&
            b.blockType == 'sleep' &&
            b.isEnabled)
        .toList();
    if (sleepBlocks.isEmpty) {
      sleepBlocks = blocks
          .where((b) =>
              b.dayType == 'weekday' && b.blockType == 'sleep' && b.isEnabled)
          .toList();
    }
    if (sleepBlocks.isEmpty) return false;
    final sleepStart = sleepBlocks.first.startMinute;
    final nowMin = now.hour * 60 + now.minute;

    // Handle midnight wrap (e.g., sleepStart = 23:00 = 1380, now = 00:15 = 15 -> diff = 75)
    final diff = (nowMin - sleepStart + 1440) % 1440;
    return diff >= thresholdMinutes && diff <= 240;
  }

  static bool canSendProactive({
    required UserProfile profile,
    required DateTime now,
    required List<DailyRoutineBlock> routineBlocks,
    required List<CompanionInteraction> recentInteractions,
    int maxPerDay = 2,
  }) {
    if (profile.quietModeEnabled) return false;
    if (isInStrictDnd(now, routineBlocks)) return false;

    final startOfDay = DateTime(now.year, now.month, now.day);
    final proactiveToday = recentInteractions.where((i) =>
        i.shownAt.isAfter(startOfDay) &&
        i.triggerReason != 'tap_random' &&
        !i.triggerReason.startsWith('manual_mood_'));
    if (proactiveToday.length >= maxPerDay) return false;

    // Minimum 3-hour spacing between proactive bubbles
    if (proactiveToday.isNotEmpty) {
      final latest = proactiveToday.first.shownAt;
      if (now.difference(latest).inMinutes < 180) return false;
    }

    // 48h cooldown if the last 2 proactive interactions were dismissed
    final lastTwoProactive = recentInteractions
        .where((i) =>
            i.triggerReason != 'tap_random' &&
            !i.triggerReason.startsWith('manual_mood_'))
        .take(2)
        .toList();
    if (lastTwoProactive.length == 2 &&
        lastTwoProactive.every((i) => i.feedback == 'dismissed')) {
      if (now.difference(lastTwoProactive.first.shownAt).inHours < 48) {
        return false;
      }
    }

    return true;
  }

  Future<void> updateBaseline(String metricKey, double newValue) async {
    final existing = await (_db.select(_db.personalBaselines)
          ..where((t) => t.metricKey.equals(metricKey)))
        .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.personalBaselines).insert(
            PersonalBaselinesCompanion.insert(
              metricKey: metricKey,
              emaValue: newValue,
              sampleCount: const Value(1),
            ),
          );
    } else {
      final updated = nextEma(existing.emaValue, newValue);
      await (_db.update(_db.personalBaselines)
            ..where((t) => t.metricKey.equals(metricKey)))
          .write(
        PersonalBaselinesCompanion(
          emaValue: Value(updated),
          sampleCount: Value(existing.sampleCount + 1),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> logBehaviorEvent(
    String eventType, {
    int scoreDelta = 0,
    Map<String, dynamic>? context,
  }) async {
    await _db.into(_db.behavioralEvents).insert(
          BehavioralEventsCompanion.insert(
            eventType: eventType,
            scoreDelta: Value(scoreDelta),
            contextJson: Value(context != null ? jsonEncode(context) : null),
          ),
        );
  }

  Future<TriggerDecision?> buildDecisionForTrigger({
    required String triggerReason,
    required String explanation,
    String expression = 'idle',
    int fatigueScore = 30,
    String? microActionLabel,
    String? microActionType,
    bool bypassGuardrails = false,
  }) async {
    final profile = await _db.getProfile();
    final blocks = await _db.getRoutineBlocks();
    final recent = await (_db.select(_db.companionInteractions)
          ..orderBy([
            (t) => OrderingTerm(expression: t.shownAt, mode: OrderingMode.desc),
          ])
          ..limit(20))
        .get();
    final now = DateTime.now();

    if (!bypassGuardrails &&
        !canSendProactive(
          profile: profile,
          now: now,
          routineBlocks: blocks,
          recentInteractions: recent,
        )) {
      return null;
    }

    final todos = await _db.getAllTodos();
    final pendingCount = todos.where((t) => !t.isCompleted).length;
    final completedCount = todos.where((t) => t.isCompleted).length;

    final persona = await (_db.select(_db.installedPersonas)
          ..where((t) => t.id.equals(profile.activePersonaId)))
        .getSingleOrNull();

    final addressing = profile.useCustomPronouns
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
          )
        : resolvePersonaAddressing(
            personaId: profile.activePersonaId,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );

    final rawText = _pickScriptLine(
      personaConfigJson: persona?.configJson,
      isBuiltinPersona: persona?.isBuiltin ?? true,
      fallbackPersonaId: profile.activePersonaId,
      triggerReason: triggerReason,
    );

    final formatted = interpolateTokens(
      rawText,
      nickname: profile.nickname,
      userPronoun: addressing.userPronoun,
      companionPronoun: addressing.companionPronoun,
      greetingCall: addressing.greetingCall,
      pendingCount: pendingCount,
      completedCount: completedCount,
    );

    return TriggerDecision(
      triggerReason: triggerReason,
      text: formatted,
      explanation: explanation,
      expression: expression,
      fatigueScore: fatigueScore,
      microActionLabel: microActionLabel,
      microActionType: microActionType,
    );
  }

  Future<int> recordInteraction({
    required String personaId,
    required TriggerDecision decision,
    required String deliveryMode,
  }) async {
    final now = DateTime.now();
    return _db.into(_db.companionInteractions).insert(
          CompanionInteractionsCompanion.insert(
            personaId: personaId,
            triggerReason: decision.triggerReason,
            messageKey: decision.triggerReason,
            deliveryMode: deliveryMode,
            hourBucket: now.hour,
            fatigueScore: Value(decision.fatigueScore),
            explanation: Value(decision.explanation),
          ),
        );
  }

  Future<void> recordFeedback(int interactionId, String feedback) async {
    if (interactionId <= 0) return;
    await (_db.update(_db.companionInteractions)
          ..where((t) => t.id.equals(interactionId)))
        .write(CompanionInteractionsCompanion(feedback: Value(feedback)));
  }

  String _pickScriptLine({
    required String? personaConfigJson,
    bool isBuiltinPersona = true,
    required String fallbackPersonaId,
    required String triggerReason,
  }) {
    List<String>? dbLines;
    if (personaConfigJson != null) {
      try {
        final parsed = jsonDecode(personaConfigJson) as Map<String, dynamic>;
        final scriptsMap = parsed['scripts'] as Map<String, dynamic>?;
        final list = scriptsMap?[triggerReason] as List<dynamic>?;
        if (list != null && list.isNotEmpty) {
          dbLines = list.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }

    final seed = builtinPersonas.firstWhere(
      (p) => p.id == fallbackPersonaId,
      orElse: () => builtinPersonas.first,
    );
    final seedLines = seed.scripts[triggerReason];

    List<String> pool;
    if (isBuiltinPersona &&
        seedLines != null &&
        seedLines.length >= (dbLines?.length ?? 0)) {
      pool = seedLines;
    } else if (dbLines != null && dbLines.isNotEmpty) {
      pool = dbLines;
    } else {
      pool = seedLines ?? seed.scripts['tap_random']!;
    }

    return _pickWithAntiRepeat('$fallbackPersonaId::$triggerReason', pool);
  }

  String _pickWithAntiRepeat(String bucketKey, List<String> pool) {
    if (pool.isEmpty) return '';
    if (pool.length == 1) return pool.first;

    final history = _recentLineIndices.putIfAbsent(bucketKey, () => <int>[]);
    final maxRemember = min(3, pool.length - 1);
    final candidates = <int>[];
    for (var i = 0; i < pool.length; i++) {
      if (!history.contains(i)) candidates.add(i);
    }
    final chosenIdx = candidates.isNotEmpty
        ? candidates[_rng.nextInt(candidates.length)]
        : _rng.nextInt(pool.length);

    history.add(chosenIdx);
    while (history.length > maxRemember) {
      history.removeAt(0);
    }
    return pool[chosenIdx];
  }

  /// Builds pre-interpolated offline fallback lines for the Overlay isolate
  /// so tapping the Pet still responds in-character if the main app pauses.
  Future<List<String>> buildPersonalizedFallbackLines({
    required UserProfile profile,
    required int pendingCount,
    required int completedCount,
  }) async {
    final persona = await (_db.select(_db.installedPersonas)
          ..where((t) => t.id.equals(profile.activePersonaId)))
        .getSingleOrNull();

    final addressing = profile.useCustomPronouns
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
          )
        : resolvePersonaAddressing(
            personaId: profile.activePersonaId,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );

    Map<String, dynamic>? scriptsMap;
    if (persona != null) {
      try {
        final parsed = jsonDecode(persona.configJson) as Map<String, dynamic>;
        scriptsMap = parsed['scripts'] as Map<String, dynamic>?;
      } catch (_) {}
    }

    final seed = builtinPersonas.firstWhere(
      (p) => p.id == profile.activePersonaId,
      orElse: () => builtinPersonas.first,
    );

    final rawLines = <String>[];
    for (final key in const [
      'tap_random',
      'morning_greeting',
      'afternoon_slump_boost',
    ]) {
      final list = (scriptsMap?[key] as List<dynamic>?)?.cast<String>() ??
          seed.scripts[key] ??
          const <String>[];
      rawLines.addAll(list);
    }

    return rawLines
        .take(6)
        .map(
          (line) => interpolateTokens(
            line,
            nickname: profile.nickname,
            userPronoun: addressing.userPronoun,
            companionPronoun: addressing.companionPronoun,
            greetingCall: addressing.greetingCall,
            pendingCount: pendingCount,
            completedCount: completedCount,
          ),
        )
        .toList();
  }

  /// Resolves a single formatted script line for an explicit trigger & persona.
  Future<String> formatLineForTrigger({
    required UserProfile profile,
    required String triggerReason,
    String? personaIdOverride,
    int pendingCount = 0,
    int completedCount = 0,
  }) async {
    final pid = personaIdOverride ?? profile.activePersonaId;
    final persona = await (_db.select(_db.installedPersonas)
          ..where((t) => t.id.equals(pid)))
        .getSingleOrNull();
    final addressing = profile.useCustomPronouns &&
            pid == profile.activePersonaId
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
          )
        : resolvePersonaAddressing(
            personaId: pid,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );
    final raw = _pickScriptLine(
      personaConfigJson: persona?.configJson,
      isBuiltinPersona: persona?.isBuiltin ?? true,
      fallbackPersonaId: pid,
      triggerReason: triggerReason,
    );
    return interpolateTokens(
      raw,
      nickname: profile.nickname,
      userPronoun: addressing.userPronoun,
      companionPronoun: addressing.companionPronoun,
      greetingCall: addressing.greetingCall,
      pendingCount: pendingCount,
      completedCount: completedCount,
    );
  }

  static String interpolateTokens(
    String template, {
    required String nickname,
    required String userPronoun,
    required String companionPronoun,
    String greetingCall = '',
    required int pendingCount,
    required int completedCount,
  }) {
    final effectiveGreeting =
        greetingCall.trim().isNotEmpty ? greetingCall : nickname;
    final result = template
        .replaceAll('{greeting_call}', effectiveGreeting)
        .replaceAll('{nickname}', nickname)
        .replaceAll('{user_pronoun}', userPronoun)
        .replaceAll('{companion_pronoun}', companionPronoun)
        .replaceAll('{pending_count}', '$pendingCount')
        .replaceAll('{completed_count}', '$completedCount');
    if (result.isEmpty) return result;
    return result[0].toUpperCase() + result.substring(1);
  }
}
