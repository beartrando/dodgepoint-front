import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/food_log/infrastructure/api/food_log_client_provider.dart';
import 'package:front/features/food_log/repositories/food_log_repository.dart';

final foodLogRepositoryProvider = Provider<FoodLogRepository>((ref) {
  return FoodLogRepository(ref.watch(foodLogClientProvider));
});
