import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/chat/chat_engine_service.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/radio/radio_player_screen.dart';

/// Phòng Trò chuyện Tâm sự nhiều lượt (100% Offline SQLite, 0 Telemetry):
/// người dùng gõ tâm sự hoặc chọn nhanh cảm xúc → Pet trả lời sâu lắng nhiều
/// câu, nhép miệng 60fps bằng đúng giọng khóa & gợi ý công cụ hữu ích (Đài 20s,
/// Thở 4-7-8, Dời 2 việc nhẹ, Tập trung 15p).
class CompanionChatScreen extends ConsumerStatefulWidget {
  const CompanionChatScreen({super.key});

  @override
  ConsumerState<CompanionChatScreen> createState() =>
      _CompanionChatScreenState();
}

class _CompanionChatScreenState extends ConsumerState<CompanionChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _sending = false;
  String _selectedPromptCategory = 'mood';
  Timer? _focusTimer;
  int _focusRemainingSec = 0;

  @override
  void dispose() {
    _focusTimer?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _sending) return;
    _inputController.clear();
    setState(() => _sending = true);
    try {
      await ref
          .read(companionOrchestratorProvider)
          .sendHeartToHeartMessage(clean);
      _scrollToBottom();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startFocus15() {
    _focusTimer?.cancel();
    setState(() => _focusRemainingSec = 15 * 60);
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_focusRemainingSec <= 1) {
        timer.cancel();
        setState(() => _focusRemainingSec = 0);
        unawaited(
          ref
              .read(audioAgentProvider)
              .playCozySfx('assets/audio/sfx/task_done.wav'),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hoàn thành 15 phút tập trung nhẹ nhàng! Nghỉ mắt nhé ✨'),
          ),
        );
      } else {
        setState(() => _focusRemainingSec--);
      }
    });
  }

  Future<void> _handleAction(String actionType, {String? moodTag}) async {
    switch (actionType) {
      case 'open_radio':
        final epId = switch (moodTag) {
          'insomnia' => 'late_night_sleep',
          'stress' => 'work_overwhelmed',
          'sad' => 'sad_comfort',
          'tired' => 'afternoon_recharge',
          'proud' => 'milestone_celebrate',
          _ => null,
        };
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RadioPlayerScreen(
              initialEpisodeId: epId,
              autoPlay: true,
            ),
          ),
        );
        break;
      case 'breathing':
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (_) => const _Breathing478Dialog(),
        );
        break;
      case 'reschedule_light':
        final moved = await ref
            .read(companionOrchestratorProvider)
            .rescheduleLightTasks();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              moved > 0
                  ? 'Đã dời $moved việc nhẹ sang ngày mai giúp bạn rồi nhé.'
                  : 'Hiện không có việc nhẹ nào để dời — bạn cứ nghỉ một chút nhé.',
            ),
          ),
        );
        break;
      case 'focus_15':
        _startFocus15();
        break;
    }
  }

  Future<void> _replayMessage(ChatMessage msg, UserProfile profile) async {
    final audio = ref.read(audioAgentProvider);
    final voice = ref.read(activeVoiceProfileProvider);
    final custom = ref.read(activePetCustomizationProvider);
    final variant = VoiceClipRegistry.preferredVariantFor(
      studioPersonaId: voice.studioPersonaId,
      userGender: profile.userGender,
    );
    await audio.speakWithVoice(
      text: msg.content,
      voice: voice,
      personaId: profile.activePersonaId,
      triggerReason: 'tap_random',
      preferredVariant: variant,
      strictVoiceLock: custom.strictVoiceLock,
    );
  }

  String _formatTimer(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final themeCfg = ref.watch(activeThemeConfigProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;
    final pets = ref.watch(petsProvider).asData?.value ?? const <InstalledPet>[];
    final voice = ref.watch(activeVoiceProfileProvider);
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final audio = ref.read(audioAgentProvider);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final messages =
        ref.watch(chatMessagesProvider(profile.activePetId)).asData?.value ??
            const <ChatMessage>[];
    final latestEmotionTag = messages
            .where((m) => m.sender == 'companion')
            .lastOrNull
            ?.moodTag ??
        'neutral';
    final filteredPrompts = kQuickChatPrompts
        .where((c) => c.category == _selectedPromptCategory)
        .toList();
    final activePet = pets.where((e) => e.id == profile.activePetId).firstOrNull;
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final petName = activeCustom.customDisplayName?.trim().isNotEmpty == true
        ? activeCustom.customDisplayName!.trim()
        : (activePet?.name ?? 'Linh');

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

    return LiquidGlassBackdrop(
      isDark: themeCfg.isDark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Row(
            children: [
              ValueListenableBuilder<LipSyncSnapshot>(
                valueListenable: audio.lipSyncNotifier,
                builder: (context, lipSync, _) {
                  return PetCharacterView(
                    imagePath: activePet != null
                        ? CompanionOrchestrator.resolvePetImagePathSync(
                            petRow: activePet,
                            expression: 'idle',
                          )
                        : 'assets/pets/gentle_female/idle.png',
                    talkSmallImagePath: activePet?.isCustom == true
                        ? null
                        : sprites['talk_small'],
                    talkMidImagePath: activePet?.isCustom == true
                        ? null
                        : sprites['talk_mid'],
                    talkImagePath:
                        activePet?.isCustom == true ? null : sprites['talk'],
                    blinkImagePath:
                        activePet?.isCustom == true ? null : sprites['blink'],
                    waveImagePath:
                        activePet?.isCustom == true ? null : sprites['wave'],
                    winkImagePath:
                        activePet?.isCustom == true ? null : sprites['wink'],
                    lipSyncEnvelope: lipSync.envelope,
                    lipSyncFrameMs: lipSync.frameMs,
                    lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                    isCustomFile: activePet?.isCustom ?? false,
                    size: 42,
                    isSpeaking: lipSync.isSpeaking,
                    emotionTag: latestEmotionTag,
                    enableThreeKingdoms3dEffect: true,
                    animationStyle: activeCustom.animationStyle ??
                        defaultAnimationStyleForPet(profile.activePetId),
                  );
                },
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tâm sự cùng $petName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: t.displayFontFamily,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '100% cục bộ · Giọng ${voice.shortName}',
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
          actions: [
            IconButton(
              tooltip: 'Mở Đài phát thanh 20s',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const RadioPlayerScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.radio_rounded),
            ),
            if (messages.isNotEmpty)
              IconButton(
                tooltip: 'Xóa lịch sử trò chuyện',
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Xóa đoạn tâm sự này?'),
                      content: const Text(
                        'Toàn bộ tin nhắn chỉ lưu trên máy bạn và sẽ được dọn sạch ngay.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Hủy'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Xóa'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await ref
                        .read(companionOrchestratorProvider)
                        .clearChatForActivePet();
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: [
                  if (_focusRemainingSec > 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                      child: GlassBubbleSurface(
                        borderRadius: 18,
                        highlighted: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.timer_rounded,
                                size: 18, color: t.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tập trung nhẹ: ${_formatTimer(_focusRemainingSec)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                _focusTimer?.cancel();
                                setState(() => _focusRemainingSec = 0);
                              },
                              child: const Text('Dừng'),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Chat Thread
                  Expanded(
                    child: messages.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(20),
                            children: [
                              GlassBubbleSurface(
                                enableBlur: true,
                                blurSigma: 18,
                                borderRadius: 26,
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  children: [
                                    ValueListenableBuilder<LipSyncSnapshot>(
                                      valueListenable: audio.lipSyncNotifier,
                                      builder: (context, lipSync, _) {
                                        return PetCharacterView(
                                          imagePath: activePet != null
                                              ? CompanionOrchestrator
                                                  .resolvePetImagePathSync(
                                                  petRow: activePet,
                                                  expression: 'idle',
                                                )
                                              : 'assets/pets/gentle_female/idle.png',
                                          talkSmallImagePath:
                                              activePet?.isCustom == true
                                                  ? null
                                                  : sprites['talk_small'],
                                          talkMidImagePath:
                                              activePet?.isCustom == true
                                                  ? null
                                                  : sprites['talk_mid'],
                                          talkImagePath:
                                              activePet?.isCustom == true
                                                  ? null
                                                  : sprites['talk'],
                                          blinkImagePath:
                                              activePet?.isCustom == true
                                                  ? null
                                                  : sprites['blink'],
                                          waveImagePath:
                                              activePet?.isCustom == true
                                                  ? null
                                                  : sprites['wave'],
                                          winkImagePath:
                                              activePet?.isCustom == true
                                                  ? null
                                                  : sprites['wink'],
                                          lipSyncEnvelope: lipSync.envelope,
                                          lipSyncFrameMs: lipSync.frameMs,
                                          lipSyncStartedAtMs:
                                              lipSync.startedAtEpochMs,
                                          isCustomFile:
                                              activePet?.isCustom ?? false,
                                          size: 120,
                                          isSpeaking: lipSync.isSpeaking,
                                          emotionTag: latestEmotionTag,
                                          enableThreeKingdoms3dEffect: true,
                                          showAmbientAura: true,
                                          animationStyle:
                                              activeCustom.animationStyle ??
                                                  defaultAnimationStyleForPet(
                                                    profile.activePetId,
                                                  ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Góc tâm sự riêng của ${addr.greetingCall}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: t.displayFontFamily,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: t.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Mọi lời bạn chia sẻ đều chỉ lưu trên máy bạn (0 đám mây, 0 theo dõi). Chọn nhanh 1 cảm xúc bên dưới hoặc gõ bất cứ điều gì trong lòng nhé.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: t.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                            itemCount: messages.length,
                            itemBuilder: (context, idx) {
                              final msg = messages[idx];
                              final isUser = msg.sender == 'user';
                              return Align(
                                alignment: isUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width * 0.78,
                                  ),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: GlassBubbleSurface(
                                    borderRadius: 22,
                                    tintColor: isUser ? t.primary : null,
                                    opacity: isUser ? 0.22 : 0.78,
                                    highlighted: isUser,
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      11,
                                      14,
                                      10,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          msg.content,
                                          style: TextStyle(
                                            fontSize: 14.2,
                                            height: 1.45,
                                            color: t.textPrimary,
                                          ),
                                        ),
                                        if (!isUser) ...[
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              if (msg.suggestedActionType !=
                                                      null &&
                                                  msg.suggestedActionLabel !=
                                                      null)
                                                FilledButton.tonalIcon(
                                                  style: FilledButton.styleFrom(
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                  ),
                                                  onPressed: () =>
                                                      _handleAction(
                                                    msg.suggestedActionType!,
                                                    moodTag: msg.moodTag,
                                                  ),
                                                  icon: Icon(
                                                    _iconForAction(
                                                      msg.suggestedActionType!,
                                                    ),
                                                    size: 15,
                                                  ),
                                                  label: Text(
                                                    msg.suggestedActionLabel!,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                tooltip: 'Nghe lại',
                                                onPressed: () => _replayMessage(
                                                  msg,
                                                  profile,
                                                ),
                                                icon: Icon(
                                                  Icons.volume_up_rounded,
                                                  size: 17,
                                                  color: t.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  // Categorized Prompt Tabs (3 categories, 18 rich prompts)
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: kChatPromptCategories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final cat = kChatPromptCategories[idx];
                        final selected = cat.id == _selectedPromptCategory;
                        return ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          selected: selected,
                          label: Text(
                            cat.label,
                            style: const TextStyle(fontSize: 11.6),
                          ),
                          onSelected: (_) {
                            setState(() => _selectedPromptCategory = cat.id);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Quick Mood / Topic Chips
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: filteredPrompts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final chip = filteredPrompts[idx];
                        return ActionChip(
                          label: Text(
                            chip.label,
                            style: const TextStyle(fontSize: 12.2),
                          ),
                          onPressed: _sending ? null : () => _send(chip.message),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Liquid Glass Composer Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: GlassBubbleSurface(
                      enableBlur: true,
                      blurSigma: 18,
                      borderRadius: 26,
                      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _inputController,
                              minLines: 1,
                              maxLines: 3,
                              textInputAction: TextInputAction.send,
                              onSubmitted: _send,
                              decoration: const InputDecoration(
                                hintText:
                                    'Kể cho Pet nghe hôm nay của bạn nhé...',
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filled(
                            onPressed: _sending
                                ? null
                                : () => _send(_inputController.text),
                            icon: _sending
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 19),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForAction(String actionType) {
    return switch (actionType) {
      'open_radio' => Icons.radio_rounded,
      'breathing' => Icons.air_rounded,
      'reschedule_light' => Icons.event_repeat_rounded,
      'focus_15' => Icons.timer_rounded,
      _ => Icons.auto_awesome_rounded,
    };
  }
}

class _Breathing478Dialog extends StatefulWidget {
  const _Breathing478Dialog();

  @override
  State<_Breathing478Dialog> createState() => _Breathing478DialogState();
}

class _Breathing478DialogState extends State<_Breathing478Dialog> {
  static const _phases = [
    (label: 'Hít vào thật sâu', seconds: 4),
    (label: 'Giữ nhẹ trong lồng ngực', seconds: 7),
    (label: 'Thở ra chậm rãi...', seconds: 8),
  ];

  Timer? _timer;
  int _phaseIdx = 0;
  int _remaining = 4;
  int _cycle = 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 1) {
          _remaining--;
        } else {
          _phaseIdx = (_phaseIdx + 1) % _phases.length;
          if (_phaseIdx == 0) _cycle++;
          _remaining = _phases[_phaseIdx].seconds;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final phase = _phases[_phaseIdx];
    final targetScale = _phaseIdx == 0 ? 1.15 : (_phaseIdx == 1 ? 1.18 : 0.88);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      title: Text(
        'Hít thở dịu 4-7-8 · Vòng $_cycle',
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          AnimatedScale(
            scale: targetScale,
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOut,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.primary.withValues(alpha: 0.16),
                border: Border.all(
                  color: t.primary.withValues(alpha: 0.55),
                  width: 2.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '$_remaining',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: t.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            phase.label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Thả lỏng vai và hàm, chỉ tập trung vào hơi thở của bạn.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.2, color: t.textSecondary),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Thấy nhẹ hơn rồi'),
        ),
      ],
    );
  }
}
