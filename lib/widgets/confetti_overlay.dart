import 'dart:math';
import 'package:material_ui/material_ui.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.active,
    this.duration = const Duration(milliseconds: 1400),
    this.particleCount = 34,
  });

  final bool active;
  final Duration duration;
  final int particleCount;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_ConfettiPiece> _pieces;
  final Random _rng = Random();

  static const _colors = [
    Color(0xFFFDE047),
    Color(0xFF38BDF8),
    Color(0xFF34D399),
    Color(0xFFFB7185),
    Color(0xFFA78BFA),
    Color(0xFFFB923C),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _pieces = _generatePieces();
    if (widget.active) _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _pieces = _generatePieces();
      _controller.forward(from: 0);
    }
  }

  List<_ConfettiPiece> _generatePieces() {
    return List.generate(widget.particleCount, (_) {
      final angle = -pi / 2 + (_rng.nextDouble() - 0.5) * 1.4;
      final speed = 180 + _rng.nextDouble() * 340;
      return _ConfettiPiece(
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        size: 7 + _rng.nextDouble() * 8,
        color: _colors[_rng.nextInt(_colors.length)],
        spin: (_rng.nextDouble() - 0.5) * 10,
        isCircle: _rng.nextBool(),
        startX: 0.25 + _rng.nextDouble() * 0.5,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.value == 0 || _controller.isCompleted) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(
              pieces: _pieces,
              t: _controller.value,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.spin,
    required this.isCircle,
    required this.startX,
  });

  final double vx;
  final double vy;
  final double size;
  final Color color;
  final double spin;
  final bool isCircle;
  final double startX;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.pieces, required this.t});

  final List<_ConfettiPiece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1.0 - t * t).clamp(0.0, 1.0);
    final paint = Paint();
    final sec = t * 1.4;
    for (final p in pieces) {
      final x = size.width * p.startX + p.vx * sec * 0.55;
      final y = size.height * 0.45 + p.vy * sec * 0.55 + 320 * sec * sec;
      paint.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * sec);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => oldDelegate.t != t;
}
