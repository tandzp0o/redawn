import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/adapters/alarm_engine_adapter.dart';
import 'package:redawn/core/adapters/companion_display_adapter.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/services/app_update_service.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/notification_service.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/core/theme/builtin_themes.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/chat/chat_engine_service.dart';
import 'package:redawn/features/empathy/empathy_engine_service.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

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

final offlineAiVoiceProvider = Provider<OfflineAiVoiceService>((ref) {
  return ref.watch(audioAgentProvider).offlineAiVoice;
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  final service = AppUpdateService();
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

final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, petId) {
  return ref.watch(appDatabaseProvider).watchChatMessages(petId: petId);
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

final petCustomizationsProvider = Provider<Map<String, PetCustomization>>((ref) {
  final profile = ref.watch(userProfileProvider).asData?.value;
  return PetCustomization.decodeMap(profile?.petCustomizationsJson ?? '{}');
});

final activePetCustomizationProvider = Provider<PetCustomization>((ref) {
  final profile = ref.watch(userProfileProvider).asData?.value;
  final petId = profile?.activePetId ?? 'gentle_female';
  final map = ref.watch(petCustomizationsProvider);
  return map[petId] ??
      PetCustomization(
        petId: petId,
        voiceId: defaultVoiceIdForPersona(
          profile?.activePersonaId ?? 'gentle_female',
        ),
        personaId: profile?.activePersonaId ?? 'gentle_female',
        animationStyle: defaultAnimationStyleForPet(petId),
        strictVoiceLock: true,
      );
});

final activeVoiceProfileProvider = Provider<VoiceProfile>((ref) {
  final profile = ref.watch(userProfileProvider).asData?.value;
  final map = ref.watch(petCustomizationsProvider);
  return resolveEffectiveVoice(
    petId: profile?.activePetId ?? 'gentle_female',
    personaId: profile?.activePersonaId ?? 'gentle_female',
    customizations: map,
  );
});

final inAppBubbleProvider = StreamProvider<CompanionBubblePayload?>((ref) {
  return ref.watch(companionDisplayProvider).inAppBubbleStream;
});

class CompanionOrchestrator {
  CompanionOrchestrator(this._ref) {
    _actionSub =
        _ref.read(companionDisplayProvider).userActions.listen(_handleAction);
    final audio = _ref.read(audioAgentProvider);
    _speakingSub = audio.lipSyncStream.listen((snap) {
      unawaited(
        _ref.read(companionDisplayProvider).broadcastSpeakingState(
              snap.isSpeaking,
              envelope: snap.envelope,
              frameMs: snap.frameMs,
              startedAtMs: snap.startedAtEpochMs,
            ),
      );
    });
  }

  final Ref _ref;
  StreamSubscription<CompanionUserAction>? _actionSub;
  StreamSubscription<LipSyncSnapshot>? _speakingSub;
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
      case 'complete_todo':
        if (action.todoId != null) {
          final todoRow = await (db.select(db.todos)
                ..where((r) => r.id.equals(action.todoId!)))
              .getSingleOrNull();
          if (todoRow != null && !todoRow.isCompleted) {
            await (db.update(db.todos)
                  ..where((r) => r.id.equals(todoRow.id)))
                .write(
              TodosCompanion(
                isCompleted: const Value(true),
                completedAt: Value(DateTime.now()),
              ),
            );
            await onTodoCompleted(todoRow);
          }
          await syncIdleOverlay();
        }
        break;
      case 'mood_checkin':
        if (action.moodCode != null) {
          await handleMoodCheckin(action.moodCode!);
        }
        break;
      case 'speak_brief':
        final profile = await db.getProfile();
        final allTodos = await db.getAllTodos();
        final pending = allTodos.where((t) => !t.isCompleted).toList();
        final addr = profile.useCustomPronouns
            ? PersonaAddressing(
                userPronoun: profile.userPronoun,
                companionPronoun: profile.companionPronoun,
                greetingCall: profile.nickname,
                shortTag: '',
              )
            : resolvePersonaAddressing(
                personaId: profile.activePersonaId,
                userGender: profile.userGender,
                userAge: profile.userAge,
                nickname: profile.nickname,
              );
        final speech = AudioAgentService.buildTodayTodoSpeech(
          pending,
          userPronoun: addr.userPronoun,
        );
        await triggerCompanion(
          triggerReason: 'tap_random',
          explanation: 'Đọc nhanh lịch việc hôm nay từ Pet Overlay',
          expression: 'happy',
          bypassGuardrails: true,
          customTextOverride: speech,
          sendToOverlay: true,
        );
        break;
      case 'replay_audio':
        final profile = await db.getProfile();
        final text = action.replayText?.trim() ?? _latestPayload?.text.trim() ?? '';
        if (text.isNotEmpty) {
          final resolved = _resolveVoiceBinding(profile);
          final variant = VoiceClipRegistry.preferredVariantFor(
            studioPersonaId: resolved.voice.studioPersonaId,
            userGender: profile.userGender,
          );
          await _ref.read(audioAgentProvider).speakWithVoice(
                text: text,
                voice: resolved.voice,
                personaId: profile.activePersonaId,
                triggerReason: _latestPayload?.triggerReason ?? 'tap_random',
                preferredVariant: variant,
                strictVoiceLock: resolved.strictLock,
              );
        }
        break;
      case 'stop_audio':
        await _ref.read(audioAgentProvider).stopVoicePreview();
        break;
      case 'toggle_sound':
        final enableSound = action.soundEnabled ?? true;
        await db.updateProfile(
          UserProfilesCompanion(
            outputMode: Value(enableSound ? 'both' : 'text_only'),
          ),
        );
        await syncIdleOverlay();
        break;
      case 'open_app':
        await display.bringMainAppToFront();
        break;
      case 'hide_overlay':
        await db.updateProfile(
          const UserProfilesCompanion(overlayEnabled: Value(false)),
        );
        await display.stopOverlay();
        break;
      case 'micro_action':
        if (action.microActionType == 'reschedule_light') {
          final movedCount = await _rescheduleLightTasksToTomorrow(db);
          final profile = await db.getProfile();
          final addr = profile.useCustomPronouns
              ? PersonaAddressing(
                  userPronoun: profile.userPronoun,
                  companionPronoun: profile.companionPronoun,
                  greetingCall: profile.nickname,
                  shortTag: '',
                )
              : resolvePersonaAddressing(
                  personaId: profile.activePersonaId,
                  userGender: profile.userGender,
                  userAge: profile.userAge,
                  nickname: profile.nickname,
                );
          final confirmText = movedCount > 0
              ? 'Đã dời $movedCount việc nhẹ sang ngày mai cho ${addr.userPronoun} rồi. Giờ nghỉ một chút nhé.'
              : 'Hiện không có việc nhẹ nào để dời. ${addr.userPronoun} cứ nghỉ tay một chút đã nhé.';
          await triggerCompanion(
            triggerReason: 'tap_random',
            explanation: movedCount > 0
                ? 'Đã dời $movedCount việc nhẹ sang ngày mai giúp bạn'
                : 'Không còn việc nhẹ để dời sang ngày mai',
            expression: 'comforting',
            bypassGuardrails: true,
            customTextOverride: confirmText,
            sendToOverlay: true,
          );
          await syncIdleOverlay();
        }
        break;
    }
  }

  Future<int> rescheduleLightTasks() async {
    final db = _ref.read(appDatabaseProvider);
    final moved = await _rescheduleLightTasksToTomorrow(db);
    await syncIdleOverlay();
    return moved;
  }

  Future<void> saveRadioBgmSettings({
    String? bgmId,
    String? customBgmPath,
    bool clearCustomBgm = false,
    double? volume,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    await db.updateProfile(
      UserProfilesCompanion(
        radioBgmId: bgmId != null ? Value(bgmId) : const Value.absent(),
        customBgmPath: clearCustomBgm
            ? const Value(null)
            : (customBgmPath != null
                ? Value(customBgmPath)
                : const Value.absent()),
        radioBgmVolume: volume != null
            ? Value(volume.clamp(0.0, 0.7))
            : const Value.absent(),
      ),
    );
  }

  Future<void> clearChatForActivePet() async {
    final db = _ref.read(appDatabaseProvider);
    final profile = await db.getProfile();
    await db.clearChatHistory(petId: profile.activePetId);
  }

  Future<ChatReply?> sendHeartToHeartMessage(String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return null;

    final db = _ref.read(appDatabaseProvider);
    final audio = _ref.read(audioAgentProvider);
    final profile = await db.getProfile();
    final petId = profile.activePetId;
    final personaId = profile.activePersonaId;

    await db.insertChatMessage(
      ChatMessagesCompanion.insert(
        petId: petId,
        personaId: personaId,
        sender: 'user',
        content: trimmed,
      ),
    );

    final history = await db.watchChatMessages(petId: petId).first;
    final recentCompanionTexts = history
        .where((m) => m.sender == 'companion')
        .map((m) => m.content)
        .toList()
        .reversed
        .toList();
    final previousIntent = history
        .where((m) => m.sender == 'companion' && m.moodTag.isNotEmpty)
        .lastOrNull
        ?.moodTag;

    final allTodos = await db.getAllTodos();
    final pendingCount = allTodos.where((t) => !t.isCompleted).length;

    await LocalChatEngineService.ensureCatalogLoaded();
    final binding = _resolveVoiceBinding(profile);
    final preferredVariant = VoiceClipRegistry.preferredVariantFor(
      studioPersonaId: binding.voice.studioPersonaId,
      userGender: profile.userGender,
    );

    final addr = profile.useCustomPronouns
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
          )
        : resolvePersonaAddressing(
            personaId: personaId,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );

    final reply = LocalChatEngineService.generateReply(
      userText: trimmed,
      personaId: personaId,
      addr: addr,
      pendingCount: pendingCount,
      recentCompanionReplies: recentCompanionTexts,
      studioPersonaId: binding.voice.studioPersonaId,
      preferredVariant: preferredVariant,
      useCustomPronouns: profile.useCustomPronouns,
      previousIntent: previousIntent,
    );

    await db.insertChatMessage(
      ChatMessagesCompanion.insert(
        petId: petId,
        personaId: personaId,
        sender: 'companion',
        content: reply.text,
        moodTag: Value(reply.moodTag),
        suggestedActionType: Value(reply.suggestedActionType),
        suggestedActionLabel: Value(reply.suggestedActionLabel),
      ),
    );

    // Speak reply using strictly locked active voice with 100% EXACT text == audio!
    final effectiveMode = await audio.resolveOutputMode(
      configuredMode: profile.outputMode,
      autoTextOnSilent: profile.autoTextOnSilent,
    );
    if (effectiveMode == EffectiveOutputMode.soundOnly ||
        effectiveMode == EffectiveOutputMode.both) {
      if (reply.audioAssetPath != null &&
          binding.voice.studioPersonaId != null) {
        final catCue = VoiceClipRegistry.catSfxCueForVoice(
          voice: binding.voice,
          text: reply.text,
        );
        if (catCue != null) {
          unawaited(audio.playCozySfx(catCue));
        }
        unawaited(audio.playAssetFile(reply.audioAssetPath!));
      } else {
        unawaited(
          audio.speakWithVoice(
            text: reply.text,
            voice: binding.voice,
            personaId: personaId,
            triggerReason: reply.triggerReason,
            preferredVariant: preferredVariant,
            strictVoiceLock: binding.strictLock,
          ),
        );
      }
    }

    return reply;
  }

  Future<int> _rescheduleLightTasksToTomorrow(AppDatabase db) async {
    final all = await db.getAllTodos();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final nonHeavy =
        all.where((t) => !t.isCompleted && t.effortTag != 'heavy').toList();
    // Prefer light tasks first, then normal tasks.
    nonHeavy.sort((a, b) {
      final aRank = a.effortTag == 'light' ? 0 : 1;
      final bRank = b.effortTag == 'light' ? 0 : 1;
      if (aRank != bRank) return aRank.compareTo(bRank);
      return a.priority.compareTo(b.priority);
    });
    final candidates = nonHeavy.take(2).toList();
    for (final t in candidates) {
      await (db.update(db.todos)..where((row) => row.id.equals(t.id))).write(
        TodosCompanion(
          dueDate: Value(tomorrow),
          rescheduleCount: Value(t.rescheduleCount + 1),
        ),
      );
    }
    return candidates.length;
  }

  ({VoiceProfile voice, PetCustomization custom, bool strictLock})
      _resolveVoiceBinding(UserProfile profile, {String? petIdOverride}) {
    final petId = petIdOverride ?? profile.activePetId;
    final map = PetCustomization.decodeMap(profile.petCustomizationsJson);
    final custom = map[petId] ??
        PetCustomization(
          petId: petId,
          voiceId: defaultVoiceIdForPersona(profile.activePersonaId),
          personaId: profile.activePersonaId,
          animationStyle: defaultAnimationStyleForPet(petId),
          strictVoiceLock: true,
        );
    final voice = resolveEffectiveVoice(
      petId: petId,
      personaId: custom.personaId ?? profile.activePersonaId,
      customizations: map,
    );
    return (
      voice: voice,
      custom: custom,
      strictLock: custom.strictVoiceLock,
    );
  }

  Future<void> savePetCustomization(
    PetCustomization next, {
    bool setActive = false,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    final profile = await db.getProfile();
    final map = Map<String, PetCustomization>.from(
      PetCustomization.decodeMap(profile.petCustomizationsJson),
    );
    map[next.petId] = next;
    await db.updateProfile(
      UserProfilesCompanion(
        petCustomizationsJson: Value(PetCustomization.encodeMap(map)),
        activePetId: setActive ? Value(next.petId) : const Value.absent(),
        activePersonaId: (setActive && next.personaId != null)
            ? Value(next.personaId!)
            : const Value.absent(),
      ),
    );
    await syncIdleOverlay();
  }

  static Map<String, String> resolvePetSpritesSync(InstalledPet? petRow) {
    if (petRow == null) {
      return builtinPets.first.sprites;
    }
    final merged = <String, String>{};
    if (petRow.isBuiltin) {
      for (final bp in builtinPets) {
        if (bp.id == petRow.id) {
          merged.addAll(bp.sprites);
          break;
        }
      }
    }
    try {
      final map = jsonDecode(petRow.configJson) as Map<String, dynamic>;
      final raw = (map['sprites'] as Map<String, dynamic>?) ?? const {};
      raw.forEach((k, v) {
        if (v != null && v.toString().isNotEmpty) {
          merged.putIfAbsent(k, () => v.toString());
        }
      });
    } catch (_) {}
    if (merged.isEmpty) {
      return builtinPets.first.sprites;
    }
    return merged;
  }

  static String resolvePetImagePathSync({
    required InstalledPet? petRow,
    required String expression,
  }) {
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

  Future<String> resolvePetImagePath({
    required InstalledPet? petRow,
    required String expression,
  }) async {
    return resolvePetImagePathSync(petRow: petRow, expression: expression);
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
    String? audioAssetPath,
    String? sfxCuePath,
    bool playAudioInOverlay = false,
    UserProfile? profileOverride,
    InstalledPet? petRowOverride,
    InstalledPersona? personaRowOverride,
    List<Todo>? allTodosOverride,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    final empathy = _ref.read(empathyEngineProvider);
    final profile = profileOverride ?? await db.getProfile();
    final theme = _ref.read(activeThemeConfigProvider);
    final petRow = petRowOverride ??
        await (db.select(db.installedPets)
              ..where((t) => t.id.equals(profile.activePetId)))
            .getSingleOrNull();
    final personaRow = personaRowOverride ??
        await (db.select(db.installedPersonas)
              ..where((t) => t.id.equals(profile.activePersonaId)))
            .getSingleOrNull();
    final sprites = resolvePetSpritesSync(petRow);
    final petImagePath = resolvePetImagePathSync(
      petRow: petRow,
      expression: expression,
    );
    final isCustom = petRow?.isCustom ?? false;
    final lowerImg = petImagePath.toLowerCase();
    final mediaType = isCustom
        ? ((lowerImg.endsWith('.gif') || lowerImg.endsWith('.webp'))
            ? 'gif'
            : 'static')
        : 'sprite';
    final binding = _resolveVoiceBinding(profile);
    final voice = binding.voice;
    final preferredVariant = VoiceClipRegistry.preferredVariantFor(
      studioPersonaId: voice.studioPersonaId,
      userGender: profile.userGender,
    );
    final animStyle =
        binding.custom.animationStyle ?? defaultAnimationStyleForPet(profile.activePetId);

    final allTodos = allTodosOverride ?? await db.getAllTodos();
    final pendingTodos = allTodos.where((t) => !t.isCompleted).toList();
    final completedCount = allTodos.where((t) => t.isCompleted).length;

    final seedPersona = builtinPersonas.firstWhere(
      (p) => p.id == profile.activePersonaId,
      orElse: () => builtinPersonas.first,
    );

    final fallbackLines = await empathy.buildPersonalizedFallbackLines(
      profile: profile,
      pendingCount: pendingTodos.length,
      completedCount: completedCount,
    );
    final focusDoneLine = await empathy.formatLineForTrigger(
      profile: profile,
      triggerReason: 'focus_done',
      pendingCount: pendingTodos.length,
      completedCount: completedCount,
    );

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

    final petTitle = binding.custom.customDisplayName?.trim().isNotEmpty == true
        ? binding.custom.customDisplayName!.trim()
        : (petRow?.name ?? seedPersona.name);

    return CompanionBubblePayload(
      interactionId: interactionId,
      personaId: profile.activePersonaId,
      petId: profile.activePetId,
      petImagePath: petImagePath,
      isCustomPetFile: isCustom,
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
      personaName: personaRow?.name ?? seedPersona.name,
      petName: petTitle,
      soundEnabled: profile.outputMode != 'text_only',
      speechRate: voice.speechRate,
      speechPitch: voice.speechPitch,
      voiceGender: voice.gender,
      voiceId: voice.id,
      voiceName: voice.shortName,
      strictVoiceLock: binding.strictLock,
      studioPersonaId: voice.studioPersonaId,
      preferredVariant: preferredVariant,
      audioAssetPath: audioAssetPath,
      sfxCuePath: sfxCuePath,
      playAudioInOverlay: playAudioInOverlay,
      animationStyle: animStyle,
      talkSmallImagePath: isCustom ? null : sprites['talk_small'],
      talkMidImagePath: isCustom ? null : sprites['talk_mid'],
      talkImagePath: isCustom ? null : sprites['talk'],
      blinkImagePath: isCustom ? null : sprites['blink'],
      waveImagePath: isCustom ? null : sprites['wave'],
      winkImagePath: isCustom ? null : sprites['wink'],
      lipSyncEnvelope: _ref.read(audioAgentProvider).lipSync.envelope,
      lipSyncFrameMs: _ref.read(audioAgentProvider).lipSync.frameMs,
      lipSyncStartedAtMs: _ref.read(audioAgentProvider).lipSync.startedAtEpochMs,
      petMediaType: mediaType,
      isSpeaking: _ref.read(audioAgentProvider).isSpeaking,
      topTodos: pendingTodos
          .take(4)
          .map(
            (t) => OverlayTodoItem(
              id: t.id,
              title: t.title,
              effortTag: t.effortTag,
              isCompleted: t.isCompleted,
            ),
          )
          .toList(),
      fallbackLines: fallbackLines,
      focusDoneLine: focusDoneLine,
      overlayNotificationTitle: '$petTitle · ${voice.shortName}',
      overlayNotificationContent:
          'Chạm Pet để mở menu (${addressing.greetingCall} · còn ${pendingTodos.length} việc)',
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

    final overlayActive = sendToOverlay && await display.isOverlayActive();
    final binding = _resolveVoiceBinding(profile);
    final preferredVariant = VoiceClipRegistry.preferredVariantFor(
      studioPersonaId: binding.voice.studioPersonaId,
      userGender: profile.userGender,
    );
    final wantSound = effectiveMode == EffectiveOutputMode.soundOnly ||
        effectiveMode == EffectiveOutputMode.both;

    await audio.clipRegistry.ensureLoaded();
    final resolvedStudioAsset = wantSound
        ? audio.clipRegistry.findClipForVoice(
            binding.voice,
            text: finalDecision.text,
            triggerReason: finalDecision.triggerReason,
            preferredVariant: preferredVariant,
            allowTriggerFallback: binding.strictLock,
          )
        : null;
    final resolvedSfx = wantSound
        ? VoiceClipRegistry.catSfxCueForVoice(
            voice: binding.voice,
            text: finalDecision.text,
          )
        : null;
    // When overlay is active and we have a bundled Studio/sample `.m4a`, let
    // the Overlay Isolate play it directly (reliable even when main app is
    // backgrounded/paused, zero echo, instant 60fps lip-sync!).
    final playInOverlay =
        overlayActive && wantSound && resolvedStudioAsset != null;

    final interactionId = await empathy.recordInteraction(
      personaId: profile.activePersonaId,
      decision: finalDecision,
      deliveryMode: overlayActive ? 'overlay' : 'in_app',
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
      audioAssetPath: resolvedStudioAsset,
      sfxCuePath: resolvedSfx,
      playAudioInOverlay: playInOverlay,
      profileOverride: profile,
    );

    _latestPayload = payload;
    await display.showMessage(payload, sendToOverlay: sendToOverlay);

    if (wantSound && !playInOverlay) {
      unawaited(audio.playCozySfx('assets/audio/sfx/bubble_pop.wav'));
      unawaited(
        audio.speakWithVoice(
          text: finalDecision.text,
          voice: binding.voice,
          personaId: profile.activePersonaId,
          triggerReason: finalDecision.triggerReason,
          preferredVariant: preferredVariant,
          strictVoiceLock: binding.strictLock,
        ),
      );
    }
  }

  Future<void> syncIdleOverlay({bool preserveCurrentUi = true}) async {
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
      profileOverride: profile,
    );
    await display.startOverlay(
      payload,
      preserveCurrentUi: preserveCurrentUi,
    );
  }

  Future<void> rescheduleAllEnabledAlarms() async {
    final db = _ref.read(appDatabaseProvider);
    final engine = _ref.read(alarmEngineProvider);
    final profile = await db.getProfile();
    final theme = _ref.read(activeThemeConfigProvider);
    final notifIcon = notificationSmallIconForPet(profile.activePetId);
    final accent = parseHexColor(theme.primary);
    await engine.stopAllAlarms();
    final allAlarms = await db.select(db.alarms).get();
    for (final alarmRow in allAlarms) {
      if (alarmRow.isEnabled) {
        await engine.scheduleAlarm(
          alarmRow,
          notificationIcon: notifIcon,
          iconColor: accent,
        );
      }
    }
  }

  Future<void> sendTestPetNotification() async {
    final db = _ref.read(appDatabaseProvider);
    final empathy = _ref.read(empathyEngineProvider);
    final notif = _ref.read(notificationServiceProvider);
    final profile = await db.getProfile();
    final theme = _ref.read(activeThemeConfigProvider);
    final todos = await db.getAllTodos();
    final pendingCount = todos.where((t) => !t.isCompleted).length;
    final completedCount = todos.where((t) => t.isCompleted).length;

    final petRow = await (db.select(db.installedPets)
          ..where((t) => t.id.equals(profile.activePetId)))
        .getSingleOrNull();
    final petImagePath = resolvePetImagePathSync(
      petRow: petRow,
      expression: 'happy',
    );
    final line = await empathy.formatLineForTrigger(
      profile: profile,
      triggerReason: 'tap_random',
      pendingCount: pendingCount,
      completedCount: completedCount,
    );

    await notif.showCompanionNotification(
      id: 2026,
      title: '${petRow?.name ?? 'ReDawn Pet'} nhắn nhủ bạn',
      body: line,
      petId: profile.activePetId,
      petImagePath: petImagePath,
      isCustomPetFile: petRow?.isCustom ?? false,
      accentColor: parseHexColor(theme.primary),
    );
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
    _speakingSub?.cancel();
  }
}

final companionOrchestratorProvider = Provider<CompanionOrchestrator>((ref) {
  final orchestrator = CompanionOrchestrator(ref);
  ref.onDispose(orchestrator.dispose);
  return orchestrator;
});
