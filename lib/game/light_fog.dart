import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

/// Işığın içinde görünen sis ve toz (deneme). Havada duran ince sis ile
/// süzülen toz zerreleri dünyaya bağlıdır: Sâye fenerle yürüdükçe zerreler
/// yerinde kalır, ışık onları sırayla görünür kılar. Karanlıkta hiçbiri
/// görünmez; parlaklık ışığın merkezine yaklaştıkça artar.
///
/// Yalnız toplamalı (plus) çizim kullanılır: renk matrisi ya da ara katman
/// yok (telefonun çizicisinde de aynı görünsün diye).
class LightFog {
  LightFog._();

  /// Sis bulutlarının ve toz zerrelerinin ızgara adımı (dünya birimi).
  static const _wispCell = 150.0;
  static const _moteCell = 30.0;

  static final _wispPaint = Paint()..blendMode = BlendMode.plus;
  static final _motePaint = Paint()..blendMode = BlendMode.plus;
  static final _seen = <int>{};

  /// [lights]: merkez, yarıçap, güç ve renk. [solidAt] kaya içindeki
  /// zerreleri atlamak için. [k] şimşek anında söner (1 - şimşek).
  static void paint(
    Canvas canvas,
    List<(Offset, double, double, Color)> lights,
    double time,
    Rect view,
    bool Function(Offset) solidAt, {
    double k = 1,
  }) {
    if (lights.isEmpty || k <= 0) return;
    _wisps(canvas, lights, time, view, k);
    _motes(canvas, lights, time, view, solidAt, k);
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
      final f = 1 - d / r;
      final v = f * math.sqrt(f) * s;
      sum += v;
      if (v > best) {
        best = v;
        color = col;
      }
    }
    return (math.min(sum, 1.2), color);
  }

  static void _wisps(
    Canvas canvas,
    List<(Offset, double, double, Color)> lights,
    double t,
    Rect view,
    double k,
  ) {
    _seen.clear();
    for (final (c, r, _, _) in lights) {
      final b = Rect.fromCircle(center: c, radius: r + _wispCell);
      if (!b.overlaps(view)) continue;
      for (
        var iy = (b.top / _wispCell).floor();
        iy <= (b.bottom / _wispCell).floor();
        iy++
      ) {
        for (
          var ix = (b.left / _wispCell).floor();
          ix <= (b.right / _wispCell).floor();
          ix++
        ) {
          if (!_seen.add(ix * 92821 + iy)) continue;
          final h1 = _hash(ix, iy, 1), h2 = _hash(ix, iy, 2);
          final h3 = _hash(ix, iy, 3), h4 = _hash(ix, iy, 4);
          // Sis bulutu yavaşça yana süzülür, hafifçe kabarır.
          final at = Offset(
            (ix + h1) * _wispCell + math.sin(t * 0.07 + h3 * 6.283) * 50,
            (iy + h2) * _wispCell + math.sin(t * 0.05 + h4 * 6.283) * 16,
          );
          final (lit, col) = _litAt(at, lights);
          if (lit <= 0.02) continue;
          final rx = 110 + 90 * h3 + 10 * math.sin(t * 0.3 + h1 * 9);
          final a = (0.18 * lit * k).clamp(0.0, 0.2);
          final tint = Color.lerp(col, const Color(0xFFFFF2DC), 0.4)!;
          _wispPaint.shader = ui.Gradient.radial(
            Offset.zero,
            rx,
            [
              tint.withValues(alpha: a),
              tint.withValues(alpha: a * 0.45),
              tint.withValues(alpha: 0),
            ],
            const [0, 0.5, 1],
          );
          canvas.save();
          canvas.translate(at.dx, at.dy);
          canvas.scale(1, 0.42 + 0.12 * h4);
          canvas.drawCircle(Offset.zero, rx, _wispPaint);
          canvas.restore();
        }
      }
    }
  }

  static void _motes(
    Canvas canvas,
    List<(Offset, double, double, Color)> lights,
    double t,
    Rect view,
    bool Function(Offset) solidAt,
    double k,
  ) {
    _seen.clear();
    _motePaint.shader = null;
    for (final (c, r, _, _) in lights) {
      final b = Rect.fromCircle(center: c, radius: r).intersect(view);
      if (b.isEmpty) continue;
      for (
        var iy = (b.top / _moteCell).floor();
        iy <= (b.bottom / _moteCell).floor();
        iy++
      ) {
        for (
          var ix = (b.left / _moteCell).floor();
          ix <= (b.right / _moteCell).floor();
          ix++
        ) {
          if (!_seen.add(ix * 92821 + iy)) continue;
          final h4 = _hash(ix, iy, 8);
          // Her hücrede zerre yok: seyrek, rastgele dağılsın.
          if (h4 < 0.35) continue;
          final h1 = _hash(ix, iy, 5), h2 = _hash(ix, iy, 6);
          final h3 = _hash(ix, iy, 7);
          final at = Offset(
            (ix + h1) * _moteCell +
                math.sin(t * (0.25 + 0.3 * h3) + h4 * 6.283) * 9 +
                math.sin(t * 0.9 + h1 * 20) * 2,
            (iy + h2) * _moteCell +
                math.cos(t * (0.2 + 0.25 * h4) + h3 * 6.283) * 7,
          );
          final (lit, col) = _litAt(at, lights);
          if (lit <= 0.03 || solidAt(at)) continue;
          final twinkle =
              0.55 + 0.45 * math.sin(t * (0.8 + h2 * 1.2) + h1 * 30);
          final a = (0.85 * lit * twinkle * k).clamp(0.0, 0.85);
          final size = 1.1 + 1.8 * h3;
          final tint = Color.lerp(col, const Color(0xFFFFFFFF), 0.55)!;
          _motePaint.color = tint.withValues(alpha: a * 0.16);
          canvas.drawCircle(at, size * 1.9, _motePaint);
          _motePaint.color = tint.withValues(alpha: a);
          canvas.drawCircle(at, size, _motePaint);
        }
      }
    }
  }

  /// Hücreye bağlı sabit rastgele sayı (0..1).
  static double _hash(int x, int y, int salt) {
    final v = math.sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453;
    return v - v.floorToDouble();
  }
}
