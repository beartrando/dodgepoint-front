import 'dart:convert';

import 'package:front/infrastructure/http/clients/authorized_http_client.dart';

class RemyClient {
  final AuthorizedHttpClient _http;

  RemyClient(this._http);

  Future<String> process(String text, {String? profileId}) async {
    final response = await _http.post(
      '/remy/process',
      body: {
        'text': text,
        if (profileId != null) 'profileId': profileId,
      },
    );

    final body = response.body != null ? jsonDecode(response.body!) : {};
    if (body['error'] != null) {
      throw Exception(body['error']['details'] ?? 'Remy error');
    }

    return body['text'] as String? ?? '';
  }
}
