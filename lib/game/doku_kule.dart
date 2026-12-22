// Kule (II), gerçek Galata Kulesi'nin içine bakılarak: kaba moloz taştan
// kalın duvar, duvarın içine derin oyulmuş kemerli ve yuvarlak pencereler,
// kemerlerin çevresinde tuğla, katları ayıran ahşap kirişler. Işık
// pencerelerden girer, taşın üstüne düşer; aralarda duvar kandilleri yanar.
// Kule kat kat değişir: dipte parmaklıklı zindan, ortada pencereli gövde,
// tepede şehre açılan geniş kemerler, çan ve kargalar.
//
// Duvar parçaları (kat × çeşit) birer kez resme çevrilir; her karede yalnız
// kopyalanır. Arazi zaten dilim dilim önbellekte.
import 'dart:math' as math;
import 'dart:ui';

import 'level.dart';

/// Duvarın ışık almayan yerlerinin karanlığı (0 – 1).
const double kuleGolge = 0.8;

/// Koyu demir ve ahşap.
const _wallInk = Color(0xFF160E0A);

/// Pencere kenarının ılık ışığı.
const _rim = Color(0xB0FFC890);

Color _lerp(int a, int b, double t) =>
    Color.lerp(Color(a), Color(b), t.clamp(0.0, 1.0))!;

/// [i]. öğe için 0..1 arası kararlı rastgele sayı.
double _hash(int i, [int salt = 0]) {
  var x = (i * 374761393 + salt * 668265263) & 0x7fffffff;
  x = ((x ^ (x >> 13)) * 1274126177) & 0x7fffffff;
  return (x & 0xffff) / 0xffff;
}

/// Kulenin katı: dipte zindan, ortada kule gövdesi, tepede çan katı.
enum _Floor { dungeon, body, belfry }

Path _arch(Rect r) => Path()
  ..moveTo(r.left, r.bottom)
  ..lineTo(r.left, r.top + r.width / 2)
  ..arcToPoint(
    Offset(r.right, r.top + r.width / 2),
    radius: Radius.circular(r.width / 2),
  )
  ..lineTo(r.right, r.bottom)
  ..close();

/// Duvarın bir parçası: mürekkep, oyulmuş delikler saydam (ardındaki ışık ve
/// şehir ayrıca çizilir), üstünde oyma çizgiler ve kenar ışığı.
class _WallTile {
  _WallTile(this.floor, this.variant, this.w, this.h);

  final _Floor floor;
  final int variant;
  final double w;
  final double h;
  Image? _image;
  Picture? _picture;

  /// Işığın sızdığı açıklıklar (pencereler) ve pencerelerin alt kenarı
  /// (şehir silüeti oraya oturur).
  final holes = <Rect>[];

  void draw(Canvas c, Offset at) {
    final img = _image;
    if (img != null) {
      c.drawImage(img, at, Paint()..filterQuality = FilterQuality.low);
      return;
    }
    c.save();
    c.translate(at.dx, at.dy);
    c.drawPicture(_picture!);
    c.restore();
  }

  void prepare() {
    _picture = _record();
    try {
      _image = _picture!.toImageSync(w.ceil(), h.ceil());
    } catch (_) {
      // Resme çevrilemiyorsa (bazı test ortamları) kayıt oynatılır.
    }
  }

  void dispose() {
    _image?.dispose();
    _picture?.dispose();
  }

  /// Duvar kandilinin alevi (parçanın içinde); yoksa null.
  Offset? lamp;

  Picture _record() {
    final rec = PictureRecorder();
    final c = Canvas(rec);
    final bounds = Rect.fromLTWH(0, 0, w, h);
    final r = math.Random(floor.index * 97 + variant * 13 + 5);
    final round = floor == _Floor.body && variant >= 2;
    switch (floor) {
      case _Floor.dungeon:
        // Yüksekte küçük, parmaklıklı mazgallar; biri bazen örülü.
        for (var i = 0; i < 2; i++) {
          if (variant == 2 && i == 1) continue;
          holes.add(
            Rect.fromLTWH(w * (0.2 + 0.5 * i), h * 0.24, w * 0.11, h * 0.2),
          );
        }
        lamp = Offset(w * 0.505, h * 0.42);
      case _Floor.body:
        switch (variant) {
          case 0:
            holes.add(Rect.fromLTWH(w * 0.39, h * 0.22, w * 0.2, h * 0.42));
            lamp = Offset(w * 0.86, h * 0.44);
          case 1:
            for (var i = 0; i < 2; i++) {
              holes.add(
                Rect.fromLTWH(
                  w * (0.24 + 0.36 * i),
                  h * 0.26,
                  w * 0.15,
                  h * 0.34,
                ),
              );
            }
            lamp = Offset(w * 0.495, h * 0.46);
          default:
            holes.add(
              Rect.fromCircle(
                center: Offset(w * 0.5, h * 0.4),
                radius: h * 0.13,
              ),
            );
            lamp = Offset(w * 0.12, h * 0.46);
        }
      case _Floor.belfry:
        for (var i = 0; i < 2; i++) {
          holes.add(
            Rect.fromLTWH(w * (0.1 + 0.5 * i), h * 0.14, w * 0.3, h * 0.62),
          );
        }
    }
    final cut = Path();
    for (final win in holes) {
      if (round) {
        cut.addOval(win);
      } else {
        cut.addPath(_arch(win), Offset.zero);
      }
    }
    c.save();
    c.clipPath(
      Path.combine(PathOperation.difference, Path()..addRect(bounds), cut),
    );
    // Moloz taş örgü: sıraları eğri büğrü, her taşı başka tonda.
    final (koyu, acik) = switch (floor) {
      _Floor.dungeon => (const Color(0xFF2E2A28), const Color(0xFF544A42)),
      _Floor.body => (const Color(0xFF46372C), const Color(0xFF7A6450)),
      _Floor.belfry => (const Color(0xFF5E4838), const Color(0xFF98785C)),
    };
    c.drawRect(bounds, Paint()..color = Color.lerp(koyu, _wallInk, 0.45)!);
    const rows = 15;
    final rh = h / rows;
    for (var row = 0; row < rows; row++) {
      var x = -r.nextDouble() * rh * 2;
      while (x < w) {
        final sw = rh * (0.9 + r.nextDouble() * 1.7);
        final k = r.nextDouble();
        final tone = Color.lerp(koyu, acik, k)!;
        // Parçalar yan yana gelince derz kesilmesin: uçtaki taş kırpılır.
        final q = Rect.fromLTRB(
          x + 1.2,
          row * rh + 1.2 + r.nextDouble() * 1.4,
          math.min(x + sw, w) - 1.2,
          (row + 1) * rh - 1.2 - r.nextDouble() * 1.4,
        );
        if (q.width > 3) {
          final rr = RRect.fromRectAndCorners(
            q,
            topLeft: Radius.circular(2 + r.nextDouble() * 5),
            topRight: Radius.circular(2 + r.nextDouble() * 5),
            bottomLeft: Radius.circular(2 + r.nextDouble() * 5),
            bottomRight: Radius.circular(2 + r.nextDouble() * 5),
          );
          c.drawRRect(
            rr,
            Paint()
              ..shader = Gradient.linear(q.topLeft, q.bottomLeft, [
                Color.lerp(tone, const Color(0xFFE8C8A0), 0.12)!,
                Color.lerp(tone, _wallInk, 0.28)!,
              ]),
          );
          if (k > 0.7) {
            // Yüzdeki çentik.
            c.drawOval(
              Rect.fromCenter(
                center: q.center.translate(q.width * 0.12, 1),
                width: q.width * 0.34,
                height: q.height * 0.24,
              ),
              Paint()..color = _wallInk.withValues(alpha: 0.16),
            );
          }
        }
        x += sw;
      }
    }
    // Pencereden giren ışık çevresindeki taşa vurur.
    for (final win in holes) {
      final m = win.center.translate(0, win.height * 0.2);
      final rad = win.longestSide * (floor == _Floor.dungeon ? 1.1 : 1.25);
      c.drawCircle(
        m,
        rad,
        Paint()
          ..shader = Gradient.radial(
            m,
            rad,
            [
              const Color(0xFFFFB470).withValues(alpha: 0.26),
              const Color(0xFFE88850).withValues(alpha: 0.09),
              const Color(0x00C06030),
            ],
            const [0.2, 0.55, 1],
          ),
      );
    }
    c.restore();
    for (final win in holes) {
      _window(c, win, cut, round: round, bars: floor == _Floor.dungeon);
    }
    // Katı ayıran ahşap kiriş ve duvardan çıkan destekleri.
    if (floor != _Floor.dungeon) {
      final bh = h * 0.036;
      for (var k = 0; k < 4; k++) {
        final x = w * (0.125 + 0.25 * k);
        c.drawPath(
          Path()
            ..moveTo(x - w * 0.014, bh)
            ..lineTo(x + w * 0.014, bh)
            ..lineTo(x + w * 0.014, bh * 1.9)
            ..quadraticBezierTo(x, bh * 2.6, x - w * 0.014, bh * 2.8)
            ..close(),
          Paint()..color = const Color(0xFF2E1C12),
        );
      }
      final beam = Rect.fromLTWH(0, 0, w, bh);
      c.drawRect(
        beam,
        Paint()
          ..shader = Gradient.linear(
            beam.topLeft,
            beam.bottomLeft,
            const [Color(0xFF7A5234), Color(0xFF4A2E1C), Color(0xFF24150D)],
            const [0, 0.35, 1],
          ),
      );
      final grain = Paint()
        ..color = const Color(0x661A0E08)
        ..strokeWidth = 1;
      for (var k = 1; k < 4; k++) {
        c.drawLine(
          Offset(0, bh * k / 4),
          Offset(w, bh * k / 4 + (k.isEven ? 1 : -1)),
          grain,
        );
      }
      // Kirişin duvara düşen gölgesi.
      c.drawRect(
        Rect.fromLTWH(0, bh, w, h * 0.05),
        Paint()
          ..shader = Gradient.linear(Offset(0, bh), Offset(0, bh + h * 0.05), [
            const Color(0x8C0A0604),
            const Color(0x000A0604),
          ]),
      );
    }
    // Karanlık: taş yalnız pencerenin ve kandilin ışığı vurduğu yerde
    // görünür, gerisi gölgede kalır.
    c.save();
    c.clipPath(
      Path.combine(PathOperation.difference, Path()..addRect(bounds), cut),
    );
    c.saveLayer(bounds, Paint());
    c.drawRect(
      bounds,
      Paint()..color = const Color(0xFF0B0605).withValues(alpha: kuleGolge),
    );
    void isik(Offset m, double r, double k) => c.drawCircle(
      m,
      r,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = Gradient.radial(
          m,
          r,
          [
            Color.fromRGBO(0, 0, 0, k),
            Color.fromRGBO(0, 0, 0, k * 0.45),
            const Color(0x00000000),
          ],
          const [0, 0.5, 1],
        ),
    );
    for (final win in holes) {
      isik(
        win.center.translate(0, win.height * 0.12),
        win.longestSide * (floor == _Floor.belfry ? 0.75 : 0.95),
        0.62,
      );
    }
    if (lamp case final l?) isik(l, h * 0.30, 0.72);
    c.restore();
    c.restore();
    // Kandil tası: demir kol ve çanak.
    final l = lamp;
    if (l != null) {
      final iron = Paint()
        ..color = _wallInk
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.6;
      c.drawPath(
        Path()
          ..moveTo(l.dx, l.dy + 26)
          ..quadraticBezierTo(l.dx - 9, l.dy + 18, l.dx, l.dy + 9),
        iron,
      );
      c.drawPath(
        Path()
          ..moveTo(l.dx - 9, l.dy + 3)
          ..quadraticBezierTo(l.dx, l.dy + 15, l.dx + 9, l.dy + 3)
          ..close(),
        Paint()..color = _wallInk,
      );
      c.drawLine(
        Offset(l.dx - 9, l.dy + 3),
        Offset(l.dx + 9, l.dy + 3),
        Paint()
          ..color = const Color(0xFFE0A060)
          ..strokeWidth = 1.4,
      );
    }
    return rec.endRecording();
  }

  /// Kalın duvara oyulmuş pencere: yanakları ışık alan derin niş, çevresinde
  /// tuğla kemer, dibinde taş eşik.
  void _window(
    Canvas c,
    Rect win,
    Path cut, {
    required bool round,
    required bool bars,
  }) {
    final d = win.width * (bars ? 0.2 : 0.24);
    final outer = win.inflate(d);
    final outerPath = round
        ? (Path()..addOval(outer))
        : _arch(Rect.fromLTRB(outer.left, outer.top, outer.right, win.bottom));
    c.save();
    c.clipPath(Path.combine(PathOperation.difference, outerPath, cut));
    c.drawRect(
      outer,
      Paint()
        ..shader = Gradient.linear(
          outer.centerLeft,
          outer.centerRight,
          const [
            Color(0xFF5A3A26),
            Color(0xFFB88050),
            Color(0xFF96623E),
            Color(0xFF3A2418),
          ],
          const [0, 0.22, 0.78, 1],
        ),
    );
    // Yanağın taş derzleri.
    final joint = Paint()
      ..color = const Color(0x59301A0E)
      ..strokeWidth = 1.2;
    for (var y = win.top + win.width * 0.5; y < win.bottom; y += 14) {
      c.drawLine(Offset(outer.left, y - 3), Offset(win.left, y), joint);
      c.drawLine(Offset(win.right, y), Offset(outer.right, y - 3), joint);
    }
    c.restore();
    // Tuğla kemer.
    final m = round
        ? win.center
        : Offset(win.center.dx, outer.top + outer.width / 2);
    final r0 = outer.width / 2, r1 = r0 + math.max(7.0, win.width * 0.13);
    final n = round ? 34 : 17;
    final span = round ? math.pi * 2 : math.pi;
    for (var k = 0; k < n; k++) {
      final a0 = math.pi + span * (k + 0.07) / n;
      final a1 = math.pi + span * (k + 0.93) / n;
      Offset at(double a, double q) => m + Offset(math.cos(a), math.sin(a)) * q;
      c.drawPath(
        Path()
          ..addPolygon([at(a0, r0), at(a1, r0), at(a1, r1), at(a0, r1)], true),
        Paint()
          ..color = Color.lerp(
            const Color(0xFF6A3622),
            const Color(0xFF944E32),
            _hash(k + variant * 40, 3),
          )!,
      );
    }
    final edge = Paint()
      ..color = _rim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    if (round) {
      c.drawOval(win, edge);
    } else {
      c.drawPath(_arch(win), edge);
      // Taş eşik.
      final sill = Rect.fromLTRB(
        outer.left - 5,
        win.bottom,
        outer.right + 5,
        win.bottom + 8,
      );
      c.drawRect(
        sill,
        Paint()
          ..shader = Gradient.linear(sill.topLeft, sill.bottomLeft, const [
            Color(0xFFB07A50),
            Color(0xFF4A3020),
          ]),
      );
    }
    final ink = Paint()
      ..color = _wallInk
      ..strokeWidth = bars ? 3 : 2.2;
    if (bars) {
      for (var k = 1; k < 4; k++) {
        final x = win.left + win.width * k / 4;
        c.drawLine(Offset(x, win.top), Offset(x, win.bottom), ink);
      }
      c.drawLine(
        Offset(win.left, win.top + win.height * 0.55),
        Offset(win.right, win.top + win.height * 0.55),
        ink,
      );
    }
  }
}

final _tiles = <(int, int), _WallTile>{};
double _tileH = 0;

_WallTile _tile(_Floor floor, int variant, double w, double h) {
  if (_tileH != h) {
    for (final t in _tiles.values) {
      t.dispose();
    }
    _tiles.clear();
    _tileH = h;
  }
  return _tiles[(floor.index, variant)] ??= _WallTile(floor, variant, w, h)
    ..prepare();
}

/// Pencereden görünen şehir: kubbeler, minareler, damlar (tek dizi).
Path _skyline(double width, double h, int seed) {
  final p = Path()..moveTo(0, h);
  var x = 0.0;
  var i = seed * 11;
  while (x < width) {
    final kind = _hash(i, 1);
    final base = h * (0.55 + 0.25 * _hash(i, 2));
    if (kind < 0.3) {
      final r = h * (0.18 + 0.1 * _hash(i, 3));
      p
        ..lineTo(x, base)
        ..lineTo(x + r * 0.2, base)
        ..arcToPoint(Offset(x + r * 2.2, base), radius: Radius.circular(r))
        ..lineTo(x + r * 2.4, base);
      final mx = x + r * 2.6, mw = h * 0.035;
      final top = base - h * (0.5 + 0.2 * _hash(i, 4));
      p
        ..lineTo(mx, base)
        ..lineTo(mx, top + mw * 2)
        ..lineTo(mx + mw / 2, top)
        ..lineTo(mx + mw, top + mw * 2)
        ..lineTo(mx + mw, base);
      x = mx + mw + h * 0.05;
    } else if (kind < 0.55) {
      final mw = h * 0.035;
      final top = base - h * (0.45 + 0.2 * _hash(i, 5));
      p
        ..lineTo(x, base)
        ..lineTo(x, top + mw * 2)
        ..lineTo(x + mw / 2, top)
        ..lineTo(x + mw, top + mw * 2)
        ..lineTo(x + mw, base);
      x += mw + h * 0.06;
    } else {
      final w = h * (0.14 + 0.12 * _hash(i, 6));
      p
        ..lineTo(x, base)
        ..lineTo(x + w / 2, base - h * 0.08)
        ..lineTo(x + w, base);
      x += w;
    }
    i++;
  }
  return p
    ..lineTo(width, h)
    ..close();
}

final _skylines = <int, Path>{};

/// Kule'nin arka planı (ekran uzayında). [height]: kamera bölümde ne kadar
/// yukarıda (0 dip, 1 tepe); [levelH]: bölümün boyu (dünya birimi).
void paintKuleBackdrop(
  Canvas canvas,
  double w,
  double h,
  Offset cam,
  double height,
  double t,
  double levelH,
) {
  final rect = Rect.fromLTWH(0, 0, w, h);
  // Pencerelerin ardındaki akşam göğü: dipte mor, tepede altın.
  canvas.drawRect(
    rect,
    Paint()
      ..shader = Gradient.linear(rect.topCenter, rect.bottomCenter, [
        _lerp(0xFF4A2A24, 0xFFD07A45, height),
        _lerp(0xFF7A3E28, 0xFFB05A34, height),
      ]),
  );
  const par = 0.3;
  final tw = (h * 0.72).roundToDouble(), th = (h * 0.6).roundToDouble();
  final ox = cam.dx * par, oy = cam.dy * par;
  final c0 = (ox / tw).floor(), r0 = (oy / th).floor();
  final lights = <(_WallTile, Offset, int)>[];
  for (var row = r0; row * th - oy < h; row++) {
    final top = row * th - oy;
    // Bu sıranın kulede nerede olduğu: 0 tepe, 1 dip.
    final f = ((row + 0.5) * th / (levelH * par)).clamp(0.0, 1.0);
    final floor = f > 0.82
        ? _Floor.dungeon
        : (f < 0.16 ? _Floor.belfry : _Floor.body);
    // Oyukların ardı: dipte mahzenlerin közü, yukarıda şehir.
    if (floor == _Floor.dungeon) {
      final flick = 0.75 + 0.25 * math.sin(t * 7 + row) * math.sin(t * 3.1);
      canvas.drawRect(
        Rect.fromLTWH(0, top, w, th),
        Paint()
          ..shader = Gradient.linear(
            Offset(0, top + th * 0.15),
            Offset(0, top + th * 0.5),
            [
              Color.fromRGBO(255, 120, 50, 0.55 * flick),
              const Color(0x00FF7832),
            ],
          ),
      );
    } else {
      final sh = th * (floor == _Floor.belfry ? 0.3 : 0.24);
      final base = top + th * (floor == _Floor.belfry ? 0.76 : 0.62);
      final path = _skylines[row % 4] ??= _skyline(900, sh, row % 4);
      final sky = Paint()..color = _lerp(0xFF3A2434, 0xFF5A2E24, height);
      final sx = -(cam.dx * 0.1 + row * 260) % 900;
      for (var x = sx - 900; x < w; x += 900) {
        canvas.save();
        canvas.translate(x, base - sh);
        canvas.drawPath(path, sky);
        canvas.restore();
      }
      if (floor == _Floor.belfry) {
        // Kargalar: kulenin tepesinde dolanır.
        final crow = Paint()
          ..color = const Color(0xFF120A08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8;
        for (var k = 0; k < 4; k++) {
          final cx = (k * 260 + t * (16 + k * 4) - cam.dx * 0.12) % (w + 80);
          final cy = top + th * (0.22 + 0.07 * k) + math.sin(t * 1.3 + k) * 6;
          final f2 = math.sin(t * 6 + k) * 3;
          canvas.drawPath(
            Path()
              ..moveTo(cx - 7, cy - f2)
              ..quadraticBezierTo(cx - 3, cy - 4, cx, cy)
              ..quadraticBezierTo(cx + 3, cy - 4, cx + 7, cy - f2),
            crow,
          );
        }
      }
    }
    for (var col = c0; col * tw - ox < w; col++) {
      final v = (_hash(row * 31 + col, 7) * 3).floor();
      final tile = _tile(floor, v, tw, th);
      final at = Offset(col * tw - ox, top);
      tile.draw(canvas, at);
      lights.add((tile, at, row * 7 + col));
    }
    // Çan katında, bir kemerde asılı çan.
    if (floor == _Floor.belfry && row.isEven) {
      final bx = (c0 + 1) * tw - ox + tw * 0.26;
      final by = top + th * 0.2;
      final swing = math.sin(t * 0.9 + row) * 0.06;
      canvas.save();
      canvas.translate(bx, by);
      canvas.rotate(swing);
      final bell = Path()
        ..moveTo(-3, 0)
        ..lineTo(3, 0)
        ..quadraticBezierTo(5, 18, 20, 38)
        ..lineTo(-20, 38)
        ..quadraticBezierTo(-5, 18, -3, 0)
        ..close();
      canvas.drawLine(
        Offset(0, -th * 0.1),
        Offset.zero,
        Paint()
          ..color = _wallInk
          ..strokeWidth = 2,
      );
      canvas.drawPath(bell, Paint()..color = _wallInk);
      canvas.drawLine(
        const Offset(-19, 37),
        const Offset(19, 37),
        Paint()
          ..color = _rim
          ..strokeWidth = 1.4,
      );
      canvas.restore();
    }
  }
  // Loşluk: duvar gölgede kalır, ışığı kandiller ve pencereler verir.
  // Yuvarlak kulenin içi: duvar iki yana doğru uzaklaşıp loşlaşır.
  canvas.drawRect(
    rect,
    Paint()
      ..shader = Gradient.linear(
        rect.centerLeft,
        rect.centerRight,
        const [
          Color(0xC80C0605),
          Color(0x600C0605),
          Color(0x2C0C0605),
          Color(0x2C0C0605),
          Color(0x600C0605),
          Color(0xC80C0605),
        ],
        const [0.06, 0.24, 0.42, 0.58, 0.76, 0.94],
      ),
  );
  for (final (tile, at, id) in lights) {
    _shine(canvas, tile, at, t, id);
  }
  // Tavandan iplerle asılı, Hezarfen'in yarım kalmış kanat denemeleri
  // (çıta iskelet, yırtık bez; kimi tek kanat, kimi boyunduruklu çift) ve
  // arada bir kapısı açık boş kuş kafesi (parallaks 0.45). Işık almazlar:
  // yalnız ince bir kenar ışığı, fenerler seçik kalsın.
  const near = 0.45;
  final rope = Paint()
    ..color = const Color(0xFF2A1A12)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4;
  const spacing = 380.0;
  final first = (cam.dx * near / spacing).floor() - 1;
  for (var i = first; i * spacing - cam.dx * near < w + spacing; i++) {
    final x = i * spacing - cam.dx * near + _hash(i, 11) * 160;
    final len = h * (0.16 + 0.24 * _hash(i, 12));
    final sway = math.sin(t * 0.6 + i) * 0.035;
    final s = 0.85 + 0.35 * _hash(i, 14);
    final kind = _hash(i, 13);
    canvas.save();
    canvas.translate(x, 0);
    canvas.rotate(sway);
    canvas.drawLine(Offset.zero, Offset(0, len), rope);
    canvas.translate(0, len);
    if (kind < 0.22) {
      _cage(canvas, s, i);
    } else if (kind < 0.6) {
      // Çift kanat: iki ip bir boyunduruğa iner.
      canvas.drawLine(Offset.zero, Offset(-12 * s, 9 * s), rope);
      canvas.drawLine(Offset.zero, Offset(12 * s, 9 * s), rope);
      canvas.translate(0, 9 * s);
      _wing(canvas, Offset(-12 * s, 0), -1, s, i * 2);
      _wing(canvas, Offset(12 * s, 0), 1, s, i * 2 + 1);
      canvas.drawLine(
        Offset(-14 * s, 0),
        Offset(14 * s, 0),
        Paint()
          ..color = const Color(0xFF241A16)
          ..strokeWidth = 3.2 * s
          ..strokeCap = StrokeCap.round,
      );
    } else {
      // Tek kanat: omuzdan asılı, ucu aşağı sarkık.
      canvas.rotate(_hash(i, 15) < 0.5 ? 0.35 : -0.35);
      _wing(canvas, Offset.zero, _hash(i, 16) < 0.5 ? -1 : 1, s, i * 2);
    }
    canvas.restore();
  }
}

/// Duvar kandilinin titreyen ışığı ve pencereden odaya inen gün ışığı.
void _shine(Canvas canvas, _WallTile tile, Offset at, double t, int id) {
  if (tile.floor != _Floor.dungeon) {
    for (final win in tile.holes) {
      final q = win.shift(at);
      final reach = tile.h * 0.62;
      canvas.drawPath(
        Path()
          ..moveTo(q.left, q.top + q.width * 0.3)
          ..lineTo(q.right, q.top + q.width * 0.3)
          ..lineTo(q.right + reach * 0.62, q.bottom + reach * 0.5)
          ..lineTo(q.left + reach * 0.4, q.bottom + reach * 0.5)
          ..close(),
        Paint()
          ..shader = Gradient.linear(
            q.center,
            q.center + Offset(reach * 0.45, reach * 0.8),
            const [Color(0x24FFC890), Color(0x00FFC890)],
          ),
      );
    }
  }
  final l = tile.lamp;
  if (l == null) return;
  final p = l + at;
  final f =
      0.88 +
      0.09 * math.sin(t * 8.1 + id * 1.7) +
      0.05 * math.sin(t * 13.3 + id);
  final r = tile.h * 0.34;
  canvas.drawCircle(
    p,
    r,
    Paint()
      ..shader = Gradient.radial(
        p,
        r,
        [
          Color.fromRGBO(255, 190, 104, 0.58 * f),
          Color.fromRGBO(236, 134, 62, 0.22 * f),
          const Color(0x00D07030),
        ],
        const [0, 0.36, 1],
      ),
  );
  canvas.drawPath(
    Path()
      ..moveTo(p.dx - 3.4, p.dy + 2)
      ..quadraticBezierTo(p.dx - 4.6, p.dy - 6, p.dx, p.dy - 15 * f)
      ..quadraticBezierTo(p.dx + 4.6, p.dy - 6, p.dx + 3.4, p.dy + 2)
      ..close(),
    Paint()..color = const Color(0xFFFFE6A8),
  );
}

/// Hezarfen'in kanat denemesi: kavisli ön çıta, ondan aşağı yelpazelenen
/// kaburgalar, aralarında gerili bez (kimi gözü yırtık, kimi yarım),
/// uçta birkaç tüy. [dir] kanadın açıldığı yön; omuz [at].
void _wing(Canvas canvas, Offset at, int dir, double s, int id) {
  final l = 62 * s;
  Offset spar(double u) =>
      at + Offset(dir * l * u, -7 * s * math.sin(math.pi * u) + 16 * s * u * u);
  const ribs = 6;
  final tops = [for (var k = 0; k < ribs; k++) spar(k / (ribs - 1))];
  final ends = [
    for (var k = 0; k < ribs; k++)
      tops[k] +
          Offset(dir * 9 * s * k / (ribs - 1), (44 - 28 * k / (ribs - 1)) * s),
  ];
  final cloth = Paint()..color = const Color(0xD81E1412);
  for (var k = 0; k < ribs - 1; k++) {
    final r = _hash(id * 17 + k, 31);
    if (r < 0.22) continue; // bu göz yırtılmış, bez yok
    // Bezin alt kenarı yırtık: kaburgaların ortasında içe kıvrılan diş.
    final tear = r < 0.45 ? 0.45 + 0.3 * _hash(id * 17 + k, 32) : 1.0;
    final a = Offset.lerp(tops[k], ends[k], tear)!;
    final b = Offset.lerp(tops[k + 1], ends[k + 1], tear)!;
    final mid =
        Offset.lerp(a, b, 0.5)! + Offset(0, -6 * s * _hash(id * 17 + k, 33));
    canvas.drawPath(
      Path()
        ..moveTo(tops[k].dx, tops[k].dy)
        ..lineTo(tops[k + 1].dx, tops[k + 1].dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(mid.dx, mid.dy)
        ..lineTo(a.dx, a.dy)
        ..close(),
      cloth,
    );
  }
  final wood = Paint()
    ..color = const Color(0xFF241A16)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.3 * s;
  for (var k = 0; k < ribs; k++) {
    // Kırık kaburga: yarıda biter.
    final broken = _hash(id * 17 + k, 34) < 0.15;
    canvas.drawLine(
      tops[k],
      broken ? Offset.lerp(tops[k], ends[k], 0.5)! : ends[k],
      wood,
    );
  }
  // Uçta tüyler: sivri yapraklar.
  final feather = Paint()..color = const Color(0xFF1E1412);
  for (var f = 0; f < 3; f++) {
    final base = Offset.lerp(tops[ribs - 1], ends[ribs - 1], 0.3 + f * 0.3)!;
    final tip = base + Offset(dir * (14 - f * 2) * s, (4 + f * 5) * s);
    final n = Offset(-(tip - base).dy, (tip - base).dx) * 0.18;
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          (base + tip).dx / 2 + n.dx,
          (base + tip).dy / 2 + n.dy,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          (base + tip).dx / 2 - n.dx,
          (base + tip).dy / 2 - n.dy,
          base.dx,
          base.dy,
        ),
      feather,
    );
  }
  // Ön çıta: kalın, üstünde ince kenar ışığı.
  final sp = Path()..moveTo(tops[0].dx, tops[0].dy);
  for (var a = 1; a <= 12; a++) {
    final p = spar(a / 12);
    sp.lineTo(p.dx, p.dy);
  }
  canvas.drawPath(sp, wood..strokeWidth = 2.6 * s);
  canvas.drawPath(
    sp.shift(Offset(0, -1.2 * s)),
    Paint()
      ..color = const Color(0x557A6A60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9,
  );
}

/// Boş kuş kafesi: kubbe parmaklıklar, taban halkası, içinde tünek; kapısı
/// açık, menteşesinden sarkar (kuş uçmuş).
void _cage(Canvas canvas, double s, int id) {
  final wdt = 36 * s;
  final hgt = 44 * s;
  final top = 7 * s;
  final bot = top + hgt;
  final iron = Paint()
    ..color = const Color(0xFF241C1C)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.3 * s;
  final lit = Paint()
    ..color = const Color(0x557A6A60)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9;
  canvas.drawCircle(Offset(0, top / 2), 3.2 * s, iron);
  for (var k = -3; k <= 3; k++) {
    final bx = wdt / 2 * k / 3;
    final bar = Path()
      ..moveTo(0, top)
      ..quadraticBezierTo(bx * 1.25, top + hgt * 0.18, bx, top + hgt * 0.45)
      ..lineTo(bx, bot);
    canvas.drawPath(bar, iron);
    if (k.abs() == 3) canvas.drawPath(bar, lit);
  }
  // Ara halka ve taban.
  canvas.drawLine(
    Offset(-wdt / 2, top + hgt * 0.45),
    Offset(wdt / 2, top + hgt * 0.45),
    iron,
  );
  canvas.drawRRect(
    RRect.fromLTRBR(
      -wdt / 2 - 2 * s,
      bot - 2 * s,
      wdt / 2 + 2 * s,
      bot + 3 * s,
      Radius.circular(1.5 * s),
    ),
    Paint()..color = const Color(0xFF241C1C),
  );
  // Tünek.
  canvas.drawLine(
    Offset(-wdt * 0.32, top + hgt * 0.7),
    Offset(wdt * 0.32, top + hgt * 0.7),
    iron,
  );
  // Açık kapı: menteşesi sağ alt köşede, dışarı sarkar.
  final side = _hash(id, 41) < 0.5 ? 1.0 : -1.0;
  canvas.save();
  canvas.translate(side * wdt / 2, bot - 2 * s);
  canvas.rotate(side * (1.9 + 0.2 * _hash(id, 42)));
  final dw = 12 * s;
  final dh = 16 * s;
  canvas.drawRect(Rect.fromLTWH(0, -dh, side * dw, dh), iron);
  for (var k = 1; k < 3; k++) {
    canvas.drawLine(
      Offset(side * dw * k / 3, -dh),
      Offset(side * dw * k / 3, 0),
      iron,
    );
  }
  canvas.restore();
}

/// Kule'nin bir arazi hücresi; çizdiyse true.
bool paintKuleTile(
  Canvas canvas,
  Level lv,
  int c,
  int r,
  double x,
  double y,
  math.Random rnd,
) {
  switch (lv.cell(c, r)) {
    case '#':
      _stone(canvas, lv, c, r, x, y, rnd);
      return true;
    case '=':
      _beam(canvas, lv, c, r, x, y, rnd);
      return true;
    case '|':
      _chain(canvas, x, y, r);
      return true;
  }
  return false;
}

/// Taş: kaba kesme bloklar. Yüzeye yakın olanlar ışık alır, içe doğru
/// kararır; basılan üst kenarı ılık ve parlaktır.
void _stone(
  Canvas canvas,
  Level lv,
  int c,
  int r,
  double x,
  double y,
  math.Random rnd,
) {
  const t = kTile;
  // En yakın boşluğa uzaklık (kare): içeri girdikçe kararır.
  var deep = 4;
  for (var d = 1; d < 4 && deep == 4; d++) {
    for (final (dc, dr) in [(d, 0), (-d, 0), (0, d), (0, -d)]) {
      final cc = c + dc, rr = r + dr;
      if (cc < 0 || cc >= lv.width || rr < 0 || rr >= lv.height) continue;
      if (!lv.solid(cc, rr)) deep = d;
    }
  }
  final k = 1 - (deep - 1) / 3.4;
  canvas.drawRect(
    Rect.fromLTWH(x - 0.5, y - 0.5, t + 1, t + 1),
    Paint()..color = const Color(0xFF0E0907),
  );
  // İki sıra taş; komşu karelerle aynı derzde buluşur.
  for (var row = 0; row < 2; row++) {
    final yy = y + row * t / 2;
    final shift = ((r * 2 + row).isOdd) ? t / 2 : 0.0;
    for (var s = -1; s < 2; s++) {
      final id = (c * 2 + s) * 131 + (r * 2 + row) * 977;
      final q = Rect.fromLTWH(x + s * t + shift, yy, t, t / 2).deflate(0.9);
      final vis = q.intersect(Rect.fromLTWH(x, y, t, t));
      if (vis.width <= 0 || vis.height <= 0) continue;
      final n = shift == 0 ? (c + s) * 977 + (r * 2 + row) * 131 : id ~/ 1;
      final tone = _hash(shift == 0 ? n : (c + s) * 977 + r * 262 + 77, 5);
      final col = Color.lerp(
        const Color(0xFF16100D),
        Color.lerp(const Color(0xFF241A14), const Color(0xFF33271E), tone)!,
        k.clamp(0.0, 1.0),
      )!;
      canvas.drawRect(vis, Paint()..color = col);
      canvas.drawLine(
        vis.topLeft,
        vis.topRight,
        Paint()
          ..color = const Color(0xFFE8B888).withValues(alpha: 0.16 * k)
          ..strokeWidth = 1,
      );
    }
  }
  final top = r > 0 && !lv.solid(c, r - 1);
  if (top) {
    canvas.drawRect(
      Rect.fromLTWH(x - 0.5, y - 0.5, t + 1, 5),
      Paint()
        ..shader = Gradient.linear(Offset(0, y), Offset(0, y + 5), const [
          Color(0xFFE0A874),
          Color(0xFF7A5438),
        ]),
    );
    canvas.drawLine(
      Offset(x - 0.5, y + 0.4),
      Offset(x + t + 0.5, y + 0.4),
      Paint()
        ..color = const Color(0xFFFFD8A8)
        ..strokeWidth = 1.5,
    );
  }
  for (final side in [-1, 1]) {
    if (lv.solid(c + side, r)) continue;
    final ex = side < 0 ? x + 0.8 : x + t - 0.8;
    canvas.drawLine(
      Offset(ex, y),
      Offset(ex, y + t),
      Paint()
        ..color = const Color(0x80E8A870)
        ..strokeWidth = 1.5,
    );
  }
}

/// İnce basamak: mürekkep kiriş, üst kenarı ılık ışıklı, boyunca üçgen
/// oyma delikler; uçlarında duvara giren takoz silüeti.
void _beam(
  Canvas canvas,
  Level lv,
  int c,
  int r,
  double x,
  double y,
  math.Random rnd,
) {
  const t = kTile;
  final left = lv.cell(c - 1, r) != '=';
  final right = lv.cell(c + 1, r) != '=';
  final ink = Paint()..color = const Color(0xFF3A2416);
  final board = Rect.fromLTRB(
    x - (left ? 2 : 0.5),
    y,
    x + t + (right ? 2 : 0.5),
    y + 7,
  );
  canvas.drawRect(
    board,
    Paint()
      ..shader = Gradient.linear(board.topLeft, board.bottomLeft, const [
        Color(0xFF9A6A42),
        Color(0xFF4A2E1C),
      ]),
  );
  canvas.drawLine(
    Offset(board.left + 1, y + 0.8),
    Offset(board.right - 1, y + 0.8),
    Paint()
      ..color = const Color(0x8CE09A60)
      ..strokeWidth = 1.3,
  );
  // Tahtanın damarı ve ek yeri.
  final grain = Paint()
    ..color = const Color(0x59200F08)
    ..strokeWidth = 0.9;
  canvas.drawLine(Offset(x, y + 4), Offset(x + t, y + 4.4), grain);
  if (c.isEven) canvas.drawLine(Offset(x, y + 1), Offset(x, y + 7), grain);
  for (final (open, ex, dir) in [
    (left, board.left, 1.0),
    (right, board.right, -1.0),
  ]) {
    if (!open) continue;
    final bx = ex + dir * 4;
    canvas.drawPath(
      Path()
        ..moveTo(bx, y + 7)
        ..lineTo(bx + dir * 9, y + 7)
        ..quadraticBezierTo(bx + dir * 4, y + 12, bx + dir * 2, y + 20)
        ..lineTo(bx, y + 20)
        ..close(),
      ink,
    );
  }
}

/// Tutunulan yer: demir zincir (halkaları sırayla dik ve yan).
void _chain(Canvas canvas, double x, double y, int r) {
  final cx = x + kTile / 2;
  final iron = Paint()
    ..color = const Color(0xFF4A4446)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2;
  final lit = Paint()
    ..color = const Color(0xCCB0A49C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9;
  for (var k = 0; k < 4; k++) {
    final yy = y + 4 + k * 8.0;
    final front = (r * 4 + k).isEven;
    final o = Rect.fromCenter(
      center: Offset(cx, yy),
      width: front ? 6 : 2.2,
      height: 10.5,
    );
    canvas.drawOval(o, iron);
    if (front) canvas.drawOval(o.deflate(1.1), lit);
  }
}
