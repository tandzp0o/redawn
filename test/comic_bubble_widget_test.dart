import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/theme/builtin_themes.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/overlay/widgets/comic_speech_bubble.dart';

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
