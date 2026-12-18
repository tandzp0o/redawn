import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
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
  String _subtitle = 'Đang chuẩn bị lời chào buổi sáng...';
  bool _textOnly = false;
  bool _isFinished = false;
  List<Todo> _topTodos = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startBriefing());
  }

  Future<void> _startBriefing() async {
    final db = ref.read(appDatabaseProvider);
    final empathy = ref.read(empathyEngineProvider);
    final audio = ref.read(audioAgentProvider);
    final profile = await db.getProfile();
    final personaId = widget.personaIdOverride ?? profile.activePersonaId;
    final allTodos = await db.getAllTodos();
    final pending = allTodos.where((t) => !t.isCompleted).take(3).toList();
    final pendingCount = allTodos.where((t) => !t.isCompleted).length;
    final completedCount = allTodos.where((t) => t.isCompleted).length;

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

    if (!mounted) return;
    setState(() {
      _topTodos = pending;
      _textOnly = profile.outputMode == 'text_only';
    });

    await audio.playMorningBriefing(
      greeting: greetingText,
      topTodos: pending,
      closing: closingText,
      personaId: personaId,
      soundEnabled: !_textOnly,
      onSubtitle: (sub) {
        if (mounted) setState(() => _subtitle = sub);
      },
      onCompleted: () {
        if (mounted) setState(() => _isFinished = true);
      },
    );
  }

  @override
  void dispose() {
    ref.read(audioAgentProvider).stopAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final pets = ref.watch(petsProvider).asData?.value ?? const [];
    final orchestrator = ref.read(companionOrchestratorProvider);
    final activePet = pets.where((p) => p.id == profile?.activePetId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Morning Briefing'),
        actions: [
          TextButton.icon(
            onPressed: () {
              setState(() => _textOnly = !_textOnly);
              if (_textOnly) {
                ref.read(audioAgentProvider).stopAll();
              }
            },
            icon: Icon(
              _textOnly ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            ),
            label: Text(_textOnly ? 'Chỉ đọc chữ' : 'Tắt tiếng'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: FutureBuilder<String>(
                future: orchestrator.resolvePetImagePath(
                  petRow: activePet,
                  expression: 'happy',
                ),
                builder: (context, snap) {
                  return PetCharacterView(
                    imagePath:
                        snap.data ?? 'assets/pets/gentle_female/idle.png',
                    isCustomFile: activePet?.isCustom ?? false,
                    size: 132,
                    isSpeaking: !_isFinished,
                  );
                },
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
                maxWidth: 320,
              ),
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
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Hôm nay chưa có đầu việc nào — bạn có thể thêm ở trang Hôm nay.',
                    style: TextStyle(color: t.textSecondary),
                  ),
                ),
              )
            else
              ..._topTodos.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: Icon(Icons.circle_outlined, color: t.primary),
                      title: Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                ref.read(audioAgentProvider).stopAll();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Bắt đầu ngày mới'),
            ),
          ],
        ),
      ),
    );
  }
}
