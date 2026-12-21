import 'package:flutter/material.dart';

/// Floating virtual joystick. Occupies its whole parent as a touch zone; the
/// base appears where the finger lands. Tracks exactly one pointer, so
/// several joysticks work at the same time (multi-touch).
///
/// [onChanged] receives the deflection with screen axes (x right, y down),
/// each component in -1..1 and total length ≤ 1.
///
/// Removed while the finger is still down (TASK-88: the player is eliminated):
/// the deflection is reset to zero, later events of that finger are ignored.
///
/// [onTap] — a short touch without noticeable deflection (DODGEPOINT-38: pick up
/// a weapon with the right stick).
class VirtualJoystick extends StatefulWidget {
  final ValueChanged<Offset> onChanged;
  final VoidCallback? onTap;
  final double radius;
  final Alignment idleAlignment;
  final Color color;
  final Widget? label;

  const VirtualJoystick({
    super.key,
    required this.onChanged,
    this.onTap,
    this.radius = 56,
    this.idleAlignment = const Alignment(0, 0.35),
    this.color = Colors.white,
    this.label,
  });

  @override
  State<VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<VirtualJoystick> {
  /// Tap: released within [tapTime] and never moved beyond [tapSlop] of the radius.
  static const tapTime = Duration(milliseconds: 250);
  static const tapSlop = 0.3;

  int? _pointer;
  Offset? _base;
  Offset _knob = Offset.zero;
  Duration _pressedAt = Duration.zero;
  double _maxDeflection = 0;

  void _onDown(PointerDownEvent e) {
    if (_pointer != null) return;
    _pressedAt = e.timeStamp;
    _maxDeflection = 0;
    setState(() {
      _pointer = e.pointer;
      _base = e.localPosition;
      _knob = Offset.zero;
    });
    widget.onChanged(Offset.zero);
  }

  void _onMove(PointerMoveEvent e) {
    if (!mounted || e.pointer != _pointer || _base == null) return;
    var delta = e.localPosition - _base!;
    if (delta.distance > widget.radius) {
      delta = delta / delta.distance * widget.radius;
    }
    _maxDeflection = delta.distance / widget.radius > _maxDeflection ? delta.distance / widget.radius : _maxDeflection;
    setState(() => _knob = delta);
    widget.onChanged(delta / widget.radius);
  }

  void _onUp(PointerEvent e) {
    if (!mounted || e.pointer != _pointer) return;
    final tap = e is PointerUpEvent && e.timeStamp - _pressedAt <= tapTime && _maxDeflection <= tapSlop;
    if (tap) widget.onTap?.call();
    setState(() {
      _pointer = null;
      _base = null;
      _knob = Offset.zero;
    });
    widget.onChanged(Offset.zero);
  }

  /// The Listener keeps receiving events of a finger that was down on it, even
  /// after removal: release the stick here, no reset will come from [_onUp].
  @override
  void dispose() {
    if (_pointer != null) widget.onChanged(Offset.zero);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final center = _base ?? widget.idleAlignment.alongSize(size);
          final active = _base != null;
          final r = widget.radius;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: center.dx - r,
                top: center.dy - r,
                width: r * 2,
                height: r * 2,
                child: _Base(
                  color: widget.color,
                  active: active,
                  label: widget.label,
                ),
              ),
              Positioned(
                left: center.dx + _knob.dx - r * 0.45,
                top: center.dy + _knob.dy - r * 0.45,
                width: r * 0.9,
                height: r * 0.9,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.color.withValues(
                        alpha: active ? 0.55 : 0.25,
                      ),
                    ),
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

class _Base extends StatelessWidget {
  final Color color;
  final bool active;
  final Widget? label;

  const _Base({required this.color, required this.active, this.label});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: active ? 0.12 : 0.06),
          border: Border.all(
            color: color.withValues(alpha: active ? 0.5 : 0.25),
            width: 2,
          ),
        ),
        child: label == null
            ? null
            : Align(alignment: const Alignment(0, -1.6), child: label),
      ),
    );
  }
}
