import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Идёт выкладка сервиса (TASK-156): «Сервер будет скоро перезагружен» — маленьким текстом,
/// без фона, в самом верху: играть не мешает, нажатия не ловит. Появляется ярко-красным
/// и за [settle] плавно становится полупрозрачным.
class MaintenanceBanner extends StatefulWidget {
  static const Duration settle = Duration(seconds: 3);
  static const Color alert = Color(0xFFFF1744);
  static const double opacity = 0.6;

  /// Цвет текста после появления; нет — приглушённый цвет темы.
  final Color? color;

  const MaintenanceBanner({super.key, this.color});

  @override
  State<MaintenanceBanner> createState() => _MaintenanceBannerState();
}

class _MaintenanceBannerState extends State<MaintenanceBanner> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: MaintenanceBanner.settle)..forward();
  late final _t = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settled = widget.color ?? Theme.of(context).colorScheme.onSurfaceVariant;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, _) => Opacity(
          opacity: 1 - (1 - MaintenanceBanner.opacity) * _t.value,
          child: Text(
            S.of(context).serverRestartSoon,
            key: const Key('maintenanceBanner'),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Color.lerp(MaintenanceBanner.alert, settled, _t.value),
              shadows: widget.color == null ? null : const [Shadow(blurRadius: 3, color: Colors.black)],
            ),
          ),
        ),
      ),
    );
  }
}

/// Предупреждение поверх боя — у игрока и у зрителя (TASK-204): в самом верху, пока сервер о выкладке сообщает.
class BattleMaintenanceBanner extends StatelessWidget {
  final ValueListenable<BattleState?> battle;

  const BattleMaintenanceBanner({super.key, required this.battle});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<BattleState?>(
    valueListenable: battle,
    builder: (context, battle, _) => battle?.maintenance ?? false
        ? const SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(padding: EdgeInsets.only(top: 2), child: MaintenanceBanner(color: Colors.white70)),
            ),
          )
        : const SizedBox.shrink(),
  );
}
