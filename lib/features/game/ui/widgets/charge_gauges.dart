import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Шкалы заряда способностей (DODGEPOINT-37): верхняя — слот «вверх» (заполняется
/// вверх от центра), нижняя — «вниз». Отметка посередине каждой — предел
/// пассивного накопления (50%). Значения — из снимка сервера, сглажены анимацией.
/// У каждой шкалы — значок оружия слота, между шкалами — основное оружие (DODGEPOINT-38).
class ChargeGauges extends StatelessWidget {
  final List<BattleAbility> abilities;
  final BattleWeapon? primary;
  final double width;

  const ChargeGauges({super.key, required this.abilities, this.primary, this.width = 14});

  BattleAbility? _slot(AbilitySlot slot) {
    for (final a in abilities) {
      if (a.slot == slot) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final up = _slot(AbilitySlot.up);
    final down = _slot(AbilitySlot.down);

    return IgnorePointer(
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          _slotWeapon(up, 'weaponUp'),
          Expanded(child: _Gauge(key: const ValueKey('gaugeUp'), charge: up?.charge ?? 0, upward: true, width: width)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: primary == null
                ? const SizedBox(height: 6)
                : WeaponGlyph(
                    primary!.pattern,
                    key: const ValueKey('weaponPrimary'),
                    color: WeaponVisuals.role(WeaponRole.primary),
                    size: 22,
                  ),
          ),
          Expanded(child: _Gauge(key: const ValueKey('gaugeDown'), charge: down?.charge ?? 0, upward: false, width: width)),
          _slotWeapon(down, 'weaponDown'),
        ],
      ),
    );
  }
}

Widget _slotWeapon(BattleAbility? ability, String key) {
  final weapon = ability?.weapon;
  if (weapon == null) return const SizedBox.shrink();
  return WeaponGlyph(
    weapon.pattern,
    key: ValueKey(key),
    color: Color.lerp(WeaponVisuals.role(WeaponRole.secondary), BonusVisuals.rarity(weapon.rarity), 0.35)!,
    size: 20,
  );
}

class _Gauge extends StatelessWidget {
  final double charge;
  final bool upward;
  final double width;

  const _Gauge({super.key, required this.charge, required this.upward, required this.width});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: charge.clamp(0, 1)),
      // Снимки — 20 в секунду: анимация на интервал между ними сглаживает шаги.
      duration: const Duration(milliseconds: 60),
      builder: (context, value, _) => CustomPaint(
        size: Size(width, double.infinity),
        painter: _GaugePainter(value, upward: upward),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final bool upward;

  const _GaugePainter(this.value, {required this.upward});

  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width / 2));
    canvas.drawRRect(frame, Paint()..color = const Color(0x66000000));

    final h = size.height * value;
    final fill = upward ? Rect.fromLTWH(0, size.height - h, size.width, h) : Rect.fromLTWH(0, 0, size.width, h);
    canvas.save();
    canvas.clipRRect(frame);
    canvas.drawRect(
      fill,
      Paint()..color = value >= 0.999 ? Colors.white : BonusVisuals.abilityColor.withValues(alpha: 0.85),
    );
    canvas.restore();

    // Предел пассивного накопления.
    final mid = size.height / 2;
    canvas.drawLine(Offset(0, mid), Offset(size.width, mid), Paint()
      ..color = const Color(0x99FFFFFF)
      ..strokeWidth = 1.5);
    canvas.drawRRect(frame, Paint()
      ..color = const Color(0x80FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.upward != upward;
}
