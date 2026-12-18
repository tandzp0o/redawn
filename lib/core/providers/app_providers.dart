import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/adapters/alarm_engine_adapter.dart';
import 'package:redawn/core/adapters/companion_display_adapter.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/theme/builtin_themes.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/empathy_engine_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final alarmEngineProvider = Provider<AlarmEngineAdapter>((ref) {
  return AlarmEngineAdapter();
});

final audioAgentProvider = Provider<AudioAgentService>((ref) {
  final service = AudioAgentService();
  ref.onDispose(service.dispose);
  return service;
});

final companionDisplayProvider = Provider<HybridCompanionDisplayAdapter>((ref) {
  final adapter = HybridCompanionDisplayAdapter();
  ref.onDispose(adapter.dispose);
  return adapter;
});

final empathyEngineProvider = Provider<EmpathyEngineService>((ref) {
  return EmpathyEngineService(ref.watch(appDatabaseProvider));
});

final userProfileProvider = StreamProvider<UserProfile>((ref) {
  return ref.watch(appDatabaseProvider).watchProfile();
});

final routineBlocksProvider = StreamProvider<List<DailyRoutineBlock>>((ref) {
  return ref.watch(appDatabaseProvider).watchRoutineBlocks();
});

final todosProvider = StreamProvider<List<Todo>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllTodos();
});

final alarmsProvider = StreamProvider<List<Alarm>>((ref) {
  return ref.watch(appDatabaseProvider).watchAlarms();
});

final themesProvider = StreamProvider<List<InstalledTheme>>((ref) {
  return ref.watch(appDatabaseProvider).watchThemes();
});

final personasProvider = StreamProvider<List<InstalledPersona>>((ref) {
  return ref.watch(appDatabaseProvider).watchPersonas();
});

final petsProvider = StreamProvider<List<InstalledPet>>((ref) {
  return ref.watch(appDatabaseProvider).watchPets();
});

final recentInteractionsProvider =
    StreamProvider<List<CompanionInteraction>>((ref) {
  return ref.watch(appDatabaseProvider).watchRecentInteractions();
});

final activeThemeConfigProvider = Provider<RedawnThemeConfig>((ref) {
  final profile = ref.watch(userProfileProvider).asData?.value;
  final themes = ref.watch(themesProvider).asData?.value ?? const [];
  final activeId = profile?.activeThemeId ?? 'warm_cream';
  for (final t in themes) {
    if (t.id == activeId) {
      try {
        return RedawnThemeConfig.fromJsonString(t.configJson);
      } catch (_) {}
    }
  }
  return findBuiltinTheme(activeId);
});

final inAppBubbleProvider = StreamProvider<CompanionBubblePayload?>((ref) {
  return ref.watch(companionDisplayProvider).inAppBubbleStream;
});

class CompanionOrchestrator {
  CompanionOrchestrator(this._ref) {
    _actionSub =
        _ref.read(companionDisplayProvider).userActions.listen(_handleAction);
  }

  final Ref _ref;
  StreamSubscription<CompanionUserAction>? _actionSub;
  CompanionBubblePayload? _latestPayload;

  CompanionBubblePayload? get latestPayload => _latestPayload;

  Future<void> _handleAction(CompanionUserAction action) async {
    final db = _ref.read(appDatabaseProvider);
    final empathy = _ref.read(empathyEngineProvider);
    final display = _ref.read(companionDisplayProvider);

    switch (action.action) {
      case 'tap_pet':
        await triggerCompanion(
          triggerReason: 'tap_random',
          explanation: 'Bạn vừa chạm vào nhân vật đồng hành',
          expression: 'happy',
          bypassGuardrails: true,
          sendToOverlay: true,
        );
        break;
      case 'loved':
        await empathy.recordFeedback(action.interactionId, 'loved');
        await _ref
            .read(audioAgentProvider)
            .playCozySfx('assets/audio/sfx/task_done.wav');
        break;
      case 'dismissed':
        await empathy.recordFeedback(action.interactionId, 'dismissed');
        display.clearInAppBubble();
        break;
      case 'closed':
        display.clearInAppBubble();
        break;
      case 'micro_action':
        if (action.microActionType == 'reschedule_light') {
          await _rescheduleLightTasksToTomorrow(db);
          await triggerCompanion(
            triggerReason: 'tap_random',
            explanation: 'Đã dời tối đa 2 việc nhẹ sang ngày mai giúp bạn',
            expression: 'comforting',
            bypassGuardrails: true,
            customTextOverride:
                'Đã dời nhẹ 2 đầu việc sang ngày mai rồi, giờ nghỉ ngơi chút nhé.',
            sendToOverlay: true,
          );
        }
        break;
    }
  }

  Future<void> _rescheduleLightTasksToTomorrow(AppDatabase db) async {
    final all = await db.getAllTodos();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final candidates = all
        .where((t) => !t.isCompleted && t.priority <= 2)
        .take(2)
        .toList();
    for (final t in candidates) {
      await (db.update(db.todos)..where((row) => row.id.equals(t.id))).write(
        TodosCompanion(
          dueDate: Value(tomorrow),
          rescheduleCount: Value(t.rescheduleCount + 1),
        ),
      );
    }
  }

  Future<String> resolvePetImagePath({
    required InstalledPet? petRow,
    required String expression,
  }) async {
    if (petRow == null) {
      return 'assets/pets/gentle_female/idle.png';
    }
    try {
      final map = jsonDecode(petRow.configJson) as Map<String, dynamic>;
      final sprites = (map['sprites'] as Map<String, dynamic>?) ?? const {};
      final path = (sprites[expression] ??
              sprites['idle'] ??
              (sprites.values.isNotEmpty ? sprites.values.first : null))
          as String?;
      if (path != null && path.isNotEmpty) return path;
    } catch (_) {}
    return 'assets/pets/gentle_female/idle.png';
  }

  Future<CompanionBubblePayload> buildPayload({
    required String text,
    required String triggerReason,
    required String explanation,
    required String expression,
    int interactionId = 0,
    String? microActionLabel,
    String? microActionType,
    bool showBubble = true,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    final profile = await db.getProfile();
    final theme = _ref.read(activeThemeConfigProvider);
    final petRow = await (db.select(db.installedPets)
          ..where((t) => t.id.equals(profile.activePetId)))
        .getSingleOrNull();
    final petImagePath = await resolvePetImagePath(
      petRow: petRow,
      expression: expression,
    );

    return CompanionBubblePayload(
      interactionId: interactionId,
      personaId: profile.activePersonaId,
      petId: profile.activePetId,
      petImagePath: petImagePath,
      isCustomPetFile: petRow?.isCustom ?? false,
      text: text,
      triggerReason: triggerReason,
      explanation: explanation,
      bubbleBgHex: theme.bubbleBackground,
      bubbleBorderHex: theme.bubbleBorder,
      bubbleTextHex: theme.bubbleText,
      primaryHex: theme.primary,
      bubbleBorderWidth: theme.bubbleBorderWidth,
      bubbleFontFamily: theme.bubbleFontFamily,
      edgeSide: profile.overlayEdgeSide,
      overlaySize: profile.overlaySize,
      overlayOpacity: profile.overlayOpacity,
      microActionLabel: microActionLabel,
      microActionType: microActionType,
      showBubble: showBubble,
    );
  }

  Future<void> triggerCompanion({
    required String triggerReason,
    required String explanation,
    String expression = 'idle',
    int fatigueScore = 30,
    String? microActionLabel,
    String? microActionType,
    bool bypassGuardrails = false,
    bool sendToOverlay = true,
    String? customTextOverride,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    final empathy = _ref.read(empathyEngineProvider);
    final audio = _ref.read(audioAgentProvider);
    final display = _ref.read(companionDisplayProvider);

    final decision = await empathy.buildDecisionForTrigger(
      triggerReason: triggerReason,
      explanation: explanation,
      expression: expression,
      fatigueScore: fatigueScore,
      microActionLabel: microActionLabel,
      microActionType: microActionType,
      bypassGuardrails: bypassGuardrails,
    );
    if (decision == null) return;

    final profile = await db.getProfile();
    final effectiveMode = await audio.resolveOutputMode(
      configuredMode: profile.outputMode,
      autoTextOnSilent: profile.autoTextOnSilent,
    );

    final finalDecision = customTextOverride != null
        ? TriggerDecision(
            triggerReason: decision.triggerReason,
            text: customTextOverride,
            explanation: decision.explanation,
            expression: decision.expression,
            fatigueScore: decision.fatigueScore,
            microActionLabel: decision.microActionLabel,
            microActionType: decision.microActionType,
          )
        : decision;

    final interactionId = await empathy.recordInteraction(
      personaId: profile.activePersonaId,
      decision: finalDecision,
      deliveryMode: sendToOverlay && await display.isOverlayActive()
          ? 'overlay'
          : 'in_app',
    );

    final showBubble = effectiveMode != EffectiveOutputMode.soundOnly;
    final payload = await buildPayload(
      interactionId: interactionId,
      text: finalDecision.text,
      triggerReason: finalDecision.triggerReason,
      explanation: finalDecision.explanation,
      expression: finalDecision.expression,
      microActionLabel: finalDecision.microActionLabel,
      microActionType: finalDecision.microActionType,
      showBubble: showBubble,
    );

    _latestPayload = payload;
    await display.showMessage(payload, sendToOverlay: sendToOverlay);

    if (effectiveMode == EffectiveOutputMode.soundOnly ||
        effectiveMode == EffectiveOutputMode.both) {
      unawaited(audio.playCozySfx('assets/audio/sfx/bubble_pop.wav'));
      unawaited(
        audio.speakPersonaLine(
          text: finalDecision.text,
          personaId: profile.activePersonaId,
        ),
      );
    }
  }

  Future<void> syncIdleOverlay() async {
    final db = _ref.read(appDatabaseProvider);
    final profile = await db.getProfile();
    final display = _ref.read(companionDisplayProvider);
    if (!profile.overlayEnabled) {
      await display.stopOverlay();
      return;
    }
    if (!await display.hasOverlayPermission()) return;
    final payload = await buildPayload(
      text: '',
      triggerReason: 'idle',
      explanation: '',
      expression: 'idle',
      showBubble: false,
    );
    await display.startOverlay(payload);
  }

  Future<void> handleMoodCheckin(String moodCode) async {
    final db = _ref.read(appDatabaseProvider);
    final empathy = _ref.read(empathyEngineProvider);
    final profile = await db.getProfile();
    if (!profile.signalMoodEnabled) return;

    await db.into(db.moodCheckins).insert(
          MoodCheckinsCompanion.insert(moodCode: moodCode),
        );
    await empathy.logBehaviorEvent(
      'MOOD_CHECKIN',
      scoreDelta: moodCode == 'low_battery' || moodCode == 'overwhelmed'
          ? 35
          : -15,
      context: {'mood': moodCode},
    );

    switch (moodCode) {
      case 'low_battery':
        await triggerCompanion(
          triggerReason: 'manual_mood_low',
          explanation: 'Bạn vừa check-in trạng thái Cạn pin',
          expression: 'comforting',
          fatigueScore: 70,
          microActionLabel: 'Dời 2 việc nhẹ sang mai',
          microActionType: 'reschedule_light',
          bypassGuardrails: true,
        );
        break;
      case 'overwhelmed':
        await triggerCompanion(
          triggerReason: 'manual_mood_overwhelmed',
          explanation: 'Bạn vừa check-in trạng thái Hơi rối',
          expression: 'comforting',
          fatigueScore: 65,
          microActionLabel: 'Dời bớt việc sang mai',
          microActionType: 'reschedule_light',
          bypassGuardrails: true,
        );
        break;
      case 'energized':
        await triggerCompanion(
          triggerReason: 'manual_mood_energized',
          explanation: 'Bạn vừa check-in trạng thái Ổn áp',
          expression: 'cheering',
          fatigueScore: 10,
          bypassGuardrails: true,
        );
        break;
      default:
        await triggerCompanion(
          triggerReason: 'tap_random',
          explanation: 'Bạn vừa check-in trạng thái Bình thường',
          expression: 'idle',
          fatigueScore: 25,
          bypassGuardrails: true,
        );
    }
  }

  Future<void> onTodoAddedOrEdited() async {
    final db = _ref.read(appDatabaseProvider);
    final profile = await db.getProfile();
    if (!profile.signalLateNightEnabled) return;
    final blocks = await db.getRoutineBlocks();
    final now = DateTime.now();
    if (EmpathyEngineService.isLateNightOvertime(now, blocks)) {
      await _ref.read(empathyEngineProvider).logBehaviorEvent(
            'LATE_NIGHT_ACTIVE',
            scoreDelta: 20,
          );
      await triggerCompanion(
        triggerReason: 'late_night_overtime',
        explanation:
            'Phát hiện bạn mở app chỉnh sửa công việc sau giờ ngủ đã cài',
        expression: 'strict',
        fatigueScore: 68,
        microActionLabel: 'Dời việc nhẹ sang mai',
        microActionType: 'reschedule_light',
      );
    }
  }

  Future<void> onTodoCompleted(Todo todo) async {
    final db = _ref.read(appDatabaseProvider);
    final empathy = _ref.read(empathyEngineProvider);
    final audio = _ref.read(audioAgentProvider);
    final profile = await db.getProfile();

    await empathy.logBehaviorEvent(
      'TODO_COMPLETE',
      scoreDelta: -10,
      context: {'effort': todo.effortTag},
    );
    unawaited(audio.playCozySfx('assets/audio/sfx/task_done.wav'));

    if (!profile.signalTodoEnabled) return;
    final all = await db.getAllTodos();
    final remaining = all.where((t) => !t.isCompleted).length;
    final completed = all.where((t) => t.isCompleted).length;

    if (remaining == 0 && completed >= 2) {
      await triggerCompanion(
        triggerReason: 'all_daily_tasks_done',
        explanation: 'Bạn đã hoàn thành toàn bộ công việc hôm nay',
        expression: 'cheering',
        fatigueScore: 5,
        bypassGuardrails: true,
      );
    } else if (todo.effortTag == 'heavy') {
      await triggerCompanion(
        triggerReason: 'heavy_task_completed',
        explanation: 'Bạn vừa hoàn thành một đầu việc nặng',
        expression: 'happy',
        fatigueScore: 15,
        bypassGuardrails: true,
      );
    }
  }

  Future<void> onTodoRescheduled(Todo todo) async {
    final db = _ref.read(appDatabaseProvider);
    final empathy = _ref.read(empathyEngineProvider);
    final profile = await db.getProfile();

    await empathy.logBehaviorEvent(
      'TODO_RESCHEDULE',
      scoreDelta: 15,
      context: {'rescheduleCount': todo.rescheduleCount + 1},
    );

    if (!profile.signalTodoEnabled) return;
    final recentEvents = await (db.select(db.behavioralEvents)
          ..where((t) => t.eventType.equals('TODO_RESCHEDULE'))
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ])
          ..limit(5))
        .get();
    final in24h = recentEvents
        .where((e) => DateTime.now().difference(e.createdAt).inHours < 24)
        .length;
    if (in24h >= 3 || todo.rescheduleCount + 1 >= 3) {
      await triggerCompanion(
        triggerReason: 'task_reschedule_pileup',
        explanation: 'Bạn vừa dời lịch nhiều lần trong 24 giờ qua',
        expression: 'comforting',
        fatigueScore: 62,
        microActionLabel: 'Dời 2 việc nhẹ sang mai',
        microActionType: 'reschedule_light',
      );
    }
  }

  void dispose() {
    _actionSub?.cancel();
  }
}

final companionOrchestratorProvider = Provider<CompanionOrchestrator>((ref) {
  final orchestrator = CompanionOrchestrator(ref);
  ref.onDispose(orchestrator.dispose);
  return orchestrator;
});
