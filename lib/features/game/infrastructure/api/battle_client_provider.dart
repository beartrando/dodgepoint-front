import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/http/providers/authorized_http_client_provider.dart';

import 'battle_client.dart';

final battleClientProvider = Provider<BattleClient>((ref) {
  return BattleClient(ref.watch(authorizedHttpClientProvider));
});
