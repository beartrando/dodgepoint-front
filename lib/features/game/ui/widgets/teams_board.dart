import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Бой с базами (TASK-209) вместо рейтинга игроков: у каждой команды — прочность базы и
/// суммарная мощь игроков. Своя — первой. [large] — таблица в окне, иначе строки в углу арены.
class TeamsBoard extends StatelessWidget {
  final List<BattleBase> bases;

  /// Команда, от которой считаются цвета (BattleView.side); 0 — нет.
  final int myTeam;
  final bool large;

  const TeamsBoard({super.key, required this.bases, required this.myTeam, this.large = false});

  @override
  Widget build(BuildContext context) {
    final ordered = [
      ...bases.where((b) => b.team == myTeam),
      ...bases.where((b) => b.team != myTeam),
    ];
    final board = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [for (final base in ordered) _row(context, base)],
    );

    return large ? SingleChildScrollView(child: board) : IgnorePointer(child: board);
  }

  Widget _row(BuildContext context, BattleBase base) {
    final color = GamePalette.team(base.team, myTeam);
    final style = TextStyle(
      color: large ? null : Colors.white,
      fontSize: large ? 18 : 13,
      fontWeight: base.team == myTeam ? FontWeight.w700 : FontWeight.w500,
      decoration: base.isBroken ? TextDecoration.lineThrough : null,
      shadows: large ? null : const [Shadow(blurRadius: 4, color: Colors.black)],
    );
    final icon = large ? 22.0 : 14.0;

    return Padding(
      key: ValueKey('team${base.team}'),
      padding: EdgeInsets.symmetric(vertical: large ? 6 : 1),
      child: Opacity(
        opacity: base.isBroken ? 0.5 : 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fort, size: icon, color: color),
            const SizedBox(width: 6),
            SizedBox(
              width: large ? 96 : 44,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: base.strength,
                  minHeight: large ? 10 : 6,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.25),
                ),
              ),
            ),
            const SizedBox(width: 6),
            _number('${base.health}', style, large ? 76 : 40),
            const SizedBox(width: 8),
            WeaponGlyph(WeaponPattern.unknown, color: color, size: icon, swords: true),
            const SizedBox(width: 2),
            _number('${base.power}', style, large ? 60 : 32),
          ],
        ),
      ),
    );
  }

  /// Прочность задаётся в панели до миллиона: длинное число ужимается, а не выходит за край.
  Widget _number(String text, TextStyle style, double width) => SizedBox(
    width: width,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(text, style: style),
    ),
  );
}
