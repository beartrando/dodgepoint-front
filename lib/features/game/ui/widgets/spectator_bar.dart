import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/features/game/presentation/spectator_mode.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/features/setting/ui/music_modes.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// За кем наблюдает зритель и кнопки «предыдущий» / «следующий» (TASK-99). На «чистом экране» (TASK-296) — только имя.
class SpectatorBar extends StatelessWidget {
  final String name;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Бой с конусом обзора: можно смотреть с тенями (TASK-288).
  final bool hasShadows;

  final VoidCallback onClean;
  final bool clean;

  const SpectatorBar({
    super.key,
    required this.name,
    required this.onPrevious,
    required this.onNext,
    required this.onClean,
    this.hasShadows = false,
    this.clean = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (!clean) _Modes(hasShadows: hasShadows, onClean: onClean),
              _arrows(s),
            ],
          ),
        ),
      ),
    );
  }

  Widget _arrows(S s) => Row(
    mainAxisSize: MainAxisSize.min,
    // Стрелки не отражаются в языках с письмом справа налево
    textDirection: TextDirection.ltr,
    children: [
      if (!clean)
        IconButton.filledTonal(
          key: const ValueKey('watchPrevious'),
          icon: const Icon(Icons.chevron_left),
          iconSize: 36,
          tooltip: s.watchPrevious,
          onPressed: onPrevious,
        ),
      SizedBox(
        width: 160,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(blurRadius: 4, color: Colors.black)],
              ),
            ),
          ],
        ),
      ),
      if (!clean)
        IconButton.filledTonal(key: const ValueKey('watchNext'), icon: const Icon(Icons.chevron_right), iconSize: 36, tooltip: s.watchNext, onPressed: onNext),
    ],
  );
}

/// Тени, музыка (TASK-288) и «чистый экран» (TASK-296).
class _Modes extends ConsumerWidget {
  final bool hasShadows;

  final VoidCallback onClean;

  const _Modes({required this.hasShadows, required this.onClean});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final mode = ref.watch(spectatorModeProvider);
    final music = MusicModes.actual(ref.watch(settingProvider).musicMode);

    return ListenableBuilder(
      listenable: mode,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          if (hasShadows)
            IconButton.filledTonal(
              key: const ValueKey('watchShadows'),
              icon: const Icon(Icons.visibility_outlined),
              selectedIcon: const Icon(Icons.visibility),
              isSelected: mode.shadows,
              tooltip: s.watchShadows,
              onPressed: () => mode.shadows = !mode.shadows,
            ),
          MenuAnchor(
            menuChildren: [
              for (final value in MusicModes.available)
                MenuItemButton(
                  key: ValueKey('watchMusic.${value.name}'),
                  leadingIcon: Icon(MusicModes.icon(value)),
                  trailingIcon: value == music ? const Icon(Icons.check) : null,
                  onPressed: () => unawaited(ref.read(settingProvider.notifier).setMusicMode(value)),
                  child: Text(MusicModes.name(s, value)),
                ),
            ],
            builder: (context, menu, _) => IconButton.filledTonal(
              key: const ValueKey('watchMusic'),
              icon: Icon(MusicModes.icon(music)),
              isSelected: music != MusicMode.silence,
              tooltip: s.music,
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
            ),
          ),
          IconButton.filledTonal(
            key: const ValueKey('watchClean'),
            icon: const Icon(Icons.fullscreen),
            tooltip: s.watchClean,
            onPressed: onClean,
          ),
        ],
      ),
    );
  }
}
