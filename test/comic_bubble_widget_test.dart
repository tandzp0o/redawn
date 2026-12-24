import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/theme/builtin_themes.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/overlay/widgets/comic_speech_bubble.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';

void main() {
  testWidgets('ComicSpeechBubble renders left and right tails without overflow',
      (tester) async {
    final theme = buildRedawnThemeData(builtinThemes.first);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              ComicSpeechBubble(
                text: 'Chào buổi sáng, hôm nay cứ từng bước nhẹ nhàng nhé!',
                backgroundColor: Colors.white,
                borderColor: Colors.black87,
                textColor: Colors.black87,
                accentColor: Colors.deepOrange,
                tailSide: BubbleTailSide.right,
                microActionLabel: 'Dời 2 việc',
                onMicroAction: () {},
                onLove: () {},
                onDismiss: () {},
              ),
              const SizedBox(height: 12),
              const ComicSpeechBubble(
                text: 'Đuôi bên trái trỏ về nhân vật.',
                backgroundColor: Colors.white,
                borderColor: Colors.black87,
                textColor: Colors.black87,
                accentColor: Colors.deepOrange,
                tailSide: BubbleTailSide.left,
                glassMode: true,
                isSpeaking: true,
                voiceBadgeLabel: 'Ngọc Huyền',
              ),
              const SizedBox(height: 12),
              const PetCharacterView(
                imagePath: 'assets/pets/gentle_female/idle.png',
                talkSmallImagePath: 'assets/pets/gentle_female/talk_small.png',
                talkMidImagePath: 'assets/pets/gentle_female/talk_mid.png',
                talkImagePath: 'assets/pets/gentle_female/talk.png',
                blinkImagePath: 'assets/pets/gentle_female/blink.png',
                waveImagePath: 'assets/pets/gentle_female/wave.png',
                winkImagePath: 'assets/pets/gentle_female/wink.png',
                lipSyncEnvelope: '01232101230',
                lipSyncFrameMs: 33,
                lipSyncStartedAtMs: 1,
                size: 96,
                isSpeaking: true,
                animationStyle: 'gentle',
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.text('Chào buổi sáng, hôm nay cứ từng bước nhẹ nhàng nhé!'),
      findsOneWidget,
    );
    expect(find.text('Đuôi bên trái trỏ về nhân vật.'), findsOneWidget);
    expect(find.text('Dời 2 việc'), findsOneWidget);
  });
}
