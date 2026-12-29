// Послушать адаптивную музыку без игры: накал сменяется по сценарию, звук — в WAV.
// dart run tool/render_adaptive_music.dart <куда.wav> [номер темы] [накал: 0..3 — весь файл один]
import 'dart:io';
import 'dart:typed_data';

import 'package:front/infrastructure/audio/adaptive/mixer.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';
import 'package:front/infrastructure/audio/adaptive/score_player.dart';
import 'package:front/infrastructure/audio/adaptive/sound_kit.dart';

/// Накал и сколько секунд он держится.
const _story = [(0, 8), (1, 12), (2, 24), (3, 18), (0, 6), (1, 8), (2, 14), (3, 10)];

void main(List<String> args) {
  final kit = SoundKit.parse(ByteData.sublistView(File(SoundKit.asset).readAsBytesSync()));
  final player = ScorePlayer(Score(args.length > 1 ? int.parse(args[1]) : 1), Mixer(kit));
  final story = args.length > 2 ? [(int.parse(args[2]), 30)] : _story;
  final sound = BytesBuilder();
  final watch = Stopwatch();
  var worst = 0;
  for (final (heat, seconds) in story) {
    for (var i = 0; i < seconds * 20; i++) {
      watch.start();
      final before = watch.elapsedMicroseconds;
      final chunk = player.render(kit.rate ~/ 20, Heat.values[heat]);
      worst = watch.elapsedMicroseconds - before > worst ? watch.elapsedMicroseconds - before : worst;
      watch.stop();
      sound.add(Uint8List.sublistView(chunk));
    }
  }
  final data = sound.takeBytes();
  final head = ByteData(44);
  void text(int at, String s) => [for (var i = 0; i < 4; i++) head.setUint8(at + i, s.codeUnitAt(i))];
  void u32(int at, int v) => head.setUint32(at, v, Endian.little);
  void u16(int at, int v) => head.setUint16(at, v, Endian.little);
  text(0, 'RIFF'); u32(4, 36 + data.length); text(8, 'WAVE'); text(12, 'fmt ');
  u32(16, 16); u16(20, 1); u16(22, 2); u32(24, kit.rate); u32(28, kit.rate * 4); u16(32, 4); u16(34, 16);
  text(36, 'data'); u32(40, data.length);
  File(args[0]).writeAsBytesSync([...head.buffer.asUint8List(), ...data]);
  stdout.writeln('${data.length ~/ 4 ~/ kit.rate} с, сведение ${watch.elapsedMilliseconds} мс, худший кусок $worst мкс');
}
