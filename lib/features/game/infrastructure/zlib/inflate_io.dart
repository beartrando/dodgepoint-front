import 'dart:io' show ZLibDecoder;

/// Распаковка zlib (TASK-171): телефон и десктоп — dart:io.
List<int>? inflate(List<int> data) => ZLibDecoder().convert(data);
