import 'package:front/domain/food_log/entities/food_log.dart';
import 'package:front/features/food_log/infrastructure/api/food_log_client.dart';

class FoodLogRepository {
  final FoodLogClient _client;

  FoodLogRepository(this._client);

  Future<List<FoodLog>> getAll(String profileId) {
    return _client.getAll(profileId);
  }

  Future<List<FoodLog>> getToday(String profileId) {
    return _client.getToday(profileId);
  }

  Future<void> create({
    required String profileId,
    required String productName,
    required double weight,
    required double calories,
    required double protein,
    required double fat,
    required double carbs,
  }) {
    return _client.create(
      profileId: profileId,
      productName: productName,
      weight: weight,
      calories: calories,
      protein: protein,
      fat: fat,
      carbs: carbs,
    );
  }
}
