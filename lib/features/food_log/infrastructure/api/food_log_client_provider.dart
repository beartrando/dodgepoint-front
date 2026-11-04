import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/http/providers/authorized_http_client_provider.dart';

import 'food_log_client.dart';

final foodLogClientProvider = Provider<FoodLogClient>((ref) {
  return FoodLogClient(ref.watch(authorizedHttpClientProvider));
});
