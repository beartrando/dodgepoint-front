import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';

/// Кто ближе всех к победе (TASK-184, TASK-187): первые двое и сам игрок, строками в правом
/// углу — место, имя, число предметов; у «мечей» навсегда перед числом — скрещённые мечи.
/// Игрок в первой двойке — две строки.
/// [ranked] — BattleState.byVictory; [myId] — игрок или тот, за кем наблюдает зритель.
class Standing extends StatelessWidget {
  static const int leaders = 2;

  final List<BattleParticipant> ranked;
  final String myId;
  final ParticipantProfiles profiles;

  const Standing({super.key, required this.ranked, required this.myId, required this.profiles});

  @override
  Widget build(BuildContext context) {
    final mine = ranked.indexWhere((p) => p.profileId == myId);

    return IgnorePointer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < ranked.length && i < leaders; i++) _line(i, me: i == mine),
          if (mine >= leaders) _line(mine, me: true),
        ],
      ),
    );
  }

  Widget _line(int index, {required bool me}) {
    final participant = ranked[index];
    final style = TextStyle(
      color: me ? Colors.amberAccent : Colors.white,
      fontSize: 13,
      fontWeight: me ? FontWeight.w700 : FontWeight.w500,
      shadows: const [Shadow(blurRadius: 4, color: Colors.black)],
    );

    return Row(
      key: ValueKey(me ? 'standingMe' : 'standing$index'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (index == 0)
          const Icon(Icons.emoji_events, size: 14, color: Colors.amber)
        else
          Text('${index + 1}.', style: style),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 110),
          child: Text(
            profiles.nicknameOf(participant.profileId) ?? RatingTable.shortId(participant.profileId),
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        if (participant.hasPermanentBlades) ...[
          WeaponGlyph(WeaponPattern.unknown, color: style.color!, size: 14, swords: true),
          const SizedBox(width: 2),
        ],
        Text('${participant.itemCount}', style: style),
      ],
    );
  }
}
