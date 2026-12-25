import 'package:material_ui/material_ui.dart';

class CosmicButton extends StatefulWidget {
  const CosmicButton({
    super.key,
    required this.onTap,
    required this.child,
    required this.color,
    this.shadowColor,
    this.borderRadius = 22,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    this.depth = 5,
    this.borderColor,
    this.borderWidth = 0,
    this.enabled = true,
    this.height,
    this.width,
  });

  final VoidCallback? onTap;
  final Widget child;
  final Color color;
  final Color? shadowColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double depth;
  final Color? borderColor;
  final double borderWidth;
  final bool enabled;
  final double? height;
  final double? width;

  @override
  State<CosmicButton> createState() => _CosmicButtonState();
}

class _CosmicButtonState extends State<CosmicButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || widget.onTap == null) return;
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final baseShadow = widget.shadowColor ??
        Color.lerp(widget.color, Colors.black, 0.35)!;
    final offset = _pressed ? widget.depth : 0.0;

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        width: widget.width,
        height: widget.height,
        margin: EdgeInsets.only(top: offset, bottom: widget.depth - offset),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: widget.borderWidth > 0 && widget.borderColor != null
              ? Border.all(color: widget.borderColor!, width: widget.borderWidth)
              : null,
          boxShadow: [
            if (!_pressed)
              BoxShadow(
                color: baseShadow,
                offset: Offset(0, widget.depth),
                blurRadius: 0,
              ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              offset: Offset(0, _pressed ? 2 : widget.depth + 3),
              blurRadius: 10,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
