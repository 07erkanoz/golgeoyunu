part of 'perde.dart';

// Kaf perdesi: zümrüt dağ, dünyayı saran halka, Hüdhüd'ün kuşları, yedi
// vadi, Simurg'un üç tüyü. Galata ve Gökyolu ile aynı üslup.

void _kafPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  void sahne(double k, void Function() ciz) {
    final a = _gA(u, k);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _fYukselis(c, time, u));
  sahne(1, () => _fYuzuk(c, time, u));
  sahne(2, () => _fSuru(c, time, u));
  sahne(3, () => _fVadiler(c, time, u));
  sahne(4, () => _fTuyler(c, time, u));
}

// ------------------------------------------------------------- zümrüt

/// Zümrüt kristal: üç yüzü ve yontulmuş ucu görünen altıgen direk. Dibi
/// orijinde. [uzak] 0-1 arası göğün rengine karışır.
void _fKristal(
  Canvas c,
  double x,
  double h,
  double w,
  double yat, {
  double uzak = 0,
  double isik = 0.5,
}) {
  Offset n(double fx, double fy) => Offset(x + fx * w + yat * fy, -h * fy);
  final a0 = n(-1, 0), a1 = n(-0.34, 0), a2 = n(0.44, 0), a3 = n(1, 0);
  final b0 = n(-0.94, 0.68), b1 = n(-0.30, 0.80);
  final b2 = n(0.42, 0.75), b3 = n(0.92, 0.62);
  final t = n(0.05, 1);
  const gok = Color(0xFFC98A52);
  Color r(int v, double p) => Color.lerp(
    Color.lerp(Color(v), const Color(0xFFB4E8B0), p)!,
    gok,
    uzak * 0.72,
  )!;
  void yuz(List<Offset> q, Color ust, Color alt) {
    final p = Path()..addPolygon(q, true);
    c.drawPath(
      p,
      Paint()..shader = ui.Gradient.linear(t, Offset(x, 0), [ust, alt]),
    );
    c.drawPath(
      p,
      _stroke(Paint()..color = r(0xFF0C2A22, 0).withValues(alpha: 0.75), 0.9)
        ..strokeJoin = StrokeJoin.round,
    );
  }

  yuz([a0, b0, b1, a1], r(0xFF2F6E56, 0.10 + 0.2 * isik), r(0xFF143A30, 0));
  yuz([a1, b1, b2, a2], r(0xFF3E8A68, 0.18 + 0.3 * isik), r(0xFF1B4A3A, 0));
  yuz([a2, b2, b3, a3], r(0xFF1C4A3C, 0.02), r(0xFF0D2822, 0));
  yuz([b0, t, b1], r(0xFF4E9E78, 0.30 + 0.3 * isik), r(0xFF2F6E56, 0.1));
  yuz([b1, t, b2], r(0xFF62B48A, 0.42 + 0.35 * isik), r(0xFF3E8A68, 0.2));
  yuz([b2, t, b3], r(0xFF2A6450, 0.08), r(0xFF1C4A3C, 0));
  // İçinden geçen ışık ve damarlar.
  c.drawLine(
    Offset.lerp(a1, b1, 0.25)!,
    b1,
    _stroke(
      Paint()
        ..color = const Color(0xFFE4FFD8).withValues(alpha: 0.5 - 0.3 * uzak),
      1.1,
    ),
  );
  for (var i = 0; i < 3; i++) {
    final q = 0.2 + i * 0.2;
    c.drawLine(
      n(-0.24 + 0.1 * i, q),
      n(0.10 + 0.08 * i, q + 0.12),
      _stroke(
        Paint()
          ..color = const Color(0xFFD8FFD0)
              .withValues(alpha: 0.16 * (1 - uzak)),
        0.8,
      ),
    );
  }
}

/// Kaf Dağı'nın bütünü: arkadan öne sıra sıra kristaller; 760 x 330.
void _fKafCiz(Canvas c, double uzak) {
  double h(int i) {
    final v = math.sin(i * 57.3 + 11.1) * 43758.5453;
    return v - v.floorToDouble();
  }

  // Doruğa doğru yükselen zarf.
  double zarf(double x) {
    final t = (x / 340).abs();
    return math.max(0.0, 1 - math.pow(t, 1.25).toDouble());
  }

  for (final (kat, n, boy, en, uz) in const [
    (0, 11, 1.0, 40.0, 0.42),
    (1, 14, 0.72, 34.0, 0.2),
    (2, 19, 0.42, 27.0, 0.0),
  ]) {
    final sira = [for (var i = 0; i < n; i++) i]
      ..sort((a, b) {
        double u(int i) => ((i + 0.5) / n - 0.5).abs();
        return kat == 0 ? u(b).compareTo(u(a)) : (a.isEven ? -1 : 1);
      });
    for (final i in sira) {
      final x =
          ((i + 0.5) / n - 0.5) * (620 + kat * 60) +
          16 * (h(i + kat * 31) - 0.5);
      final b =
          326 * boy * zarf(x) * (0.74 + 0.36 * h(i * 3 + kat)) +
          18 +
          14 * h(i + 5);
      _fKristal(
        c,
        x,
        b,
        en * (0.72 + 0.5 * h(i * 7 + kat)),
        x * 0.05 + 12 * (h(i + 17) - 0.5),
        uzak: (uz + uzak).clamp(0.0, 1.0),
        isik: h(i * 5 + 2),
      );
    }
  }
}

/// [dip] dağın orta altı.
void _fKaf(
  Canvas c,
  Offset dip,
  double s,
  double time, {
  double uzak = 0,
  double hale = 1,
}) {
  final m = dip.translate(0, -170 * s);
  c.drawCircle(
    m,
    330 * s,
    Paint()
      ..shader = ui.Gradient.radial(m, 330 * s, [
        const Color(0xFFD8F0B8).withValues(alpha: 0.45 * hale),
        const Color(0x00D8F0B8),
      ]),
  );
  c.save();
  c.translate(dip.dx, dip.dy);
  c.scale(s);
  c.drawPicture(_sakli('kaf $uzak', (c) => _fKafCiz(c, uzak)));
  // Yüzeylerde gezinen parıltılar.
  for (var i = 0; i < 9; i++) {
    final k = (time * 0.33 + i * 0.37) % 1;
    final g = math.pow(math.sin(math.pi * k), 6).toDouble();
    if (g < 0.03) continue;
    final x = ((i * 83) % 460) - 230.0;
    final y = -(40 + (i * 61 % 170)) * (1 - (x / 340).abs());
    _fPirilti(c, Offset(x, y), 9 * g, 0.9 * g);
  }
  c.restore();
}

/// Dört kollu parıltı.
void _fPirilti(Canvas c, Offset o, double r, double a) {
  final p = Path()..moveTo(o.dx, o.dy - r);
  for (var i = 1; i <= 8; i++) {
    final q = -math.pi / 2 + i * math.pi / 4;
    final b = i.isEven ? r : r * 0.16;
    p.lineTo(o.dx + math.cos(q) * b, o.dy + math.sin(q) * b);
  }
  c.drawPath(p..close(), _hole(a));
}

// ------------------------------------------------------------- kuşlar

const _fRenkler = [
  (Color(0xFF2F7A80), Color(0xFFE0B050)),
  (Color(0xFFB4452A), Color(0xFF3A2418)),
  (Color(0xFFD09030), Color(0xFF7A2A20)),
  (Color(0xFFD8B888), Color(0xFF5A3A28)),
  (Color(0xFF4A7A48), Color(0xFFB4452A)),
];

/// Yandan uçan boyalı kuş; [f] kanat evresi (dönüş). Boyu ~30.
void _fKus(
  Canvas c,
  Offset at,
  double s,
  double f,
  int tur, {
  double yat = 0,
  (Color, Color)? renk,
  double nur = 0,
}) {
  final (g, k) = renk ?? _fRenkler[tur % _fRenkler.length];
  final el = _Deri(c, 1, nur);
  final v = math.sin(f);
  c.save();
  c.translate(at.dx, at.dy + 1.8 * s * math.cos(f));
  c.scale(s);
  c.rotate(yat);
  void kanat(double boy) => el._deri(
    Path()
      ..moveTo(4, -1)
      ..cubicTo(1, -8 * v * boy, -6, -17 * v * boy, -13, -19 * v * boy + 2)
      ..cubicTo(-9, -8 * v * boy + 2, -8, -2, -6, 1)
      ..close(),
    k,
    kontur: 0.8,
  );
  kanat(0.8);
  el._deri(
    Path()
      ..moveTo(-9, -1)
      ..lineTo(-20 - (tur % 3) * 4, -3)
      ..lineTo(-19 - (tur % 3) * 4, 2)
      ..lineTo(-9, 3)
      ..close(),
    k,
    kontur: 0.8,
  );
  el._deri(
    Path()
      ..moveTo(-11, 0)
      ..cubicTo(-6, -6, 4, -6, 9, -5)
      ..cubicTo(13, -7, 17, -4, 16, -1)
      ..cubicTo(13, 4, 2, 8, -11, 0)
      ..close(),
    g,
    kontur: 0.8,
  );
  c.drawPath(
    Path()
      ..moveTo(15.4, -3.4)
      ..lineTo(21, -1.4)
      ..lineTo(15.4, -0.6)
      ..close(),
    Paint()..color = _Deri._kontur,
  );
  c.drawCircle(const Offset(12, -3), 0.9, Paint()..color = _Deri._isik);
  kanat(1);
  c.restore();
}

/// Simurg'un tüyü: kökü orijinde, [b] boyunda, ucu gözlü.
void _fTuy(Canvas c, double b, double en, Color r0, Color r1, {double g = 1}) {
  final p = Path()
    ..moveTo(0, -en * 0.16)
    ..cubicTo(b * 0.35, -en * 0.55, b * 0.72, -en * 0.95, b * 0.92, -en * 0.5)
    ..quadraticBezierTo(b * 1.04, 0, b * 0.92, en * 0.5)
    ..cubicTo(b * 0.72, en * 0.95, b * 0.35, en * 0.55, 0, en * 0.16)
    ..close();
  c.drawPath(
    p,
    Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(b, 0), [r0, r1]),
  );
  c.drawPath(p, _stroke(Paint()..color = const Color(0xFF2A1208), 0.9));
  c.drawLine(
    Offset.zero,
    Offset(b * 0.9, 0),
    _stroke(Paint()..color = _Deri._isik.withValues(alpha: 0.6), 0.8),
  );
  if (g > 0) {
    final m = Offset(b * 0.84, 0);
    for (final (k, r) in const [
      (0.46, Color(0xFFE8B850)),
      (0.31, Color(0xFF1E5A60)),
      (0.15, Color(0xFFFFF0C0)),
    ]) {
      c.drawOval(
        Rect.fromCenter(center: m, width: en * k * 2.3, height: en * k * 1.7),
        Paint()..color = r,
      );
    }
  }
}

/// Simurg: açılmış dev kanatlar, uzun gözlü kuyruk, ışıklı sorguç. Göğsü
/// orijinde, kanat açıklığı ~300; başı sağa bakar.
void _fSimurg(Canvas c, Offset at, double s, double time, {double kanat = 1}) {
  final cirp = math.sin(time * 1.7);
  const kizil = Color(0xFF8E2A1C), altin = Color(0xFFD08A30);
  const petrol = Color(0xFF1F5258), koyu = Color(0xFF5A1A12);
  c.save();
  c.translate(at.dx, at.dy - 5 * cirp);
  c.scale(s);
  const h = Offset.zero;
  c.drawCircle(
    h,
    170,
    Paint()
      ..shader = ui.Gradient.radial(h, 170, [
        const Color(0xFFFFE6A8).withValues(alpha: 0.6),
        const Color(0x00FFE6A8),
      ]),
  );
  // Kuyruk: aşağıda dalgalanan beş uzun tüy.
  for (final i in const [0, 4, 1, 3, 2]) {
    final o = i - 2;
    c.save();
    c.translate(o * 3.0, 24);
    c.rotate(math.pi / 2 - o * 0.23 + 0.07 * math.sin(time * 1.5 + i * 0.9));
    _fTuy(
      c,
      112.0 - o.abs() * 13,
      15,
      i.isEven ? koyu : petrol,
      i.isEven ? altin : const Color(0xFF3E8A80),
    );
    c.restore();
  }
  for (final yan in const [-1.0, 1.0]) {
    c.save();
    c.scale(yan, 1);
    c.translate(10, -8);
    c.rotate((-0.10 - 0.24 * cirp) * kanat + 0.9 * (1 - kanat));
    // Uçma tüyleri, sonra örtü tüyleri.
    for (var i = 11; i >= 0; i--) {
      final t = i / 11;
      c.save();
      c.translate(8 + 46 * (1 - t), -9 * (1 - t));
      c.rotate(-0.62 + 1.62 * t - 0.14 * cirp * (1 - t));
      _fTuy(
        c,
        104 - 46 * t,
        15,
        Color.lerp(kizil, koyu, i.isEven ? 0 : 0.5)!,
        Color.lerp(altin, kizil, t * 0.55)!,
        g: i % 3 == 1 ? 1 : 0,
      );
      c.restore();
    }
    for (var i = 7; i >= 0; i--) {
      final t = i / 7;
      c.save();
      c.translate(4 + 40 * (1 - t), -8 * (1 - t));
      c.rotate(-0.50 + 1.5 * t - 0.08 * cirp * (1 - t));
      _fTuy(
        c,
        50 - 14 * t,
        11,
        const Color(0xFF143E44),
        i.isEven ? const Color(0xFF3E8A80) : petrol,
        g: 0,
      );
      c.restore();
    }
    c.restore();
  }
  final el = _Deri(c, 1);
  // Gövde ve göğüs pulları.
  el._deri(
    Path()
      ..moveTo(-12, -22)
      ..cubicTo(-22, -4, -16, 24, 0, 34)
      ..cubicTo(16, 24, 22, -4, 12, -22)
      ..close(),
    const Color(0xFFD06A34),
  );
  for (var j = 0; j < 5; j++) {
    for (var i = 0; i < 4 - (j ~/ 2); i++) {
      final n = 4 - (j ~/ 2);
      c.drawArc(
        Rect.fromCenter(
          center: Offset((i - (n - 1) / 2) * 7.6, -12 + j * 7.6),
          width: 7.4,
          height: 8,
        ),
        0.2,
        math.pi - 0.4,
        false,
        _stroke(Paint()..color = _Deri._isik.withValues(alpha: 0.65), 1),
      );
    }
  }
  // Boyun, baş, sorguç.
  c.save();
  c.translate(0, -20);
  c.rotate(0.05 * math.sin(time * 1.1));
  for (var i = 0; i < 5; i++) {
    c.save();
    c.translate(3, -29);
    c.rotate(-2.75 + i * 0.27 + 0.07 * math.sin(time * 2.2 + i));
    _fTuy(c, 27.0 - (i - 2).abs() * 3, 6.5, kizil, altin);
    c.restore();
  }
  el._deri(
    Path()
      ..moveTo(-9, 4)
      ..cubicTo(-10, -12, -6, -30, 6, -31)
      ..cubicTo(15, -31, 18, -24, 16, -19)
      ..cubicTo(11, -14, 9, -6, 10, 4)
      ..close(),
    const Color(0xFFD06A34),
  );
  el._deri(
    Path()
      ..moveTo(14, -28)
      ..cubicTo(23, -29, 28, -24, 26, -15)
      ..cubicTo(23, -19, 19, -19, 15, -19)
      ..close(),
    const Color(0xFFE8B850),
    kontur: 0.9,
  );
  c.drawCircle(const Offset(10, -24), 2.6, Paint()..color = _Deri._isik);
  c.drawCircle(const Offset(10.7, -24), 1.4, Paint()..color = _Deri._kontur);
  c.restore();
  c.restore();
}

// ------------------------------------------------------------------ 0

/// "Önlerinde zümrüt kayalardan bir dağ yükseldi. Dünya orada bitiyordu."
void _fYukselis(Canvas c, double time, double u) {
  final ac = _gEase(_span(u, 0.04, 0.62));
  final kam = _span(u, 0, 1);
  _gKamera(c, 1 + 0.05 * kam, const Offset(480, 200), () {
    _kBulutlar(c, 76, 150, 0.03, time * 3, tohum: 3, ara: 2.1);
    _fKaf(c, Offset(498, 520 - 164 * ac), 0.98, time, hale: ac);
    _gSis(c, 230, 372, 0.8);
    _kBulutlar(c, 322, 210, 0.3, time * 5, tohum: 2, ara: 0.9);
    // Perde gibi iki yana çekilen bulutlar.
    for (final (i, (x, y, w, d)) in const [
      (300.0, 210.0, 330.0, 0.30),
      (560.0, 190.0, 360.0, 0.34),
      (430.0, 270.0, 430.0, 0.52),
      (650.0, 290.0, 400.0, 0.62),
      (190.0, 300.0, 380.0, 0.66),
    ].indexed) {
      final yon = x < 460 ? -1.0 : 1.0;
      _kBulut(
        c,
        Offset(x + yon * (560 + 60 * i) * ac * ac, y + 40 * ac),
        w,
        d,
        tohum: 50 + i,
      );
    }
    _kDeniz(c, time, 366, hiz: 5, t: 2);
    final tit = math.sin(time * 21) * 0.02;
    _wingedSaye(
      c,
      Offset(150 + 26 * ac, 246 + 5 * math.sin(time * 1.6)),
      1.65,
      time * 1.0,
      1,
      spread: 0.42,
      flap: 0.30,
      rot: 0.03 + tit * 0.4,
    );
    c.save();
    c.translate(296 + 20 * ac, 150 + 7 * math.sin(time * 1.3));
    c.rotate(0.08);
    _kHudhud(
      c,
      const Offset(0, 22),
      1.55,
      time,
      tac: 0.3 + 0.7 * _span(u, 0.55, 0.7),
      kanat: 1.15 + 0.85 * math.sin(time * 11),
      ucus: true,
    );
    c.restore();
  });
}

// ------------------------------------------------------------------ 1

/// "Kaf, dünyayı bir yüzük gibi sarar… Tepesinde Simurg."
void _fYuzuk(Canvas c, double time, double u) {
  const m = Offset(448, 262);
  const rx = 214.0, ry = 70.0;
  final halka = _span(u, 1.04, 1.44);
  _kBulutlar(c, 70, 150, 0.03, time * 3, tohum: 6, ara: 2.2);
  // Halkanın ötesi: ne gece ne gündüz; yalnız alacakaranlık.
  c.drawCircle(
    m,
    330,
    Paint()
      ..shader = ui.Gradient.radial(m, 330, [
        const Color(0xFFD8F0B8).withValues(alpha: 0.32 * halka),
        const Color(0x00D8F0B8),
      ]),
  );
  void daglar(bool arka) {
    const n = 34;
    for (var i = 0; i < n; i++) {
      final q = -math.pi / 2 + (i + 0.5) / n * 2 * math.pi;
      if ((math.sin(q) < 0) != arka) continue;
      final up = _gEase(((halka * (n + 6) - i) / 6).clamp(0.0, 1.0));
      if (up <= 0) continue;
      final o = m + Offset(math.cos(q) * rx, math.sin(q) * ry);
      final h = 40.0 + (i * 37 % 26);
      c.save();
      c.translate(o.dx, o.dy + 4);
      c.scale(1, up);
      c.drawPicture(
        _sakli('halka $i', (c) {
          _fKristal(c, -8, h * 0.62, 9, -3, uzak: arka ? 0.4 : 0.05);
          _fKristal(c, 9, h * 0.72, 10, 3, uzak: arka ? 0.4 : 0.05);
          _fKristal(c, 0, h, 12, 0, uzak: arka ? 0.34 : 0);
        }),
      );
      c.restore();
    }
  }

  // Halkanın kayalık tabanı.
  if (halka > 0) {
    for (final (d, r) in const [
      (13.0, Color(0xFF0A1E19)),
      (6.0, Color(0xFF1C463A)),
    ]) {
      c.drawOval(
        Rect.fromCenter(
          center: m.translate(0, d),
          width: 2 * rx + 40,
          height: 2 * ry + 22,
        ),
        Paint()..color = r.withValues(alpha: _span(u, 1.04, 1.14)),
      );
    }
  }
  daglar(true);
  // Dünya: yaldızlı bir tepsi gibi; denizler, karalar, kentler.
  c.drawPicture(_sakli('dunya', (c) => _fDunya(c, m, rx - 14, ry - 6)));
  // Güneş ile ay tepsinin üstünde kovalaşır; halkadan öteye geçmez.
  for (final (faz, ay) in const [(0.0, false), (math.pi, true)]) {
    final q = time * 0.42 + faz;
    final o = m + Offset(math.cos(q) * (rx - 62), -58 - 26 * math.sin(q));
    final g = 0.55 + 0.45 * math.sin(q);
    if (ay) {
      c.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: o, radius: 9)),
          Path()..addOval(
            Rect.fromCircle(center: o + const Offset(4.4, -2), radius: 8),
          ),
        ),
        _hole(0.35 + 0.6 * g),
      );
    } else {
      c.drawCircle(o, 8, Paint()..color = const Color(0xFFF7C45C));
      for (var i = 0; i < 12; i++) {
        final r = i * math.pi / 6 + time * 0.2;
        c.drawLine(
          o + Offset(math.cos(r), math.sin(r)) * 10.5,
          o + Offset(math.cos(r), math.sin(r)) * 14,
          _stroke(Paint()..color = const Color(0xFFD98A2A), 1.4),
        );
      }
    }
  }
  daglar(false);
  // Simurg iner, halkanın tepesinde kanat açar.
  final sim = _gEase(_span(u, 1.43, 1.66));
  if (sim > 0) {
    _fSimurg(
      c,
      Offset(m.dx + 6, -90 + 208 * sim),
      0.74,
      time,
      kanat: 0.4 + 0.6 * sim,
    );
  }
  _kDeniz(c, time, 380, hiz: 4, t: 1);
  _kBulut(c, const Offset(96, 372), 330, 0.9, tohum: 41);
  _kHudhud(
    c,
    const Offset(98, 318),
    2.2,
    time,
    tac: 0.5 + 0.5 * _span(u, 1.45, 1.6),
    soz: _span(u, 1.06, 1.1) * (1 - _span(u, 1.92, 1.95)),
  );
}

void _fDunya(Canvas c, Offset m, double rx, double ry) {
  Rect e(double k, [double dy = 0]) => Rect.fromCenter(
    center: m.translate(0, dy),
    width: 2 * rx * k,
    height: 2 * ry * k,
  );
  c.drawOval(e(1.02, 9), Paint()..color = const Color(0xFF4A2010));
  c.drawOval(
    e(1),
    Paint()
      ..shader = ui.Gradient.radial(
        m,
        rx,
        [
          const Color(0xFF6FA095),
          const Color(0xFF3F6E6C),
          const Color(0xFF254A4C),
        ],
        const [0, 0.7, 1],
      ),
  );
  c.save();
  c.clipPath(Path()..addOval(e(1)));
  for (var i = 0; i < 26; i++) {
    final x = m.dx - rx + (i * 73 % (2 * rx).round());
    final y = m.dy - ry + (i * 41 % (2 * ry).round());
    c.drawArc(
      Rect.fromLTWH(x, y, 14, 5),
      math.pi,
      math.pi,
      false,
      _aOyma(0.35, 1),
    );
  }
  void kara(List<Offset> q) {
    final p = Path();
    for (var i = 0; i < q.length; i++) {
      final a = q[i], b = q[(i + 1) % q.length];
      final o = (a + b) / 2;
      i == 0 ? p.moveTo(o.dx, o.dy) : null;
      final n = q[(i + 2) % q.length];
      final s = (b + n) / 2;
      p.quadraticBezierTo(b.dx, b.dy, s.dx, s.dy);
    }
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, m.dy - ry),
          Offset(0, m.dy + ry),
          [const Color(0xFFD8A868), const Color(0xFF9A6434)],
        ),
    );
    c.drawPath(p, _stroke(Paint()..color = const Color(0xFF4A2010), 1.2));
  }

  Offset o(double x, double y) => m + Offset(x * rx, y * ry);
  kara([
    o(-0.8, -0.1),
    o(-0.5, -0.62),
    o(-0.1, -0.5),
    o(-0.2, -0.05),
    o(-0.42, 0.2),
    o(-0.7, 0.32),
  ]);
  kara([
    o(0.02, -0.42),
    o(0.4, -0.72),
    o(0.82, -0.3),
    o(0.7, 0.18),
    o(0.36, 0.1),
    o(0.2, -0.12),
  ]);
  kara([
    o(-0.3, 0.42),
    o(0.02, 0.16),
    o(0.42, 0.36),
    o(0.3, 0.78),
    o(-0.12, 0.84),
  ]);
  c.restore();
  // Karaların üstünde küçük kentler, ağaçlar.
  for (final (x, y) in const [(-0.5, -0.2), (0.45, -0.24), (0.08, 0.55)]) {
    final p = o(x, y);
    _aKubbeCiz(c, p.dx, p.dy, 12, 1);
    for (final d in const [-16.0, 16.0]) {
      c.drawRect(Rect.fromLTWH(p.dx + d - 1, p.dy - 22, 2, 22), _ink(1));
    }
  }
  for (final (x, y) in const [
    (-0.28, -0.3),
    (-0.62, 0.12),
    (0.64, -0.02),
    (0.26, -0.42),
    (-0.1, 0.62),
    (0.26, 0.6),
  ]) {
    final p = o(x, y);
    c.drawOval(
      Rect.fromCenter(center: p.translate(0, -6), width: 5, height: 13),
      Paint()..color = const Color(0xFF2F4A2C),
    );
  }
  c.drawOval(e(1), _aOyma(0.7, 1.4));
}

// ------------------------------------------------------------------ 2

/// "Bütün kuşlar Simurg'u bulmak için yola düştü. Yolu onlara ben
/// gösterdim."
void _fSuru(Canvas c, double time, double u) {
  final k = _span(u, 2, 3);
  _gSehir(c, 372, 0.12, dx: -40 * k, tohum: 4);
  _kBulutlar(c, 84, 160, 0.04, time * 12, tohum: 7, ara: 1.8);
  _kBulutlar(c, 196, 210, 0.16, time * 20, tohum: 4, ara: 1.7);
  _kDeniz(c, time, 348, hiz: 20, t: 4);
  _kRuzgar(c, time, 0.4, 0.8);
  final gel = 1 - math.pow(1 - _span(u, 2.0, 2.2), 2).toDouble();
  final bas = Offset(560 - 120 * (1 - gel), 168 + 12 * math.sin(time * 1.1));
  // Kuş kolu: önderin ardında iki kanat, uzaktakiler küçük.
  for (final (uz, n, s, dy) in const [
    (0.0, 13, 0.62, -74.0),
    (1.0, 12, 1.02, 62.0),
    (2.0, 9, 1.55, 128.0),
  ]) {
    for (var i = n - 1; i >= 0; i--) {
      final d = 70 + i * 46.0 * (0.72 + 0.34 * s);
      final p =
          bas +
          Offset(
            -d - 420 * (1 - gel) + 9 * math.sin(time * 1.2 + i * 1.7 + uz),
            dy * (0.35 + i * 0.075) + 8 * math.sin(time * 1.5 + i * 2.3 + uz),
          );
      if (p.dx < -50) continue;
      _fKus(
        c,
        p,
        s * (0.9 + 0.14 * (i % 3)),
        time * (9.5 - 2 * s + (i % 4) * 0.7) + i * 1.9,
        (i * 3 + uz.toInt()),
        yat: -0.05 + 0.04 * math.sin(time + i),
      );
    }
  }
  // Gururla kabarır: ardında Süleyman'ın mührü ışır.
  final gurur = _gEase(_span(u, 2.44, 2.62));
  final o = bas + const Offset(22, -30);
  if (gurur > 0) {
    c.drawCircle(
      o,
      92,
      Paint()
        ..shader = ui.Gradient.radial(o, 92, [
          const Color(0xFFFFEDBE).withValues(alpha: 0.7 * gurur),
          const Color(0x00FFEDBE),
        ]),
    );
    final r = 60 * (0.7 + 0.3 * gurur);
    for (final d in const [0.0, math.pi]) {
      final p = Path();
      for (var i = 0; i < 3; i++) {
        final q = -math.pi / 2 + d + i * 2 * math.pi / 3 + time * 0.08;
        final v = o + Offset(math.cos(q), math.sin(q)) * r;
        i == 0 ? p.moveTo(v.dx, v.dy) : p.lineTo(v.dx, v.dy);
      }
      c.drawPath(p..close(), _stroke(_hole(0.8 * gurur), 2.2));
    }
    c.drawCircle(o, r, _stroke(_hole(0.6 * gurur), 1.6));
    c.drawCircle(o, r + 6, _stroke(_hole(0.35 * gurur), 1));
  }
  c.save();
  c.translate(bas.dx, bas.dy);
  c.rotate(-0.05 - 0.06 * gurur);
  _kHudhud(
    c,
    const Offset(0, 46),
    2.7,
    time,
    tac: 0.25 + 0.95 * gurur,
    kanat: 1.12 + 0.82 * math.sin(time * 9),
    ucus: true,
  );
  c.restore();
}

// ------------------------------------------------------------------ 3

const _fVadiW = 330.0;

/// Yer yüzü: her vadinin iki yanında sırtlar.
double _fYer(double x) {
  // Kaf'ın eteği: son sırttan sonra düzleşir, dağın dibine girer.
  if (x > 7 * _fVadiW) {
    final t = _gEase((x - 7 * _fVadiW) / 120);
    return _fYer(7 * _fVadiW) * (1 - t) + (366 - 4 * math.sin(x * 0.05)) * t;
  }
  final t = (x / _fVadiW) % 1;
  final sirt = math.pow((2 * t - 1).abs(), 2.4).toDouble();
  return 346 - 92 * sirt - 7 * math.sin(x * 0.045) - 4 * math.sin(x * 0.11 + 1);
}

/// "Yedi vadi aştık… Dağa yalnız otuz kuş varabildi."
void _fVadiler(Canvas c, double time, double u) {
  final k = _gEase(_span(u, 3.03, 3.72)) * 0.35 + _span(u, 3.03, 3.72) * 0.65;
  final kam = -60 + 2090 * k; // sol kenarın dünyadaki yeri
  final orta = (kam + 390) / _fVadiW;
  // Her vadinin kendi havası.
  const hava = [
    Color(0xFFE8B060), // kum
    Color(0xFFE2512A), // ateş
    Color(0xFFD8C8A8), // sis
    Color(0xFF7A5A3A), // kuru orman
    Color(0xFF9AB8C0), // buz
    Color(0xFF4A4458), // fırtına
    Color(0xFF2A3A5A), // yıldızlı gece
    Color(0xFFE0C078), // Kaf
  ];
  final i0 = orta.floor().clamp(0, 7), i1 = math.min(7, i0 + 1);
  final ton = Color.lerp(
    hava[i0],
    hava[i1],
    _gEase(((orta - i0 - 0.72) / 0.5).clamp(0.0, 1.0)),
  )!;
  c.drawRect(
    const Rect.fromLTRB(-20, -20, 800, 420),
    Paint()
      ..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 400), [
        ton.withValues(alpha: 0.44),
        ton.withValues(alpha: 0.16),
      ]),
  );
  // Uzak sırtlar ağır kayar.
  final uzak = Path()..moveTo(-20, 420);
  for (var x = -20.0; x <= 800; x += 12) {
    final w = x + kam * 0.35;
    uzak.lineTo(x, 262 - 26 * math.sin(w / 70) - 14 * math.sin(w / 31 + 2));
  }
  c.drawPath(uzak..lineTo(800, 420), _ink(0.26));
  c.save();
  c.translate(-kam, 0);
  _fKaf(c, const Offset(2560, 384), 0.92, time);
  // Vadilerin yeri.
  final x0 = math.max(-80.0, kam - 20), x1 = kam + 800;
  if (x1 > x0) {
    final yer = Path()..moveTo(x0, 430);
    for (var x = x0; x <= x1; x += 8) {
      yer.lineTo(x, _fYer(x));
    }
    yer
      ..lineTo(x1, 430)
      ..close();
    c.drawPath(yer, _aDeri(250, 400, 1));
    c.save();
    c.clipPath(yer);
    for (var j = 1; j < 5; j++) {
      final iz = Path();
      for (var x = x0; x <= x1; x += 12) {
        final y = _fYer(x) + j * 13 + 2 * math.sin(x * 0.05 + j);
        x == x0 ? iz.moveTo(x, y) : iz.lineTo(x, y);
      }
      c.drawPath(iz, _aOyma(0.26 - 0.04 * j, 1));
    }
    c.restore();
  }
  bool gor(double x, [double p = 180]) => x > kam - p && x < kam + 780 + p;
  double dip(int i) => (i + 0.5) * _fVadiW;
  // 1 kum: rüzgârla uçuşan taneler.
  if (gor(dip(0))) {
    for (var i = 0; i < 40; i++) {
      final q = (time * 0.7 + i * 0.137) % 1;
      c.drawCircle(
        Offset(
          dip(0) - 180 + 360 * q,
          250 + (i * 29 % 86) - 14 * math.sin(q * 6),
        ),
        1.3,
        Paint()
          ..color = const Color(0xFFFFE0A0)
              .withValues(alpha: 0.8 * math.sin(math.pi * q)),
      );
    }
  }
  // 2 ateş.
  if (gor(dip(1))) {
    for (final (i, d) in const [-74.0, -22.0, 34.0, 84.0].indexed) {
      _aAlev(
        c,
        Offset(dip(1) + d, _fYer(dip(1) + d) + 4),
        0.7 + 0.24 * (i % 2),
        time,
        1,
        20 + i,
      );
    }
  }
  // 4 kuru orman; dalında kalan kuş.
  if (gor(dip(3))) {
    for (final (d, h) in const [(-92.0, 84.0), (6.0, 132.0), (84.0, 96.0)]) {
      _fAgac(c, Offset(dip(3) + d, _fYer(dip(3) + d) + 5), h, d.toInt());
    }
  }
  // 5 buz.
  if (gor(dip(4))) {
    for (final (d, h, w) in const [
      (-70.0, 62.0, 12.0),
      (-36.0, 92.0, 15.0),
      (18.0, 54.0, 11.0),
      (62.0, 78.0, 14.0),
    ]) {
      final p = Offset(dip(4) + d, _fYer(dip(4) + d) + 6);
      c.drawPath(
        Path()
          ..moveTo(p.dx - w, p.dy)
          ..lineTo(p.dx - w * 0.4, p.dy - h * 0.8)
          ..lineTo(p.dx + 2, p.dy - h)
          ..lineTo(p.dx + w * 0.6, p.dy - h * 0.7)
          ..lineTo(p.dx + w, p.dy)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(p.translate(0, -h), p, [
            const Color(0xFFF0F6F0),
            const Color(0xFF6A8A94),
          ]),
      );
      c.drawLine(p.translate(2, -h), p.translate(-1, -6), _aOyma(0.6, 1));
    }
  }
  // 6 fırtına: yağmur ve uzak şimşek (perdeyi parlatmaz).
  if (gor(dip(5))) {
    for (var i = 0; i < 46; i++) {
      final q = (time * 1.9 + i * 0.217) % 1;
      final p = Offset(dip(5) - 170 + (i * 47 % 350) - 26 * q, 40 + 270 * q);
      c.drawLine(p, p.translate(-3, 15), _stroke(_hole(0.30), 1));
    }
    _kBulut(c, Offset(dip(5) - 40, 66), 300, 1, tohum: 33);
    _kBulut(c, Offset(dip(5) + 90, 52), 260, 1, tohum: 34);
  }
  // 7 gece.
  if (gor(dip(6))) {
    for (var i = 0; i < 26; i++) {
      _fPirilti(
        c,
        Offset(dip(6) - 170 + (i * 67 % 340), 26 + (i * 43 % 190)),
        2.4 + (i % 3) * 1.2,
        0.45 + 0.4 * math.sin(time * 2 + i * 1.9),
      );
    }
  }
  // Kuşlar: yolda eksilirler.
  final ox = kam + 330 + 190 * _span(u, 3.60, 3.9);
  for (var i = 0; i < 44; i++) {
    final kol = i % 4, sira = i ~/ 4;
    final ev = Offset(
      ox - sira * 27.0 - (kol.isEven ? 0 : 12),
      132 + kol * 21.0 + sira * 2.4 + 6 * math.sin(time * 1.6 + i * 1.3),
    );
    final faz = time * (9 + (i % 5) * 0.6) + i * 2.1;
    final kal = i % 3 == 2 && i < 42; // on dördü kalır, otuzu varır
    var p = ev;
    var yat = -0.02;
    if (kal) {
      final v = [1, 3, 5, 4, 2, 6][(i ~/ 3) % 6];
      final x = dip(v) + (i * 31 % 90) - 45;
      final uzakta = ev.dx - x;
      if (uzakta > 0) {
        // Kimi korkup geri döner, kimi yorulup süzülür, kimi dala konar.
        final t = (uzakta / 210).clamp(0.0, 1.0);
        if (v == 3) {
          final dal = Offset(dip(3) + 46 + (i % 3) * 9, _fYer(dip(3) + 6) - 92);
          p = Offset.lerp(Offset(x, ev.dy), dal, _gEase(t))!;
          if (t >= 1) {
            _fTunek(c, dal, i);
            continue;
          }
        } else if (v == 5 || v == 1) {
          p = Offset(
            x + 40 * math.sin(t * math.pi) - 160 * t * t,
            ev.dy - 70 * t,
          );
          c.save();
          c.translate(p.dx, p.dy);
          c.scale(-1, 1);
          _fKus(c, Offset.zero, 0.82 * (1 - 0.5 * t), faz, i);
          c.restore();
          continue;
        } else {
          final yy = _fYer(x + 60) - 5;
          p = Offset(x + 60 * t, ev.dy + (yy - ev.dy) * t * t);
          if (t >= 1) {
            _fTunek(c, p, i);
            continue;
          }
          yat = 0.5 * t;
        }
      }
    }
    if (p.dx < kam - 40 || p.dx > kam + 820) continue;
    _fKus(c, p, 0.86, faz, i, yat: yat);
  }
  c.restore();
  // Sis vadisi perdenin önünden de geçer.
  final sis = (1 - (orta - 2.5).abs() / 0.9).clamp(0.0, 1.0);
  if (sis > 0) {
    c.drawRect(
      const Rect.fromLTRB(-20, -20, 800, 420),
      Paint()
        ..color = const Color(0xFFD8C0A0).withValues(alpha: 0.46 * _gEase(sis)),
    );
  }
  // Anlatan Hüdhüd: önde, bir kayanın üstünde; sonunda gözü dolar.
  _aSet(c, const Rect.fromLTRB(-30, 348, 168, 420), 1);
  final hz = _gEase(_span(u, 3.66, 3.78));
  _kHudhud(
    c,
    const Offset(74, 349),
    2.35,
    time,
    tac: 0.75 - 0.7 * hz,
    soz: _span(u, 3.05, 3.08) * (1 - _span(u, 3.62, 3.68)),
    egil: 0.34 * hz,
  );
  final yas = _span(u, 3.76, 3.80);
  if (yas > 0) {
    final q = _span(u, 3.80, 3.95);
    c.drawCircle(
      Offset(112 - 3 * q, 262 + 30 * q * q),
      2.6 * yas,
      _hole(0.95 * (1 - _span(u, 3.93, 3.96))),
    );
  }
}

/// Konmuş küçük kuş: başını kanadına gömmüş.
void _fTunek(Canvas c, Offset at, int tur) {
  final (g, k) = _fRenkler[tur % _fRenkler.length];
  final el = _Deri(c, 1);
  c.save();
  c.translate(at.dx, at.dy);
  el._deri(
    Path()
      ..moveTo(-15, 1)
      ..quadraticBezierTo(-6, -4, -4, -11)
      ..cubicTo(1, -17, 10, -14, 9, -6)
      ..quadraticBezierTo(5, 2, -4, 1)
      ..close(),
    g,
    kontur: 0.8,
  );
  el._deri(
    Path()
      ..moveTo(4, -9)
      ..quadraticBezierTo(-4, -9, -10, 0)
      ..quadraticBezierTo(1, 1, 4, -9)
      ..close(),
    k,
    kontur: 0.7,
  );
  c.restore();
}

/// Kuru, budaklı ağaç.
void _fAgac(Canvas c, Offset dip, double h, int tohum) {
  c.save();
  c.translate(dip.dx, dip.dy);
  final ink = _aDeri(-h, 0, 1);
  void dal(Offset p, double yon, double b, double w, int d) {
    final q = p + Offset(math.cos(yon), math.sin(yon)) * b;
    final n = Offset(-math.sin(yon), math.cos(yon));
    c.drawPath(
      Path()
        ..moveTo((p + n * w).dx, (p + n * w).dy)
        ..quadraticBezierTo(
          ((p + q) / 2 + n * (w * 0.7 + 3)).dx,
          ((p + q) / 2 + n * (w * 0.7 + 3)).dy,
          (q + n * w * 0.5).dx,
          (q + n * w * 0.5).dy,
        )
        ..lineTo((q - n * w * 0.5).dx, (q - n * w * 0.5).dy)
        ..quadraticBezierTo(
          ((p + q) / 2 - n * (w * 0.7 - 3)).dx,
          ((p + q) / 2 - n * (w * 0.7 - 3)).dy,
          (p - n * w).dx,
          (p - n * w).dy,
        )
        ..close(),
      ink,
    );
    if (d == 0) return;
    final s = ((tohum * 13 + d * 7) % 10) / 30;
    dal(q, yon - 0.42 - s, b * 0.66, w * 0.5, d - 1);
    dal(q, yon + 0.50 + s * 0.6, b * 0.60, w * 0.46, d - 1);
  }

  dal(Offset.zero, -math.pi / 2 + 0.05, h * 0.42, h * 0.055, 3);
  c.restore();
}

// ------------------------------------------------------------------ 4

/// "Simurg'un üç tüyü bu dağda saklı… Orada ne görürsen, gerçek odur."
void _fTuyler(Canvas c, double time, double u) {
  final yakin = _gEase(_span(u, 4.56, 4.92));
  _gKamera(c, 1 + 0.34 * yakin, const Offset(262, 268), () {
    _kBulutlar(c, 78, 150, 0.03, time * 3, tohum: 9, ara: 2.2);
    _fKaf(c, const Offset(560, 372), 1.02, time);
    // Üç tüy: anlatıldıkça kovuklarında ışır.
    for (final (i, (x, y, r, ka, kb)) in const [
      (468.0, 246.0, -1.25, Color(0xFF8E2A1C), Color(0xFFE09A3A)),
      (662.0, 214.0, -1.85, Color(0xFF1F5258), Color(0xFF6ABFA8)),
      (556.0, 160.0, -1.5, Color(0xFF7A4A1C), Color(0xFFF0C860)),
    ].indexed) {
      final g = _gEase(_span(u, 4.08 + i * 0.07, 4.20 + i * 0.07));
      final o = Offset(x, y + 3 * math.sin(time * 1.5 + i * 2));
      c.drawCircle(
        o,
        46,
        Paint()
          ..shader = ui.Gradient.radial(o, 46, [
            const Color(0xFFFFF0C0).withValues(alpha: 0.85 * g),
            const Color(0x00FFF0C0),
          ]),
      );
      c.save();
      c.translate(o.dx, o.dy + 20);
      c.rotate(r + 0.08 * math.sin(time * 1.3 + i));
      c.scale(0.4 + 0.6 * g);
      _katman2(c, 0.25 + 0.75 * g, () => _fTuy(c, 46, 13, ka, kb));
      c.restore();
      if (g > 0.3) {
        for (var j = 0; j < 3; j++) {
          final q = (time * 0.6 + j / 3 + i * 0.2) % 1;
          _fPirilti(
            c,
            o + Offset(18 * math.cos(j * 2.4 + i), -6 - 26 * q),
            3.4 * math.sin(math.pi * q),
            0.9 * g,
          );
        }
      }
    }
    // Doruktaki ayna.
    final ay = _gEase(_span(u, 4.36, 4.48));
    const m = Offset(566, 34);
    c.drawCircle(
      m,
      74,
      Paint()
        ..shader = ui.Gradient.radial(m, 74, [
          const Color(0xFFFFF6D8).withValues(alpha: 0.85 * ay),
          const Color(0x00FFF6D8),
        ]),
    );
    _Deri(c, 1)._deri(
      Path()..addOval(Rect.fromCenter(center: m, width: 28, height: 38)),
      const Color(0xFFD9A441),
    );
    c.drawOval(
      Rect.fromCenter(center: m, width: 19, height: 28),
      Paint()
        ..shader = ui.Gradient.linear(
          m.translate(-8, -12),
          m.translate(8, 12),
          [const Color(0xFFFFFBEA), const Color(0xFFB8D0C0)],
        ),
    );
    if (ay > 0) {
      _fPirilti(
        c,
        m.translate(-3, -6),
        13 * ay * (0.8 + 0.2 * math.sin(time * 3)),
        ay,
      );
    }
    _gSis(c, 280, 400, 0.6);
    _kDeniz(c, time, 380, hiz: 4, t: 6);
    // Kaya çıkıntısı.
    c.save();
    c.translate(150, 430);
    c.drawPicture(
      _sakli('kaf cikinti', (c) {
        for (final (x, h, w, y) in const [
          (-150.0, 92.0, 44.0, 0.0),
          (292.0, 58.0, 34.0, 10.0),
          (256.0, 96.0, 38.0, 6.0),
        ]) {
          _fKristal(c, x, h, w, y, isik: 0.1);
        }
        final ust = Path()
          ..moveTo(-170, 60)
          ..lineTo(-170, -98)
          ..lineTo(-96, -106)
          ..lineTo(20, -102)
          ..lineTo(214, -106)
          ..lineTo(246, -92)
          ..lineTo(228, 60)
          ..close();
        c.drawPath(
          ust,
          _aDeri(
            -106,
            0,
            1,
            ust: const Color(0xFF2F6A52),
            alt: const Color(0xFF0C221C),
          ),
        );
        for (final (p, q) in const [
          (Offset(-96, -106), Offset(-70, 40)),
          (Offset(20, -102), Offset(-10, 40)),
          (Offset(110, -104), Offset(96, 40)),
          (Offset(-70, -40), Offset(8, -62)),
          (Offset(60, -50), Offset(226, -30)),
        ]) {
          c.drawLine(
            p,
            q,
            _stroke(
              Paint()..color = const Color(0xFFBFE8B8).withValues(alpha: 0.28),
              1.1,
            ),
          );
        }
        c.drawPath(
          Path()
            ..moveTo(-170, -98)
            ..lineTo(-96, -106)
            ..lineTo(20, -102)
            ..lineTo(214, -106)
            ..lineTo(246, -92),
          _stroke(
            Paint()..color = const Color(0xFFD8F4C8).withValues(alpha: 0.7),
            1.6,
          ),
        );
      }),
    );
    c.restore();
    _wingedSaye(
      c,
      const Offset(178, 328),
      1.9,
      time,
      1,
      spread: 0.95,
      size: 0.72,
      flap: 0.02,
      fly: false,
    );
    _kHudhud(
      c,
      const Offset(322, 325),
      1.95,
      time,
      flip: true,
      tac: 0.75 + 0.25 * yakin,
      soz:
          _span(u, 4.05, 4.08) * (1 - _span(u, 4.50, 4.54)) +
          0.7 * _span(u, 4.70, 4.73) * (1 - _span(u, 4.94, 4.96)),
      egil: 0.20 * yakin,
    );
  });
}

/// Saydam katman (sınırsız).
void _katman2(Canvas c, double a, void Function() ciz) {
  if (a >= 0.995) return ciz();
  c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, a));
  ciz();
  c.restore();
}
