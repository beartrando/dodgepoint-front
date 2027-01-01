import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/sight_cone.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/infrastructure/audio/audio_player.dart';

/// Звуки событий Shadow Commandos Zone (TASK-311).
enum CombatSound {
  hit,
  shield,
  kill,
  death,
  flash,
  trap,
  pickup;

  String get asset => 'audio/effects/combat-$name.wav';
}

/// Что слышит боец: только то, что видит сам или что случилось с ним; дальше — тише. Наблюдатель слышит то же, что его боец.
/// Событий сервер не шлёт — они видны по разнице снимков.
class CombatSounds {
  /// Один и тот же звук — не чаще.
  static const Duration minGap = Duration(milliseconds: 70);

  /// Докуда видно по прямой, ед: до угла экрана. На расстоянии [fade] звук самый тихий.
  static const double reach = 700;
  static const double fade = 700;
  static const double quietest = 0.15;

  /// Насколько дальше касания может оказаться подобравший: между снимками он успевает отбежать.
  static const double _grab = 40;

  final List<AudioPlayer> players;
  final bool Function() enabled;
  final DateTime Function() now;

  BattleState? _last;
  int _killId = 0;
  int _next = 0;
  final Map<CombatSound, DateTime> _played = {};

  CombatSounds({required this.players, required this.enabled, this.now = DateTime.now});

  /// Другой экран или бой: прежний снимок к новым событиям не относится.
  void reset() => _last = null;

  void observe(BattleState state, BattleParticipant? me) {
    final sounds = hear(state, me);
    if (!enabled()) return;

    final at = now();
    for (final MapEntry(key: sound, value: volume) in sounds.entries) {
      final last = _played[sound];
      if (last != null && at.difference(last) < minGap) continue;
      _played[sound] = at;
      unawaited(players[_next].play(sound.asset, volume: volume));
      _next = (_next + 1) % players.length;
    }
  }

  /// Что слышно в новом снимке и как громко: одинаковые события — один звук, самый громкий.
  Map<CombatSound, double> hear(BattleState state, BattleParticipant? me) {
    final before = _last;
    _last = state.isMelee ? state : null;
    final known = _killId;
    _killId = state.kills.fold(before?.id == state.id ? known : 0, (id, kill) => math.max(id, kill.id));
    if (before == null || !state.isMelee || before.id != state.id || me == null) return const {};

    final sounds = <CombatSound, double>{};
    void add(CombatSound sound, double volume) {
      if (volume > (sounds[sound] ?? 0)) sounds[sound] = volume;
    }

    // Добитого и себя убитого слышно особо, а не как обычный удар.
    final special = <String>{};
    for (final kill in state.kills) {
      if (kill.id <= known || kill.killerId != me.profileId && kill.victimId != me.profileId) continue;
      add(kill.victimId == me.profileId ? CombatSound.death : CombatSound.kill, 1);
      special.add(kill.victimId);
    }

    final cone = SightCone.of(state, me, me.position, me.armorAngle, reach);
    double volume(BattleParticipant p) => p.profileId == me.profileId
        ? 1
        : BattleState.isRevealed(p) || !BattleState.hides(p, me) && cone.without(p.position, p.radius).touches(p.position, p.radius)
        ? _volume(p.position - me.position)
        : 0;

    for (final p in state.participants) {
      final was = before.participant(p.profileId);
      if (was == null || !p.isActive || !was.isActive) continue;

      if (p.lives < was.lives) {
        if (!special.contains(p.profileId)) add(CombatSound.hit, volume(p));
      } else if (_charges(p, state) < _charges(was, state)) {
        add(CombatSound.shield, volume(p));
      }
      if (_starts(BonusKind.trap, was, p)) add(CombatSound.trap, volume(p));
      if (_starts(BonusKind.reveal, was, p)) add(CombatSound.flash, volume(p));
    }

    final left = {for (final p in state.pickups) p.id};
    for (final pickup in before.pickups) {
      if (left.contains(pickup.id)) continue;
      final taker = _taker(state, before, pickup);
      if (taker != null) add(CombatSound.pickup, volume(taker));
    }

    return sounds;
  }

  static double _volume(Vec2 way) => math.max(quietest, 1 - way.length / fade);

  /// Сколько щитов; время которых вышло, не считаются: они пропали не от удара.
  static int _charges(BattleParticipant p, BattleState state) {
    final shield = p.effect(BonusKind.shield);
    return shield == null || shield.remaining(state.receivedAt) <= 0 ? 0 : shield.charges;
  }

  static bool _starts(BonusKind kind, BattleParticipant was, BattleParticipant p) => was.effect(kind) == null && p.effect(kind) != null;

  /// Кто подобрал пропавший лутбокс; null — никто: он объединился с соседним.
  static BattleParticipant? _taker(BattleState state, BattleState before, BattlePickup pickup) {
    BattleParticipant? taker;
    var nearest = double.infinity;
    for (final p in state.participants) {
      if (!p.isActive || state.isDown(p)) continue;
      final distance = (p.position - pickup.position).length - p.radius - pickup.radius;
      if (distance <= _grab && distance < nearest) (taker, nearest) = (p, distance);
    }
    if (taker == null) return null;

    final counts = {for (final p in before.pickups) p.id: p.count};
    final merged = state.pickups.any((p) =>
        p.bonus == pickup.bonus && p.count > (counts[p.id] ?? 0) && p.count > pickup.count && (p.position - pickup.position).length < (p.radius + pickup.radius) * 4);
    return merged ? null : taker;
  }
}

final combatSoundsProvider = Provider<CombatSounds>((ref) {
  final players = List.generate(6, (_) => AudioPlayer());
  ref.onDispose(() {
    for (final player in players) {
      unawaited(player.dispose());
    }
  });
  return CombatSounds(players: players, enabled: () => ref.read(settingProvider).effectsSoundEnabled.value);
});
