import 'dart:convert';
import 'package:material_ui/material_ui.dart';

/// Hex color helpers for data-driven theme configs.
Color parseHexColor(String hex, {Color fallback = const Color(0xFFD97B59)}) {
  final clean = hex.trim().replaceFirst('#', '');
  if (clean.length == 6) {
    final v = int.tryParse('FF$clean', radix: 16);
    if (v != null) return Color(v);
  } else if (clean.length == 8) {
    final v = int.tryParse(clean, radix: 16);
    if (v != null) return Color(v);
  }
  return fallback;
}

String colorToHex(Color c) {
  final argb = c.toARGB32();
  return '#${argb.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}

class RedawnThemeConfig {
  const RedawnThemeConfig({
    required this.id,
    required this.name,
    required this.version,
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.bubbleBackground,
    required this.bubbleBorder,
    required this.bubbleText,
    this.uiFontFamily = 'BeVietnamPro',
    this.displayFontFamily = 'Nunito',
    this.bubbleFontFamily = 'PatrickHand',
    this.cardRadius = 20.0,
    this.buttonRadius = 16.0,
    this.bubbleBorderWidth = 1.8,
    this.backgroundImagePath,
    this.backgroundOpacity = 0.16,
  });

  final String id;
  final String name;
  final int version;
  final bool isDark;
  final String background;
  final String surface;
  final String surfaceVariant;
  final String primary;
  final String onPrimary;
  final String secondary;
  final String textPrimary;
  final String textSecondary;
  final String bubbleBackground;
  final String bubbleBorder;
  final String bubbleText;
  final String uiFontFamily;
  final String displayFontFamily;
  final String bubbleFontFamily;
  final double cardRadius;
  final double buttonRadius;
  final double bubbleBorderWidth;
  final String? backgroundImagePath;
  final double backgroundOpacity;

  factory RedawnThemeConfig.fromJsonString(String raw) {
    return RedawnThemeConfig.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  factory RedawnThemeConfig.fromJson(Map<String, dynamic> json) {
    final colors = (json['colors'] as Map<String, dynamic>?) ?? const {};
    final typo = (json['typography'] as Map<String, dynamic>?) ?? const {};
    final shape = (json['shape'] as Map<String, dynamic>?) ?? const {};
    final bg = (json['backgroundImage'] as Map<String, dynamic>?) ?? const {};

    return RedawnThemeConfig(
      id: (json['id'] as String?) ?? 'warm_cream',
      name: (json['name'] as String?) ?? 'Kem Sáng Ấm',
      version: (json['version'] as num?)?.toInt() ?? 1,
      isDark: (json['isDark'] as bool?) ?? false,
      background: (colors['background'] as String?) ?? '#FBF7F0',
      surface: (colors['surface'] as String?) ?? '#FFFDF9',
      surfaceVariant: (colors['surfaceVariant'] as String?) ?? '#F3ECE0',
      primary: (colors['primary'] as String?) ?? '#D97B59',
      onPrimary: (colors['onPrimary'] as String?) ?? '#FFFFFF',
      secondary: (colors['secondary'] as String?) ?? '#7A9E7E',
      textPrimary: (colors['textPrimary'] as String?) ?? '#2F2621',
      textSecondary: (colors['textSecondary'] as String?) ?? '#7A6C63',
      bubbleBackground: (colors['bubbleBackground'] as String?) ?? '#FFFFFF',
      bubbleBorder: (colors['bubbleBorder'] as String?) ?? '#2F2621',
      bubbleText: (colors['bubbleText'] as String?) ?? '#2F2621',
      uiFontFamily: (typo['uiFontFamily'] as String?) ?? 'BeVietnamPro',
      displayFontFamily: (typo['displayFontFamily'] as String?) ?? 'Nunito',
      bubbleFontFamily: (typo['bubbleFontFamily'] as String?) ?? 'PatrickHand',
      cardRadius: (shape['cardRadius'] as num?)?.toDouble() ?? 20.0,
      buttonRadius: (shape['buttonRadius'] as num?)?.toDouble() ?? 16.0,
      bubbleBorderWidth: (shape['bubbleBorderWidth'] as num?)?.toDouble() ?? 1.8,
      backgroundImagePath: bg['assetOrPath'] as String?,
      backgroundOpacity: (bg['opacity'] as num?)?.toDouble() ?? 0.16,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'isDark': isDark,
        'colors': {
          'background': background,
          'surface': surface,
          'surfaceVariant': surfaceVariant,
          'primary': primary,
          'onPrimary': onPrimary,
          'secondary': secondary,
          'textPrimary': textPrimary,
          'textSecondary': textSecondary,
          'bubbleBackground': bubbleBackground,
          'bubbleBorder': bubbleBorder,
          'bubbleText': bubbleText,
        },
        'typography': {
          'uiFontFamily': uiFontFamily,
          'displayFontFamily': displayFontFamily,
          'bubbleFontFamily': bubbleFontFamily,
        },
        'shape': {
          'cardRadius': cardRadius,
          'buttonRadius': buttonRadius,
          'bubbleBorderWidth': bubbleBorderWidth,
        },
        'backgroundImage': {
          'assetOrPath': backgroundImagePath,
          'opacity': backgroundOpacity,
        },
      };

  String toJsonString() => jsonEncode(toJson());

  RedawnThemeConfig copyWith({
    String? id,
    String? name,
    bool? isDark,
    String? background,
    String? surface,
    String? surfaceVariant,
    String? primary,
    String? onPrimary,
    String? secondary,
    String? textPrimary,
    String? textSecondary,
    String? bubbleBackground,
    String? bubbleBorder,
    String? bubbleText,
    double? cardRadius,
    double? buttonRadius,
    double? bubbleBorderWidth,
    String? backgroundImagePath,
    bool clearBackgroundImage = false,
    double? backgroundOpacity,
  }) {
    return RedawnThemeConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      version: version,
      isDark: isDark ?? this.isDark,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      bubbleBackground: bubbleBackground ?? this.bubbleBackground,
      bubbleBorder: bubbleBorder ?? this.bubbleBorder,
      bubbleText: bubbleText ?? this.bubbleText,
      uiFontFamily: uiFontFamily,
      displayFontFamily: displayFontFamily,
      bubbleFontFamily: bubbleFontFamily,
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      bubbleBorderWidth: bubbleBorderWidth ?? this.bubbleBorderWidth,
      backgroundImagePath: clearBackgroundImage
          ? null
          : (backgroundImagePath ?? this.backgroundImagePath),
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
    );
  }
}

class RedawnThemeTokens extends ThemeExtension<RedawnThemeTokens> {
  const RedawnThemeTokens({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.bubbleBackground,
    required this.bubbleBorder,
    required this.bubbleText,
    required this.uiFontFamily,
    required this.displayFontFamily,
    required this.bubbleFontFamily,
    required this.cardRadius,
    required this.buttonRadius,
    required this.bubbleBorderWidth,
    required this.backgroundImagePath,
    required this.backgroundOpacity,
  });

  factory RedawnThemeTokens.fromConfig(RedawnThemeConfig c) {
    return RedawnThemeTokens(
      background: parseHexColor(c.background),
      surface: parseHexColor(c.surface),
      surfaceVariant: parseHexColor(c.surfaceVariant),
      primary: parseHexColor(c.primary),
      onPrimary: parseHexColor(c.onPrimary),
      secondary: parseHexColor(c.secondary),
      textPrimary: parseHexColor(c.textPrimary),
      textSecondary: parseHexColor(c.textSecondary),
      bubbleBackground: parseHexColor(c.bubbleBackground),
      bubbleBorder: parseHexColor(c.bubbleBorder),
      bubbleText: parseHexColor(c.bubbleText),
      uiFontFamily: c.uiFontFamily,
      displayFontFamily: c.displayFontFamily,
      bubbleFontFamily: c.bubbleFontFamily,
      cardRadius: c.cardRadius,
      buttonRadius: c.buttonRadius,
      bubbleBorderWidth: c.bubbleBorderWidth,
      backgroundImagePath: c.backgroundImagePath,
      backgroundOpacity: c.backgroundOpacity,
    );
  }

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color bubbleBackground;
  final Color bubbleBorder;
  final Color bubbleText;
  final String uiFontFamily;
  final String displayFontFamily;
  final String bubbleFontFamily;
  final double cardRadius;
  final double buttonRadius;
  final double bubbleBorderWidth;
  final String? backgroundImagePath;
  final double backgroundOpacity;

  @override
  RedawnThemeTokens copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? bubbleBackground,
    Color? bubbleBorder,
    Color? bubbleText,
    String? uiFontFamily,
    String? displayFontFamily,
    String? bubbleFontFamily,
    double? cardRadius,
    double? buttonRadius,
    double? bubbleBorderWidth,
    String? backgroundImagePath,
    double? backgroundOpacity,
  }) {
    return RedawnThemeTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      bubbleBackground: bubbleBackground ?? this.bubbleBackground,
      bubbleBorder: bubbleBorder ?? this.bubbleBorder,
      bubbleText: bubbleText ?? this.bubbleText,
      uiFontFamily: uiFontFamily ?? this.uiFontFamily,
      displayFontFamily: displayFontFamily ?? this.displayFontFamily,
      bubbleFontFamily: bubbleFontFamily ?? this.bubbleFontFamily,
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      bubbleBorderWidth: bubbleBorderWidth ?? this.bubbleBorderWidth,
      backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
    );
  }

  @override
  RedawnThemeTokens lerp(ThemeExtension<RedawnThemeTokens>? other, double t) {
    if (other is! RedawnThemeTokens) return this;
    return RedawnThemeTokens(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      bubbleBackground:
          Color.lerp(bubbleBackground, other.bubbleBackground, t)!,
      bubbleBorder: Color.lerp(bubbleBorder, other.bubbleBorder, t)!,
      bubbleText: Color.lerp(bubbleText, other.bubbleText, t)!,
      uiFontFamily: t < 0.5 ? uiFontFamily : other.uiFontFamily,
      displayFontFamily: t < 0.5 ? displayFontFamily : other.displayFontFamily,
      bubbleFontFamily: t < 0.5 ? bubbleFontFamily : other.bubbleFontFamily,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      buttonRadius: buttonRadius + (other.buttonRadius - buttonRadius) * t,
      bubbleBorderWidth:
          bubbleBorderWidth + (other.bubbleBorderWidth - bubbleBorderWidth) * t,
      backgroundImagePath:
          t < 0.5 ? backgroundImagePath : other.backgroundImagePath,
      backgroundOpacity:
          backgroundOpacity + (other.backgroundOpacity - backgroundOpacity) * t,
    );
  }
}

extension RedawnThemeContext on BuildContext {
  RedawnThemeTokens get redawn =>
      Theme.of(this).extension<RedawnThemeTokens>()!;
}

ThemeData buildRedawnThemeData(RedawnThemeConfig config) {
  final tokens = RedawnThemeTokens.fromConfig(config);
  final brightness = config.isDark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: tokens.primary,
    onPrimary: tokens.onPrimary,
    secondary: tokens.secondary,
    onSecondary: tokens.onPrimary,
    error: const Color(0xFFD16666),
    onError: Colors.white,
    surface: tokens.surface,
    onSurface: tokens.textPrimary,
    surfaceContainerHighest: tokens.surfaceVariant,
    onSurfaceVariant: tokens.textSecondary,
    outlineVariant: tokens.textSecondary.withValues(alpha: 0.22),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: tokens.background,
    fontFamily: tokens.uiFontFamily,
    extensions: [tokens],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: tokens.textPrimary,
      titleTextStyle: TextStyle(
        fontFamily: tokens.displayFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: tokens.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: tokens.surface.withValues(alpha: config.isDark ? 0.62 : 0.72),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.cardRadius + 4),
        side: BorderSide(
          color: config.isDark
              ? Colors.white.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.82),
          width: 1.2,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tokens.surface.withValues(alpha: config.isDark ? 0.92 : 0.95),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      showDragHandle: true,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.surface.withValues(alpha: config.isDark ? 0.92 : 0.96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(99),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: TextStyle(
          fontFamily: tokens.uiFontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.textPrimary,
        side: BorderSide(
          color: config.isDark
              ? Colors.white.withValues(alpha: 0.25)
              : tokens.textSecondary.withValues(alpha: 0.28),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(99),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: config.isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.white.withValues(alpha: 0.68),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: config.isDark
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.85),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: config.isDark
              ? Colors.white.withValues(alpha: 0.14)
              : tokens.textSecondary.withValues(alpha: 0.14),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: tokens.primary,
      foregroundColor: tokens.onPrimary,
      shape: const StadiumBorder(),
      elevation: 4,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: tokens.surface,
      indicatorColor: tokens.primary.withValues(alpha: 0.16),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: tokens.uiFontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: tokens.textPrimary,
        ),
      ),
    ),
  );
}
