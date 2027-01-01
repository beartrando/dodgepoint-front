import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart' as ap;
// ignore: depend_on_referenced_packages
import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/zone_art.dart';
import 'package:front/features/game/presentation/sight_cone.dart';
import 'package:front/infrastructure/audio/audio_player.dart';

/// Кадр боя командосов не дорожает к концу боя (TASK-314).
void main() {
  test('тень для бойца — та же, что посчитанная без него с нуля', () {
    final random = math.Random(5);
    const from = Vec2(1000, 1000);

    for (var k = 0; k < 48; k++) {
      final columns = [for (var i = 0; i < 60; i++) BattleColumn(Vec2(random.nextDouble() * 2000, random.nextDouble() * 2000), 20 + random.nextDouble() * 60)];
      final bodies = [for (var i = 0; i < 6; i++) BattleColumn(Vec2(700 + random.nextDouble() * 600, 700 + random.nextDouble() * 600), 18)];
      SightCone cone(List<BattleColumn> bodies) => SightCone(
        from: from,
        facing: random.nextDouble() * 12 - 6,
        angle: const [0.0, 1.57, 3.14, 2 * math.pi][k % 4],
        reach: 1000,
        near: const [30.0, 300.0, 600.0][k % 3],
        columns: columns,
        bodies: bodies,
      );
      final whole = cone(bodies);

      for (final body in bodies) {
        final own = whole.without(body.center, 18);
        final fresh = SightCone(from: from, facing: whole.facing, angle: whole.half * 2, reach: 1000, near: own.near, columns: columns, bodies: own.bodies);

        expect(own.bodies, isNot(contains(body)));
        for (final point in fresh.outline) {
          expect(own.outline.map((p) => (p - point).length).fold(double.infinity, math.min), lessThan(1e-6));
        }
      }
    }
  });

  test('ловушки за экраном не рисуются', () {
    final now = DateTime(2027);
    BattleState state(double x) => BattleState(
      id: 'b',
      status: BattleStatus.started,
      mapWidth: 4000,
      mapHeight: 4000,
      participants: const [],
      projectiles: const [],
      pickups: const [],
      receivedAt: now,
      zones: [BattleZone(kind: BonusKind.trap, ownerId: 'x', center: Vec2(x, 100), radius: 20, until: now.add(const Duration(minutes: 1)))],
    );
    int bytes(double x) {
      final recorder = PictureRecorder();
      ZoneArt().paintTraps(Canvas(recorder), state(x), null, now, const Rect.fromLTWH(0, 0, 200, 200));
      return recorder.endRecording().approximateBytesUsed;
    }

    expect(bytes(1000), lessThan(bytes(100)));
    // Край ловушки ещё виден.
    expect(bytes(225), bytes(100));
  });

  testWidgets('звуки не спрашивают у системы позицию в каждом кадре', (tester) async {
    final platform = _Platform();
    AudioplayersPlatformInterface.instance = platform;
    GlobalAudioplayersPlatformInterface.instance = _Global();
    final player = AudioPlayer(player: AudioPlayer.withoutPosition()..audioCache = _Cache());

    for (var i = 0; i < 5; i++) {
      unawaited(player.play('hit.wav'));
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(platform.played, greaterThan(0));
    expect(platform.polls, 0);
  });
}

class _Platform extends AudioplayersPlatformInterface {
  int polls = 0;
  int played = 0;
  final _events = StreamController<AudioEvent>.broadcast();

  @override
  Future<void> create(String playerId) async {}

  @override
  Stream<AudioEvent> getEventStream(String playerId) => _events.stream;

  @override
  Future<int?> getCurrentPosition(String playerId) async {
    polls++;
    return 0;
  }

  @override
  Future<void> setSourceUrl(String playerId, String url, {bool? isLocal, String? mimeType}) async =>
      _events.add(const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true));

  @override
  Future<void> resume(String playerId) async => played++;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _Global extends GlobalAudioplayersPlatformInterface {
  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _Cache extends ap.AudioCache {
  @override
  Future<String> loadPath(String fileName) async => '/$fileName';
}
