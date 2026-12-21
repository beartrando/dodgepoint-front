import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/projectile_flight.dart';

/// Снаряды битвы на соединении (TASK-126). Сервер шлёт снаряд при появлении и если он отклонился
/// от расчёта, дальше полёт считается здесь; об исчезновении сервер сообщает.
class KnownProjectiles {
  String? _battleId;

  /// Снаряд и момент времени мира, на который он прислан, мс.
  final Map<String, (battle_proto.BattleProjectile, int)> _projectiles = {};

  /// Учесть снимок и вернуть все снаряды на его момент. Вызывать для каждого снимка по порядку.
  List<BattleProjectile> apply(battle_proto.BattleObject battle) {
    if (!battle.projectileChanges || battle.id != _battleId) _projectiles.clear();
    _battleId = battle.id;

    final time = battle.projectileTimeMs;

    battle.removedProjectileIds.forEach(_projectiles.remove);
    for (final projectile in battle.projectiles) {
      _projectiles[projectile.id] = (projectile, time);
    }

    return List.unmodifiable([
      for (final (projectile, at) in _projectiles.values)
        if (at == time)
          BattleConverter.projectileFromProto(projectile)
        else
          BattleConverter.projectileFromProto(projectile, flight: ProjectileFlight.of(projectile, (time - at) / 1000)),
    ]);
  }
}
