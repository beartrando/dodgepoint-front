import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;

/// Браузер скачивает и хранит песню сам.
Future<Source> songSource(String track, Uri url, Future<http.Response> Function() download) async => UrlSource('$url');
