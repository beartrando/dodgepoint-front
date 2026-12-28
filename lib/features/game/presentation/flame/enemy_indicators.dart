import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';
import 'package:front/features/game/presentation/flame/distance_labels.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/magnet_indicator.dart';
import 'package:front/features/game/presentation/flame/sword_skins.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Ближайшие противники за краем экрана (TASK-195), у края, как магнит (TASK-143): схема соперника —
/// его предмет и вокруг столько колец, сколько у него рядов, — стрелка в его сторону и расстояние.
/// Выбранная цель показана на любом расстоянии, стрелка на неё — своего цвета.
class EnemyIndicators extends Component {
  final BattleView view;
  final double Function() zoom;
  final double Function() angle;
  final Anchor Function() anchor;
  final Vec2 Function() shift;
  final Vector2 Function() viewportSize;

  /// Противников вне обзора не выдавать (TASK-262).
  final bool Function() blind;

  static bool _never() => false;

  /// Докуда от игрока видны указатели, ед; показаны все, кто ближе, и выбранная цель.
  static const double range = 600;

  /// Больше колец не рисуется: указатель занял бы пол-экрана.
  static const int maxRings = 8;

  static const double _core = 15;
  static const double _ringGap = 3;
  static const double _arrowSize = 10;

  EnemyIndicators({
    required this.view,
    required this.zoom,
    required this.angle,
    required this.anchor,
    required this.shift,
    required this.viewportSize,
    this.blind = _never,
  });

  final _back = Paint()..color = const Color(0xB3101820);
  final _ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;
  final _enemyArrow = Paint()..color = GamePalette.enemy;
  final _targetArrow = Paint()..color = GamePalette.target;
  final _team = Paint();
  final Map<(SwordSkin, HandPower), Picture> _items = {};
  final _labels = DistanceLabels();

  /// Рядов, в которых есть мечи.
  static int rows(BattleParticipant p) => p.swords.where((row) => row.count > 0).length;

  static double _outer(BattleParticipant p) => _core + _ringGap * math.min(maxRings, rows(p));

  /// Кого показывать, от дальнего к ближнему: ближний рисуется поверх.
  static List<BattleParticipant> choose(BattleState state, BattleParticipant me, bool Function(BattleParticipant) hidden) {
    double distance(BattleParticipant p) => (p.position - me.position).length;

    return [
      for (final p in state.participants)
        if (p.isActive && !p.isFriend(me) && (distance(p) <= range || p.profileId == me.targetId) && hidden(p)) p,
    ]..sort((a, b) => distance(b).compareTo(distance(a)));
  }

  @override
  void render(Canvas canvas) {
    final me = view.me;
    final state = view.value;
    if (me == null || state == null || !me.isActive || blind()) return;

    final now = DateTime.now();
    final size = viewportSize();
    final origin = Offset(size.x * anchor().x, size.y * anchor().y);
    final mine = view.extrapolate(me.position, me.velocity, now, key: me.profileId);
    Vec2 at(BattleParticipant p) => view.extrapolate(p.position, p.velocity, now, key: p.profileId);
    Offset direction(BattleParticipant p) {
      final rel = CameraRotation.worldToScreen(at(p) - mine - shift(), angle());
      return Offset(rel.x, rel.y) * zoom();
    }

    bool hidden(BattleParticipant p) {
      final screen = origin + direction(p);
      final r = p.radius * zoom();
      return screen.dx < -r || screen.dy < -r || screen.dx > size.x + r || screen.dy > size.y + r;
    }

    // Базы (TASK-209) — на любом расстоянии, под указателями противников.
    for (final base in state.bases) {
      if (base.isBroken) continue;
      final rel = CameraRotation.worldToScreen(base.center - mine - shift(), angle());
      final dir = Offset(rel.x, rel.y) * zoom();
      final screen = origin + dir;
      final r = base.radius * zoom();
      if (screen.dx >= -r && screen.dy >= -r && screen.dx <= size.x + r && screen.dy <= size.y + r) continue;
      final pos = MagnetIndicator.edgePoint(origin, dir, Size(size.x, size.y), _core + _arrowSize + 5);
      if (pos == null) continue;

      _team.color = GamePalette.team(base.team, view.side);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.drawCircle(Offset.zero, _core + 1, _back);
      canvas.drawPath(_tower, _team);
      canvas.save();
      canvas.rotate(math.atan2(dir.dy, dir.dx));
      canvas.translate(_core + 3, 0);
      canvas.drawPath(_arrow, _team);
      canvas.restore();
      final label = _labels.of((base.center - mine).length);
      final below = dir.dy < dir.distance * 0.5;
      label.paint(canvas, Offset(-label.width / 2, below ? _core + 2 : -_core - 2 - label.height));
      canvas.restore();
    }

    for (final p in choose(state, me, hidden)) {
      final dir = direction(p);
      final outer = _outer(p);
      final pos = MagnetIndicator.edgePoint(origin, dir, Size(size.x, size.y), outer + _arrowSize + 5);
      if (pos == null) continue;

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      _paintEnemy(canvas, p, HandPower.of(p.skin, me), outer);
      canvas.save();
      canvas.rotate(math.atan2(dir.dy, dir.dx));
      canvas.translate(outer + 3, 0);
      canvas.drawPath(_arrow, p.profileId == me.targetId
          ? _targetArrow
          : p.team > 0
              ? (_team..color = GamePalette.team(p.team, view.side))
              : _enemyArrow);
      canvas.restore();

      final label = _labels.of((at(p) - mine).length);
      // Под указателем; стрелка смотрит вниз — над ним, чтобы её не закрыть.
      final below = dir.dy < dir.distance * 0.5;
      label.paint(canvas, Offset(-label.width / 2, below ? outer + 2 : -outer - 2 - label.height));
      canvas.restore();
    }
  }

  static final _arrow = Path()
    ..moveTo(_arrowSize, 0)
    ..lineTo(0, -_arrowSize * 0.7)
    ..lineTo(0, _arrowSize * 0.7)
    ..close();

  /// Башня с зубцами — значок базы.
  static final _tower = Path()
    ..addPolygon(const [
      Offset(-9, 9), Offset(-9, -9), Offset(-5, -9), Offset(-5, -5), Offset(-2, -5), Offset(-2, -9), //
      Offset(2, -9), Offset(2, -5), Offset(5, -5), Offset(5, -9), Offset(9, -9), Offset(9, 9),
    ], true);

  void _paintEnemy(Canvas canvas, BattleParticipant p, HandPower power, double outer) {
    canvas.drawCircle(Offset.zero, outer + 1, _back);

    if (!p.isSwordsman) {
      WeaponVisuals.paintGlyph(canvas, Offset.zero, _core * 1.4, p.primary?.pattern ?? WeaponPattern.single, GamePalette.enemy);
      return;
    }

    _ring.color = SwordShape.accent(p.skin, power);
    for (var i = 1; i <= math.min(maxRings, rows(p)); i++) {
      canvas.drawCircle(Offset.zero, _core + _ringGap * i - _ringGap / 2, _ring);
    }
    canvas.drawPicture(_items.putIfAbsent((p.skin, power), () => _item(p.skin, power)));
  }

  /// Предмет стоймя посередине, по высоте — внутри первого кольца.
  static Picture _item(SwordSkin skin, HandPower power) {
    const shape = SwordShape(13, 10);
    final height = skin == SwordSkin.blade ? shape.length : shape.length / 2 * 1.25;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(_core * 1.8 / height)
      ..rotate(-math.pi / 2)
      ..translate(-(shape.start + shape.tip) / 2, 0);
    shape.paint(canvas, skin, power: power, wounded: false);

    return recorder.endRecording();
  }

  @override
  void onRemove() {
    for (final picture in _items.values) {
      picture.dispose();
    }
    _items.clear();
    _labels.dispose();
    super.onRemove();
  }
}
