import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/app_game.dart';
import 'package:url_launcher/url_launcher.dart';

/// Языки страницы, кроме английского: он без префикса.
const _translated = {'ru', 'uk', 'de'};

/// Политика конфиденциальности игры на сайте (TASK-74.2).
Uri privacyPolicyUri(String languageCode, {AppGame game = appGame}) {
  final prefix = _translated.contains(languageCode) ? '/$languageCode' : '';
  final app = switch (game) {
    AppGame.spinSword => 'spin-sword-arena',
    AppGame.shadowCommandos => 'shadowcommandoszone',
    AppGame.dodgepoint => 'dodgepoint',
  };

  return Uri.https('beartrando.org', '$prefix/privacy/', {'app': app});
}

/// Открывает ссылку в браузере; false — не удалось.
final linkOpenerProvider = Provider<Future<bool> Function(Uri uri)>((ref) => (uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
});
