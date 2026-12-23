import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'deniz.dart';
import 'derinkuyu.dart';
import 'golge_game.dart';
import 'gorevler.dart';
import 'level.dart';
import 'palette.dart';
import 'persist.dart';
import 'player.dart';
import 'strings.dart';

// Kule, Gökyolu, Göğün Katları, Ülgen, Çığ ve Ak Ana'nın işleri: her biri
// kendi dünyasını değiştirir. Yelkovan lodosu uyandırır, balonlar kırık
// güneşe ışığını geri verir, kamın davulu yıldız ırmağını akıtır, kam
// aynası şimşeği yatıştırıp Altın Kapı'yı yakar, köy çanı ocakları uyandırır,
// ilk toprak denizi aydınlatır.

Paint _cizgi(Color c, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = w
  ..color = c;

// ================================================================= Kule

/// Hezarfen'in yelkovanı: pasla tutulmuş demir kuş. Lodosa çevrilir; üçü de
/// dönünce kulenin göğe açılan bacasında rüzgâr yükselir.
class Yelkovan extends NefesKapagi {
  Yelkovan(super.cell) : super(gateCol: -1, golgeyle: false);

  double _t = 0, _es = 0;

  @override
  String get persistKind => 'yelkovan';
  @override
  double get turnTime => 1.4;
  @override
  String get nasil => 'yelkovanNasil';
  @override
  String acildi(int n) => 'yelkovan$n';

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _es = open ? math.min(1, _es + dt * 0.7) : 0;
    // Bacaya rüzgârsız varan, neyin eksik olduğunu duyar.
    final p = game.player;
    if (!open && p != null && !game.level.breathOpen) {
      final baca = game.level.def.breathShaft;
      if (baca != null &&
          (p.center.x / kTile - baca.$1).abs() < 4 &&
          p.center.y < (level0(game) + 1) * kTile) {
        game.introduceOnce('yelkovanEksik');
      }
    }
  }

  /// En üstteki yelkovanın satırı.
  static int level0(GolgeGame g) =>
      g.level.def.breathLids.map((k) => k.$2).reduce(math.min);

  @override
  void render(Canvas canvas) {
    const demir = Color(0xFF3A2C26);
    canvas.drawRect(
      const Rect.fromLTRB(-9, -7, 9, 0),
      Paint()..color = const Color(0xFF2A1F1A),
    );
    canvas.drawLine(const Offset(0, -4), const Offset(0, -78), _cizgi(demir, 4));
    // Dört yön kolu.
    canvas
      ..drawLine(const Offset(-15, -52), const Offset(15, -52), _cizgi(demir, 2))
      ..drawCircle(const Offset(-15, -52), 2.4, Paint()..color = demir)
      ..drawCircle(const Offset(15, -52), 2.4, Paint()..color = demir);
    // Kuş, milin çevresinde döner: soldan sağa.
    final k = turn * turn * (3 - 2 * turn);
    final en = -math.cos(math.pi * k) + (open ? 0.05 * math.sin(_t * 3) : 0);
    canvas.save();
    canvas.translate(0, -80);
    canvas.scale(en.abs() < 0.08 ? 0.08 * (en < 0 ? -1 : 1) : en, 1);
    final kus = Path()
      ..moveTo(38, -5)
      ..lineTo(27, -9)
      ..quadraticBezierTo(18, -14, 8, -8)
      ..quadraticBezierTo(-2, -32, -26, -34)
      ..quadraticBezierTo(-14, -20, -13, -7)
      ..lineTo(-36, -12)
      ..lineTo(-29, -3)
      ..lineTo(-37, 5)
      ..quadraticBezierTo(-6, 9, 14, 4)
      ..quadraticBezierTo(26, 2, 38, -5)
      ..close();
    canvas
      ..drawPath(
        kus,
        Paint()
          ..color = Color.lerp(
            const Color(0xFF4A362C),
            const Color(0xFFB07A44),
            open ? _es : 0.25 * turn,
          )!,
      )
      ..drawPath(kus, _cizgi(const Color(0xFFE0A860).withValues(alpha: 0.5), 1.2));
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(-20.0 + i * 7, -28.0 + i * 4),
        Offset(-9.0 + i * 5, -9),
        _cizgi(const Color(0xFF241A16), 1),
      );
    }
    canvas.restore();
    if (_es > 0) {
      for (var i = 0; i < 5; i++) {
        final u = (_t * 0.55 + i / 5) % 1.0;
        final y = -50.0 - i * 13;
        final x = -70 + 150 * u;
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 14, y - 5, x + 30, y + math.sin(_t + i) * 3),
          _cizgi(
            const Color(0xFFFFE0B0)
                .withValues(alpha: 0.32 * _es * math.sin(math.pi * u)),
            1.3,
          ),
        );
      }
    }
    halka(canvas, const Offset(0, -84), 40);
  }
}

// ============================================================== Gökyolu

/// Kandilcilerin bağladığı balon: sepetinde güneşten koparılmış bir ışık.
/// İpi çözülünce yükselir, ışık kırık güneşe döner.
class TutsakBalon extends NefesKapagi {
  TutsakBalon(super.cell) : super(gateCol: -1, golgeyle: false);

  double _t = 0, _uc = 0;

  @override
  String get persistKind => 'tutsakBalon';
  @override
  double get turnTime => 1.3;
  @override
  String get nasil => 'balonNasil';
  @override
  String acildi(int n) => 'balon$n';
  @override
  String get ses => 'murmur';

  @override
  void opened() => GameAudio.instance.play('firefly', volume: 0.8);

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (open) _uc = math.min(9, _uc + dt);
  }

  @override
  void render(Canvas canvas) {
    // Kazık yerinde kalır.
    canvas.drawLine(
      const Offset(-5, 2),
      const Offset(3, -18),
      _cizgi(const Color(0xFF2A1812), 5),
    );
    if (_uc < 8) {
      final k = _uc;
      final o = Offset(
        math.sin(_t * 0.8) * 7 + 5 * k * k,
        -122 + math.sin(_t * 1.3) * 3 - 22 * k * k,
      );
      final sol = open ? (1 - (k - 5.5) / 2.5).clamp(0.0, 1.0) : 1.0;
      // İp.
      if (!open) {
        canvas.drawPath(
          Path()
            ..moveTo(1, -14)
            ..quadraticBezierTo(o.dx - 10, -40, o.dx, o.dy + 52),
          _cizgi(const Color(0xFF3A241A), 1.8),
        );
      }
      canvas.save();
      canvas.translate(o.dx, o.dy);
      _balon(canvas, sol);
      canvas.restore();
    }
    halka(canvas, const Offset(0, -20), 24);
  }

  void _balon(Canvas c, double a) {
    glowDot(c, const Offset(0, 36), 70, kWarmLight, (0.4 + 0.25 * turn) * a);
    final kubbe = Path()
      ..moveTo(-9, 34)
      ..cubicTo(-18, 18, -40, 6, -40, -18)
      ..cubicTo(-40, -44, -20, -58, 0, -58)
      ..cubicTo(20, -58, 40, -44, 40, -18)
      ..cubicTo(40, 6, 18, 18, 9, 34)
      ..close();
    c.drawPath(
      kubbe,
      Paint()
        ..shader = Gradient.radial(
          const Offset(0, 24),
          88,
          [
            const Color(0xFFD88A4A).withValues(alpha: a),
            const Color(0xFF7A3626).withValues(alpha: a),
            const Color(0xFF34181A).withValues(alpha: a),
          ],
          const [0, 0.5, 1],
        ),
    );
    final dikis = _cizgi(const Color(0xFF24100F).withValues(alpha: 0.7 * a), 1.2);
    for (final x in const [-26.0, -9.0, 9.0, 26.0]) {
      c.drawPath(
        Path()
          ..moveTo(x * 0.25, 33)
          ..cubicTo(x * 0.8, 14, x * 1.35, -30, 0, -58),
        dikis,
      );
    }
    c.drawPath(kubbe, _cizgi(const Color(0xFFE0A070).withValues(alpha: 0.4 * a), 1.2));
    // Sepet yerine demir kafes; içinde güneş kırığı.
    c.drawPath(
      Path()..addPolygon(const [
        Offset(-5, 42),
        Offset(4, 38),
        Offset(8, 46),
        Offset(-1, 52),
      ], true),
      Paint()..color = const Color(0xFFFFE6B8).withValues(alpha: a),
    );
    final demir = _cizgi(const Color(0xFF1E1210).withValues(alpha: a), 1.8);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-13, 35, 13, 57),
        const Radius.circular(3),
      ),
      demir,
    );
    for (final x in const [-5.0, 4.0]) {
      c.drawLine(Offset(x, 35), Offset(x, 57), demir);
    }
  }
}

// ========================================================= Göğün Katları

/// Kamın davulu: dokuz çentikli kayına asılı tüngür. Vurulunca önündeki
/// yıldız ırmağı akmaya başlar, kayının çentikleri ışır.
class KamDavulu extends NefesKapagi {
  KamDavulu(super.cell, this.sira) : super(gateCol: -1, golgeyle: false);

  final int sira;
  double _t = 0, _vur = 0, _yan = 0, _ara = 0;

  @override
  String get persistKind => 'kamDavulu';
  @override
  double get turnTime => 1.5;
  @override
  String get nasil => 'davulNasil';
  @override
  String acildi(int n) => 'davul$n';
  @override
  String get ses => 'drum';

  @override
  void opened() {
    _vur = 1;
    GameAudio.instance.play('drum', volume: 0.9);
    GameAudio.instance.play('firefly', volume: 0.6);
  }

  @override
  void update(double dt) {
    final once = turn;
    super.update(dt);
    _t += dt;
    _vur = math.max(0, _vur - dt * 3);
    if (!open && turn > once) {
      _ara -= dt;
      if (_ara <= 0) {
        _ara = 0.36;
        _vur = 1;
      }
    }
    _yan = open ? math.min(1, _yan + dt) : 0;
  }

  @override
  void render(Canvas canvas) {
    final isik = open ? _yan : turn * 0.6;
    // Dokuz çentikli ak kayın: her çentik göğün bir katı.
    canvas.drawPath(
      Path()
        ..moveTo(-7, 2)
        ..lineTo(-4, -186)
        ..lineTo(3, -186)
        ..lineTo(7, 2)
        ..close(),
      Paint()
        ..shader = Gradient.linear(const Offset(-7, 0), const Offset(7, 0), const [
          Color(0xFFC6CCDA),
          Color(0xFF6E7690),
        ]),
    );
    for (final (y, s) in const [(-168.0, 1.0), (-150.0, -1.0), (-180.0, -1.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..quadraticBezierTo(s * 16, y - 8, s * 27, y - 26),
        _cizgi(const Color(0xFF9AA2B8), 2.4),
      );
      for (var i = 0; i < 4; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(
              s * (13 + i * 5.0),
              y - 8 - i * 7 + math.sin(_t * 1.4 + i) * 1.2,
            ),
            width: 9,
            height: 5.5,
          ),
          Paint()..color = const Color(0xFF5E7A86),
        );
      }
    }
    for (var i = 0; i < 9; i++) {
      final y = -18.0 - i * 15;
      final yanar = isik * 9 > i;
      canvas.drawLine(
        Offset(-6, y),
        Offset(6, y - 4),
        _cizgi(
          yanar ? const Color(0xFFFFE2A6) : const Color(0xFF39415A),
          yanar ? 2.6 : 2,
        ),
      );
      if (yanar) glowDot(canvas, Offset(0, y - 2), 13, kWarmLight, 0.4);
    }
    // Davul: geniş kasnak, deride kam resimleri.
    canvas.save();
    canvas.translate(24, -62);
    canvas.drawLine(
      const Offset(-22, -40),
      const Offset(0, -28),
      _cizgi(const Color(0xFF4A3526), 2),
    );
    final r = 29.0 + 2.5 * _vur;
    glowDot(canvas, Offset.zero, 62, kWarmLight, 0.12 + 0.34 * isik);
    canvas
      ..drawCircle(Offset.zero, r + 3, Paint()..color = const Color(0xFF3E2A1C))
      ..drawCircle(
        Offset.zero,
        r,
        Paint()
          ..shader = Gradient.radial(const Offset(-6, -8), r * 1.4, [
            Color.lerp(const Color(0xFFA88A64), const Color(0xFFFFDCA0), isik)!,
            const Color(0xFF6A4C34),
          ]),
      );
    final kizil = _cizgi(const Color(0xFF6A2A1E), 1.6);
    canvas
      ..drawLine(Offset(-r + 2, -4), Offset(r - 2, -4), kizil)
      ..drawLine(Offset(0, -4), Offset(0, r - 3), kizil)
      ..drawCircle(const Offset(-12, -15), 4, kizil)
      ..drawArc(
        const Rect.fromLTWH(8, -20, 9, 9),
        0.6,
        4.2,
        false,
        kizil,
      );
    for (final x in const [-14.0, 12.0]) {
      // Geyik ve atlı: çöp çizgilerle.
      canvas
        ..drawLine(Offset(x - 6, 9), Offset(x + 6, 9), kizil)
        ..drawLine(Offset(x - 5, 9), Offset(x - 6, 16), kizil)
        ..drawLine(Offset(x + 5, 9), Offset(x + 6, 16), kizil)
        ..drawLine(Offset(x + 6, 9), Offset(x + 9, 2), kizil);
    }
    if (_vur > 0) {
      canvas.drawCircle(
        Offset.zero,
        r + 34 * (1 - _vur),
        _cizgi(const Color(0xFFFFE0A8).withValues(alpha: 0.5 * _vur), 2),
      );
    }
    canvas.restore();
    halka(canvas, const Offset(24, -62), 40);
  }
}

/// Bu noktadaki yıldız ırmağı akıyor mu: davulu olan bölümde kendi davulunu
/// bekler (0 uyur, 1 akar).
bool irmakAkar(GolgeGame g, double x) {
  if (g.level.def.gorev != Gorev.davul) return true;
  KamDavulu? en;
  var uzak = double.infinity;
  for (final d in g.world.children.whereType<KamDavulu>()) {
    final m = (d.position.x - x).abs();
    if (m < uzak) {
      uzak = m;
      en = d;
    }
  }
  return en?.open ?? true;
}

// ================================================================ Ülgen

/// Kam aynası: tunç ayna güneşe çevrilir, ışığını Ülgen'in Altın Kapısı'na
/// yollar. Her aynada fırtınanın şimşekleri seyrelir.
class KamAynasi extends NefesKapagi {
  KamAynasi(super.cell) : super(gateCol: -1, golgeyle: false);

  /// Çatkının gölgesinin yarı genişliği (Gün Katı'nda sığınak).
  static const double golge = 34;

  double _t = 0, _yan = 0;

  @override
  String get persistKind => 'kamAynasi';
  @override
  double get turnTime => 1.1;
  @override
  String get nasil => 'aynaNasil';
  @override
  String acildi(int n) => 'ayna$n';

  @override
  void opened() => GameAudio.instance.play('solve', volume: 0.6);

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _yan = open ? math.min(1, _yan + dt * 0.9) : 0;
  }

  @override
  void render(Canvas canvas) {
    const o = Offset(0, -66);
    // Dibindeki serin gölge.
    canvas.drawOval(
      const Rect.fromLTRB(-golge, -5, golge, 5),
      Paint()..color = const Color(0x661A1830),
    );
    if (_yan > 0) {
      // Doğuya, kapıya giden ışık demeti.
      canvas.drawPath(
        Path()
          ..moveTo(0, -72)
          ..lineTo(620 * _yan, -196 * _yan)
          ..lineTo(620 * _yan, -130 * _yan)
          ..lineTo(0, -60)
          ..close(),
        Paint()
          ..shader = Gradient.linear(o, const Offset(620, -230), [
            const Color(0xFFFFE8B0).withValues(alpha: 0.34 * _yan),
            const Color(0x00FFE8B0),
          ]),
      );
    }
    final agac = _cizgi(const Color(0xFF3E3448), 5);
    canvas
      ..drawLine(const Offset(-13, 2), const Offset(-13, -92), agac)
      ..drawLine(const Offset(13, 2), const Offset(13, -92), agac)
      ..drawLine(const Offset(-20, -92), const Offset(20, -92), agac)
      ..drawLine(o, const Offset(0, -92), _cizgi(const Color(0xFF6A5A6E), 1.6));
    // Bağlanmış çaputlar rüzgârda.
    for (var i = 0; i < 5; i++) {
      final x = -18.0 + i * 9;
      final s = math.sin(_t * 2.4 + i) * 5;
      canvas.drawPath(
        Path()
          ..moveTo(x, -91)
          ..quadraticBezierTo(x + s, -82, x + s * 1.5, -72 + (i % 2) * 5),
        _cizgi(
          i.isEven ? const Color(0xFFB8C4E0) : const Color(0xFF8A4A44),
          2.6,
        ),
      );
    }
    final k = turn * turn * (3 - 2 * turn);
    canvas.save();
    canvas.translate(o.dx, o.dy);
    glowDot(canvas, Offset.zero, 60, kWarmLight, 0.1 + 0.6 * (open ? _yan : k * 0.5));
    canvas.scale(0.24 + 0.76 * k, 1);
    canvas
      ..drawCircle(Offset.zero, 21, Paint()..color = const Color(0xFF5A3E22))
      ..drawCircle(
        Offset.zero,
        18.5,
        Paint()
          ..shader = Gradient.radial(const Offset(-5, -6), 26, [
            Color.lerp(const Color(0xFFB08A54), const Color(0xFFFFF4D0), k)!,
            const Color(0xFF7A5228),
          ]),
      );
    final oyma = _cizgi(const Color(0xFF5A3A1C).withValues(alpha: 0.8), 1.2);
    canvas.drawCircle(Offset.zero, 13, oyma);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawCircle(
        Offset(math.cos(a), math.sin(a)) * 15.8,
        1,
        Paint()..color = const Color(0xFF5A3A1C),
      );
    }
    canvas
      ..drawCircle(Offset.zero, 4, oyma)
      ..restore();
    halka(canvas, o, 32);
  }
}

/// Ülgen'in Altın Kapısı: bölümün sonunda, bulutun üstünde. Her ayna bir
/// kuşağını yakar; üçünde de kanatları aralanır.
class AltinKapi extends PositionComponent with HasGameReference<GolgeGame> {
  AltinKapi(int col, int row)
    : super(
        position: Vector2((col + 0.5) * kTile, (row + 1) * kTile.toDouble()),
        priority: 1,
      );

  double _t = 0, _k = 0;

  @override
  void update(double dt) {
    _t += dt;
    _k += (gorevPayi(game) - _k) * math.min(1, dt * 0.9);
  }

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    if ((position.x - v.center.dx).abs() > v.width) return;
    const koyu = Color(0xFF4A3426);
    final altin = Color.lerp(
      const Color(0xFF9A7448),
      const Color(0xFFFFE2A0),
      _k,
    )!;
    glowDot(canvas, const Offset(0, -170), 320, kWarmLight, 0.1 + 0.4 * _k);
    // Direkler: üstlerinde birer kuş.
    for (final s in const [-1.0, 1.0]) {
      final d = Rect.fromLTRB(s * 112 - 15, -300, s * 112 + 15, 0);
      canvas
        ..drawRect(
          d,
          Paint()
            ..shader = Gradient.linear(d.centerLeft, d.centerRight, [
              Color.lerp(altin, koyu, 0.55)!,
              altin,
              Color.lerp(altin, koyu, 0.7)!,
            ], const [0, 0.35, 1]),
        )
        ..drawRect(d.inflate(4).intersect(
          Rect.fromLTRB(d.left - 4, -306, d.right + 4, -292),
        ), Paint()..color = altin);
      for (var i = 0; i < 9; i++) {
        final y = -22.0 - i * 31;
        final yanar = _k * 9 > i + 0.2;
        canvas.drawPath(
          Path()
            ..moveTo(d.center.dx, y - 9)
            ..lineTo(d.center.dx + 8, y)
            ..lineTo(d.center.dx, y + 9)
            ..lineTo(d.center.dx - 8, y)
            ..close(),
          Paint()
            ..color = yanar ? const Color(0xFFFFF4D2) : const Color(0xFF5E4430),
        );
      }
      canvas.save();
      canvas.translate(s * 112, -306);
      canvas.scale(-s, 1);
      canvas.drawPath(
        Path()
          ..moveTo(26, -28)
          ..lineTo(15, -34)
          ..quadraticBezierTo(4, -36, 2, -24)
          ..quadraticBezierTo(-20, -22, -34, -44)
          ..quadraticBezierTo(-30, -10, -8, -4)
          ..lineTo(-10, 0)
          ..lineTo(8, 0)
          ..quadraticBezierTo(17, -10, 14, -25)
          ..close(),
        Paint()..color = Color.lerp(altin, koyu, 0.25)!,
      );
      canvas.restore();
    }
    // Kemer ve ortasında güneş.
    final kemer = Path()
      ..moveTo(-97, -200)
      ..quadraticBezierTo(-92, -292, 0, -300)
      ..quadraticBezierTo(92, -292, 97, -200)
      ..lineTo(97, 0)
      ..lineTo(-97, 0)
      ..close();
    canvas.save();
    canvas.clipPath(kemer);
    canvas.drawPath(
      kemer,
      Paint()
        ..shader = Gradient.linear(const Offset(0, -300), Offset.zero, [
          Color.lerp(const Color(0xFF6A5468), const Color(0xFFFFF6DC), _k)!,
          Color.lerp(const Color(0xFF4A3A50), const Color(0xFFFFD890), _k)!,
        ]),
    );
    final acik = 62 * ((_k - 0.7) / 0.3).clamp(0.0, 1.0);
    for (final s in const [-1.0, 1.0]) {
      final x0 = s * acik, x1 = s * (97 + acik);
      final kanat = Rect.fromLTRB(math.min(x0, x1), -300, math.max(x0, x1), 0);
      canvas.drawRect(
        kanat,
        Paint()
          ..shader = Gradient.linear(
            Offset(x0, 0),
            Offset(x1, 0),
            [Color.lerp(altin, koyu, 0.15)!, Color.lerp(altin, koyu, 0.6)!],
          ),
      );
      final oyma = _cizgi(Color.lerp(koyu, altin, 0.15)!, 2);
      for (var i = 0; i < 5; i++) {
        final y = -44.0 - i * 52;
        final m = (x0 + x1) / 2;
        // Koçboynuzu.
        canvas
          ..drawArc(Rect.fromLTWH(m - 26, y - 11, 24, 24), 0.2, 4.6, false, oyma)
          ..drawArc(
            Rect.fromLTWH(m + 2, y - 11, 24, 24),
            math.pi - 0.2,
            -4.6,
            false,
            oyma,
          )
          ..drawLine(Offset(m, y + 14), Offset(m, y - 16), oyma);
      }
      canvas.drawLine(Offset(x0, -300), Offset(x0, 0), _cizgi(koyu, 2));
    }
    canvas.restore();
    canvas
      ..drawPath(kemer, _cizgi(altin, 6))
      ..drawCircle(const Offset(0, -318), 24, Paint()..color = altin);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + _t * 0.05;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        const Offset(0, -318) + d * 29,
        const Offset(0, -318) + d * (37 + 5 * _k),
        _cizgi(altin, 3),
      );
    }
  }
}

// ================================================================== Çığ

/// Köyün çanı: yolun üstüne asılı ip. Atlayıp yakalayan çalar; ardındaki
/// evlerin ocakları yanar, köylü sığınağa koşar.
class KoyCani extends PositionComponent with HasGameReference<GolgeGame> {
  KoyCani(int col, double zemin, this.yerler)
    : super(position: Vector2((col + 0.5) * kTile, zemin), priority: -1);

  /// Evlerin (çana göre) yerleri: yan uzaklık ve karın yüksekliği.
  final List<Offset> yerler;
  bool caldi = false;
  double _t = 0, _s = 0;

  @override
  void update(double dt) {
    _t += dt;
    if (caldi) _s += dt;
    final p = game.player;
    if (p == null || p.isDead || caldi) return;
    final dx = position.x - p.center.x;
    if (dx > 0 && dx < 620) game.introduceOnce('koyCani');
    final ayak = position.y - (p.position.y + Player.h);
    if (dx.abs() < 34 && ayak > 14 && ayak < 190) {
      caldi = true;
      GameAudio.instance
        ..play('bell', volume: 1)
        ..play('bell', volume: 0.5);
      final hepsi = game.world.children.whereType<KoyCani>();
      final n = hepsi.where((c) => c.caldi).length;
      game
        ..introduceOnce('koyCani$n')
        ..gainFirefly();
      game.skiFx?.trick(S.of('trickBell'));
    }
  }

  @override
  void render(Canvas canvas) {
    final lt = game.skiLight;
    final isik = caldi ? math.min(1.0, _s * 1.6) : 0.0;
    for (final (i, e) in yerler.indexed) {
      canvas.save();
      canvas.translate(e.dx, e.dy);
      _ev(canvas, i, isik, lt.snowLit, lt.snowShade);
      canvas.restore();
    }
    // Köylüler: çan çalınca kapıdan çıkıp yamacın ardına koşar.
    if (caldi && _s < 6) {
      for (var i = 0; i < 4; i++) {
        final u = _s - 0.5 - i * 0.35;
        if (u < 0) continue;
        final e = yerler[i % yerler.length];
        final x = e.dx + 10 + u * (46 + i * 7);
        final y = e.dy + 2 + math.sin(u * 13).abs() * -3;
        final a = (1 - (u - 3) / 2).clamp(0.0, 1.0);
        final g = Paint()..color = const Color(0xFF120E16).withValues(alpha: a);
        canvas
          ..drawOval(Rect.fromCenter(center: Offset(x, y - 11), width: 9, height: 17), g)
          ..drawCircle(Offset(x + 1.5, y - 22), 4, g);
        glowDot(canvas, Offset(x + 8, y - 12), 16, kWarmLight, 0.5 * a);
      }
    }
    // Çan direği: yolun üstüne uzanan kol.
    final agac = _cizgi(const Color(0xFF1E1614), 7);
    canvas
      ..drawLine(const Offset(-52, 14), const Offset(-46, -214), agac)
      ..drawLine(const Offset(-46, -208), const Offset(18, -214), agac)
      ..drawLine(
        const Offset(-47, -166),
        const Offset(-12, -210),
        _cizgi(const Color(0xFF1E1614), 4),
      )
      ..drawLine(
        const Offset(-48, -216),
        const Offset(20, -221),
        _cizgi(lt.snowLit, 4),
      );
    final sal = caldi
        ? math.sin(_s * 9) * 0.55 * math.exp(-_s * 0.45)
        : math.sin(_t * 1.2) * 0.05;
    canvas.save();
    canvas.translate(0, -212);
    canvas.rotate(sal);
    glowDot(canvas, const Offset(0, 20), 46, kWarmLight, 0.18 + 0.5 * isik);
    canvas.drawPath(
      Path()
        ..moveTo(-5, 3)
        ..quadraticBezierTo(-13, 10, -13, 25)
        ..lineTo(-18, 34)
        ..lineTo(18, 34)
        ..lineTo(13, 25)
        ..quadraticBezierTo(13, 10, 5, 3)
        ..close(),
      Paint()
        ..shader = Gradient.linear(const Offset(-18, 0), const Offset(18, 0), const [
          Color(0xFFE8BC6A),
          Color(0xFF7A4E22),
        ]),
    );
    canvas
      ..drawCircle(const Offset(0, 37), 4.4, Paint()..color = const Color(0xFF5A3A1C))
      ..drawLine(
        const Offset(0, 38),
        const Offset(0, 120),
        _cizgi(const Color(0xFFB08A5C), 2.6),
      )
      // Kırmızı püskül: tutulacak yer.
      ..drawPath(
        Path()
          ..moveTo(-3, 118)
          ..lineTo(3, 118)
          ..lineTo(8, 142)
          ..lineTo(-8, 142)
          ..close(),
        Paint()..color = const Color(0xFFB8402E),
      );
    canvas.restore();
  }

  /// Karlı taş köy evi: düz toprak dam, bacası, kapısı, penceresi.
  void _ev(Canvas c, int i, double isik, Color kar, Color golge) {
    final w = 74.0 + (i * 29 % 3) * 14, h = 44.0 + (i % 2) * 9;
    final duvar = Color.lerp(golge, const Color(0xFF181420), 0.78)!;
    c.drawRect(Rect.fromLTRB(-w / 2, -h, w / 2, 40), Paint()..color = duvar);
    for (var k = 0; k < 9; k++) {
      final x = -w / 2 + 6 + (k * 37 % (w - 20));
      final y = -h + 9 + (k * 23 % (h - 14));
      c.drawLine(
        Offset(x, y),
        Offset(x + 11, y),
        _cizgi(const Color(0xFF0E0B14).withValues(alpha: 0.5), 1.2),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(-w / 2 - 7, -h + 3)
        ..quadraticBezierTo(-w / 4, -h - 15, 0, -h - 11)
        ..quadraticBezierTo(w / 4, -h - 17, w / 2 + 7, -h + 3)
        ..close(),
      Paint()..color = kar,
    );
    c.drawRect(
      Rect.fromLTRB(w / 2 - 22, -h - 27, w / 2 - 12, -h - 8),
      Paint()..color = duvar,
    );
    c.drawRect(
      const Rect.fromLTRB(-9, -26, 7, 0),
      Paint()..color = const Color(0xFF0C0810),
    );
    final cam = Color.lerp(
      const Color(0xFF2A2430),
      const Color(0xFFFFC880),
      isik,
    )!;
    for (final x in [-w / 2 + 13, w / 2 - 20]) {
      final r = Rect.fromLTWH(x, -h + 16, 10, 11);
      if (isik > 0) glowDot(c, r.center, 34, kWarmLight, 0.5 * isik);
      c.drawRect(r, Paint()..color = cam);
    }
    if (isik > 0) {
      for (var k = 0; k < 5; k++) {
        final u = (_t * 0.22 + k / 5) % 1.0;
        c.drawCircle(
          Offset(w / 2 - 17 + 26 * u, -h - 28 - 56 * u),
          4 + 9 * u,
          Paint()
            ..color = const Color(0xFFB0A8B8)
                .withValues(alpha: 0.24 * (1 - u) * isik),
        );
      }
    }
  }
}

// =============================================================== Ak Ana

/// Kişi'nin sakladığı ilk toprak: üç avuç. Dokununca Sâye'nin çevresinde
/// döner, suyu biraz daha aydınlatır; Ak Ana'nın önünde birleşip ilk adayı
/// kurar.
class IlkToprak extends PositionComponent
    with SeaLight, HasGameReference<GolgeGame>, Persistent {
  IlkToprak(int col, int row, this.sira)
    : super(
        position: Vector2((col + 0.5) * kTile, (row + 0.4) * kTile),
        priority: 26,
      );

  final int sira;
  bool alindi = false;
  double _t = 0;
  Offset _yer = Offset.zero;

  @override
  String get persistKind => 'ilkToprak';
  @override
  Object? captureState() => alindi ? 1 : null;
  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    if (state == 1) {
      alindi = true;
    }
    return [this];
  }

  @override
  Offset get glowCenter => position.toOffset() + _yer;
  @override
  double get glowRadius => alindi ? 150 : 110;
  @override
  double get glowStrength => 0.75;

  @override
  void update(double dt) {
    _t += dt;
    final p = game.player;
    if (p == null) return;
    if (!alindi) {
      final d = (p.center - position).length;
      if (d < 260) game.introduceOnce('toprakNasil');
      if (d < 34 && !p.isDead) {
        alindi = true;
        GameAudio.instance.play('memory', volume: 0.7);
        final n = game.world.children
            .whereType<IlkToprak>()
            .where((e) => e.alindi)
            .length;
        game.introduceOnce('toprak$n');
      }
      return;
    }
    final a = _t * 1.1 + sira * math.pi * 2 / 3;
    var hedef =
        (p.center - position).toOffset() +
        Offset(math.cos(a) * 34, math.sin(a) * 15 - 6);
    // Ak Ana'nın önünde: üç avuç bir araya gelir.
    for (final ak in game.world.children.whereType<AkAnaSea>()) {
      if (ak.risen) {
        hedef =
            (ak.position - position).toOffset() +
            Offset((sira - 1) * 26, -14 - (sira == 1 ? 9 : 0));
      }
    }
    _yer += (hedef - _yer) * math.min(1, dt * 4.5);
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(_yer.dx, _yer.dy + (alindi ? 0 : math.sin(_t * 1.5) * 3));
    final buyuk = alindi ? 0.62 : 1.0;
    canvas.scale(buyuk);
    glowDot(canvas, const Offset(0, -4), 52, const Color(0xFFFFD9A0), 0.55);
    canvas.drawPath(
      Path()
        ..moveTo(-19, 7)
        ..quadraticBezierTo(-14, -6, -3, -11)
        ..quadraticBezierTo(8, -14, 14, -3)
        ..quadraticBezierTo(19, 2, 20, 7)
        ..quadraticBezierTo(0, 14, -19, 7)
        ..close(),
      Paint()
        ..shader = Gradient.linear(const Offset(-8, -12), const Offset(8, 10), const [
          Color(0xFFB07A48),
          Color(0xFF4A2C1A),
        ]),
    );
    // Dünyanın ilk filizi.
    final yesil = _cizgi(const Color(0xFF9AD08A), 1.8);
    final s = math.sin(_t * 1.8) * 2;
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, -11)
          ..quadraticBezierTo(1, -18, s, -25),
        yesil,
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(s + 5, -25), width: 10, height: 4.6),
        Paint()..color = const Color(0xFF9AD08A),
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(s - 5, -22), width: 9, height: 4.2),
        Paint()..color = const Color(0xFF7AB878),
      );
    if (!alindi) {
      for (var i = 0; i < 6; i++) {
        final u = (_t * 0.3 + i / 6) % 1.0;
        canvas.drawCircle(
          Offset(math.sin(i * 2.1 + _t) * 15, -8 - 44 * u),
          1.5,
          Paint()
            ..color = const Color(0xFFFFE2B0).withValues(alpha: 0.7 * (1 - u)),
        );
      }
    }
    canvas.restore();
  }
}
