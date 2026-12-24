import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'audio.dart';
import 'entities.dart';
import 'feedback.dart' show LinkPulse;
import 'golge_game.dart';
import 'level.dart';
import 'persist.dart';
import 'puzzles.dart';

// XIII · Derinkuyu: yeraltı şehrinin yuvarlak taş kapıları. Değirmen taşı
// gibi iri, ortası delik taşlar; yalnızca içeriden, duvardaki yuvasına
// yuvarlanarak açılır ve kapanır. Dışarıdaki bekler, içerideki yaşar.
// Ayrıca şehrin üç hava kapağı ([NefesKapagi]): bölümün amacı.

/// Yuvarlak taş kapı: üç kare yüksek bir geçidi kapatır. İçeriden ([inside]
/// yönündeki yandan) ↑ ile yuvasına yuvarlanır, yine ↑ ile kapanır;
/// dışarıdan kıpırdamaz. Kapalıyken Sâye'yi de Kandilci'yi de geçirmez:
/// içerideki, dışarıdakini kapının ardında bırakabilir.
class RollingDoor extends Gate with Usable {
  RollingDoor(this.col, int row, {required this.inside, bool acik = false})
    : super(col, row - 2, row) {
    if (acik) {
      want = true;
      roll = 1;
    }
    _acik = acik;
  }

  /// Bölüm başında açık durur.
  late final bool _acik;

  final int col;

  /// İçerinin yönü: 1 sağ, -1 sol.
  final int inside;

  /// İstenen durum (açık mı) ve yuvarlanma (0 kapalı, 1 yuvasında).
  bool want = false;
  double roll = 0;
  double _nudge = 0;

  static const double radius = 46;

  /// Yuvası: kapının iç yanında, bu kadar uzakta.
  static const double travel = 2.3 * kTile;

  double get _cx => col * kTile + kTile / 2;
  double get _bottom => position.y + size.y;

  @override
  bool get solid => roll < 0.55;

  @override
  String get persistKind => 'rollingDoor';

  @override
  Object? captureState() => want == _acik ? null : (want ? 1 : 0);

  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    if (state == 1) {
      want = true;
      roll = 1;
    } else if (state == 0) {
      want = false;
      roll = 0;
    }
    return [this];
  }

  @override
  Rect toRect() => Rect.fromLTWH(
    col * kTile.toDouble(),
    position.y,
    kTile.toDouble(),
    size.y,
  );

  /// Nokta kapının iç yanında mı.
  bool isInside(Vector2 p) => (p.x - _cx) * inside > 0;

  @override
  bool canUse(Vector2 p) =>
      (p.x - _cx).abs() < 2.4 * kTile && (p.y - (_bottom - 16)).abs() < 34;

  @override
  void use() {
    final p = game.player;
    if (p == null) return;
    if (!isInside(p.center)) {
      // Dışarıdan itilen taş kıpırdar ama yerinden oynamaz.
      _nudge = 0.5;
      GameAudio.instance.play('creak', volume: 0.5, minGapMs: 400);
      game.hint('rollingDoorOutside');
      return;
    }
    want = !want;
    GameAudio.instance.play('grind', volume: 0.6);
    game.shake(1.5);
  }

  /// Kapanırken geçitte biri varsa taş ona çarpmadan durur.
  bool _blocked() {
    final r = toRect();
    final p = game.player;
    if (p != null && !p.isDead && p.toRect().overlaps(r)) return true;
    return game.world.children.whereType<Guard>().any(
      (g) => g.toRect().overlaps(r),
    );
  }

  @override
  void update(double dt) {
    _nudge = math.max(0, _nudge - dt);
    final target = want ? 1.0 : 0.0;
    var next = roll + (target - roll).clamp(-dt * 0.85, dt * 0.85);
    if (next < roll && next < 0.6 && _blocked()) next = math.max(roll, 0.6);
    roll = next;
  }

  @override
  void render(Canvas canvas) {
    // Yerel çizim: konum kapı sütununun 8 piksel sağında başlar.
    final base = Offset(_cx - position.x, size.y - radius);
    final open = base.translate(inside * travel, 0);
    // Duvardaki yuva: taş açılınca buraya oturur.
    canvas.drawCircle(
      open,
      radius + 4,
      Paint()..color = const Color(0xFF0A0706).withValues(alpha: 0.75),
    );
    final wobble = _nudge > 0 ? math.sin(_nudge * 60) * 1.5 : 0.0;
    final c = Offset.lerp(base, open, roll)!.translate(wobble, 0);
    final angle = inside * roll * travel / radius;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final disc = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          radius,
          const [Color(0xFF6E5C4A), Color(0xFF3A2E24), Color(0xFF1E1712)],
          const [0, 0.75, 1],
        ),
    );
    canvas.drawCircle(
      Offset.zero,
      radius - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFF120D0A),
    );
    // Yontu izleri: merkezden kenara oyuklar (döndükçe görünür).
    final chisel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFF241B14).withValues(alpha: 0.8);
    for (var i = 0; i < 9; i++) {
      final a = i * math.pi * 2 / 9;
      canvas.drawLine(
        Offset(math.cos(a) * 14, math.sin(a) * 14),
        Offset(
          math.cos(a + 0.12) * (radius - 6),
          math.sin(a + 0.12) * (radius - 6),
        ),
        chisel,
      );
    }
    canvas.drawArc(
      disc.deflate(6),
      -2.4,
      1.3,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFB08A62).withValues(alpha: 0.35),
    );
    // Ortadaki delik: içeriden sırıkla çevrilir.
    canvas.drawCircle(Offset.zero, 9, Paint()..color = const Color(0xFF070504));
    canvas.restore();
  }
}

/// Hava kapağı: Kandilcilerin taşla tıkadığı havalandırma ağzı. Altında ↑
/// basılı tutulunca taş ağır ağır yuvarlanıp ağzı açar (bırakılırsa yavaşça
/// geri döner: başındaki Kandilci'yi önce uzaklaştırmak gerekir). Kapalı
/// odadakini yalnız gölge açar: Sâye'nin gölgesi altında durunca döner.
/// Her kapak yolundaki kapıyı kaldırır; hepsi açılınca şehir nefes alır,
/// ana kuyudan yukarı rüzgâr eser ([Level.breathOpen]).
class NefesKapagi extends PositionComponent
    with HasGameReference<GolgeGame>, Persistent {
  NefesKapagi(Vector2 cell, {required this.gateCol, required this.golgeyle})
    : super(position: Vector2(cell.x + kTile / 2, cell.y + kTile), priority: 6);

  /// Açtığı kapının sütunu.
  final int gateCol;

  /// Yalnız gölge açar (kapalı oda).
  final bool golgeyle;

  bool open = false;
  double turn = 0;
  double _t = 0;
  double _since = 9;
  double _near = 0;

  /// Taşı çevirme süresi (saniye).
  double get turnTime => 1.8;

  /// Sözler (hints.dart): bölümün amacı, nasıl açıldığı, n. kapak açılınca.
  String get amac => 'nefesAmac';
  String get nasil => 'nefesKapak';
  String acildi(int n) => 'nefes$n';
  String get ses => 'grind';

  /// Yeni açıldı (alt türler sesini, görüntüsünü ekler).
  void opened() {}

  static const double _r = 23;
  static const Offset _agiz = Offset(0, -66);

  @override
  String get persistKind => 'nefesKapagi';

  @override
  Object? captureState() => open ? 1 : null;

  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    if (state == 1) {
      open = true;
      turn = 1;
    }
    return [this];
  }

  @override
  void onMount() {
    super.onMount();
    if (open) _breathe();
  }

  static Iterable<NefesKapagi> all(GolgeGame game) =>
      game.world.children.whereType<NefesKapagi>();

  void _breathe() {
    game.level.breathOpen = all(game).every((k) => k.open);
  }

  bool _turning() {
    final p = game.player;
    if (p == null || p.isDead) return false;
    if (golgeyle) {
      return p.shadowSent &&
          (p.shadowFeet.x - position.x).abs() < 16 &&
          (p.shadowFeet.y - position.y).abs() < 14;
    }
    return !game.cinematic &&
        game.controls.up &&
        p.onGround &&
        !p.shadowSent &&
        (p.center.x - position.x).abs() < 24 &&
        (p.center.y - position.y).abs() < 40;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _since += dt;
    final p = game.player;
    if (p == null) return;
    final d = p.center - position;
    final near = d.x.abs() < 6 * kTile && d.y.abs() < 4 * kTile;
    _near = (_near + (near ? dt : -dt) * 2).clamp(0.0, 1.0);
    if (open) return;
    if (near && !golgeyle) game.introduceOnce(nasil);
    if (_turning()) {
      turn += dt / turnTime;
      GameAudio.instance.play(ses, volume: 0.4, minGapMs: 700);
      if (turn >= 1) _open();
    } else {
      turn = math.max(0, turn - dt * 0.35);
    }
  }

  void _open() {
    turn = 1;
    open = true;
    _since = 0;
    final n = all(game).where((k) => k.open).length;
    _breathe();
    opened();
    GameAudio.instance.play('gust', volume: 0.8);
    GameAudio.instance.play('gate', volume: 0.6);
    game.shake(2.5);
    if (golgeyle) {
      game.player?.releaseShadow();
      game.player?.recallShadow();
    }
    for (final g in game.world.children.whereType<Gate>().where((k) => !k.ozel)) {
      if (g is RollingDoor || g.position.x ~/ kTile != gateCol) continue;
      g.opening = true;
      final at = g.position + g.size / 2;
      game.world.add(LinkPulse(position + Vector2(0, _agiz.dy), at));
      game.focus(at, hold: 0.9);
    }
    game.introduceOnce(acildi(n));
  }

  @override
  void render(Canvas canvas) {
    // Ağız: tüfe oyulmuş yuvarlak hava deliği.
    canvas.drawCircle(
      _agiz + const Offset(2, 2),
      _r + 5,
      Paint()..color = const Color(0x70000000),
    );
    canvas.drawCircle(
      _agiz,
      _r + 2,
      Paint()
        ..shader = ui.Gradient.radial(
          _agiz + const Offset(0, -8),
          _r * 1.5,
          const [Color(0xFF070303), Color(0xFF2A150D)],
        ),
    );
    canvas.drawCircle(
      _agiz,
      _r + 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFFFB070).withValues(alpha: 0.35),
    );
    // Yolu: taşın yana yuvarlandığı oluk.
    canvas.drawLine(
      _agiz + const Offset(-_r, _r + 3),
      _agiz + const Offset(_r * 3.1, _r + 3),
      Paint()
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF6A3822),
    );
    if (open || turn > 0.3) _hava(canvas);
    // Tıkaç taş.
    final x = turn * _r * 2.15;
    canvas.save();
    canvas.translate(_agiz.dx + x, _agiz.dy);
    canvas.rotate(x / _r);
    final tas = Path();
    for (var k = 0; k <= 18; k++) {
      final a = k * math.pi * 2 / 18;
      final rr = _r * (0.97 + 0.045 * math.sin(k * 5.3));
      final q = Offset(math.cos(a) * rr, math.sin(a) * rr);
      k == 0 ? tas.moveTo(q.dx, q.dy) : tas.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(
      tas..close(),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(8, -8),
          _r * 1.7,
          const [Color(0xFF8E5236), Color(0xFF55301E), Color(0xFF26120B)],
          const [0, 0.5, 1],
        ),
    );
    // Taşa kazınmış nefes: içe kıvrılan bir soluk.
    final iz = Path()..moveTo(-12, 5);
    for (var k = 1; k <= 26; k++) {
      final a = math.pi * 0.85 + k * 0.32;
      final rr = 13 - k * 0.42;
      iz.lineTo(math.cos(a) * rr, math.sin(a) * rr);
    }
    canvas.drawPath(
      iz,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = Color.lerp(
          const Color(0xFF1C0D07),
          const Color(0xFFFFC888),
          open ? 0.3 : 0.3 + 0.5 * _near * (0.7 + 0.3 * math.sin(_t * 2.6)),
        )!,
    );
    canvas.restore();
    halka(canvas, _agiz, _r + 9);
  }

  /// Basılı tutunca dolan halka; iş bitince söner. Yakındayken boş halkası
  /// belli belirsiz görünür.
  void halka(Canvas canvas, Offset o, double r) {
    if (open) return;
    if (_near > 0) {
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = const Color(0xFFFFD9A0).withValues(alpha: 0.22 * _near),
      );
    }
    if (turn > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: o, radius: r),
        -math.pi / 2,
        math.pi * 2 * turn,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFD9A0).withValues(alpha: 0.85),
      );
    }
  }

  /// Ağızdan odaya dolan hava: ince, kıvrılan çizgiler.
  void _hava(Canvas canvas) {
    final ilk = math.max(0.0, 1 - _since / 2.5);
    for (var i = 0; i < 6; i++) {
      final k = (_t * (0.35 + 0.4 * ilk) + i / 6) % 1.0;
      final a = i * 1.05 + 0.4;
      final d = Offset(math.cos(a), math.sin(a) * 0.55);
      final from = _agiz + d * (8 + 70 * k);
      final to = from + d * (14 + 16 * k) + Offset(0, 5 * math.sin(k * 6 + i));
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(
            (from.dx + to.dx) / 2 + 4,
            (from.dy + to.dy) / 2 - 6,
            to.dx,
            to.dy,
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFE2B8)
              .withValues(alpha: (0.22 + 0.4 * ilk) * math.sin(math.pi * k)),
      );
    }
  }
}
