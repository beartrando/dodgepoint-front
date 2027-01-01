import 'package:flutter/material.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Экран боя поверх арены (TASK-295): по центру вверху — таймер, жизни и сила, под ними счёт баз; слева — «назад»
/// и эффекты; справа — рейтинг, лучшие и кто кого убил. Сколько осталось до конца — только в бою, у которого он есть.
class GameHud extends StatelessWidget {
  final double lives;

  /// Сила бойца, см. StrengthBadge.
  final Widget? strength;

  /// null — кнопки нет: «чистый экран» зрителя (TASK-296).
  final VoidCallback? onBack;

  /// Показать/скрыть таблицу рейтинга (DODGEPOINT-19); null — кнопки нет.
  final VoidCallback? onRating;

  /// Счёт баз (TASK-209).
  final Widget? teams;

  /// Действующие бонусы бойца.
  final Widget? effects;

  /// Ближайшие к победе и сам игрок (TASK-184).
  final Widget? standing;

  /// Кто кого убил (TASK-310).
  final Widget? kills;

  /// Сколько осталось до конца боя, мс; 0 — бой бесконечный.
  final int remainingMs;

  const GameHud({
    super.key,
    required this.lives,
    this.strength,
    required this.onBack,
    required this.onRating,
    this.teams,
    this.effects,
    this.standing,
    this.kills,
    this.remainingMs = 0,
  });

  /// С такой ширины счёт баз помещается между сторонами, уже — стороны начинаются под ним.
  static const double wide = 600;

  static const double _button = 48;

  static String clock(int ms) {
    final seconds = (ms / 1000).ceil();
    return '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
  }

  /// Жизни (TASK-146) — целым числом, вверх (TASK-159): 9⅔ → 10, живой с крохой — 1, как BattleParticipant.lives на сервере.
  static String livesText(double lives) => '${(lives - 1e-6).ceil().clamp(0, 1 << 31)}';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final teams = this.teams == null ? null : Center(heightFactor: 1, child: this.teams);
            final between = constraints.maxWidth >= wide;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _button,
                  child: Row(
                    children: [
                      SizedBox(
                        width: _button,
                        child: onBack == null ? null : IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: onBack),
                      ),
                      // На узком экране с большими числами середина ужимается, а не вылезает за край.
                      Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: _center())),
                      SizedBox(
                        width: _button,
                        child: onRating == null
                            ? null
                            : IconButton(
                                key: const ValueKey('ratingButton'),
                                icon: const Icon(Icons.leaderboard, color: Colors.white),
                                tooltip: S.of(context).gameRating,
                                onPressed: onRating,
                              ),
                      ),
                    ],
                  ),
                ),
                if (teams != null && !between) Padding(padding: const EdgeInsets.only(bottom: 4), child: teams),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: effects),
                      ),
                    ),
                    if (between) ?teams,
                    Expanded(
                      // Стороны делят ширину поровну, а лучшим и строкам «кто кого» нужно больше, чем эффектам.
                      flex: between ? 1 : 2,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: 6,
                          children: [?standing, ?kills],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _center() {
    const style = TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      shadows: [Shadow(blurRadius: 4, color: Colors.black)],
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (remainingMs > 0) ...[
          const Icon(Icons.timer_outlined, color: Colors.white, size: 20),
          const SizedBox(width: 4),
          Text(clock(remainingMs), key: const ValueKey('battleClock'), style: style),
          const SizedBox(width: 12),
        ],
        const Icon(Icons.favorite, color: GamePalette.pickup),
        const SizedBox(width: 4),
        Text(livesText(lives), key: const ValueKey('lives'), style: style),
        if (strength case final strength?) ...[const SizedBox(width: 10), strength],
      ],
    );
  }
}
