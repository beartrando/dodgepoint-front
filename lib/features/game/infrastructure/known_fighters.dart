import 'dart:math' as math;

import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_arena.dart';

/// Бойцы с провода (TASK-252) — обратно в participants. Дальше снимок разбирается как раньше.
/// Кто под каким номером, приходит не в каждом снимке и помнится до смены битвы.
class KnownFighters {
  static const double _turn = 2 * math.pi / 65536;

  String? _battleId;
  final Map<int, String> _names = {};

  /// Боец по номеру; 0 и неизвестный — пусто.
  String nameOf(int number) => _names[number] ?? '';

  /// Вызывать для каждого снимка по порядку, до разбора снарядов: их владельцы — тоже номера.
  void apply(battle_proto.BattleObject battle, BattleArena arena) {
    if (battle.id != _battleId) _names.clear();
    _battleId = battle.id;

    for (final name in battle.fighters.names) {
      _names[name.number] = name.profileId;
    }

    battle.participants
      ..clear()
      ..addAll([
        for (final f in battle.fighters.list)
          // Имя пропущено вместе со снимком: придёт в течение секунды.
          if (_names.containsKey(f.number)) _participant(f, arena),
      ]);
    battle.clearFighters();

    for (final beam in battle.beams) {
      beam.ownerId = nameOf(beam.owner);
    }
    for (final zone in battle.zones) {
      zone.ownerId = nameOf(zone.owner);
    }
  }

  battle_proto.BattleParticipant _participant(battle_proto.BattleFighter f, BattleArena arena) {
    final growth = f.growth / 100;
    final rate = f.spinRate == 0 ? 1.0 : f.spinRate / 1000;
    final shapes = [
      for (var i = 0; i < f.swordRows.length; i++) _shape(f.swordRows[i], i, arena),
    ];

    final p = battle_proto.BattleParticipant()
      ..profileId = nameOf(f.number)
      ..state = f.state
      ..connected = !f.disconnected
      ..position = _vec(f.x / 10, f.y / 10)
      ..velocity = _vec(f.vx / 10, f.vy / 10)
      ..radius = f.radius / 100
      ..lives = (f.lives / 100).ceil()
      ..livesExact = f.lives / 100
      ..targetId = nameOf(f.target)
      ..aim = _vec(f.aimX / 1000, f.aimY / 1000)
      ..lastIntentSeq = f.lastIntentSeq
      ..power = f.power
      ..skin = f.skin
      ..canUpgrade = f.canUpgrade
      ..victoryProgress = f.victoryProgress / 10000
      ..team = f.team
      ..respawns = f.respawns
      ..fireRange = f.fireRange / 10
      ..armorAngle = f.armor * _turn
      ..armorArc = f.armorArc / 10 * math.pi / 180
      ..armorRadius = f.armorRadius / 10
      ..strikes = f.strikes
      ..haste = f.haste
      ..weapon = f.weapon
      ..exitReason = f.exitReason
      ..swordRadius = shapes.isEmpty ? 0 : arena.swordRadius
      ..swordReach = shapes.isEmpty ? 0 : shapes.last.reach + growth
      ..effects.addAll(f.effects)
      ..swordRows.addAll([
        for (var i = 0; i < shapes.length; i++) _row(f.swordRows[i], shapes[i], growth, rate),
      ]);
    if (f.hasPrimary()) p.primary = f.primary;
    if (f.hasInvulnerableUntil()) p.invulnerableUntil = f.invulnerableUntil;

    return p;
  }

  static SwordRowShape _shape(battle_proto.BattleFighterRow row, int index, BattleArena arena) {
    if (row.hasShape()) return shapeFromProto(row.shape);

    return index < arena.swordRows.length ? arena.swordRows[index] : const SwordRowShape();
  }

  static SwordRowShape shapeFromProto(battle_proto.BattleSwordRowShape shape) => SwordRowShape(
    capacity: shape.capacity,
    hilt: shape.hilt,
    length: shape.length,
    reach: shape.reach,
    spin: shape.spin,
  );

  static battle_proto.BattleSwordRow _row(battle_proto.BattleFighterRow row, SwordRowShape shape, double growth, double rate) {
    final spin = shape.spin * rate;
    final swords = row.swords;
    final angles = <double>[];
    final velocities = <double>[];

    for (var i = 0; i + 2 < swords.length; i += 3) {
      angles.add((swords[i] | swords[i + 1] << 8) * _turn);
      velocities.add(swords[i + 2].toSigned(8) / 127 * spin);
    }

    return battle_proto.BattleSwordRow()
      ..count = row.count
      ..capacity = shape.capacity
      ..phase = row.phase * _turn
      ..spin = spin
      ..hilt = shape.hilt + growth
      ..length = shape.length
      ..wounded = row.wounded
      ..angles.addAll(angles)
      ..velocities.addAll(velocities);
  }

  static battle_proto.Vec2 _vec(double x, double y) => battle_proto.Vec2()
    ..x = x
    ..y = y;
}
