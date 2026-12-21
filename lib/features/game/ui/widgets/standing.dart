import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';

/// Кто лидирует и своё место прямо в бою (TASK-122): две строки в правом углу,
/// порядок и счёт (попадания) — как в таблице рейтинга. Сам лидер — одна строка.
/// [myId] — игрок или тот, за кем наблюдает зритель. Рейтинга ещё нет — ничего.
class Standing extends StatelessWidget {
  final List<BattleRatingRow> rows;
  final String myId;
  final ParticipantProfiles profiles;

  const Standing({
    super.key,
    required this.rows,
    required this.myId,
    required this.profiles,
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();

    final mine = rows.indexWhere((r) => r.profileId == myId);

    return IgnorePointer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _line(0, me: mine == 0),
          if (mine > 0) _line(mine, me: true),
        ],
      ),
    );
  }

  Widget _line(int index, {required bool me}) {
    final row = rows[index];
    final style = TextStyle(
      color: me ? Colors.amberAccent : Colors.white,
      fontSize: 13,
      fontWeight: me ? FontWeight.w700 : FontWeight.w500,
      shadows: const [Shadow(blurRadius: 4, color: Colors.black)],
    );

    return Row(
      key: ValueKey(me ? 'standingMe' : 'standingLeader'),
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
            profiles.nicknameOf(row.profileId) ??
                RatingTable.shortId(row.profileId),
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        Text('${row.hitsDealt}', style: style),
      ],
    );
  }
}
