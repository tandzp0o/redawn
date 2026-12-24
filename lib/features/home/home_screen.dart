import 'dart:async';
import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/adapters/companion_display_adapter.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/features/chat/companion_chat_screen.dart';
import 'package:redawn/features/empathy/empathy_engine_service.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/comic_speech_bubble.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/radio/radio_catalog.dart';
import 'package:redawn/features/radio/radio_player_screen.dart';
import 'package:redawn/features/theme_studio/widgets/app_update_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _lovedCurrent = false;
  bool _showVoiceBanner = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Gentle greeting on first home mount if no bubble shown yet
      final current = ref.read(inAppBubbleProvider).asData?.value;
      if (current == null) {
        ref.read(companionOrchestratorProvider).triggerCompanion(
              triggerReason: 'tap_random',
              explanation: 'Lời chào nhẹ khi mở trang Hôm nay',
              expression: 'idle',
              bypassGuardrails: true,
              sendToOverlay: false,
            );
      }
      unawaited(_checkMissingVoiceBanner());
    });
  }

  Future<void> _checkMissingVoiceBanner() async {
    final profile = await ref.read(appDatabaseProvider).getProfile();
    if (profile.outputMode == 'text_only') return;
    final audio = ref.read(audioAgentProvider);
    await audio.clipRegistry.ensureLoaded();
    final hasAi = await audio.offlineAiVoice.isModelInstalled();
    if (hasAi) return;
    final report = await audio.inspectTtsStatus(
      personaId: profile.activePersonaId,
    );
    if (mounted && !report.hasVietnamese) {
      setState(() => _showVoiceBanner = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final profileAsync = ref.watch(userProfileProvider);
    final todosAsync = ref.watch(todosProvider);
    final blocksAsync = ref.watch(routineBlocksProvider);
    final petsAsync = ref.watch(petsProvider);
    final bubble = ref.watch(inAppBubbleProvider).asData?.value;
    final orchestrator = ref.read(companionOrchestratorProvider);

    final profile = profileAsync.asData?.value;
    final todos = todosAsync.asData?.value ?? const <Todo>[];
    final blocks = blocksAsync.asData?.value ?? const <DailyRoutineBlock>[];
    final pets = petsAsync.asData?.value ?? const <InstalledPet>[];

    final activeBlock = EmpathyEngineService.findActiveBlock(
      DateTime.now(),
      blocks,
    );

    InstalledPet? activePet;
    if (profile != null) {
      for (final p in pets) {
        if (p.id == profile.activePetId) {
          activePet = p;
          break;
        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: GlassFloatingNavBar.fabMarginFor(context),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddTodoSheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Thêm việc'),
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
            _buildHeader(t, profile, activeBlock),
            const AppUpdateBanner(),
            if (_showVoiceBanner) ...[
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome_rounded,
                              size: 18, color: t.secondary),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Đã có giọng Studio 5 nhân vật Offline',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bạn có thể nghe giọng nhân vật ngay. Tải thêm giọng đọc động (từ 21 MB hoặc bộ 3 giọng Nam/Nữ) trong tab Giao diện → Âm thanh để đọc cả tiêu đề To-do & tên riêng.',
                        style: TextStyle(fontSize: 12, color: t.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      ValueListenableBuilder<Map<String, OfflineVoiceStatus>>(
                        valueListenable:
                            ref.read(offlineAiVoiceProvider).packStatusesNotifier,
                        builder: (context, map, _) {
                          final st = map['vais1000_int8'] ??
                              const OfflineVoiceStatus(
                                state: OfflineVoiceState.notInstalled,
                              );
                          if (st.isBusy) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  st.stageLabel,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: t.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                LinearProgressIndicator(
                                  value: st.progress.clamp(0.0, 1.0),
                                  minHeight: 6,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () => ref
                                        .read(offlineAiVoiceProvider)
                                        .cancelDownload('vais1000_int8'),
                                    child: const Text('Hủy'),
                                  ),
                                ),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (st.state == OfflineVoiceState.error &&
                                  st.errorMessage != null) ...[
                                Text(
                                  st.errorMessage!,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFD16666),
                                  ),
                                ),
                                const SizedBox(height: 4),
                              ],
                              Row(
                                children: [
                                  FilledButton.tonalIcon(
                                    onPressed: () async {
                                      final ok = await ref
                                          .read(offlineAiVoiceProvider)
                                          .downloadAndInstallPack('vais1000_int8');
                                      if (ok && mounted) {
                                        setState(() => _showVoiceBanner = false);
                                      }
                                    },
                                    style: FilledButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(
                                      Icons.download_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      st.state == OfflineVoiceState.error
                                          ? 'Thử tải lại (~21 MB)'
                                          : 'Tải gói nhẹ (~21 MB)',
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () =>
                                        setState(() => _showVoiceBanner = false),
                                    child: const Text('Để sau'),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            _buildCompanionHero(
              t,
              profile,
              activePet,
              bubble,
              orchestrator,
            ),
            const SizedBox(height: 12),
            _buildRadioAndChatStrip(t),
            const SizedBox(height: 14),
            _buildMoodBar(t, orchestrator),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  'Việc cần làm',
                  style: TextStyle(
                    fontFamily: t.displayFontFamily,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: t.surfaceVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${todos.where((e) => !e.isCompleted).length} việc',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (todos.isEmpty)
              _buildEmptyTodos(t)
            else
              ...todos.map((todo) => _buildTodoCard(t, todo)),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioAndChatStrip(RedawnThemeTokens t) {
    final dateTag = buildShortDateBadge(DateTime.now());
    return Row(
      children: [
        Expanded(
          child: GlassBubbleSurface(
            enableBlur: true,
            blurSigma: 14,
            borderRadius: 22,
            tintColor: t.primary.withValues(alpha: 0.14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const RadioPlayerScreen(),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: t.primary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.radio_rounded, color: t.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Đài phát thanh',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        '$dateTag · 20s + Nhạc êm',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GlassBubbleSurface(
            enableBlur: true,
            blurSigma: 14,
            borderRadius: 22,
            tintColor: t.secondary.withValues(alpha: 0.14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CompanionChatScreen(),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: t.secondary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.forum_rounded,
                    color: t.secondary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tâm sự cùng Pet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        'Trò chuyện nhiều lượt',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(
    RedawnThemeTokens t,
    UserProfile? profile,
    DailyRoutineBlock? activeBlock,
  ) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Chào buổi sáng'
        : hour < 18
            ? 'Buổi chiều dịu dàng'
            : 'Buổi tối bình yên';
    final callName = profile == null
        ? 'Bạn'
        : (profile.useCustomPronouns
            ? profile.nickname
            : resolvePersonaAddressing(
                personaId: profile.activePersonaId,
                userGender: profile.userGender,
                userAge: profile.userAge,
                nickname: profile.nickname,
              ).greetingCall);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting, $callName',
                style: TextStyle(
                  fontFamily: t.displayFontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                ),
              ),
              if (activeBlock != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: t.secondary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${activeBlock.label} · ${_fmtMin(activeBlock.startMinute)}–${_fmtMin(activeBlock.endMinute)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompanionHero(
    RedawnThemeTokens t,
    UserProfile? profile,
    InstalledPet? pet,
    CompanionBubblePayload? bubble,
    CompanionOrchestrator orchestrator,
  ) {
    final activeVoice = ref.watch(activeVoiceProfileProvider);
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final audio = ref.read(audioAgentProvider);
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(pet);
    final isCustomPet = pet?.isCustom ?? false;
    final compPronoun = profile == null
        ? 'mình'
        : (profile.useCustomPronouns
            ? profile.companionPronoun
            : resolvePersonaAddressing(
                personaId: profile.activePersonaId,
                userGender: profile.userGender,
                userAge: profile.userAge,
                nickname: profile.nickname,
              ).companionPronoun);
    final fallbackText =
        'Chạm vào $compPronoun bất cứ lúc nào để trò chuyện nhé.';
    final displayText =
        (bubble != null && bubble.text.isNotEmpty) ? bubble.text : fallbackText;
    final petLabel = activeCustom.customDisplayName?.trim().isNotEmpty == true
        ? activeCustom.customDisplayName!.trim()
        : (pet?.name.split('(').first.trim() ?? 'Linh');

    return ValueListenableBuilder<LipSyncSnapshot>(
      valueListenable: audio.lipSyncNotifier,
      builder: (context, lipSync, _) {
        final isSpeaking = lipSync.isSpeaking;
        return GlassBubbleSurface(
          enableBlur: true,
          blurSigma: 18,
          borderRadius: 28,
          padding: const EdgeInsets.fromLTRB(12, 14, 10, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: ComicSpeechBubble(
                      text: displayText,
                      backgroundColor: t.bubbleBackground,
                      borderColor: t.bubbleBorder,
                      textColor: t.bubbleText,
                      accentColor: t.primary,
                      borderWidth: t.bubbleBorderWidth,
                      fontFamily: t.bubbleFontFamily,
                      tailSide: BubbleTailSide.right,
                      maxWidth: 260,
                      glassMode: t.bubbleBorderWidth < 2.25,
                      isSpeaking: isSpeaking,
                      voiceBadgeLabel:
                          '${activeVoice.shortName}${activeCustom.strictVoiceLock ? '' : ' · linh hoạt'}',
                      microActionLabel: bubble?.microActionLabel,
                      isLoved: _lovedCurrent,
                      onSpeak: () {
                        audio.speakWithVoice(
                          text: displayText,
                          voice: activeVoice,
                          personaId: profile?.activePersonaId ?? 'gentle_female',
                          triggerReason: bubble?.triggerReason ?? 'tap_random',
                          strictVoiceLock: activeCustom.strictVoiceLock,
                        );
                      },
                      onStop: () => audio.stopVoicePreview(),
                      onLove: bubble != null && bubble.interactionId > 0
                          ? () {
                              setState(() => _lovedCurrent = true);
                              ref.read(companionDisplayProvider).emitInAppAction(
                                    CompanionUserAction(
                                      action: 'loved',
                                      interactionId: bubble.interactionId,
                                    ),
                                  );
                            }
                          : null,
                      onMicroAction: bubble?.microActionType != null
                          ? () {
                              ref.read(companionDisplayProvider).emitInAppAction(
                                    CompanionUserAction(
                                      action: 'micro_action',
                                      interactionId: bubble!.interactionId,
                                      microActionType: bubble.microActionType,
                                    ),
                                  );
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      setState(() => _lovedCurrent = false);
                      orchestrator.triggerCompanion(
                        triggerReason: 'tap_random',
                        explanation:
                            'Bạn vừa chạm vào nhân vật trên trang Hôm nay',
                        expression: 'happy',
                        bypassGuardrails: true,
                        sendToOverlay: false,
                      );
                    },
                    child: PetCharacterView(
                      imagePath: CompanionOrchestrator.resolvePetImagePathSync(
                        petRow: pet,
                        expression: 'idle',
                      ),
                      talkSmallImagePath: isCustomPet ? null : sprites['talk_small'],
                      talkMidImagePath: isCustomPet ? null : sprites['talk_mid'],
                      talkImagePath: isCustomPet ? null : sprites['talk'],
                      blinkImagePath: isCustomPet ? null : sprites['blink'],
                      waveImagePath: isCustomPet ? null : sprites['wave'],
                      winkImagePath: isCustomPet ? null : sprites['wink'],
                      lipSyncEnvelope: lipSync.envelope,
                      lipSyncFrameMs: lipSync.frameMs,
                      lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                      isCustomFile: isCustomPet,
                      size: 108,
                      isSpeaking: isSpeaking,
                      enableThreeKingdoms3dEffect: true,
                      showAmbientAura: true,
                      animationStyle: activeCustom.animationStyle ??
                          defaultAnimationStyleForPet(
                            profile?.activePetId ?? 'gentle_female',
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Flexible(
                    child: GlassPillBadge(
                      tintColor: t.primary.withValues(alpha: 0.12),
                      borderColor: t.primary.withValues(alpha: 0.25),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSpeaking
                                ? Icons.graphic_eq_rounded
                                : Icons.lock_rounded,
                            size: 12.5,
                            color: t.primary,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              isSpeaking
                                  ? '$petLabel đang nói · ${activeVoice.shortName}'
                                  : '$petLabel · Giọng ${activeVoice.shortName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Chạm Pet để nói',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMoodBar(
    RedawnThemeTokens t,
    CompanionOrchestrator orchestrator,
  ) {
    final moods = [
      ('low_battery', '🪫', 'Cạn pin'),
      ('overwhelmed', '🌀', 'Hơi rối'),
      ('calm', '☁️', 'Bình thường'),
      ('energized', '☀️', 'Ổn áp'),
    ];

    return GlassBubbleSurface(
      borderRadius: 26,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hôm nay tâm trạng thế nào?',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: moods.map((m) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GlassBubbleSurface(
                    borderRadius: 18,
                    opacity: Theme.of(context).brightness == Brightness.dark
                        ? 0.42
                        : 0.56,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 2,
                    ),
                    onTap: () {
                      setState(() => _lovedCurrent = false);
                      orchestrator.handleMoodCheckin(m.$1);
                    },
                    child: Column(
                      children: [
                        Text(m.$2, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            m.$3,
                            style: TextStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTodos(RedawnThemeTokens t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.spa_outlined,
              size: 40,
              color: t.secondary,
            ),
            const SizedBox(height: 8),
            Text(
              'Danh sách hôm nay đang trống',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Thêm 1–3 đầu việc quan trọng để ReDawn nhắc nhẹ và đọc cùng bạn vào buổi sáng.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: t.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodoCard(RedawnThemeTokens t, Todo todo) {
    final db = ref.read(appDatabaseProvider);
    final orchestrator = ref.read(companionOrchestratorProvider);

    final effortLabel = switch (todo.effortTag) {
      'heavy' => 'Nặng',
      'light' => 'Nhẹ',
      _ => 'Vừa',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassBubbleSurface(
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Row(
            children: [
              Checkbox(
                value: todo.isCompleted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                onChanged: (val) async {
                  final done = val ?? false;
                  await (db.update(db.todos)
                        ..where((row) => row.id.equals(todo.id)))
                      .write(
                    TodosCompanion(
                      isCompleted: Value(done),
                      completedAt: Value(done ? DateTime.now() : null),
                    ),
                  );
                  if (done) {
                    await orchestrator.onTodoCompleted(todo);
                  }
                  unawaited(orchestrator.syncIdleOverlay());
                },
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: todo.isCompleted
                            ? t.textSecondary
                            : t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      children: [
                        _smallBadge(
                          t,
                          effortLabel,
                          todo.effortTag == 'heavy'
                              ? t.primary.withValues(alpha: 0.16)
                              : t.surfaceVariant,
                        ),
                        if (todo.rescheduleCount > 0)
                          _smallBadge(
                            t,
                            'Đã dời ${todo.rescheduleCount}x',
                            t.secondary.withValues(alpha: 0.18),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!todo.isCompleted)
                IconButton(
                  tooltip: 'Dời sang ngày mai',
                  icon: Icon(
                    Icons.event_repeat_rounded,
                    size: 20,
                    color: t.textSecondary,
                  ),
                  onPressed: () async {
                    final tomorrow =
                        DateTime.now().add(const Duration(days: 1));
                    await (db.update(db.todos)
                          ..where((row) => row.id.equals(todo.id)))
                        .write(
                      TodosCompanion(
                        dueDate: Value(tomorrow),
                        rescheduleCount: Value(todo.rescheduleCount + 1),
                      ),
                    );
                    await orchestrator.onTodoRescheduled(todo);
                    unawaited(orchestrator.syncIdleOverlay());
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã dời công việc sang ngày mai'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              IconButton(
                tooltip: 'Xóa',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: t.textSecondary.withValues(alpha: 0.7),
                ),
                onPressed: () async {
                  await (db.delete(db.todos)
                        ..where((row) => row.id.equals(todo.id)))
                      .go();
                  unawaited(orchestrator.syncIdleOverlay());
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _smallBadge(RedawnThemeTokens t, String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: t.textPrimary,
        ),
      ),
    );
  }

  Future<void> _showAddTodoSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    var effort = 'normal';
    var priority = 2;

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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thêm việc cần làm',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Tên công việc...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Mức độ nặng nhẹ',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Nhẹ'),
                          selected: effort == 'light',
                          onSelected: (_) => setSheetState(() {
                            effort = 'light';
                            priority = 1;
                          }),
                        ),
                        ChoiceChip(
                          label: const Text('Vừa'),
                          selected: effort == 'normal',
                          onSelected: (_) => setSheetState(() {
                            effort = 'normal';
                            priority = 2;
                          }),
                        ),
                        ChoiceChip(
                          label: const Text('Nặng'),
                          selected: effort == 'heavy',
                          onSelected: (_) => setSheetState(() {
                            effort = 'heavy';
                            priority = 3;
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) return;
                          final db = ref.read(appDatabaseProvider);
                          await db.into(db.todos).insert(
                                TodosCompanion.insert(
                                  title: title,
                                  dueDate: Value(DateTime.now()),
                                  priority: Value(priority),
                                  effortTag: Value(effort),
                                ),
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                          final orch = ref.read(companionOrchestratorProvider);
                          await orch.onTodoAddedOrEdited();
                          unawaited(orch.syncIdleOverlay());
                        },
                        child: const Text('Lưu công việc'),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } finally {
      Future<void>.delayed(
        const Duration(milliseconds: 350),
        titleCtrl.dispose,
      );
    }
  }

  String _fmtMin(int totalMin) {
    final h = (totalMin ~/ 60).toString().padLeft(2, '0');
    final m = (totalMin % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
