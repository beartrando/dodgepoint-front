import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Песня скачивается один раз и лежит в кеше приложения; система может его очистить — скачается снова.
Future<Source> songSource(String track, Uri url, Future<http.Response> Function() download, {Directory? directory}) async {
  final root = directory ?? await getApplicationCacheDirectory();
  final file = File('${root.path}/music/$track.mp3');

  if (!await file.exists()) {
    final bytes = (await download()).bodyBytes;
    await file.parent.create(recursive: true);
    // Через временный файл: прерванная запись не останется под настоящим именем.
    final part = await File('${file.path}.part').writeAsBytes(bytes, flush: true);
    await part.rename(file.path);
  }

  return DeviceFileSource(file.path);
}
