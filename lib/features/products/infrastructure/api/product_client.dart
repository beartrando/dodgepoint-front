import 'dart:convert';

import 'package:front/infrastructure/http/clients/authorized_http_client.dart';

class ProductClient {
  final AuthorizedHttpClient _http;

  ProductClient(this._http);

  Future<List<Map<String, dynamic>>> getProducts(String profileId) async {
    final response = await _http.get(
      '/gusteau/products',
      query: {'profileId': profileId},
    );

    final body = response.body != null ? jsonDecode(response.body!) : {};
    final products = body['products']?['product'] as List<dynamic>? ?? [];
    return products.cast<Map<String, dynamic>>();
  }
}
