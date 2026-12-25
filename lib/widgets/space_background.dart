import 'dart:math';
import 'package:material_ui/material_ui.dart';

class SpaceBackground extends StatefulWidget {
  const SpaceBackground({super.key, required this.child});

  final Widget child;

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    final rng = Random(42);
    _stars = List.generate(
      48,
      (_) => _Star(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.0 + rng.nextDouble() * 2.1,
        phase: rng.nextDouble() * pi * 2,
        tint: rng.nextInt(5) == 0
            ? const Color(0xFFBAE6FD)
            : (rng.nextInt(7) == 0 ? const Color(0xFFFDE68A) : Colors.white),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B1128),
            Color(0xFF1A174D),
            Color(0xFF14213D),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _StarfieldPainter(
                      stars: _stars,
                      progress: _controller.value,
                    ),
                  );
                },
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.tint,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final Color tint;
}

class _StarfieldPainter extends CustomPainter {
  const _StarfieldPainter({required this.stars, required this.progress});

  final List<_Star> stars;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Soft cosmic nebula glows
    final glow1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF6366F1).withValues(alpha: 0.22),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.15, size.height * 0.16),
        radius: size.width * 0.55,
      ));
    canvas.drawRect(Offset.zero & size, glow1);

    final glow2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF0EA5E9).withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.88, size.height * 0.78),
        radius: size.width * 0.55,
      ));
    canvas.drawRect(Offset.zero & size, glow2);

    final starPaint = Paint();
    for (final s in stars) {
      final twinkle = 0.4 + 0.6 * (0.5 + 0.5 * sin(progress * pi * 2 + s.phase));
      starPaint.color = s.tint.withValues(alpha: twinkle * 0.85);
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.radius * (0.85 + 0.25 * twinkle),
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
