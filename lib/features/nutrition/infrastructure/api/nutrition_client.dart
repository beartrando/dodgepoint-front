import 'dart:convert';

import 'package:front/infrastructure/http/clients/authorized_http_client.dart';

class NutritionClient {
  final AuthorizedHttpClient _http;

  NutritionClient(this._http);

  Future<Map<String, dynamic>> get(String profileId) async {
    final response = await _http.get(
      '/gusteau/nutritionCoefficient',
      query: {'profileId': profileId},
    );

    final body = response.body != null ? jsonDecode(response.body!) : {};
    return body['nutritionCoefficient'] as Map<String, dynamic>? ?? {};
  }

  Future<void> update({
    required String profileId,
    required double protein,
    required double fat,
    required double carbs,
  }) async {
    await _http.post(
      '/gusteau/nutritionCoefficient',
      body: {
        'profileId': profileId,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
      },
    );
  }
}
