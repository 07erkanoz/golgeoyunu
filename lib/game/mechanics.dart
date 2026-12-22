import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'feedback.dart';
import 'audio.dart';
import 'entities.dart';
import 'golge_game.dart';
import 'level.dart';
import 'levels.dart';
import 'palette.dart';
import 'persist.dart';

/// Üstüne basılabilen hareketli zeminlerin ortak tabanı. Yalnızca üstten
/// katıdır (tek yönlü platform gibi); üstünde duranı her karede kendi
/// hareketi kadar taşır.
abstract class Deck extends PositionComponent with HasGameReference<GolgeGame> {
  Deck({required Vector2 position, required Vector2 size})
    : super(position: position, size: size, priority: 14);

  /// Bu karede ne kadar yer değiştirdi (binenleri taşımak için).
  final delta = Vector2.zero();

  /// false iken içinden düşülür (ör. kopup düşen kaya).
  bool get active => true;

  void moveTo(Vector2 p) {
    delta.add(p - position);
    position.setFrom(p);
  }

  /// Düşen ya da üstünde taşınan bir şeyin altı ([prevBottom] → [bottom])
  /// bu karede zemine değdi mi? Zeminin hem önceki hem şimdiki üstü hesaba
  /// katılır: üstünde taşınan, zemin bir karede 1 pikselden fazla inse de
  /// (takılan kare, hızlı inen kefe) içinden düşmez.
  bool catches(double prevBottom, double bottom) {
    final top = y;
    final prevTop = top - delta.y;
    return prevBottom <= math.max(prevTop, top) + 1 && bottom >= top;
  }

  @override
  void update(double dt) {
    delta.setZero();
    super.update(dt);
    step(math.min(dt, 1 / 30));
  }

  void step(double dt);

  /// Taş levha: pürüzlü kenarlı, üstüne ışık vuran.
  void drawSlab(Canvas canvas, {double alpha = 1, double shakeX = 0}) {
    final theme = game.level.def.theme;
    final w = size.x;
    final h = size.y;
    final ink = Paint()..color = kInk.withValues(alpha: alpha);
    canvas.save();
    canvas.translate(shakeX, 0);
    final rock = Path()
      ..moveTo(0, 2)
      ..lineTo(w * 0.3, 0)
      ..lineTo(w * 0.7, 1)
      ..lineTo(w, 3)
      ..lineTo(w - 4, h)
      ..lineTo(w * 0.62, h + 6)
      ..lineTo(w * 0.35, h + 3)
      ..lineTo(5, h)
      ..close();
    // Kule'de kesme taş, Gökyolu'nda ada kayası, sarnıçta ıslak taş:
    // çevresinin tonunda, kapkara değil.
    final stone = !Cartoon.on
        ? null
        : switch (theme) {
            LevelTheme.cliffs => (0xFF3E2E24, 0xFF15100D),
            LevelTheme.sky => (0xFF4A281C, 0xFF180C08),
            LevelTheme.cistern => (0xFF4E3626, 0xFF1A100C),
            _ => null,
          };
    if (stone != null) {
      ink.shader = ui.Gradient.linear(Offset.zero, Offset(0, h + 4), [
        Color(stone.$1).withValues(alpha: alpha),
        Color(stone.$2).withValues(alpha: alpha),
      ]);
    }
    canvas.drawPath(rock, ink);
    canvas.drawLine(
      const Offset(1, 1.5),
      Offset(w - 1, 2.5),
      Paint()
        ..color =
            (stone == null
                    ? const Color(0xFFD08A5A).withValues(alpha: 0.35)
                    : const Color(0xFFFFD8A0))
                .withValues(alpha: (stone == null ? 0.35 : 0.85) * alpha)
        ..strokeWidth = stone == null ? 1.2 : 1.8,
    );
    if (theme.airy || theme == LevelTheme.cliffs) {
      final root = Paint()
        ..color = kInk.withValues(alpha: alpha)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < 3; i++) {
        final x = w * (0.25 + i * 0.25);
        canvas.drawPath(
          Path()
            ..moveTo(x, h)
            ..quadraticBezierTo(x + 3, h + 8, x - 1, h + 14 + i * 3),
          root,
        );
      }
    }
    canvas.restore();
  }
}

/// İki nokta arasında yumuşakça gidip gelen kaya. Ayarı ([RockProfile])
/// bölüm verisinden gelir: yol, dönem, başlangıç anı, uçlarda bekleme,
/// basınca çalışma, genişlik.
class MovingRock extends Deck {
  MovingRock(
    Vector2 cell, {
    required bool vertical,
    this.profile = const RockProfile(),
  }) : _origin = Vector2(cell.x, cell.y),
       _axis = vertical ? Vector2(0, -1) : Vector2(1, 0),
       // Yan yana kayalar aynı anda inip kalkmasın: evre verilmezse konuma
       // bağlı.
       _t = profile.onStep
           ? 0
           : (profile.phase != null
                 ? profile.phase! * profile.period
                 : (cell.x / kTile * 0.9) % profile.period),
       super(
         position: Vector2(cell.x, cell.y),
         size: Vector2(kTile * profile.width.toDouble(), 14),
       );

  final RockProfile profile;
  final Vector2 _origin;
  final Vector2 _axis;
  double _t;

  /// Basınca çalışan kaya yolda mı (bir tur atıp başlangıçta durur).
  bool running = false;

  /// Oyuncu bu karede üstünde mi (oyuncu yazar).
  bool stoodOn = false;

  /// Dönem içindeki an → yolun ne kadarı (0 başlangıç, 1 uç). Uçlarda
  /// [RockProfile.pause] kadar bekler; arada yumuşak hızlanıp yavaşlar.
  double _along(double t) {
    final period = profile.period;
    final half = period / 2;
    final u = t % period;
    final move = math.max(0.05, half - profile.pause);
    final seg = u < half ? u : u - half;
    final e = seg < move ? 0.5 - 0.5 * math.cos(seg / move * math.pi) : 1.0;
    return u < half ? e : 1 - e;
  }

  @override
  void step(double dt) {
    if (profile.onStep) {
      if (!running && stoodOn) {
        running = true;
        GameAudio.instance.play('grind', volume: 0.5);
      }
      if (running) {
        _t += dt;
        if (_t >= profile.period) {
          _t = 0;
          running = false;
        }
      }
    } else {
      _t += dt;
    }
    stoodOn = false;
    moveTo(_origin + _axis * (profile.range * kTile * _along(_t)));
  }

  @override
  void render(Canvas canvas) => drawSlab(canvas);
}

/// Üstüne basılınca titreyip kopan, bir süre sonra yerine geri gelen kaya.
class CrumbleRock extends Deck {
  CrumbleRock(Vector2 cell)
    : _origin = Vector2(cell.x, cell.y),
      super(position: Vector2(cell.x, cell.y), size: Vector2(kTile * 2, 14));

  final Vector2 _origin;
  double _shake = -1;
  double _fall = -1;
  double _vy = 0;
  double _back = 0;

  bool stoodOn = false;

  @override
  bool get active => _fall < 0.12 && _back <= 0;

  /// Yerinde mi (kopmamış; sallanıyor olabilir).
  bool get atRest => _fall < 0 && _back <= 0;

  @override
  void step(double dt) {
    if (_back > 0) {
      _back -= dt;
      if (_back <= 0) {
        position.setFrom(_origin);
        _shake = -1;
        _fall = -1;
      }
      return;
    }
    if (_shake < 0 && _fall < 0 && stoodOn) {
      _shake = 0;
      GameAudio.instance.play('crumble', volume: 0.8);
      // Kırıntı dökülür: kayanın kopacağı görülür.
      game.dust(
        position + Vector2(size.x / 2, size.y),
        color: const Color(0xFF7A6A58),
        count: 8,
        falling: true,
      );
    }
    stoodOn = false;
    if (_shake >= 0 && _fall < 0) {
      _shake += dt;
      if (_shake > 0.55) {
        _fall = 0;
        _vy = 0;
      }
    }
    if (_fall >= 0) {
      _fall += dt;
      _vy = math.min(_vy + 1600 * dt, 800);
      moveTo(position + Vector2(0, _vy * dt));
      if (_fall > 2) _back = 3.5;
    }
  }

  @override
  void render(Canvas canvas) {
    if (_back > 0) return;
    final shakeX = _shake >= 0 && _fall < 0 ? math.sin(_shake * 70) * 1.5 : 0.0;
    drawSlab(canvas, alpha: (1 - (_fall - 1).clamp(0.0, 1.0)), shakeX: shakeX);
    if (_shake < 0 && _fall < 0) {
      // Çatlak: dikkatli bakan oyuncu kopacağını anlar.
      canvas.drawPath(
        Path()
          ..moveTo(size.x * 0.45, 0)
          ..lineTo(size.x * 0.52, 6)
          ..lineTo(size.x * 0.47, 11),
        Paint()
          ..color = const Color(0xFFD08A5A).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }
}

/// Karşı ağırlıklı asansörün bir kefesi.
class LiftPan extends Deck {
  LiftPan(Vector2 cell)
    : base = Vector2(cell.x, cell.y),
      super(position: Vector2(cell.x, cell.y), size: Vector2(kTile * 2, 10));

  final Vector2 base;

  /// Üstündeki ağırlık: oyuncu 1, sandık 2 (fil 3).
  int get load {
    var w = game.player?.riding == this ? 1 : 0;
    for (final c in game.world.children.whereType<Crate>()) {
      if (c.riding == this) w += c.weight;
    }
    return w;
  }

  @override
  void step(double dt) {}

  @override
  void render(Canvas canvas) {
    final wood = Paint()..color = const Color(0xFF241510);
    final lit = Paint()
      ..color = const Color(0xFFD08A5A).withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    // Kenarlı bir sepet: terazinin kefesi olduğu ilk bakışta anlaşılsın.
    // Çizim basılan yerden biraz içerde: yan yana iki kefe birbirine
    // yapışık tek tahta gibi görünmesin.
    const m = 3.0;
    final r = size.x - m;
    canvas.drawRect(Rect.fromLTRB(m, 0, r, 7), wood);
    canvas.drawRect(Rect.fromLTRB(m, -6, m + 4, 2), wood);
    canvas.drawRect(Rect.fromLTRB(r - 4, -6, r, 2), wood);
    canvas.drawPath(
      Path()
        ..moveTo(m + 4, 7)
        ..lineTo(r - 4, 7)
        ..lineTo(r - 10, 13)
        ..lineTo(m + 10, 13)
        ..close(),
      wood,
    );
    canvas.drawLine(Offset(m, 0.8), Offset(r, 0.8), lit);
    // Sepetin dış kenarları da ışık alır: iki kefenin arası seçilir.
    canvas.drawLine(Offset(m + 0.6, -6), Offset(m + 0.6, 7), lit);
    canvas.drawLine(Offset(r - 0.6, -6), Offset(r - 0.6, 7), lit);
    // Halatlar: makaraya kadar.
    final rope = Paint()
      ..color = kInk
      ..strokeWidth = 1.3;
    final top = -(position.y - base.y) - BalanceLift.ropeTop;
    canvas.drawLine(Offset(m + 2, -6), Offset(size.x / 2, top), rope);
    canvas.drawLine(Offset(r - 2, -6), Offset(size.x / 2, top), rope);
  }
}

/// Ağırlığa göre çalışan karşı ağırlıklı asansör: ağır kefe iner, öteki
/// çıkar; ağırlıklar eşitse olduğu yerde kalır.
class BalanceLift extends Component
    with HasGameReference<GolgeGame>, Persistent {
  // Kefelerden (14) sonra, sandık (17) ve oyuncudan (20) önce güncellenir:
  // böylece kefelerin bu karedeki hareketi binenlere aktarılır.
  BalanceLift(this.a, this.b, {this.travel = kTile * 4, this.levelling = false})
    : super(priority: 15);

  /// Terazi: iki kefe de yüklü ve ağırlıklar eşitse kefeler yavaşça aynı
  /// hizaya döner (asansörde eşit yük olduğu yerde kalır).
  final bool levelling;

  /// Bir kefenin inip çıkabildiği yol (en çok 4 kare).
  final double travel;
  static const double speed = 42;
  static const double ropeTop = kTile * 4;

  final LiftPan a;
  final LiftPan b;
  double _offset = 0;

  /// Kefeler aynı hizada mı?
  bool get level => _offset.abs() < 1;

  /// Kefeleri hizaya getirir (terazi boşaltılınca).
  void reset() {
    _offset = 0;
    a.position.setFrom(a.base);
    b.position.setFrom(b.base);
  }

  @override
  String get persistKind => 'lift';

  @override
  Object? captureState() => _offset == 0 ? null : [_offset];

  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    final o = numbers(state, 1);
    if (o != null) {
      _offset = o[0].clamp(-travel, travel);
      a.position.setFrom(a.base + Vector2(0, _offset));
      b.position.setFrom(b.base - Vector2(0, _offset));
    }
    return [this];
  }

  @override
  void update(double dt) {
    dt = math.min(dt, 1 / 30);
    final diff = a.load - b.load;
    if (diff == 0 && levelling && a.load > 0 && _offset != 0) {
      final step = speed * 0.5 * dt;
      _offset = _offset.abs() <= step ? 0 : _offset - _offset.sign * step;
      GameAudio.instance.play('creak', volume: 0.4, minGapMs: 900);
    } else if (diff != 0) {
      final before = _offset;
      _offset = (_offset + diff.sign * speed * dt).clamp(-travel, travel);
      if (_offset != before) {
        GameAudio.instance.play('creak', volume: 0.5, minGapMs: 900);
      }
    }
    a.moveTo(a.base + Vector2(0, _offset));
    b.moveTo(b.base - Vector2(0, _offset));
  }

  @override
  void render(Canvas canvas) {
    // Makaralar ve iki kefeyi bağlayan halat.
    final pa = Offset(a.base.x + a.size.x / 2, a.base.y - ropeTop);
    final pb = Offset(b.base.x + b.size.x / 2, b.base.y - ropeTop);
    final ink = Paint()..color = kInk;
    canvas.drawLine(pa, pb, ink..strokeWidth = 1.6);
    // Makaralar kefeler hareket ettikçe döner: ağırlığın etkisi görünür.
    final spoke = Paint()
      ..color = const Color(0xFFD08A5A).withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    for (final (p, dir) in [(pa, 1.0), (pb, -1.0)]) {
      canvas.drawCircle(p, 9, ink);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(dir * _offset / 9);
      for (var k = 0; k < 4; k++) {
        canvas.rotate(math.pi / 4);
        canvas.drawLine(const Offset(-7, 0), const Offset(7, 0), spoke);
      }
      canvas.restore();
      canvas.drawCircle(
        p,
        9,
        Paint()
          ..color = const Color(0xFFD08A5A).withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }
}

/// Hezarfen'in kanatları: Kule'nin tepesinde bulunur, süzülmeyi açar.
class WingsPickup extends PositionComponent with HasGameReference<GolgeGame> {
  WingsPickup(Vector2 cell)
    : super(position: cell + Vector2(kTile / 2, kTile - 6), priority: 18);

  double _t = 0;
  bool _taken = false;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final p = game.player;
    if (_taken || p == null || p.isDead) return;
    if ((p.center - position).length < 28) {
      _taken = true;
      game.collectWings();
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final glow = 0.6 + 0.4 * math.sin(_t * 2);
    canvas.drawCircle(
      const Offset(0, -10),
      30,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(0, -10), 30, [
          kWarmLight.withValues(alpha: 0.35 * glow),
          kWarmLight.withValues(alpha: 0),
        ]),
    );
    final cloth = Paint()
      ..color = const Color(0xFFE8D9C0).withValues(alpha: 0.9);
    final frame = Paint()
      ..color = kInk
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (final s in [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(0, -8)
        ..quadraticBezierTo(s * 10, -26, s * 22, -20)
        ..lineTo(s * 18, -14)
        ..lineTo(s * 14, -9)
        ..lineTo(s * 8, -5)
        ..close();
      canvas.drawPath(wing, cloth);
      canvas.drawPath(wing, frame);
    }
    canvas.drawLine(const Offset(0, -10), const Offset(0, 0), frame);
  }
}
