import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/theme/builtin_themes.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';

void main() {
  test('All 6 built-in cozy & glass themes round-trip cleanly through JSON & tokens', () {
    expect(builtinThemes.length, 6);
    expect(builtinThemes.any((t) => t.id == 'aurora_glass'), isTrue);
    for (final theme in builtinThemes) {
      final encoded = theme.toJsonString();
      final decoded = RedawnThemeConfig.fromJsonString(encoded);
      expect(decoded.id, theme.id);
      expect(decoded.name, theme.name);
      expect(decoded.primary, theme.primary);
      expect(decoded.bubbleBackground, theme.bubbleBackground);

      final tokens = RedawnThemeTokens.fromConfig(decoded);
      expect(tokens.cardRadius, theme.cardRadius);
      expect(tokens.bubbleBorderWidth, theme.bubbleBorderWidth);
    }
  });
}
