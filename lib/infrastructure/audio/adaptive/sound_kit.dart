import 'dart:convert';
import 'dart:typed_data';

/// Одна запись набора: сами отсчёты и высота по MIDI (у ударных 0).
class KitSound {
  final Int16List samples;
  final int note;

  const KitSound(this.samples, this.note);
}

/// Одиночные удары и ноты, из которых собирается адаптивная музыка (TASK-279).
/// Файл делает tool/generate_music_kit.py, там же его устройство.
class SoundKit {
  static const String asset = 'assets/audio/music/kit.pcm';

  final int rate;
  final Map<String, List<KitSound>> _sounds;

  SoundKit(this.rate, this._sounds);

  factory SoundKit.parse(ByteData file) {
    // Своя копия: у ресурса приложения начало может быть не выровнено.
    final bytes = Uint8List.fromList(file.buffer.asUint8List(file.offsetInBytes, file.lengthInBytes));
    final length = ByteData.sublistView(bytes).getUint32(0, Endian.little);
    final head = jsonDecode(utf8.decode(Uint8List.sublistView(bytes, 4, 4 + length))) as Map<String, dynamic>;
    final samples = Int16List.sublistView(bytes, 4 + length);

    return SoundKit(head['rate'] as int, {
      for (final MapEntry(:key, :value) in (head['sounds'] as Map<String, dynamic>).entries)
        key: [
          for (final s in value as List)
            KitSound(Int16List.sublistView(samples, s['at'] as int, (s['at'] as int) + (s['size'] as int)), s['note'] as int),
        ],
    });
  }

  /// Запись [name], ближайшая по высоте к [note]; у ударных — вариант номер [take].
  KitSound pick(String name, int note, int take) {
    final takes = _sounds[name]!;
    if (takes.first.note == 0) return takes[take % takes.length];

    return takes.reduce((a, b) => (b.note - note).abs() < (a.note - note).abs() ? b : a);
  }
}
