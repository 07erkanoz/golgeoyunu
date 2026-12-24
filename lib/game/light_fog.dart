import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'resim_deposu.dart';

/// Işığın içinde görünen sis. Havada yatay uzanan ince sis
/// tülleri dünyaya bağlıdır ve rüzgârla yavaşça süzülür; yalnız ışığın
/// düştüğü yerde seçilir, karanlıkta görünmez.
///
/// Sis ışık eklemez: toplamalı değil, olağan saydam boyamayla sütlü bir tül
/// olarak sahnenin üstüne serilir; ardındaki duvarı ve sütunu hafifçe
/// örter (karşıtlığı düşürür). Renk matrisi ya da ara katman yok.
class LightFog {
  LightFog._();

  static final _paint = Paint()..filterQuality = FilterQuality.low;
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
    final doku = _dokuAl();
    if (doku == null) return; // Skia: doku birkaç kare içinde gelir.
    _yerler.clear();
    _kaynaklar.clear();
    _renkler.clear();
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
            _blob(at, rx, l.ry + 0.08 * h2, tint, a);
            // İkinci, kaymış küçük tül: düz bir elips gibi durmasın.
            _blob(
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
    if (_yerler.isEmpty) return;
    canvas.drawAtlas(
      doku,
      _yerler,
      _kaynaklar,
      _renkler,
      BlendMode.modulate,
      null,
      _paint,
    );
  }

  // Tüller tek çağrıyla basılır: her biri ayrı degrade iken Kandilci'nin
  // yanında (ışık çoğalınca) kareyi uzatıyordu. Dokuda aynı lekenin farklı
  // basıklıkta satırları var; renk ve saydamlık çarpılarak verilir.
  static const _yari = 127.0;
  static const _enBasik = 0.16, _adim = 0.012, _satir = 11;
  static ui.Image? _doku;
  static bool _hazirlaniyor = false;
  static final _yerler = <RSTransform>[];
  static final _kaynaklar = <Rect>[];
  static final _renkler = <Color>[];

  static Rect _satirYeri(int i) {
    var y = 1.0;
    for (var k = 0; k < i; k++) {
      y += (2 * _yari * (_enBasik + k * _adim)).ceilToDouble() + 2;
    }
    return Rect.fromLTWH(1, y, 2 * _yari, 2 * _yari * (_enBasik + i * _adim));
  }

  static final _satirlar = [for (var i = 0; i < _satir; i++) _satirYeri(i)];

  static ui.Image? _dokuAl() {
    if (_doku != null || _hazirlaniyor) return _doku;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    for (final r in _satirlar) {
      c.save();
      c.translate(r.center.dx, r.center.dy);
      c.scale(1, r.height / r.width);
      c.drawCircle(
        Offset.zero,
        _yari,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, _yari, const [
            Color(0xFFFFFFFF),
            Color(0x00FFFFFF),
          ]),
      );
      c.restore();
    }
    final p = rec.endRecording();
    final en = (2 * _yari + 2).ceil(), boy = _satirlar.last.bottom.ceil() + 1;
    if (ResimDeposu.anlik) {
      _doku = p.toImageSync(en, boy);
      p.dispose();
    } else {
      _hazirlaniyor = true;
      p.toImage(en, boy).then((im) => _doku = im).whenComplete(() {
        _hazirlaniyor = false;
        p.dispose();
      });
    }
    return _doku;
  }

  static void _blob(Offset at, double rx, double squash, Color tint, double a) {
    final i = ((squash - _enBasik) / _adim).round().clamp(0, _satir - 1);
    final r = _satirlar[i];
    final s = rx / _yari;
    _yerler.add(
      RSTransform(s, 0, at.dx - r.width / 2 * s, at.dy - r.height / 2 * s),
    );
    _kaynaklar.add(r);
    _renkler.add(tint.withValues(alpha: a));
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
