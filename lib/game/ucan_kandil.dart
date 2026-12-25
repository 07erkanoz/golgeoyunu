import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'kandilci_art.dart';
import 'level.dart';
import 'palette.dart';

/// Kandilcilerin uçan kandili: görünüşü ve ışığı. Oynanış
/// [LanternBalloon]'da.
abstract final class UcanKandil {
  static const _soguk = Color(0xFF7FE8D6);
  static const _ak = Color(0xFFE6FFF8);
  static const _deri = Color(0xFF241A1C);

  /// Işığın yarı açısı ve asılı fenerin alevinin balon ağzından aşağıda
  /// kaldığı uzaklık.
  static const yari = 0.36;
  static const double alev = 36;

  static Color _s(double a) => _soguk.withValues(alpha: a.clamp(0.0, 1.0));

  // ------------------------------------------------------------- ışık

  /// Fenerden aşağı inen ışık: kayada kesilir, kenarı yumuşak, uca doğru
  /// söner; değdiği zeminde gölcük bırakır ([sade]: az dilim, tozsuz). [o] fenerin dünyadaki yeri;
  /// tuval dünya koordinatındadır.
  static void isik(
    Canvas c,
    Level lv,
    Offset o,
    double boy,
    double t,
    double suphe, {
    bool sade = false,
  }) {
    final renk = Color.lerp(_soguk, const Color(0xFFF2FFFC), suphe * 0.7)!;
    final adim = sade ? 8 : 2;
    // Az dilimde de toplam parlaklık aynı kalır.
    final dilim =
        1 - math.pow(1 - (0.21 + 0.11 * suphe) * 5 / 16, adim / 2).toDouble();
    const n = 64;
    final ucl = <Offset>[], carp = <Offset?>[];
    for (var i = 0; i <= n; i++) {
      final a = (i / n * 2 - 1) * yari;
      final dx = math.sin(a), dy = math.cos(a);
      final d = lv.rayToRock(o, dx, dy, boy / dy);
      final u = math.min(boy / dy, d + 3);
      ucl.add(o + Offset(dx, dy) * u);
      carp.add(d < boy / dy - 1 ? o + Offset(dx, dy) * d : null);
    }
    final boya = Paint()
      ..blendMode = BlendMode.screen
      ..isAntiAlias = false
      ..shader = ui.Gradient.radial(
        o,
        boy,
        [
          renk.withValues(alpha: dilim),
          renk.withValues(alpha: dilim * 0.42),
          renk.withValues(alpha: dilim * 0.12),
          renk.withValues(alpha: 0),
        ],
        const [0, 0.35, 0.72, 1],
      );
    // İç içe ince dilimler: kenar kademe kademe söner.
    for (var a0 = 0; a0 < n ~/ 2; a0 += adim) {
      final a1 = n - a0, k = 1 - 2 * a0 / n;
      c.drawPath(
        Path()..addPolygon([
          o.translate(-3 * k, 0),
          for (var i = a0; i <= a1; i++) ucl[i],
          o.translate(3 * k, 0),
        ], true),
        boya,
      );
    }
    if (sade) return;
    // Zemindeki ışık gölcüğü.
    for (var i = 0; i <= n; i++) {
      final p = carp[i];
      if (p == null) continue;
      final m = 1 - (i / n * 2 - 1).abs();
      final u = 1 - (p - o).distance / boy;
      glowDot(c, p, 9, renk, (0.10 + 0.12 * suphe) * m * u * 0.9);
    }
    // Işıkta dönen tozlar.
    for (var i = 0; i < 16; i++) {
      final h = (math.sin(i * 91.7) * 43758.5).abs() % 1;
      final u = (h + t * (0.018 + 0.02 * ((i * 7) % 5) / 5)) % 1;
      final y = 22 + u * (boy - 30);
      final x = math.sin(i * 2.4 + t * 0.35) * y * 0.27;
      final p = o + Offset(x, y);
      if (lv.solid((p.dx / kTile).floor(), (p.dy / kTile).floor())) continue;
      c.drawCircle(
        p,
        0.5 + 0.5 * h,
        Paint()
          ..color = _ak.withValues(
            alpha: 0.55 * (1 - u) * math.sin(math.pi * u).clamp(0.0, 1.0),
          ),
      );
    }
  }

  // ----------------------------------------------------------- motifler

  static void _koc(Canvas c, Offset o, double b, Paint p) {
    for (final x in const [-1.0, 1.0]) {
      c.drawPath(
        Path()..addPolygon([
          for (final (a, d) in const [
            (1.4, 4.0),
            (1.4, -4.6),
            (8.4, -4.6),
            (8.4, 2.0),
            (4.6, 2.0),
            (4.6, -1.0),
          ])
            o + Offset(x * a, d) * (b / 10),
        ], false),
        p,
      );
    }
  }

  /// Kandilci'nin kendi feneri (aynı çizim), iplerle asılı.
  static void _fener(
    Canvas c,
    Offset o,
    double lx,
    double boy,
    double suphe,
    List<Offset> ipler,
  ) {
    final ip = Paint()
      ..color = const Color(0xFF0E090A)
      ..strokeWidth = 1;
    for (final i in ipler) {
      c.drawLine(i, o.translate(i.dx * 0.16, 1), ip);
    }
    glowDot(c, o.translate(0, boy * 0.62), 26 + 8 * suphe, _soguk, 0.55);
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(-math.atan2(lx, 16) * 0.6);
    if (KandilciArt.ready) {
      final im = KandilciArt.image('lantern');
      final w = boy * im.width / im.height;
      KandilciArt.draw(c, 'lantern', Rect.fromLTWH(-w / 2, 0, w, boy));
    } else {
      // Resimler gelene dek sade fener.
      final koyu = Paint()..color = const Color(0xFF0E090A);
      c.drawRect(Rect.fromLTRB(-6, boy * 0.36, 6, boy * 0.94), koyu);
      c.drawRect(
        Rect.fromLTRB(-4, boy * 0.44, 4, boy * 0.86),
        Paint()..color = _s(0.95),
      );
    }
    c.restore();
    glowDot(c, o.translate(0, boy * 0.66), 7, _ak, 0.7);
  }

  /// Gözlü deri balon: karnındaki kuşakta Sâye'yi izleyen göz ([bak]
  /// birim yön), altında Kandilci'nin kendi feneri. Orijin balonun ağzı.
  static void gozluBalon(
    Canvas c,
    double lx,
    double t,
    double suphe,
    Offset bak,
  ) {
    c.save();
    c.rotate(lx * 0.006);
    final nefes = 1 + 0.012 * math.sin(t * 1.7);
    c.save();
    c.scale(1 / nefes, nefes);
    const m = Offset(0, -47);
    final g = Path()
      ..moveTo(0, -86)
      ..cubicTo(28, -86, 41, -66, 38, -45)
      ..cubicTo(35, -26, 17, -10, 10, 0)
      ..lineTo(-10, 0)
      ..cubicTo(-17, -10, -35, -26, -38, -45)
      ..cubicTo(-41, -66, -28, -86, 0, -86)
      ..close();
    glowDot(c, m, 66, _soguk, 0.14 + 0.22 * suphe);
    c.drawPath(g, Paint()..color = _deri);
    c.save();
    c.clipPath(g);
    // Alev deriyi ağızdan yukarı doğru aydınlatır.
    c.drawRect(
      const Rect.fromLTRB(-44, -90, 44, 4),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(0, -8),
          74,
          [_s(0.70 + 0.2 * suphe), _s(0.34), _s(0.06)],
          const [0, 0.42, 1],
        ),
    );
    // Dilimlerin kabarıklığı: iki yanı koyulaşır.
    c.drawRect(
      const Rect.fromLTRB(-44, -90, 44, 4),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-40, 0),
          const Offset(40, 0),
          const [Color(0x99080506), Color(0x00080506), Color(0x99080506)],
          const [0, 0.5, 1],
        ),
    );
    final dikis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xCC0E080A);
    for (final k in const [-1.0, -0.62, -0.22, 0.22, 0.62, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(0, -86)
          ..cubicTo(k * 38, -78, k * 46, -42, k * 10, 0),
        dikis,
      );
    }
    // Karın kuşağı ve iki kenar dikişi.
    Path kusak(double u, double a) => Path()
      ..moveTo(-46, u)
      ..quadraticBezierTo(0, u + 9, 46, u)
      ..lineTo(46, a)
      ..quadraticBezierTo(0, a + 9, -46, a)
      ..close();
    c.drawPath(kusak(-65, -38), Paint()..color = const Color(0xF2150E10));
    final ince = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = _s(0.42);
    for (final y in const [-62.5, -40.5]) {
      c.drawPath(
        Path()
          ..moveTo(-46, y)
          ..quadraticBezierTo(0, y + 9, 46, y),
        ince,
      );
    }
    final zimba = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.miter
      ..color = _s(0.80);
    for (final x in const [-1.0, 1.0]) {
      _koc(c, Offset(30.5 * x, -48.6), 5.2, zimba);
    }
    c.restore();

    // Göz: kuşağın ortasında badem oyma.
    final ac = 0.66 + 0.34 * suphe;
    final kirp = (t % 5.2) < 0.18 ? 0.10 : 1.0;
    final h = 12.5 * ac * kirp;
    Path badem(double w, double h) => Path()
      ..moveTo(-w, m.dy)
      ..quadraticBezierTo(0, m.dy - h * 1.95, w, m.dy)
      ..quadraticBezierTo(0, m.dy + h * 1.95, -w, m.dy)
      ..close();
    final goz = badem(21, h);
    c.drawPath(goz, Paint()..color = const Color(0xFF0A1414));
    c.save();
    c.clipPath(goz);
    c.drawRect(
      Rect.fromCenter(center: m, width: 44, height: 40),
      Paint()..shader = ui.Gradient.radial(m, 22, [_s(0.55), _s(0.10)]),
    );
    final b = m + Offset(bak.dx * 8.5, bak.dy * 3.2);
    c.drawCircle(
      b,
      9.6,
      Paint()
        ..shader = ui.Gradient.radial(
          b,
          9.6,
          [_ak, _soguk, const Color(0xFF2E7C74)],
          const [0, 0.55, 1],
        ),
    );
    c.drawCircle(
      b,
      5.0 - 1.6 * suphe,
      Paint()..color = const Color(0xFF081010),
    );
    c.drawCircle(
      b.translate(-1.8, -2.0),
      1.3,
      Paint()..color = const Color(0xF0FFFFFF),
    );
    c.restore();
    c.drawPath(
      goz,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Color.lerp(_soguk, _ak, suphe)!.withValues(alpha: 0.9),
    );
    // Sırtında ince ay ışığı.
    c.drawPath(
      Path()
        ..moveTo(-33, -64)
        ..cubicTo(-29, -78, -15, -85, 1, -85),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x66A9B8C8),
    );
    c.restore();
    // Pirinç tepelik ve ağız halkası.
    final pr = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-10, 0),
        const Offset(10, 0),
        const [Color(0xFF5E4226), Color(0xFFB08650), Color(0xFF5E4226)],
        const [0, 0.5, 1],
      );
    c.drawPath(
      Path()
        ..moveTo(-9, -84)
        ..quadraticBezierTo(0, -88, 9, -84)
        ..quadraticBezierTo(3, -90, 1.6, -97)
        ..lineTo(-1.6, -97)
        ..quadraticBezierTo(-3, -90, -9, -84)
        ..close(),
      pr,
    );
    c.drawCircle(const Offset(0, -98.5), 2.2, pr);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-12.5, -2.5, 12.5, 2.5),
        const Radius.circular(2),
      ),
      pr,
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 2.4), width: 18, height: 2.8),
      Paint()..color = _ak.withValues(alpha: 0.9),
    );
    // Kırmızı püsküller.
    final ps = Paint()
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF8A2E24);
    for (final x in const [-12.0, 12.0]) {
      final s = math.sin(t * 1.6 + x) * 1.6 - lx * 0.4;
      c.drawCircle(Offset(x, 4), 1.7, pr);
      for (final d in const [-1.4, 0.0, 1.4]) {
        c.drawLine(Offset(x + d * .6, 5), Offset(x + d + s, 15), ps);
      }
    }
    c.restore();
    _fener(c, Offset(lx, 15), lx, 31, suphe, const [
      Offset(-8, 2),
      Offset(8, 2),
      Offset(0, 3),
    ]);
  }
}
