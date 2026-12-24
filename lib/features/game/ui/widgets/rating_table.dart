import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/profile/ui/widgets/profile_avatar_view.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Таблица рейтинга битвы (DODGEPOINT-19, 20): аватар и ник участника, число предметов
/// (TASK-187; у «мечей» навсегда — со скрещёнными мечами), исходящие попадания, входящие
/// (на узком экране не помещаются), выбивания. Своя строка выделена. Порядок — [ranked]
/// (BattleState.byVictory), ниже — кого в бою уже нет, как в [rows]
/// ([BattleRatingRow.sorted]). Пока профиль участника
/// не загружен — заглушка вместо аватара и короткий id вместо ника.
class RatingTable extends StatelessWidget {
  final List<BattleRatingRow> rows;
  final List<BattleParticipant> ranked;
  final String myId;
  final ParticipantProfiles profiles;

  const RatingTable({super.key, required this.rows, required this.ranked, required this.myId, required this.profiles});

  static const double _numberWidth = 56;

  /// Уже — без входящих попаданий: иначе нику не остаётся места.
  static const double _wide = 360;

  /// Короткий id, пока ник не загружен.
  static String shortId(String profileId) => profileId.length <= 8 ? profileId : profileId.substring(0, 8);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final header = theme.textTheme.labelMedium?.copyWith(color: theme.hintColor);

    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(s.ratingEmpty, key: const ValueKey('ratingEmpty')),
      );
    }

    final places = {for (final (i, p) in ranked.indexed) p.profileId: i};
    final fighters = {for (final p in ranked) p.profileId: p};
    final ordered = [
      ...rows.where((r) => places.containsKey(r.profileId)).toList()
        ..sort((a, b) => places[a.profileId]!.compareTo(places[b.profileId]!)),
      ...rows.where((r) => !places.containsKey(r.profileId)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wide;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  // Место + отступ + аватар + отступ — как в строке.
                  const SizedBox(width: 60),
                  Expanded(child: Text(s.ratingPlayer, style: header)),
                  SizedBox(
                    width: _numberWidth,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: WeaponGlyph(WeaponPattern.unknown, color: theme.hintColor, size: 16, swords: true),
                    ),
                  ),
                  _number(s.ratingHitsDealt, header),
                  if (wide) _number(s.ratingHitsTaken, header),
                  _number(s.ratingEliminations, header),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: ordered.length,
                itemBuilder: (context, index) =>
                    _row(context, index + 1, ordered[index], fighters[ordered[index].profileId], wide),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int place, BattleRatingRow row, BattleParticipant? fighter, bool wide) {
    final mine = row.profileId == myId;
    final avatar = profiles.avatarOf(row.profileId);
    final nickname = profiles.nicknameOf(row.profileId) ?? shortId(row.profileId);
    final style = TextStyle(fontWeight: mine ? FontWeight.w700 : FontWeight.w400);

    return Container(
      key: ValueKey('ratingRow:${row.profileId}'),
      decoration: BoxDecoration(
        color: mine ? GamePalette.player.withValues(alpha: 0.18) : null,
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 20, child: Text('$place', style: style)),
          const SizedBox(width: 8),
          avatar == null
              ? const Icon(Icons.person, size: 24)
              : ProfileAvatarView(avatar: avatar, size: 24, fallback: const Icon(Icons.person, size: 24)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              row.out ? '$nickname · ${S.of(context).ratingOut}' : nickname,
              key: row.out ? ValueKey('ratingOut:${row.profileId}') : null,
              style: row.out ? style.copyWith(color: Theme.of(context).hintColor) : style,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: _numberWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (fighter?.hasPermanentBlades ?? false) ...[
                    WeaponGlyph(
                      WeaponPattern.unknown,
                      color: WeaponVisuals.role(WeaponRole.primary),
                      size: 14,
                      swords: true,
                    ),
                    const SizedBox(width: 2),
                  ],
                  Text(fighter == null ? '–' : '${fighter.itemCount}', style: style),
                ],
              ),
            ),
          ),
          _number('${row.hitsDealt}', style),
          if (wide) _number('${row.hitsTaken}', style),
          _number('${row.eliminations}', style),
        ],
      ),
    );
  }

  Widget _number(String text, TextStyle? style) => SizedBox(
    width: _numberWidth,
    child: Text(text, style: style, textAlign: TextAlign.end),
  );
}

/// Рейтинг поверх арены во время боя: нажатие вне таблицы закрывает её.
class RatingOverlay extends StatelessWidget {
  final VoidCallback onClose;
  final Widget child;

  const RatingOverlay({super.key, required this.onClose, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('ratingOverlay'),
      behavior: HitTestBehavior.opaque,
      onTap: onClose,
      child: ColoredBox(
        color: Colors.black45,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 440, maxHeight: MediaQuery.sizeOf(context).height * 0.7),
              child: Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(S.of(context).gameRating, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Flexible(child: child),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
