import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/game/infrastructure/battle_channel.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';
import 'package:front/infrastructure/auth/auth_service_provider.dart';
import 'package:front/infrastructure/websocket/config/streaming_config.dart';

/// Канал битвы на время игрового экрана: подключён и готов к отправке.
final battleChannelProvider = FutureProvider.autoDispose<BattleChannel>((ref) async {
  final profile = await ref.watch(myProfileProvider.future);
  final auth = ref.watch(authServiceProvider);
  final jwt = await auth.ensureAccessToken();

  final channel = BattleChannel(StreamingConfig.fromEnv(), profile.id.value, jwt, renewToken: auth.ensureAccessToken);

  ref.onDispose(channel.close);

  await channel.ready;

  return channel;
});
