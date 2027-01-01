import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/blade_art.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';

/// Кто кого убил (TASK-310): «Убийца, значок оружия, Жертва». Сколько строк и как долго им жить, решает сервер:
/// в снимке только последние. В командном бою имена — цвета команды.
class KillFeed extends StatelessWidget {
  final BattleState battle;
  final BattleView view;
  final ParticipantProfiles profiles;

  const KillFeed({super.key, required this.battle, required this.view, required this.profiles});

  @override
  Widget build(BuildContext context) {
    if (battle.kills.isEmpty) return const SizedBox.shrink();

    return IgnorePointer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 2,
        children: [for (final kill in battle.kills) _line(kill)],
      ),
    );
  }

  Widget _line(BattleKill kill) {
    final mine = kill.killerId == view.myId || kill.victimId == view.myId;

    return Container(
      key: ValueKey('kill${kill.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: mine ? const Color(0x99000000) : const Color(0x55000000), borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        spacing: 5,
        children: [
          _name(kill.killerId),
          switch (kill.weapon) {
            KillWeapon.knife => const CustomPaint(size: Size(18, 12), painter: _KnifePainter()),
            KillWeapon.swords => const WeaponGlyph(WeaponPattern.unknown, color: Colors.white, size: 14, swords: true),
            KillWeapon.gun => const WeaponGlyph(WeaponPattern.single, color: Colors.white, size: 14),
          },
          _name(kill.victimId),
        ],
      ),
    );
  }

  Widget _name(String id) {
    final me = id == view.myId;
    final team = battle.participant(id)?.team ?? 0;

    return Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 84),
        child: Text(
          profiles.nicknameOf(id) ?? RatingTable.shortId(id),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: team > 0 ? GamePalette.team(team, view.side) : (me ? Colors.amberAccent : Colors.white),
            fontSize: 12,
            fontWeight: me ? FontWeight.w900 : FontWeight.w500,
            shadows: const [Shadow(blurRadius: 4, color: Colors.black)],
          ),
        ),
      ),
    );
  }
}

class _KnifePainter extends CustomPainter {
  const _KnifePainter();

  static final _art = BladeArt();
  static final _fist = Paint()..color = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    // Нож длиной около двух радиусов, кулак — слева.
    final r = size.width / 1.9;
    canvas.translate(r * 0.4, size.height / 2);
    _art.paintKnife(canvas, r, _fist);
  }

  @override
  bool shouldRepaint(_KnifePainter old) => false;
}
