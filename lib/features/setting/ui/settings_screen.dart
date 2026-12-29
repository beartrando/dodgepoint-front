import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/infrastructure/audio/adaptive/pcm_output.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(settingProvider);
    final notifier = ref.read(settingProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).settings)),
      body: ListView(
        children: [
          ListTile(
            title: Text(S.of(context).music),
            trailing: DropdownButton<MusicMode>(
              key: const ValueKey('musicMode'),
              // Адаптивная там, где её нет, звучит как статичная.
              value: setting.musicMode == MusicMode.adaptive && !PcmOutput.isSupported ? MusicMode.static : setting.musicMode,
              underline: const SizedBox.shrink(),
              items: [
                for (final mode in MusicMode.values)
                  if (mode != MusicMode.adaptive || PcmOutput.isSupported)
                    DropdownMenuItem(
                      value: mode,
                      child: Text(switch (mode) {
                        MusicMode.static => S.of(context).musicStatic,
                        MusicMode.adaptive => S.of(context).musicAdaptive,
                        MusicMode.silence => S.of(context).musicSilence,
                      }),
                    ),
              ],
              onChanged: (mode) {
                if (mode != null) unawaited(notifier.setMusicMode(mode));
              },
            ),
          ),
          SwitchListTile(
            title: Text(S.of(context).effects),
            value: setting.effectsSoundEnabled.value,
            onChanged: notifier.setEffectsSoundEnabled,
          ),
          SwitchListTile(
            title: Text(S.of(context).vibration),
            value: setting.vibrationEnabled.value,
            onChanged: notifier.setVibrationEnabled,
          ),
          SwitchListTile(
            key: const ValueKey('landscape'),
            title: Text(S.of(context).landscapeScreen),
            value: setting.landscapeEnabled.value,
            onChanged: notifier.setLandscapeEnabled,
          ),
          SwitchListTile(
            key: const ValueKey('crashReports'),
            title: Text(S.of(context).crashReports),
            value: setting.crashReportsEnabled.value,
            onChanged: notifier.setCrashReportsEnabled,
          ),
        ],
      ),
    );
  }
}
