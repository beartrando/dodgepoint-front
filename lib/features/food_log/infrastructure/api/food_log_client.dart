import 'dart:convert';

import 'package:front/domain/food_log/entities/food_log.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';

class FoodLogClient {
  final AuthorizedHttpClient _http;

  FoodLogClient(this._http);

  Future<List<FoodLog>> getAll(String profileId) async {
    final response = await _http.get(
      '/gusteau/foodLogs',
      query: {'profileId': profileId},
    );

    final body = response.body != null ? jsonDecode(response.body!) : {};
    final foodLogs = body['foodLogs']?['foodLog'] as List<dynamic>? ?? [];

    return foodLogs
        .map((e) => FoodLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<FoodLog>> getToday(String profileId) async {
    final all = await getAll(profileId);
    final today = DateTime.now();
    return all
        .where((log) =>
            log.date.year == today.year &&
            log.date.month == today.month &&
            log.date.day == today.day)
        .toList();
  }

  Future<void> create({
    required String profileId,
    required String productName,
    required double weight,
    required double calories,
    required double protein,
    required double fat,
    required double carbs,
    bool planned = false,
  }) async {
    await _http.post(
      '/gusteau/foodLogs',
      body: {
        'profileId': profileId,
        'productName': productName,
        'weight': weight,
        'planned': planned,
        'calories': calories,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
        'date': DateTime.now().toIso8601String(),
      },
    );
  }
}
