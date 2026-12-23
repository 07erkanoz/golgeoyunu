import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'derinkuyu.dart';
import 'golge_game.dart';
import 'level.dart';

// XII · Peri Bacaları: güvercinlikler. Kapadokya'da köylüler güvercinler
// için kayaya küçük ağızlı odalar oyar, kuş görsün diye ağzın çevresini
// akla badanalar. Kandilciler bu ağızları tahtayla kapatmış; Sâye açar.

/// Kapatılmış güvercinlik: altında ↑ basılı tutulunca tahtası sökülür,
/// kuşlar uçar. Üçü de açılınca kuşlar Uçhisar'ın dibinde döne döne
/// yükselir, Sâye'yi kalenin tepesine taşır ([GuvercinSutunu]).
class Guvercinlik extends NefesKapagi {
  Guvercinlik(super.cell) : super(gateCol: -1, golgeyle: false);

  double _ucus = 99;

  @override
  String get persistKind => 'guvercinlik';

  @override
  double get turnTime => 1.4;

  @override
  String get amac => 'guvercinAmac';

  @override
  String get nasil => 'guvercinKapak';

  @override
  String acildi(int n) => 'guvercin$n';

  @override
  String get ses => 'creak';

  @override
  void opened() {
    _ucus = 0;
    GameAudio.instance.play('bird', volume: 0.7);
    GameAudio.instance.play('glide', volume: 0.5);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _ucus += dt;
  }

  @override
  void render(Canvas canvas) {
    // Küçük bir baca: tüf gövde, üstünde şapka taşı.
    final govde = Path()
      ..moveTo(-34, 1)
      ..cubicTo(-30, -34, -27, -64, -20, -88)
      ..lineTo(19, -88)
      ..cubicTo(26, -62, 28, -32, 36, 1)
      ..close();
    canvas.drawPath(
      govde,
      Paint()
        ..shader = Gradient.linear(
          const Offset(-34, 0),
          const Offset(36, 0),
          const [Color(0xFF6E4836), Color(0xFF4A2E22), Color(0xFF261710)],
          const [0, 0.5, 1],
        ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-29, -86)
        ..cubicTo(-26, -100, -8, -108, 4, -105)
        ..cubicTo(20, -106, 31, -96, 28, -86)
        ..quadraticBezierTo(0, -79, -29, -86)
        ..close(),
      Paint()..color = const Color(0xFF2A1A13),
    );
    // Badanalı yüz: kuşun uzaktan gördüğü ak kare.
    final yuz = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-17, -77, 34, 38),
      const Radius.circular(3),
    );
    canvas.drawRRect(yuz, Paint()..color = const Color(0xFFA98A70));
    canvas.drawRRect(
      yuz.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF7A3A28),
    );
    final delik = Paint()..color = const Color(0xFF120906);
    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 3; c++) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(-12.0 + c * 9, -71.0 + r * 14, 6, 9),
            topLeft: const Radius.circular(3),
            topRight: const Radius.circular(3),
          ),
          delik,
        );
      }
    }
    // Kandilcilerin çaktığı iki tahta: söküldükçe döner, düşer.
    if (turn < 1 || _ucus < 1.2) {
      final dus = open ? _ucus : 0.0;
      for (final (i, aci) in const [(0, 0.62), (1, -0.56)]) {
        canvas.save();
        canvas.translate(
          i == 0 ? -4 * turn : 5 * turn,
          -58 + 420 * dus * dus + turn * 6,
        );
        canvas.rotate(aci + (i == 0 ? -1 : 1) * (turn * 0.5 + dus * 3));
        canvas.drawRect(
          const Rect.fromLTWH(-25, -3.6, 50, 7.2),
          Paint()
            ..color = const Color(0xFF3A2418)
                .withValues(alpha: (1.2 - dus).clamp(0.0, 1.0)),
        );
        canvas.drawLine(
          const Offset(-25, -3),
          const Offset(25, -3),
          Paint()
            ..strokeWidth = 1.2
            ..color = const Color(0xFFB07850)
                .withValues(alpha: 0.6 * (1.2 - dus).clamp(0.0, 1.0)),
        );
        canvas.restore();
      }
    }
    if (!open && turn > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -58), radius: 32),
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
    // Ağızdan boşalan sürü.
    if (_ucus < 4) {
      for (var i = 0; i < 14; i++) {
        final t = _ucus - i * 0.07;
        if (t <= 0) continue;
        final a = -0.5 - (i % 5) * 0.24;
        final at = Offset(
          math.cos(a) * 170 * t + math.sin(t * 4 + i) * 9,
          -60 + math.sin(a) * 150 * t,
        );
        guvercin(
          canvas,
          at,
          0.9,
          t * 17 + i,
          alpha: (1 - t / 3.6).clamp(0.0, 1.0),
        );
      }
    }
  }
}

/// Uçan güvercin (yandan): [evre] kanat çırpışı.
void guvercin(
  Canvas c,
  Offset o,
  double s,
  double evre, {
  double alpha = 1,
  bool sol = false,
}) {
  if (alpha <= 0) return;
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(sol ? -s : s, s);
  final k = math.sin(evre);
  final ak = Paint()
    ..color = const Color(0xFFD8C4AE).withValues(alpha: 0.9 * alpha);
  final golge = Paint()
    ..color = const Color(0xFF8A7262).withValues(alpha: 0.9 * alpha);
  c.drawPath(
    Path()
      ..moveTo(1, -1)
      ..quadraticBezierTo(-7, -12 * k - 2, -11, -13 * k)
      ..quadraticBezierTo(-6, -2 * k + 2, -3, 1.5)
      ..close(),
    golge,
  );
  c.drawPath(
    Path()
      ..moveTo(9, -2)
      ..quadraticBezierTo(5, -5, 1, -2.6)
      ..quadraticBezierTo(-5, -1.5, -12, 1)
      ..lineTo(-11, 3)
      ..quadraticBezierTo(-2, 4, 5, 1.4)
      ..close(),
    ak,
  );
  c.drawPath(
    Path()
      ..moveTo(3, -2)
      ..quadraticBezierTo(-2, -13 * k - 3, -5, -16 * k)
      ..quadraticBezierTo(-3, -2 * k + 2, -2.5, 1.5)
      ..close(),
    ak,
  );
  c.restore();
}

/// Uçhisar'ın dibinde döne döne yükselen sürü: üç güvercinlik de açılınca
/// görünür, kuyunun nefesi gibi yukarı taşır.
class GuvercinSutunu extends Component with HasGameReference<GolgeGame> {
  GuvercinSutunu(this.c0, this.c1, this.top, this.bottom) : super(priority: 23);

  final int c0, c1, top, bottom;
  double _t = 0;

  @override
  void update(double dt) => _t += dt;

  @override
  void render(Canvas canvas) {
    if (!game.level.breathOpen) return;
    final x = (c0 + c1 + 1) / 2 * kTile;
    final view = game.camera.visibleWorldRect;
    if (x < view.left - 120 || x > view.right + 120) return;
    final y0 = bottom * kTile.toDouble(), y1 = top * kTile.toDouble();
    for (var i = 0; i < 26; i++) {
      final k = (_t * 0.13 + i / 26) % 1.0;
      final a = _t * 2.1 + i * 2.4;
      final o = Offset(x + math.cos(a) * 62, y0 + (y1 - y0) * k);
      if (!view.inflate(20).contains(o)) continue;
      guvercin(
        canvas,
        o,
        0.8 + 0.25 * math.sin(a),
        _t * 15 + i * 1.7,
        sol: math.sin(a) > 0,
        alpha: math.min(1, math.min(k, 1 - k) * 8) * (0.65 + 0.3 * math.sin(a)),
      );
    }
  }
}
