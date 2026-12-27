import 'package:flutter/material.dart';

/// Кнопка выстрела стрелка (TASK-248) на месте правого стика. Касание засчитывается во всей зоне
/// виджета: попадать точно в круг в бою некогда. Зажата — [onHeld] (true), каждое нажатие — [onTap].
///
/// Убрана с экрана, пока палец на ней (игрок выбыл или взял мечи), — отпускается сама.
class FireButton extends StatefulWidget {
  final ValueChanged<bool> onHeld;
  final VoidCallback onTap;

  /// Рисунок в круге: оружие игрока.
  final Widget child;

  const FireButton({super.key, required this.onHeld, required this.onTap, required this.child});

  static const double radius = 56;

  /// Как у VirtualJoystick: центр круга в зоне.
  static const Alignment alignment = Alignment(0, 0.35);

  @override
  State<FireButton> createState() => _FireButtonState();
}

class _FireButtonState extends State<FireButton> {
  /// Можно стучать двумя пальцами по очереди: зажата, пока на ней хоть один.
  final _pointers = <int>{};

  void _onDown(PointerDownEvent e) {
    final first = _pointers.isEmpty;
    setState(() => _pointers.add(e.pointer));
    if (first) widget.onHeld(true);
    widget.onTap();
  }

  void _onUp(PointerEvent e) {
    if (!mounted || !_pointers.contains(e.pointer)) return;
    setState(() => _pointers.remove(e.pointer));
    if (_pointers.isEmpty) widget.onHeld(false);
  }

  @override
  void dispose() {
    if (_pointers.isNotEmpty) widget.onHeld(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointers.isNotEmpty;
    const color = Colors.amberAccent;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final center = FireButton.alignment.alongSize(constraints.biggest);
          final r = FireButton.radius * (pressed ? 0.92 : 1);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: center.dx - r,
                top: center.dy - r,
                width: r * 2,
                height: r * 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: pressed ? 0.4 : 0.16),
                    border: Border.all(color: color.withValues(alpha: pressed ? 0.9 : 0.5), width: 3),
                  ),
                  child: Center(child: widget.child),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
