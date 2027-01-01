import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/onboarding/newcomer.dart';
import 'package:front/features/onboarding/pointing_arrow.dart';
import 'package:front/infrastructure/app/app_version.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/localization/locale_options_provider.dart';
import 'package:front/infrastructure/localization/locale_provider.dart';
import 'package:front/infrastructure/server_status/server_banner.dart';
import 'package:front/infrastructure/server_status/server_status.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(serverStatusProvider.notifier).check();
    });
  }

  Future<void> _handleLocaleChange(String code) async {
    final options = ref.read(localeOptionsProvider);
    final option = options.firstWhere((o) => o.code == code);
    await setLocale(ref, option.locale);
  }

  /// Закрыть приложение самому можно на Android и на компьютере; в браузере и на iOS — нельзя.
  static bool get _closable => !kIsWeb && defaultTargetPlatform != TargetPlatform.iOS;

  void _handleMenuSelection(BuildContext context, String value) {
    switch (value) {
      case 'settings':
        Navigator.pushNamed(context, '/settings');
        break;
      case 'close':
        SystemNavigator.pop();
        break;
      // case 'google':
      //   // TODO: авторизация через Google
      //   break;
      // case 'facebook':
      //   // TODO: авторизация через Facebook
      //   break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(localeOptionsProvider);
    final locale = ref.watch(localeProvider).valueOrNull;
    final currentLocaleCode = locale?.languageCode ?? 'en';
    // Без сервера не поиграть (TASK-196).
    final online = ref.watch(serverStatusProvider) == ServerState.online;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.person), onPressed: () => Navigator.pushNamed(context, '/profile')),
        actions: [
          // TASK-59: история боёв
          IconButton(
            key: const Key('historyButton'),
            icon: const Icon(Icons.history),
            tooltip: S.of(context).historyTitle,
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentLocaleCode,
                // icon: const Icon(Icons.language, color: Colors.white),
                dropdownColor: Colors.grey[900],
                style: const TextStyle(color: Colors.white),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    _handleLocaleChange(newValue);
                  }
                },
                menuMaxHeight: 400,
                // В шапке — только флаг, в списке — флаг и название языка
                menuWidth: 200,
                selectedItemBuilder: (context) => options.map((o) => Center(child: Text(o.emoji))).toList(),
                items: options
                    .map((o) => DropdownMenuItem(value: o.code, child: Text('${o.emoji}  ${o.name}')))
                    .toList(),
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu),
            itemBuilder: (context) => [
              PopupMenuItem(value: 'settings', child: Text('⚙️ ${S.of(context).settings}')),
              if (_closable) PopupMenuItem(key: const Key('closeGame'), value: 'close', child: Text('🚪 ${S.of(context).closeGame}')),
              // const PopupMenuDivider(),
              // const PopupMenuItem(
              //   value: 'google',
              //   child: Text('🔐 Войти через Google'),
              // ),
              // const PopupMenuItem(
              //   value: 'facebook',
              //   child: Text('🔐 Войти через Facebook'),
              // ),
            ],
            onSelected: (value) => _handleMenuSelection(context, value),
          ),
        ],
      ),
      body: Column(
        children: [
          const ServerBanner(),
          Expanded(child: _buttons(context, online)),
        ],
      ),
      bottomNavigationBar: appVersion.isEmpty
          ? const Text('Unknown version')
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('v$appVersion', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              ),
            ),
    );
  }

  Widget _buttons(BuildContext context, bool online) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // TASK-108: список боёв — присоединиться, смотреть или создать свой
                ElevatedButton(
                  key: const Key('play'),
                  onPressed: online ? () => Navigator.pushNamed(context, '/battles') : null,
                  style: ElevatedButton.styleFrom(shape: const CircleBorder(), padding: const EdgeInsets.all(60)),
                  child: Text(S.of(context).play, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 16),
                // TASK-2: личная арена с ботами, которые не стреляют
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _SmallPlayButton(
                      key: const Key('playTraining'),
                      icon: Icons.track_changes,
                      label: S.of(context).playTraining,
                      onPressed: online ? () => Navigator.pushNamed(context, '/battle/training') : null,
                    ),
                    // TASK-224: новичку — сначала сюда.
                    if (online && ref.watch(newcomerProvider))
                      const Positioned(left: 0, right: 0, top: -PointingArrow.height, child: PointingArrow()),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
}

/// Маленькая кнопка рядом с Play: особый режим арены.
class _SmallPlayButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _SmallPlayButton({super.key, required this.icon, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(shape: const CircleBorder(), padding: const EdgeInsets.all(18)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}
