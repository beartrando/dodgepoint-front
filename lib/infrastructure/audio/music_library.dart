import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;

/// Откуда играть песню: скачанный файл или, в браузере, сама ссылка.
typedef SongCache = Future<Source> Function(String track, Uri url, Future<http.Response> Function() download);

/// Песни в хранилище (TASK-254): «альбом/песня-версия», файл — <адрес>/<песня>.mp3. Версия в имени:
/// файл под одним именем не меняется, поэтому скачивается один раз. Загружает их tools/make/music/upload.py (корневой репозиторий).
class MusicLibrary {
  static const String defaultUrl = 'https://media.beartrando.org/uat/music';

  /// Играет, когда в админке ничего не отмечено.
  static const String defaultAlbum = 'vikings';
  static const Duration timeout = Duration(seconds: 20);
  static final RegExp _track = RegExp(r'^[a-z0-9-]+/[a-z0-9-]+$');

  final String baseUrl;
  final Future<http.Response> Function(Uri url) get;
  final SongCache cache;

  List<String>? _defaults;

  MusicLibrary({required this.baseUrl, required this.get, required this.cache});

  Future<Source> source(String track) {
    if (!_track.hasMatch(track)) throw FormatException('Bad track name: $track');
    final url = Uri.parse('$baseUrl/$track.mp3');

    return cache(track, url, () => _download(url));
  }

  Future<List<String>> defaultTracks() async {
    final known = _defaults;
    if (known != null) return known;

    final list = jsonDecode(utf8.decode((await _download(Uri.parse('$baseUrl/albums.json'))).bodyBytes)) as Map<String, dynamic>;
    final album = (list['albums'] as List).firstWhere((album) => album['name'] == defaultAlbum);

    return _defaults = [for (final track in album['tracks'] as List) track['id'] as String];
  }

  Future<http.Response> _download(Uri url) async {
    final response = await get(url).timeout(timeout);
    if (response.statusCode != 200) throw http.ClientException('HTTP ${response.statusCode}', url);

    return response;
  }
}
