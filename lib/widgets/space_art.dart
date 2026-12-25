import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/math_models.dart';

class SpaceItemWidget extends StatelessWidget {
  const SpaceItemWidget({
    super.key,
    required this.kind,
    this.size = 48,
    this.crossedOut = false,
    this.countBadge,
  });

  final SpaceItemKind kind;
  final double size;
  final bool crossedOut;
  final int? countBadge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: crossedOut ? 0.38 : 1.0,
          child: CustomPaint(
            size: Size.square(size),
            painter: _SpaceItemPainter(kind: kind),
          ),
        ),
        if (crossedOut)
          Positioned.fill(
            child: CustomPaint(
              painter: _CrossOutPainter(),
            ),
          ),
        if (countBadge != null)
          Positioned(
            right: -5,
            top: -5,
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF34D399),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '$countBadge',
                style: const TextStyle(
                  color: Color(0xFF064E3B),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CrossOutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFF43F5E)
      ..strokeWidth = max(3.5, size.width * 0.1)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.12, size.height * 0.12),
      Offset(size.width * 0.88, size.height * 0.88),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.88, size.height * 0.12),
      Offset(size.width * 0.12, size.height * 0.88),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SpaceItemPainter extends CustomPainter {
  const _SpaceItemPainter({required this.kind});

  final SpaceItemKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);

    switch (kind) {
      case SpaceItemKind.star:
        final path = Path();
        final outer = w * 0.44;
        final inner = w * 0.2;
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? outer : inner;
          final a = -pi / 2 + i * pi / 5;
          final pt = Offset(c.dx + cos(a) * r, c.dy + sin(a) * r);
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();
        canvas.drawPath(
          path,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFEF08A), Color(0xFFF59E0B)],
            ).createShader(Offset.zero & size),
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFFB45309)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.04,
        );
        break;

      case SpaceItemKind.rocket:
        // Flame
        final flame = Path()
          ..moveTo(c.dx - w * 0.11, h * 0.78)
          ..lineTo(c.dx, h * 0.96)
          ..lineTo(c.dx + w * 0.11, h * 0.78)
          ..close();
        canvas.drawPath(flame, Paint()..color = const Color(0xFFFB923C));
        // Fins
        final leftFin = Path()
          ..moveTo(c.dx - w * 0.16, h * 0.56)
          ..lineTo(c.dx - w * 0.34, h * 0.78)
          ..lineTo(c.dx - w * 0.12, h * 0.76)
          ..close();
        final rightFin = Path()
          ..moveTo(c.dx + w * 0.16, h * 0.56)
          ..lineTo(c.dx + w * 0.34, h * 0.78)
          ..lineTo(c.dx + w * 0.12, h * 0.76)
          ..close();
        final finPaint = Paint()..color = const Color(0xFFFB7185);
        canvas.drawPath(leftFin, finPaint);
        canvas.drawPath(rightFin, finPaint);
        // Body
        final body = Path()
          ..moveTo(c.dx, h * 0.08)
          ..quadraticBezierTo(c.dx + w * 0.28, h * 0.36, c.dx + w * 0.16, h * 0.78)
          ..lineTo(c.dx - w * 0.16, h * 0.78)
          ..quadraticBezierTo(c.dx - w * 0.28, h * 0.36, c.dx, h * 0.08)
          ..close();
        canvas.drawPath(body, Paint()..color = const Color(0xFFF8FAFC));
        // Nose cone
        final nose = Path()
          ..moveTo(c.dx, h * 0.08)
          ..quadraticBezierTo(c.dx + w * 0.14, h * 0.21, c.dx + w * 0.15, h * 0.3)
          ..lineTo(c.dx - w * 0.15, h * 0.3)
          ..quadraticBezierTo(c.dx - w * 0.14, h * 0.21, c.dx, h * 0.08)
          ..close();
        canvas.drawPath(nose, Paint()..color = const Color(0xFFE11D48));
        // Window
        canvas.drawCircle(Offset(c.dx, h * 0.48), w * 0.1, Paint()..color = const Color(0xFF38BDF8));
        canvas.drawCircle(
          Offset(c.dx, h * 0.48),
          w * 0.1,
          Paint()
            ..color = const Color(0xFF0369A1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.04,
        );
        break;

      case SpaceItemKind.planet:
        // Ring behind
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(-0.35);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: w * 0.92, height: h * 0.3),
          Paint()
            ..color = const Color(0xFFFDE68A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.09,
        );
        canvas.restore();
        canvas.drawCircle(
          c,
          w * 0.3,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.3),
              colors: [Color(0xFFC4B5FD), Color(0xFF7C3AED)],
            ).createShader(Offset.zero & size),
        );
        // Front ring arc
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(-0.35);
        canvas.drawArc(
          Rect.fromCenter(center: Offset.zero, width: w * 0.92, height: h * 0.3),
          0,
          pi,
          false,
          Paint()
            ..color = const Color(0xFFFBBF24)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.08
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
        break;

      case SpaceItemKind.crystal:
        final path = Path()
          ..moveTo(c.dx, h * 0.08)
          ..lineTo(c.dx + w * 0.3, h * 0.34)
          ..lineTo(c.dx + w * 0.22, h * 0.84)
          ..lineTo(c.dx, h * 0.94)
          ..lineTo(c.dx - w * 0.22, h * 0.84)
          ..lineTo(c.dx - w * 0.3, h * 0.34)
          ..close();
        canvas.drawPath(
          path,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF67E8F9), Color(0xFF06B6D4), Color(0xFF0284C7)],
            ).createShader(Offset.zero & size),
        );
        final facet = Path()
          ..moveTo(c.dx, h * 0.08)
          ..lineTo(c.dx + w * 0.14, h * 0.38)
          ..lineTo(c.dx, h * 0.94)
          ..lineTo(c.dx - w * 0.14, h * 0.38)
          ..close();
        canvas.drawPath(facet, Paint()..color = Colors.white.withValues(alpha: 0.32));
        break;

      case SpaceItemKind.robot:
        canvas.drawLine(
          Offset(c.dx, h * 0.24),
          Offset(c.dx, h * 0.12),
          Paint()
            ..color = const Color(0xFF94A3B8)
            ..strokeWidth = w * 0.06
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(c.dx, h * 0.1), w * 0.07, Paint()..color = const Color(0xFF34D399));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(c.dx, h * 0.56), width: w * 0.68, height: h * 0.58),
            Radius.circular(w * 0.16),
          ),
          Paint()..color = const Color(0xFF60A5FA),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(c.dx, h * 0.52), width: w * 0.5, height: h * 0.28),
            Radius.circular(w * 0.08),
          ),
          Paint()..color = const Color(0xFF0F172A),
        );
        canvas.drawCircle(Offset(c.dx - w * 0.12, h * 0.52), w * 0.06, Paint()..color = const Color(0xFF34D399));
        canvas.drawCircle(Offset(c.dx + w * 0.12, h * 0.52), w * 0.06, Paint()..color = const Color(0xFF34D399));
        break;

      case SpaceItemKind.ufo:
        // Dome
        canvas.drawArc(
          Rect.fromCenter(center: Offset(c.dx, h * 0.52), width: w * 0.46, height: h * 0.48),
          pi,
          pi,
          true,
          Paint()..color = const Color(0xFF67E8F9),
        );
        // Saucer body
        canvas.drawOval(
          Rect.fromCenter(center: Offset(c.dx, h * 0.56), width: w * 0.88, height: h * 0.3),
          Paint()..color = const Color(0xFFE2E8F0),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(c.dx, h * 0.56), width: w * 0.88, height: h * 0.3),
          Paint()
            ..color = const Color(0xFF64748B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.035,
        );
        for (final dx in [-0.22, 0.0, 0.22]) {
          canvas.drawCircle(
            Offset(c.dx + w * dx, h * 0.57),
            w * 0.055,
            Paint()..color = const Color(0xFFFBBF24),
          );
        }
        break;

      case SpaceItemKind.moon:
        final outer = Path()..addOval(Rect.fromCircle(center: c, radius: w * 0.38));
        final cutout = Path()
          ..addOval(Rect.fromCircle(center: Offset(c.dx + w * 0.17, c.dy - h * 0.08), radius: w * 0.32));
        final crescent = Path.combine(PathOperation.difference, outer, cutout);
        canvas.drawPath(
          crescent,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFEF9C3), Color(0xFFFBBF24)],
            ).createShader(Offset.zero & size),
        );
        break;

      case SpaceItemKind.flower:
        final petalPaint = Paint()..color = const Color(0xFFFB7185);
        for (var i = 0; i < 6; i++) {
          final a = i * pi / 3;
          canvas.drawCircle(
            Offset(c.dx + cos(a) * w * 0.22, c.dy + sin(a) * h * 0.22),
            w * 0.18,
            petalPaint,
          );
        }
        canvas.drawCircle(c, w * 0.17, Paint()..color = const Color(0xFFFDE047));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SpaceItemPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

class GeometricShapeWidget extends StatelessWidget {
  const GeometricShapeWidget({
    super.key,
    required this.kind,
    required this.color,
    this.size = 132,
  });

  final ShapeKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(kind == ShapeKind.rectangle ? size * 1.32 : size, size),
      painter: _GeometricShapePainter(kind: kind, color: color),
    );
  }
}

class _GeometricShapePainter extends CustomPainter {
  const _GeometricShapePainter({required this.kind, required this.color});

  final ShapeKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(color, Colors.white, 0.25)!,
          color,
        ],
      ).createShader(Offset.zero & size);
    final border = Paint()
      ..color = Color.lerp(color, Colors.black, 0.25)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case ShapeKind.circle:
        final c = Offset(size.width / 2, size.height / 2);
        final r = min(size.width, size.height) * 0.42;
        canvas.drawCircle(c, r, fill);
        canvas.drawCircle(c, r, border);
        break;
      case ShapeKind.square:
        final side = min(size.width, size.height) * 0.78;
        final rect = Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: side,
          height: side,
        );
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), border);
        break;
      case ShapeKind.rectangle:
        final rect = Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: size.width * 0.88,
          height: size.height * 0.62,
        );
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), fill);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), border);
        break;
      case ShapeKind.triangle:
        final path = Path()
          ..moveTo(size.width / 2, size.height * 0.1)
          ..lineTo(size.width * 0.9, size.height * 0.86)
          ..lineTo(size.width * 0.1, size.height * 0.86)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawPath(path, border);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricShapePainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

class SpaceClockWidget extends StatelessWidget {
  const SpaceClockWidget({
    super.key,
    required this.hour,
    this.size = 190,
    this.showMinuteHint = false,
  });

  final int hour;
  final double size;
  final bool showMinuteHint;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ClockPainter(hour: hour, showNumbers: size >= 90),
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({required this.hour, required this.showNumbers});

  final int hour;
  final bool showNumbers;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Outer cosmic bezel
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF7C3AED));
    canvas.drawCircle(c, r * 0.91, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawCircle(
      c,
      r * 0.91,
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.03,
    );

    // Tick marks & numbers 1..12
    for (var i = 1; i <= 12; i++) {
      final angle = -pi / 2 + i * (2 * pi / 12);
      final outer = Offset(c.dx + cos(angle) * r * 0.83, c.dy + sin(angle) * r * 0.83);
      final inner = Offset(c.dx + cos(angle) * r * 0.74, c.dy + sin(angle) * r * 0.74);
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = i == 12 || i == 3 || i == 6 || i == 9
              ? const Color(0xFF334155)
              : const Color(0xFF94A3B8)
          ..strokeWidth = max(1.6, r * (i % 3 == 0 ? 0.045 : 0.025))
          ..strokeCap = StrokeCap.round,
      );

      if (showNumbers) {
        final numOffset = Offset(
          c.dx + cos(angle) * r * 0.67,
          c.dy + sin(angle) * r * 0.67,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '$i',
            style: TextStyle(
              color: i == 12 ? const Color(0xFF0284C7) : const Color(0xFF1E293B),
              fontSize: max(10.0, r * 0.18),
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, numOffset - Offset(tp.width / 2, tp.height / 2));
      }
    }

    // Minute hand (always pointing to 12 for exact hours)
    final minEnd = Offset(c.dx, c.dy - r * 0.64);
    canvas.drawLine(
      c,
      minEnd,
      Paint()
        ..color = const Color(0xFF0EA5E9)
        ..strokeWidth = max(3.0, r * 0.065)
        ..strokeCap = StrokeCap.round,
    );

    // Hour hand (short bold coral/orange)
    final hourAngle = -pi / 2 + (hour % 12) * (2 * pi / 12);
    final hourEnd = Offset(
      c.dx + cos(hourAngle) * r * 0.44,
      c.dy + sin(hourAngle) * r * 0.44,
    );
    canvas.drawLine(
      c,
      hourEnd,
      Paint()
        ..color = const Color(0xFFF43F5E)
        ..strokeWidth = max(4.2, r * 0.09)
        ..strokeCap = StrokeCap.round,
    );

    // Center cap
    canvas.drawCircle(c, max(4.0, r * 0.085), Paint()..color = const Color(0xFF1E293B));
    canvas.drawCircle(c, max(2.0, r * 0.04), Paint()..color = const Color(0xFFFDE047));
  }

  @override
  bool shouldRepaint(covariant _ClockPainter oldDelegate) =>
      oldDelegate.hour != hour || oldDelegate.showNumbers != showNumbers;
}
