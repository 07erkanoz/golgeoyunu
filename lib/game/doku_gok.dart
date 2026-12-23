// Gökyolu: İstanbul'un üstünde alacakaranlık. Dumanlı koyu tepe, kızıl ufuk;
// ışığı sızan kırık güneş, hacimli bulutlar, aşağıda bulutların arasından
// görünen şehir (kubbeler, minareler, Galata, Haliç). Bulutlar ve şehir bir
// kez resme çevrilir, her karede yalnız kopyalanır.
import 'dart:math' as math;
import 'dart:ui';

import 'level.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Kırık güneşin ardından vuran kenar ışığı.
const _rimWarm = Color(0xFFFFC890);

/// Güneşin ekrandaki yeri.
Offset _sunAt(double w, double h) => Offset(w * 0.72, h * 0.25);

/// Gökyolu'nun bütün arka planı (ekran uzayında).
/// [onar]: balonlardan güneşe dönen ışık (0-1).
void paintGokBackdrop(
  Canvas canvas,
  double w,
  double h,
  Offset cam,
  double t, {
  double onar = 0,
}) {
  final all = Rect.fromLTWH(-4, -4, w + 8, h + 8);
  canvas.drawRect(
    all,
    Paint()
      ..shader = Gradient.linear(
        Offset.zero,
        Offset(0, h),
        const [
          Color(0xFF2E2228),
          Color(0xFF5C3028),
          Color(0xFF9C4528),
          Color(0xFFC26A42),
          Color(0xFFD98C56),
          Color(0xFF9C4528),
        ],
        const [0, 0.24, 0.5, 0.66, 0.78, 1],
      ),
  );
  _stars(canvas, w, h, t);
  final sun = _sunAt(w, h);
  _sun(canvas, sun, h * 0.105, t, onar);
  // Uzakta, ince ve yüksek bulutlar.
  _clouds(canvas, w, h, cam.dx * 0.05 + t * 1.5, 0.36, 0.42, 620, 0, 0.55);
  _balloons(canvas, w, h, cam.dx * 0.16, t);
  _clouds(canvas, w, h, cam.dx * 0.11 + t * 2.5, 0.60, 0.62, 520, 1, 0.8);
  _city(canvas, w, h, cam.dx * 0.13);
  _kites(canvas, w, h, cam.dx * 0.2, t);
  // Aşağıdaki bulut denizi: iki kat, aralarından şehir görünür.
  _clouds(canvas, w, h, cam.dx * 0.24 + t * 5, 0.95, 0.85, 430, 2, 0.95);
  _clouds(canvas, w, h, cam.dx * 0.42 + t * 8, 1.10, 1.2, 400, 3, 1);
}

/// Mor tepede ilk yıldızlar.
void _stars(Canvas canvas, double w, double h, double t) {
  for (var i = 0; i < 46; i++) {
    final y = h * 0.34 * _hash(i, 52);
    final tw = 0.5 + 0.5 * math.sin(t * (0.7 + _hash(i, 53)) + i);
    canvas.drawCircle(
      Offset(w * _hash(i, 51), y),
      0.6 + 0.9 * _hash(i, 54),
      Paint()
        ..color = const Color(0xFFFFF0D8)
            .withValues(alpha: 0.5 * (0.25 + 0.45 * tw) * (1 - y / (h * 0.36))),
    );
  }
}

/// Kırık güneş: çatlağından ışık sızar, kenarından kopan parçaları yanında
/// asılı durur.
void _sun(Canvas canvas, Offset c, double r, double t, double onar) {
  if (onar > 0.01) {
    canvas.drawCircle(
      c,
      r * 5,
      Paint()
        ..shader = Gradient.radial(
          c,
          r * 5,
          [
            const Color(0xFFFFD090).withValues(alpha: 0.42 * onar),
            const Color(0xFFFFB070).withValues(alpha: 0.14 * onar),
            const Color(0x00FFB070),
          ],
          const [0, 0.4, 1],
        ),
    );
  }
  for (final (k, a, col) in const [
    (4.4, 0.20, Color(0xFFFFB070)),
    (2.2, 0.28, Color(0xFFFFC890)),
  ]) {
    canvas.drawCircle(
      c,
      r * k,
      Paint()
        ..shader = Gradient.radial(
          c,
          r * k,
          [
            col.withValues(alpha: a),
            col.withValues(alpha: a * 0.35),
            col.withValues(alpha: 0),
          ],
          const [0, 0.4, 1],
        ),
    );
  }
  // Işık demetleri: ortası dolgun, kenarı yumuşak.
  for (var i = 0; i < 8; i++) {
    final a =
        0.30 + i * 0.37 + 0.12 * _hash(i, 60) + 0.03 * math.sin(t * 0.2 + i);
    final g = 0.05 + 0.06 * _hash(i, 61);
    final len = r * (5 + 4 * _hash(i, 62));
    for (final (k, al) in const [(1.0, 0x0A), (0.7, 0x0A), (0.4, 0x0A)]) {
      Offset at(double q) => c + Offset(math.cos(q), math.sin(q)) * len;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(at(a - g * k).dx, at(a - g * k).dy)
          ..lineTo(at(a + g * k).dx, at(a + g * k).dy)
          ..close(),
        Paint()
          ..shader = Gradient.radial(c, len, [
            const Color(0xFFFFE0B0).withAlpha(al),
            const Color(0x00FFE0B0),
          ]),
      );
    }
  }
  final disk = Path()..addOval(Rect.fromCircle(center: c, radius: r));
  Offset q(double x, double y) => c + Offset(x, y) * r;
  // Çatlak ve kopan sağ üst parça.
  final crack = [
    q(-0.26, -1.1), q(0.04, -0.52), q(-0.18, -0.12), //
    q(0.2, 0.34), q(-0.02, 1.1),
  ];
  final piece = Path()
    ..addPolygon([
      q(0.04, -0.52), q(0.42, -0.36), q(0.62, -0.02), q(1.3, -0.16), //
      q(1.3, -1.3), q(-0.3, -1.3), q(-0.26, -1.1),
    ], true);
  final body = Path.combine(PathOperation.difference, disk, piece);
  final chip = Path.combine(PathOperation.intersect, disk, piece);
  final face = Paint()
    ..shader = Gradient.radial(
      c.translate(-r * 0.2, -r * 0.2),
      r * 1.3,
      const [Color(0xFFFBE3C4), Color(0xFFF6D6B0), Color(0xFFE8B488)],
      const [0, 0.55, 1],
    );
  final glow = Paint()
    ..color = const Color(0xFFFF9A48)
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = r * 0.05;
  canvas.drawPath(body, face);
  canvas.save();
  canvas.translate(
    r * 0.13 * (1 - 0.9 * onar),
    -r * 0.12 * (1 - 0.9 * onar) + math.sin(t * 0.5) * r * 0.02 * (1 - onar),
  );
  canvas.drawPath(chip, face);
  canvas.drawPath(chip, glow..color = const Color(0x99FF9A48));
  canvas.restore();
  final line = Path()..moveTo(crack[1].dx, crack[1].dy);
  for (final p in crack.skip(2)) {
    line.lineTo(p.dx, p.dy);
  }
  canvas.save();
  canvas.clipPath(disk);
  canvas.drawPath(
    line,
    glow
      ..color = const Color(0xFFE07A38)
      ..strokeWidth = r * 0.075,
  );
  canvas.drawPath(
    line,
    glow
      ..color = Color.lerp(
        const Color(0xFF8A3A28),
        const Color(0xFFFFE0A0),
        onar,
      )!
      ..strokeWidth = r * 0.03,
  );
  canvas.drawPath(
    Path()
      ..moveTo(q(-0.18, -0.12).dx, q(-0.18, -0.12).dy)
      ..lineTo(q(-0.55, 0.06).dx, q(-0.55, 0.06).dy)
      ..lineTo(q(-0.72, 0.34).dx, q(-0.72, 0.34).dy),
    glow..strokeWidth = r * 0.02,
  );
  canvas.restore();
  // Yanında asılı kırıklar.
  for (var i = 0; i < 6; i++) {
    final a = -1.15 + 0.24 * i;
    // Her balonla iki kırık yerine döner.
    final yol = (onar * 3 - i ~/ 2).clamp(0.0, 1.0);
    if (yol >= 1) continue;
    final d = r * ((1.28 + 0.34 * _hash(i, 64)) * (1 - yol) + 0.7 * yol);
    final m =
        c +
        Offset(math.cos(a), math.sin(a)) * d +
        Offset(0, math.sin(t * 0.6 + i * 1.3) * r * 0.03);
    final s = r * (0.05 + 0.06 * _hash(i, 65));
    canvas.save();
    canvas.translate(m.dx, m.dy);
    canvas.rotate(i * 1.1 + t * 0.05);
    canvas.drawPath(
      Path()..addPolygon([
        Offset(-s, -s * 0.4),
        Offset(s * 0.5, -s),
        Offset(s, s * 0.5),
        Offset(-s * 0.3, s * 0.8),
      ], true),
      Paint()..color = const Color(0xFFF0C89C),
    );
    canvas.restore();
  }
}

// ------------------------------------------------------------- bulutlar

/// Bulut resimleri: (kat, çeşit).
final _puffs = <(int, int), Image>{};

/// Katların rengi: gölgesi, gövdesi, ışığı.
const _tones = [
  (Color(0xFF6E3326), Color(0xFF94482E), Color(0xFFC87A4E)),
  (Color(0xFF7C3826), Color(0xFFA85434), Color(0xFFDE9660)),
  (Color(0xFF5E281A), Color(0xFF8A3C24), Color(0xFFC06A40)),
  (Color(0xFF3A1810), Color(0xFF5E281A), Color(0xFF8E4428)),
];

const _pw = 460.0, _ph = 220.0;

/// Kümülüs: üst üste binen yüzlerce yumuşak top. Alttakiler gölgede,
/// güneşe bakan üst yanakları altın ışıkta.
Image? _puff(int kat, int v) {
  final hit = _puffs[(kat, v)];
  if (hit != null) return hit;
  final rec = PictureRecorder();
  final c = Canvas(rec);
  final (dark, mid, lit) = _tones[kat];
  final seed = kat * 17 + v * 5;
  // Bulutun iskeleti: ortası yüksek birkaç kule.
  final towers = [
    for (var i = 0; i < 6; i++)
      (
        _pw * (0.16 + 0.136 * i),
        _ph *
            (0.30 + 0.34 * math.sin(math.pi * (i + 0.7) / 6.4)) *
            (0.72 + 0.4 * _hash(i, seed)),
      ),
  ];
  double top(double x) {
    var y = 0.0;
    for (final (tx, th) in towers) {
      final d = (x - tx) / (_pw * 0.13);
      y = math.max(y, th * math.exp(-d * d));
    }
    return y;
  }

  void ball(Offset p, double r, Color col, double a) => c.drawCircle(
    p,
    r,
    Paint()
      ..shader = Gradient.radial(
        p,
        r,
        [
          col.withValues(alpha: a),
          col.withValues(alpha: a * 0.82),
          col.withValues(alpha: 0),
        ],
        const [0, 0.62, 1],
      ),
  );
  final base = _ph * 0.80;
  final pts = <(Offset, double, double)>[];
  for (var i = 0; i < 210; i++) {
    final x = _pw * (0.09 + 0.82 * _hash(i, seed + 1));
    final hgt = top(x);
    final u = _hash(i, seed + 2);
    final y = base - hgt * u;
    final edge = 1 - ((x / _pw - 0.5).abs() * 2);
    final r = (13 + 21 * _hash(i, seed + 3)) * (0.55 + 0.6 * edge);
    pts.add((Offset(x, y), r, u));
  }
  // Önce gölge kütlesi, sonra gövde, en son güneşe bakan yanaklar.
  for (final (p, r, _) in pts) {
    ball(p.translate(0, 5), r * 1.12, dark, 0.62);
  }
  pts.sort((a, b) => a.$1.dy.compareTo(b.$1.dy));
  for (final (p, r, u) in pts) {
    ball(p, r, Color.lerp(dark, mid, 0.25 + 0.75 * u)!, 0.5);
    ball(
      p.translate(r * 0.2, -r * 0.3),
      r * 0.66,
      Color.lerp(mid, lit, 0.2 + 0.8 * u)!,
      0.16 + 0.52 * u,
    );
  }
  // Dibi sise karışır.
  c.drawRect(
    const Rect.fromLTWH(0, 0, _pw, _ph),
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = Gradient.linear(
        const Offset(0, _ph * 0.62),
        const Offset(0, _ph),
        const [Color(0xFF000000), Color(0x00000000)],
      ),
  );
  final pic = rec.endRecording();
  try {
    return _puffs[(kat, v)] = pic.toImageSync(_pw.ceil(), _ph.ceil());
  } catch (_) {
    return null;
  } finally {
    pic.dispose();
  }
}

/// Bir bulut katı: [base] dibinin yeri (ekran boyuna oranla), [size] ölçek,
/// [gap] aralık.
void _clouds(
  Canvas canvas,
  double w,
  double h,
  double offset,
  double base,
  double size,
  double gap,
  int kat,
  double alpha,
) {
  final k = h / 720;
  final step = gap * k * (kat >= 2 ? 0.62 : 1);
  final paint = Paint()
    ..filterQuality = FilterQuality.low
    ..color = Color.fromRGBO(0, 0, 0, alpha);
  if (kat == 3) {
    canvas.drawRect(
      Rect.fromLTRB(-4, h * 0.90, w + 4, h + 4),
      Paint()
        ..shader = Gradient.linear(Offset(0, h * 0.90), Offset(0, h), const [
          Color(0x004A2014),
          Color(0xE64A2014),
        ]),
    );
  }
  final first = ((offset - _pw * size * k * 1.3) / step).floor();
  for (var i = first; i * step - offset < w + 40; i++) {
    if (kat < 2 && _hash(i, 70 + kat) < 0.28) continue;
    final img = _puff(kat, (_hash(i, 71 + kat) * 4).floor());
    if (img == null) continue;
    final s = size * k * (0.8 + 0.5 * _hash(i, 72 + kat));
    final x = i * step - offset + _hash(i, 73 + kat) * step * 0.35;
    final y =
        h * base -
        _ph * s * 0.8 +
        h * (kat < 2 ? 0.16 : 0.05) * (_hash(i, 74 + kat) - 0.5);
    canvas.drawImageRect(
      img,
      const Rect.fromLTWH(0, 0, _pw, _ph),
      Rect.fromLTWH(x, y, _pw * s, _ph * s),
      paint,
    );
  }
}

// ---------------------------------------------------------------- şehir

const _cityW = 1500.0, _cityH = 190.0;
Image? _cityImage;

/// Aşağıda İstanbul: tepelerin üstünde büyük camiler, aralarında damlar,
/// karşı yakada Galata, ortada altın gibi parlayan Haliç.
void _city(Canvas canvas, double w, double h, double offset) {
  final k = h / 720;
  final img = _cityImage ??= _paintCity();
  if (img == null) return;
  final cw = _cityW * k;
  for (var x = -(offset % cw); x < w; x += cw) {
    canvas.drawImageRect(
      img,
      const Rect.fromLTWH(0, 0, _cityW, _cityH),
      Rect.fromLTWH(x, h * 0.585, cw + 0.5, _cityH * k),
      Paint()..filterQuality = FilterQuality.low,
    );
  }
}

Image? _paintCity() {
  final rec = PictureRecorder();
  final c = Canvas(rec);
  double hill(double x, int s) =>
      18 * math.sin(x / _cityW * math.pi * 4 + s) +
      9 * math.sin(x / _cityW * math.pi * 10 + s * 2.0);
  const sea = 128.0;
  // Uzak yakanın puslu sırtı.
  final far = Path()..moveTo(0, sea);
  for (var x = 0.0; x <= _cityW; x += 10) {
    far.lineTo(x, 84 + hill(x, 1) * 0.5);
  }
  c.drawPath(
    far
      ..lineTo(_cityW, sea)
      ..close(),
    Paint()..color = const Color(0x998A4630),
  );
  // Haliç: güneşin altın yolu.
  c.drawRect(
    const Rect.fromLTRB(0, sea - 6, _cityW, _cityH),
    Paint()
      ..shader = Gradient.linear(
        const Offset(0, sea - 6),
        const Offset(0, _cityH),
        const [Color(0xFFE09A60), Color(0xFFA85634), Color(0xFF5E281A)],
        const [0, 0.4, 1],
      ),
  );
  for (var i = 0; i < 120; i++) {
    final y = sea + 2 + 50 * _hash(i, 81);
    final x = _cityW * _hash(i, 82);
    c.drawLine(
      Offset(x, y),
      Offset(x + 8 + 22 * _hash(i, 83), y),
      Paint()
        ..color = const Color(0xFFFFD8A0).withValues(alpha: 0.35)
        ..strokeWidth = 1,
    );
  }
  const near = Color(0xFF4A2016), nearLit = Color(0xFF74382A);
  double yer(double x) => 104 + hill(x, 3);
  final land = Path()..moveTo(0, sea + 10);
  for (var x = 0.0; x <= _cityW; x += 8) {
    // Haliç'in ağzında kıyı suya iner.
    final gap = math.exp(-math.pow((x - 980) / 70, 2)) * 46;
    land.lineTo(x, yer(x) + gap);
  }
  land
    ..lineTo(_cityW, sea + 10)
    ..close();
  final body = Paint()
    ..shader = Gradient.linear(
      const Offset(0, 40),
      const Offset(0, sea + 10),
      const [nearLit, near],
    );
  c.drawPath(land, body);
  // Damlar.
  for (var i = 0; i < 230; i++) {
    final x = _cityW * _hash(i, 85);
    if ((x - 980).abs() < 100) continue;
    final y = yer(x) + 4 + 18 * _hash(i, 86);
    if (y > sea - 2) continue;
    final bw = 7 + 8 * _hash(i, 87);
    c.drawRect(Rect.fromLTWH(x, y - 5, bw, 9), Paint()..color = near);
    c.drawPath(
      Path()
        ..moveTo(x - 1, y - 5)
        ..lineTo(x + bw / 2, y - 9)
        ..lineTo(x + bw + 1, y - 5)
        ..close(),
      Paint()..color = const Color(0xFF6A3022),
    );
    if (_hash(i, 88) < 0.3) {
      c.drawRect(
        Rect.fromLTWH(x + bw * 0.4, y - 3, 1.6, 2.4),
        Paint()..color = const Color(0xFFFFD890),
      );
    }
  }
  void minaret(double x, double y, double hh) {
    c.drawRect(Rect.fromLTRB(x - 1.5, y - hh, x + 1.5, y), body);
    c.drawRect(
      Rect.fromLTRB(x - 2.6, y - hh * 0.72, x + 2.6, y - hh * 0.69),
      body,
    );
    c.drawPath(
      Path()
        ..moveTo(x - 2, y - hh)
        ..lineTo(x, y - hh - 12)
        ..lineTo(x + 2, y - hh)
        ..close(),
      Paint()..color = near,
    );
    c.drawLine(
      Offset(x + 1.2, y - hh),
      Offset(x + 1.2, y),
      Paint()
        ..color = const Color(0xFFFFC890)
        ..strokeWidth = 0.7,
    );
  }

  // Selatin camisi: ana kubbe, yarım kubbeler, köşe kubbecikleri.
  void mosque(double x, double s, int n) {
    final y = yer(x) + 6;
    for (final d
        in n >= 4 ? const [-46.0, -34.0, 34.0, 46.0] : const [-38.0, 38.0]) {
      minaret(x + d * s, y, (58 - d.abs() * 0.12) * s);
    }
    c.drawRect(Rect.fromLTRB(x - 27 * s, y - 15 * s, x + 27 * s, y + 6), body);
    void dome(double dx, double by, double r) {
      final q = Rect.fromCircle(
        center: Offset(x + dx * s, y - by * s),
        radius: r * s,
      );
      c.drawArc(q, math.pi, math.pi, true, body);
      c.drawArc(
        q.deflate(0.6),
        -math.pi * 0.62,
        math.pi * 0.52,
        false,
        Paint()
          ..color = const Color(0xFFFFD09A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }

    for (final d in const [-22.0, 22.0]) {
      dome(d, 15, 6);
    }
    for (final d in const [-13.0, 13.0]) {
      dome(d, 20, 10);
    }
    c.drawRect(
      Rect.fromLTRB(x - 14 * s, y - 28 * s, x + 14 * s, y - 14 * s),
      body,
    );
    dome(0, 28, 14);
    c.drawLine(
      Offset(x, y - 42 * s),
      Offset(x, y - 48 * s),
      Paint()
        ..color = near
        ..strokeWidth = 1.2,
    );
  }

  mosque(150, 0.95, 4);
  mosque(395, 1.25, 4);
  mosque(600, 0.8, 2);
  mosque(800, 1.1, 4);
  mosque(1390, 0.75, 2);
  // Galata Kulesi: karşı yakanın sırtında, külahı sivri.
  const gx = 1130.0;
  final gy = yer(gx) + 6;
  c.drawRect(Rect.fromLTRB(gx - 9, gy - 50, gx + 9, gy), body);
  c.drawRect(Rect.fromLTRB(gx - 11, gy - 56, gx + 11, gy - 50), body);
  c.drawRect(Rect.fromLTRB(gx - 8, gy - 64, gx + 8, gy - 56), body);
  c.drawPath(
    Path()
      ..moveTo(gx - 10, gy - 64)
      ..lineTo(gx, gy - 92)
      ..lineTo(gx + 10, gy - 64)
      ..close(),
    Paint()..color = near,
  );
  for (var k = 0; k < 3; k++) {
    c.drawRect(
      Rect.fromLTWH(gx - 5 + k * 4, gy - 54, 1.6, 3),
      Paint()..color = const Color(0xFFFFE0A0),
    );
  }
  c.drawLine(
    Offset(gx + 8.4, gy - 50),
    Offset(gx + 8.4, gy),
    Paint()
      ..color = const Color(0xFFFFC890)
      ..strokeWidth = 1.2,
  );
  // Pus: şehrin ayakları soluklaşır, resmin dibi buluta karışır.
  c.drawRect(
    const Rect.fromLTWH(0, 0, _cityW, _cityH),
    Paint()
      ..blendMode = BlendMode.srcATop
      ..shader = Gradient.linear(
        const Offset(0, 30),
        const Offset(0, sea),
        const [Color(0x00B5603A), Color(0x66B5603A)],
      ),
  );
  c.drawRect(
    const Rect.fromLTWH(0, 0, _cityW, _cityH),
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = Gradient.linear(
        const Offset(0, _cityH * 0.8),
        const Offset(0, _cityH),
        const [Color(0xFF000000), Color(0x00000000)],
      ),
  );
  final pic = rec.endRecording();
  try {
    return pic.toImageSync(_cityW.ceil(), _cityH.ceil());
  } catch (_) {
    return null;
  } finally {
    pic.dispose();
  }
}

// ---------------------------------------------------------------- arazi

/// Gökyolu'nun bir arazi hücresi; çizdiyse true. Adalar çimenli kaya,
/// ince basamaklar basılan bulut.
bool paintGokTile(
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
      _isle(canvas, lv, c, r, x, y, rnd);
      return true;
    case '=':
      _cloudStep(canvas, lv, c, r, x, y);
      return true;
  }
  return false;
}

void _isle(
  Canvas canvas,
  Level lv,
  int c,
  int r,
  double x,
  double y,
  math.Random rnd,
) {
  const t = kTile;
  bool open(int cc, int rr) =>
      cc >= 0 &&
      cc < lv.width &&
      rr >= 0 &&
      rr < lv.height &&
      !lv.solid(cc, rr);
  var depth = 0;
  while (depth < 5 && r - depth - 1 >= 0 && lv.solid(c, r - depth - 1)) {
    depth++;
  }
  final top = open(c, r - 1), bottom = open(c, r + 1);
  // Altı sivrilen kaya: önce o çizilir, gövde üstüne biner.
  if (bottom) {
    for (var i = 0; i < 2; i++) {
      final sx = x + i * t * 0.5 - 2 + rnd.nextDouble() * 4;
      final sw = t * (0.5 + 0.35 * rnd.nextDouble());
      final len = 10 + 30 * rnd.nextDouble() * rnd.nextDouble();
      canvas.drawPath(
        Path()
          ..moveTo(sx, y + t - 1)
          ..lineTo(sx + sw, y + t - 1)
          ..lineTo(sx + sw * 0.62, y + t + len * 0.6)
          ..lineTo(sx + sw * 0.45, y + t + len)
          ..lineTo(sx + sw * 0.28, y + t + len * 0.5)
          ..close(),
        Paint()
          ..shader = Gradient.linear(
            Offset(0, y + t),
            Offset(0, y + t + len),
            const [Color(0xFF140B08), Color(0xFF2C1710)],
          ),
      );
    }
    if (rnd.nextDouble() < 0.6) {
      final rx = x + rnd.nextDouble() * t;
      final len = 16 + rnd.nextDouble() * 24;
      canvas.drawPath(
        Path()
          ..moveTo(rx, y + t)
          ..cubicTo(
            rx + 5,
            y + t + len * 0.3,
            rx - 5,
            y + t + len * 0.7,
            rx + 3,
            y + t + len,
          ),
        Paint()
          ..color = const Color(0xFF1E100B)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.5,
      );
    }
  }
  final k = (depth / 5).clamp(0.0, 1.0);
  canvas.drawRect(
    Rect.fromLTWH(x - 0.5, y - 0.5, t + 1, t + 1),
    Paint()
      ..color = Color.lerp(
        const Color(0xFF301A12),
        const Color(0xFF100907),
        k,
      )!,
  );
  // Köşeli kaya yüzeyleri.
  for (var i = 0; i < 3; i++) {
    final a = Offset(x + rnd.nextDouble() * t, y + rnd.nextDouble() * t);
    final s = 7 + rnd.nextDouble() * 9;
    final lit = rnd.nextBool();
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(x - 0.5, y - 0.5, t + 1, t + 1));
    canvas.drawPath(
      Path()..addPolygon([
        a.translate(-s, -s * 0.2),
        a.translate(-s * 0.1, -s * 0.8),
        a.translate(s, -s * 0.1),
        a.translate(s * 0.2, s * 0.8),
      ], true),
      Paint()
        ..color = (lit ? const Color(0xFF8A5030) : const Color(0xFF080504))
            .withValues(alpha: (lit ? 0.24 : 0.28) * (1 - 0.6 * k)),
    );
    canvas.restore();
  }
  // Güneş sağdan vurur.
  for (final side in const [-1, 1]) {
    if (!open(c + side, r)) continue;
    final ex = side < 0 ? x + 1 : x + t - 1;
    canvas.drawLine(
      Offset(ex, y + (top ? 5 : 0)),
      Offset(ex, y + t),
      Paint()
        ..color = side > 0 ? const Color(0x99E09A60) : const Color(0x4DB0704A)
        ..strokeWidth = 2,
    );
  }
  if (!top) return;
  // Toprak ve çimen: ışığı arkadan alan yayla otu.
  canvas.drawRect(
    Rect.fromLTWH(x - 0.5, y - 0.5, t + 1, 8),
    Paint()
      ..shader = Gradient.linear(Offset(0, y), Offset(0, y + 8), const [
        Color(0xFF6A4A26),
        Color(0xFF241A10),
      ]),
  );
  for (var i = 0; i < 5; i++) {
    final gx = x + i * t / 5;
    canvas.drawPath(
      Path()
        ..moveTo(gx, y + 6)
        ..lineTo(gx + 3.4, y + 10 + rnd.nextDouble() * 5)
        ..lineTo(gx + 6.6, y + 6)
        ..close(),
      Paint()..color = const Color(0xFF241A10),
    );
  }
  for (var i = 0; i < 9; i++) {
    final gx = x + rnd.nextDouble() * t;
    final gh = 3 + rnd.nextDouble() * 6;
    final lean = (rnd.nextDouble() - 0.3) * 4;
    canvas.drawPath(
      Path()
        ..moveTo(gx - 1, y + 1)
        ..quadraticBezierTo(gx, y - gh * 0.5, gx + lean, y - gh)
        ..quadraticBezierTo(gx + 0.8, y - gh * 0.4, gx + 1, y + 1)
        ..close(),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF1E140C),
          const Color(0xFF6E4A28),
          rnd.nextDouble(),
        )!,
    );
  }
  if (rnd.nextDouble() < 0.22) {
    // Yayla çiçeği.
    final gx = x + 6 + rnd.nextDouble() * 20;
    canvas.drawLine(
      Offset(gx, y),
      Offset(gx + 1, y - 9),
      Paint()
        ..color = const Color(0xFF2A1C10)
        ..strokeWidth = 1.1,
    );
    canvas.drawCircle(
      Offset(gx + 1, y - 10),
      2.2,
      Paint()
        ..color = rnd.nextBool()
            ? const Color(0xFFC89A70)
            : const Color(0xFFA8482E),
    );
  }
  canvas.drawLine(
    Offset(x - 0.5, y + 0.2),
    Offset(x + t + 0.5, y + 0.2),
    Paint()
      ..color = const Color(0xCCE8A868)
      ..strokeWidth = 1.4,
  );
}

/// Basılan bulut: düz üstü ışıkta, altı kabarık ve gölgede.
void _cloudStep(Canvas canvas, Level lv, int c, int r, double x, double y) {
  const t = kTile;
  final left = lv.cell(c - 1, r) != '=' && !lv.solid(c - 1, r);
  final right = lv.cell(c + 1, r) != '=' && !lv.solid(c + 1, r);
  void ball(double bx, double by, double br, Color col) =>
      canvas.drawCircle(Offset(bx, by), br, Paint()..color = col);
  final seed = c * 31 + r * 7;
  for (final (dy, grow, col) in const [
    (4.0, 1.0, Color(0xFF241214)),
    (0.0, 0.92, Color(0xFF3C2020)),
    (-3.0, 0.66, Color(0xFF643628)),
  ]) {
    for (var i = 0; i < 4; i++) {
      final e = (left && i == 0) || (right && i == 3) ? 0.72 : 1.0;
      final br = (9 + 4.5 * _hash(seed + i, 91)) * grow * e;
      ball(x + 4 + i * 8, y + 10 + dy + 3 * _hash(seed + i, 92), br, col);
    }
  }
  final d = RRect.fromRectAndCorners(
    Rect.fromLTRB(
      x - (left ? 3 : 0.5),
      y - 0.5,
      x + t + (right ? 3 : 0.5),
      y + 8,
    ),
    topLeft: Radius.circular(left ? 6 : 0),
    bottomLeft: Radius.circular(left ? 5 : 0),
    topRight: Radius.circular(right ? 6 : 0),
    bottomRight: Radius.circular(right ? 5 : 0),
  );
  canvas.drawRRect(
    d,
    Paint()
      ..shader = Gradient.linear(Offset(0, y), Offset(0, y + 8), const [
        Color(0xFFE8A878),
        Color(0xFF643628),
      ]),
  );
}

/// Göğün Katları: Gökyolu'nun kâğıt oyma bulut kuşakları, bulanıklık
/// olmadan, katın renkleriyle ([body] gövde, [lit] kenar ışığı). Uzaktaki
/// kuşak açık, yakındaki koyu; [drift] rüzgârın hızı. Üç kuşak aynı hızla
/// kayar (ayrı hızlarda birbirinin içinden geçip karışıyordu); derinliği
/// yalnız kameranın kayması verir.
void paintHeavenBands(
  Canvas canvas,
  double w,
  double h,
  double camX,
  double t, {
  required Color body,
  required Color lit,
  double drift = 1,
}) {
  final far = Color.lerp(body, lit, 0.22)!;
  final near = Color.lerp(body, const Color(0xFF000000), 0.28)!;
  _band(
    canvas,
    w,
    h,
    offset: camX * 0.08 + t * 3 * drift,
    base: h * 0.62,
    r: 34,
    seed: 31,
    fill: far,
    rim: 0.6,
    holes: lit,
    rimColor: lit,
  );
  _band(
    canvas,
    w,
    h,
    offset: camX * 0.18 + t * 3 * drift,
    base: h * 0.76,
    r: 46,
    seed: 32,
    fill: body,
    rim: 0.5,
    holes: far,
    rimColor: lit,
  );
  _band(
    canvas,
    w,
    h,
    offset: camX * 0.28 + t * 3 * drift,
    base: h * 0.9,
    r: 58,
    seed: 33,
    fill: near,
    rim: 0.38,
    holes: body,
    rimColor: lit,
  );
}

/// Bir kuşağın tepecik dizilimi (kuşak boyunca tekrar eden bir dönem):
/// her tepeciğin dönem içindeki merkezi, yarıçapı, tabana göre yüksekliği
/// ve kimliği (oyma, ışık deliği seçimi için).
typedef _BandRow = ({double period, List<(double, double, double, int)> bumps});

final _bandRows = <(double, int), _BandRow>{};

_BandRow _bandRow(double r, int seed) => _bandRows.putIfAbsent((r, seed), () {
  const n = 64;
  final bumps = <(double, double, double, int)>[];
  var x = 0.0;
  for (var i = 0; i < n; i++) {
    final u = _hash(i, seed);
    final rr = r * (0.5 + 1.1 * u * u);
    final dy = -r * 0.3 * _hash(i, seed + 1) + rr * 0.15;
    bumps.add((x + rr, rr, dy, i));
    x += rr * (1.1 + 0.6 * _hash(i, seed + 2));
  }
  return (period: x, bumps: bumps);
});

/// Kâğıt oyma bulut kuşağı: üstü yarım daire tepecikler, her tepecikte
/// oyulmuş kıvrım (çin bulutu), üst kenarda ılık ışık, altında bir sıra
/// ışık deliği (ardındaki kuşağın rengi sızar).
void _band(
  Canvas canvas,
  double w,
  double h, {
  required double offset,
  required double base,
  required double r,
  required int seed,
  required Color fill,
  required double rim,
  required Color holes,
  Color rimColor = _rimWarm,
}) {
  // Tepecikler: iri ve küçük karışık, aralarında düzensiz boşluk. Dizilim
  // kuşağa sabittir (bir kez kurulur, tekrar eder); kamera kayınca
  // tepecikler yerinden oynamaz, yalnız kayar.
  final row = _bandRow(r, seed);
  final period = row.period;
  final bumps = <(Offset, double, int)>[];
  final from = offset - r * 4;
  var rep = (from / period).floor();
  while (rep * period - offset < w + r * 4) {
    for (final (bx, rr, dy, id) in row.bumps) {
      final x = rep * period + bx - offset;
      if (x + rr < -r * 2 || x - rr > w + r * 2) continue;
      bumps.add((Offset(x, base + dy), rr, id));
    }
    rep++;
  }
  final body = Path()..addRect(Rect.fromLTRB(-r * 2, base, w + r * 2, h));
  for (final (c, rr, _) in bumps) {
    body.addOval(Rect.fromCircle(center: c, radius: rr));
  }
  canvas.drawPath(body, Paint()..color = fill);
  // Üst kenar ışığı: yalnız tepeciklerin üst yarısı (başka tepeciğin
  // içinde kalan yayı çizme).
  final rimPaint = Paint()
    ..color = rimColor.withValues(alpha: rim)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;
  final carve = Paint()
    ..color = Color.lerp(fill, const Color(0xFF1A0C08), 0.45)!
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.8;
  final hole = Paint()..color = holes.withValues(alpha: 0.75);
  for (var k = 0; k < bumps.length; k++) {
    final (c, rr, id) = bumps[k];
    canvas.save();
    // Komşuların örttüğü yerde kenar ışığı yanmasın.
    var clip = Path()
      ..addRect(
        Rect.fromLTRB(c.dx - rr - 2, c.dy - rr - 2, c.dx + rr + 2, base),
      );
    for (final j in [k - 1, k + 1]) {
      if (j < 0 || j >= bumps.length) continue;
      final (o, orr, _) = bumps[j];
      clip = Path.combine(
        PathOperation.difference,
        clip,
        Path()..addOval(Rect.fromCircle(center: o, radius: orr - 0.8)),
      );
    }
    canvas.clipPath(clip);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: rr - 0.8),
      math.pi,
      math.pi,
      false,
      rimPaint,
    );
    canvas.restore();
    // Oyma kıvrım yalnız iri tepeciklerde, arada bir.
    if (rr > r * 0.9 && _hash(id, seed + 3) < 0.45) {
      final s = Path();
      for (var a = 0; a <= 26; a++) {
        final th = math.pi * 1.05 + a * 0.22;
        final rad = rr * 0.55 * (1 - a / 34);
        final p = c + Offset(math.cos(th) * rad, math.sin(th) * rad * 0.8);
        a == 0 ? s.moveTo(p.dx, p.dy) : s.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(s, carve);
    }
    // Işık delikleri: bazı tepeciklerin altında küçük bir üçlü.
    if (_hash(id, seed + 4) < 0.3) {
      final hy = math.max(c.dy + rr * 0.35, base + r * 0.3);
      for (final d in const [-6.0, 0.0, 6.0]) {
        canvas.drawCircle(
          Offset(c.dx + d, hy + d.abs() * 0.4),
          d == 0 ? 2.2 : 1.4,
          hole,
        );
      }
    }
  }
}

/// Kandilci fener balonları: uzakta salınan koyu zarflar, altlarında asılı
/// yanan bir fener (gökte de gözleri var).
void _balloons(Canvas canvas, double w, double h, double offset, double t) {
  const spacing = 640.0;
  final first = (offset / spacing).floor() - 1;
  final ink = Paint()..color = const Color(0xFF3A1A12);
  final gore = Paint()
    ..color = _rimWarm.withValues(alpha: 0.22)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final line = Paint()
    ..color = const Color(0xFF3A1A12)
    ..strokeWidth = 1;
  for (var i = first; i * spacing - offset < w + spacing; i++) {
    if (_hash(i, 31) < 0.3) continue;
    final s = 0.85 + 0.45 * _hash(i, 32);
    final bob = math.sin(t * 0.6 + i * 1.7) * 6;
    final x = i * spacing - offset + _hash(i, 33) * 300;
    final y = h * (0.2 + 0.25 * _hash(i, 34)) + bob;
    final rw = 26 * s, rh = 32 * s;
    final env = Path()
      ..moveTo(x, y + rh * 1.15)
      ..cubicTo(x - rw * 1.4, y + rh * 0.4, x - rw * 1.1, y - rh, x, y - rh)
      ..cubicTo(
        x + rw * 1.1,
        y - rh,
        x + rw * 1.4,
        y + rh * 0.4,
        x,
        y + rh * 1.15,
      )
      ..close();
    canvas.drawPath(env, ink);
    // Dilimler: güneşe bakan yanda ince ışık.
    for (final f in [-0.55, 0.0, 0.55]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y - rh)
          ..quadraticBezierTo(x + rw * f * 1.3, y, x, y + rh * 1.15),
        gore,
      );
    }
    final lampY = y + rh * 1.15 + 16 * s;
    canvas.drawLine(Offset(x, y + rh * 1.15), Offset(x, lampY - 3 * s), line);
    final flick = 0.8 + 0.2 * math.sin(t * 5 + i * 2.3);
    canvas.drawCircle(
      Offset(x, lampY),
      30 * s,
      Paint()
        ..shader = Gradient.radial(Offset(x, lampY), 30 * s, [
          const Color(0xFFFFB060).withValues(alpha: 0.75 * flick),
          const Color(0x00FFB060),
        ]),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, lampY), width: 5 * s, height: 7 * s),
        Radius.circular(2 * s),
      ),
      Paint()..color = const Color(0xFFFFD9A0).withValues(alpha: flick),
    );
  }
}

/// Aşağıdaki damlardan yükselen uçurtmalar: ipi buluta gömülen küçük
/// baklava siluetler, kuyrukları rüzgârda.
void _kites(Canvas canvas, double w, double h, double offset, double t) {
  const spacing = 300.0;
  final first = (offset / spacing).floor() - 1;
  final ink = Paint()..color = const Color(0xFF4A2016);
  final string = Paint()
    ..color = const Color(0x664A2016)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8;
  final tail = Paint()
    ..color = const Color(0xFF4A2016)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
  for (var i = first; i * spacing - offset < w + spacing; i++) {
    if (_hash(i, 41) < 0.45) continue;
    final x =
        i * spacing - offset + _hash(i, 42) * 120 + math.sin(t * 0.9 + i) * 8;
    final y = h * (0.5 + 0.12 * _hash(i, 43)) + math.cos(t * 1.1 + i) * 5;
    final k = 9.0;
    final tilt = math.sin(t * 1.3 + i) * 0.15;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(tilt);
    final kite = Path()
      ..moveTo(0, -k * 1.3)
      ..lineTo(k, 0)
      ..lineTo(0, k * 1.6)
      ..lineTo(-k, 0)
      ..close();
    canvas.drawPath(kite, ink);
    canvas.drawLine(
      Offset(0, -k * 1.3),
      Offset(k, 0),
      Paint()
        ..color = _rimWarm.withValues(alpha: 0.4)
        ..strokeWidth = 1,
    );
    final tp = Path()..moveTo(0, k * 1.6);
    for (var s = 1; s <= 8; s++) {
      tp.lineTo(math.sin(t * 3 + s * 0.9 + i) * 4, k * 1.6 + s * 4.0);
    }
    canvas.drawPath(tp, tail);
    canvas.restore();
    // İp aşağıya, buluta iner.
    canvas.drawPath(
      Path()
        ..moveTo(x, y + k)
        ..quadraticBezierTo(
          x - 30,
          y + 50,
          x - 50 - _hash(i, 44) * 40,
          h * 0.76,
        ),
      string,
    );
  }
}
