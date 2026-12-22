// Erzurum: fotoğraflarına bakılarak Çifte Minareli Medrese, kale ve Tepsi
// Minare, Ulu Cami, kümbetler, cumbalı evler; taçkapının taşındaki çift
// ejder. Palandöken'in inişinde şehir ufukta belirir ([SehirUfku]); bölümün
// sonunda Sâye'nin ışığı taştaki ejdere düşer, gölgesi dağa vurur
// ([MedreseSahnesi]).
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../settings.dart';
import 'audio.dart';
import 'golge_game.dart';
import 'kukla.dart';
import 'level.dart' show kTile;
import 'strings.dart';

double _h(int i, [int s = 0]) {
  final v = math.sin(i * 127.1 + s * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Renkler: taşın karanlığı, taşın ışığı, kar, kandil.
class ErzurumRenk {
  const ErzurumRenk(this.koyu, this.acik, this.kar, this.kandil);
  final Color koyu, acik, kar, kandil;
}

const erzurumGece = ErzurumRenk(
  Color(0xFF17131C),
  Color(0xFF3E3238),
  Color(0xFF7C82A6),
  Color(0xFFFFB45C),
);

Paint _duvar(Rect r, ErzurumRenk k, [double isik = 0]) => Paint()
  ..shader = Gradient.linear(r.topCenter, r.bottomCenter, [
    Color.lerp(k.acik, k.koyu, 0.25)!,
    Color.lerp(k.koyu, k.acik, 0.18 + isik)!,
  ]);

void _karCizgi(Canvas c, Offset a, Offset b, double w, ErzurumRenk k) =>
    c.drawLine(
      a,
      b,
      Paint()
        ..color = k.kar
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w,
    );

void _pencere(Canvas c, Offset m, double w, double h, ErzurumRenk k, double t) {
  c.drawCircle(
    m,
    h * 2.6,
    Paint()
      ..shader = Gradient.radial(m, h * 2.6, [
        k.kandil.withValues(alpha: 0.34 * t),
        k.kandil.withValues(alpha: 0),
      ]),
  );
  c.drawRect(
    Rect.fromCenter(center: m, width: w, height: h),
    Paint()..color = Color.lerp(k.kandil, const Color(0xFFFFE8B8), 0.4)!,
  );
}

/// Çifte Minareli Medrese. [dip] kapının eşiği (orta), [s] ölçek: gövde
/// 490 birim enli, minareler 395 birim yüksek (fotoğraftaki oran).
void medreseCiz(
  Canvas c,
  Offset dip,
  double s,
  ErzurumRenk k,
  double t, {
  bool ince = false,
  double kapiIsik = 1,
}) {
  c.save();
  c.translate(dip.dx, dip.dy);
  c.scale(s);
  // Arkada Hatuniye kümbetinin külahı.
  final kul = Path()
    ..moveTo(120, -168)
    ..lineTo(165, -232)
    ..lineTo(210, -168)
    ..close();
  c.drawPath(kul, _duvar(const Rect.fromLTRB(120, -232, 210, -168), k));
  _karCizgi(c, const Offset(165, -231), const Offset(123, -171), 4, k);
  // Minareler: dilimli tuğla gövde, tepesi kesik, geniş bilezik.
  for (final x in const [-73.0, 73.0]) {
    const w = 22.0;
    final g = Path()
      ..moveTo(x - w, -216)
      ..lineTo(x - w * 0.98, -376)
      ..lineTo(x + w * 0.98, -376)
      ..lineTo(x + w, -216)
      ..close();
    c.drawPath(
      g,
      Paint()
        ..shader = Gradient.linear(
          Offset(x - w, 0),
          Offset(x + w, 0),
          [
            Color.lerp(k.koyu, const Color(0xFF6A3E30), 0.45)!,
            Color.lerp(k.acik, const Color(0xFF9A5A40), 0.55)!,
            Color.lerp(k.koyu, const Color(0xFF5A3428), 0.4)!,
            k.koyu,
          ],
          const [0, 0.32, 0.72, 1],
        ),
    );
    for (var i = -4; i <= 4; i++) {
      final u = i / 4.6;
      final px = x + w * math.sin(u * math.pi / 2);
      c.drawLine(
        Offset(px, -218),
        Offset(px, -374),
        Paint()
          ..color = k.koyu.withValues(alpha: 0.62)
          ..strokeWidth = 1.7,
      );
      // Firuze sır parçaları.
      if (ince) {
        for (var j = 0; j < 15; j++) {
          if (_h(i * 31 + j + x.round(), 4) < 0.5) continue;
          c.drawRect(
            Rect.fromLTWH(px + 1.4, -226.0 - j * 10, 1.9, 4),
            Paint()..color = const Color(0xFF3E8A8A).withValues(alpha: 0.75),
          );
        }
      }
    }
    // Bilezik ve kar başlık.
    final b = Rect.fromLTRB(x - w - 4, -390, x + w + 4, -375);
    c.drawRect(b, _duvar(b, k));
    c.drawOval(
      Rect.fromLTRB(x - w - 5, -398, x + w + 5, -384),
      Paint()..color = k.kar,
    );
    // Kaidesi: kare, köşesi pahlı, ortası çini madalyon.
    final kd = Rect.fromLTRB(x - 25, -222, x + 25, 0);
    c.drawRect(kd, _duvar(kd, k, 0.16));
    c.drawCircle(Offset(x, -190), 11, Paint()..color = const Color(0xFF2E6A70));
    c.drawCircle(
      Offset(x, -190),
      11,
      Paint()
        ..color = k.acik
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _karCizgi(c, Offset(x - 24, -223), Offset(x + 24, -223), 4, k);
  }
  // Yan kanatlar.
  for (final y in const [-1.0, 1.0]) {
    final r = y < 0
        ? const Rect.fromLTRB(-245, -168, -98, 0)
        : const Rect.fromLTRB(98, -168, 245, 0);
    c.drawRect(r, _duvar(r, k));
    if (ince) _tas(c, r, k, (y * 7).round());
    _karCizgi(
      c,
      r.topLeft.translate(-3, -1),
      r.topRight.translate(3, -1),
      6,
      k,
    );
    // Köşe kulesi: yarım silindir, külahlı.
    final x = y * 200;
    final q = Rect.fromLTRB(x - 14, -124, x + 14, 0);
    c.drawRect(
      q,
      Paint()
        ..shader = Gradient.linear(
          q.centerLeft,
          q.centerRight,
          [k.koyu, k.acik, k.koyu],
          const [0, 0.4, 1],
        ),
    );
    c.drawPath(
      Path()
        ..moveTo(x - 17, -124)
        ..lineTo(x, -152)
        ..lineTo(x + 17, -124)
        ..close(),
      Paint()..color = k.kar,
    );
    _pencere(c, Offset(y * 148, -112), 6, 10, k, 0.9);
  }
  // Taçkapı.
  const tk = Rect.fromLTRB(-50, -200, 50, 0);
  c.drawRect(tk, _duvar(tk, k, 0.22));
  if (ince) _tas(c, tk, k, 3);
  _karCizgi(c, const Offset(-51, -201), const Offset(51, -201), 5, k);
  // Bordürler: örgülü oyma.
  for (final x in const [-43.0, 43.0]) {
    c.drawRect(
      Rect.fromLTRB(x - 5, -190, x + 5, 0),
      Paint()..color = Color.lerp(k.koyu, k.acik, 0.75)!,
    );
    for (var i = 0; i < (ince ? 21 : 10); i++) {
      final yy = -186.0 + i * (ince ? 9 : 19);
      c.drawPath(
        Path()
          ..moveTo(x, yy)
          ..lineTo(x + 3.4, yy + 4)
          ..lineTo(x, yy + 8)
          ..lineTo(x - 3.4, yy + 4)
          ..close(),
        Paint()..color = k.koyu,
      );
    }
  }
  // Sivri kemerli, mukarnaslı niş.
  final nis = Path()
    ..moveTo(-34, 0)
    ..lineTo(-34, -92)
    ..quadraticBezierTo(-30, -138, 0, -164)
    ..quadraticBezierTo(30, -138, 34, -92)
    ..lineTo(34, 0)
    ..close();
  c.drawPath(nis, Paint()..color = k.koyu);
  c.save();
  c.clipPath(nis);
  for (var i = 0; i < 7; i++) {
    final yy = -152.0 + i * 11, w = 5.0 + i * 5;
    for (var x = -w; x <= w; x += 8) {
      c.drawArc(
        Rect.fromCenter(center: Offset(x, yy), width: 8, height: 12),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = Color.lerp(k.koyu, k.kandil, 0.10 + 0.07 * i)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }
  c.drawRect(
    const Rect.fromLTRB(-40, -170, 40, 0),
    Paint()
      ..shader = Gradient.radial(
        const Offset(0, -26),
        104,
        [
          k.kandil.withValues(alpha: 0.62 * kapiIsik),
          k.kandil.withValues(alpha: 0.16 * kapiIsik),
          k.kandil.withValues(alpha: 0),
        ],
        const [0, 0.5, 1],
      ),
  );
  c.restore();
  // Kapı.
  c.drawPath(
    Path()
      ..moveTo(-16, 0)
      ..lineTo(-16, -46)
      ..arcToPoint(const Offset(16, -46), radius: const Radius.circular(18))
      ..lineTo(16, 0)
      ..close(),
    Paint()..color = Color.lerp(k.kandil, const Color(0xFF6A3018), 0.45)!,
  );
  // Kapının iki yanındaki kabartma panoları.
  for (final x in const [-74.0, 74.0]) {
    c.save();
    c.translate(x, -14);
    c.scale(0.118);
    panoCiz(c, k, ince: ince, kartal: x > 0);
    c.restore();
  }
  c.restore();
}

/// Kesme taş derzleri.
void _tas(Canvas c, Rect r, ErzurumRenk k, int tohum) {
  c.save();
  c.clipRect(r);
  const sh = 12.0;
  for (var y = r.top, i = 0; y < r.bottom; y += sh, i++) {
    var x = r.left - 20 * _h(i, tohum);
    while (x < r.right) {
      final w = 18 + 18 * _h(i * 53 + x.round(), tohum);
      c.drawRect(
        Rect.fromLTWH(x + 0.6, y + 0.6, w - 1.2, sh - 1.2),
        Paint()
          ..color = (_h(i * 97 + x.round(), tohum) < 0.5 ? k.acik : k.koyu)
              .withValues(alpha: 0.28),
      );
      x += w;
    }
  }
  c.restore();
}

/// Taçkapının ejderi: tek düğümden çıkan iki pullu gövde, yukarı açılan iki
/// ağız. Alt ucu orijinde; ~230 enli, ~175 yüksek. [y] -1 sol, 1 sağ.
Path ejderYolu(double y) {
  final p = Path();
  // Gövde: düğümden dışa, sonra yukarı.
  final orta = [
    for (var i = 0; i <= 20; i++)
      () {
        final u = i / 20;
        return Offset(
          y * (70 * math.pow(math.sin(u * math.pi / 2), 0.9)),
          -14 - 88 * (1 - math.cos(u * math.pi / 2)),
        );
      }(),
  ];
  double en(double u) => 9 + 7 * math.sin(math.pi * (0.15 + 0.6 * u));
  final a = <Offset>[], b = <Offset>[];
  for (var i = 0; i < orta.length; i++) {
    final d = orta[math.min(i + 1, orta.length - 1)] - orta[math.max(0, i - 1)];
    final n = Offset(-d.dy, d.dx) / math.max(0.01, d.distance);
    final e = en(i / 20);
    a.add(orta[i] + n * e);
    b.add(orta[i] - n * e);
  }
  p.addPolygon([...a, ...b.reversed], true);
  // Boyun bileziği.
  final e = orta.last;
  p.addRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: e.translate(0, -2), width: 40, height: 9),
      const Radius.circular(4),
    ),
  );
  // Baş: lale gibi yukarı açılan iki çene, uçları dışa kıvrık.
  p.addPath(
    Path()
      ..moveTo(e.dx - y * 15, e.dy - 4)
      ..cubicTo(
        e.dx - y * 24,
        e.dy - 24,
        e.dx - y * 34,
        e.dy - 40,
        e.dx - y * 40,
        e.dy - 66,
      )
      ..cubicTo(
        e.dx - y * 30,
        e.dy - 60,
        e.dx - y * 16,
        e.dy - 56,
        e.dx - y * 2,
        e.dy - 38,
      )
      ..cubicTo(
        e.dx + y * 2,
        e.dy - 54,
        e.dx + y * 14,
        e.dy - 74,
        e.dx + y * 34,
        e.dy - 72,
      )
      ..cubicTo(
        e.dx + y * 47,
        e.dy - 70,
        e.dx + y * 47,
        e.dy - 56,
        e.dx + y * 37,
        e.dy - 56,
      )
      ..cubicTo(
        e.dx + y * 28,
        e.dy - 58,
        e.dx + y * 26,
        e.dy - 44,
        e.dx + y * 28,
        e.dy - 34,
      )
      // Kulak.
      ..lineTo(e.dx + y * 44, e.dy - 24)
      ..lineTo(e.dx + y * 24, e.dy - 16)
      ..lineTo(e.dx + y * 15, e.dy - 4)
      ..close(),
    Offset.zero,
  );
  return p;
}

/// Taştaki ejderin dağa düşen gölgesi: aynı duruş, ama canlı: ensesinde
/// yele, ağzında dişler, dışarı uzanan çatal dil. Boynun dibi orijinde,
/// ~300 yüksek.
Path golgeEjder(double y, double t) {
  Offset o(double x, double yy) => Offset(y * x, yy);
  final p = Path();
  // Boyun: aşağıda kalın, yukarı incelip dışa bükülür.
  final orta = [
    for (var i = 0; i <= 26; i++)
      () {
        final u = i / 26;
        return Offset(
          20 + 118 * math.sin(u * 1.75) + 4 * math.sin(t + u * 5),
          -262 * u,
        );
      }(),
  ];
  double en(double u) => 40 - 17 * u + 3 * math.sin(u * 9);
  final a = <Offset>[], b = <Offset>[];
  for (var i = 0; i < orta.length; i++) {
    final d = orta[math.min(i + 1, orta.length - 1)] - orta[math.max(0, i - 1)];
    final n = Offset(-d.dy, d.dx) / d.distance;
    final e = en(i / 26);
    a.add(orta[i] + n * e);
    b.add(orta[i] - n * e);
  }
  p.addPolygon([
    for (final q in [...a, ...b.reversed]) Offset(y * q.dx, q.dy),
  ], true);
  // Yele: ensede geriye yatan dikenler.
  for (var i = 3; i < 25; i += 2) {
    final d = orta[math.min(i + 1, 26)] - orta[i - 1];
    final v = d / d.distance, n = Offset(-v.dy, v.dx);
    final m = orta[i] + n * en(i / 26) * 0.86;
    final u = m + n * (20 + 9 * math.sin(i * 1.7)) - v * 17;
    p.addPolygon([
      for (final q in [m - v * 11, u, m + v * 9]) Offset(y * q.dx, q.dy),
    ], true);
  }
  // Baş: içe, öbür kardeşine bakar; ağzı açık, burnu yukarı kıvrık.
  final e = orta.last;
  Offset h(double x, double yy) => o(e.dx + x, e.dy + yy);
  final bas = Path()..moveTo(h(24, 22).dx, h(24, 22).dy);
  void k(double x1, double y1, double x2, double y2, double x3, double y3) {
    final q1 = h(x1, y1), q2 = h(x2, y2), q3 = h(x3, y3);
    bas.cubicTo(q1.dx, q1.dy, q2.dx, q2.dy, q3.dx, q3.dy);
  }

  void l(double x, double yy) => bas.lineTo(h(x, yy).dx, h(x, yy).dy);
  k(44, 0, 40, -30, 22, -44); // ense, boynuza
  k(40, -58, 58, -74, 66, -98); // boynuz ucu
  k(40, -90, 18, -76, 2, -58);
  k(-18, -62, -40, -58, -62, -46); // alın, burun sırtı
  k(-84, -44, -100, -50, -104, -68); // kıvrık burun
  k(-116, -52, -114, -30, -98, -24);
  l(-92, -10); // üst dişler
  l(-86, -22);
  l(-76, -8);
  l(-70, -20);
  l(-58, -4);
  l(-52, -16);
  k(-40, -12, -30, -8, -24, 0); // ağzın köşesi
  l(-44, 6); // alt dişler
  l(-48, -2);
  l(-56, 11);
  l(-62, 3);
  l(-72, 17);
  k(-84, 22, -92, 34, -84, 42); // alt çene
  k(-60, 44, -40, 40, -22, 30);
  bas.close();
  p.addPath(bas, Offset.zero);
  // Çatal dil.
  final d0 = h(-34, 2), d1 = h(-92, 4 + 5 * math.sin(t * 3));
  p
    ..moveTo(d0.dx, d0.dy - 2.4)
    ..quadraticBezierTo((d0.dx + d1.dx) / 2, d0.dy - 9, d1.dx, d1.dy)
    ..lineTo(d1.dx - y * 20, d1.dy - 8)
    ..lineTo(d1.dx - y * 10, d1.dy + 1)
    ..lineTo(d1.dx - y * 20, d1.dy + 9)
    ..lineTo(d1.dx, d1.dy + 4)
    ..quadraticBezierTo((d0.dx + d1.dx) / 2, d0.dy - 3, d0.dx, d0.dy + 3)
    ..close();
  return p;
}

/// [golgeEjder]in gözü.
Offset golgeGoz(double y, double t) => Offset(
  y * (20 + 118 * math.sin(1.75) + 4 * math.sin(t + 5) - 30),
  -262 - 38,
);

/// Ejderin gözünün yeri ([ejderYolu] ölçüsünde).
Offset ejderGoz(double y) => Offset(y * 82, -138);

/// Kabartma pano: silmeli çerçeve, kemer, ejderler, hurma yaprağı biçimli
/// hayat ağacı ve (sağdakinde) çift başlı kartal. Altı orijinde, ~400 enli.
void panoCiz(
  Canvas c,
  ErzurumRenk k, {
  bool ince = true,
  bool kartal = true,
  double isik = 0,
  double goz = 0,
  Offset lamba = const Offset(0, -60),
}) {
  final tas = Color.lerp(k.acik, const Color(0xFF8A6A54), 0.35)!;
  final cukur = Color.lerp(k.koyu, k.acik, 0.35)!;
  final kabar = Color.lerp(tas, const Color(0xFFD8B48C), 0.32)!;
  const cer = Rect.fromLTRB(-170, -620, 170, 0);
  c.drawRect(cer, Paint()..color = tas);
  c.drawRect(cer.deflate(20), Paint()..color = cukur);
  c.drawRect(
    cer.deflate(10),
    Paint()
      ..color = k.koyu.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5,
  );
  // Kemer.
  final kem = Path()
    ..moveTo(-122, 0)
    ..lineTo(-122, -430)
    ..quadraticBezierTo(-112, -532, 0, -574)
    ..quadraticBezierTo(112, -532, 122, -430)
    ..lineTo(122, 0);
  c.drawPath(
    kem,
    Paint()
      ..color = tas
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17,
  );
  void kabart(Path p) {
    // Gölgesi ışığın tersine düşer.
    final g = Offset(-lamba.dx.sign * 5, isik > 0 ? -7 : 6);
    c.drawPath(p.shift(g), Paint()..color = k.koyu.withValues(alpha: 0.8));
    c.drawPath(p, Paint()..color = kabar);
    if (ince) {
      c.drawPath(
        p,
        Paint()
          ..color = k.koyu.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  c.save();
  c.translate(0, -46);
  c.scale(1.12);
  // Yapraklar.
  for (final (u, a) in const [
    (118.0, 0.98),
    (142.0, 0.66),
    (176.0, 0.40),
    (196.0, 0.14),
  ]) {
    for (final y in const [-1.0, 1.0]) {
      const kok = Offset(0, -112);
      final d = Offset(y * math.sin(a), -math.cos(a));
      final n = Offset(-d.dy, d.dx);
      final uc = kok + d * u;
      final yap = Path()
        ..moveTo(kok.dx, kok.dy)
        ..quadraticBezierTo(
          (kok + d * u * 0.55 + n * 36).dx,
          (kok + d * u * 0.55 + n * 36).dy,
          uc.dx,
          uc.dy,
        )
        ..quadraticBezierTo(
          (kok + d * u * 0.62 - n * 34).dx,
          (kok + d * u * 0.62 - n * 34).dy,
          kok.dx,
          kok.dy,
        )
        ..close();
      kabart(yap);
      if (!ince) continue;
      final da = Paint()
        ..color = k.koyu.withValues(alpha: 0.55)
        ..strokeWidth = 1.6;
      c.drawLine(kok + d * 14, uc - d * 8, da);
      for (var i = 2; i < 9; i++) {
        final m = kok + d * (u * i / 10);
        final w = 13 * math.sin(math.pi * i / 10);
        c.drawLine(m, m + d * 10 + n * w, da);
        c.drawLine(m, m + d * 10 - n * w, da);
      }
    }
  }
  // Nar.
  kabart(
    Path()..addOval(Rect.fromCircle(center: const Offset(0, -98), radius: 17)),
  );
  // Ejderler ve düğüm.
  for (final y in const [-1.0, 1.0]) {
    kabart(ejderYolu(y));
    if (!ince) continue;
    // Pullar.
    for (var i = 1; i < 14; i++) {
      final u = i / 20 * 1.35;
      final m = Offset(
        y * 70 * math.pow(math.sin(u * math.pi / 2), 0.9),
        -14 - 88 * (1 - math.cos(u * math.pi / 2)),
      );
      for (final o in const [-5.0, 5.0]) {
        c.drawArc(
          Rect.fromCircle(center: m.translate(y * -o * u, -o), radius: 5),
          0.2,
          math.pi - 0.4,
          false,
          Paint()
            ..color = k.koyu.withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }
    final g = ejderGoz(y);
    c.drawOval(
      Rect.fromCenter(center: g, width: 13, height: 8),
      Paint()..color = Color.lerp(k.koyu, const Color(0xFFFFD070), goz)!,
    );
  }
  kabart(
    Path()
      ..moveTo(0, 8)
      ..lineTo(17, -12)
      ..lineTo(0, -36)
      ..lineTo(-17, -12)
      ..close(),
  );
  // Çift başlı kartal.
  if (kartal) {
    final q = Path()
      ..addOval(const Rect.fromLTRB(-15, -372, 15, -316))
      ..moveTo(-12, -356)
      ..quadraticBezierTo(-52, -372, -48, -312)
      ..lineTo(-34, -328)
      ..lineTo(-28, -306)
      ..lineTo(-12, -326)
      ..close()
      ..moveTo(12, -356)
      ..quadraticBezierTo(52, -372, 48, -312)
      ..lineTo(34, -328)
      ..lineTo(28, -306)
      ..lineTo(12, -326)
      ..close()
      ..moveTo(-14, -322)
      ..lineTo(14, -322)
      ..lineTo(20, -290)
      ..lineTo(0, -300)
      ..lineTo(-20, -290)
      ..close();
    for (final y in const [-1.0, 1.0]) {
      q
        ..moveTo(0, -360)
        ..quadraticBezierTo(y * 4, -392, y * 20, -390)
        ..lineTo(y * 34, -380)
        ..lineTo(y * 20, -377)
        ..quadraticBezierTo(y * 14, -362, y * 6, -352)
        ..close();
    }
    kabart(q);
  }
  c.restore();
  if (isik > 0) {
    c.drawRect(
      cer,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = Gradient.radial(
          lamba,
          520,
          [
            k.kandil.withValues(alpha: 0.46 * isik),
            k.kandil.withValues(alpha: 0.14 * isik),
            k.kandil.withValues(alpha: 0),
          ],
          const [0, 0.4, 1],
        ),
    );
  }
}

/// Erzurum evi: altı moloz taş ve hatıllı, üstü ahşap; dışa taşan cumbası,
/// kemerli kapısı, karlı düz toprak damı. [x] sol ucu, [y] dibi.
void erzurumEvi(
  Canvas c,
  double x,
  double y,
  double w,
  double h,
  ErzurumRenk k,
  double t,
  int tohum, {
  bool cumba = true,
}) {
  final kat = y - h * 0.50;
  final alt = Rect.fromLTRB(x, kat, x + w, y);
  c.drawRect(alt, _duvar(alt, k, 0.14));
  c.save();
  c.clipRect(alt);
  // Moloz taş.
  final n = (w * h / 150).round().clamp(10, 130);
  for (var i = 0; i < n; i++) {
    final m = Offset(x + w * _h(i, tohum), kat + h * 0.5 * _h(i, tohum + 1));
    final r = w * (0.03 + 0.04 * _h(i, tohum + 2));
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: m, width: r * 2.1, height: r * 1.4),
        Radius.circular(r * 0.5),
      ),
      Paint()..color = (i.isEven ? k.acik : k.koyu).withValues(alpha: 0.34),
    );
  }
  c.restore();
  final ahsap = Color.lerp(k.koyu, const Color(0xFF5A3420), 0.55)!;
  final ahsapA = Color.lerp(k.acik, const Color(0xFF8A5634), 0.5)!;
  final tahta = Paint()..color = ahsap;
  // Hatıllar.
  for (final q in const [0.33, 0.66]) {
    c.drawRect(
      Rect.fromLTRB(x, kat + h * 0.5 * q - 1.4, x + w, kat + h * 0.5 * q + 1.4),
      tahta,
    );
  }
  // Üst kat.
  final ust = Rect.fromLTRB(x - 2, y - h, x + w + 2, kat);
  c.drawRect(
    ust,
    Paint()
      ..shader = Gradient.linear(ust.topCenter, ust.bottomCenter, [
        Color.lerp(k.koyu, ahsapA, 0.55)!,
        ahsap,
      ]),
  );
  for (var i = 1; i < 12; i++) {
    c.drawLine(
      Offset(x + w * i / 12, y - h),
      Offset(x + w * i / 12, kat),
      Paint()
        ..color = k.koyu.withValues(alpha: 0.4)
        ..strokeWidth = 0.9,
    );
  }
  c.drawRect(Rect.fromLTRB(x - 3, kat - 2, x + w + 3, kat + 3), tahta);
  void kemerPen(Offset m, double pw, double ph) {
    c.drawCircle(
      m,
      ph * 1.7,
      Paint()
        ..shader = Gradient.radial(m, ph * 1.7, [
          k.kandil.withValues(alpha: 0.36),
          k.kandil.withValues(alpha: 0),
        ]),
    );
    final p = Path()
      ..moveTo(m.dx - pw / 2, m.dy + ph / 2)
      ..lineTo(m.dx - pw / 2, m.dy - ph * 0.12)
      ..quadraticBezierTo(
        m.dx - pw * 0.4,
        m.dy - ph * 0.38,
        m.dx,
        m.dy - ph / 2,
      )
      ..quadraticBezierTo(
        m.dx + pw * 0.4,
        m.dy - ph * 0.38,
        m.dx + pw / 2,
        m.dy - ph * 0.12,
      )
      ..lineTo(m.dx + pw / 2, m.dy + ph / 2)
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = Gradient.linear(
          m.translate(0, -ph / 2),
          m.translate(0, ph / 2),
          const [Color(0xFFFFD080), Color(0xFFC8742E)],
        ),
    );
    final cit = Paint()
      ..color = ahsap
      ..strokeWidth = math.max(0.9, pw * 0.09);
    c.drawLine(m.translate(0, -ph / 2), m.translate(0, ph / 2), cit);
    c.drawLine(m.translate(-pw / 2, 0), m.translate(pw / 2, 0), cit);
  }

  if (cumba) {
    final cx = x + w * (tohum.isEven ? 0.60 : 0.36), cw = w * 0.36;
    final cr = Rect.fromLTRB(
      cx - cw / 2,
      y - h * 0.97,
      cx + cw / 2,
      kat + h * 0.05,
    );
    // Eğik payandalar.
    c.drawPath(
      Path()
        ..moveTo(cr.left, cr.bottom)
        ..lineTo(cr.right, cr.bottom)
        ..lineTo(cr.right - cw * 0.24, cr.bottom + h * 0.10)
        ..lineTo(cr.left + cw * 0.24, cr.bottom + h * 0.10)
        ..close(),
      Paint()..color = Color.lerp(ahsap, k.koyu, 0.5)!,
    );
    c.drawRect(cr, Paint()..color = ahsapA);
    c.drawRect(
      cr,
      Paint()
        ..color = k.koyu
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    for (final d in const [-0.24, 0.24]) {
      kemerPen(
        Offset(cx + cw * d, cr.top + cr.height * 0.40),
        cw * 0.36,
        cr.height * 0.54,
      );
    }
    _karCizgi(
      c,
      cr.topLeft.translate(-3, -1),
      cr.topRight.translate(3, -1),
      6,
      k,
    );
    kemerPen(
      Offset(x + w * (tohum.isEven ? 0.20 : 0.78), y - h * 0.76),
      w * 0.10,
      h * 0.20,
    );
  } else {
    for (final d in const [0.24, 0.72]) {
      kemerPen(Offset(x + w * d, y - h * 0.76), w * 0.12, h * 0.22);
    }
  }
  // Kapı.
  final kx = x + w * (tohum.isEven ? 0.26 : 0.70), kw = w * 0.10;
  c.drawPath(
    Path()
      ..moveTo(kx - kw, y)
      ..lineTo(kx - kw, y - h * 0.24)
      ..arcToPoint(
        Offset(kx + kw, y - h * 0.24),
        radius: Radius.circular(kw * 1.02),
      )
      ..lineTo(kx + kw, y)
      ..close(),
    Paint()..color = Color.lerp(ahsap, k.kandil, 0.12)!,
  );
  _karCizgi(c, Offset(x - 5, y - h - 1), Offset(x + w + 5, y - h - 1), 8, k);
}

/// Şehir: kale, Tepsi Minare, medrese, Ulu Cami, kümbetler, düz damlı evler.
/// Ufuk [y]'de, [w] genişlik; [s] ölçek.
void sehirCiz(Canvas c, double w, double y, double s, ErzurumRenk k, double t) {
  c.save();
  c.translate(0, y);
  c.scale(s);
  final en = w / s;
  void evler(int tohum, double dy, double buy, double pus) {
    var x = -40.0;
    var i = tohum * 100;
    while (x < en + 40) {
      final bw = (34 + 34 * _h(i, 1)) * buy, bh = (22 + 20 * _h(i, 2)) * buy;
      // Medresenin önü meydan: ev yok.
      if (tohum == 2 && (x + bw / 2 - en * 0.5).abs() < 225) {
        x += bw;
        i++;
        continue;
      }
      final by = dy + 10 * _h(i, 3);
      final r = Rect.fromLTWH(x, by - bh, bw, bh + 40);
      c.drawRect(
        r,
        Paint()
          ..shader = Gradient.linear(r.topCenter, r.bottomCenter, [
            Color.lerp(k.acik, k.kar, pus)!,
            Color.lerp(k.koyu, k.kar, pus * 0.8)!,
          ]),
      );
      _karCizgi(
        c,
        r.topLeft.translate(-1, 0),
        r.topRight.translate(1, 0),
        5 * buy,
        k,
      );
      if (_h(i, 4) < 0.62) {
        _pencere(
          c,
          Offset(x + bw * (0.25 + 0.5 * _h(i, 5)), by - bh * 0.52),
          4.4 * buy,
          6.4 * buy,
          k,
          1 - pus * 0.5,
        );
      }
      // Baca ve duman.
      if (_h(i, 6) < 0.34) {
        final cx = x + bw * 0.72;
        c.drawRect(
          Rect.fromLTWH(cx, by - bh - 9 * buy, 5 * buy, 9 * buy),
          Paint()..color = k.koyu,
        );
        for (var j = 0; j < 7; j++) {
          final u = (j / 7 + t * 0.05 + _h(i, 7)) % 1;
          c.drawCircle(
            Offset(
              cx + 3 + 26 * u + 6 * math.sin(u * 6 + i),
              by - bh - 12 * buy - 74 * u,
            ),
            (4 + 13 * u) * buy,
            Paint()..color = k.kar.withValues(alpha: 0.13 * (1 - u)),
          );
        }
      }
      x += bw + 3 + 8 * _h(i, 8);
      i++;
    }
  }

  evler(1, -14, 0.72, 0.32);
  // Kale tepesi: surlar, burçlar ve Tepsi Minare.
  final kx = en * 0.17;
  c.drawPath(
    Path()
      ..moveTo(kx - 210, 10)
      ..quadraticBezierTo(kx - 150, -58, kx - 120, -62)
      ..lineTo(kx + 128, -62)
      ..quadraticBezierTo(kx + 170, -50, kx + 230, 10)
      ..close(),
    Paint()..color = Color.lerp(k.koyu, k.kar, 0.42)!,
  );
  final sur = Path()..moveTo(kx - 122, -56);
  for (var x = kx - 122; x < kx + 128; x += 14) {
    sur
      ..lineTo(x, -112)
      ..lineTo(x + 8, -112)
      ..lineTo(x + 8, -105)
      ..lineTo(x + 14, -105);
  }
  sur
    ..lineTo(kx + 130, -56)
    ..close();
  final sr = Rect.fromLTRB(kx - 122, -112, kx + 130, -56);
  c.drawPath(sur, _duvar(sr, k, 0.1));
  for (final (bx, bh) in [
    (kx - 122.0, 132.0),
    (kx + 118.0, 128.0),
    (kx - 18.0, 124.0),
  ]) {
    final r = Rect.fromLTRB(bx - 15, -bh, bx + 15, -52);
    c.drawRect(r, _duvar(r, k, 0.16));
    for (var j = 0; j < 3; j++) {
      c.drawRect(
        Rect.fromLTWH(bx - 15 + j * 11.5, -bh - 7, 7, 8),
        Paint()..color = k.acik,
      );
    }
    _karCizgi(c, Offset(bx - 14, -bh - 6), Offset(bx + 14, -bh - 6), 3, k);
  }
  // Tepsi Minare: kalın tuğla gövde.
  final tm = Rect.fromLTRB(kx + 52, -236, kx + 82, -100);
  c.drawRect(
    tm,
    Paint()
      ..shader = Gradient.linear(
        tm.centerLeft,
        tm.centerRight,
        [
          Color.lerp(k.koyu, const Color(0xFF6A3E30), 0.5)!,
          Color.lerp(k.acik, const Color(0xFF8A5040), 0.5)!,
          k.koyu,
        ],
        const [0, 0.35, 1],
      ),
  );
  for (final yy in const [-228.0, -196.0, -160.0]) {
    c.drawRect(
      Rect.fromLTRB(kx + 50, yy, kx + 84, yy + 5),
      Paint()..color = k.acik,
    );
  }
  _karCizgi(c, Offset(kx + 50, -237), Offset(kx + 84, -237), 6, k);
  // Ulu Cami: uzun, alçak, kalın duvar; ortasında ahşap kırlangıç kubbe.
  final ux = en * 0.80;
  final u = Rect.fromLTRB(ux - 130, -84, ux + 130, 10);
  c.drawRect(u, _duvar(u, k, 0.08));
  _karCizgi(c, u.topLeft, u.topRight, 7, k);
  c.drawPath(
    Path()
      ..moveTo(ux - 26, -86)
      ..lineTo(ux - 15, -108)
      ..lineTo(ux + 15, -108)
      ..lineTo(ux + 26, -86)
      ..close(),
    Paint()..color = k.kar,
  );
  for (var j = 0; j < 5; j++) {
    _pencere(c, Offset(ux - 100 + j * 50, -48), 6, 13, k, 0.9);
  }
  // Üç Kümbetler: sekizgen gövde, külahlı.
  for (final (x, z) in [(en * 0.945, 1.0), (en * 1.0, 0.82)]) {
    final r = Rect.fromLTRB(x - 24 * z, -76 * z, x + 24 * z, 10);
    c.drawRect(r, _duvar(r, k, 0.12));
    c.drawPath(
      Path()
        ..moveTo(x - 29 * z, -76 * z)
        ..lineTo(x, -132 * z)
        ..lineTo(x + 29 * z, -76 * z)
        ..close(),
      Paint()..color = k.kar,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(-20, 6)
      ..quadraticBezierTo(en * 0.3, -8, en * 0.6, 4)
      ..quadraticBezierTo(en * 0.85, 10, en + 20, 0)
      ..lineTo(en + 20, 400)
      ..lineTo(-20, 400)
      ..close(),
    Paint()
      ..shader = Gradient.linear(const Offset(0, 0), const Offset(0, 260), [
        Color.lerp(k.kar, k.koyu, 0.35)!,
        Color.lerp(k.kar, k.koyu, 0.72)!,
      ]),
  );
  evler(2, 0, 0.9, 0.14);
  medreseCiz(c, Offset(en * 0.50, 10), 0.78, k, t, ince: true);
  var ex = -30.0;
  for (var i = 0; ex < en + 30; i++) {
    final ew = 84.0 + 34 * _h(i, 21), eh = 84.0 + 26 * _h(i, 22);
    // Medresenin önü açık kalır.
    if ((ex + ew / 2 - en * 0.50).abs() > 175) {
      erzurumEvi(
        c,
        ex,
        66 + 8 * _h(i, 23),
        ew,
        eh,
        k,
        t,
        i + 2,
        cumba: i % 3 != 1,
      );
    }
    ex += ew + 8 + 12 * _h(i, 24);
  }
  // Evlerin dibine yığılan kar.
  final yig = Path()..moveTo(-20, 78);
  for (var x = -20.0; x <= en + 20; x += 12) {
    yig.lineTo(x, 66 + 4 * math.sin(x / 23) + 3 * math.sin(x / 9));
  }
  c.drawPath(
    yig
      ..lineTo(en + 20, 96)
      ..lineTo(-20, 96)
      ..close(),
    Paint()..color = Color.lerp(k.kar, k.koyu, 0.30)!,
  );
  c.restore();
}

// ---------------------------------------------------------------- ufuktaki

/// Değişmeyen ayrıntılı çizim: bir kez resme çevrilir.
class _Resim {
  _Resim(this.alan, double kat, void Function(Canvas) ciz) {
    final rec = PictureRecorder();
    final c = Canvas(rec)
      ..scale(kat)
      ..translate(-alan.left, -alan.top);
    ciz(c);
    final p = rec.endRecording();
    try {
      _image = p.toImageSync(
        (alan.width * kat).ceil(),
        (alan.height * kat).ceil(),
      );
      p.dispose();
    } catch (_) {
      _picture = p;
      _kat = kat;
    }
  }

  final Rect alan;
  Image? _image;
  Picture? _picture;
  double _kat = 1;

  void ciz(Canvas c, [double a = 1]) {
    final img = _image;
    if (img != null) {
      c.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        alan,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, a),
      );
      return;
    }
    c.saveLayer(alan, Paint()..color = Color.fromRGBO(0, 0, 0, a));
    c.translate(alan.left, alan.top);
    c.scale(1 / _kat);
    c.drawPicture(_picture!);
    c.restore();
  }

  void birak() {
    _image?.dispose();
    _picture?.dispose();
  }
}

/// Palandöken'in son inişinde ufukta beliren Erzurum. [ilk] sütunundan sonra
/// pusun içinden çıkar, kaydıkça ağır ağır yana akar.
class SehirUfku extends Component with HasGameReference<GolgeGame> {
  SehirUfku(this.ilk, this.son) : super(priority: 0);

  final int ilk, son;
  static const double _en = 1700;
  static _Resim? _sehir;

  /// Şehrin görünürlüğü (testler için).
  double alpha = 0;

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (p == null) return;
    final col = p.center.x / kTile;
    final a = ((col - ilk) / 70).clamp(0.0, 1.0);
    alpha = a * a * (3 - 2 * a);
    if (alpha <= 0.01) return;
    final v = game.camera.visibleWorldRect;
    final sehir = _sehir ??= _Resim(
      const Rect.fromLTRB(0, -330, _en, 300),
      1.5,
      (c) {
        sehirCiz(c, _en, 0, 0.92, erzurumGece, 3);
        // Şehrin dibine çöken pus: yamacın ardında kaybolur.
        c.drawRect(
          const Rect.fromLTRB(0, -110, _en, 300),
          Paint()
            ..blendMode = BlendMode.srcATop
            ..shader = Gradient.linear(
              const Offset(0, -90),
              const Offset(0, 120),
              const [Color(0x00343A56), Color(0xA0343A56)],
            ),
        );
      },
    );
    final s = v.height / 1000;
    final u = ((col - ilk) / (son - ilk)).clamp(0.0, 1.0);
    // Medrese (resmin ortası) ekranın sağından ortasına doğru gelir.
    final orta = v.width / s * (0.74 - 0.30 * u);
    canvas.save();
    canvas.translate(v.left, v.top);
    canvas.scale(s);
    canvas.translate(orta - _en / 2, 690 + 70 * (1 - alpha));
    sehir.ciz(canvas, alpha);
    canvas.restore();
  }
}

// ------------------------------------------------------------ medrese sahnesi

/// Bölümün son anı: Sâye medresenin önüne yürür, kavanozunun ışığı taştaki
/// çift ejdere düşer, gözleri parlar; gölgeleri Palandöken'e vurur, yamaçta
/// Kandilcilerin fenerleri yanar. Dokununca ya da "Atla" ile geçilir.
class MedreseSahnesi extends PositionComponent
    with HasGameReference<GolgeGame> {
  MedreseSahnesi(this.bitti) : super(priority: 5);

  final VoidCallback bitti;
  double t = 0;
  bool _done = false;
  int _soz = 0, _ses = 0;

  static const double _yakin = 4.2, _dag = 9.0, _goz = 11.4, sure = 15.6;

  final _saye = SayeKukla();
  final _in = KuklaInput()..naturalMotion = true;
  double _x = -300;

  _Resim? _gok, _cephe, _pano;
  double _w = 901;

  static double _ss(double a, double b, double x) {
    final u = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }

  /// Dağın sırtı ([x] ortadan uzaklık).
  static double _sirt(double x) =>
      350 -
      185 * math.exp(-math.pow((x + 150) / 165, 2)) -
      165 * math.exp(-math.pow((x - 170) / 170, 2)) +
      14 * math.sin((x + 450) / 37) +
      7 * math.sin((x + 450) / 13);

  Path _dagYolu() {
    final p = Path()..moveTo(-_w / 2, 800);
    for (var x = -_w / 2; x <= _w / 2 + 5; x += 5) {
      p.lineTo(x, _sirt(x));
    }
    return p
      ..lineTo(_w / 2 + 5, 800)
      ..close();
  }

  late final Path _dagP = _dagYolu();

  @override
  void onMount() {
    super.onMount();
    final g = game.size;
    _w = math.max(901, g.x / g.y * 1000);
    const k = erzurumGece;
    final kat = math.min(1.8, g.y / 1000 * 1.6);
    _gok = _Resim(Rect.fromLTRB(-_w / 2, 0, _w / 2, 1000), kat, (c) {
      final r = Rect.fromLTRB(-_w / 2, 0, _w / 2, 1000);
      c.drawRect(
        r,
        Paint()
          ..shader = Gradient.linear(
            Offset.zero,
            const Offset(0, 760),
            const [Color(0xFF07080F), Color(0xFF12142A), Color(0xFF2C2740)],
            const [0, 0.5, 1],
          ),
      );
      for (var i = 0; i < 150; i++) {
        c.drawCircle(
          Offset(-_w / 2 + _w * _h(i, 1), 430 * _h(i, 2)),
          0.5 + _h(i, 3),
          Paint()
            ..color = const Color(0xFFE8E0F0)
                .withValues(alpha: 0.15 + 0.5 * _h(i, 4)),
        );
      }
      c.drawPath(
        _dagP,
        Paint()
          ..shader = Gradient.linear(
            const Offset(0, 170),
            const Offset(0, 740),
            const [Color(0xFF5E6086), Color(0xFF424266), Color(0xFF242236)],
            const [0, 0.45, 1],
          ),
      );
      c.save();
      c.clipPath(_dagP);
      for (var i = 0; i < 44; i++) {
        final x = -_w / 2 + _w * _h(i, 11), y = _sirt(x) + 20 + 260 * _h(i, 12);
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..lineTo(x + 18 + 40 * _h(i, 13), y + 70 + 60 * _h(i, 14))
            ..lineTo(x - 10, y + 48)
            ..close(),
          Paint()..color = const Color(0xFF1C1A2E).withValues(alpha: 0.26),
        );
      }
      c.restore();
    });
    _cephe = _Resim(Rect.fromLTRB(-_w / 2, 340, _w / 2, 1000), kat, (c) {
      c.drawRect(
        Rect.fromLTRB(-_w / 2, 560, _w / 2, 860),
        Paint()
          ..shader = Gradient.linear(
            const Offset(0, 560),
            const Offset(0, 790),
            const [Color(0x00302C44), Color(0xB0302C44)],
          ),
      );
      var i = 0;
      for (var x = 342.0; x < _w / 2 + 40; x += 188, i++) {
        final w = 160.0 + 20 * _h(i, 41), h = 172.0 + 22 * _h(i, 42);
        erzurumEvi(c, x + 14, 850, w, h, k, 3, 3 + i);
        erzurumEvi(c, -x - 14 - w, 848, w, h + 6, k, 3, 2 + i);
      }
      medreseCiz(c, const Offset(0, 846), 1.22, k, 3, ince: true);
      final yer = Path()..moveTo(-_w / 2, 846);
      for (var x = -_w / 2; x <= _w / 2 + 10; x += 10) {
        yer.lineTo(x, 846 + 3 * math.sin(x / 60));
      }
      c.drawPath(
        yer
          ..lineTo(_w / 2 + 10, 1000)
          ..lineTo(-_w / 2, 1000)
          ..close(),
        Paint()
          ..shader = Gradient.linear(
            const Offset(0, 840),
            const Offset(0, 1000),
            const [Color(0xFF7C7EA2), Color(0xFF424060), Color(0xFF181624)],
            const [0, 0.25, 1],
          ),
      );
    });
    _pano = _Resim(Rect.fromLTRB(-_w / 2, 0, _w / 2, 1000), kat, (c) {
      c.drawRect(
        Rect.fromLTRB(-_w / 2, 0, _w / 2, 1000),
        Paint()..color = const Color(0xFF1C171F),
      );
      final r = math.Random(4);
      for (var y = -20.0; y < 880; y += 62) {
        var x = -_w / 2 - 60 * r.nextDouble();
        while (x < _w / 2) {
          final w = 90 + 80 * r.nextDouble();
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 2, y + 2, w - 4, 58),
              const Radius.circular(3),
            ),
            Paint()
              ..color = Color.lerp(
                const Color(0xFF2A2229),
                const Color(0xFF3E3238),
                r.nextDouble(),
              )!,
          );
          x += w;
        }
      }
      c.drawRect(
        Rect.fromLTRB(-_w / 2, 872, _w / 2, 1000),
        Paint()
          ..shader = Gradient.linear(
            const Offset(0, 866),
            const Offset(0, 1000),
            const [Color(0xFF76708C), Color(0xFF242030)],
          ),
      );
    });
  }

  @override
  void onRemove() {
    _gok?.birak();
    _cephe?.birak();
    _pano?.birak();
    super.onRemove();
  }

  /// Geçilir: sahne kısa bir kararmayla biter.
  void gec() {
    if (t < sure - 0.6) t = sure - 0.6;
  }

  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    final yurur = t > 0.3 && _x < 52;
    _in
      ..forward = yurur ? 60 : 0
      ..reach = 0.75 * _ss(_yakin + 0.3, _yakin + 1.4, t);
    if (yurur) _x = math.min(52, _x + 60 * 1.75 * dt);
    _saye.step(math.min(dt, 1 / 30), _in);
    final audio = GameAudio.instance;
    const sozler = [
      (0.5, 'medrese1'),
      (_yakin + 0.6, 'medrese2'),
      (_dag + 0.3, 'medrese3'),
      (_goz + 0.9, 'medrese4'),
    ];
    if (_soz < sozler.length && t >= sozler[_soz].$1) {
      game.narration.whisper(S.of(sozler[_soz].$2), story: false);
      _soz++;
    }
    const sesler = [
      (_yakin + 1.6, 'firefly', 0.5),
      (_yakin + 2.6, 'grind', 0.45),
      (_dag + 0.2, 'gust', 0.7),
      (_goz, 'thunder', 0.55),
    ];
    if (_ses < sesler.length && t >= sesler[_ses].$1) {
      audio.play(sesler[_ses].$2, volume: sesler[_ses].$3);
      _ses++;
    }
    if (yurur) audio.play('step_snow', volume: 0.3, minGapMs: 430);
    if (t >= sure && !_done) {
      _done = true;
      bitti();
    }
  }

  @override
  void render(Canvas canvas) {
    final g = game.size;
    final s = g.y / 1000;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, g.x, g.y));
    canvas.translate(g.x / 2, 0);
    canvas.scale(s);
    final yakin = t >= _yakin && t < _dag;
    yakin ? _yakinCiz(canvas) : _genisCiz(canvas);
    // Kesmelerde ve sonda kısa kararma.
    double yani(double an) => 1 - ((t - an).abs() / 0.38).clamp(0.0, 1.0);
    final kara = [
      1 - _ss(0, 0.9, t),
      yani(_yakin),
      yani(_dag),
      _ss(sure - 0.6, sure - 0.05, t),
    ].reduce(math.max);
    if (kara > 0.003) {
      canvas.drawRect(
        Rect.fromLTRB(-_w / 2 - 10, -10, _w / 2 + 10, 1010),
        Paint()..color = Color.fromRGBO(6, 4, 5, kara),
      );
    }
    canvas.restore();
  }

  void _saye1(Canvas c, Offset ayak, double olcek) {
    c.save();
    c.translate(ayak.dx, ayak.dy);
    c.scale(olcek);
    _saye.paint(c, rim: 0.4);
    c.restore();
  }

  void _isikHavuzu(Canvas c, Offset m, double w, double h, double a) {
    c.save();
    c.translate(m.dx, m.dy);
    c.scale(1, h / w);
    c.drawCircle(
      Offset.zero,
      w / 2,
      Paint()
        ..shader = Gradient.radial(Offset.zero, w / 2, [
          const Color(0xFFFFC070).withValues(alpha: a),
          const Color(0x00FFC070),
        ]),
    );
    c.restore();
  }

  void _genisCiz(Canvas c) {
    final golge = _ss(_dag + 0.3, _dag + 2.6, t);
    final uyan = _ss(_goz, _goz + 0.5, t);
    // Dağ uyanırken yer hafifçe titrer.
    if (uyan > 0 && !_done) {
      final q = 2.4 * uyan * (1 - 0.7 * _ss(_goz + 0.6, _goz + 2.4, t));
      c.translate(q * math.sin(t * 47), q * 0.7 * math.cos(t * 41));
    }
    _gok!.ciz(c);
    if (golge > 0) {
      c.save();
      c.clipPath(_dagP);
      const m = Offset(0, 520);
      c.drawCircle(
        m,
        430,
        Paint()
          ..shader = Gradient.radial(
            m,
            430,
            [
              const Color(0xFFFFB45C).withValues(alpha: 0.38 * golge),
              const Color(0xFFE08840).withValues(alpha: 0.12 * golge),
              const Color(0x00E08840),
            ],
            const [0, 0.55, 1],
          ),
      );
      for (final y in const [-1.0, 1.0]) {
        c.save();
        c.translate(y * 6, 690 + 250 * (1 - golge));
        c.scale(1.24);
        final p = golgeEjder(y, t * 0.8);
        // Düşük grafikte yumuşak kenar tek katmanla.
        for (final (b, a)
            in Settings.lowGraphics
                ? const [(1.6, 0.82)]
                : const [(9.0, 0.60), (1.6, 0.72)]) {
          c.drawPath(
            p,
            Paint()
              ..color = const Color(0xFF0A0816).withValues(alpha: a * golge)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, b),
          );
        }
        _pullar(c, y, golge);
        if (uyan > 0) {
          final e = golgeGoz(y, t * 0.8);
          c.drawCircle(
            e,
            30,
            Paint()
              ..shader = Gradient.radial(e, 30, [
                const Color(0xFFFFC070).withValues(alpha: 0.6 * uyan),
                const Color(0x00FFC070),
              ]),
          );
          c.translate(e.dx, e.dy);
          c.scale(-y, uyan);
          c.drawPath(
            Path()
              ..moveTo(-3, -5)
              ..quadraticBezierTo(8, -8, 17, 3)
              ..quadraticBezierTo(6, 6, -3, -5)
              ..close(),
            Paint()..color = const Color(0xFFFFDC9C),
          );
        }
        c.restore();
      }
      c.restore();
      // Yamaçta birer birer yanan Kandilci fenerleri.
      for (var i = 0; i < 5; i++) {
        final a = _ss(_goz + 1.2 + i * 0.28, _goz + 1.6 + i * 0.28, t);
        if (a <= 0) continue;
        final x = 262.0 + i * 24 - 5 * (t - _goz);
        final m = Offset(x, _sirt(x) + 96 - i * 7);
        c.drawCircle(
          m,
          20,
          Paint()
            ..shader = Gradient.radial(m, 20, [
              const Color(0xFF7FE6D2).withValues(alpha: 0.8 * a),
              const Color(0x007FE6D2),
            ]),
        );
        c.drawCircle(
          m,
          2.2,
          Paint()..color = const Color(0xFFE8FFF8).withValues(alpha: a),
        );
      }
    }
    _cephe!.ciz(c);
    _isikHavuzu(c, Offset(_x + 26, 862), 420, 50, 0.5);
    _saye1(c, Offset(_x, 852), 1.75);
    _kar(c, 90, 1 + 2.2 * uyan);
  }

  void _pullar(Canvas c, double y, double a) {
    final p = Paint()
      ..color = const Color(0xFFC8A8C0).withValues(alpha: 0.17 * a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 15; i++) {
      final u = i / 16;
      final m = Offset(y * (20 + 118 * math.sin(u * 1.75)), -262 * u);
      for (final o in const [-14.0, 0.0, 14.0]) {
        c.drawArc(
          Rect.fromCircle(
            center: m.translate(o * (1 - 0.3 * u), i.isEven ? 0 : 6),
            radius: 9,
          ),
          0.2,
          math.pi - 0.4,
          false,
          p,
        );
      }
    }
  }

  void _yakinCiz(Canvas c) {
    final u = t - _yakin;
    final isik = 0.18 + 0.72 * _ss(0.4, 2.2, u);
    final goz = _ss(2.6, 3.2, u) * (0.88 + 0.12 * math.sin(t * 7));
    // Ağır ağır yaklaşan bakış.
    final z = 1 + 0.045 * u / (_dag - _yakin);
    c.translate(0, 620 * (1 - z));
    c.scale(z);
    _pano!.ciz(c);
    c.save();
    c.translate(50, 872);
    c.scale(1.24);
    panoCiz(
      c,
      erzurumGece,
      isik: isik,
      goz: goz,
      lamba: const Offset(-105, -95),
    );
    if (goz > 0) {
      c.translate(0, -46);
      c.scale(1.12);
      for (final y in const [-1.0, 1.0]) {
        final e = ejderGoz(y);
        c.drawCircle(
          e,
          26,
          Paint()
            ..shader = Gradient.radial(e, 26, [
              const Color(0xFFFFC860).withValues(alpha: 0.55 * goz),
              const Color(0x00FFC860),
            ]),
        );
      }
    }
    c.restore();
    c.drawRect(
      Rect.fromLTRB(-_w / 2 - 10, -40, _w / 2 + 10, 1040),
      Paint()
        ..shader = Gradient.radial(
          const Offset(-65, 740),
          760,
          const [Color(0x00060408), Color(0x66060408), Color(0xE8060408)],
          const [0.25, 0.6, 1],
        ),
    );
    _isikHavuzu(c, const Offset(-90, 888), 640, 70, 0.35 + 0.35 * isik);
    _saye1(c, const Offset(-195, 884), 6.4);
    // Işıkta dönen toz.
    for (var i = 0; i < 26; i++) {
      final q = (_h(i, 51) + t * (0.02 + 0.02 * _h(i, 52))) % 1;
      final m = Offset(
        -60 + 300 * (_h(i, 53) - 0.4) + 12 * math.sin(t * 0.8 + i),
        860 - 420 * q,
      );
      c.drawCircle(
        m,
        1.3 + 1.4 * _h(i, 54),
        Paint()
          ..color = const Color(0xFFFFD8A0)
              .withValues(alpha: 0.42 * isik * math.sin(math.pi * q)),
      );
    }
  }

  void _kar(Canvas c, int n, double hiz) {
    for (var i = 0; i < n; i++) {
      final y = (_h(i, 32) * 1000 + t * (26 + 30 * _h(i, 35)) * hiz) % 1000;
      final x =
          -_w / 2 +
          (_h(i, 31) * _w + 16 * math.sin(t * 0.7 + i) + y * 0.05) % _w;
      c.drawCircle(
        Offset(x, y),
        0.8 + 1.8 * _h(i, 33),
        Paint()
          ..color = const Color(0xFFDCE0F4)
              .withValues(alpha: 0.2 + 0.35 * _h(i, 34)),
      );
    }
  }
}
