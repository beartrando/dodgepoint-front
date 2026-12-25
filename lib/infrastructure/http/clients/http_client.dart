import 'dart:async';
import 'dart:convert';

import 'package:front/infrastructure/http/config/http_config.dart';
import 'package:front/infrastructure/http/exceptions/server_unavailable_exception.dart';
import 'package:front/infrastructure/http/models/http_response.dart';
import 'package:http/http.dart' as http;

class HttpClient {
  final HttpConfig config;

  /// Сколько ждать ответа (TASK-196): выключенный сервер может не отвечать вовсе.
  final Duration timeout;

  /// Сервер не ответил на запрос.
  final void Function()? onUnavailable;

  HttpClient(this.config, {this.timeout = const Duration(seconds: 10), this.onUnavailable});

  Future<HttpResponse> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(timeout);
      // 502–504 отвечает прокси, когда за ним никого.
      if (response.statusCode >= 502 && response.statusCode <= 504) {
        throw ServerUnavailableException('HTTP ${response.statusCode}');
      }

      return _buildResponse(response);
    } catch (error) {
      // Нет сети, отказ в соединении, TLS, время вышло: ответа нет.
      onUnavailable?.call();
      if (error is ServerUnavailableException) rethrow;
      throw ServerUnavailableException(error);
    }
  }

  Uri buildUri(String path, {Map<String, dynamic>? query}) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    final uri = Uri.parse(
      '${config.origin}$normalizedPath',
    );

    if (query == null) {
      return uri;
    }

    return uri.replace(
      queryParameters: query.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  Future<HttpResponse> get(
    String path, {
    Map<String, String>? headers,
    Map<String, dynamic>? query,
  }) {
    return _send(
      () => http.get(
      buildUri(path, query: query),
      headers: {'Content-Type': 'application/json', ...?headers},
    ),
    );
  }

  Future<HttpResponse> post(
    String path, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _send(
      () => http.post(
      buildUri(path),
      headers: {'Content-Type': 'application/json', ...?headers},
      body: _encodeBody(body),
    ),
    );
  }

  Future<HttpResponse> put(
    String path, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _send(
      () => http.put(
      buildUri(path),
      headers: {'Content-Type': 'application/json', ...?headers},
      body: _encodeBody(body),
    ),
    );
  }

  Future<HttpResponse> delete(
    String path, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _send(
      () => http.delete(
      buildUri(path),
      headers: {'Content-Type': 'application/json', ...?headers},
      body: _encodeBody(body),
    ),
    );
  }

  String? _encodeBody(Object? body) {
    if (body == null) {
      return null;
    }

    if (body is String) {
      return body;
    }

    return jsonEncode(body);
  }

  HttpResponse _buildResponse(http.Response response) {
    return HttpResponse(
      statusCode: response.statusCode,
      body: response.body,
      headers: response.headers,
    );
  }
}
