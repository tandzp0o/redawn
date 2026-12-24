import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/comic_speech_bubble.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';

class MorningBriefingScreen extends ConsumerStatefulWidget {
  const MorningBriefingScreen({super.key, this.personaIdOverride});

  final String? personaIdOverride;

  @override
  ConsumerState<MorningBriefingScreen> createState() =>
      _MorningBriefingScreenState();
}

class _MorningBriefingScreenState extends ConsumerState<MorningBriefingScreen> {
  late final AudioAgentService _audio;
  String _subtitle = 'Đang chuẩn bị lời chào buổi sáng...';
  bool _textOnly = false;
  bool _isFinished = false;
  int _sessionId = 0;
  List<Todo> _topTodos = const [];

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioAgentProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startBriefing());
  }

  Future<void> _startBriefing({bool? soundOverride}) async {
    final runId = ++_sessionId;
    final db = ref.read(appDatabaseProvider);
    final empathy = ref.read(empathyEngineProvider);
    final profile = await db.getProfile();
    final personaId = widget.personaIdOverride ?? profile.activePersonaId;
    final allTodos = await db.getAllTodos();
    final pending = allTodos.where((t) => !t.isCompleted).take(3).toList();
    final pendingCount = allTodos.where((t) => !t.isCompleted).length;
    final completedCount = allTodos.where((t) => t.isCompleted).length;

    final addr = profile.useCustomPronouns &&
            personaId == profile.activePersonaId
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '',
          )
        : resolvePersonaAddressing(
            personaId: personaId,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );

    final greetingText = await empathy.formatLineForTrigger(
      profile: profile,
      triggerReason: 'morning_greeting',
      personaIdOverride: personaId,
      pendingCount: pendingCount,
      completedCount: completedCount,
    );
    final closingText = await empathy.formatLineForTrigger(
      profile: profile,
      triggerReason: 'closing',
      personaIdOverride: personaId,
      pendingCount: pendingCount,
      completedCount: completedCount,
    );

    if (!mounted || runId != _sessionId) return;
    final nextTextOnly = soundOverride != null
        ? !soundOverride
        : (profile.outputMode == 'text_only');
    setState(() {
      _topTodos = pending;
      _textOnly = nextTextOnly;
      _isFinished = false;
    });

    final customMap = PetCustomization.decodeMap(profile.petCustomizationsJson);
    final activeCustom = customMap[profile.activePetId];
    final effectiveVoice = widget.personaIdOverride != null &&
            widget.personaIdOverride != profile.activePersonaId
        ? voiceProfileById(defaultVoiceIdForPersona(widget.personaIdOverride!))
        : resolveEffectiveVoice(
            petId: profile.activePetId,
            personaId: personaId,
            customizations: customMap,
          );
    final strictLock = activeCustom?.strictVoiceLock ?? true;

    await _audio.playMorningBriefing(
      greeting: greetingText,
      topTodos: pending,
      closing: closingText,
      personaId: personaId,
      voiceProfile: effectiveVoice,
      strictVoiceLock: strictLock,
      userPronoun: addr.userPronoun,
      soundEnabled: !nextTextOnly,
      onSubtitle: (sub) {
        if (mounted && runId == _sessionId) {
          setState(() => _subtitle = sub);
        }
      },
      onCompleted: () {
        if (mounted && runId == _sessionId) {
          setState(() => _isFinished = true);
        }
      },
    );
  }

  @override
  void dispose() {
    _sessionId++;
    _audio.stopAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final pets = ref.watch(petsProvider).asData?.value ?? const [];
    final activePet = pets.where((p) => p.id == profile?.activePetId).firstOrNull;
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final activeVoice = ref.watch(activeVoiceProfileProvider);
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final isCustom = activePet?.isCustom ?? false;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Morning Briefing'),
        actions: [
          TextButton.icon(
            onPressed: () {
              final nextSound = _textOnly;
              _audio.stopAll();
              _startBriefing(soundOverride: nextSound);
            },
            icon: Icon(
              _textOnly ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            ),
            label: Text(_textOnly ? 'Bật tiếng' : 'Tắt tiếng'),
          ),
        ],
      ),
      body: LiquidGlassBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ValueListenableBuilder<LipSyncSnapshot>(
                valueListenable: _audio.lipSyncNotifier,
                builder: (context, lipSync, _) {
                  final isSpeaking = lipSync.isSpeaking;
                  return Column(
                    children: [
                      Center(
                        child: PetCharacterView(
                          imagePath: CompanionOrchestrator.resolvePetImagePathSync(
                            petRow: activePet,
                            expression: 'idle',
                          ),
                          talkSmallImagePath:
                              isCustom ? null : sprites['talk_small'],
                          talkMidImagePath:
                              isCustom ? null : sprites['talk_mid'],
                          talkImagePath: isCustom ? null : sprites['talk'],
                          blinkImagePath: isCustom ? null : sprites['blink'],
                          waveImagePath: isCustom ? null : sprites['wave'],
                          winkImagePath: isCustom ? null : sprites['wink'],
                          lipSyncEnvelope: lipSync.envelope,
                          lipSyncFrameMs: lipSync.frameMs,
                          lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                          isCustomFile: isCustom,
                          size: 148,
                          isSpeaking: isSpeaking,
                          animationStyle: activeCustom.animationStyle ??
                              defaultAnimationStyleForPet(
                                profile?.activePetId ?? 'gentle_female',
                              ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: ComicSpeechBubble(
                          text: _subtitle,
                          backgroundColor: t.bubbleBackground,
                          borderColor: t.bubbleBorder,
                          textColor: t.bubbleText,
                          accentColor: t.primary,
                          borderWidth: t.bubbleBorderWidth,
                          fontFamily: t.bubbleFontFamily,
                          tailSide: BubbleTailSide.left,
                          glassMode: t.bubbleBorderWidth < 2.25,
                          isSpeaking: isSpeaking,
                          voiceBadgeLabel: activeVoice.shortName,
                          maxWidth: 320,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Mục tiêu hôm nay',
                style: TextStyle(
                  fontFamily: t.displayFontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (_topTodos.isEmpty)
                GlassBubbleSurface(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Hôm nay chưa có đầu việc nào — bạn có thể thêm ở trang Hôm nay.',
                    style: TextStyle(color: t.textSecondary),
                  ),
                )
              else
                ..._topTodos.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassBubbleSurface(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle_outlined, color: t.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              if (_isFinished) ...[
                OutlinedButton.icon(
                  onPressed: () => _startBriefing(soundOverride: !_textOnly),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Nghe lại lời chào'),
                ),
                const SizedBox(height: 10),
              ],
              FilledButton.icon(
                onPressed: () {
                  _audio.stopAll();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Bắt đầu ngày mới'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
