import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/flame/sword_skins.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/onboarding/pointing_arrow.dart';
import 'package:front/features/onboarding/tutorial.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Обучение в тренировке (TASK-224): кнопка запуска ([pointed] — со стрелкой), а пока идёт — подсказка
/// с крестиком «пропустить».
class TutorialPanel extends StatelessWidget {
  final Tutorial tutorial;
  final bool pointed;

  const TutorialPanel({super.key, required this.tutorial, required this.pointed});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<TutorialStep?>(
        valueListenable: tutorial,
        builder: (context, step, _) => step == null ? _button(context) : _hint(context, step),
      );

  Widget _button(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pointed) const PointingArrow(),
          ElevatedButton.icon(
            key: const Key('tutorialStart'),
            onPressed: tutorial.start,
            icon: const Icon(Icons.school),
            label: Text(S.of(context).tutorial),
          ),
        ],
      );

  Widget _hint(BuildContext context, TutorialStep step) {
    final s = S.of(context);
    const style = TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600);

    return Container(
      key: ValueKey(step),
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsetsDirectional.only(start: 14),
      decoration: BoxDecoration(
        color: const Color(0xE610161F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFC94D), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: switch (step) {
                TutorialStep.move => Text(s.tutorialMove, style: style),
                TutorialStep.loot => Text(s.tutorialLoot, style: style),
                TutorialStep.kinds => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Кто кого бьёт.
                      for (final (winner, loser) in const [
                        (SwordSkin.rock, SwordSkin.scissors),
                        (SwordSkin.scissors, SwordSkin.paper),
                        (SwordSkin.paper, SwordSkin.rock),
                      ])
                        Text('${WeaponVisuals.skinName(s, winner)} > ${WeaponVisuals.skinName(s, loser)}', style: style),
                    ],
                  ),
                TutorialStep.colors => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.tutorialWeaker, style: style.copyWith(color: _color(HandPower.weaker))),
                      Text(s.tutorialStronger, style: style.copyWith(color: _color(HandPower.stronger))),
                    ],
                  ),
                TutorialStep.upgrade => Text(s.tutorialUpgrade(s.gameUpgrade), style: style),
                TutorialStep.victory => Text(s.tutorialVictory, style: style),
              },
            ),
          ),
          IconButton(
            key: const Key('tutorialSkip'),
            icon: const Icon(Icons.close, color: Colors.white70),
            tooltip: s.tutorialSkip,
            onPressed: tutorial.skip,
          ),
        ],
      ),
    );
  }

  static Color _color(HandPower power) => SwordShape.accent(SwordSkin.rock, power);
}
