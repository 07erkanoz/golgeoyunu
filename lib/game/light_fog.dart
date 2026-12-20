import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

/// Işığın içinde görünen sis (deneme). Havada yatay uzanan ince sis
/// tülleri dünyaya bağlıdır ve rüzgârla yavaşça süzülür; yalnız ışığın
/// düştüğü yerde seçilir, karanlıkta görünmez.
///
/// Sis ışık eklemez: toplamalı değil, olağan saydam boyamayla sütlü bir tül
/// olarak sahnenin üstüne serilir; ardındaki duvarı ve sütunu hafifçe
/// örter (karşıtlığı düşürür). Renk matrisi ya da ara katman yok.
class LightFog {
  LightFog._();

  static final _paint = Paint();
  static final _seen = <int>{};

  /// Arka ve ön tül katmanları: ızgara adımı, boyut, hız ve yoğunluk.
  static const _layers = [
    (
      cw: 240.0,
      ch: 80.0,
      rx: 170.0,
      rxr: 150.0,
      ry: 0.2,
      sp: 0.035,
      amp: 90.0,
      a: 0.16,
      salt: 1,
    ),
    (
      cw: 150.0,
      ch: 52.0,
      rx: 100.0,
      rxr: 90.0,
      ry: 0.16,
      sp: 0.06,
      amp: 60.0,
      a: 0.11,
      salt: 9,
    ),
  ];

  /// [lights]: merkez, yarıçap, güç ve renk. [solidAt] kayanın içine düşen
  /// tülü atlamak için. [k] şimşek anında söner (1 - şimşek).
  static void paint(
    Canvas canvas,
    List<(Offset, double, double, Color)> lights,
    double time,
    Rect view,
    bool Function(Offset) solidAt, {
    double k = 1,
  }) {
    if (lights.isEmpty || k <= 0) return;
    for (final l in _layers) {
      _seen.clear();
      for (final (c, r, _, _) in lights) {
        final b = Rect.fromCircle(center: c, radius: r + l.rx);
        if (!b.overlaps(view)) continue;
        for (
          var iy = (b.top / l.ch).floor();
          iy <= (b.bottom / l.ch).floor();
          iy++
        ) {
          for (
            var ix = (b.left / l.cw).floor();
            ix <= (b.right / l.cw).floor();
            ix++
          ) {
            if (!_seen.add(ix * 92821 + iy)) continue;
            final h1 = _hash(ix, iy, l.salt), h2 = _hash(ix, iy, l.salt + 1);
            final h3 = _hash(ix, iy, l.salt + 2),
                h4 = _hash(ix, iy, l.salt + 3);
            // Her hücrede tül yok: aralarında açıklık kalsın.
            if (h4 < 0.3) continue;
            final at = Offset(
              (ix + h1) * l.cw + math.sin(time * l.sp + h3 * 6.283) * l.amp,
              (iy + h2) * l.ch + math.sin(time * l.sp * 0.7 + h4 * 6.283) * 8,
            );
            if (solidAt(at)) continue;
            final (lit, col) = _litAt(at, lights);
            if (lit <= 0.02) continue;
            // Yoğunluk yavaşça nefes alır: tül incelir, kalınlaşır.
            final breathe = 0.65 + 0.35 * math.sin(time * 0.18 + h1 * 6.283);
            final a = (l.a * lit * breathe * k).clamp(0.0, 0.2);
            if (a < 0.004) continue;
            final rx = l.rx + l.rxr * h3;
            final tint = Color.lerp(col, const Color(0xFFC8BCAE), 0.6)!;
            _blob(canvas, at, rx, l.ry + 0.08 * h2, tint, a);
            // İkinci, kaymış küçük tül: düz bir elips gibi durmasın.
            _blob(
              canvas,
              at.translate(rx * (h2 - 0.5) * 0.8, -rx * 0.05),
              rx * 0.55,
              l.ry * 1.3,
              tint,
              a * 0.7,
            );
          }
        }
      }
    }
  }

  static void _blob(
    Canvas canvas,
    Offset at,
    double rx,
    double squash,
    Color tint,
    double a,
  ) {
    _paint.shader = ui.Gradient.radial(
      Offset.zero,
      rx,
      [
        tint.withValues(alpha: a),
        tint.withValues(alpha: a * 0.5),
        tint.withValues(alpha: 0),
      ],
      const [0, 0.5, 1],
    );
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(1, squash);
    canvas.drawCircle(Offset.zero, rx, _paint);
    canvas.restore();
  }

  /// Noktanın ışıklardan aldığı toplam aydınlık ve en güçlü ışığın rengi.
  static (double, Color) _litAt(
    Offset p,
    List<(Offset, double, double, Color)> lights,
  ) {
    var sum = 0.0, best = 0.0;
    var color = const Color(0xFFFFE6C0);
    for (final (c, r, s, col) in lights) {
      final d = (p - c).distance;
      if (d >= r) continue;
      final v = (1 - d / r) * s;
      sum += v;
      if (v > best) {
        best = v;
        color = col;
      }
    }
    return (math.min(sum, 1.0), color);
  }

  /// Hücreye bağlı sabit rastgele sayı (0..1).
  static double _hash(int x, int y, int salt) {
    final v = math.sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453;
    return v - v.floorToDouble();
  }
}
