import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'glass_widgets.dart';

/// Adorable vector-drawn cartoon kitten mascot with soft blinking eyes,
/// gentle tail sway, rosy cheeks, and optional floating heart.
/// Used on Sign In / Sign Up, Reminder Pop-Ups, and the Home greeting card.
class CuteCatMascot extends StatefulWidget {
  const CuteCatMascot({
    super.key,
    this.size = 78,
    this.showHeart = true,
  });

  final double size;
  final bool showHeart;

  @override
  State<CuteCatMascot> createState() => _CuteCatMascotState();
}

class _CuteCatMascotState extends State<CuteCatMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value;
          final bob = math.sin(t * 2 * math.pi) * 2.2;
          final tailAngle = math.sin(t * 2 * math.pi) * 0.24;
          // Brief gentle blink around t = 0.86..0.93
          final blink = t > 0.86 && t < 0.93;
          return CustomPaint(
            painter: _CuteCatPainter(
              bob: bob,
              tailAngle: tailAngle,
              blink: blink,
              showHeart: widget.showHeart,
              heartFloat: math.sin(t * 2 * math.pi) * 3.0,
            ),
          );
        },
      ),
    );
  }
}

class _CuteCatPainter extends CustomPainter {
  _CuteCatPainter({
    required this.bob,
    required this.tailAngle,
    required this.blink,
    required this.showHeart,
    required this.heartFloat,
  });

  final double bob;
  final double tailAngle;
  final bool blink;
  final bool showHeart;
  final double heartFloat;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final fur = Paint()..color = const Color(0xFFFFF6F0);
    final furShadow = Paint()..color = const Color(0xFFF3DDD6);
    final innerEar = Paint()..color = const Color(0xFFF4A9BC);
    final blush = Paint()..color = const Color(0x99F39DB4);
    final eyePaint = Paint()..color = const Color(0xFF332A38);
    final shine = Paint()..color = Colors.white;
    final line = Paint()
      ..color = const Color(0xFF493D4F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.025
      ..strokeCap = StrokeCap.round;

    // Gentle wagging tail
    canvas.save();
    canvas.translate(s * 0.72, s * 0.72 + bob * 0.5);
    canvas.rotate(tailAngle);
    final tailPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(s * 0.22, -s * 0.10, s * 0.16, -s * 0.30);
    final tailPaint = Paint()
      ..color = const Color(0xFFFFF6F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.10
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(tailPath, tailPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(0, bob);

    // Chubby seated body
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.50, s * 0.74),
        width: s * 0.50,
        height: s * 0.40,
      ),
      fur,
    );
    // Soft tummy patch
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.50, s * 0.76),
        width: s * 0.28,
        height: s * 0.22,
      ),
      furShadow,
    );

    // Ears (outer)
    final leftEar = Path()
      ..moveTo(s * 0.27, s * 0.38)
      ..lineTo(s * 0.22, s * 0.13)
      ..lineTo(s * 0.43, s * 0.26)
      ..close();
    final rightEar = Path()
      ..moveTo(s * 0.73, s * 0.38)
      ..lineTo(s * 0.78, s * 0.13)
      ..lineTo(s * 0.57, s * 0.26)
      ..close();
    canvas.drawPath(leftEar, fur);
    canvas.drawPath(rightEar, fur);

    // Ears (inner rose)
    final leftInner = Path()
      ..moveTo(s * 0.29, s * 0.34)
      ..lineTo(s * 0.26, s * 0.19)
      ..lineTo(s * 0.39, s * 0.28)
      ..close();
    final rightInner = Path()
      ..moveTo(s * 0.71, s * 0.34)
      ..lineTo(s * 0.74, s * 0.19)
      ..lineTo(s * 0.61, s * 0.28)
      ..close();
    canvas.drawPath(leftInner, innerEar);
    canvas.drawPath(rightInner, innerEar);

    // Round kitten head
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.50, s * 0.44),
        width: s * 0.58,
        height: s * 0.46,
      ),
      fur,
    );

    // Rosy cheeks
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.33, s * 0.51),
        width: s * 0.12,
        height: s * 0.065,
      ),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.67, s * 0.51),
        width: s * 0.12,
        height: s * 0.065,
      ),
      blush,
    );

    // Eyes (blinking or sparkling)
    if (blink) {
      final l = Path()
        ..moveTo(s * 0.34, s * 0.43)
        ..quadraticBezierTo(s * 0.39, s * 0.47, s * 0.44, s * 0.43);
      final r = Path()
        ..moveTo(s * 0.56, s * 0.43)
        ..quadraticBezierTo(s * 0.61, s * 0.47, s * 0.66, s * 0.43);
      canvas.drawPath(l, line);
      canvas.drawPath(r, line);
    } else {
      canvas.drawCircle(Offset(s * 0.39, s * 0.43), s * 0.052, eyePaint);
      canvas.drawCircle(Offset(s * 0.61, s * 0.43), s * 0.052, eyePaint);
      canvas.drawCircle(Offset(s * 0.375, s * 0.415), s * 0.019, shine);
      canvas.drawCircle(Offset(s * 0.595, s * 0.415), s * 0.019, shine);
    }

    // Nose & sweet smile
    final nose = Path()
      ..moveTo(s * 0.475, s * 0.49)
      ..lineTo(s * 0.525, s * 0.49)
      ..lineTo(s * 0.50, s * 0.52)
      ..close();
    canvas.drawPath(nose, innerEar);

    final smile = Path()
      ..moveTo(s * 0.455, s * 0.535)
      ..quadraticBezierTo(s * 0.48, s * 0.565, s * 0.50, s * 0.525)
      ..quadraticBezierTo(s * 0.52, s * 0.565, s * 0.545, s * 0.535);
    canvas.drawPath(smile, line);

    // Tiny paws
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.39, s * 0.89), width: s * 0.14, height: s * 0.09),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.61, s * 0.89), width: s * 0.14, height: s * 0.09),
      fur,
    );

    canvas.restore();

    // Soft floating pastel heart
    if (showHeart) {
      final hx = s * 0.82;
      final hy = s * 0.22 + heartFloat;
      final hs = s * 0.085;
      final heart = Path()
        ..moveTo(hx, hy + hs * 0.5)
        ..cubicTo(hx - hs, hy, hx - hs, hy - hs * 0.9, hx, hy - hs * 0.3)
        ..cubicTo(hx + hs, hy - hs * 0.9, hx + hs, hy, hx, hy + hs * 0.5)
        ..close();
      canvas.drawPath(heart, Paint()..color = AppColors.rose);
    }
  }

  @override
  bool shouldRepaint(covariant _CuteCatPainter oldDelegate) {
    return oldDelegate.bob != bob ||
        oldDelegate.tailAngle != tailAngle ||
        oldDelegate.blink != blink ||
        oldDelegate.heartFloat != heartFloat;
  }
}

/// Cute side-walking cartoon kitten loader with swinging paws and fading paw prints.
class WalkingCatLoader extends StatefulWidget {
  const WalkingCatLoader({super.key, this.width = 160, this.height = 96});

  final double width;
  final double height;

  @override
  State<WalkingCatLoader> createState() => _WalkingCatLoaderState();
}

class _WalkingCatLoaderState extends State<WalkingCatLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _walk;

  @override
  void initState() {
    super.initState();
    _walk = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _walk,
        builder: (context, _) {
          return CustomPaint(
            painter: _WalkingCatPainter(phase: _walk.value),
          );
        },
      ),
    );
  }
}

class _WalkingCatPainter extends CustomPainter {
  _WalkingCatPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fur = Paint()..color = const Color(0xFFFFF6F0);
    final innerEar = Paint()..color = const Color(0xFFF4A9BC);
    final eye = Paint()..color = const Color(0xFF332A38);
    final pawSwing = math.sin(phase * 2 * math.pi) * 8.0;
    final bob = math.sin(phase * 4 * math.pi).abs() * 3.5;

    // Fading trailing paw prints behind the kitten
    for (int i = 0; i < 3; i++) {
      final px = w * (0.14 + i * 0.11) - ((phase * 18) % 18);
      final alpha = (0.18 + i * 0.16).clamp(0.08, 0.55);
      final pawPrint = Paint()..color = AppColors.rose.withValues(alpha: alpha);
      canvas.drawCircle(Offset(px, h * 0.84), 3.6, pawPrint);
      canvas.drawCircle(Offset(px - 3, h * 0.79), 1.6, pawPrint);
      canvas.drawCircle(Offset(px + 3, h * 0.79), 1.6, pawPrint);
    }

    final cx = w * 0.62;
    final cy = h * 0.56 - bob;

    // Tail swaying up
    canvas.save();
    canvas.translate(cx - 28, cy - 2);
    canvas.rotate(math.sin(phase * 2 * math.pi) * 0.25);
    final tail = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-18, -12, -12, -28);
    canvas.drawPath(
      tail,
      Paint()
        ..color = const Color(0xFFFFF6F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Swinging back & front legs
    final legPaint = Paint()
      ..color = const Color(0xFFF3DDD6)
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 18, cy + 12), Offset(cx - 18 - pawSwing, h * 0.83), legPaint);
    canvas.drawLine(Offset(cx + 14, cy + 12), Offset(cx + 14 + pawSwing, h * 0.83), legPaint);

    // Body
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 2), width: 58, height: 30),
      fur,
    );

    // Front foreground legs
    final frontLeg = Paint()
      ..color = const Color(0xFFFFF6F0)
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 12, cy + 12), Offset(cx - 12 + pawSwing, h * 0.85), frontLeg);
    canvas.drawLine(Offset(cx + 20, cy + 12), Offset(cx + 20 - pawSwing, h * 0.85), frontLeg);

    // Head facing right
    final hx = cx + 28;
    final hy = cy - 10;
    final ear = Path()
      ..moveTo(hx - 10, hy - 10)
      ..lineTo(hx - 12, hy - 26)
      ..lineTo(hx + 2, hy - 14)
      ..close();
    final ear2 = Path()
      ..moveTo(hx + 4, hy - 12)
      ..lineTo(hx + 10, hy - 26)
      ..lineTo(hx + 16, hy - 8)
      ..close();
    canvas.drawPath(ear, fur);
    canvas.drawPath(ear2, fur);
    canvas.drawCircle(Offset(hx + 4, hy - 16), 2.5, innerEar);

    canvas.drawOval(
      Rect.fromCenter(center: Offset(hx, hy), width: 34, height: 28),
      fur,
    );
    // Happy eye, cheek & nose
    canvas.drawCircle(Offset(hx + 8, hy - 2), 2.7, eye);
    canvas.drawCircle(Offset(hx + 10, hy + 4), 3.4, Paint()..color = const Color(0x99F39DB4));
    canvas.drawCircle(Offset(hx + 15, hy + 1), 2.2, innerEar);
  }

  @override
  bool shouldRepaint(covariant _WalkingCatPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}

/// Interactive frosted-glass kitten encouragement card on the Home screen.
class CatComfortBanner extends StatefulWidget {
  const CatComfortBanner({super.key, required this.motherFirstName});

  final String motherFirstName;

  @override
  State<CatComfortBanner> createState() => _CatComfortBannerState();
}

class _CatComfortBannerState extends State<CatComfortBanner> {
  int _index = 0;

  static const _messages = [
    'Meow! You are doing wonderfully today, Mama.',
    'Time for a calm sip of water & a deep breath.',
    'Every antenatal visit keeps you & baby strong.',
    'Tap me anytime for a little smile & encouragement!',
    'Don’t forget your daily iron & folic acid!',
  ];

  void _nextMessage() {
    setState(() => _index = (_index + 1) % _messages.length);
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderRadius: 22,
      tint: AppColors.rose.withValues(alpha: 0.16),
      borderColor: AppColors.rose.withValues(alpha: 0.40),
      onTap: _nextMessage,
      child: Row(
        children: [
          const CuteCatMascot(size: 56, showHeart: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mochi the Care Cat · Hi ${widget.motherFirstName}!',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.rose,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: Text(
                    _messages[_index],
                    key: ValueKey<int>(_index),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.touch_app_outlined,
            size: 16,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

/// Cute cartoon kitten peeking up from behind the bottom taskbar with its tiny
/// paws resting over the top glass rim of the active navigation button.
class PeekingNavCat extends StatefulWidget {
  const PeekingNavCat({super.key, this.width = 58, this.height = 38});

  final double width;
  final double height;

  @override
  State<PeekingNavCat> createState() => _PeekingNavCatState();
}

class _PeekingNavCatState extends State<PeekingNavCat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value;
            final peekBob = math.sin(t * 2 * math.pi) * 1.4;
            final blink = t > 0.85 && t < 0.92;
            return CustomPaint(
              painter: _PeekingNavCatPainter(peekBob: peekBob, blink: blink),
            );
          },
        ),
      ),
    );
  }
}

class _PeekingNavCatPainter extends CustomPainter {
  _PeekingNavCatPainter({required this.peekBob, required this.blink});

  final double peekBob;
  final bool blink;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fur = Paint()..color = const Color(0xFFFFF6F0);
    final furEdge = Paint()
      ..color = const Color(0xFFEBD2CA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final innerEar = Paint()..color = const Color(0xFFF4A9BC);
    final blush = Paint()..color = const Color(0x99F39DB4);
    final eyePaint = Paint()..color = const Color(0xFF332A38);
    final shine = Paint()..color = Colors.white;
    final line = Paint()
      ..color = const Color(0xFF493D4F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(0, peekBob);

    // Pointed ears peeking above the bar
    final leftEar = Path()
      ..moveTo(w * 0.24, h * 0.48)
      ..lineTo(w * 0.19, h * 0.08)
      ..lineTo(w * 0.41, h * 0.30)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.76, h * 0.48)
      ..lineTo(w * 0.81, h * 0.08)
      ..lineTo(w * 0.59, h * 0.30)
      ..close();
    canvas.drawPath(leftEar, fur);
    canvas.drawPath(rightEar, fur);
    canvas.drawPath(leftEar, furEdge);
    canvas.drawPath(rightEar, furEdge);

    // Inner pink ears
    final leftInner = Path()
      ..moveTo(w * 0.26, h * 0.42)
      ..lineTo(w * 0.24, h * 0.19)
      ..lineTo(w * 0.37, h * 0.32)
      ..close();
    final rightInner = Path()
      ..moveTo(w * 0.74, h * 0.42)
      ..lineTo(w * 0.76, h * 0.19)
      ..lineTo(w * 0.63, h * 0.32)
      ..close();
    canvas.drawPath(leftInner, innerEar);
    canvas.drawPath(rightInner, innerEar);

    // Half-peeking rounded head sitting behind the taskbar top edge
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.76),
      width: w * 0.62,
      height: h * 0.90,
    );
    canvas.drawOval(headRect, fur);
    canvas.drawOval(headRect, furEdge);

    // Rosy cheeks
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.31, h * 0.68), width: 7.5, height: 4.5),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.69, h * 0.68), width: 7.5, height: 4.5),
      blush,
    );

    // Eyes (blinking or sparkling)
    if (blink) {
      final l = Path()
        ..moveTo(w * 0.33, h * 0.58)
        ..quadraticBezierTo(w * 0.38, h * 0.63, w * 0.43, h * 0.58);
      final r = Path()
        ..moveTo(w * 0.57, h * 0.58)
        ..quadraticBezierTo(w * 0.62, h * 0.63, w * 0.67, h * 0.58);
      canvas.drawPath(l, line);
      canvas.drawPath(r, line);
    } else {
      canvas.drawCircle(Offset(w * 0.38, h * 0.58), 3.3, eyePaint);
      canvas.drawCircle(Offset(w * 0.62, h * 0.58), 3.3, eyePaint);
      canvas.drawCircle(Offset(w * 0.37, h * 0.565), 1.2, shine);
      canvas.drawCircle(Offset(w * 0.61, h * 0.565), 1.2, shine);
    }

    // Tiny triangle nose
    final nose = Path()
      ..moveTo(w * 0.47, h * 0.65)
      ..lineTo(w * 0.53, h * 0.65)
      ..lineTo(w * 0.50, h * 0.70)
      ..close();
    canvas.drawPath(nose, innerEar);

    canvas.restore();

    // Cute tiny paws gripping over the top rim of the taskbar (fixed on edge)
    final leftPaw = Rect.fromCenter(
      center: Offset(w * 0.25, h * 0.90),
      width: 13.5,
      height: 9.5,
    );
    final rightPaw = Rect.fromCenter(
      center: Offset(w * 0.75, h * 0.90),
      width: 13.5,
      height: 9.5,
    );
    canvas.drawOval(leftPaw, fur);
    canvas.drawOval(rightPaw, fur);
    canvas.drawOval(leftPaw, furEdge);
    canvas.drawOval(rightPaw, furEdge);
    // Tiny paw pads hint
    canvas.drawCircle(Offset(w * 0.22, h * 0.91), 1.2, innerEar);
    canvas.drawCircle(Offset(w * 0.28, h * 0.91), 1.2, innerEar);
    canvas.drawCircle(Offset(w * 0.72, h * 0.91), 1.2, innerEar);
    canvas.drawCircle(Offset(w * 0.78, h * 0.91), 1.2, innerEar);
  }

  @override
  bool shouldRepaint(covariant _PeekingNavCatPainter oldDelegate) {
    return oldDelegate.peekBob != peekBob || oldDelegate.blink != blink;
  }
}
