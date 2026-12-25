import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/math_models.dart';

class BiboMascot extends StatefulWidget {
  const BiboMascot({
    super.key,
    this.mood = MascotMood.idle,
    this.size = 78,
  });

  final MascotMood mood;
  final double size;

  @override
  State<BiboMascot> createState() => _BiboMascotState();
}

class _BiboMascotState extends State<BiboMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final bob = sin(_controller.value * pi) *
            (widget.mood == MascotMood.celebrate || widget.mood == MascotMood.happy
                ? -8.0
                : -4.0);
        final tilt = widget.mood == MascotMood.oops
            ? sin(_controller.value * pi * 2) * 0.08
            : (widget.mood == MascotMood.happy
                ? sin(_controller.value * pi) * 0.06
                : 0.0);
        return Transform.translate(
          offset: Offset(0, bob),
          child: Transform.rotate(
            angle: tilt,
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _BiboPainter(
                mood: widget.mood,
                pulse: _controller.value,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BiboPainter extends CustomPainter {
  const _BiboPainter({required this.mood, required this.pulse});

  final MascotMood mood;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Antenna
    final stemPaint = Paint()
      ..color = const Color(0xFF93C5FD)
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, h * 0.24), Offset(cx, h * 0.11), stemPaint);

    final glowColor = mood == MascotMood.oops
        ? const Color(0xFFFBBF24)
        : (mood == MascotMood.happy || mood == MascotMood.celebrate
            ? const Color(0xFF34D399)
            : const Color(0xFF38BDF8));

    canvas.drawCircle(
      Offset(cx, h * 0.09),
      w * (0.09 + 0.02 * pulse),
      Paint()..color = glowColor.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(cx, h * 0.09),
      w * 0.065,
      Paint()..color = glowColor,
    );

    // Ear pads
    final earPaint = Paint()..color = const Color(0xFF38BDF8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.12, h * 0.49), width: w * 0.14, height: h * 0.24),
        Radius.circular(w * 0.07),
      ),
      earPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.88, h * 0.49), width: w * 0.14, height: h * 0.24),
        Radius.circular(w * 0.07),
      ),
      earPaint,
    );

    // Helmet outer body
    final helmetRect = Rect.fromCenter(
      center: Offset(cx, h * 0.48),
      width: w * 0.72,
      height: h * 0.54,
    );
    final helmetPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFDBEAFE)],
      ).createShader(helmetRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(helmetRect, Radius.circular(w * 0.22)),
      helmetPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(helmetRect, Radius.circular(w * 0.22)),
      Paint()
        ..color = const Color(0xFF93C5FD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03,
    );

    // Visor screen
    final visorRect = Rect.fromCenter(
      center: Offset(cx, h * 0.49),
      width: w * 0.54,
      height: h * 0.34,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(visorRect, Radius.circular(w * 0.12)),
      Paint()..color = const Color(0xFF0F172A),
    );

    // Eyes based on mood
    final eyePaint = Paint()
      ..color = mood == MascotMood.oops
          ? const Color(0xFFFDE68A)
          : const Color(0xFF38BDF8)
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final leftEye = Offset(cx - w * 0.12, h * 0.47);
    final rightEye = Offset(cx + w * 0.12, h * 0.47);

    if (mood == MascotMood.happy || mood == MascotMood.celebrate) {
      // Smiling curved eyes ^ ^
      canvas.drawArc(
        Rect.fromCenter(center: leftEye, width: w * 0.13, height: h * 0.11),
        pi,
        pi,
        false,
        eyePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: rightEye, width: w * 0.13, height: h * 0.11),
        pi,
        pi,
        false,
        eyePaint,
      );
    } else if (mood == MascotMood.oops) {
      // Gentle encouraging eyes o o + tiny smile
      final fillEye = Paint()..color = const Color(0xFFFDE68A);
      canvas.drawCircle(leftEye, w * 0.045, fillEye);
      canvas.drawCircle(rightEye, w * 0.045, fillEye);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, h * 0.57), width: w * 0.12, height: h * 0.06),
        0.15,
        pi - 0.3,
        false,
        eyePaint..strokeWidth = w * 0.032,
      );
    } else {
      // Friendly bright round eyes + soft smile
      final fillEye = Paint()..color = const Color(0xFF38BDF8);
      canvas.drawCircle(leftEye, w * 0.052, fillEye);
      canvas.drawCircle(rightEye, w * 0.052, fillEye);
      canvas.drawCircle(
        leftEye + Offset(-w * 0.016, -h * 0.016),
        w * 0.018,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        rightEye + Offset(-w * 0.016, -h * 0.016),
        w * 0.018,
        Paint()..color = Colors.white,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, h * 0.54), width: w * 0.14, height: h * 0.07),
        0.15,
        pi - 0.3,
        false,
        eyePaint..strokeWidth = w * 0.03,
      );
    }

    // Rosy cheeks when happy/celebrate
    if (mood == MascotMood.happy || mood == MascotMood.celebrate) {
      final cheekPaint = Paint()..color = const Color(0xFFFB7185).withValues(alpha: 0.55);
      canvas.drawCircle(Offset(cx - w * 0.19, h * 0.54), w * 0.04, cheekPaint);
      canvas.drawCircle(Offset(cx + w * 0.19, h * 0.54), w * 0.04, cheekPaint);
    }

    // Little body torso
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, h * 0.84),
      width: w * 0.44,
      height: h * 0.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.08)),
      Paint()..color = const Color(0xFFE0F2FE),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.84), width: w * 0.18, height: h * 0.09),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = glowColor,
    );
  }

  @override
  bool shouldRepaint(covariant _BiboPainter oldDelegate) =>
      oldDelegate.mood != mood || oldDelegate.pulse != pulse;
}
