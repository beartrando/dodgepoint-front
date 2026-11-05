import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/http/providers/authorized_http_client_provider.dart';

import 'nutrition_client.dart';

final nutritionClientProvider = Provider<NutritionClient>((ref) {
  return NutritionClient(ref.watch(authorizedHttpClientProvider));
});
