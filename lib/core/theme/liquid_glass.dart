import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';

/// Ambient luminous gradient backdrop with soft cozy color orbs so
/// iPhone Liquid Glass bubbles visibly refract soft depth underneath.
class LiquidGlassBackdrop extends StatelessWidget {
  const LiquidGlassBackdrop({
    super.key,
    required this.child,
    this.isDark,
  });

  final Widget child;
  final bool? isDark;

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final dark = isDark ?? Theme.of(context).brightness == Brightness.dark;
    final baseColor = t.background;
    final orb1 = t.primary.withValues(alpha: dark ? 0.24 : 0.20);
    final orb2 = t.secondary.withValues(alpha: dark ? 0.20 : 0.22);
    final orb3 = Color.lerp(t.primary, t.secondary, 0.55)!
        .withValues(alpha: dark ? 0.14 : 0.15);

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [
                      Color.lerp(baseColor, const Color(0xFF282330), 0.35)!,
                      baseColor,
                      Color.lerp(baseColor, const Color(0xFF171E24), 0.45)!,
                    ]
                  : [
                      Color.lerp(baseColor, Colors.white, 0.38)!,
                      baseColor,
                      Color.lerp(baseColor, t.surfaceVariant, 0.65)!,
                    ],
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -60,
          child: _AmbientOrb(size: 270, color: orb1),
        ),
        Positioned(
          top: 220,
          left: -100,
          child: _AmbientOrb(size: 260, color: orb2),
        ),
        Positioned(
          bottom: -80,
          right: -30,
          child: _AmbientOrb(size: 250, color: orb3),
        ),
        child,
      ],
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.72],
          ),
        ),
      ),
    );
  }
}

/// Iconic iPhone Liquid Glass bubble container.
///
/// Set [enableBlur] to `true` ONLY on floating chrome (bottom nav dock, hero
/// card, bottom sheets, dialogs, overlay menus) and keep `false` on repeating
/// list rows so scrolling stays buttery-smooth 60/120fps on all Android devices.
class GlassBubbleSurface extends StatelessWidget {
  const GlassBubbleSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.enableBlur = false,
    this.blurSigma = 16.0,
    this.tintColor,
    this.opacity,
    this.highlighted = false,
    this.highlightColor,
    this.borderWidth = 1.25,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final bool enableBlur;
  final double blurSigma;
  final Color? tintColor;
  final double? opacity;
  final bool highlighted;
  final Color? highlightColor;
  final double borderWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<RedawnThemeTokens>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? ((t?.cardRadius ?? 20.0) + 4);
    final accent = highlightColor ?? t?.primary ?? const Color(0xFFD97B59);
    final baseTint =
        tintColor ?? (dark ? (t?.surface ?? const Color(0xFF1F242D)) : Colors.white);
    final fillAlpha = opacity ?? (dark ? 0.54 : 0.68);
    final shadowBase = t?.textPrimary ?? const Color(0xFF1A2230);

    final innerContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            if (highlighted)
              Color.lerp(baseTint, accent, 0.16)!
                  .withValues(alpha: (fillAlpha + 0.12).clamp(0.0, 0.94))
            else
              Color.lerp(baseTint, Colors.white, dark ? 0.08 : 0.35)!
                  .withValues(alpha: (fillAlpha + 0.08).clamp(0.0, 0.92)),
            baseTint.withValues(alpha: fillAlpha),
            if (highlighted)
              Color.lerp(baseTint, accent, 0.10)!
                  .withValues(alpha: (fillAlpha - 0.04).clamp(0.0, 0.90))
            else
              baseTint.withValues(alpha: (fillAlpha - 0.08).clamp(0.0, 0.88)),
          ],
        ),
        border: Border.all(
          color: highlighted
              ? accent.withValues(alpha: dark ? 0.72 : 0.62)
              : (dark
                  ? Colors.white.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.85)),
          width: highlighted ? 1.8 : borderWidth,
        ),
      ),
      child: Stack(
        children: [
          // Subtle curved top specular glass sheen
          Positioned(
            top: 0,
            left: radius * 0.6,
            right: radius * 0.6,
            height: 1.4,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.0),
                      Colors.white.withValues(alpha: dark ? 0.30 : 0.78),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: enableBlur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: innerContent,
            )
          : innerContent,
    );

    final withShadow = Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: (highlighted ? accent : (dark ? Colors.black : shadowBase))
                .withValues(alpha: dark ? 0.26 : 0.09),
            blurRadius: enableBlur ? 22 : 14,
            spreadRadius: -2,
            offset: const Offset(0, 7),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: dark ? 0.05 : 0.45),
            blurRadius: 1,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              child: InkWell(
                borderRadius: BorderRadius.circular(radius),
                onTap: onTap,
                child: clipped,
              ),
            )
          : clipped,
    );

    return withShadow;
  }
}

/// Capsule translucent glass pill badge.
class GlassPillBadge extends StatelessWidget {
  const GlassPillBadge({
    super.key,
    required this.child,
    this.tintColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final Color? tintColor;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = tintColor ??
        (dark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.65));
    final rim = borderColor ??
        (dark
            ? Colors.white.withValues(alpha: 0.20)
            : Colors.white.withValues(alpha: 0.90));

    final pill = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: rim, width: 1.0),
      ),
      child: child,
    );

    if (onTap == null) return pill;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: pill,
      ),
    );
  }
}

class GlassNavItem {
  const GlassNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Floating iPhone Liquid Glass pill bottom navigation bar.
class GlassFloatingNavBar extends StatelessWidget {
  const GlassFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  static const double barHeight = 66.0;

  /// True when the shell displays a left desktop navigation rail instead of the
  /// floating bottom bar (Windows / wide tablet layouts).
  static bool usesDesktopRail(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= 860;
  }

  /// Exact bottom offset so a screen's [FloatingActionButton] floats cleanly
  /// ABOVE the 4-tab glass dock on both gesture & 3-button Android phones.
  static EdgeInsets fabMarginFor(BuildContext context) {
    if (usesDesktopRail(context)) {
      return const EdgeInsets.only(bottom: 12);
    }
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final dockBottom = bottomInset > 0 ? bottomInset : 12.0;
    return EdgeInsets.only(bottom: barHeight + dockBottom + 10.0);
  }

  /// Dynamic scroll bottom padding so the final cards/buttons on every tab
  /// scroll completely clear of the floating 4-tab bar (and optional FAB).
  static double clearanceFor(BuildContext context, {bool withFab = false}) {
    if (usesDesktopRail(context)) {
      return withFab ? 96.0 : 36.0;
    }
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final dockBottom = bottomInset > 0 ? bottomInset : 12.0;
    return barHeight + dockBottom + (withFab ? 96.0 : 34.0);
  }

  final int currentIndex;
  final List<GlassNavItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset : 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? [
                        Colors.white.withValues(alpha: 0.16),
                        t.surface.withValues(alpha: 0.72),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.80),
                        Colors.white.withValues(alpha: 0.54),
                      ],
              ),
              border: Border.all(
                color: dark
                    ? Colors.white.withValues(alpha: 0.24)
                    : Colors.white.withValues(alpha: 0.92),
                width: 1.35,
              ),
              boxShadow: [
                BoxShadow(
                  color: (dark ? Colors.black : t.textPrimary)
                      .withValues(alpha: dark ? 0.35 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: List.generate(items.length, (idx) {
                final item = items[idx];
                final active = idx == currentIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: active
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  t.primary.withValues(alpha: dark ? 0.34 : 0.22),
                                  t.primary.withValues(alpha: dark ? 0.20 : 0.12),
                                ],
                              )
                            : null,
                        border: active
                            ? Border.all(
                                color: t.primary.withValues(alpha: 0.35),
                                width: 1.0,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            active ? item.activeIcon : item.icon,
                            size: 21,
                            color: active ? t.primary : t.textSecondary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w600,
                              color: active ? t.primary : t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
