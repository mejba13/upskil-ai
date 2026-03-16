import 'package:flutter/material.dart';
import 'package:upskil_ai/core/theme/app_colors.dart';

/// The Upskil AI logo mark — a stylized upward-pointing chevron
/// merging with an open book shape, symbolizing growth through learning.
///
/// Entirely drawn with [CustomPainter] — no image assets required.
class UpSkilLogoMark extends StatelessWidget {
  const UpSkilLogoMark({
    super.key,
    this.size = 80,
    this.color,
    this.showGlow = false,
  });

  final double size;
  final Color? color;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _LogoMarkPainter(
          color: color,
          showGlow: showGlow,
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  _LogoMarkPainter({this.color, this.showGlow = false});

  final Color? color;
  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // ── Glow effect behind the mark ──
    if (showGlow) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            (color ?? AppColors.primary).withValues(alpha: 0.25),
            (color ?? AppColors.primary).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(
          center: Offset(cx, h * 0.45),
          radius: w * 0.7,
        ));
      canvas.drawCircle(Offset(cx, h * 0.45), w * 0.7, glowPaint);
    }

    // ── Main upward chevron / arrow ──
    final mainGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: color != null
          ? [color!, color!]
          : [const Color(0xFFF59456), const Color(0xFFE8722A)],
    );

    final arrowPaint = Paint()
      ..shader = mainGradient
          .createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // The main upward arrow shape
    final arrowPath = Path();
    // Tip of the arrow (top center)
    arrowPath.moveTo(cx, h * 0.08);
    // Right side of arrow head
    arrowPath.lineTo(w * 0.82, h * 0.42);
    // Inner right notch
    arrowPath.lineTo(w * 0.62, h * 0.42);
    // Right leg goes down
    arrowPath.lineTo(w * 0.62, h * 0.78);
    // Bottom right corner with a slight curve
    arrowPath.quadraticBezierTo(w * 0.62, h * 0.85, w * 0.56, h * 0.85);
    // Bottom center gap (the "book" opening)
    arrowPath.lineTo(cx + w * 0.02, h * 0.85);
    arrowPath.lineTo(cx + w * 0.02, h * 0.42);
    arrowPath.lineTo(cx, h * 0.36);

    canvas.drawPath(arrowPath, arrowPaint);

    // Mirror for left side
    final leftPath = Path();
    leftPath.moveTo(cx, h * 0.08);
    leftPath.lineTo(w * 0.18, h * 0.42);
    leftPath.lineTo(w * 0.38, h * 0.42);
    leftPath.lineTo(w * 0.38, h * 0.78);
    leftPath.quadraticBezierTo(w * 0.38, h * 0.85, w * 0.44, h * 0.85);
    leftPath.lineTo(cx - w * 0.02, h * 0.85);
    leftPath.lineTo(cx - w * 0.02, h * 0.42);
    leftPath.lineTo(cx, h * 0.36);

    // Left side uses a slightly lighter shade for depth
    final leftGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: color != null
          ? [color!.withValues(alpha: 0.85), color!.withValues(alpha: 0.7)]
          : [const Color(0xFF8B7FF0), const Color(0xFF6B5CE7)],
    );

    final leftPaint = Paint()
      ..shader = leftGradient
          .createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    canvas.drawPath(leftPath, leftPaint);

    // ── Gold accent dot (the "AI" spark) ──
    final dotPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(cx, h * 0.94),
      w * 0.04,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.showGlow != showGlow;
}

/// The Upskil AI logo mark with animated shimmer sweep effect.
class UpSkilLogoMarkAnimated extends StatefulWidget {
  const UpSkilLogoMarkAnimated({
    super.key,
    this.size = 80,
    this.shimmerDuration = const Duration(milliseconds: 1800),
    this.shimmerDelay = const Duration(milliseconds: 600),
  });

  final double size;
  final Duration shimmerDuration;
  final Duration shimmerDelay;

  @override
  State<UpSkilLogoMarkAnimated> createState() =>
      _UpSkilLogoMarkAnimatedState();
}

class _UpSkilLogoMarkAnimatedState extends State<UpSkilLogoMarkAnimated>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: widget.shimmerDuration,
    );
    Future.delayed(widget.shimmerDelay, () {
      if (mounted) _shimmerCtrl.forward();
    });
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerCtrl,
      builder: (_, __) {
        return ShaderMask(
          shaderCallback: (bounds) {
            final progress = _shimmerCtrl.value;
            final sweepX = -0.3 + (progress * 1.6);
            return LinearGradient(
              begin: Alignment(sweepX - 0.3, -0.3),
              end: Alignment(sweepX + 0.3, 0.3),
              colors: const [
                Colors.white,
                Color(0x80FFFFFF),
                Colors.white,
              ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcIn,
          child: UpSkilLogoMark(
            size: widget.size,
            color: Colors.white,
            showGlow: true,
          ),
        );
      },
    );
  }
}

/// Full Upskil AI logo with mark + wordmark.
class UpSkilLogoFull extends StatelessWidget {
  const UpSkilLogoFull({
    super.key,
    this.markSize = 48,
    this.textColor,
    this.fontSize = 28,
  });

  final double markSize;
  final Color? textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        UpSkilLogoMark(size: markSize),
        SizedBox(width: markSize * 0.2),
        _Wordmark(
          color: textColor ?? AppColors.textPrimary,
          fontSize: fontSize,
        ),
      ],
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({
    required this.color,
    required this.fontSize,
  });

  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'UPSKIL',
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 2.0,
            ),
          ),
          TextSpan(
            text: ' AI',
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: fontSize * 0.75,
              fontWeight: FontWeight.w400,
              color: color.withValues(alpha: 0.5),
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
