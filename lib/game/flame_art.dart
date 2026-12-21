import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

/// Gerçekçi alev: iç içe üç dil (kızıl dış, turuncu orta, akkor çekirdek),
/// dibinde mavi yanma, tepeden kopup sönen alev parçaları ve yükselen
/// kıvılcımlar. Dil, gövde boyunca yukarı akan bir dalgayla kıvrılır;
/// tepeye doğru salınım büyür (alev dipte sakin, uçta oynak).
///
/// Ayak noktası orijindedir; alev yukarı (eksi y) uzanır.
class FlameArt {
  FlameArt._();

  static final _fill = Paint();
  static final _glow = Paint()..blendMode = BlendMode.plus;

  /// [t] saniye; [h] alevin boyu, [w] dipteki genişliği; [grow] 0..1
  /// tutuşma (0: yok, 1: tam); [seed] her alevi ayrı oynatır.
  static void paint(
    Canvas canvas,
    double t,
    double h,
    double w, {
    double grow = 1,
    double seed = 0,
  }) {
    if (grow <= 0) return;
    // Boy hem tutuşmayla hem nefes alır gibi kendi kendine oynar.
    final breathe = 0.9 + 0.1 * _n(t * 3.1 + seed * 7);
    final hh = h * grow * breathe;
    final ww = w * (0.6 + 0.4 * grow);

    // Dış dil: kızıl, uca doğru dumana karışıp saydamlaşır.
    _tongue(canvas, t, hh * 1.02, ww, seed, 1.0, const [
      Color(0xF2D9481A),
      Color(0xC0B8301A),
      Color(0x00701810),
    ]);
    // Orta dil: turuncu.
    _tongue(canvas, t * 1.15, hh * 0.78, ww * 0.74, seed + 3.1, 0.8, const [
      Color(0xFFFF9A2E),
      Color(0xD0FF7A1E),
      Color(0x00FF5A10),
    ]);
    // Çekirdek: akkor sarı-beyaz, kısa ve sakin.
    _tongue(canvas, t * 1.3, hh * 0.46, ww * 0.44, seed + 6.7, 0.45, const [
      Color(0xFFFFF8E0),
      Color(0xF0FFE08A),
      Color(0x00FFC050),
    ]);
    // Dipte mavi yanma: yakıtın hemen üstünde ince bir şerit.
    _fill
      ..color = const Color(0xFFFFFFFF)
      ..shader = ui.Gradient.radial(Offset(0, -ww * 0.18), ww * 0.5, [
        const Color(0x605A8CFF),
        const Color(0x005A8CFF),
      ]);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -ww * 0.18),
        width: ww * 0.7,
        height: ww * 0.26,
      ),
      _fill,
    );

    // Tepeden kopan alev parçaları: yükselir, küçülür, söner.
    for (var i = 0; i < 3; i++) {
      final period = 0.42 + i * 0.09;
      final q = ((t + seed * 0.37 + i * 0.29) / period) % 1.0;
      final y = -hh * (0.62 + 0.55 * q);
      final x = _n(t * 2.3 + i * 4.1 + seed) * ww * 0.35 * (0.5 + q);
      final r = ww * 0.16 * (1 - q) * grow;
      if (r <= 0.3) continue;
      _fill
        ..color = const Color(0xFFFFFFFF)
        ..shader = ui.Gradient.radial(Offset(x, y), r * 1.6, [
          const Color(0xFFFFB040).withValues(alpha: 0.85 * (1 - q)),
          const Color(0x00FF6A20),
        ]);
      canvas.drawPath(_drop(Offset(x, y), r), _fill);
    }

    // Kıvılcımlar: hızlı yükselir, yana savrulur, söner.
    _fill.shader = null;
    for (var i = 0; i < 6; i++) {
      final period = 0.9 + (i % 3) * 0.25;
      final q = ((t * 0.8 + i * 0.173 + seed * 0.61) / period) % 1.0;
      final y = -hh * 0.3 - q * hh * 1.1;
      final x =
          math.sin(i * 2.4 + seed) * ww * 0.3 + _n(t * 1.7 + i * 3.3) * 10 * q;
      final a = (1 - q) * grow;
      if (a <= 0.02) continue;
      _fill.color = Color.lerp(
        const Color(0xFFFFE8A8),
        const Color(0xFFFF6A20),
        q,
      )!.withValues(alpha: 0.9 * a);
      canvas.drawCircle(Offset(x, y), 1.1 * (1 - q * 0.5), _fill);
    }

    // Çekirdeğin sıcak parlaması (toplamalı, küçük).
    _glow.shader = ui.Gradient.radial(Offset(0, -hh * 0.22), ww * 0.9, [
      const Color(0xFFFFC878).withValues(alpha: 0.35 * grow),
      const Color(0x00FFA040),
    ]);
    canvas.drawCircle(Offset(0, -hh * 0.22), ww * 0.9, _glow);
  }

  /// Tutuşmadan hemen önce dipte kıpırdayan küçük alev dilcikleri.
  static void sputter(
    Canvas canvas,
    double t,
    double w,
    double k,
    double seed,
  ) {
    if (k <= 0) return;
    for (var i = 0; i < 3; i++) {
      final on = _n(t * 9 + i * 5.3 + seed);
      if (on < 0.1) continue;
      canvas.save();
      canvas.translate((i - 1) * w * 0.28, 0);
      paint(canvas, t + i, w * 1.4 * k * on, w * 0.35, seed: seed + i * 11);
      canvas.restore();
    }
  }

  static void _tongue(
    Canvas canvas,
    double t,
    double h,
    double w,
    double seed,
    double sway,
    List<Color> colors,
  ) {
    const n = 9;
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final f = i / n;
      // Gövde boyunca yukarı akan dalga; tepeye doğru büyür.
      final wave =
          _n(t * 4.2 - f * 2.6 + seed) * 0.7 +
          _n(t * 7.9 - f * 4.1 + seed * 1.7) * 0.3;
      final cx = wave * w * 0.55 * sway * math.pow(f, 1.4);
      // Genişlik: dipte yuvarlak, ortada dolgun, uca doğru incelir.
      final half =
          w /
          2 *
          math.pow(math.sin(math.min(1.0, f * 3.2 + 0.25) * math.pi / 2), 0.7) *
          math.pow(1 - f, 0.85);
      final y = -f * h;
      left.add(Offset(cx - half, y));
      right.add(Offset(cx + half, y));
    }
    final path = Path()..moveTo(right.first.dx, right.first.dy);
    // Dip: yuvarlak.
    path.quadraticBezierTo(0, w * 0.12, left.first.dx, left.first.dy);
    _smooth(path, left);
    _smooth(path, right.reversed.toList());
    path.close();
    _fill
      ..color = const Color(0xFFFFFFFF)
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, -h), colors, const [
        0,
        0.55,
        1,
      ]);
    canvas.drawPath(path, _fill);
  }

  /// Noktalardan geçen yumuşak çizgi (ara noktalarda kırılmaz).
  static void _smooth(Path path, List<Offset> pts) {
    for (var i = 0; i < pts.length - 1; i++) {
      final mid = Offset.lerp(pts[i], pts[i + 1], 0.5)!;
      path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
  }

  /// Ucu yukarı bakan damla.
  static Path _drop(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r * 2.2)
    ..quadraticBezierTo(c.dx + r * 1.1, c.dy - r * 0.4, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - r * 1.1, c.dy - r * 0.4, c.dx, c.dy - r * 2.2)
    ..close();

  /// Yumuşak gürültü (-1..1).
  static double _n(double x) =>
      (math.sin(x * 1.7) +
          math.sin(x * 2.9 + 1.3) * 0.6 +
          math.sin(x * 5.3 + 4.1) * 0.25) /
      1.85;
}
