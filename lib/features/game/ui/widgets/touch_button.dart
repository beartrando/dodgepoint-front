import 'package:flutter/material.dart';

/// Round on-screen button that reacts on pointer down (no tap delay), so it
/// works while other controls are held (multi-touch).
class TouchButton extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;
  final double size;

  const TouchButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.color = Colors.white,
    this.size = 56,
  });

  @override
  State<TouchButton> createState() => _TouchButtonState();
}

class _TouchButtonState extends State<TouchButton> {
  final Set<int> _pointers = {};

  void _down(PointerDownEvent e) {
    setState(() => _pointers.add(e.pointer));
    widget.onPressed();
  }

  void _up(PointerEvent e) => setState(() => _pointers.remove(e.pointer));

  @override
  Widget build(BuildContext context) {
    final pressed = _pointers.isNotEmpty;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: AnimatedScale(
        scale: pressed ? 0.9 : 1,
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: pressed ? 0.6 : 0.3),
            border: Border.all(color: widget.color, width: 2),
          ),
          child: Icon(widget.icon, color: Colors.white, size: widget.size / 2),
        ),
      ),
    );
  }
}
