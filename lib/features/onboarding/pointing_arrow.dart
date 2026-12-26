import 'package:flutter/material.dart';

/// Стрелка вниз, которая покачивается над тем, на что надо нажать (TASK-224). Нажатиям не мешает.
class PointingArrow extends StatefulWidget {
  static const double height = 56;

  const PointingArrow({super.key});

  @override
  State<PointingArrow> createState() => _PointingArrowState();
}

class _PointingArrowState extends State<PointingArrow> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: SizedBox(
          height: PointingArrow.height,
          child: AlignTransition(
            alignment: Tween(begin: Alignment.topCenter, end: Alignment.bottomCenter)
                .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
            child: const Icon(
              Icons.arrow_downward_rounded,
              size: 44,
              color: Color(0xFFFFC94D),
              shadows: [Shadow(blurRadius: 6, color: Colors.black)],
            ),
          ),
        ),
      );
}
