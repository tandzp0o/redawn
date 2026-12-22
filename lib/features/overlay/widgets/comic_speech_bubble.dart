import 'package:material_ui/material_ui.dart';

enum BubbleTailSide { left, right }

/// Translucent iPhone Liquid Glass / Manga speech bubble with directional tail
/// pointing toward the companion Pet.
///
/// Automatically renders a crisp inked manga border when [borderWidth] >= 2.1
/// (e.g. `manga_minimal` theme) or a luminous frosted iPhone glass bubble on
/// cozy & glass themes.
class ComicSpeechBubble extends StatelessWidget {
  const ComicSpeechBubble({
    super.key,
    required this.text,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.accentColor,
    this.borderWidth = 1.8,
    this.fontFamily = 'PatrickHand',
    this.tailSide = BubbleTailSide.right,
    this.microActionLabel,
    this.onMicroAction,
    this.onLove,
    this.onSpeak,
    this.onStop,
    this.onMenu,
    this.onDismiss,
    this.isLoved = false,
    this.isSpeaking = false,
    this.glassMode = true,
    this.voiceBadgeLabel,
    this.maxWidth = 246,
  });

  final String text;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final Color accentColor;
  final double borderWidth;
  final String fontFamily;
  final BubbleTailSide tailSide;
  final String? microActionLabel;
  final VoidCallback? onMicroAction;
  final VoidCallback? onLove;
  final VoidCallback? onSpeak;
  final VoidCallback? onStop;
  final VoidCallback? onMenu;
  final VoidCallback? onDismiss;
  final bool isLoved;
  final bool isSpeaking;
  final bool glassMode;
  final String? voiceBadgeLabel;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final horizontalPad = tailSide == BubbleTailSide.left
        ? const EdgeInsets.fromLTRB(23, 12, 14, 10)
        : const EdgeInsets.fromLTRB(14, 12, 23, 10);

    final useGlass = glassMode && borderWidth < 2.25;
    final hasActions = microActionLabel != null ||
        onLove != null ||
        onSpeak != null ||
        onStop != null ||
        onMenu != null ||
        onDismiss != null;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, minWidth: 132),
      child: CustomPaint(
        painter: _ComicBubblePainter(
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          accentColor: accentColor,
          borderWidth: borderWidth,
          tailSide: tailSide,
          useGlass: useGlass,
        ),
        child: Padding(
          padding: horizontalPad,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (voiceBadgeLabel != null && voiceBadgeLabel!.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: isSpeaking ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: accentColor.withValues(alpha: isSpeaking ? 0.55 : 0.28),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSpeaking
                            ? Icons.graphic_eq_rounded
                            : Icons.lock_outline_rounded,
                        size: 11,
                        color: accentColor,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          voiceBadgeLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.2,
                            fontWeight: FontWeight.w700,
                            color: textColor.withValues(alpha: 0.82),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Text(
                text,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 16.0,
                  height: 1.32,
                  color: textColor,
                ),
              ),
              if (hasActions) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (microActionLabel != null && onMicroAction != null)
                      InkWell(
                        onTap: onMicroAction,
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4.5,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.48),
                              width: 0.9,
                            ),
                          ),
                          child: Text(
                            microActionLabel!,
                            style: TextStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                      ),
                    if (onLove != null)
                      _BubbleIconBtn(
                        icon: isLoved ? Icons.favorite : Icons.favorite_border,
                        color: isLoved
                            ? accentColor
                            : textColor.withValues(alpha: 0.65),
                        onTap: onLove!,
                      ),
                    if (isSpeaking && onStop != null)
                      _BubbleIconBtn(
                        icon: Icons.stop_circle_rounded,
                        color: accentColor,
                        onTap: onStop!,
                      )
                    else if (onSpeak != null)
                      _BubbleIconBtn(
                        icon: Icons.volume_up_rounded,
                        color: isSpeaking
                            ? accentColor
                            : textColor.withValues(alpha: 0.72),
                        onTap: onSpeak!,
                      ),
                    if (onMenu != null)
                      _BubbleIconBtn(
                        icon: Icons.grid_view_rounded,
                        color: textColor.withValues(alpha: 0.70),
                        onTap: onMenu!,
                      ),
                    if (onDismiss != null)
                      _BubbleIconBtn(
                        icon: Icons.close_rounded,
                        color: textColor.withValues(alpha: 0.56),
                        onTap: onDismiss!,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BubbleIconBtn extends StatelessWidget {
  const _BubbleIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}

class _ComicBubblePainter extends CustomPainter {
  const _ComicBubblePainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.accentColor,
    required this.borderWidth,
    required this.tailSide,
    required this.useGlass,
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color accentColor;
  final double borderWidth;
  final BubbleTailSide tailSide;
  final bool useGlass;

  @override
  void paint(Canvas canvas, Size size) {
    const tailW = 12.0;
    const radius = 22.0;

    final left = tailSide == BubbleTailSide.left ? tailW : 0.0;
    final right =
        tailSide == BubbleTailSide.right ? size.width - tailW : size.width;
    final bodyWidth = (right - left).clamp(24.0, size.width);
    final bodyHeight = size.height;
    final isDark = backgroundColor.computeLuminance() < 0.32;

    final path = Path();
    final tailY = (bodyHeight * 0.62).clamp(24.0, bodyHeight - 16.0);

    if (tailSide == BubbleTailSide.right) {
      path.moveTo(left + radius, 0);
      path.lineTo(right - radius, 0);
      path.quadraticBezierTo(right, 0, right, radius);
      path.lineTo(right, tailY - 8);
      path.quadraticBezierTo(
          right + tailW * 0.55, tailY + 2, size.width, tailY + 6);
      path.quadraticBezierTo(
          right + tailW * 0.4, tailY + 10, right, tailY + 10);
      path.lineTo(right, bodyHeight - radius);
      path.quadraticBezierTo(right, bodyHeight, right - radius, bodyHeight);
      path.lineTo(left + radius, bodyHeight);
      path.quadraticBezierTo(left, bodyHeight, left, bodyHeight - radius);
      path.lineTo(left, radius);
      path.quadraticBezierTo(left, 0, left + radius, 0);
    } else {
      path.moveTo(left + radius, 0);
      path.lineTo(right - radius, 0);
      path.quadraticBezierTo(right, 0, right, radius);
      path.lineTo(right, bodyHeight - radius);
      path.quadraticBezierTo(right, bodyHeight, right - radius, bodyHeight);
      path.lineTo(left + radius, bodyHeight);
      path.quadraticBezierTo(left, bodyHeight, left, bodyHeight - radius);
      path.lineTo(left, tailY + 10);
      path.quadraticBezierTo(left - tailW * 0.4, tailY + 10, 0, tailY + 6);
      path.quadraticBezierTo(left - tailW * 0.55, tailY + 2, left, tailY - 8);
      path.lineTo(left, radius);
      path.quadraticBezierTo(left, 0, left + radius, 0);
    }
    path.close();

    // Ambient soft shadow
    final shadowPaint = Paint()
      ..color = useGlass
          ? Colors.black.withValues(alpha: isDark ? 0.34 : 0.10)
          : borderColor.withValues(alpha: 0.16)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, useGlass ? 10 : 4);
    canvas.save();
    canvas.translate(useGlass ? 0 : 1.5, useGlass ? 4.5 : 2.5);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    if (useGlass) {
      final rect = Offset.zero & size;
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  backgroundColor.withValues(alpha: 0.88),
                  Color.lerp(backgroundColor, accentColor, 0.12)!
                      .withValues(alpha: 0.78),
                ]
              : [
                  Colors.white.withValues(alpha: 0.92),
                  backgroundColor.withValues(alpha: 0.84),
                ],
        ).createShader(rect);
      canvas.drawPath(path, fillPaint);

      // Luminous top inner gloss sheen (iPhone Liquid Glass signature highlight)
      canvas.save();
      canvas.clipPath(path);
      final glossRect = Rect.fromLTWH(left, 0, bodyWidth, bodyHeight * 0.45);
      final glossPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.22 : 0.65),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(glossRect);
      canvas.drawRect(glossRect, glossPaint);
      canvas.restore();

      // Specular gradient rim stroke
      final rimPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.42 : 0.95),
            borderColor.withValues(alpha: isDark ? 0.24 : 0.30),
            accentColor.withValues(alpha: isDark ? 0.30 : 0.26),
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, rimPaint);
    } else {
      final fillPaint = Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      if (bodyWidth > 0) {
        final strokePaint = Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(path, strokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ComicBubblePainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.tailSide != tailSide ||
        oldDelegate.useGlass != useGlass;
  }
}
