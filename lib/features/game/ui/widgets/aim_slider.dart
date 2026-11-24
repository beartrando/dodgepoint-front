import 'package:flutter/material.dart';

/// Horizontal spring-loaded slider for the lateral shot offset.
///
/// The knob follows the finger's horizontal drag from where it landed (no
/// jump on touch) and returns to center on release. Tracks exactly one
/// pointer, so it works together with the joystick and buttons.
///
/// [onChanged] receives the value in -1 (left) .. 1 (right).
class AimSlider extends StatefulWidget {
  final ValueChanged<double> onChanged;
  final Color color;
  final double knobSize;

  const AimSlider({
    super.key,
    required this.onChanged,
    this.color = Colors.amberAccent,
    this.knobSize = 44,
  });

  @override
  State<AimSlider> createState() => _AimSliderState();
}

class _AimSliderState extends State<AimSlider> {
  int? _pointer;
  double _startX = 0;
  double _value = 0;
  double _travel = 1;

  void _onDown(PointerDownEvent e) {
    if (_pointer != null) return;
    setState(() {
      _pointer = e.pointer;
      _startX = e.localPosition.dx;
    });
  }

  void _onMove(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final v = ((e.localPosition.dx - _startX) / _travel).clamp(-1.0, 1.0);
    if (v == _value) return;
    setState(() => _value = v);
    widget.onChanged(v);
  }

  void _onUp(PointerEvent e) {
    if (e.pointer != _pointer) return;
    setState(() {
      _pointer = null;
      _value = 0;
    });
    widget.onChanged(0);
  }

  @override
  Widget build(BuildContext context) {
    final active = _pointer != null;
    final color = widget.color;
    final k = widget.knobSize;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          _travel = ((w - k) / 2).clamp(1.0, double.infinity);
          final knobLeft = (w - k) / 2 + _value * _travel;
          return Stack(
            children: [
              // Track.
              Positioned(
                left: k / 2,
                right: k / 2,
                top: h / 2 - 3,
                height: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: active ? 0.35 : 0.18),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              // Center mark.
              Positioned(
                left: w / 2 - 1,
                top: h / 2 - 10,
                width: 2,
                height: 20,
                child: ColoredBox(color: color.withValues(alpha: 0.4)),
              ),
              Positioned(
                left: knobLeft,
                top: (h - k) / 2,
                width: k,
                height: k,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: active ? 0.55 : 0.25),
                    border: Border.all(color: color, width: 2),
                  ),
                  child: const Icon(
                    Icons.swap_horiz,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
