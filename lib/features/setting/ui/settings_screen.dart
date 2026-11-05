import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/nutrition/providers/nutrition_provider.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(settingProvider);
    final notifier = ref.read(settingProvider.notifier);
    final nutritionAsync = ref.watch(nutritionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).settings)),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(S.of(context).sound),
            value: setting.soundEnabled.value,
            onChanged: notifier.setSoundEnabled,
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
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Питание', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          nutritionAsync.when(
            data: (data) {
              final protein = (data['protein'] as num?)?.toDouble() ?? 4;
              final fat = (data['fat'] as num?)?.toDouble() ?? 9;
              final carbs = (data['carbs'] as num?)?.toDouble() ?? 4;
              return Column(
                children: [
                  ListTile(title: const Text('Коэффициент белков, ккал/г'), trailing: Text(protein.toStringAsFixed(0))),
                  ListTile(title: const Text('Коэффициент жиров, ккал/г'), trailing: Text(fat.toStringAsFixed(0))),
                  ListTile(title: const Text('Коэффициент углеводов, ккал/г'), trailing: Text(carbs.toStringAsFixed(0))),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Ошибка: $e'),
            ),
          ),
          const Divider(),
          const ListTile(title: Text('Информация о приложении')),
          const ListTile(title: Text('Справка')),
        ],
      ),
    );
  }
}
