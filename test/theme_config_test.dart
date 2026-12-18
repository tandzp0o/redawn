import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/theme/builtin_themes.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';

void main() {
  test('All 5 built-in cozy themes round-trip cleanly through JSON & tokens', () {
    expect(builtinThemes.length, 5);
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
