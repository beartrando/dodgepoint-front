import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:front/contracts/proto/battle.pb.dart' as proto;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart' as pt;
import 'package:front/features/game/domain/battle_arena.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/known_pickups.dart';
import 'package:front/features/game/infrastructure/known_projectiles.dart';
import 'package:front/features/game/infrastructure/wire_battle.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/dodge_game.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/ui/widgets/arena_canvas.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/teams_board.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Замер кадров боя на телефоне без сервера (TASK-242): нарисованный бой с заданным числом мечей и
/// лутбоксов. Снимки проходят тот же путь, что и настоящие: байты → proto → BattleState → BattleView.
///
///   flutter build apk --profile -t tool/frame_bench.dart --target-platform android-arm64 --dart-define=GAME=spinswordarena
///
/// Приложение ставится рядом с игрой (имя пакета с «.profile»), результаты — строки «BENCH» в logcat.
/// BENCH_LONG=минуты — вместо набора сцен одна самая тяжёлая, строка раз в полминуты.
const _long = int.fromEnvironment('BENCH_LONG');
const _seconds = int.fromEnvironment('BENCH_SECONDS', defaultValue: 6);

class Scene {
  final String name;
  final int swords;
  final int loot;

  /// Сколько одинаковых в лутбоксе: больше 20 — светится.
  final int count;

  /// Мечи всех ранены и посчитаны поштучно — как в драке.
  final bool hurt;
  final bool boost;
  final bool hud;

  /// Полный список лута в каждом снимке, а не изменения.
  final bool full;

  const Scene(
    this.name, {
    this.swords = 0,
    this.loot = 0,
    this.count = 1,
    this.hurt = false,
    this.boost = false,
    this.hud = false,
    this.full = false,
  });
}

const _scenes = [
  Scene('пусто'),
  Scene('интерфейс', hud: true),
  Scene('мечи 10', swords: 10),
  Scene('мечи 100', swords: 100),
  Scene('мечи 300', swords: 300),
  Scene('мечи 300 в драке', swords: 300, hurt: true),
  Scene('мечи 300 усилены', swords: 300, boost: true),
  Scene('лут 200', loot: 200),
  Scene('лут 1000', loot: 1000),
  Scene('лут 2000', loot: 2000),
  Scene('лут 2000 светится', loot: 2000, count: 60),
  Scene('лут 2000, список целиком', loot: 2000, full: true),
  Scene('всё', swords: 300, loot: 2000, count: 60, hurt: true, boost: true, hud: true),
  Scene('всё, список целиком', swords: 300, loot: 2000, count: 60, hurt: true, boost: true, hud: true, full: true),
];
const _heavy = 13;

const _bots = 19;
const _arena = 2100.0;
const _capacity = [6, 12, 24, 48, 96, 192];
const _hilt = [37.8, 69.8, 99.8, 117.8, 128.6, 135.1];
const _length = [50.0, 30.0, 18.0, 10.8, 6.5, 3.9];

/// Бой, который сам движется: 12 бойцов рядом с игроком, остальные вдалеке.
class Battle {
  final Scene scene;
  final _random = math.Random(1);
  final _known = KnownPickups();
  final _knownShots = KnownProjectiles();
  int tick = 0;

  /// Разбор снимков, мкс, и размер последнего.
  final parse = <int>[];
  int bytes = 0;

  Battle(this.scene);

  late final _loot = [
    for (var i = 0; i < scene.loot; i++)
      () {
        final a = _random.nextDouble() * 2 * math.pi, r = _arena * math.sqrt(_random.nextDouble());
        return (_arena + r * math.cos(a), _arena + r * math.sin(a));
      }(),
  ];

  static const _kinds = [
    proto.BonusKind.BONUS_SWORD,
    proto.BonusKind.BONUS_HEART,
    proto.BonusKind.BONUS_SPEED,
    proto.BonusKind.BONUS_SHIELD,
    proto.BonusKind.BONUS_MAGNET,
    proto.BonusKind.BONUS_BLAST,
  ];

  proto.BattlePickupGroup _group(int kind, Iterable<int> ids) => proto.BattlePickupGroup()
    ..kind = proto.PickupKind.PICKUP_LOOTBOX
    ..bonus = _kinds[kind]
    ..swordSkin = proto.SwordSkin.SWORD_SKIN_ROCK
    ..radius = 14
    ..count = scene.count
    ..ids.addAll(ids)
    ..positions.addAll([
      for (final i in ids) ...[_loot[i].$1.round(), _loot[i].$2.round()],
    ]);

  proto.BattleParticipant _participant(int i, double t) {
    // Игрок — в центре; 12 рядом, на расстоянии 120–420; остальные — у стены.
    final a = i * 2.4 + t * (i.isEven ? 0.25 : -0.25);
    final r = i == 0
        ? 0.0
        : i <= 12
        ? 120.0 + i * 25
        : 1500.0;
    final v = r * 0.25 * (i.isEven ? 1 : -1);
    final p = proto.BattleParticipant()
      ..profileId = 'p$i'
      ..state = proto.ParticipantState.PARTICIPANT_ACTIVE
      ..connected = true
      ..position = (proto.Vec2()
        ..x = _arena + r * math.cos(a)
        ..y = _arena + r * math.sin(a))
      ..velocity = (proto.Vec2()
        ..x = -v * math.sin(a)
        ..y = v * math.cos(a))
      ..radius = 18
      ..lives = 5
      ..livesExact = 5
      ..targetId = i == 0 ? 'p1' : 'p0'
      ..skin = [
        proto.SwordSkin.SWORD_SKIN_ROCK,
        proto.SwordSkin.SWORD_SKIN_SCISSORS,
        proto.SwordSkin.SWORD_SKIN_PAPER,
        proto.SwordSkin.SWORD_SKIN_BLADE,
      ][i % 4];
    if (scene.swords == 0) return p;

    p
      ..primary = (proto.BattleWeapon()..type = proto.WeaponType.WEAPON_TYPE_SWORDS)
      ..swordRadius = 18
      ..swordOrbit = 45;
    if (scene.boost) {
      p.effects.add(
        proto.BattleEffect()
          ..kind = proto.BonusKind.BONUS_WEAPON_BOOST
          ..strength = 2
          ..until = pt.Timestamp.fromDateTime(DateTime.now().add(const Duration(minutes: 1)).toUtc()),
      );
    }
    var left = scene.swords;
    for (var row = 0; row < 6 && left > 0; row++) {
      final count = math.min(left, _capacity[row]);
      left -= count;
      final spin = (row.isEven ? 1 : -1) * 1.57 * math.pow(2, row).toDouble() * 0.6;
      final wire = proto.BattleSwordRow()
        ..count = count
        ..capacity = _capacity[row]
        ..phase = (t * spin) % (2 * math.pi)
        ..spin = spin
        ..hilt = _hilt[row]
        ..length = _length[row]
        ..wounded = scene.hurt ? count ~/ 4 : 0;
      if (scene.hurt) {
        wire
          ..angles.addAll([for (var k = 0; k < count; k++) (t * spin + k * 2 * math.pi / count) % (2 * math.pi)])
          ..velocities.addAll(List.filled(count, spin));
      }
      p
        ..swordRows.add(wire)
        ..swordReach = _hilt[row] + _length[row];
    }
    return p;
  }

  Uint8List _snapshot() {
    final t = tick * 0.05;
    final first = tick <= 1 || scene.full;
    // Изменения: каждый шаг подобрали и появилось около 1 % лута.
    final ids = first
        ? List.generate(scene.loot, (i) => i)
        : List.generate(scene.loot ~/ 100, (i) => (tick * 31 + i * 97) % scene.loot);
    final battle = proto.BattleObject()
      ..id = 'bench-${scene.name}'
      ..status = proto.BattleStatus.STARTED
      ..tick = tick
      ..worldTimeMs = tick * 50
      ..pickupChanges = !first
      ..participants.addAll([for (var i = 0; i <= _bots; i++) _participant(i, t)])
      ..loot = (proto.BattlePickups()
        ..still.addAll([
          for (var kind = 0; kind < _kinds.length; kind++)
            if (ids.where((i) => i % _kinds.length == kind).toList() case final own when own.isNotEmpty)
              _group(kind, own),
        ]));
    return battle.writeToBuffer();
  }

  /// Снимки заранее: их сборка в замер попасть не должна. В долгом замере — по ходу.
  late final _ready = [
    if (_long == 0)
      for (var i = 0; i < (_seconds + 3) * 20; i++)
        () {
          tick++;
          return _snapshot();
        }(),
  ];
  int _shown = 0;

  void prepare() => _ready.length;

  BattleState next() {
    if (_ready.isEmpty) tick++;
    final data = _ready.isEmpty ? _snapshot() : _ready[math.min(_shown++, _ready.length - 1)];
    bytes = data.length;
    final watch = Stopwatch()..start();
    final battle = proto.BattleObject.fromBuffer(data);
    unwireBattle(battle, (_) => '');
    final state = BattleConverter.fromProto(
      battle,
      properties: _map,
      receivedAt: DateTime.now(),
      pickups: _known.apply(battle),
      projectiles: _knownShots.apply(battle),
    );
    parse.add(watch.elapsedMicroseconds);
    return state;
  }

  static const _map = BattleProperties(
    id: 'bench',
    status: BattleStatus.started,
    playerIds: [],
    mapWidth: _arena * 2,
    mapHeight: _arena * 2,
    arena: BattleArena(radius: _arena, swordLength: 50),
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  runApp(const _App());
}

class _App extends StatefulWidget {
  const _App();

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  final _view = BattleView('p0');
  late final _game = DodgeGame(view: _view, profiles: ParticipantProfiles());
  final _frames = <ui.FrameTiming>[];
  Scene _scene = _long > 0 ? _scenes[_heavy - 1] : _scenes.first;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addTimingsCallback(_frames.addAll);
    unawaited(_run());
  }

  Future<void> _run() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (_long > 0) {
      await _measure('всё, список целиком', _start(_scenes[_heavy]), const Duration(seconds: 15));
      final battle = _start(_scenes[_heavy - 1]);
      for (var i = 1; i <= _long * 2; i++) {
        await _measure('$i', battle, const Duration(seconds: 30));
      }
    } else {
      for (final scene in _scenes) {
        final battle = _start(scene);
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        await _measure(scene.name, battle, const Duration(seconds: _seconds));
      }
    }
    _timer?.cancel();
    debugPrint('BENCH|конец');
  }

  Timer? _timer;

  Battle _start(Scene scene) {
    final battle = Battle(scene)..prepare();
    setState(() => _scene = scene);
    _timer?.cancel();
    _view.value = null;
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) => _view.value = battle.next());
    return battle;
  }

  Future<void> _measure(String name, Battle battle, Duration time) async {
    _frames.clear();
    battle.parse.clear();
    await Future<void>.delayed(time);
    final frames = [..._frames];
    String at(Iterable<int> micros) {
      final sorted = micros.toList()..sort();
      String p(double q) =>
          sorted.isEmpty ? '-' : (sorted[(q * (sorted.length - 1)).round()] / 1000).toStringAsFixed(1);
      return '${p(0.5)}/${p(0.9)}';
    }

    debugPrint(
      'BENCH|$name|кадров/с ${(frames.length * 1000 / time.inMilliseconds).toStringAsFixed(0)}'
      '|build ${at(frames.map((f) => f.buildDuration.inMicroseconds))}'
      '|raster ${at(frames.map((f) => f.rasterDuration.inMicroseconds))}'
      '|разбор ${at(battle.parse)}|${battle.bytes} Б',
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ArenaCanvas(game: _game),
          if (_scene.hud)
            ValueListenableBuilder<BattleState?>(
              valueListenable: _view,
              builder: (context, battle, _) => battle == null
                  ? const SizedBox.shrink()
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        SafeArea(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < 2; i++)
                                Expanded(
                                  child: SizedBox(height: 300, child: VirtualJoystick(onChanged: (_) {})),
                                ),
                            ],
                          ),
                        ),
                        GameHud(
                          players: battle.activeCount,
                          lives: 5,
                          onBack: () {},
                          onRating: () {},
                          standing: const TeamsBoard(
                            bases: [
                              BattleBase(
                                team: 1,
                                center: Vec2.zero,
                                radius: 100,
                                health: 2000,
                                maxHealth: 3000,
                                power: 100,
                              ),
                              BattleBase(
                                team: 2,
                                center: Vec2.zero,
                                radius: 100,
                                health: 1000,
                                maxHealth: 3000,
                                power: 300,
                              ),
                            ],
                            myTeam: 1,
                          ),
                        ),
                      ],
                    ),
            ),
        ],
      ),
    ),
  );
}
