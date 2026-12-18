import 'package:material_ui/material_ui.dart';

enum BubbleTailSide { left, right }

/// Hand-drawn manga/comic speech bubble with directional tail pointing at Pet.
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
    this.onMenu,
    this.onDismiss,
    this.isLoved = false,
    this.maxWidth = 240,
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
  final VoidCallback? onMenu;
  final VoidCallback? onDismiss;
  final bool isLoved;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final horizontalPad = tailSide == BubbleTailSide.left
        ? const EdgeInsets.fromLTRB(22, 12, 14, 10)
        : const EdgeInsets.fromLTRB(14, 12, 22, 10);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, minWidth: 130),
      child: CustomPaint(
        painter: _ComicBubblePainter(
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          borderWidth: borderWidth,
          tailSide: tailSide,
        ),
        child: Padding(
          padding: horizontalPad,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 16.5,
                  height: 1.28,
                  color: textColor,
                ),
              ),
              if (microActionLabel != null ||
                  onLove != null ||
                  onSpeak != null ||
                  onMenu != null ||
                  onDismiss != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (microActionLabel != null && onMicroAction != null)
                      InkWell(
                        onTap: onMicroAction,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.45),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            microActionLabel!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ),
                      ),
                    if (onLove != null)
                      InkWell(
                        onTap: onLove,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 3,
                          ),
                          child: Icon(
                            isLoved ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color: isLoved ? accentColor : textColor.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    if (onSpeak != null)
                      InkWell(
                        onTap: onSpeak,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 3,
                          ),
                          child: Icon(
                            Icons.volume_up_rounded,
                            size: 16,
                            color: textColor.withValues(alpha: 0.68),
                          ),
                        ),
                      ),
                    if (onMenu != null)
                      InkWell(
                        onTap: onMenu,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 3,
                          ),
                          child: Icon(
                            Icons.grid_view_rounded,
                            size: 16,
                            color: textColor.withValues(alpha: 0.68),
                          ),
                        ),
                      ),
                    if (onDismiss != null)
                      InkWell(
                        onTap: onDismiss,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 3,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: textColor.withValues(alpha: 0.55),
                          ),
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
  }
}

class _ComicBubblePainter extends CustomPainter {
  const _ComicBubblePainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.borderWidth,
    required this.tailSide,
  });

  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final BubbleTailSide tailSide;

  @override
  void paint(Canvas canvas, Size size) {
    const tailW = 12.0;
    const radius = 20.0;

    final left = tailSide == BubbleTailSide.left ? tailW : 0.0;
    final right = tailSide == BubbleTailSide.right ? size.width - tailW : size.width;
    final bodyWidth = (right - left).clamp(24.0, size.width);
    final bodyHeight = size.height;

    final path = Path();
    final tailY = (bodyHeight * 0.62).clamp(22.0, bodyHeight - 16.0);

    if (tailSide == BubbleTailSide.right) {
      path.moveTo(left + radius, 0);
      path.lineTo(right - radius, 0);
      path.quadraticBezierTo(right, 0, right, radius);
      path.lineTo(right, tailY - 8);
      // Curved manga tail pointing right-downward
      path.quadraticBezierTo(right + tailW * 0.55, tailY + 2, size.width, tailY + 6);
      path.quadraticBezierTo(right + tailW * 0.4, tailY + 10, right, tailY + 10);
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
      // Curved manga tail pointing left-downward
      path.quadraticBezierTo(left - tailW * 0.4, tailY + 10, 0, tailY + 6);
      path.quadraticBezierTo(left - tailW * 0.55, tailY + 2, left, tailY - 8);
      path.lineTo(left, radius);
      path.quadraticBezierTo(left, 0, left + radius, 0);
    }
    path.close();

    // Soft comic drop shadow
    final shadowPaint = Paint()
      ..color = borderColor.withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.save();
    canvas.translate(1.5, 2.5);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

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

  @override
  bool shouldRepaint(covariant _ComicBubblePainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.tailSide != tailSide;
  }
}
