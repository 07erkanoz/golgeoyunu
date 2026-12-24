// Ak Ana'nın Denizi'nin dekoru (CARTOON açıkken), gerçek bir resif gibi:
// uzakta suyun rengine karışan kaya sıraları, aralarında akıntıyla salınan
// dev yosun ormanı, yakında ışık alan, üstü yosunlu ve mercanlı kaya.
// Işık hep yukarıdan, su yüzünden gelir. Bulanıklık filtresi yok.
import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'level.dart';
import 'resim_deposu.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Tekrarlayan yumuşak gürültü: [u] 0-1 bir tur, [n] düğüm.
double _dalga(double u, int n, int salt) {
  final p = u * n;
  final i = p.floor();
  var f = p - i;
  f = f * f * (3 - 2 * f);
  return _hash(i % n, salt) * (1 - f) + _hash((i + 1) % n, salt) * f;
}

const _isik = Color(0xFFB4E8DA);
const _golge = Color(0xFF02161E);

// ---------------------------------------------------------------- arka

/// Suyun içinde, ekranı kaplayan [w]x[h] alanda; [water] o derinlikteki
/// suyun rengi. Kaya sıraları suyun üstüne saydam gölge olarak biner:
/// uzaktaki suya karışır, yakındaki seçilir.
void paintAkAnaBackdrop(
  Canvas c,
  double w,
  double h,
  double camX,
  double camY,
  double t, {
  required Color water,
}) {
  final dy = -camY * 0.05;
  _resif(c, w, h, camX * 0.05, dy * 0.4, 0);
  _orman(c, w, h, camX * 0.09, dy * 0.6, t, water, 0.62, 21, 0.34);
  _resif(c, w, h, camX * 0.13, dy * 0.8, 1);
  _orman(c, w, h, camX * 0.19, dy, t, water, 0.95, 37, 0.62);
  _resif(c, w, h, camX * 0.27, dy, 2);
}

const _tur = 2880.0, _goz = 720.0;

/// Kaya sırasının [x]'teki yüksekliği (tur boyunca tekrarlar).
double _boy(double x, int kat) {
  final u = (x % _tur) / _tur;
  final s = const [0.72, 1.0, 1.05][kat];
  var y =
      const [120.0, 74.0, 14.0][kat] +
      130 * s * math.pow(_dalga(u, 7, 3 + kat), 1.6) +
      46 * s * _dalga(u, 23, 11 + kat);
  // Kuleler: bir yanı dik, bir yanı basamaklı; tepesi parçalı.
  final n = const [9, 6, 4][kat];
  for (var i = 0; i < n; i++) {
    final m = (i + 0.15 + 0.7 * _hash(i, 71 + kat)) / n;
    var d = u - m;
    if (d > 0.5) d -= 1;
    if (d < -0.5) d += 1;
    final yan = _hash(i, 75 + kat) < 0.5 ? -1.0 : 1.0;
    final en = (30 + 46 * _hash(i, 81 + kat)) * s / _tur;
    // Dik yan kısa, basamaklı yan uzun.
    final k = d.abs() / (d * yan > 0 ? en * 2.3 : en * 0.8);
    if (k >= 1) continue;
    final bas = 1 - k;
    final basamak = (bas * 4).floorToDouble() / 4;
    final g = bas * 4 - (bas * 4).floorToDouble();
    final yuk = d * yan > 0
        ? basamak + 0.25 * math.pow(g, 0.35)
        : math.pow(bas, 0.42).toDouble();
    y +=
        const [230.0, 200.0, 105.0][kat] *
        (0.40 + 0.60 * _hash(i, 91 + kat)) *
        yuk *
        (0.86 + 0.14 * _dalga(u, 260, 95 + kat));
  }
  // Kırık kaya: çentikli sırt.
  y +=
      20 * s * (_dalga(u, 190, 31 + kat) - 0.5).abs() * 2 +
      9 * s * _dalga(u, 520, 41 + kat);
  return y;
}

final _resifler = ResimDeposu(15);
final _resifYerleri = <(int, int), Rect>{};

/// Gözün dolu alanı: sırtın en yükseğinden (üstünde büyüyenlerle) dibine.
Rect _resifYeri(int kat, int v) => _resifYerleri.putIfAbsent((kat, v), () {
  var en = 0.0;
  for (var x = 0.0; x <= _goz; x += 4) {
    en = math.max(en, _boy(v * _goz + x + _tur, kat).toDouble());
  }
  return Rect.fromLTRB(0, -math.min(700.0, en + 70), _goz, 60);
});

void _resif(Canvas c, double w, double h, double off, double dy, int kat) {
  final dip = h + const [30.0, 34.0, 40.0][kat] + dy * 0.4;
  // Suyun içinde yumuşak görünür: ekranın tam çözünürlüğü gerekmez.
  final olcek = ResimDeposu.olcek(c, adim: 0.5, tavan: 2);
  final ilk = (off / _goz).floor();
  for (var i = ilk; i * _goz - off < w; i++) {
    final v = i % 4;
    _resifler.bas(
      c,
      (kat, v),
      _resifYeri(kat, v),
      olcek,
      Offset(i * _goz - off, dip),
      (c) => _resifGozu(c, v * _goz, kat),
    );
  }
}

/// Bir göz: sırtı y=-yükseklikte, dibi y=0'ın altında.
void _resifGozu(Canvas c, double x0, int kat) {
  final sirt = <Offset>[
    for (var x = -4.0; x <= _goz + 4; x += 4)
      Offset(x, -_boy(x0 + x + _tur, kat)),
  ];
  final g = Path()..moveTo(sirt.first.dx, 160);
  for (final p in sirt) {
    g.lineTo(p.dx, p.dy);
  }
  g
    ..lineTo(sirt.last.dx, 160)
    ..close();
  final k = const [0.26, 0.46, 0.68][kat];
  c.save();
  c.clipRect(const Rect.fromLTRB(0, -700, _goz, 160));
  final boya = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(0, -360),
      const Offset(0, 60),
      [
        _golge.withValues(alpha: k * 0.86),
        _golge.withValues(alpha: k),
        _golge.withValues(alpha: math.min(1, k * 1.28)),
      ],
      const [0, 0.55, 1],
    );
  // Sırtta büyüyenler kayayla aynı tonda, tek parça.
  final canli = Path();
  if (kat > 0) {
    for (var i = 0; i < 26; i++) {
      final x = (i + _hash(i + (x0 ~/ 7), 5)) * _goz / 26;
      final y = -_boy(x0 + x + _tur, kat) + 3;
      _sirtCanlisi(canli, Offset(x, y), i + x0 ~/ 9, 0.7 + 0.35 * kat);
    }
  }
  c.drawPath(canli, boya);
  c.drawPath(g, boya);
  c.clipPath(g);
  // Işık yalnız yukarı bakan yüzlere düşer: sırt aşağı kaydırılınca dik
  // yanlarda kendiliğinden incelir.
  for (final (en, a) in const [
    (38.0, 0.05),
    (18.0, 0.07),
    (7.0, 0.11),
    (2.2, 0.20),
  ]) {
    c.drawPath(
      Path()..addPolygon([
        ...sirt,
        for (final p in sirt.reversed) p.translate(0, en),
      ], true),
      Paint()..color = _isik.withValues(alpha: a * const [0.6, 0.85, 1.0][kat]),
    );
  }
  // Yüzdeki çıkıntılar: kısa, eğri raflar; üstü aydınlık altı gölgeli.
  for (var i = 0; i < 46; i++) {
    final x = _hash(i + x0 ~/ 3, 51 + kat) * _goz;
    final ust = _boy(x0 + x + _tur, kat);
    final y = -ust + 18 + _hash(i, 53 + kat) * math.max(40, ust);
    final en = 16 + 44 * _hash(i, 55 + kat);
    final kab = 4 + 7 * _hash(i, 57);
    final raf = Path()
      ..moveTo(x - en / 2, y + kab * 0.6)
      ..quadraticBezierTo(x - en * 0.1, y - kab, x + en / 2, y + kab * 0.2)
      ..quadraticBezierTo(
        x + en * 0.1,
        y + kab * 1.6,
        x - en / 2,
        y + kab * 0.6,
      )
      ..close();
    c.drawPath(
      raf.shift(const Offset(0, 5)),
      Paint()..color = _golge.withValues(alpha: 0.20),
    );
    c.drawPath(
      raf,
      Paint()..color = _isik.withValues(alpha: const [0.03, 0.045, 0.05][kat]),
    );
  }
  c.restore();
}

/// Kayanın sırtında büyüyen: yelpaze, boru süngeri, top mercan, ot.
void _sirtCanlisi(Path p, Offset o, int tohum, double s) {
  final tur = _hash(tohum, 7);
  if (tur < 0.22) {
    _yelpaze(
      p,
      o,
      -math.pi / 2 + (_hash(tohum, 9) - 0.5) * 0.5,
      15 * s,
      5,
      tohum,
      2.6 * s,
    );
  } else if (tur < 0.45) {
    for (var i = 0; i < 3; i++) {
      final b = (14 + 16 * _hash(tohum * 3 + i, 13)) * s;
      p.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(o.dx + (i - 1.4) * 6.5 * s, o.dy - b, 5.6 * s, b + 6),
          Radius.circular(2.8 * s),
        ),
      );
    }
  } else if (tur < 0.68) {
    final r = (7 + 9 * _hash(tohum, 15)) * s;
    p.addOval(Rect.fromCenter(center: o, width: r * 2.4, height: r * 1.7));
  } else {
    for (var i = 0; i < 6; i++) {
      final b = (10 + 14 * _hash(tohum * 5 + i, 17)) * s;
      final x = o.dx + (i - 3) * 3.4 * s;
      final e = (i - 2.5) * 2.2 * s;
      p
        ..moveTo(x - 1.4 * s, o.dy + 4)
        ..quadraticBezierTo(x - 0.4, o.dy - b * 0.6, x + e, o.dy - b)
        ..quadraticBezierTo(x + 1.6 * s, o.dy - b * 0.5, x + 1.8 * s, o.dy + 4)
        ..close();
    }
  }
}

/// Dallanan mercan yelpazesi (kollar dolu dörtgenler).
void _yelpaze(
  Path p,
  Offset o,
  double a,
  double boy,
  int kat,
  int tohum,
  double en,
) {
  if (kat == 0) return;
  final d = Offset(math.cos(a), math.sin(a));
  final n = Offset(-d.dy, d.dx);
  final e = o + d * boy;
  p.addPolygon([
    o + n * en / 2,
    e + n * en * 0.36,
    e - n * en * 0.36,
    o - n * en / 2,
  ], true);
  for (final s in const [-1.0, 1.0]) {
    _yelpaze(
      p,
      e,
      a + s * (0.30 + _hash(tohum, kat) * 0.24),
      boy * 0.78,
      kat - 1,
      tohum * 3 + (s > 0 ? 1 : 2),
      en * 0.7,
    );
  }
}

// --------------------------------------------------------------- yosun

/// Dev yosun ormanı: seyrek kümeler hâlinde, suyun rengine karışarak.
void _orman(
  Canvas c,
  double w,
  double h,
  double off,
  double dy,
  double t,
  Color su,
  double s,
  int salt,
  double k,
) {
  final ara = 58.0 * s;
  final alt = Color.lerp(su, const Color(0xFF06191A), k * 0.95)!;
  final ust = Color.lerp(su, const Color(0xFF4A6A3C), k * 0.62)!;
  for (var i = (off / ara).floor() - 2; i * ara - off < w + ara * 2; i++) {
    // Kümeler: orman yer yer açılır, arkası görünür.
    if (math.sin(i * 0.37 + salt) + 0.5 * math.sin(i * 0.13 + salt * 2) <
        0.12) {
      continue;
    }
    if (_hash(i, salt) < 0.2) continue;
    paintYosun(
      c,
      Offset(i * ara - off + _hash(i, salt + 1) * ara * 0.7, h + 20 + dy * 0.4),
      h * (0.42 + 0.5 * _hash(i, salt + 2)) * (0.6 + 0.4 * s),
      t,
      i * 1.37 + salt,
      alt,
      ust,
      s: s,
    );
  }
}

/// Dev yosun: kıvrılarak yükselen sap, akıntıya yatan uzun yapraklar,
/// diplerinde hava keseleri. Dibi [alt], ucu [ust] renginde.
void paintYosun(
  Canvas c,
  Offset dip,
  double boy,
  double t,
  double tohum,
  Color alt,
  Color ust, {
  double s = 1,
  bool damar = false,
}) {
  final adim = 18.0 * math.max(s, 1.0);
  final n = (boy / adim).ceil().clamp(4, 24);
  Offset yer(double k) => Offset(
    dip.dx +
        (math.sin(t * 0.55 + tohum - k * 2.6) * 17 * k +
                math.sin(t * 0.21 + tohum * 1.7 + k * 1.2) * 13 * k * k +
                20 * k * k) *
            s,
    dip.dy - boy * k,
  );
  final yap = Path();
  final sap = Path()..moveTo(dip.dx, dip.dy);
  final cizgi = damar ? Path() : null;
  for (var i = 1; i <= n; i++) {
    final k = i / n;
    final p = yer(k);
    sap.lineTo(p.dx, p.dy);
    final yan = i.isEven ? 1.0 : -1.0;
    final len = (34 + 16 * _hash(i, tohum.floor() + 3)) * s * (1.05 - 0.45 * k);
    final sal = math.sin(t * 0.9 + i * 0.75 + tohum) * 0.16;
    // Yaprak yukarı ve yana uzanır, ucu akıntıyla kıvrılır.
    final a = -math.pi / 2 + yan * (0.92 - 0.42 * k) + 0.20 + sal;
    final d = Offset(math.cos(a), math.sin(a));
    final m = Offset(-d.dy, d.dx) * yan;
    final uc = p + d * len - m * len * (0.26 + sal);
    final en = 4.4 * s * (1.1 - 0.4 * k);
    final orta = p + d * len * 0.5 + m * len * 0.10;
    yap
      ..moveTo(p.dx, p.dy)
      ..quadraticBezierTo(
        orta.dx + m.dx * en,
        orta.dy + m.dy * en,
        uc.dx,
        uc.dy,
      )
      ..quadraticBezierTo(orta.dx - m.dx * en, orta.dy - m.dy * en, p.dx, p.dy)
      ..close()
      ..addOval(Rect.fromCircle(center: p + d * 3.4 * s, radius: 2.1 * s));
    cizgi
      ?..moveTo(p.dx + d.dx * 5, p.dy + d.dy * 5)
      ..quadraticBezierTo(orta.dx, orta.dy, uc.dx, uc.dy);
  }
  final sh = ui.Gradient.linear(dip, dip.translate(0, -boy), [alt, ust]);
  c.drawPath(
    sap,
    Paint()
      ..shader = sh
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6 * s,
  );
  c.drawPath(yap, Paint()..shader = sh);
  if (cizgi != null) {
    c.drawPath(
      cizgi,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = _isik.withValues(alpha: 0.16),
    );
  }
}

// ---------------------------------------------------------------- kaya

double _girinti(double u, int salt) =>
    1.7 * math.sin(u * 0.071 + salt * 1.9) +
    1.5 * math.sin(u * 0.183 + salt * 0.7) +
    1.0 * math.sin(u * 0.41 + salt * 2.3);

/// Zemin: denizin aşındırdığı kaya. Kenarları girintili, üstü yosunlu;
/// ışığın azalmasını SeaTint'in ışık haritası verir.
void paintAkAnaTile(Canvas c, Level lv, int col, int row, double x, double y) {
  const t = kTile;
  final top = row > 0 && !lv.solid(col, row - 1);
  final alt = row + 1 < lv.height && !lv.solid(col, row + 1);
  final sol = !lv.solid(col - 1, row), sag = !lv.solid(col + 1, row);
  final seed = col * 7919 + row * 104729;
  // Gövde: açık yanlar taşar, köşeler yuvarlanır.
  final g = Path();
  final noktalar = <Offset>[];
  double ustY(double wx) => top ? y + 0.6 + _girinti(wx, 1) * 0.35 : y - 0.6;
  double altY(double wx) =>
      alt ? y + t + 2.5 + _girinti(wx, 2) * 1.5 : y + t + 0.6;
  double solX(double wy) => sol ? x - 1.5 + _girinti(wy, 3) * 0.9 : x - 0.6;
  double sagX(double wy) =>
      sag ? x + t + 1.5 + _girinti(wy, 4) * 0.9 : x + t + 0.6;
  for (var i = 0; i <= 8; i++) {
    final wx = x + t * i / 8;
    var yy = ustY(wx);
    if (top && sol && i < 2) yy += (2 - i) * 2.6;
    if (top && sag && i > 6) yy += (i - 6) * 2.6;
    noktalar.add(Offset(i == 0 ? solX(yy) : (i == 8 ? sagX(yy) : wx), yy));
  }
  for (var i = 1; i < 8; i++) {
    noktalar.add(Offset(sagX(y + t * i / 8), y + t * i / 8));
  }
  for (var i = 8; i >= 0; i--) {
    final wx = x + t * i / 8;
    var yy = altY(wx);
    if (alt && sol && i < 2) yy -= (2 - i) * 3;
    if (alt && sag && i > 6) yy -= (i - 6) * 3;
    noktalar.add(Offset(i == 0 ? solX(yy) : (i == 8 ? sagX(yy) : wx), yy));
  }
  for (var i = 7; i > 0; i--) {
    noktalar.add(Offset(solX(y + t * i / 8), y + t * i / 8));
  }
  g.addPolygon(noktalar, true);
  final leke = _hash(col ~/ 3 + (row ~/ 2) * 57, 3);
  c.drawPath(
    g,
    Paint()
      ..color = Color.lerp(
        const Color(0xFF2B4648),
        const Color(0xFF3A5450),
        leke,
      )!,
  );
  c.save();
  c.clipPath(g);
  // İri kaya parçaları: karodan karoya süren eğri yarıklar.
  final yarik = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.6
    ..color = const Color(0xFF0C1E22).withValues(alpha: 0.55);
  final isikli = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1
    ..color = _isik.withValues(alpha: 0.13);
  const gap = 21.0;
  for (var n = ((y - 12) / gap).floor(); n * gap < y + t + 12; n++) {
    double ly(double wx) =>
        n * gap +
        math.sin(wx * 0.021 + n * 1.7) * 7 +
        math.sin(wx * 0.09 + n) * 2;
    final yol = Path();
    var acik = false;
    for (var dx = -2.0; dx <= t + 2; dx += 4) {
      final wx = x + dx;
      if (math.sin(wx * 0.033 + n * 2.1) < -0.35) {
        acik = false;
        continue;
      }
      acik ? yol.lineTo(wx, ly(wx)) : yol.moveTo(wx, ly(wx));
      acik = true;
    }
    c.drawPath(yol, yarik);
    c.drawPath(yol.shift(const Offset(0, 1.6)), isikli);
  }
  for (var i = 0; i < 5; i++) {
    final o = Offset(x + _hash(seed, 30 + i) * t, y + _hash(seed, 36 + i) * t);
    final r = 3 + 8 * _hash(seed, 42 + i);
    c.drawOval(
      Rect.fromCenter(center: o, width: r * 2, height: r * 1.3),
      Paint()
        ..color = (i.isEven ? const Color(0xFF16302F) : const Color(0xFF55766A))
            .withValues(alpha: 0.20),
    );
  }
  // Üstten vuran ışık birkaç karo içeri işler.
  var derin = 0;
  while (derin < 3 && row - derin - 1 >= 0 && lv.solid(col, row - derin - 1)) {
    derin++;
  }
  if (derin < 3) {
    c.drawRect(
      Rect.fromLTWH(x - 8, y - 4, t + 16, t + 14),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, y - derin * t),
          Offset(0, y - derin * t + 3 * t),
          [_isik.withValues(alpha: 0.30), _isik.withValues(alpha: 0)],
        ),
    );
  }
  c.restore();
  if (alt) _sarkan(c, x, y + t + 2, seed);
  if (top) _ustOrtu(c, x, ustY, seed);
}

/// Kayanın altından sarkan yosun lifleri.
void _sarkan(Canvas c, double x, double y, int seed) {
  for (var i = 0; i < 3; i++) {
    if (_hash(seed, 60 + i) < 0.45) continue;
    final sx = x + 4 + _hash(seed, 63 + i) * (kTile - 8);
    final b = 8 + 20 * _hash(seed, 66 + i);
    final e = (_hash(seed, 69 + i) - 0.5) * 9;
    c.drawPath(
      Path()
        ..moveTo(sx - 1.8, y - 3)
        ..quadraticBezierTo(sx + e, y + b * 0.5, sx + e * 0.4, y + b)
        ..quadraticBezierTo(sx + e + 2, y + b * 0.4, sx + 1.8, y - 3)
        ..close(),
      Paint()..color = const Color(0xFF1C3A34),
    );
  }
}

const _otlar = [
  Color(0xFF3E5E3A),
  Color(0xFF2E5648),
  Color(0xFF5A5A34),
  Color(0xFF6A4A3E),
];

/// Kayanın üstü: kum ve yosun halısı, ot tutamları; arada mercan, sünger,
/// deniz yıldızı.
void _ustOrtu(Canvas c, double x, double Function(double) ustY, int seed) {
  const t = kTile;
  final hali = Path()..moveTo(x - 1, ustY(x) + 5);
  for (var i = 0; i <= 8; i++) {
    final wx = x + t * i / 8;
    hali.lineTo(i == 8 ? wx + 0.6 : wx, ustY(wx) - 1.4);
  }
  for (var i = 8; i >= 0; i--) {
    final wx = x + t * i / 8;
    hali.lineTo(wx, ustY(wx) + 5 + 3 * math.sin(wx * 0.31));
  }
  hali.close();
  c.drawPath(
    hali,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, ustY(x) - 2),
        Offset(0, ustY(x) + 9),
        const [Color(0xFF9CC0A0), Color(0xFF3C5C4C)],
      ),
  );
  for (var i = 0; i < 7; i++) {
    final wx = x + (i + _hash(seed, 80 + i)) * t / 7;
    final b = 4 + 9 * _hash(seed, 90 + i);
    final e = (_hash(seed, 100 + i) - 0.35) * 7;
    final yy = ustY(wx);
    c.drawPath(
      Path()
        ..moveTo(wx - 1.5, yy + 2)
        ..quadraticBezierTo(wx - 0.5, yy - b * 0.6, wx + e, yy - b)
        ..quadraticBezierTo(wx + 1.6, yy - b * 0.4, wx + 1.7, yy + 2)
        ..close(),
      Paint()..color = _otlar[(_hash(seed, 110 + i) * 4).floor()],
    );
  }
  final ne = _hash(seed, 120);
  final o = Offset(x + 6 + _hash(seed, 121) * (t - 12), 0);
  final yer = Offset(o.dx, ustY(o.dx) + 2);
  if (ne < 0.09) {
    final p = Path();
    _yelpaze(
      p,
      yer,
      -math.pi / 2 + (_hash(seed, 122) - 0.5) * 0.4,
      8,
      5,
      seed % 977,
      2.2,
    );
    c.drawPath(p, Paint()..color = const Color(0xFF9A4A4C));
  } else if (ne < 0.18) {
    for (var i = 0; i < 4; i++) {
      final b = 8 + 13 * _hash(seed, 124 + i);
      final r = Rect.fromLTWH(yer.dx + (i - 2) * 5.6, yer.dy - b, 5, b + 2);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(2.4)),
        Paint()
          ..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [
            Color(0xFFC69A56),
            Color(0xFF6A4A34),
          ]),
      );
      c.drawOval(
        Rect.fromCenter(
          center: r.topCenter.translate(0, 1.6),
          width: 3,
          height: 1.7,
        ),
        Paint()..color = const Color(0xFF3A2418),
      );
    }
  } else if (ne < 0.26) {
    final r = 8.0 + 5 * _hash(seed, 129);
    final kup = Path()
      ..addArc(
        Rect.fromCenter(center: yer, width: r * 2.5, height: r * 2),
        math.pi,
        math.pi,
      )
      ..close();
    c.drawPath(
      kup,
      Paint()
        ..shader = ui.Gradient.linear(yer.translate(0, -r), yer, const [
          Color(0xFF9A8A9C),
          Color(0xFF463E54),
        ]),
    );
    c.save();
    c.clipPath(kup);
    final iz = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x66281E34);
    for (var k = 1; k < 5; k++) {
      c.drawOval(
        Rect.fromCenter(center: yer, width: r * 0.55 * k, height: r * 0.46 * k),
        iz,
      );
    }
    c.restore();
  } else if (ne < 0.31) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5 + 0.3;
      final r = i.isEven ? 6.0 : 2.3;
      final q =
          yer.translate(0, 4) + Offset(math.cos(a) * r, math.sin(a) * r * 0.7);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    p.close();
    c.drawPath(p, Paint()..color = const Color(0xFFC0673E));
  }
}
