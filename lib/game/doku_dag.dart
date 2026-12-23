// Kesintisiz dağ duvarı: yan yana dizilmiş külahlar yerine sırtları birbirine
// bağlanan tek bir kütle. Kar doruklardan dil dil iner, kaya kaburgaları
// yelpaze gibi açılır. Bir kez basılır, yan yana kopyalanır.
import 'dart:math' as math;
import 'dart:ui';

import 'baski.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Bir dağ duvarının renkleri: gövde üstte ve altta, kar, kenar ışığı.
class DagRengi {
  const DagRengi(this.ust, this.alt, this.kar, this.kenar);
  final Color ust, alt, kar, kenar;
}

class DagDuvari {
  DagDuvari({
    required this.en,
    required this.boy,
    required this.doruk,
    required this.tohum,
    required this.renk,
    this.karSinir = 0.5,
    this.taban = 0.42,
    this.isikSoldan = true,
    this.oyma,
  });

  /// Karonun eni ve en yüksek doruğun boyu.
  final double en, boy;

  /// Karodaki doruk sayısı.
  final int doruk;
  final int tohum;
  final DagRengi renk;

  /// Karın başladığı yükseklik (boyun payı); 1 ve üstü: kar yok.
  final double karSinir;

  /// Doruklar arasındaki belin yüksekliği (boyun payı).
  final double taban;
  final bool isikSoldan;

  /// Gövdenin üstüne ek oyma (doruk yerleriyle).
  final void Function(Canvas, List<Offset>)? oyma;

  static const double _alt = 60;

  late final _doruklar = [
    for (var i = 0; i < doruk; i++)
      (
        (i + 0.5 + (_hash(i, tohum) - 0.5) * 0.55) * en / doruk,
        boy * (i == doruk ~/ 2 ? 1 : 0.62 + 0.3 * _hash(i, tohum + 1)),
        en / doruk * (0.52 + 0.3 * _hash(i, tohum + 2)),
        en / doruk * (0.52 + 0.3 * _hash(i, tohum + 3)),
      ),
  ];

  /// Sırtın yüksekliği (karoda dönel).
  double _y(double x) {
    var y = 0.0;
    for (final (px, ph, wl, wr) in _doruklar) {
      for (final k in const [-1, 0, 1]) {
        final d = x - px - k * en;
        final u = d.abs() / (d < 0 ? wl : wr);
        final s = ph * (0.42 * math.exp(-u * 1.7) + 0.58 * math.exp(-u * u * 1.6));
        y = math.max(y, s);
      }
    }
    final f = 2 * math.pi / en;
    final kaba =
        0.045 * math.sin(x * f * 7 + tohum) +
        0.03 * math.sin(x * f * 17 + tohum * 2) +
        0.018 * math.sin(x * f * 39 + 1) +
        0.009 * math.sin(x * f * 83);
    final bel = boy * taban;
    // Bel yumuşak birleşir.
    final a = y - bel;
    return bel + (a + math.sqrt(a * a + 900)) / 2 + boy * kaba;
  }

  late final _baski = Baski(
    Rect.fromLTRB(0, -boy * 1.14, en, _alt),
    _ciz,
    olcek: 1.5,
  );

  void _ciz(Canvas c) {
    final tepe = [
      for (final (px, _, _, _) in _doruklar)
        for (final k in const [-1, 0, 1])
          Offset(px + k * en, -_y(px + k * en)),
    ];
    final sirt = <Offset>[
      for (var x = -4.0; x <= en + 4; x += 4) Offset(x, -_y(x)),
    ];
    final govde = Path()..moveTo(-4, _alt);
    final kenar = Path()..moveTo(sirt.first.dx, sirt.first.dy);
    for (final p in sirt) {
      govde.lineTo(p.dx, p.dy);
      kenar.lineTo(p.dx, p.dy);
    }
    govde
      ..lineTo(en + 4, _alt)
      ..close();
    c.drawPath(
      govde,
      Paint()
        ..shader = Gradient.linear(
          Offset(0, -boy),
          const Offset(0, _alt),
          [renk.ust, renk.alt],
        ),
    );
    c.save();
    c.clipPath(govde);
    // Kar: sırttan aşağı, yüksek yerde kalın; alt kenarı dil dil.
    if (karSinir < 1) {
      final f = 2 * math.pi / en;
      final kar = Path()..moveTo(-4, -boy * 1.2);
      for (final p in sirt) {
        final fazla = math.max(0.0, -p.dy - boy * karSinir);
        final dil =
            0.55 +
            0.24 * math.sin(p.dx * f * 23 + tohum) +
            0.18 * math.sin(p.dx * f * 47 + 1.3) +
            0.1 * math.sin(p.dx * f * 101);
        kar.lineTo(p.dx, p.dy + (fazla <= 0 ? -3 : 4 + fazla * dil * 1.25));
      }
      kar
        ..lineTo(en + 4, -boy * 1.2)
        ..close();
      c.drawPath(
        kar,
        Paint()
          ..shader = Gradient.linear(
            Offset(0, -boy),
            Offset(0, -boy * karSinir * 0.7),
            [renk.kar, Color.lerp(renk.kar, renk.ust, 0.6)!],
          ),
      );
    }
    // Her doruğun gölgede kalan yüzü ve kaburgaları.
    final yon = isikSoldan ? 1.0 : -1.0;
    final golge = Paint()
      ..color = Color.lerp(renk.alt, const Color(0xFF000008), 0.5)!
          .withValues(alpha: 0.34);
    for (final (i, t) in tepe.indexed) {
      final h = -t.dy;
      final yuz = Path()..moveTo(t.dx, t.dy - 6);
      for (var k = 1; k <= 8; k++) {
        final u = k / 8;
        yuz.lineTo(
          t.dx + yon * (10 * math.sin(u * 8 + i) + h * 0.1 * u),
          t.dy + h * u,
        );
      }
      yuz
        ..lineTo(t.dx + yon * h * 0.95, 0)
        ..lineTo(t.dx + yon * h * 0.42, t.dy + h * 0.42)
        ..close();
      c.drawPath(yuz, golge);
      for (var k = 0; k < 9; k++) {
        final s = i * 13 + k;
        final aci = -1 + 2 * (k + 0.2 + 0.6 * _hash(s, tohum + 5)) / 9;
        final bas = 0.1 + 0.26 * _hash(s, tohum + 6);
        final son = bas + 0.26 + 0.36 * _hash(s, tohum + 7);
        Offset q(double v) => Offset(
          t.dx +
              aci * h * 0.95 * math.pow(v, 0.9) +
              math.sin(v * 10 + s * 2.1) * 4,
          t.dy + h * v,
        );
        final yol = Path()..moveTo(q(bas).dx, q(bas).dy);
        final hat = Path()..moveTo(q(bas).dx, q(bas).dy);
        final geri = <Offset>[];
        for (var n = 1; n <= 7; n++) {
          final p = q(bas + (son - bas) * n / 7);
          yol.lineTo(p.dx, p.dy);
          hat.lineTo(p.dx, p.dy);
          geri.add(p + Offset(yon * (2 + 10 * math.sin(math.pi * n / 7)), 1));
        }
        for (final p in geri.reversed) {
          yol.lineTo(p.dx, p.dy);
        }
        c
          ..drawPath(yol..close(), golge)
          ..drawPath(
            hat,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = renk.kenar.withValues(alpha: 0.2),
          );
      }
    }
    oyma?.call(c, tepe);
    c.restore();
    c.drawPath(
      kenar,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = renk.kenar.withValues(alpha: 0.42),
    );
  }

  /// [dip]: eteğin ekrandaki yüksekliği; [olcek]: ekrana göre büyütme.
  void draw(Canvas c, double w, double kayma, double dip, double olcek) {
    final t = en * olcek;
    for (var x = -(kayma % t); x < w; x += t) {
      c.save();
      c.translate(x.roundToDouble(), dip);
      c.scale(olcek);
      _baski.draw(c);
      c.restore();
    }
  }
}
