import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Soft, tasteful, pure-Flutter vector illustration of the growing baby inside
/// a glowing frosted-glass womb bubble. The baby's scale smoothly grows with
/// [week] (1..40) and gently floats to match AntenatalVault's calm Glass UI.
class BabyGrowthIllustration extends StatefulWidget {
  const BabyGrowthIllustration({
    super.key,
    required this.week,
    this.size = 112,
    this.babyCount = 'Single',
  });

  final int week;
  final double size;
  final String babyCount;

  @override
  State<BabyGrowthIllustration> createState() => _BabyGrowthIllustrationState();
}

class _BabyGrowthIllustrationState extends State<BabyGrowthIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (widget.week / 40.0).clamp(0.12, 1.0);
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _floatCtrl,
        builder: (context, _) {
          final t = _floatCtrl.value;
          final bob = math.sin(t * 2 * math.pi) * 2.8;
          final glowPulse = 0.20 + (math.sin(t * 2 * math.pi) * 0.06);
          return CustomPaint(
            painter: _BabyGrowthPainter(
              progress: progress,
              bob: bob,
              glowPulse: glowPulse,
              isMultiple: widget.babyCount != 'Single',
            ),
          );
        },
      ),
    );
  }
}

class _BabyGrowthPainter extends CustomPainter {
  _BabyGrowthPainter({
    required this.progress,
    required this.bob,
    required this.glowPulse,
    required this.isMultiple,
  });

  final double progress;
  final double bob;
  final double glowPulse;
  final bool isMultiple;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = math.min(cx, cy) - 4;

    // 1. Soft outer ambient halo
    canvas.drawCircle(
      Offset(cx, cy),
      outerR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.rose.withValues(alpha: glowPulse + 0.14),
            AppColors.lavender.withValues(alpha: glowPulse),
            AppColors.mint.withValues(alpha: 0.04),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: outerR)),
    );

    // 2. Frosted outer progress ring track
    final ringRect = Rect.fromCircle(center: Offset(cx, cy), radius: outerR - 3);
    canvas.drawArc(
      ringRect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5,
    );

    // 3. Pregnancy growth progress arc
    canvas.drawArc(
      ringRect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..shader = const SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [AppColors.rose, AppColors.amber, AppColors.mint, AppColors.rose],
        ).createShader(ringRect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5.5,
    );

    // 4. Inner translucent amniotic glass orb
    final orbR = outerR - 12;
    canvas.drawCircle(
      Offset(cx, cy),
      orbR,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.28),
            AppColors.rose.withValues(alpha: 0.20),
            AppColors.lavender.withValues(alpha: 0.18),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: orbR)),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      orbR,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // 5. Specular glass reflection highlight
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: orbR - 5),
      -math.pi * 0.85,
      math.pi * 0.42,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.4,
    );

    // 6. Growing sleeping baby silhouette inside the bubble
    final babyScale = 0.56 + (progress * 0.56);
    if (isMultiple) {
      _drawBaby(canvas, Offset(cx - 10, cy + 1 + bob * 0.8), babyScale * 0.72, -0.18);
      _drawBaby(canvas, Offset(cx + 10, cy + 3 - bob * 0.7), babyScale * 0.68, 0.22);
    } else {
      _drawBaby(canvas, Offset(cx, cy + 2 + bob), babyScale, -0.06);
    }
  }

  void _drawBaby(Canvas canvas, Offset center, double scale, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);

    final skin = Paint()..color = const Color(0xFFFFEDE6);
    final skinShade = Paint()..color = const Color(0xFFF6D5C9);
    final cheek = Paint()..color = const Color(0xAAF29DB3);
    final eyeLine = Paint()
      ..color = const Color(0xFF5D4652)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // Tiny curled body (fetal posture)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-2, 10), width: 22, height: 17),
      skin,
    );
    // Soft curled legs
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(7, 15), width: 13, height: 9),
      skinShade,
    );
    // Tiny resting arm hugging chest
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(6, 7), width: 10, height: 7),
      skin,
    );
    // Baby head
    canvas.drawCircle(const Offset(-4, -5), 11.5, skin);
    // Soft tuft curl on head
    final curl = Path()
      ..moveTo(-7, -16)
      ..quadraticBezierTo(-3, -20, 0, -15);
    canvas.drawPath(curl, eyeLine);
    // Peaceful closed eye
    final eye = Path()
      ..moveTo(-1, -6)
      ..quadraticBezierTo(2.5, -3.5, 5.5, -6);
    canvas.drawPath(eye, eyeLine);
    // Rosy baby cheek
    canvas.drawCircle(const Offset(3, -1), 2.7, cheek);
    // Tiny serene smile
    final smile = Path()
      ..moveTo(0.5, 0.5)
      ..quadraticBezierTo(3, 2.5, 5, 0.2);
    canvas.drawPath(smile, eyeLine);

    // Warm tiny heart beside the baby
    const hx = 13.0;
    const hy = -10.0;
    const hs = 4.2;
    final heart = Path()
      ..moveTo(hx, hy + hs * 0.5)
      ..cubicTo(hx - hs, hy, hx - hs, hy - hs * 0.9, hx, hy - hs * 0.3)
      ..cubicTo(hx + hs, hy - hs * 0.9, hx + hs, hy, hx, hy + hs * 0.5)
      ..close();
    canvas.drawPath(heart, Paint()..color = AppColors.rose);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BabyGrowthPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.bob != bob ||
        oldDelegate.glowPulse != glowPulse ||
        oldDelegate.isMultiple != isMultiple;
  }
}
