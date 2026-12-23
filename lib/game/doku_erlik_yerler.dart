// Erlik'in katı boş bir karanlık değil: dokuz ırmağın başındaki kara otağ,
// boğa boynuzlu kara kapı, ölmüş devin kaburgaları ve dallarında kut
// kafesleri asılı kuru ağaç. Hepsi mor karanlıkta, yalnız kenarları ırmağın
// soğuk ışığını alır.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'baski.dart';
import 'golge_game.dart';
import 'level.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

const _govde = Color(0xFF241A38);
const _koyu = Color(0xFF100A1C);
const _kenar = Color(0xFF8A78BC);
const _mor = Color(0xFFB08AF0);
const _kut = Color(0xFFFFC890);

Paint _dolgu(Rect b) => Paint()
  ..shader = Gradient.linear(
    b.topRight,
    b.bottomLeft,
    const [Color(0xFF3A2C58), _govde, _koyu],
    const [0, 0.4, 1],
  );

Paint _cizgi(double w, [double a = 0.45]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = w
  ..color = _kenar.withValues(alpha: a);

void _isik(Canvas c, Offset o, double r, Color renk, double a) => c.drawCircle(
  o,
  r,
  Paint()
    ..shader = Gradient.radial(o, r, [
      renk.withValues(alpha: a),
      renk.withValues(alpha: 0),
    ]),
);

/// Kara Kapı: iki demir kanat, üstünde boğa başı ve hilal boynuzlar.
void _karaKapi(Canvas c) {
  const b = Rect.fromLTRB(-190, -360, 190, 0);
  for (final s in const [-1.0, 1.0]) {
    final d = Rect.fromLTRB(s < 0 ? -190 : 120, -372, s < 0 ? -120 : 190, 0);
    c.drawRect(d, _dolgu(d));
    c.drawRect(d, _cizgi(1.4, 0.35));
    for (var y = -350.0; y < -10; y += 34) {
      c.drawLine(Offset(d.left, y), Offset(d.right, y), _cizgi(1, 0.18));
    }
  }
  final kemer = Path()
    ..moveTo(-128, 0)
    ..lineTo(-128, -230)
    ..quadraticBezierTo(-120, -322, 0, -340)
    ..quadraticBezierTo(120, -322, 128, -230)
    ..lineTo(128, 0)
    ..close();
  c.drawPath(kemer, Paint()..color = const Color(0xFF0A0612));
  c.save();
  c.clipPath(kemer);
  for (final s in const [-1.0, 1.0]) {
    final k = Rect.fromLTRB(s < 0 ? -126 : 5, -340, s < 0 ? -5 : 126, 0);
    c.drawRect(k, _dolgu(b));
    for (var r = 0; r < 7; r++) {
      final y = -22.0 - r * 46;
      c.drawLine(Offset(k.left, y), Offset(k.right, y), _cizgi(4, 0.13));
      for (var i = 0; i < 4; i++) {
        c.drawCircle(
          Offset(k.left + 16 + i * 29, y),
          3.2,
          Paint()..color = _kenar.withValues(alpha: 0.42),
        );
      }
    }
    // Kapı halkası.
    c.drawCircle(Offset(s * 26, -128), 15, _cizgi(4, 0.5));
  }
  // Aralıktan sızan ışık.
  c.drawRect(
    const Rect.fromLTRB(-4, -330, 4, 0),
    Paint()..color = _mor.withValues(alpha: 0.65),
  );
  _isik(c, const Offset(0, -120), 150, _mor, 0.3);
  c.restore();
  c.drawPath(kemer, _cizgi(2.4, 0.5));
  // Boğa başı.
  final bas = Path()
    ..moveTo(-36, -398)
    ..quadraticBezierTo(-34, -352, -15, -330)
    ..quadraticBezierTo(0, -318, 15, -330)
    ..quadraticBezierTo(34, -352, 36, -398)
    ..quadraticBezierTo(0, -416, -36, -398)
    ..close();
  c.drawPath(bas, _dolgu(const Rect.fromLTRB(-40, -416, 40, -318)));
  c.drawPath(bas, _cizgi(1.8, 0.55));
  for (final s in const [-1.0, 1.0]) {
    final boynuz = Path()
      ..moveTo(s * 30, -404)
      ..cubicTo(s * 92, -404, s * 132, -440, s * 118, -500)
      ..cubicTo(s * 112, -452, s * 78, -432, s * 26, -424)
      ..close();
    c.drawPath(boynuz, _dolgu(const Rect.fromLTRB(-130, -500, 130, -400)));
    c.drawPath(boynuz, _cizgi(1.8, 0.6));
    c.drawOval(
      Rect.fromCenter(center: Offset(s * 17, -378), width: 13, height: 6),
      Paint()..color = _mor.withValues(alpha: 0.95),
    );
    _isik(c, Offset(s * 17, -378), 26, _mor, 0.45);
  }
}

/// Ölmüş devin kaburgaları: omurga yukarıda, kemikler yere inen kemerler.
void _kaburga(Canvas c) {
  final omurga = <Offset>[
    for (var i = 0; i <= 14; i++)
      Offset(
        -300.0 + i * 43,
        -262 - 46 * math.sin(math.pi * i / 14) + (i > 11 ? (i - 11) * 16 : 0),
      ),
  ];
  for (var i = 1; i < 12; i++) {
    final o = omurga[i];
    for (final on in const [false, true]) {
      final w = 74.0 * (0.62 + 0.38 * math.sin(math.pi * i / 12));
      final s = on ? 1.0 : -0.7;
      final p = Path()
        ..moveTo(o.dx, o.dy)
        ..cubicTo(
          o.dx + s * w,
          o.dy + 40,
          o.dx + s * w * 1.05,
          -90,
          o.dx + s * w * 0.35 + (_hash(i, 4) - 0.5) * 12,
          -4 - 60 * _hash(i, on ? 5 : 6),
        );
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = on ? 11 : 7
          ..color = on ? const Color(0xFF372A54) : const Color(0xFF1A1229),
      );
      if (on) c.drawPath(p.shift(const Offset(3.4, -1)), _cizgi(1.5, 0.45));
    }
  }
  for (final o in omurga) {
    final p = Path()
      ..moveTo(o.dx - 19, o.dy + 9)
      ..lineTo(o.dx - 13, o.dy - 9)
      ..lineTo(o.dx - 2, o.dy - 25)
      ..lineTo(o.dx + 13, o.dy - 9)
      ..lineTo(o.dx + 19, o.dy + 9)
      ..close();
    c.drawPath(p, Paint()..color = const Color(0xFF372A54));
    c.drawPath(p, _cizgi(1.3, 0.45));
  }
  // Kafatası: yere yaslı, göz çukurunda soluk ışık.
  final k = Path()
    ..moveTo(302, -6)
    ..cubicTo(286, -92, 336, -158, 404, -148)
    ..cubicTo(462, -140, 484, -92, 470, -62)
    ..lineTo(494, -40)
    ..lineTo(486, -8)
    ..close();
  c.drawPath(k, _dolgu(const Rect.fromLTRB(300, -158, 494, 0)));
  c.drawPath(k, _cizgi(2, 0.5));
  c.drawOval(
    const Rect.fromLTRB(388, -108, 436, -66),
    Paint()..color = const Color(0xFF08050F),
  );
  _isik(c, const Offset(412, -86), 34, _mor, 0.5);
  for (var i = 0; i < 6; i++) {
    c.drawLine(
      Offset(420.0 + i * 12, -34),
      Offset(418.0 + i * 12, -14),
      _cizgi(2, 0.4),
    );
  }
}

/// Erlik'in sarayı: Altay anlatılarında insan gözyaşından dokuz ırmağın
/// birleştiği yerde durur, çevresinin ağacı da otu da demirdir. Burada taş
/// bir şato değil, bozkırın kara otağı: dokuz basamaklı bir kurganın üstünde
/// demir levhalardan dev bir koni çadır, kapısında boğa kafatası, önünde
/// dokuz tuğ. (Otağ biçimi bizim yorumumuz; dokuz ırmak ve demir ağaçlar
/// anlatıdan.)
void _saray(Canvas c) {
  // Kurgan: aşağıdan yukarı daralan dokuz basamak.
  double yari(double k) => 392 - k * 21;
  double kat(double k) => -k * 17;
  for (var k = 0; k < 9; k++) {
    final b = Path()
      ..moveTo(-yari(k + 0.0), kat(k + 0.0))
      ..lineTo(-yari(k + 0.0) + 9, kat(k + 1.0))
      ..lineTo(yari(k + 0.0) - 9, kat(k + 1.0))
      ..lineTo(yari(k + 0.0), kat(k + 0.0))
      ..close();
    c
      ..drawPath(b, _dolgu(const Rect.fromLTRB(-392, -160, 392, 0)))
      ..drawLine(
        Offset(-yari(k + 0.0) + 9, kat(k + 1.0)),
        Offset(yari(k + 0.0) - 9, kat(k + 1.0)),
        _cizgi(1.5, 0.42),
      );
    for (var i = 0; i < 7; i++) {
      final x =
          -yari(k + 0.0) + (i + _hash(k * 9 + i, 31)) / 7 * 2 * yari(k + 0.0);
      c.drawLine(
        Offset(x, kat(k + 0.0) - 2),
        Offset(x + 2, kat(k + 1.0) + 3),
        _cizgi(1, 0.14),
      );
    }
  }

  // Bir otağ: levha duvar, kafes, bombeli dam, tündük.
  void otag(double x, double y, double r, {required bool dev}) {
    // Dam koni: Altay ayılı gibi, sırıkları tepede çatılır (kubbe değil).
    final duvar = r * 0.56, dam = r * 0.98;
    final govde = Path()
      ..moveTo(x - r, y)
      ..lineTo(x - r * 1.02, y - duvar)
      ..lineTo(x - r * 1.12, y - duvar + r * 0.05)
      ..quadraticBezierTo(
        x - r * 0.52,
        y - duvar - dam * 0.46,
        x - r * 0.12,
        y - duvar - dam,
      )
      ..lineTo(x + r * 0.12, y - duvar - dam)
      ..quadraticBezierTo(
        x + r * 0.52,
        y - duvar - dam * 0.46,
        x + r * 1.12,
        y - duvar + r * 0.05,
      )
      ..lineTo(x + r * 1.02, y - duvar)
      ..lineTo(x + r, y)
      ..close();
    // Tepeden taşan çadır sırıkları.
    for (var i = -3; i <= 3; i++) {
      final u = i / 3;
      c
        ..drawLine(
          Offset(x + u * r * 0.1, y - duvar - dam + 6),
          Offset(x - u * r * 0.2, y - duvar - dam * (1.24 - 0.05 * u.abs())),
          _cizgi(dev ? 5 : 3, 1)..color = _koyu,
        )
        ..drawLine(
          Offset(x + u * r * 0.1 + 1, y - duvar - dam + 6),
          Offset(
            x - u * r * 0.2 + 1,
            y - duvar - dam * (1.24 - 0.05 * u.abs()),
          ),
          _cizgi(1.1, 0.55),
        );
    }
    final b = govde.getBounds();
    // Tündükten yükselen soğuk duman ve ışık.
    _isik(c, Offset(x, b.top), r * 0.62, _mor, dev ? 0.5 : 0.36);
    c
      ..drawPath(govde, Paint()..color = _koyu)
      ..drawPath(govde, _dolgu(b))
      ..save()
      ..clipPath(govde);
    // Damın demir dilimleri tündükte toplanır.
    for (var i = -5; i <= 5; i++) {
      final u = i / 5.4;
      c.drawPath(
        Path()
          ..moveTo(x + r * 1.03 * u, y - duvar)
          ..quadraticBezierTo(
            x + r * 0.5 * u,
            y - duvar - dam * 0.5,
            x + r * 0.15 * u,
            y - duvar - dam,
          ),
        _cizgi(dev ? 1.6 : 1.1, 0.3),
      );
    }
    for (final k in const [0.24, 0.5, 0.74]) {
      final yy = y - duvar - dam * k;
      final en = r * (1.02 - k * 0.98);
      c.drawPath(
        Path()
          ..moveTo(x - en, yy + r * 0.03)
          ..quadraticBezierTo(x, yy + r * 0.12, x + en, yy + r * 0.03),
        _cizgi(dev ? 2.6 : 1.5, 0.3),
      );
    }
    // Duvarın kafesi: aralarından içerideki mor ışık sızar.
    final kafes = Rect.fromLTRB(
      x - r,
      y - duvar * 0.86,
      x + r,
      y - duvar * 0.2,
    );
    c.drawRect(kafes, Paint()..color = _mor.withValues(alpha: 0.42));
    final adim = dev ? 20.0 : 13.0;
    for (var q = kafes.left - kafes.height; q < kafes.right; q += adim) {
      c
        ..drawLine(
          Offset(q, kafes.bottom),
          Offset(q + kafes.height, kafes.top),
          Paint()
            ..strokeWidth = adim * 0.34
            ..color = _govde,
        )
        ..drawLine(
          Offset(q, kafes.top),
          Offset(q + kafes.height, kafes.bottom),
          Paint()
            ..strokeWidth = adim * 0.34
            ..color = _govde,
        );
    }
    // Kuşak: perçinli demir şerit, üstünde koçboynuzu.
    final kus = Rect.fromLTRB(
      x - r * 1.1,
      y - duvar * 1.06,
      x + r * 1.1,
      y - duvar * 0.86,
    );
    c
      ..drawRect(kus, Paint()..color = _koyu)
      ..drawLine(kus.topLeft, kus.topRight, _cizgi(1.4, 0.5))
      ..drawLine(kus.bottomLeft, kus.bottomRight, _cizgi(1.2, 0.4));
    final bez = kus.height * 1.5;
    for (var q = kus.left + bez / 2; q < kus.right; q += bez) {
      for (final yon in const [-1.0, 1.0]) {
        c.drawArc(
          Rect.fromCenter(
            center: Offset(q + yon * bez * 0.2, kus.center.dy),
            width: bez * 0.36,
            height: kus.height * 0.62,
          ),
          yon < 0 ? 0 : math.pi * 0.1,
          math.pi * 1.4,
          false,
          _cizgi(dev ? 1.6 : 1, 0.5),
        );
      }
    }
    c
      ..restore()
      ..drawPath(govde, _cizgi(dev ? 2 : 1.4, 0.46));
    // Kapı: ağır keçe örtü, kenarından ışık.
    final kw = r * 0.24, kh = duvar * 0.94;
    final kapi = Path()
      ..moveTo(x - kw, y)
      ..lineTo(x - kw * 0.86, y - kh)
      ..lineTo(x + kw * 0.86, y - kh)
      ..lineTo(x + kw, y)
      ..close();
    c
      ..drawPath(kapi, Paint()..color = const Color(0xFF07040D))
      ..drawPath(kapi, _cizgi(dev ? 2.4 : 1.4, 0.66));
    _isik(c, Offset(x, y - kh * 0.4), kw * 2.1, _mor, 0.42);
    // Tündük: çember ve çapraz çubuklar.
    final tun = Rect.fromCenter(
      center: Offset(x, y - duvar - dam),
      width: r * 0.42,
      height: r * 0.1,
    );
    c
      ..drawOval(tun, Paint()..color = _koyu)
      ..drawOval(
        tun.deflate(r * 0.018),
        Paint()..color = _mor.withValues(alpha: 0.75),
      )
      ..drawOval(tun, _cizgi(dev ? 2.6 : 1.6, 0.7));
  }

  // Demir ağaçlar: dalı budağı köşeli, yaprağı bıçak.
  for (final (x, b) in const [
    (-366.0, 1.0),
    (364.0, 1.08),
    (-318.0, 0.72),
    (322.0, 0.7),
  ]) {
    c
      ..save()
      ..translate(x, kat(x.abs() > 340 ? 0.6 : 3))
      ..scale(b);
    c.drawLine(Offset.zero, const Offset(3, -128), _cizgi(7, 1)..color = _koyu);
    c.drawLine(const Offset(3, 0), const Offset(6, -128), _cizgi(1.3, 0.5));
    for (var k = 0; k < 6; k++) {
      final yon = k.isEven ? -1.0 : 1.0;
      final y = -38.0 - k * 17;
      final u = Offset(3 + yon * (44 - k * 4), y - 30);
      c
        ..drawLine(Offset(2, y), u, _cizgi(3.4, 1)..color = _koyu)
        ..drawLine(Offset(2, y), u, _cizgi(1, 0.45));
      for (var q = 1; q < 4; q++) {
        final o = Offset.lerp(Offset(2, y), u, q / 3)!;
        final yap = Path()
          ..moveTo(o.dx, o.dy)
          ..lineTo(o.dx + yon * 5, o.dy + 8)
          ..lineTo(o.dx + yon * 2, o.dy + 18)
          ..lineTo(o.dx - yon * 3, o.dy + 8)
          ..close();
        c
          ..drawPath(yap, Paint()..color = _govde)
          ..drawPath(yap, _cizgi(0.9, 0.5));
      }
    }
    c.restore();
  }

  // Küçük otağlar alt basamaklarda, büyüğü tepede.
  otag(-262, kat(4), 62, dev: false);
  otag(264, kat(4), 66, dev: false);
  otag(0, kat(9), 172, dev: true);

  // Kapının üstünde boğa kafatası; boynuzları iki yana yayılır.
  final by = kat(9) - 172 * 0.6;
  for (final yon in const [-1.0, 1.0]) {
    final boy = Path()
      ..moveTo(yon * 17, by - 12)
      ..cubicTo(yon * 52, by - 8, yon * 84, by - 16, yon * 98, by - 58)
      ..cubicTo(yon * 90, by - 34, yon * 58, by - 30, yon * 15, by - 30)
      ..close();
    c
      ..drawPath(boy, Paint()..color = const Color(0xFF4A3C66))
      ..drawPath(boy, _cizgi(1.8, 0.8));
  }
  final kafa = Path()
    ..moveTo(-20, by - 30)
    ..quadraticBezierTo(0, by - 38, 20, by - 30)
    ..quadraticBezierTo(20, by - 12, 11, by + 4)
    ..lineTo(8, by + 24)
    ..quadraticBezierTo(0, by + 30, -8, by + 24)
    ..lineTo(-11, by + 4)
    ..quadraticBezierTo(-20, by - 12, -20, by - 30)
    ..close();
  c
    ..drawPath(kafa, Paint()..color = const Color(0xFF54466E))
    ..drawPath(kafa, _cizgi(1.8, 0.85));
  for (final yon in const [-1.0, 1.0]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(yon * 10, by - 13), width: 9, height: 7),
      Paint()..color = _mor,
    );
    _isik(c, Offset(yon * 10, by - 13), 18, _mor, 0.6);
  }

  // Dokuz tuğ: ucu mızraklı direklerde at kılı püsküller.
  for (var i = 0; i < 9; i++) {
    // Beşi solda, dördü sağda; kapının önü açık kalır.
    final u = i < 5 ? i - 5 : i - 4;
    final x = u * 44.0 + (u > 0 ? 26 : -26);
    final alt = kat(9.0 - math.max(0, u.abs() - 3) * 1.4);
    final ust = alt - 128 - (4 - u.abs()) * 7;
    c
      ..drawLine(Offset(x, alt), Offset(x, ust), _cizgi(4, 1)..color = _koyu)
      ..drawLine(Offset(x + 1.4, alt), Offset(x + 1.4, ust), _cizgi(1, 0.55))
      ..drawPath(
        Path()
          ..moveTo(x, ust - 20)
          ..lineTo(x + 5, ust - 6)
          ..lineTo(x, ust)
          ..lineTo(x - 5, ust - 6)
          ..close(),
        Paint()..color = _kenar.withValues(alpha: 0.85),
      );
    for (var t = 0; t < 7; t++) {
      final sx = (t - 3) * 2.6;
      c.drawPath(
        Path()
          ..moveTo(x + sx * 0.4, ust + 6)
          ..quadraticBezierTo(
            x + sx * 1.6,
            ust + 24,
            x + sx + 3,
            ust + 46 - t % 3 * 5,
          ),
        _cizgi(2.2, 0.5),
      );
    }
  }
  // Dokuz ırmak: kurganın eteğinden inen gözyaşları.
  for (var i = 0; i < 9; i++) {
    final u = i - 4.0;
    final x0 = u * 38;
    final yol = Path()..moveTo(x0, kat(8));
    var x = x0;
    for (var k = 8; k > 0; k--) {
      final y = kat(k.toDouble());
      final n = x + u * 4.4 + (_hash(i * 11 + k, 33) - 0.5) * 9;
      yol
        ..lineTo(x, y + 6)
        ..quadraticBezierTo(x, y + 14, n, y + 17);
      x = n;
    }
    c
      ..drawPath(
        yol,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 8
          ..color = const Color(0xFF6A8AE0).withValues(alpha: 0.16),
      )
      ..drawPath(
        yol,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.6
          ..color = const Color(0xFFA8BCF6).withValues(alpha: 0.62),
      );
  }
}

/// Kut ağacı: yaprağı olmayan ulu ağaç; dallarında çalınmış kutların
/// kafesleri, her birinde küçük ılık bir ışık.
void _kutAgaci(Canvas c) {
  void dal(Offset o, double a, double boy, double w, int t) {
    if (boy < 16) return;
    final m =
        o +
        Offset(math.cos(a), math.sin(a)) * boy * 0.55 +
        Offset(_hash(t, 8) * 14 - 7, 0);
    final u = o + Offset(math.cos(a + 0.12), math.sin(a + 0.12)) * boy;
    final p = Path()
      ..moveTo(o.dx, o.dy)
      ..quadraticBezierTo(m.dx, m.dy, u.dx, u.dy);
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w
        ..color = const Color(0xFF241938),
    );
    c.drawPath(p.shift(Offset(w * 0.32, -w * 0.12)), _cizgi(1.2, 0.36));
    final n = t < 40 ? 3 : 2;
    for (var i = 0; i < n; i++) {
      final f = (i - (n - 1) / 2) * 0.72 + (_hash(t * 5 + i, 9) - 0.5) * 0.4;
      dal(
        u,
        a + f,
        boy * (0.62 + 0.12 * _hash(t + i, 10)),
        w * 0.62,
        t * 3 + i + 1,
      );
    }
  }

  dal(const Offset(0, 4), -math.pi / 2 - 0.06, 158, 40, 1);
  for (final s in const [-1.0, 1.0]) {
    for (var i = 0; i < 3; i++) {
      c.drawPath(
        Path()
          ..moveTo(s * 12, -26)
          ..quadraticBezierTo(
            s * (34 + i * 16),
            -20 + i * 5,
            s * (62 + i * 34),
            4,
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 11.0 - i * 3
          ..color = const Color(0xFF241938),
      );
    }
  }
  for (final (i, (x, y, ip)) in const [
    (-168.0, -246.0, 62.0),
    (-112.0, -318.0, 96.0),
    (-52.0, -262.0, 74.0),
    (22.0, -344.0, 118.0),
    (84.0, -268.0, 70.0),
    (142.0, -300.0, 104.0),
    (190.0, -232.0, 52.0),
  ].indexed) {
    c.drawLine(Offset(x, y), Offset(x, y + ip), _cizgi(1.4, 0.5));
    final o = Offset(x, y + ip + 15);
    final kf = Path()
      ..moveTo(o.dx - 11, o.dy + 14)
      ..lineTo(o.dx - 11, o.dy - 5)
      ..quadraticBezierTo(o.dx, o.dy - 20, o.dx + 11, o.dy - 5)
      ..lineTo(o.dx + 11, o.dy + 14)
      ..close();
    final yanik = i.isOdd || i == 0;
    if (yanik) _isik(c, o, 44, _kut, 0.42);
    c.drawPath(kf, Paint()..color = const Color(0x99100A1C));
    if (yanik) c.drawCircle(o, 3.6, Paint()..color = const Color(0xFFFFE8C4));
    c.drawPath(kf, _cizgi(1.5, 0.75));
    for (final dx in const [-5.0, 0.0, 5.0]) {
      c.drawLine(
        Offset(o.dx + dx, o.dy + 14),
        Offset(o.dx + dx, o.dy - 11),
        _cizgi(1.1, 0.7),
      );
    }
  }
}

/// Yer: (tür, sütun, satır, kayma, boy).
class ErlikYerleri extends Component with HasGameReference<GolgeGame> {
  ErlikYerleri(this.yerler) : super(priority: -1);

  final List<(int, int, int, double, double)> yerler;

  static final _tur = <(void Function(Canvas), Rect)>[
    (_karaKapi, const Rect.fromLTRB(-200, -510, 200, 6)),
    (_kaburga, const Rect.fromLTRB(-400, -350, 505, 6)),
    (_saray, const Rect.fromLTRB(-425, -545, 425, 6)),
    (_kutAgaci, const Rect.fromLTRB(-340, -480, 340, 14)),
  ];
  final _baski = <int, Baski>{};
  double _t = 0;

  @override
  void update(double dt) => _t += dt;

  @override
  void onRemove() {
    for (final b in _baski.values) {
      b.dispose();
    }
    _baski.clear();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    for (final (tur, sutun, satir, kay, boy) in yerler) {
      final (ciz, kutu) = _tur[tur];
      final x = v.center.dx + (sutun * kTile - v.center.dx) * kay;
      final y = (satir + 1) * kTile + 6.0;
      final k = Rect.fromLTRB(
        x + kutu.left * boy,
        y + kutu.top * boy,
        x + kutu.right * boy,
        y,
      );
      if (!k.overlaps(v)) continue;
      // Ardında ırmağın soluk pusu: kara siluet ona karşı okunur.
      final o = Offset(k.center.dx, y - k.height * 0.35);
      final r = k.height * 0.95;
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..shader = Gradient.radial(o, r, [
            const Color(0xFF6E5AAE)
                .withValues(alpha: 0.3 + 0.03 * math.sin(_t * 0.8 + sutun)),
            const Color(0x006E5AAE),
          ]),
      );
      canvas
        ..save()
        ..translate(x, y)
        ..scale(boy);
      (_baski[tur] ??= Baski(kutu, ciz, olcek: 1.7)).draw(canvas);
      canvas.restore();
    }
  }
}
