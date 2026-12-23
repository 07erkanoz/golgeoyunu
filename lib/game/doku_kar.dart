// Kar bölümlerinin renk ve doku katmanları (CARTOON açıkken): Kule ve
// Gökyolu'ndaki gibi kâğıt oyma siluet dili. Her dağ sırası ayrı bir kâğıt
// katmanı: ardındakine ince bir gölge düşürür, sol yamaçlarında ayın dar
// kenar ışığı, doruklarında dişli kenarlı oyma buzul, buzulda oyulmuş
// yarıklar. Gece ve pus olduğu gibi kalır; bulanıklık yok.
import 'dart:math' as math;
import 'dart:ui';

import 'level.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Ayın kenar ışığı (soldan vurur).
const _moonRim = Color(0xFFDCE6FF);

/// Kâğıt katmanının ardındakine düşen gölge.
final _drop = Paint()..color = const Color(0x59000000);

/// Kar bölümünün dağları, ay ve gökten sonra (ekran uzayında). [rise]:
/// kamera yükseldikçe sıralar aşağı iner. [variant] 0 Ağrı'nın iki tepesi,
/// 1 Palandöken'in iki doruğu, 2 tipi (doruk görünmez).
void paintKarBackdrop(
  Canvas canvas,
  double w,
  double h,
  Offset cam, {
  required double rise,
  required int variant,
}) {
  final storm = variant == 2;
  // Uzak sıradağlar.
  _range(
    canvas,
    w,
    offset: cam.dx * 0.03,
    base: h * 0.72 + rise * 0.4,
    height: h * 0.22,
    step: 120,
    seed: 3,
    body: const Color(0xFF2A3A55),
    cap: const Color(0xFF8E9EBA),
    capDepth: 0.42,
    rim: 0.35,
  );
  if (variant == 0) {
    // Büyük ve Küçük Ağrı, kuzeyden: solda sivri Küçük Ağrı, uzun bir bel,
    // sağda geniş ve buzlu Büyük Ağrı.
    _agriDagi(
      canvas,
      Offset(w * 0.62 - cam.dx * 0.03, h * 0.8 + rise * 0.5),
      w * 0.95,
      h * 0.52,
    );
  } else if (!storm) {
    // Palandöken: tek koni değil, uzun, yuvarlak doruklu sırt.
    _palandoken(
      canvas,
      Offset(w * 0.5 - cam.dx * 0.03, h * 0.8 + rise * 0.5),
      w * 1.5,
      h * 0.3,
    );
  }
  // Pus: dağların eteğinde yatay sis bandı (katmanları birbirinden ayırır).
  final hazeY = h * 0.62 + rise * 0.6;
  canvas.drawRect(
    Rect.fromLTWH(0, hazeY, w, h * 0.2),
    Paint()
      ..shader = Gradient.linear(
        Offset(0, hazeY),
        Offset(0, hazeY + h * 0.2),
        const [Color(0x00AAB8D0), Color(0x40AAB8D0), Color(0x00AAB8D0)],
        const [0, 0.5, 1],
      ),
  );
  // Orta sıra: yakın sırtlar, ağıl ve çoban ışıkları.
  _range(
    canvas,
    w,
    offset: cam.dx * 0.12,
    base: h * 0.82 + rise,
    height: h * 0.15,
    step: 90,
    seed: 21,
    body: const Color(0xFF18212F),
    cap: const Color(0xFF5E6E88),
    capDepth: 0.3,
    rim: 0.25,
    lights: !storm,
  );
  // Çamlık: kar tutmuş oyma çamlar.
  _pines(
    canvas,
    w,
    offset: cam.dx * 0.25,
    base: h * 0.87 + rise * 1.3,
    seed: 3,
  );
  // Yakın kar kuşağı: tırtıllı kâğıt kenar.
  _drift(
    canvas,
    w,
    h,
    offset: cam.dx * 0.4,
    base: h * 0.93 + rise * 1.6,
    seed: 22,
  );
}

/// Kırıklı tepeli dağ sırası: kâğıt katman, ardına gölge, sol yamaçta ay
/// ışığı, doruklarda dişli oyma kar.
void _range(
  Canvas c,
  double w, {
  required double offset,
  required double base,
  required double height,
  required double step,
  required int seed,
  required Color body,
  required Color cap,
  required double capDepth,
  required double rim,
  bool lights = false,
}) {
  // Tepeler ve vadiler: (vadi, tepe) çiftleri soldan sağa.
  final pts = <Offset>[];
  final peaks = <(Offset, Offset, Offset, int)>[];
  var i = (offset / step).floor() - 2;
  Offset? lastValley;
  while (true) {
    final x0 = i * step - offset;
    if (x0 > w + step * 2) break;
    final u = _hash(i, seed);
    final valley = Offset(
      x0 + (_hash(i, seed + 1) - 0.5) * step * 0.3,
      base - height * (0.05 + 0.15 * _hash(i, seed + 2)),
    );
    final peak = Offset(
      x0 + step * (0.4 + 0.2 * _hash(i, seed + 3)),
      base - height * (0.45 + 0.55 * u),
    );
    if (lastValley != null) {
      final (pv, pp) = (lastValley, pts.last);
      peaks.add((pv, pp, valley, i - 1));
    }
    // Yamaçta küçük bir kırık (kayalık görünsün).
    if (lastValley != null) {
      final m = Offset.lerp(pts.last, valley, 0.5)!;
      pts.add(m + Offset(0, -height * 0.08 * _hash(i, seed + 4)));
    }
    pts.add(valley);
    final m2 = Offset.lerp(valley, peak, 0.55)!;
    pts.add(m2 + Offset(-step * 0.04, height * 0.04 * _hash(i, seed + 5)));
    pts.add(peak);
    lastValley = valley;
    i++;
  }
  final path = Path()..moveTo(pts.first.dx, base + 400);
  for (final p in pts) {
    path.lineTo(p.dx, p.dy);
  }
  path
    ..lineTo(pts.last.dx, base + 400)
    ..close();
  c.drawPath(path.shift(const Offset(3, 4)), _drop);
  c.drawPath(path, Paint()..color = body);
  // Doruk karı: tepeden iki yamaca, alt kenarı dişli.
  final capPaint = Paint()..color = cap;
  final crack = Paint()
    ..color = body.withValues(alpha: 0.7)
    ..strokeWidth = 1
    ..style = PaintingStyle.stroke;
  for (final (vl, pk, vr, k) in peaks) {
    final d = capDepth * (0.7 + 0.5 * _hash(k, seed + 6));
    final l = Offset.lerp(pk, vl, d)!;
    final r = Offset.lerp(pk, vr, d * 0.8)!;
    final cp = Path()
      ..moveTo(pk.dx, pk.dy)
      ..lineTo(l.dx, l.dy);
    const teeth = 5;
    for (var t = 1; t < teeth; t++) {
      final p = Offset.lerp(l, r, t / teeth)!;
      final down = t.isOdd
          ? (pk.dy - l.dy).abs() * (0.25 + 0.3 * _hash(k * 7 + t, seed))
          : -(pk.dy - l.dy).abs() * 0.12;
      cp.lineTo(p.dx, p.dy + down);
    }
    cp
      ..lineTo(r.dx, r.dy)
      ..close();
    c.drawPath(cp, capPaint);
    // Oyma yarık: doruktan aşağı tek ince çizgi.
    final y0 = pk.dy + (l.dy - pk.dy) * 0.25;
    c.drawLine(
      Offset(pk.dx + 1, y0),
      Offset(pk.dx + (r.dx - pk.dx) * 0.25, y0 + (l.dy - pk.dy) * 0.45),
      crack,
    );
    // Ay soldan: sol yamacın üst yarısında dar kenar ışığı.
    c.drawLine(
      pk,
      Offset.lerp(pk, vl, 0.55)!,
      Paint()
        ..color = _moonRim.withValues(alpha: rim)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
    if (lights && _hash(k, seed + 9) < 0.18) {
      // Uzak bir ağılın penceresi: oyulmuş, ardından ılık ışık sızar.
      final at = Offset.lerp(vl, vr, 0.5)! + Offset(0, -2);
      c.drawRect(
        Rect.fromCenter(center: at, width: 2.6, height: 2.2),
        Paint()..color = const Color(0xCCFFC27A),
      );
    }
  }
}

/// Dağ kütlesi: verilen sırt çizgisi, ay soldan; doruklardan inen buzul
/// dilleri ve sırtlardan aşağı koşan kaya kaburgaları.
void _kutle(
  Canvas c,
  List<Offset> sirt,
  double dip, {
  required double karSinir,
  required int tohum,
}) {
  final body = Path()..moveTo(sirt.first.dx, dip + 200);
  final kenar = Path()..moveTo(sirt.first.dx, sirt.first.dy);
  body.lineTo(sirt.first.dx, sirt.first.dy);
  for (var i = 1; i < sirt.length; i++) {
    final m = (sirt[i - 1] + sirt[i]) / 2;
    body.quadraticBezierTo(sirt[i - 1].dx, sirt[i - 1].dy, m.dx, m.dy);
    kenar.quadraticBezierTo(sirt[i - 1].dx, sirt[i - 1].dy, m.dx, m.dy);
  }
  body
    ..lineTo(sirt.last.dx, sirt.last.dy)
    ..lineTo(sirt.last.dx, dip + 200)
    ..close();
  kenar.lineTo(sirt.last.dx, sirt.last.dy);
  c.drawPath(body.shift(const Offset(4, 5)), _drop);
  final ust = sirt.map((p) => p.dy).reduce(math.min);
  c.drawPath(
    body,
    Paint()
      ..shader = Gradient.linear(Offset(0, ust), Offset(0, dip), const [
        Color(0xFF1B2538),
        Color(0xFF121A2A),
      ]),
  );
  c.save();
  c.clipPath(body);

  final doruk = sirt.reduce((a, b) => a.dy < b.dy ? a : b);
  // Kar: sınırın üstü. Alt kenarı düzgün diş diş değil: kaburgaların
  // arasında aşağı uzanan buzul dilleri, sırtlarda geri çekilen kar.
  double dil(double x) {
    final u = (x - sirt.first.dx) * 0.021 + tohum;
    return 26 * math.sin(u) +
        17 * math.sin(u * 2.7 + 1.3) +
        9 * math.sin(u * 6.1 + 0.4) +
        5 * math.sin(u * 13.7);
  }

  final kar = Path()..moveTo(sirt.first.dx, ust - 40);
  for (var x = sirt.first.dx; x <= sirt.last.dx; x += 5) {
    final uzak = (x - doruk.dx).abs();
    kar.lineTo(x, karSinir - uzak * 0.1 + dil(x) * (0.55 + uzak * 0.001));
  }
  kar
    ..lineTo(sirt.last.dx, ust - 40)
    ..close();
  c.drawPath(
    kar,
    Paint()
      ..shader = Gradient.linear(
        Offset(0, ust),
        Offset(0, karSinir + 40),
        const [Color(0xFF93A3C0), Color(0xFF5A6A88)],
      ),
  );
  // Gölgede kalan sağ yüz (ay soldan vurur).
  c.drawPath(
    Path()
      ..moveTo(doruk.dx, ust - 40)
      ..lineTo(doruk.dx + 4, doruk.dy)
      ..quadraticBezierTo(
        doruk.dx + 30,
        doruk.dy + (dip - doruk.dy) * 0.4,
        doruk.dx + 14,
        dip,
      )
      ..lineTo(sirt.last.dx, dip)
      ..lineTo(sirt.last.dx, ust - 40)
      ..close(),
    Paint()..color = const Color(0x3A050B18),
  );
  // Kaburgalar: doruktan yelpaze gibi açılan kaya sırtları; bir yanı
  // gölgede, öbür yanı ışıkta.
  for (var i = 0; i < 15; i++) {
    final aci = -1.0 + 2 * (i + 0.2 + 0.6 * _hash(i, tohum + 2)) / 15;
    final bas = 0.1 + 0.3 * _hash(i, tohum + 3);
    final son = bas + 0.3 + 0.35 * _hash(i, tohum + 4);
    final h = dip - doruk.dy;
    Offset q(double t) => Offset(
      doruk.dx +
          aci * h * 1.55 * math.pow(t, 0.92) +
          math.sin(t * 9 + i * 2.1) * 6,
      doruk.dy + h * t,
    );
    final yol = Path()..moveTo(q(bas).dx, q(bas).dy);
    final geri = <Offset>[];
    for (var k = 1; k <= 9; k++) {
      final t = bas + (son - bas) * k / 9;
      yol.lineTo(q(t).dx, q(t).dy);
      geri.add(q(t) + Offset(3 + 13 * math.sin(math.pi * k / 9), 1));
    }
    final isik = Path()..addPath(yol, Offset.zero);
    for (final g in geri.reversed) {
      yol.lineTo(g.dx, g.dy);
    }
    c.drawPath(yol..close(), Paint()..color = const Color(0x4A08101F));
    c.drawPath(
      isik,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFC4D2EC).withValues(alpha: 0.2),
    );
  }
  c.restore();
  c.drawPath(
    kenar,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFFCFDCF4).withValues(alpha: 0.45),
  );
}

void _agriDagi(Canvas c, Offset o, double yari, double boy) {
  Offset p(double x, double y) => Offset(o.dx + x * yari, o.dy - y * boy);
  _kutle(
    c,
    [
      p(-1.35, 0),
      p(-1.12, 0.1),
      p(-0.94, 0.27),
      p(-0.83, 0.5),
      p(-0.775, 0.575), // Küçük Ağrı
      p(-0.72, 0.52),
      p(-0.6, 0.31),
      p(-0.46, 0.235), // bel
      p(-0.3, 0.33),
      p(-0.16, 0.57),
      p(-0.04, 0.83),
      p(0.02, 0.95),
      p(0.055, 1.02), // Büyük Ağrı
      p(0.085, 1.0),
      p(0.13, 1.015),
      p(0.17, 0.95),
      p(0.23, 0.88),
      p(0.31, 0.83),
      p(0.42, 0.62),
      p(0.6, 0.4),
      p(0.85, 0.2),
      p(1.2, 0.05),
      p(1.5, 0),
    ],
    o.dy,
    karSinir: o.dy - boy * 0.5,
    tohum: 11,
  );
}

void _palandoken(Canvas c, Offset o, double yari, double boy) {
  final s = <Offset>[];
  for (var i = 0; i <= 44; i++) {
    final x = -1 + i / 22;
    final zarf = 1 - math.pow(x.abs(), 3.2) * 0.8;
    final y =
        (0.56 +
            0.2 * math.sin(x * 5.1 + 0.8) +
            0.13 * math.sin(x * 11.3) +
            0.06 * math.sin(x * 23 + 2) +
            0.34 * math.exp(-math.pow((x - 0.12) / 0.13, 2)) +
            0.26 * math.exp(-math.pow((x + 0.33) / 0.11, 2))) *
        zarf;
    s.add(Offset(o.dx + x * yari, o.dy - y * boy));
  }
  _kutle(c, s, o.dy, karSinir: o.dy - boy * 0.5, tohum: 5);
}

/// Oyma çam sırası: kat kat dallar, her katın sol üstünde kar.
void _pines(
  Canvas c,
  double w, {
  required double offset,
  required double base,
  required int seed,
}) {
  const step = 30.0;
  final ink = Paint()..color = const Color(0xFF0A111C);
  final snow = Paint()..color = const Color(0xFF66768F);
  final ground = Path()..moveTo(-10, base + 300);
  var i = (offset / step).floor() - 2;
  final trees = <(double, double)>[];
  while (true) {
    final x = i * step - offset + (_hash(i, seed) - 0.5) * step * 0.8;
    if (x > w + step * 2) break;
    if (_hash(i, seed + 1) > 0.3) {
      trees.add((x, 0.6 + 0.6 * _hash(i, seed + 2)));
    }
    ground.lineTo(x, base - 3 * _hash(i, seed + 3));
    i++;
  }
  ground
    ..lineTo(w + 10, base + 300)
    ..close();
  final all = Path()..addPath(ground, Offset.zero);
  final caps = Path();
  for (final (x, s) in trees) {
    final th = 66 * s;
    const tiers = 4;
    for (var k = 0; k < tiers; k++) {
      final y0 = base - th * k / tiers * 0.8;
      final y1 = y0 - th * 0.42;
      final hw = 17 * s * (1 - k / tiers * 0.6);
      all.addPath(
        Path()
          ..moveTo(x - hw, y0)
          ..lineTo(x, y1)
          ..lineTo(x + hw, y0)
          ..lineTo(x + hw * 0.3, y0 - 2 * s)
          ..lineTo(x - hw * 0.4, y0 - 1.5 * s)
          ..close(),
        Offset.zero,
      );
      // Katın üstüne konmuş kar: iki yamaçta, alt kenarı dişli.
      final hy = (y0 - y1) * 0.42;
      caps.addPath(
        Path()
          ..moveTo(x, y1 + 0.5)
          ..lineTo(x - hw * 0.55, y1 + hy * 1.1)
          ..lineTo(x - hw * 0.3, y1 + hy * 0.75)
          ..lineTo(x - hw * 0.1, y1 + hy * 1.05)
          ..lineTo(x + hw * 0.15, y1 + hy * 0.7)
          ..lineTo(x + hw * 0.4, y1 + hy * 0.85)
          ..close(),
        Offset.zero,
      );
    }
  }
  c.drawPath(all.shift(const Offset(2, 3)), _drop);
  c.drawPath(all, ink);
  c.drawPath(caps, snow);
}

/// Yakın kar kuşağı: tümsek tümsek, kâğıt kenarında ay ışığı.
void _drift(
  Canvas c,
  double w,
  double h, {
  required double offset,
  required double base,
  required int seed,
}) {
  const step = 60.0;
  final path = Path()..moveTo(-20, h + 40);
  var i = (offset / step).floor() - 2;
  var x = i * step - offset;
  path.lineTo(x, base);
  final rimPath = Path()..moveTo(x, base);
  while (x < w + step) {
    final nx = x + step;
    final top = base - 10 - 18 * _hash(i, seed);
    path.quadraticBezierTo(x + step / 2, top, nx, base);
    rimPath.quadraticBezierTo(x + step / 2, top, nx, base);
    x = nx;
    i++;
  }
  path
    ..lineTo(x, h + 40)
    ..close();
  c.drawPath(path.shift(const Offset(0, -3)), _drop);
  c.drawPath(path, Paint()..color = const Color(0xFF7A889F));
  c.drawPath(
    rimPath,
    Paint()
      ..color = _moonRim.withValues(alpha: 0.5)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke,
  );
}

// ------------------------------------------------------------- zemin

/// Kar bölümünün zemin karosu, olağan çizimin üstüne (CARTOON, kayaksız):
/// kayaya oyulmuş eğik katmanlar; üstü açıksa kalın, alt kenarı tırtıllı
/// kar örtüsü, ay ışığı alan üst kenar ve kenarlardan sarkan kar saçağı.
/// Desenler dünyada kesintisiz sürer (karo izi kalmaz).
void paintKarTile(Canvas c, Level lv, int col, int row, double x, double y) {
  const t = kTile;
  var depth = 0;
  while (depth < 3 && row - depth - 1 >= 0 && lv.solid(col, row - depth - 1)) {
    depth++;
  }
  if (depth < 3) {
    // Oyma kaya katmanları: dünyada süren dalgalı yatay çizgiler, yer yer
    // kopuk (oyulmuş taş); derine indikçe söner.
    final strata = Paint()
      ..color = const Color(0xFF283449).withValues(alpha: 0.6 * (1 - depth / 3))
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    c.save();
    c.clipRect(Rect.fromLTWH(x, y, t, t));
    const gap = 12.0;
    for (var n = ((y - 6) / gap).floor(); n * gap < y + t + 6; n++) {
      double ly(double wx) => n * gap + math.sin(wx * 0.035 + n * 1.7) * 3;
      for (var dx = 0.0; dx < t; dx += 4) {
        final wx = x + dx;
        if (math.sin(wx * 0.09 + n * 3.1) < -0.25) continue;
        c.drawLine(Offset(wx, ly(wx)), Offset(wx + 4, ly(wx + 4)), strata);
      }
    }
    c.restore();
  }
  final top = row > 0 && !lv.solid(col, row - 1);
  final left = !lv.solid(col - 1, row);
  if (left) {
    c.drawLine(
      Offset(x + 0.6, y + (top ? 6 : 0)),
      Offset(x + 0.6, y + t),
      Paint()
        ..color = _moonRim.withValues(alpha: 0.18)
        ..strokeWidth = 1,
    );
  }
  if (!top) return;
  paintSnowBlanket(c, lv, col, row, x, y);
}

/// Üstü açık karonun kalın kar örtüsü: alt kenarı dünyada kesintisiz
/// tırtıllı, üst kenarı ay ışığında, kenarlardan saçak gibi taşar.
void paintSnowBlanket(
  Canvas c,
  Level lv,
  int col,
  int row,
  double x,
  double y,
) {
  const t = kTile;
  final left = !lv.solid(col - 1, row);
  final right = !lv.solid(col + 1, row);
  // Kar örtüsü: alt kenarı dünyada kesintisiz tırtıllı.
  double lower(double wx) =>
      y + 5 + math.sin(wx * 0.31) * 1.4 + math.sin(wx * 0.13 + 1) * 1.2;
  double upper(double wx) => y - 2 - math.max(0, math.sin(wx * 0.05)) * 2.5;
  final x0 = left ? x - 2.5 : x - 0.5;
  final x1 = right ? x + t + 2.5 : x + t + 0.5;
  final blanket = Path()..moveTo(x0, upper(x0));
  for (var wx = x0; wx <= x1; wx += 2) {
    blanket.lineTo(wx, upper(wx));
  }
  blanket.lineTo(x1, upper(x1));
  if (right) {
    // Sağ kenarda saçak: kar kenardan taşıp sarkar.
    blanket.quadraticBezierTo(x1 + 1.5, y + 3, x1 - 1, y + 9);
  }
  for (var wx = x1 - 1; wx >= x0; wx -= 2) {
    blanket.lineTo(wx, lower(wx));
  }
  if (left) blanket.quadraticBezierTo(x0 - 1.5, y + 3, x0, upper(x0));
  blanket.close();
  c.drawPath(blanket, Paint()..color = const Color(0xFF7C8BA3));
  // Ay ışığı alan üst kenar.
  final rim = Path()..moveTo(x0, upper(x0));
  for (var wx = x0; wx <= x1; wx += 2) {
    rim.lineTo(wx, upper(wx));
  }
  c.drawPath(
    rim,
    Paint()
      ..color = _moonRim.withValues(alpha: 0.55)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke,
  );
}
