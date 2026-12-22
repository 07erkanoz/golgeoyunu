part of 'perde.dart';

// Erlik'in Katı ile Ergenekon: dipteki karanlık, Çalkuyruk, Körmösler;
// sönmüş ocak, ihtiyar demirci ve beze düşen bozkurt masalı.

const _vDemirci = _DeriLook(
  kaftan: Color(0xFF6A4630),
  astar: Color(0xFFB0702E),
  salvar: Color(0xFF3E4A4A),
  kusak: Color(0xFF8A5A30),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFF8A6038),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFD8CCB0),
  genis: 1.15,
  motif: _Mo.koc,
);
const _vEr = _DeriLook(
  kaftan: Color(0xFF6A4630),
  astar: Color(0xFFB0702E),
  salvar: Color(0xFF3E4A4A),
  baslik: _DBaslik.bork,
  motif: _Mo.kurt,
);
const _vHatun = _DeriLook(
  kaftan: Color(0xFF7A3A4A),
  astar: Color(0xFFD9A441),
  salvar: Color(0xFF3A4A6A),
  baslik: _DBaslik.tul,
  sakal: _DSakal.yok,
  uzun: true,
  genis: 0.92,
  motif: _Mo.eli,
);
const _vYagiz = (Color(0xFF4A2A1C), Color(0xFF1E0E08));
const _vYagizCul = (Color(0xFF9A2E24), Color(0xFFD29A40));
const _vTulparCul = (Color(0xFF2F6F73), Color(0xFFD9A441));

void _erlikPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.cengel, _Mo.goz];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _vErlikOlur(c, time, u));
  sahne(1, () => _vSicakTas(c, time, u));
  sahne(2, () => _vCalkuyruk(c, time, u));
  sahne(3, () => _vKormosler(c, time, u), 99);
}

void _ergenekonPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.koc, _Mo.kurt];
  // Tek yer: sönmüş ocak. Masal, ihtiyar anlattıkça beze düşer.
  final masal =
      _gEase(_span(u, 0.62, 0.80)) * (1 - _gEase(_span(u, 5.92, 6.06)));
  _vVadi(c, time, u, masal);
  if (masal > 0) {
    const m = Offset(250, 200);
    c.drawCircle(
      m,
      400,
      Paint()
        ..shader = ui.Gradient.radial(m, 400, [
          const Color(0xFFFFE0A4).withValues(alpha: 0.40 * masal),
          const Color(0x00FFE0A4),
        ]),
    );
    for (final (k, ciz) in [
      (0.0, _vKacan),
      (1.0, _vKeciYolu),
      (2.0, _vCogalan),
      (3.0, _vKorukler),
      (4.0, _vBozkurt),
      (5.0, _vNevruz),
    ]) {
      final a =
          (k == 0 ? 1.0 : _gEase(_span(u, k - 0.03, k + 0.07))) *
          (1 - _gEase(_span(u, k + 0.93, k + 1.0)));
      if (a > 0) ciz(c, time, u, a * masal);
    }
  }
  _vOcakBasi(c, time, u);
}

// ================================================================= Erlik

/// Erlik'in ülkesi: bezin ışığı kızıla kısılır; kaburga kemerler,
/// sarkıtlar, kara taban.
void _vDip(Canvas c, double time) {
  c.drawRect(
    const Rect.fromLTRB(-60, -60, 840, 460),
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(400, 230),
        470,
        const [Color(0x4D5A1C10), Color(0xA83A100A), Color(0xF0140504)],
        const [0, 0.55, 1],
      ),
  );
  c.drawPicture(
    _sakli('erlik dip', (c) {
      // Uzakta dev bir kaburga.
      c.saveLayer(null, Paint()..color = const Color(0x70000000));
      final kara = Paint()..color = const Color(0xFF1A0906);
      for (var i = 0; i < 6; i++) {
        final x = 70.0 + i * 128;
        final h = 176.0 + 44 * math.sin(i * 0.7);
        c.drawPath(
          Path()
            ..moveTo(x - 12, 356)
            ..cubicTo(
              x - 40,
              356 - h * 0.6,
              x + 4,
              356 - h * 1.1,
              x + 78,
              356 - h,
            )
            ..cubicTo(
              x + 24,
              356 - h * 0.92,
              x + 2,
              356 - h * 0.55,
              x + 12,
              356,
            )
            ..close(),
          kara,
        );
      }
      c.drawPath(
        Path()
          ..moveTo(60, 178)
          ..quadraticBezierTo(400, 86, 800, 172)
          ..lineTo(800, 184)
          ..quadraticBezierTo(400, 102, 60, 192)
          ..close(),
        kara,
      );
      c.restore();
      // Tavan: sarkıtlar.
      final t = Path()..moveTo(-60, -60);
      for (var i = 0; i <= 30; i++) {
        final x = -60 + i * 30.0;
        final d = i.isEven ? 18.0 + (i * 7 % 14) : 46.0 + (i * 37 % 62);
        t.lineTo(x, d);
      }
      t
        ..lineTo(860, -60)
        ..close();
      c.drawPath(t, Paint()..color = const Color(0xFF120604));
      c.drawPath(t, _aOyma(0.22, 1.1));
    }),
  );
  // Yerden sızan is.
  for (var i = 0; i < 7; i++) {
    final x = (i * 131 + time * 9) % 900 - 60;
    final o = Offset(x, 340 + 6 * math.sin(time * 0.5 + i));
    c.drawOval(
      Rect.fromCenter(center: o, width: 260, height: 46),
      Paint()
        ..shader = ui.Gradient.radial(o, 130, const [
          Color(0x4D0E0403),
          Color(0x000E0403),
        ]),
    );
  }
}

double _vYer(double x) => 350 + 4 * math.sin(x / 67) + 2.4 * math.sin(x / 23);

/// Çalınan ışıklar: tavandan süzülen ırmak.
void _vIsiklar(Canvas c, double time, double a, {double y = 96}) {
  for (var i = 0; i < 30; i++) {
    final k = (time * 0.045 + i / 30) % 1;
    final o = Offset(
      -30 + 850 * k,
      y + 30 * math.sin(k * 7) + (i % 3) * 13 + 5 * math.sin(time + i),
    );
    c.drawCircle(
      o,
      14,
      Paint()
        ..shader = ui.Gradient.radial(o, 14, [
          _zIsik.withValues(alpha: 0.7 * a),
          _zIsik.withValues(alpha: 0),
        ]),
    );
    c.drawCircle(o, 2.1, _hole(0.95 * a));
  }
}

/// "Orada karanlığın efendisi olmuş, adı Erlik olmuştu."
void _vErlikOlur(Canvas c, double time, double u) {
  _vDip(c, time);
  final dus = _span(u, 0.05, 0.40);
  final ol = _gEase(_span(u, 0.42, 0.74));
  final yarik = 1 - _gEase(_span(u, 0.40, 0.56));
  const x = 470.0;
  if (yarik > 0) {
    // Kovulduğu ışık: tavandaki yarık.
    c.drawPath(
      Path()
        ..moveTo(x - 26, -60)
        ..lineTo(x + 34, -60)
        ..lineTo(x + 92, 356)
        ..lineTo(x - 84, 356)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -20),
          const Offset(0, 350),
          [
            const Color(0xFFFFEBC0).withValues(alpha: 0.80 * yarik),
            const Color(0xFFFFEBC0).withValues(alpha: 0.05 * yarik),
          ],
        ),
    );
  }
  if (ol > 0) {
    c.save();
    c.clipRect(const Rect.fromLTRB(-60, -60, 840, 358));
    _zErlik(
      c,
      Offset(x, 358 + 200 * (1 - ol)),
      0.72 + 0.44 * ol,
      time,
      uyan: _gEase(_span(u, 0.60, 0.78)),
    );
    c.restore();
  }
  _zOva(c, _vYer, koyu: 1);
  if (ol < 1) {
    final r = 3.4 * (1 - dus);
    final yat = dus >= 1 ? 1.0 : 0.0;
    _katman2(c, 1 - _span(u, 0.46, 0.58), () {
      _Deri.ciz(
        c,
        Offset(x, -40 + 394 * dus * dus),
        118,
        _wKisi,
        _DeriPose(
          egim: 0.5 * yat,
          bas: 0.3 * yat,
          kalca: 22 * yat * _span(u, 0.40, 0.43),
          omuzOn:
              2.4 * (1 - yat) +
              0.5 * yat +
              0.3 * math.sin(time * 6) * (1 - yat),
          omuzArka: 1.8 * (1 - yat) + 0.4 * yat,
          ayakOn: Offset(9 + 5 * yat, 0),
          ayakArka: const Offset(-9, 0),
        ),
        rot: r,
      );
    });
  }
  // Yere çarpınca toz, sonra ayağının dibinden kara dumanlar.
  for (var i = 0; i < 16; i++) {
    final k = _span(u, 0.40, 0.52);
    if (k <= 0 || k >= 1) break;
    final v = (i / 15 - 0.5) * 2;
    c.drawCircle(
      Offset(x + v * 130 * k, 350 - 40 * math.sin(math.pi * k) * (1 - v.abs())),
      4 + 13 * k,
      Paint()
        ..color = const Color(0xFF1E0B06).withValues(alpha: 0.75 * (1 - k)),
    );
  }
  final kay = _gEase(_span(u, 0.80, 0.90));
  if (kay > 0) {
    // Sâye bir kayanın ardından bakar.
    _katman2(c, kay, () {
      _agSaye(c, Offset(118 - 26 * (1 - kay), 356), 1.65, time, 1, jar: 0.6);
      c.drawPath(
        Path()
          ..moveTo(96, 380)
          ..lineTo(112, 326)
          ..lineTo(150, 306)
          ..lineTo(196, 330)
          ..lineTo(214, 380)
          ..close(),
        _zTas(306, 372, koyu: 0.7),
      );
      c.drawPath(
        Path()
          ..moveTo(104, 352)
          ..lineTo(112, 326)
          ..lineTo(150, 306)
          ..lineTo(196, 330),
        _aOyma(0.35, 1.2),
      );
    });
  }
}

/// "Sâye bir taşa dokundu; ustasının sıcaklığı hâlâ oradaydı."
void _vSicakTas(Canvas c, double time, double u) {
  _vDip(c, time);
  _vIsiklar(c, time, 1);
  final dok = _gEase(_span(u, 1.24, 1.34));
  final ani =
      _gEase(_span(u, 1.32, 1.52)) * (1 - 0.35 * _gEase(_span(u, 1.86, 1.96)));
  const t = Offset(452, 250);
  // Sıcaklık bezi aydınlatır, ustanın gölgesi düşer.
  c.drawCircle(
    t,
    300,
    Paint()
      ..shader = ui.Gradient.radial(t, 300, [
        const Color(0xFFFFC878).withValues(alpha: 0.18 + 0.52 * ani),
        const Color(0x00FFC878),
      ]),
  );
  _zGolge(c, 0.85 * ani, () {
    final p = _DeriPose(
      egim: 0.10,
      bas: 0.10 + 0.03 * math.sin(time * 1.2),
      omuzOn: 0.62,
      dirsekOn: 1.35,
      omuzArka: 0.4,
      dirsekArka: 1.3,
    );
    _Deri.ciz(c, const Offset(608, 356), 262, _dUsta, p, flip: true);
  });
  c.drawPicture(
    _sakli('sicak tas', (c) {
      final p = Path()
        ..moveTo(352, 374)
        ..cubicTo(356, 300, 380, 212, 440, 196)
        ..cubicTo(506, 188, 540, 270, 556, 374)
        ..close();
      c.drawPath(p, _zTas(196, 362, koyu: 0.5));
      c.save();
      c.clipPath(p);
      for (final l in const [
        [(380.0, 300.0), (410.0, 284.0), (402.0, 330.0), (430.0, 360.0)],
        [(520.0, 270.0), (500.0, 292.0), (512.0, 330.0)],
      ]) {
        final q = Path()..moveTo(l.first.$1, l.first.$2);
        for (final o in l.skip(1)) {
          q.lineTo(o.$1, o.$2);
        }
        c.drawPath(q, _aOyma(0.2, 1.1));
      }
      c.restore();
      c.drawPath(p, _aOyma(0.38, 1.3));
    }),
  );
  _zOva(c, _vYer, koyu: 1);
  // Avuç izi: ustanın eli.
  c.drawCircle(
    t,
    64,
    Paint()
      ..shader = ui.Gradient.radial(t, 64, [
        const Color(0xFFFFB050)
            .withValues(alpha: 0.35 + 0.5 * dok + 0.08 * math.sin(time * 2)),
        const Color(0x00FFB050),
      ]),
  );
  final iz = Paint()..color = _zIsik.withValues(alpha: 0.55 + 0.45 * dok);
  c.save();
  c.translate(t.dx, t.dy);
  c.rotate(-0.12);
  c.drawPath(
    Path()
      ..moveTo(-12, 16)
      ..cubicTo(-17, 4, -14, -5, -10, -6)
      ..lineTo(11, -7)
      ..cubicTo(15, 0, 13, 12, 8, 18)
      ..quadraticBezierTo(-2, 22, -12, 16)
      ..close(),
    iz,
  );
  for (final (x, y, q, b) in const [
    (-9.0, -9.0, -0.16, 17.0),
    (-3.0, -10.0, -0.04, 21.0),
    (3.4, -10.0, 0.06, 19.5),
    (9.4, -9.0, 0.18, 15.0),
    (-15.0, 4.0, -0.95, 13.0),
  ]) {
    c.save();
    c.translate(x, y);
    c.rotate(q);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-2.7, -b, 5.4, b),
        const Radius.circular(2.7),
      ),
      iz,
    );
    c.restore();
  }
  c.restore();
  final sx = _agLerp(90, 366, _span(u, 1.02, 1.24));
  _agSaye(c, Offset(sx, _vYer(sx) + 6), 1.9, time, 1, raise: 0.75 * dok);
  // Gözyaşı.
  if (u > 1.62) {
    for (var i = 0; i < 3; i++) {
      final k = (time * 0.5 + i / 3) % 1;
      final o = Offset(sx + 17 + 2 * k, _vYer(sx) - 78 + 74 * k * k);
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - 5)
          ..quadraticBezierTo(o.dx + 3.4, o.dy + 1, o.dx, o.dy + 2.6)
          ..quadraticBezierTo(o.dx - 3.4, o.dy + 1, o.dx, o.dy - 5),
        _hole(0.9 * math.sin(math.pi * k)),
      );
    }
  }
}

/// "Ben Çalkuyruk'um, Er Töştük'ün atı."
void _vCalkuyruk(Canvas c, double time, double u) {
  _vDip(c, time);
  final gel = _gEase(_span(u, 2.10, 2.36));
  final masal =
      _gEase(_span(u, 2.48, 2.58)) * (1 - _gEase(_span(u, 2.84, 2.94)));
  if (masal > 0) {
    const m = Offset(330, 150);
    c.drawCircle(
      m,
      330,
      Paint()
        ..shader = ui.Gradient.radial(m, 330, [
          const Color(0xFFFFC878).withValues(alpha: 0.72 * masal),
          const Color(0x00FFC878),
        ]),
    );
    // Yamaçtan ışığa doğru: Er Töştük'ü karanlıktan çıkarır.
    _zGolge(c, 0.9 * masal, () {
      final k = _span(u, 2.48, 2.94);
      c.drawPath(
        Path()
          ..moveTo(60, 370)
          ..lineTo(150, 300)
          ..lineTo(300, 232)
          ..lineTo(450, 150)
          ..lineTo(560, 120)
          ..lineTo(500, 220)
          ..lineTo(420, 370)
          ..close(),
        Paint(),
      );
      final o = Offset.lerp(const Offset(170, 294), const Offset(420, 170), k)!;
      c.translate(o.dx, o.dy);
      c.rotate(-0.44);
      _kAt(
        c,
        Offset.zero,
        104,
        time,
        kanatli: false,
        don: _vYagiz,
        cul: _vYagizCul,
      );
      _Deri.ciz(
        c,
        const Offset(-4, -22),
        88,
        _vEr,
        const _DeriPose(
          egim: 0.26,
          omuzOn: 1.3,
          dirsekOn: 0.3,
          ayakOn: Offset(10, -14),
          ayakArka: Offset(4, -14),
        ),
      );
    });
  }
  _zOva(c, _vYer, koyu: 1);
  // Karanlıkta önce gözü ile kişnemesi belirir.
  const yer = Offset(566, 362);
  final sah = math.sin(math.pi * _span(u, 2.06, 2.30));
  if (gel < 1) {
    for (var i = 0; i < 4; i++) {
      final k = _span(u, 2.05 + i * 0.03, 2.20 + i * 0.03);
      if (k <= 0 || k >= 1) continue;
      c.drawArc(
        Rect.fromCircle(center: const Offset(462, 214), radius: 20 + 130 * k),
        math.pi - 0.55,
        1.1,
        false,
        _stroke(_hole(0.7 * (1 - k)), 2),
      );
    }
  }
  c.drawCircle(
    yer.translate(0, -110),
    210,
    Paint()
      ..shader = ui.Gradient.radial(yer.translate(0, -110), 210, [
        const Color(0xFFE08A40).withValues(alpha: 0.40 * gel),
        const Color(0x00E08A40),
      ]),
  );
  _katman2(
    c,
    0.25 + 0.75 * gel,
    () => _kAt(
      c,
      yer,
      232,
      time * 0.45,
      flip: true,
      kos: 0,
      bak: -0.5 * sah + 0.10 * math.sin(time * 1.1),
      kanatli: false,
      don: _vYagiz,
      cul: _vYagizCul,
    ),
  );
  final sx = _agLerp(60, 236, _span(u, 2.0, 2.10));
  _agSaye(
    c,
    Offset(sx, _vYer(sx) + 6),
    1.85,
    time,
    1,
    raise: 0.55 * _gEase(_span(u, 2.40, 2.48)) * (1 - _span(u, 2.9, 2.97)),
  );
}

/// Körmös: Erlik'in cini; Karagöz'ün cin tasvirleri gibi. Koca başlı,
/// gaga burunlu, tepesinde perçemi; belden aşağısı dumana döner. Yandan,
/// sağa bakar; ortası orijinde, boyu ~75. [uzan] ışığa uzanır.
void _vKormos(
  Canvas c,
  Offset o,
  double s,
  double time, {
  bool sol = false,
  double uzan = 0.6,
}) {
  const ten = Color(0xFF5E4A6A),
      al = Color(0xFF9A3226),
      altin = Color(0xFFD29A40);
  final f = math.sin(time * 2.6), f2 = math.sin(time * 2.6 - 1.2);
  final el = _Deri(c, 1, 0.12);
  c.save();
  c.translate(o.dx, o.dy + 3 * s * f);
  c.scale(sol ? -s : s, s);
  c.rotate(0.16 + 0.10 * uzan);
  // Dumandan kuyruk.
  final k = Path()
    ..moveTo(-9, 6)
    ..cubicTo(-14, 20, 2 + 5 * f, 25, -8 + 6 * f, 36)
    ..cubicTo(-12 + 5 * f, 44, -24 + 6 * f2, 42, -27 + 7 * f2, 50)
    ..cubicTo(-14 + 6 * f2, 53, 1 + 5 * f, 46, 5 + 5 * f, 34)
    ..cubicTo(9 + 4 * f, 24, 10, 18, 9, 6)
    ..close();
  c.drawPath(
    k,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 4),
        const Offset(0, 50),
        const [Color(0xFF2A1A2E), Color(0x332A1A2E)],
      ),
  );
  c.drawPath(k, _aOyma(0.25, 0.8));
  _mCiz(c, _Mo.burgu, Offset(-4 + 4 * f, 30), 5, a: 0.5);
  void kol(Offset om, double q0, double q1, double koyu) {
    final d = om + Offset(math.cos(q0), math.sin(q0)) * 15;
    final e = d + Offset(math.cos(q1), math.sin(q1)) * 15;
    final r = Color.lerp(ten, const Color(0xFF1E1022), koyu)!;
    el._deri(el._uzuv(om, d, 3.4, 2.6), r, kontur: 0.8);
    el._deri(el._uzuv(d, e, 2.7, 1.9), r, kontur: 0.8);
    c.drawCircle(d, 1.1, Paint()..color = altin);
    c.drawLine(
      d +
          Offset(math.cos(q1), math.sin(q1)) * 10 +
          Offset(-math.sin(q1), math.cos(q1)) * 2.8,
      d +
          Offset(math.cos(q1), math.sin(q1)) * 10 -
          Offset(-math.sin(q1), math.cos(q1)) * 2.8,
      _stroke(Paint()..color = altin, 1.7),
    );
    for (var i = 0; i < 4; i++) {
      final q = q1 - 0.6 + i * 0.4 + 0.12 * math.sin(time * 5 + i);
      final m = e + Offset(math.cos(q), math.sin(q)) * 5;
      c.drawPath(
        Path()
          ..moveTo(e.dx, e.dy)
          ..lineTo(m.dx, m.dy)
          ..lineTo(m.dx + math.cos(q + 0.7) * 5, m.dy + math.sin(q + 0.7) * 5),
        _stroke(Paint()..color = r, 1.5),
      );
    }
  }

  kol(const Offset(3, -12), 0.9 - 0.8 * uzan, 0.1 - 0.5 * uzan + 0.1 * f2, 0.5);
  // Gövde: kaburgaları sayılır; peştamalı motifli.
  el._deri(
    Path()
      ..moveTo(-6, -17)
      ..cubicTo(-12, -10, -11, 0, -9, 7)
      ..lineTo(9, 7)
      ..cubicTo(8, 0, 9, -10, 6, -17)
      ..close(),
    ten,
  );
  for (var i = 0; i < 3; i++) {
    c.drawPath(
      Path()
        ..moveTo(-6, -10.0 + i * 4)
        ..quadraticBezierTo(0, -7.0 + i * 4, 6, -10.0 + i * 4),
      _aOyma(0.5, 0.9),
    );
  }
  el._deri(
    Path()
      ..moveTo(-10.4, 2)
      ..quadraticBezierTo(0, 6, 10, 2)
      ..lineTo(12, 17)
      ..lineTo(7, 14.6)
      ..lineTo(3, 20)
      ..lineTo(-2, 15.4)
      ..lineTo(-7, 20)
      ..lineTo(-12.6, 15)
      ..close(),
    al,
  );
  _mCiz(c, _Mo.cengel, const Offset(-5, 10), 4);
  _mCiz(c, _Mo.goz, const Offset(5, 9.6), 3.8);
  // Baş: gaga burun, sarkık çene, tek azı.
  c.save();
  c.translate(2, -17);
  c.rotate(-0.16 + 0.07 * f2);
  // Perçem: tepeden örgülü, alev gibi savrulur.
  for (final (q, b) in const [(-2.0, 22.0), (-2.35, 19.0), (-2.7, 14.0)]) {
    _wTuy(el, const Offset(-3, -19), q + 0.14 * f, b, 3.2, al);
  }
  el._deri(
    Path()
      ..moveTo(-9, 0)
      ..cubicTo(-16, -9, -13, -22, 0, -22)
      ..cubicTo(8, -22, 12, -18, 13, -13)
      ..cubicTo(20, -12, 25, -7, 23, -1)
      ..quadraticBezierTo(18, -5, 13, -5)
      ..lineTo(16, -1)
      ..lineTo(11, 0)
      ..quadraticBezierTo(16, 4, 10, 7)
      ..cubicTo(2, 8, -5, 6, -9, 0)
      ..close(),
    ten,
  );
  // Koç boynuzu gibi kıvrık boynuz.
  el._deri(
    Path()
      ..moveTo(-6, -17)
      ..cubicTo(-9, -29, -24, -28, -23, -17)
      ..cubicTo(-22, -10, -13, -11, -14, -17)
      ..quadraticBezierTo(-17, -20, -18, -16)
      ..cubicTo(-19, -23, -11, -23, -10, -12)
      ..close(),
    const Color(0xFFB89868),
  );
  // Sivri kulak, halka küpe.
  el._deri(
    Path()
      ..moveTo(-4, -8)
      ..lineTo(-13, -11)
      ..lineTo(-6, -2)
      ..close(),
    ten,
    kontur: 0.8,
  );
  c.drawCircle(const Offset(-6, 1), 2.2, _stroke(Paint()..color = altin, 1.1));
  const g = Offset(6, -12);
  c.drawCircle(
    g,
    9,
    Paint()
      ..shader = ui.Gradient.radial(g, 9, const [
        Color(0xCCFF9A40),
        Color(0x00FF9A40),
      ]),
  );
  c.drawPath(
    Path()
      ..moveTo(1.4, -11.4)
      ..quadraticBezierTo(6, -17, 10.6, -11.6)
      ..quadraticBezierTo(6, -8.4, 1.4, -11.4)
      ..close(),
    Paint()..color = const Color(0xFFFFE8B0),
  );
  c.drawCircle(g.translate(1.4, -0.4), 1.5, Paint()..color = _Deri._kontur);
  c.drawPath(
    Path()
      ..moveTo(0, -14)
      ..quadraticBezierTo(6, -20, 12, -14.6),
    _stroke(Paint()..color = _Deri._kontur, 1.6),
  );
  c.drawPath(
    Path()
      ..moveTo(12, 0.4)
      ..quadraticBezierTo(5, 3.4, -1, 0),
    _stroke(Paint()..color = _Deri._kontur, 1.2),
  );
  el._deri(
    Path()
      ..moveTo(6.4, 2)
      ..lineTo(8, -4.6)
      ..lineTo(10, 1.4)
      ..close(),
    const Color(0xFFF4DCA8),
    kontur: 0.6,
  );
  c.restore();
  kol(
    const Offset(-3, -12),
    1.1 - 0.95 * uzan,
    0.25 - 0.55 * uzan + 0.1 * f,
    0,
  );
  c.restore();
}

/// Can kafesi: zincirle sarkar, içinde ışık çırpınır.
void _vKafes(Canvas c, double x, double y, double s, double time, double a) {
  final sal = 0.06 * math.sin(time * 1.1 + x);
  c.save();
  c.translate(x, -20);
  c.rotate(sal);
  _yZincirCiz(c, Offset.zero, Offset(0, y + 20 - 34 * s), 0, s: 0.8);
  c.translate(0, y + 20);
  c.scale(s);
  final o = Offset(
    6 * math.sin(time * 3.1 + x),
    -2 + 7 * math.sin(time * 2.3 + x),
  );
  c.drawCircle(
    o,
    46,
    Paint()
      ..shader = ui.Gradient.radial(o, 46, [
        const Color(0xFFFFE2A0).withValues(alpha: 0.75 * a),
        const Color(0x00FFE2A0),
      ]),
  );
  c.drawCircle(o, 5, _hole(0.95 * a));
  final t = _stroke(Paint()..color = const Color(0xFF120604), 2.6);
  for (final k in const [-1.0, -0.5, 0.0, 0.5, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(0, -34)
        ..quadraticBezierTo(k * 23, -30, k * 22, -10)
        ..lineTo(k * 22, 24),
      t,
    );
  }
  c.drawLine(const Offset(-25, 24), const Offset(25, 24), t..strokeWidth = 4.4);
  c.drawLine(const Offset(-22, -8), const Offset(22, -8), t..strokeWidth = 2.6);
  c.drawLine(const Offset(-24, 22.6), const Offset(24, 22.6), _aOyma(0.5, 1));
  c.restore();
}

/// "Körmösler dolaşır. Işığa üşüşür, canları kafeslere kapatırlar."
void _vKormosler(Canvas c, double time, double u) {
  _vDip(c, time);
  final in_ = _gEase(_span(u, 3.0, 3.22));
  for (final (x, y, s) in const [
    (92.0, 138.0, 1.0),
    (214.0, 104.0, 0.82),
    (640.0, 118.0, 0.9),
    (736.0, 164.0, 1.06),
    (520.0, 88.0, 0.72),
  ]) {
    _vKafes(c, x, y - 190 * (1 - in_), s, time, 1);
  }
  _zOva(c, _vYer, koyu: 1);
  // At, Sâye'nin üstüne siper olur.
  final m = Offset(_vSiper, 240);
  c.drawCircle(
    m,
    230,
    Paint()
      ..shader = ui.Gradient.radial(m, 230, const [
        Color(0x66E08A40),
        Color(0x00E08A40),
      ]),
  );
  _kAt(
    c,
    const Offset(_vSiper, 362),
    214,
    time * 0.45,
    kos: 0,
    bak: 0.12 * math.sin(time * 1.4),
    kanatli: false,
    don: _vYagiz,
    cul: _vYagizCul,
  );
  final kis = _span(u, 3.30, 3.44);
  _agSaye(c, const Offset(424, 360), 1.75, time, 1, jar: 1 - 0.55 * kis);
  // Işığa üşüşenler: yaklaşır, atın ürküşüyle geri savrulur.
  for (var i = 0; i < 8; i++) {
    final gel = _gEase(_span(u, 3.18 + i * 0.025, 3.44 + i * 0.025));
    if (gel <= 0) continue;
    final sag = i.isEven;
    final q = time * (0.9 + 0.1 * (i % 3)) + i * 2.1;
    final r = 146 + 34 * math.sin(time * 0.8 + i) + (i % 3) * 22;
    final hed = Offset(
      400 + (sag ? 1 : -1) * (186 + (i ~/ 2) * 47 + 0.08 * r * math.cos(q)),
      150 + ((i ~/ 2) * 83 + (sag ? 30 : 0)) % 150 + 18 * math.sin(q),
    );
    final bas = Offset(sag ? 860.0 : -80.0, 60 + i * 30.0);
    _vKormos(
      c,
      Offset.lerp(bas, hed, gel)!,
      0.92 + (i % 3) * 0.14,
      time + i * 0.4,
      sol: sag,
    );
  }
}

const _vSiper = 366.0;

// ============================================================= Ergenekon

/// Demir Dağ ile çevresi: dört yan aşılmaz; [masal] açılınca dağlar
/// silinir, bez masala kalır.
void _vVadi(Canvas c, double time, double u, double masal) {
  final gece = 0.75 * (1 - masal);
  _zHava(c, gece, time, yildiz: masal < 1 ? 20 : 0);
  if (masal >= 1) return;
  _katman2(c, 1 - masal, () {
    _zDag(c, const Offset(110, 60), 520, 350, 0.30, tohum: 51);
    _zDag(c, const Offset(690, 70), 520, 350, 0.34, tohum: 52);
    _vDemirDag(c, 330, 1);
    // Yeniden kapanan yol: ışık çizgisi daralır.
    final kap = u < 3 ? 0.0 : 1 - _gEase(_span(u, 6.12, 6.32));
    if (kap > 0) _vYarik(c, 330, 34 * kap, 1);
    _gSis(c, 250, 352, 0.4);
  });
}

/// Demir Dağ: damar damar, perçinli kara kütle; tepesi (x, 84).
void _vDemirDag(Canvas c, double x, double a) => _katman2(c, a, () {
  c.drawPicture(
    _sakli('demir dag $x', (c) {
      final p = Path()
        ..moveTo(x - 190, 372)
        ..lineTo(x - 142, 268)
        ..lineTo(x - 104, 238)
        ..lineTo(x - 70, 150)
        ..lineTo(x - 34, 122)
        ..lineTo(x - 6, 76)
        ..lineTo(x + 28, 112)
        ..lineTo(x + 58, 142)
        ..lineTo(x + 96, 232)
        ..lineTo(x + 140, 262)
        ..lineTo(x + 196, 372)
        ..close();
      c.drawPath(p, _zTas(76, 360, koyu: 0.45));
      c.save();
      c.clipPath(p);
      for (var i = 0; i < 15; i++) {
        final y = 96.0 + i * 19;
        final q = Path()..moveTo(x - 210, y + 30);
        for (var j = 1; j <= 14; j++) {
          q.lineTo(x - 210 + j * 30, y + 30 * math.sin(j * 1.3 + i).abs());
        }
        c.drawPath(q, _aOyma(i % 3 == 0 ? 0.34 : 0.14, i % 3 == 0 ? 2.2 : 1));
      }
      for (var i = 0; i < 50; i++) {
        c.drawCircle(
          Offset(x - 170 + (i * 83 % 340), 130 + (i * 47 % 230)),
          1.2 + (i % 3) * 0.5,
          Paint()..color = _zIsik.withValues(alpha: 0.4),
        );
      }
      c.restore();
      c.drawPath(p, _aOyma(0.42, 1.4));
    }),
  );
});

/// Dağın ortasında açılan akkor yol, [w] yarı genişliği.
void _vYarik(Canvas c, double x, double w, double a) {
  final m = Offset(x, 290);
  c.drawCircle(
    m,
    150,
    Paint()
      ..shader = ui.Gradient.radial(m, 150, [
        const Color(0xFFFF9A40)
            .withValues(alpha: 0.75 * a * math.min(1, w / 14)),
        const Color(0x00FF9A40),
      ]),
  );
  c.drawPath(
    Path()
      ..moveTo(x - w * 0.25, 150)
      ..lineTo(x - w * 0.72, 220)
      ..lineTo(x - w * 0.6, 290)
      ..lineTo(x - w, 360)
      ..lineTo(x + w, 360)
      ..lineTo(x + w * 0.66, 284)
      ..lineTo(x + w * 0.78, 214)
      ..lineTo(x + w * 0.2, 150)
      ..close(),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 150),
        const Offset(0, 360),
        [
          const Color(0xFFFFB050).withValues(alpha: a),
          const Color(0xFFFFEBC0).withValues(alpha: a),
        ],
      ),
  );
}

/// Çekicin inişi: her vuruş perde_sesleri.dart'taki zille aynı anda.
double _vCekic(double time) {
  final f = (time * 0.9) % 1;
  return f < 0.72
      ? _gEase(f / 0.72)
      : 1 - math.pow((f - 0.72) / 0.28, 2).toDouble();
}

/// Körük: deri torba, [p] 0 sönük 1 şişkin; ağzı sağda.
Path _vKorukYol(Offset o, double s, double p) {
  final h = (5 + 17 * p) * s;
  return Path()
    ..moveTo(o.dx - 26 * s, o.dy)
    ..quadraticBezierTo(
      o.dx - 28 * s,
      o.dy - h,
      o.dx - 18 * s,
      o.dy - h - 2 * s,
    )
    ..lineTo(o.dx + 6 * s, o.dy - 7 * s - h * 0.35)
    ..lineTo(o.dx + 24 * s, o.dy - 6 * s)
    ..lineTo(o.dx + 24 * s, o.dy - 2 * s)
    ..lineTo(o.dx + 6 * s, o.dy)
    ..close();
}

/// Örs.
Path _vOrs(Offset o, double s) => Path()
  ..moveTo(o.dx - 34 * s, o.dy - 30 * s)
  ..quadraticBezierTo(
    o.dx - 18 * s,
    o.dy - 26 * s,
    o.dx - 14 * s,
    o.dy - 20 * s,
  )
  ..lineTo(o.dx - 8 * s, o.dy - 12 * s)
  ..lineTo(o.dx - 16 * s, o.dy)
  ..lineTo(o.dx + 16 * s, o.dy)
  ..lineTo(o.dx + 8 * s, o.dy - 12 * s)
  ..lineTo(o.dx + 13 * s, o.dy - 20 * s)
  ..lineTo(o.dx + 25 * s, o.dy - 21 * s)
  ..lineTo(o.dx + 25 * s, o.dy - 30 * s)
  ..close();

/// Ön: sönmüş ocak, ihtiyar demirci, Sâye ile Çalkuyruk.
void _vOcakBasi(Canvas c, double time, double u) {
  // Çalkuyruk Sâye'yi getirir, sonra uzaklaşır.
  final gel = _gEase(_span(u, 0.0, 0.30));
  final git = _gEase(_span(u, 0.42, 0.66));
  double yer(double x) => 356 + 3 * math.sin(x / 71) + 2 * math.sin(x / 29);
  _zOva(c, yer, koyu: 0.55);
  if (git < 1) {
    final ax = _agLerp(-140, 270, gel) - 460 * git;
    final yuru = (gel > 0 && gel < 1) || git > 0;
    _kAt(
      c,
      Offset(ax, 372),
      190,
      time * (yuru ? 0.55 : 0.4),
      kos: yuru ? 0.6 : 0,
      flip: git > 0.02,
      kanatli: false,
      don: _vYagiz,
      cul: _vYagizCul,
    );
  }
  // Sönmüş ocak ile bacası.
  c.drawPicture(
    _sakli('sonmus ocak', (c) {
      final p = Path()
        ..moveTo(676, 380)
        ..lineTo(680, 300)
        ..lineTo(704, 286)
        ..lineTo(716, 150)
        ..lineTo(790, 146)
        ..lineTo(820, 380)
        ..close();
      c.drawPath(p, _zTas(150, 370, koyu: 0.35));
      c.save();
      c.clipPath(p);
      for (var j = 0; j < 12; j++) {
        c.drawLine(
          Offset(660, 166.0 + j * 19),
          Offset(840, 164.0 + j * 19),
          _aOyma(0.2, 1),
        );
        for (var i = 0; i < 6; i++) {
          final x = 670.0 + i * 28 + (j.isOdd ? 14 : 0);
          c.drawLine(
            Offset(x, 166.0 + j * 19),
            Offset(x, 185.0 + j * 19),
            _aOyma(0.16, 1),
          );
        }
      }
      c.restore();
      c.drawPath(p, _aOyma(0.4, 1.3));
      _mKusak(c, const Offset(688, 300), const Offset(812, 300), 19, const [
        _Mo.koc,
        _Mo.yildiz,
      ], a: 0.6);
      c.drawPath(
        Path()
          ..moveTo(698, 380)
          ..lineTo(698, 330)
          ..quadraticBezierTo(730, 296, 764, 330)
          ..lineTo(764, 380)
          ..close(),
        Paint()..color = const Color(0xFF0C0403),
      );
      for (var i = 0; i < 9; i++) {
        c.drawOval(
          Rect.fromCenter(
            center: Offset(706 + i * 6.4, 364 - (i % 2) * 5),
            width: 13,
            height: 9,
          ),
          Paint()..color = const Color(0xFF241109),
        );
      }
      // Yanında susan örs ile körük.
      final o = _vOrs(const Offset(566, 370), 0.92);
      c.drawPath(o, _zTas(340, 372, koyu: 0.8));
      c.drawPath(o, _aOyma(0.45, 1.1));
    }),
  );
  // Demirci: ocağın önündeki kütükte.
  final konus =
      _span(u, 0.55, 0.60) * (1 - _span(u, 0.92, 0.96)) +
      (u >= 1 && u < 5.9 ? 0.6 : 0.0) +
      _span(u, 6.02, 6.06) * (1 - _span(u, 6.4, 6.45)) * 0.5;
  final vur = _gEase(_span(u, 5.45, 5.55)) * (1 - _gEase(_span(u, 6.02, 6.14)));
  final dus = _gEase(_span(u, 6.04, 6.18));
  final isaret =
      _gEase(_span(u, 3.10, 3.18)) * (1 - _gEase(_span(u, 3.42, 3.52)));
  final f = _vCekic(time);
  c.drawPicture(
    _sakli('kutuk', (c) {
      final r = RRect.fromRectAndRadius(
        const Rect.fromLTRB(622, 332, 664, 374),
        const Radius.circular(5),
      );
      c.drawRRect(r, _zTas(330, 374, koyu: 0.6));
      c.drawRRect(r, _aOyma(0.4, 1.1));
    }),
  );
  _Deri.ciz(
    c,
    const Offset(640, 372),
    164,
    _vDemirci,
    _DeriPose(
      kalca: 24,
      egim: 0.12 + 0.02 * math.sin(time * 1.1) + 0.14 * dus,
      bas: 0.03 + 0.06 * math.sin(time * 4.2) * konus + 0.34 * dus,
      omuzOn: 0.75 + 0.95 * isaret + (0.35 + 0.8 * f) * vur - 0.35 * dus,
      dirsekOn: 0.7 - 0.5 * isaret + 0.3 * vur,
      omuzArka: 0.55 + 0.25 * math.sin(time * 1.9) * konus - 0.2 * dus,
      dirsekArka: 0.6,
      ayakOn: const Offset(21, 0),
      ayakArka: const Offset(13, 0),
    ),
    flip: true,
  );
  // Sâye: attan iner, karşısına çöker; sonda ayağa kalkar.
  final in_ = _gEase(_span(u, 0.30, 0.40));
  if (in_ > 0) {
    final yur = _span(u, 0.42, 0.62);
    final kalk = _gEase(_span(u, 6.40, 6.56));
    final adim = _span(u, 6.58, 6.76);
    final sx = _agLerp(330, 486, yur) - 74 * adim;
    _katman2(
      c,
      in_,
      () => _agSaye(
        c,
        Offset(sx, 370),
        1.85,
        time,
        1,
        flip: adim > 0,
        kneel: _gEase(_span(u, 0.66, 0.76)) * (1 - kalk),
        raise: 0.85 * _gEase(_span(u, 6.74, 6.84)),
      ),
    );
  }
  // Susan körükler yere serilir.
  final k = _gEase(_span(u, 6.04, 6.16));
  if (k > 0) {
    _katman2(c, k, () {
      for (var i = 0; i < 5; i++) {
        final p = _vKorukYol(
          Offset(86 + i * 62.0, 372 + (i % 2) * 7),
          1.15,
          0.5 * (1 - _gEase(_span(u, 6.05, 6.35))),
        );
        c.drawPath(p, Paint()..color = const Color(0xFF5E3418));
        c.drawPath(p, _aOyma(0.42, 1.1));
      }
    });
  }
}

/// Masal katmanı: gölgeler ocak başının ardına düşer.
void _vPerde(Canvas c, double a, double time, void Function() ciz) =>
    _zGolge(c, 0.88 * a, () {
      c.translate(1.4 * math.sin(time * 2.1), 0);
      c.clipRect(const Rect.fromLTRB(-60, -60, 840, 372));
      ciz();
    });

/// Yürüyen gölge kişi.
void _vYuru(
  Canvas c,
  Offset o,
  double h,
  _DeriLook l,
  double yol, {
  bool flip = false,
}) => _Deri.ciz(c, o, h, l, _DeriPose.yuru(yol * 100 / h, 0.9), flip: flip);

/// "Kıyan ile Nüküz, eşleriyle; savaşta her şeylerini yitirmişler."
void _vKacan(Canvas c, double time, double u, double a) {
  final k = _span(u, 0.62, 1.0);
  _vPerde(c, a, time, () {
    for (final (i, (l, h)) in const [
      (_vEr, 156.0),
      (_vHatun, 146.0),
      (_vEr, 150.0),
      (_vHatun, 142.0),
    ].indexed) {
      final x = 330 - i * 78 + 60 * k;
      _vYuru(c, Offset(x, 360), h, l, 60 * k * 1.0 + i * 31);
    }
  });
  // Ardlarında yanan yurt.
  for (var i = 0; i < 9; i++) {
    final q = (time * 0.35 + i / 9) % 1;
    final o = Offset(20 + (i * 37 % 90) + 20 * q, 330 - 230 * q);
    c.drawCircle(
      o,
      1.8,
      Paint()..color = const Color(0xFFE0602A).withValues(alpha: a * (1 - q)),
    );
  }
}

/// "Yol keçi yolundan bile darmış. İçerisi cennet gibiymiş."
void _vKeciYolu(Canvas c, double time, double u, double a) {
  final cen = _gEase(_span(u, 1.44, 1.58));
  final y = _span(u, 1.02, 1.50);
  if (cen < 1) {
    _vPerde(c, a * (1 - cen), time, () {
      // İki sarp yar, arasında incecik iniş.
      c.drawPath(
        Path()
          ..moveTo(-60, -60)
          ..lineTo(120, -60)
          ..lineTo(96, 30)
          ..lineTo(150, 84)
          ..lineTo(210, 118)
          ..lineTo(238, 168)
          ..lineTo(300, 206)
          ..lineTo(330, 262)
          ..lineTo(404, 300)
          ..lineTo(430, 372)
          ..lineTo(-60, 372)
          ..close(),
        Paint(),
      );
      c.drawPath(
        Path()
          ..moveTo(330, -60)
          ..lineTo(860, -60)
          ..lineTo(860, 372)
          ..lineTo(560, 372)
          ..lineTo(520, 330)
          ..lineTo(496, 230)
          ..lineTo(420, 176)
          ..lineTo(396, 96)
          ..lineTo(340, 40)
          ..close(),
        Paint(),
      );
      const yol = [
        Offset(96, 30),
        Offset(150, 84),
        Offset(210, 118),
        Offset(238, 168),
        Offset(300, 206),
        Offset(330, 262),
        Offset(404, 300),
        Offset(430, 372),
      ];
      Offset n(double t) {
        final q = t.clamp(0.0, 1.0) * (yol.length - 1);
        final i = math.min(yol.length - 2, q.floor());
        return Offset.lerp(yol[i], yol[i + 1], q - i)!;
      }

      for (final (i, l) in const [_vEr, _vHatun, _vEr, _vHatun].indexed) {
        final t = y * 1.25 - 0.02 - i * 0.12;
        if (t <= 0 || t >= 1) continue;
        final p = n(t);
        _vYuru(c, p.translate(0, 3), 50, l, t * 420);
      }
    });
  }
  if (cen > 0) {
    _vPerde(c, a * cen, time, () {
      // Çayır, meyve ağacı, taylar, geyik.
      _kAt(
        c,
        const Offset(90, 360),
        92,
        time * 0.4,
        kos: 0,
        bak: 0.7,
        kanatli: false,
        don: _vYagiz,
        cul: _vYagizCul,
      );
      _kAt(
        c,
        const Offset(176, 361),
        62,
        time * 0.4 + 1,
        kos: 0,
        bak: 0.8,
        kanatli: false,
        don: _vYagiz,
        cul: _vYagizCul,
        flip: true,
      );
      _dKoyun(c, const Offset(240, 359), 1.5, time);
      _dKoyun(c, const Offset(290, 360), 1.3, time + 1, sol: true);
      c.drawPath(
        Path()
          ..moveTo(356, 374)
          ..quadraticBezierTo(366, 310, 352, 256)
          ..lineTo(326, 214)
          ..lineTo(332, 212)
          ..lineTo(362, 246)
          ..lineTo(372, 198)
          ..lineTo(380, 200)
          ..lineTo(376, 254)
          ..lineTo(410, 220)
          ..lineTo(414, 224)
          ..lineTo(382, 272)
          ..quadraticBezierTo(382, 320, 396, 374)
          ..close(),
        Paint(),
      );
      for (final (x, yy, r) in const [
        (320.0, 200.0, 36.0),
        (372.0, 176.0, 44.0),
        (420.0, 204.0, 36.0),
        (366.0, 218.0, 34.0),
      ]) {
        for (var i = 0; i < 9; i++) {
          final q = i * 0.698 + 0.02 * math.sin(time + i);
          c.drawCircle(
            Offset(x + math.cos(q) * r * 0.62, yy + math.sin(q) * r * 0.52),
            r * 0.42,
            Paint(),
          );
        }
        c.drawCircle(Offset(x, yy), r * 0.6, Paint());
      }
      _gMarti(c, Offset(120 + 40 * math.sin(time * 0.3), 110), 1.1, time, 1);
      _gMarti(
        c,
        Offset(200 + 40 * math.sin(time * 0.3 + 1), 80),
        0.9,
        time + 1,
        1,
      );
    });
    // Meyveler ile ırmak: ışık kesikleri.
    for (var i = 0; i < 12; i++) {
      c.drawCircle(
        Offset(304 + (i * 47 % 136), 176 + (i * 29 % 52)),
        3.4,
        Paint()
          ..color = const Color(0xFFFFD890).withValues(alpha: 0.95 * a * cen),
      );
    }
  }
}

/// Keçe çadır.
void _vCadir(Canvas c, Offset o, double s) {
  c.drawPath(
    Path()
      ..moveTo(o.dx - 44 * s, o.dy)
      ..lineTo(o.dx - 41 * s, o.dy - 30 * s)
      ..quadraticBezierTo(
        o.dx - 26 * s,
        o.dy - 52 * s,
        o.dx - 7 * s,
        o.dy - 57 * s,
      )
      ..lineTo(o.dx - 6 * s, o.dy - 62 * s)
      ..lineTo(o.dx + 6 * s, o.dy - 62 * s)
      ..lineTo(o.dx + 7 * s, o.dy - 57 * s)
      ..quadraticBezierTo(
        o.dx + 26 * s,
        o.dy - 52 * s,
        o.dx + 41 * s,
        o.dy - 30 * s,
      )
      ..lineTo(o.dx + 44 * s, o.dy)
      ..close(),
    Paint(),
  );
  _mKusak(
    c,
    o + Offset(-40 * s, -26 * s),
    o + Offset(40 * s, -26 * s),
    10 * s,
    const [_Mo.koc, _Mo.eli],
    sil: true,
  );
  c.drawRect(
    Rect.fromLTRB(o.dx - 7 * s, o.dy - 19 * s, o.dx + 7 * s, o.dy),
    Paint()..blendMode = BlendMode.dstOut,
  );
}

/// "Boy çoğalmış, çoğalmış; ama dört yanlarında aşılmaz dağlar varmış."
void _vCogalan(Canvas c, double time, double u, double a) {
  final dag = _gEase(_span(u, 2.55, 2.78));
  _vPerde(c, a * 0.55, time, () {
    final y = 230 * (1 - dag);
    c.drawPath(
      Path()
        ..moveTo(-60, 380 + y)
        ..lineTo(-60, 40 + y)
        ..lineTo(20, 90 + y)
        ..lineTo(60, 60 + y)
        ..lineTo(120, 170 + y)
        ..lineTo(180, 130 + y)
        ..lineTo(236, 70 + y)
        ..lineTo(290, 150 + y)
        ..lineTo(350, 100 + y)
        ..lineTo(410, 40 + y)
        ..lineTo(470, 130 + y)
        ..lineTo(520, 90 + y)
        ..lineTo(580, 380 + y)
        ..close(),
      Paint(),
    );
  });
  _vPerde(c, a, time, () {
    for (final (i, (x, s)) in const [
      (90.0, 1.0),
      (330.0, 1.1),
      (210.0, 0.86),
      (440.0, 0.92),
      (18.0, 0.8),
    ].indexed) {
      final k = _gEase(_span(u, 2.04 + i * 0.09, 2.12 + i * 0.09));
      if (k > 0) _vCadir(c, Offset(x, 332), s * k);
    }
    for (var i = 0; i < 22; i++) {
      final k = _gEase(_span(u, 2.04 + i * 0.024, 2.10 + i * 0.024));
      if (k <= 0) continue;
      final x = 16.0 + (i * 191 % 430);
      final cocuk = i % 5 == 4;
      c.save();
      c.translate(x, 362 + (i % 3) * 4.0 + 0.8 * math.sin(time * 1.6 + i));
      c.scale((cocuk ? 0.44 : 0.74 + (i % 3) * 0.05) * (0.3 + 0.7 * k));
      c.drawPicture(
        _sakli(
          'boydan $i',
          (c) => _Deri.ciz(
            c,
            Offset.zero,
            100,
            i.isEven ? _vEr : _vHatun,
            _DeriPose(bas: -0.12, omuzOn: 0.3 + 0.1 * (i % 4), dirsekOn: 0.5),
            flip: i % 3 == 1,
          ),
        ),
      );
      c.restore();
    }
  });
}

/// Örs başındaki demirci gölgesi ve kıvılcımı.
void _vDovenGolge(
  Canvas c,
  Offset o,
  double h,
  double time, {
  Color sap = const Color(0xFF000000),
  Color demir = const Color(0xFF000000),
}) {
  final f = _vCekic(time);
  final p = _DeriPose(
    egim: 0.20 - 0.14 * f,
    bas: 0.10 - 0.05 * f,
    omuzOn: 0.95 + 1.45 * f,
    dirsekOn: 0.25 + 0.5 * f,
    omuzArka: 0.9,
    dirsekArka: 0.3,
    ayakOn: const Offset(12, 0),
    ayakArka: const Offset(-11, 0),
  );
  _Deri.ciz(c, o, h, _vDemirci, p);
  final e = _Deri.el(o, h, _vDemirci, p);
  final q = 0.35 - 1.9 * f;
  final d = Offset(math.cos(q), math.sin(q));
  final n = Offset(-d.dy, d.dx);
  final m = e + d * h * 0.20;
  c.drawLine(e - d * h * 0.05, m, _stroke(Paint()..color = sap, h * 0.028));
  c.drawLine(
    m - n * h * 0.05,
    m + n * h * 0.075,
    _stroke(Paint()..color = demir, h * 0.07)..strokeCap = StrokeCap.butt,
  );
}

/// Aynı demirci, oyunun içinde boyalı deriyle.
void _vDovenDeri(Canvas c, Offset o, double h, double time) => _vDovenGolge(
  c,
  o,
  h,
  time,
  sap: const Color(0xFF6A3E20),
  demir: const Color(0xFF4A4240),
);

void _vKivilcim(Canvas c, Offset o, double time, double a) {
  final f = (time * 0.9) % 1;
  if (f > 0.45) return;
  final k = f / 0.45;
  c.drawCircle(
    o,
    46 * (1 - k) + 8,
    Paint()
      ..shader = ui.Gradient.radial(o, 46 * (1 - k) + 8, [
        const Color(0xFFFFF0C0).withValues(alpha: 0.9 * a * (1 - k)),
        const Color(0x00FFC060),
      ]),
  );
  for (var i = 0; i < 14; i++) {
    final q = -math.pi * (i + 0.5) / 14;
    final r = (26 + (i * 37 % 40)) * math.sqrt(k);
    final p = o + Offset(math.cos(q) * r * 1.3, math.sin(q) * r + 40 * k * k);
    c.drawCircle(
      p,
      2.2 * (1 - k) + 0.4,
      Paint()..color = const Color(0xFFFFE8A0).withValues(alpha: a * (1 - k)),
    );
  }
}

/// "'Şu dağ demirdir! Körük kuralım, eritelim!' Yetmiş körük yapmışlar."
void _vKorukler(Canvas c, double time, double u, double a) {
  final kor = _gEase(_span(u, 3.52, 3.96));
  _vPerde(c, a * 0.62, time, () {
    c.drawPath(
      Path()
        ..moveTo(230, 380)
        ..lineTo(280, 236)
        ..lineTo(322, 188)
        ..lineTo(352, 78)
        ..lineTo(388, 30)
        ..lineTo(424, 96)
        ..lineTo(462, 176)
        ..lineTo(520, 236)
        ..lineTo(580, 380)
        ..close(),
      Paint(),
    );
  });
  // Dağın dibi kızarır.
  final g = Offset(372, 350);
  c.drawCircle(
    g,
    170,
    Paint()
      ..shader = ui.Gradient.radial(g, 170, [
        const Color(0xFFFF8A30).withValues(alpha: 0.85 * a * kor),
        const Color(0x00FF8A30),
      ]),
  );
  _vPerde(c, a, time, () {
    // Körüklerin dizildiği iskele.
    final isk = _gEase(_span(u, 3.30, 3.42));
    for (var j = 0; j < 3 && isk > 0; j++) {
      final y = 263 + j * 47.0;
      c.drawRect(
        Rect.fromLTRB(140 - j * 12, y, 140 - j * 12 + 330 * isk, y + 5),
        Paint(),
      );
      for (var i = 0; i < 5; i++) {
        final x = 150 - j * 12 + i * 78.0;
        if (x < 140 - j * 12 + 330 * isk) {
          c.drawRect(Rect.fromLTRB(x, y, x + 4, y + 47), Paint());
        }
      }
    }
    for (var j = 0; j < 3; j++) {
      for (var i = 0; i < 6; i++) {
        final n = j * 6 + i;
        final k = _gEase(_span(u, 3.36 + n * 0.012, 3.44 + n * 0.012));
        if (k <= 0) continue;
        final p = 0.5 + 0.5 * math.sin(time * 3.4 + i * 0.6 + j * 2);
        c.drawPath(
          _vKorukYol(
            Offset(186 + i * 47.0 - j * 12, 262 + j * 47.0),
            (0.80 + 0.12 * j) * k,
            p,
          ),
          Paint(),
        );
      }
    }
    c.drawPath(_vOrs(const Offset(116, 370), 1.0), Paint());
    _vDovenGolge(c, const Offset(46, 370), 168, time);
  });
  _vKivilcim(c, const Offset(116, 338), time, a);
}

/// "Yolu onlara bir boz kurt göstermiş."
void _vBozkurt(Canvas c, double time, double u, double a) {
  final er = _gEase(_span(u, 4.0, 4.22));
  final ulu = _gEase(_span(u, 4.28, 4.34)) * (1 - _gEase(_span(u, 4.46, 4.54)));
  final yol = _span(u, 4.54, 4.98);
  _vPerde(c, a * 0.72, time, () {
    for (final y in const [-1.0, 1.0]) {
      final x = 330 + y * 46 * er;
      c.drawPath(
        Path()
          ..moveTo(x, 380)
          ..lineTo(x + y * 6, 300)
          ..lineTo(x - y * 3, 220)
          ..lineTo(x + y * 9, 130)
          ..lineTo(x + y * 14, 40)
          ..lineTo(x + y * 60, 110)
          ..lineTo(x + y * 110, 200)
          ..lineTo(x + y * 170, 260)
          ..lineTo(x + y * 240, 380)
          ..close(),
        Paint(),
      );
    }
  });
  if (er > 0) {
    // Akan demir yola serilir.
    final m = const Offset(330, 250);
    c.drawCircle(
      m,
      190,
      Paint()
        ..shader = ui.Gradient.radial(m, 190, [
          const Color(0xFFFFB050)
              .withValues(alpha: 0.8 * a * er * (1 - 0.4 * yol)),
          const Color(0x00FF9030),
        ]),
    );
    for (var i = 0; i < 8; i++) {
      final k = (time * 0.4 + i / 8) % 1;
      final y = i.isEven ? -1.0 : 1.0;
      c.drawCircle(
        Offset(330 + y * (44 * er - 3), 90 + 260 * k),
        3.4,
        Paint()
          ..color = const Color(0xFFFFE8A0)
              .withValues(alpha: a * er * (1 - yol)),
      );
    }
  }
  final gel = _span(u, 4.10, 4.27);
  _vPerde(c, a, time, () {
    final x = -110 + 250 * gel + 420 * yol;
    if (yol > 0) {
      final d = x - 190;
      _yDeve(c, Offset(d, 370), 150, time, yol: d);
      _vYuru(c, Offset(d - 118, 370), 124, _vEr, d);
      _vYuru(c, Offset(d - 176, 370), 116, _vHatun, d + 30);
      _vYuru(c, Offset(d - 236, 370), 124, _vEr, d + 60);
    }
  });
  // Kurt masaldan taşar: gök yelesiyle, kendisi.
  _katman2(c, a, () {
    final x = -110 + 250 * gel + 420 * yol;
    _yKurt(
      c,
      Offset(x, 362),
      112,
      time,
      yol: x,
      guc: (gel > 0 && gel < 1) || yol > 0 ? 1 : 0,
      ulu: ulu,
    );
  });
  for (var i = 0; i < 4; i++) {
    final k = (time * 0.6 + i / 4) % 1;
    c.drawArc(
      Rect.fromCircle(center: const Offset(196, 240), radius: 24 + 120 * k),
      -1.35,
      1.0,
      false,
      _stroke(_hole(0.7 * a * ulu * (1 - k)), 2),
    );
  }
}

/// "Her yıl bir parça demiri kızdırıp örste dövmüşler: tak, tak, tak."
void _vNevruz(Canvas c, double time, double u, double a) {
  final gun = _gEase(_span(u, 5.0, 5.7));
  final o = Offset(330, 380 - 230 * gun);
  c.drawCircle(
    o,
    220,
    Paint()
      ..shader = ui.Gradient.radial(o, 220, [
        const Color(0xFFFFE8B0).withValues(alpha: 0.8 * a),
        const Color(0x00FFE8B0),
      ]),
  );
  c.drawCircle(
    o,
    42,
    Paint()..color = const Color(0xFFFFF0C8).withValues(alpha: a),
  );
  _vPerde(c, a * 0.45, time, () {
    c.drawPath(
      Path()
        ..moveTo(-60, 380)
        ..lineTo(-60, 230)
        ..lineTo(40, 180)
        ..lineTo(130, 270)
        ..lineTo(230, 330)
        ..lineTo(430, 330)
        ..lineTo(520, 240)
        ..lineTo(600, 380)
        ..close(),
      Paint(),
    );
  });
  _vPerde(c, a, time, () {
    // El ele halay.
    for (var i = 0; i < 5; i++) {
      final x = 268.0 + i * 47;
      final z = 5 * math.sin(time * 5.6 + i * 0.4).abs();
      _Deri.ciz(
        c,
        Offset(x, 366 - z),
        88,
        i.isEven ? _vEr : _vHatun,
        _DeriPose(
          omuzOn: 1.75,
          dirsekOn: 0.5,
          omuzArka: -1.6,
          dirsekArka: -0.3,
          ayakOn: Offset(6, -5 * math.sin(time * 5.6).abs()),
        ),
      );
    }
    c.drawPath(_vOrs(const Offset(172, 370), 1.25), Paint());
    _vDovenGolge(c, const Offset(88, 370), 206, time);
  });
  _vKivilcim(c, const Offset(172, 330), time, a);
}
