part of 'perde.dart';

// Periler ve yer altı: Kapadokya'nın bacaları, ışıktan peri, Albastı;
// Derinkuyu, uyuyan devler ve en dipteki Erlik.

const _zKoylu = [
  _DeriLook(
    kaftan: Color(0xFF7A5A34),
    astar: Color(0xFFC89A50),
    salvar: Color(0xFF3E5A5A),
    baslikRenk: Color(0xFFE0CCA0),
  ),
  _DeriLook(
    kaftan: Color(0xFF7A3A4A),
    astar: Color(0xFFD9A441),
    salvar: Color(0xFF3A4A6A),
    baslik: _DBaslik.tul,
    baslikRenk: Color(0xFFE8D0A0),
    sakal: _DSakal.yok,
    uzun: true,
    genis: 0.92,
  ),
  _DeriLook(
    kaftan: Color(0xFF4A6A4A),
    astar: Color(0xFFB4452A),
    salvar: Color(0xFF6A4A2A),
    baslik: _DBaslik.kulah,
    baslikRenk: Color(0xFFB07A3A),
    sakal: _DSakal.uzun,
    sakalRenk: Color(0xFFD8CCB0),
  ),
];
const _zAkinci = _DeriLook(
  kaftan: Color(0xFF4A2A2A),
  astar: Color(0xFF8A4A2A),
  salvar: Color(0xFF3A2A22),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFF5A3A28),
);

void _periPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.eli, _Mo.lale];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _zMuskara(c, time, u));
  sahne(1, () => _zKapadokya(c, time, u));
  sahne(2, () => _zPeriGelir(c, time, u));
  sahne(3, () => _zSavas(c, time, u));
  sahne(4, () => _zAlbastiGelir(c, time, u));
  sahne(5, () => _zPeriler(c, time, u), 99);
}

void _yeraltiPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.goz, _Mo.yildiz];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _zUchisar(c, time, u));
  sahne(1, () => _zSehir(c, time, u));
  sahne(2, () => _zUyuyanDevler(c, time, u));
  sahne(3, () => _zTasKapi(c, time, u));
  sahne(4, () => _zKuyu(c, time, u));
}

// ------------------------------------------------------------- figürler

/// Kesikten geçen kandil ışığı.
const _zIsik = Color(0xFFFFCB86);

/// Dekorun kara derisi: [koyu] arttıkça ışığı daha az geçirir.
Paint _zTas(double y0, double y1, {double koyu = 0}) =>
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, y0), Offset(0, y1), [
        Color.lerp(const Color(0xFF4E2A16), const Color(0xFF22100A), koyu)!,
        Color.lerp(const Color(0xFF241109), const Color(0xFF120805), koyu)!,
      ]);

/// Kara derinin ince oyması.
Paint _zCizgi(double w, [double a = 0.8]) =>
    _aOyma(a * 0.42, w * 0.75)..strokeJoin = StrokeJoin.round;

/// Gece: boya yok; kandil kısılır, bezin yukarısı kararır, iğne delikleri.
void _zHava(Canvas c, double a, double time, {int yildiz = 26}) {
  c.drawRect(
    const Rect.fromLTRB(-60, -40, 840, 420),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -20),
        const Offset(0, 300),
        [
          const Color(0xFF1E0B05).withValues(alpha: 0.74 * a),
          const Color(0xFF3A170A).withValues(alpha: 0.30 * a),
          const Color(0x003A170A),
        ],
        const [0, 0.55, 1],
      ),
  );
  for (var i = 0; i < yildiz; i++) {
    c.drawCircle(
      Offset((i * 173 % 800) - 10, 14 + (i * 59 % 150)),
      0.8 + (i % 3) * 0.35,
      Paint()
        ..color = _zIsik.withValues(
          alpha: (0.45 + 0.35 * math.sin(time * 1.8 + i * 2.1)) * a,
        ),
    );
  }
}

/// Uzak dağ: ince deri, bezin ışığı içinden geçer; karı oyma.
void _zDag(
  Canvas c,
  Offset tepe,
  double w,
  double dip,
  double uzak, {
  int tohum = 0,
}) => c.drawPicture(
  _sakli('zdag $tepe $w $dip $uzak $tohum', (c) {
    double n(double x) => PerdePainter._noise1(x + tohum * 31.7) * 2 - 1;
    final h = dip - tepe.dy;
    final p = Path()..moveTo(tepe.dx - w / 2, dip + 40);
    final kar = <Offset>[];
    for (var i = -20; i <= 20; i++) {
      final k = i / 20;
      final y =
          tepe.dy +
          h * math.pow(k.abs(), 0.86) +
          (i == 0 ? 0 : 7 * n(i * 1.3) * (1 - k.abs()));
      p.lineTo(tepe.dx + k * w / 2, y);
      if (k.abs() < 0.30) kar.add(Offset(tepe.dx + k * w / 2, y));
    }
    p
      ..lineTo(tepe.dx + w / 2, dip + 40)
      ..close();
    c.saveLayer(
      null,
      Paint()..color = Color.fromRGBO(0, 0, 0, 0.62 - 0.45 * uzak),
    );
    c.drawPath(p, _zTas(tepe.dy, dip));
    for (var i = 1; i < kar.length - 1; i++) {
      final o = kar[i];
      final b =
          (0.30 - ((o.dx - tepe.dx) / w * 2).abs()) *
          h *
          (0.7 + 0.5 * n(i * 2.1).abs());
      c.drawPath(
        Path()
          ..moveTo(o.dx - w * 0.009, o.dy + 5)
          ..quadraticBezierTo(
            o.dx,
            o.dy + b * 0.6,
            o.dx + w * 0.004,
            o.dy + b + 6,
          )
          ..quadraticBezierTo(
            o.dx + w * 0.012,
            o.dy + b * 0.5,
            o.dx + w * 0.009,
            o.dy + 5,
          )
          ..close(),
        Paint()..color = _zIsik.withValues(alpha: 0.5),
      );
    }
    c.restore();
  }),
);

/// Anlatılan masal: perinin ışığı figürleri beze gölge diye düşürür.
void _zGolge(Canvas c, double a, void Function() ciz) {
  if (a <= 0.01) return;
  c.saveLayer(
    const Rect.fromLTRB(-60, -60, 840, 460),
    Paint()
      ..colorFilter = ColorFilter.mode(
        const Color(0xFF2A1008).withValues(alpha: a),
        BlendMode.srcIn,
      )
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5),
  );
  ciz();
  c.restore();
}

/// Peri: minyatürlerdeki gibi dilimli taçlı, tüy kanatlı; ince deriden
/// oyma tasvir. Yandan, süzülür: eteği ardından akar. Orijin belinde,
/// boyu ~100; [sol] ise sola bakar. [kork] ışığı titrer, [sus] parmağını
/// dudağına götürür, [uzat] elini uzatır; [golge] yalnız biçimi (ışıksız).
void _zPeri(
  Canvas c,
  Offset o,
  double s,
  double time, {
  bool sol = true,
  double kork = 0,
  double sus = 0,
  double uzat = 0,
  double isik = 1,
  bool tac = false,
  bool golge = false,
}) {
  const altin = Color(0xFFDC9C40), nar = Color(0xFF9A2E28);
  const cam = Color(0xFF2E6A66), ten = Color(0xFFF2C493);
  const sac = Color(0xFF24110B);
  final tit = kork * (0.5 + 0.5 * math.sin(time * 23));
  final g = isik * (1 - 0.5 * tit);
  final f = math.sin(time * 1.5), f2 = math.sin(time * 1.5 - 1.1);
  final el = _Deri(c, 1, golge ? 0 : 0.42);
  c.save();
  c.translate(
    o.dx + 1.2 * kork * math.sin(time * 31),
    o.dy + 3.2 * s * math.sin(time * 1.9),
  );
  if (!golge) {
    // Ardındaki bez aydınlanır.
    const m = Offset(0, -10);
    c.drawCircle(
      m * s,
      104 * s,
      Paint()
        ..shader = ui.Gradient.radial(
          m * s,
          104 * s,
          [
            const Color(0xFFFFE2A8).withValues(alpha: 0.80 * g),
            const Color(0xFFFFC878).withValues(alpha: 0.30 * g),
            const Color(0x00FFC878),
          ],
          const [0, 0.45, 1],
        ),
    );
  }
  c.scale(sol ? -s : s, s);

  void tuy(Offset p, double q, double b, double en, Color r) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(q);
    el._deri(
      Path()
        ..moveTo(0, -en * 0.35)
        ..cubicTo(b * 0.4, -en, b * 0.86, -en * 0.9, b, 0)
        ..cubicTo(b * 0.8, en * 0.8, b * 0.4, en * 0.7, 0, en * 0.35)
        ..close(),
      r,
      kontur: 0.8,
    );
    c.drawLine(Offset(b * 0.12, 0), Offset(b * 0.74, 0), _aOyma(0.5, 0.7));
    el._delik(Offset(b * 0.85, 0), en * 0.22);
    c.restore();
  }

  void kanat(double evre, double k) {
    final cirp = math.sin(time * (3.4 + 6 * kork) + evre);
    c.save();
    c.translate(-5, -27);
    c.rotate(-0.30 + 0.24 * cirp + k * 0.36);
    c.scale(1.22);
    c.drawPicture(
      _sakli('peri kanadi $k $golge', (c) {
        final el = _Deri(c, 1, golge ? 0 : 0.42);
        Offset kemik(double t) =>
            Offset(-26 * t, 0) + Offset(0, -34 * t * (1 - 0.35 * t));
        for (var i = 0; i < 8; i++) {
          final t = i / 7;
          _wTuy(
            el,
            kemik(0.12 + 0.88 * t),
            2.35 + 1.62 * t,
            29 + 25 * t,
            5.2,
            Color.lerp(cam, const Color(0xFF173A3C), k * 0.7)!,
          );
        }
        for (var i = 0; i < 6; i++) {
          final t = i / 5;
          _wTuy(
            el,
            kemik(0.12 + 0.84 * t),
            2.42 + 1.50 * t,
            18 + 14 * t,
            4.6,
            Color.lerp(altin, const Color(0xFF5A3A18), k * 0.7)!,
          );
        }
        for (var i = 0; i < 5; i++) {
          final t = i / 4;
          _wTuy(
            el,
            kemik(0.10 + 0.82 * t),
            2.5 + 1.38 * t,
            9 + 7 * t,
            3.8,
            Color.lerp(nar, const Color(0xFF4A1614), k * 0.7)!,
          );
        }
      }),
    );
    c.restore();
  }

  kanat(0.5, 1);
  // Kuşağın uçuşan uçları.
  for (final (i, r) in const [(0, nar), (1, cam)]) {
    final y = i * 7.0;
    final p = Path()
      ..moveTo(-4, -13)
      ..cubicTo(-22, -20 + y, -34, 2 + y + 5 * f, -50, -7 + y + 6 * f2)
      ..cubicTo(
        -60,
        -13 + y + 6 * f2,
        -68,
        -4 + y + 5 * f,
        -75,
        -12 + y + 6 * f,
      )
      ..cubicTo(-70, 2 + y + 5 * f, -60, -5 + y + 6 * f2, -50, y + 6 * f2)
      ..cubicTo(-34, 9 + y + 5 * f, -22, -11 + y, -4, -8)
      ..close();
    el._deri(p, r, kontur: 0.8);
  }
  // Çarık, iç etek.
  el._deri(
    Path()
      ..moveTo(-50, 43 + 2 * f)
      ..cubicTo(-60, 47 + 2 * f, -68, 50 + 2 * f, -77, 46 + 2 * f)
      ..cubicTo(-74, 54 + 2 * f, -60, 56 + 2 * f, -49, 50 + 2 * f)
      ..close(),
    nar,
    kontur: 0.8,
  );
  el._deri(
    Path()
      ..moveTo(4, -6)
      ..cubicTo(12, 14, 2, 38, -30, 51 + 2 * f)
      ..quadraticBezierTo(-44, 57 + 2 * f, -58, 53 + 3 * f)
      ..quadraticBezierTo(-54, 46 + 2 * f, -58, 40 + 2 * f)
      ..cubicTo(-30, 34, -14, 14, -8, -6)
      ..close(),
    nar,
    kontur: 0.9,
  );
  // Örgü: sırtından geriye akar.
  Offset orgu(double t) => Offset(
    -3 - 44 * t,
    -46 + 22 * t + 12 * t * t + (5 * f + 4 * math.sin(time * 1.5 - 4 * t)) * t,
  );
  for (var i = 10; i >= 0; i--) {
    final t = i / 10;
    final p = orgu(t), q = orgu(t + 0.05);
    final d = math.atan2(q.dy - p.dy, q.dx - p.dx);
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(d + (i.isEven ? 0.5 : -0.5));
    el._deri(
      Path()..addOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 8.4 - 3 * t,
          height: 5.6 - 2.4 * t,
        ),
      ),
      sac,
      kontur: 0.6,
    );
    c.restore();
    if (i.isOdd) el._delik(p, 0.7);
  }
  final puskul = orgu(1.04);
  for (final q in const [-0.35, 0.0, 0.35]) {
    c.drawLine(
      puskul,
      puskul + Offset(-math.cos(q) * 8, math.sin(q + 0.3 + 0.2 * f) * 8),
      _stroke(Paint()..color = altin, 1.5),
    );
  }
  // Kaftan.
  final kaftan = Path()
    ..moveTo(6, -13)
    ..cubicTo(15, 8, 8, 27, -20, 40 + 2 * f)
    ..quadraticBezierTo(-34, 46 + 2 * f, -49, 43 + 3 * f)
    ..quadraticBezierTo(-46, 37 + 2 * f, -50, 31 + 2 * f)
    ..cubicTo(-28, 26, -14, 8, -8, -13)
    ..close();
  el._deri(kaftan, altin);
  c.save();
  c.clipPath(kaftan);
  for (final k in const [0.28, 0.52, 0.76]) {
    c.drawPath(
      Path()
        ..moveTo(-8 + 14 * k, -13)
        ..cubicTo(
          -14 + 29 * k,
          8,
          -28 + 36 * k,
          26 + k,
          -50 + 26 * k,
          31 + 9 * k + 2 * f,
        ),
      _stroke(Paint()..color = const Color(0x773A1A0A), 0.9),
    );
  }
  c.restore();
  // Etek ucunun sırası ve laleler.
  for (var i = 0; i < 7; i++) {
    final t = i / 6;
    el._delik(Offset(-47 + 1.0 * t * 4, 33.5 + 8.5 * t + 2 * f), 0.8);
  }
  for (final (x, y) in const [
    (2.0, 2.0),
    (-3.0, 15.0),
    (-14.0, 26.0),
    (-28.0, 33.0),
  ]) {
    _mCiz(
      c,
      y > 10 && y < 30 ? _Mo.rumi : _Mo.lale,
      Offset(x, y + 1.6 * f * (y / 33)),
      3.6,
      rot: 0.5 * y / 33,
    );
  }
  // Uzaktaki kol, gövde.
  void kol(double a0, double a1, double k) {
    final om = Offset(3.0 - 3 * k, -32);
    final d = om + Offset(math.sin(a0), math.cos(a0)) * 13;
    final e = d + Offset(math.sin(a0 + a1), math.cos(a0 + a1)) * 13;
    final n = Offset(math.sin(a0 + a1), math.cos(a0 + a1));
    // Bol yen: bilekten sarkar.
    final m = d + (e - d) * 0.72;
    final yen = Path()
      ..moveTo(
        (om + Offset(-n.dy, n.dx) * 3.4).dx,
        (om + Offset(-n.dy, n.dx) * 3.4).dy,
      )
      ..lineTo(om.dx + 2, om.dy - 3)
      ..quadraticBezierTo(
        d.dx + 2,
        d.dy - 2,
        m.dx + n.dy * 2.6,
        m.dy - n.dx * 2.6,
      )
      ..lineTo(m.dx - n.dy * 1.8, m.dy + n.dx * 1.8)
      ..quadraticBezierTo(
        m.dx - 5 + 2 * f,
        m.dy + 13,
        m.dx - 13 + 3 * f,
        m.dy + 17,
      )
      ..quadraticBezierTo(d.dx - 5, d.dy + 7, om.dx - 4, om.dy + 3)
      ..close();
    el._deri(yen, Color.lerp(cam, sac, 0.5 * k)!, kontur: 0.9);
    el._deri(
      el._uzuv(m, e, 2.1, 1.6),
      Color.lerp(ten, sac, 0.35 * k)!,
      kontur: 0.7,
    );
    // İnce el: parmaklar bitişik, başparmak ayrı.
    c.save();
    c.translate(e.dx, e.dy);
    c.rotate(math.atan2(n.dy, n.dx));
    el._deri(
      Path()
        ..moveTo(-1, -1.8)
        ..quadraticBezierTo(4, -2.6, 8, -0.4)
        ..quadraticBezierTo(4, 1.6, 0, 1.8)
        ..close(),
      Color.lerp(ten, sac, 0.35 * k)!,
      kontur: 0.6,
    );
    c.drawLine(
      const Offset(1, -1.4),
      const Offset(3.6, -4),
      _stroke(Paint()..color = Color.lerp(ten, sac, 0.3)!, 1.2),
    );
    c.restore();
    el._delik(om + (d - om) * 0.55, 0.9);
    el._delik(d + const Offset(-2, 4), 0.8);
  }

  kol(0.75 + 0.8 * uzat, 0.55, 1);
  kanat(0, 0);
  final gov = Path()
    ..moveTo(-3, -38)
    ..cubicTo(-9, -34, -8, -22, -8, -13)
    ..quadraticBezierTo(0, -9, 6.4, -13)
    ..cubicTo(6, -19, 12.4, -25, 11, -31)
    ..quadraticBezierTo(9, -37, 5, -39)
    ..close();
  el._deri(
    el._uzuv(const Offset(2.4, -31), const Offset(6.4, -45), 3.6, 3.2),
    ten,
    kontur: 0.7,
  );
  el._deri(gov, altin);
  el._sira(const Offset(7, -35), const Offset(4, -16), 6, 0.7);
  el._deri(
    Path()
      ..moveTo(-8.8, -16)
      ..quadraticBezierTo(0, -11.4, 7.4, -16)
      ..lineTo(7, -11)
      ..quadraticBezierTo(0, -7, -8.6, -11)
      ..close(),
    nar,
    kontur: 0.8,
  );
  el._delik(const Offset(3, -11.6), 1.3);
  // Baş: yandan; badem göz, dilimli taç.
  c.save();
  c.translate(2.6, -37);
  c.rotate(-0.10 + 0.05 * math.sin(time * 1.1) + 0.10 * kork);

  final yuz = Path()
    ..moveTo(1, -7)
    ..cubicTo(-4, -14, -2, -26, 6, -27)
    ..cubicTo(11, -27.4, 13.6, -23, 13.2, -18.6)
    ..quadraticBezierTo(15, -15.6, 16.8, -13.4)
    ..quadraticBezierTo(16.4, -12.2, 14.4, -12)
    ..quadraticBezierTo(15.8, -11, 15.4, -10.2)
    ..lineTo(14.2, -9.5)
    ..quadraticBezierTo(15.4, -8.6, 14.6, -7.6)
    ..quadraticBezierTo(13.4, -6.8, 13.6, -5.4)
    ..quadraticBezierTo(13, -2.4, 9.4, -2.2)
    ..cubicTo(6, -2.4, 3, -4, 1, -7)
    ..close();
  el._deri(yuz, ten, kontur: 0.8);
  c.drawCircle(
    const Offset(9, -9.6),
    2.5,
    Paint()..color = const Color(0x66C0442E),
  );
  final kapak = math
      .pow(math.max(0.0, math.sin(time * 0.8 + 1)), 30)
      .toDouble();
  if (kapak < 0.5) {
    c.drawPath(
      Path()
        ..moveTo(6.4, -15.2)
        ..quadraticBezierTo(9.8, -19.2 - 0.8 * kork, 12.8, -15.8)
        ..quadraticBezierTo(9.8, -13.4, 6.4, -15.2)
        ..close(),
      Paint()..color = const Color(0xFFFFF0D0),
    );
    c.drawCircle(const Offset(10.6, -15.9), 1.5, Paint()..color = sac);
  }
  c.drawPath(
    Path()
      ..moveTo(3.8, -16)
      ..lineTo(6.4, -15.4)
      ..quadraticBezierTo(9.8, kapak < 0.5 ? -19.4 : -13.2, 13, -15.8),
    _stroke(Paint()..color = sac, 1)..strokeJoin = StrokeJoin.round,
  );
  c.drawPath(
    Path()
      ..moveTo(5.4, -20)
      ..quadraticBezierTo(9.6, -22.8, 12.8, -20.4),
    _stroke(Paint()..color = sac, 1.1),
  );
  c.drawLine(
    const Offset(12, -9.7),
    const Offset(14.4, -9.7),
    _stroke(Paint()..color = const Color(0xFF8E2A22), 1),
  );
  el._deri(
    Path()
      ..moveTo(13.2, -24)
      ..quadraticBezierTo(6.6, -23, 4, -17)
      ..quadraticBezierTo(2.4, -11, 3.4, -5)
      ..quadraticBezierTo(-1, -3, -6, -5)
      ..cubicTo(-12, -11, -11, -29, 2, -31)
      ..cubicTo(9, -32, 13.6, -29, 13.2, -24)
      ..close(),
    sac,
    kontur: 0.8,
  );
  for (var i = 0; i < 6; i++) {
    final q = 2.5 + i * 0.30;
    el._delik(Offset(2 + 9.6 * math.cos(q), -17 + 11 * math.sin(q)), 0.6);
  }
  // Zülüf, küpe.
  c.drawPath(
    Path()
      ..moveTo(3.4, -13)
      ..cubicTo(3, -8, 5, -5.6, 6.6, -7)
      ..quadraticBezierTo(7, -8.6, 5.6, -8.4),
    _stroke(Paint()..color = sac, 1.4),
  );
  c.drawCircle(const Offset(1.6, -5.4), 1.6, Paint()..color = altin);
  el._delik(const Offset(1.6, -5.4), 0.6);
  final t = tac ? 1.35 : 1.0;
  c.save();
  c.translate(3.4, -25);
  c.rotate(-0.10);
  c.scale(t);
  el._deri(
    Path()
      ..moveTo(-11, 1)
      ..quadraticBezierTo(-13, -7, -8.6, -10)
      ..quadraticBezierTo(-6, -8, -4.8, -5.6)
      ..quadraticBezierTo(-3.6, -13, 0, -16)
      ..quadraticBezierTo(3.6, -13, 4.8, -6)
      ..quadraticBezierTo(6.4, -9, 9.4, -10)
      ..quadraticBezierTo(12, -6, 10, 0)
      ..quadraticBezierTo(0, -4.6, -11, 1)
      ..close(),
    altin,
    kontur: 0.8,
  );
  el._delik(const Offset(0, -10.6), 1.2);
  el._delik(const Offset(-8.6, -5.6), 0.9);
  el._delik(const Offset(8.4, -5.6), 0.9);
  c.drawCircle(const Offset(0, -6), 1.7, Paint()..color = nar);
  c.restore();
  if (tac) tuy(const Offset(3, -45), -2.0, 21, 3.4, cam);
  c.restore();
  kol(0.55 + 1.05 * uzat + 0.75 * sus, 0.75 - 0.35 * uzat + 1.55 * sus, 0);
  // Eteğinden dökülen ışık.
  if (!golge) {
    for (var i = 0; i < 11; i++) {
      final k = (time * 0.5 + i / 11) % 1;
      c.drawCircle(
        Offset(-34 - (i * 17 % 30) - 26 * k, 44 + (i * 7 % 9) + 26 * k),
        1.5 * (1 - k) + 0.3,
        Paint()..color = _zIsik.withValues(alpha: 0.95 * (1 - k) * g),
      );
    }
  }
  c.restore();
}

/// Albastı (al karısı): iki büklüm, uzun pençeli, al saçları yer yer
/// kabarmış; paçavraları dumana karışır, gözleri kor. Ayak hizası
/// orijinde, boyu ~150; sağa bakar. [uzan] pençesini uzatır.
void _zAlbasti(
  Canvas c,
  Offset o,
  double s,
  double time, {
  bool sol = true,
  double uzan = 0,
  double kork = 0,
  bool golge = false,
}) {
  final nef = math.sin(time * 1.5);
  c.save();
  c.translate(o.dx, o.dy + 2.4 * s * math.sin(time * 1.1));
  if (!golge)
    c.drawCircle(
      Offset(0, -80 * s),
      130 * s,
      Paint()
        ..shader = ui.Gradient.radial(Offset(0, -80 * s), 130 * s, [
          const Color(0xFF7A1A10).withValues(alpha: 0.38 * (1 - 0.5 * kork)),
          const Color(0x007A1A10),
        ]),
    );
  c.scale(sol ? -s : s, s);
  const kontur = Color(0xFF14060A);
  void parca(Path p, Color r0, Color r1, Offset a, Offset b, {double w = 1}) {
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(a, b, [r0, r1]));
    c.drawPath(
      p,
      _stroke(Paint()..color = kontur, w)..strokeJoin = StrokeJoin.round,
    );
  }

  // Saçlar: arkada kabaran al yığın.
  void sac(int n, double kat, Color r0, Color r1) {
    for (var i = 0; i < n; i++) {
      final t = i / (n - 1);
      final q = math.sin(time * 1.3 + i * 0.9 + kat);
      final b = 62 + 26 * math.sin(math.pi * t) + 6 * q;
      final yon = -2.9 + 2.1 * (1 - t) * 0.55 + 1.25 * t + 0.09 * q;
      final p0 = Offset(20 - 9 * t, -128 + 9 * t);
      final d = Offset(math.cos(-yon), math.sin(-yon));
      final nn = Offset(-d.dy, d.dx);
      final m = p0 + d * b * 0.5 + nn * (13 * math.sin(i * 1.7 + time));
      final u = p0 + d * b + nn * (9 * math.sin(i * 2.3 + time * 1.2));
      parca(
        Path()
          ..moveTo((p0 + nn * 5).dx, (p0 + nn * 5).dy)
          ..quadraticBezierTo((m + nn * 7).dx, (m + nn * 7).dy, u.dx, u.dy)
          ..quadraticBezierTo(
            (m - nn * 5).dx,
            (m - nn * 5).dy,
            (p0 - nn * 5).dx,
            (p0 - nn * 5).dy,
          )
          ..close(),
        i.isEven ? r0 : r1,
        Color.lerp(i.isEven ? r0 : r1, const Color(0xFF3A0A0A), 0.6)!,
        p0,
        u,
        w: 0.8,
      );
    }
  }

  sac(13, 0, const Color(0xFF8E2418), const Color(0xFF5E1610));
  // Paçavra: aşağısı dumana erir.
  final pac = Path()
    ..moveTo(6, -108)
    ..cubicTo(-16, -108, -30, -86, -30, -62)
    ..cubicTo(-32, -40, -40, -20, -48 + 3 * nef, 2);
  for (var i = 0; i < 6; i++) {
    final x = -48.0 + i * 13;
    pac
      ..lineTo(x + 7 + 2 * math.sin(time * 1.7 + i), -14.0 - (i % 2) * 7)
      ..lineTo(x + 13 + 3 * math.sin(time * 1.4 + i), 4.0 - (i % 3) * 5);
  }
  pac
    ..cubicTo(24, -30, 20, -60, 25, -84)
    ..quadraticBezierTo(24, -102, 6, -108)
    ..close();
  c.drawPath(
    pac,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -108),
        const Offset(0, 6),
        const [Color(0xFF6E1812), Color(0xFF34100C), Color(0x5534100C)],
        const [0, 0.65, 1],
      ),
  );
  c.drawPath(
    pac,
    _stroke(
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -60),
          const Offset(0, 0),
          const [kontur, Color(0x0014060A)],
        ),
      1.1,
    ),
  );
  for (var i = 0; i < 5; i++) {
    c.drawPath(
      Path()
        ..moveTo(-12.0 + i * 7, -92)
        ..quadraticBezierTo(-24.0 + i * 9, -52, -32.0 + i * 12 + 3 * nef, -14),
      _stroke(Paint()..color = const Color(0x66FFB070), 1),
    );
  }
  // Al entarisine işli: nazar gözleri ters döner, çengeller tutar.
  for (final (x, y, m, b) in const [
    (-8.0, -82.0, _Mo.cengel, 7.0),
    (8.0, -66.0, _Mo.goz, 7.0),
    (-15.0, -58.0, _Mo.goz, 7.0),
    (2.0, -46.0, _Mo.cengel, 7.0),
    (-23.0, -33.0, _Mo.cengel, 6.6),
    (-5.0, -26.0, _Mo.goz, 6.6),
    (12.0, -30.0, _Mo.cengel, 6.0),
  ]) {
    _mCiz(
      c,
      m,
      Offset(x + nef, y),
      b,
      a: 0.72 * (1 - 0.4 * (y + 82) / 82),
      rot: 0.12,
    );
  }
  for (var i = 0; i < 9; i++) {
    final k = (time * 0.4 + i / 9) % 1;
    final m = Offset(-44 + (i * 31 % 62) - 20 * k, -2 + 10 * math.sin(i * 2.0));
    c.drawCircle(
      m,
      9 + 13 * k,
      Paint()
        ..shader = ui.Gradient.radial(m, 9 + 13 * k, [
          const Color(0xFF1A0906).withValues(alpha: 0.5 * (1 - k)),
          const Color(0x001A0906),
        ]),
    );
  }
  // Kollar: ince, uzun; pençeler.
  void kol(Offset om, double a0, double a1, double k) {
    final d = om + Offset(math.cos(a0), math.sin(a0)) * 33;
    final e = d + Offset(math.cos(a0 + a1), math.sin(a0 + a1)) * 34;
    final r = Color.lerp(const Color(0xFF5E3826), const Color(0xFF2A130C), k)!;
    for (final (w, q) in [(8.4, kontur), (6.4, r)]) {
      c.drawPath(
        Path()
          ..moveTo(om.dx, om.dy)
          ..lineTo(d.dx, d.dy)
          ..lineTo(e.dx, e.dy),
        _stroke(Paint()..color = q, w)..strokeJoin = StrokeJoin.round,
      );
    }
    final y = a0 + a1;
    for (var i = 0; i < 4; i++) {
      final q = y - 0.55 + i * 0.36 + 0.10 * math.sin(time * 2.6 + i);
      final m = e + Offset(math.cos(q), math.sin(q)) * 9;
      final t = m + Offset(math.cos(q + 0.5), math.sin(q + 0.5)) * 11;
      c.drawPath(
        Path()
          ..moveTo(e.dx, e.dy)
          ..lineTo(m.dx, m.dy)
          ..lineTo(t.dx, t.dy),
        _stroke(Paint()..color = kontur, 3.8)..strokeJoin = StrokeJoin.round,
      );
      c.drawLine(e, m, _stroke(Paint()..color = r, 2.5));
      c.drawLine(m, t, _stroke(Paint()..color = const Color(0xFFD8A468), 1.6));
    }
  }

  kol(
    const Offset(8, -98),
    0.75 - 0.75 * uzan - 0.7 * kork,
    0.25 - 0.5 * uzan,
    0.6,
  );
  // Baş: çökük yanak, sivri çene, kor gözler.
  c.save();
  c.translate(22, -118);
  c.rotate(0.12 + 0.05 * nef - 0.35 * kork);
  parca(
    Path()
      ..moveTo(-10, 6)
      ..cubicTo(-15, -8, -8, -22, 6, -22)
      ..cubicTo(15, -21, 18, -14, 17, -8)
      ..lineTo(24, -1)
      ..lineTo(17, 2)
      ..lineTo(18, 7)
      ..lineTo(13, 10)
      ..quadraticBezierTo(14, 17, 9, 20)
      ..cubicTo(2, 18, -6, 14, -10, 6)
      ..close(),
    const Color(0xFF7E4E34),
    const Color(0xFF3A1C12),
    const Offset(0, -22),
    const Offset(0, 20),
  );
  c.drawPath(
    Path()
      ..moveTo(1, 4)
      ..quadraticBezierTo(6, 8, 10, 6),
    _stroke(Paint()..color = const Color(0x99301408), 1.2),
  );
  c.drawPath(
    Path()
      ..moveTo(17, 7)
      ..lineTo(6, 9 + 1.2 * nef)
      ..lineTo(13, 12)
      ..close(),
    Paint()..color = const Color(0xFF2A0608),
  );
  for (final x in const [9.0, 13.0]) {
    c.drawPath(
      Path()
        ..moveTo(x - 1, 8.4)
        ..lineTo(x, 11.6)
        ..lineTo(x + 1.2, 8)
        ..close(),
      Paint()..color = const Color(0xFFFFDFA8),
    );
  }
  const g = Offset(9.4, -7);
  final kor = 0.75 + 0.25 * math.sin(time * 4.3);
  c.drawCircle(
    g,
    17,
    Paint()
      ..shader = ui.Gradient.radial(g, 17, [
        const Color(0xFFFF6A28).withValues(alpha: 0.95 * kor),
        const Color(0x00FF6A28),
      ]),
  );
  c.drawPath(
    Path()
      ..moveTo(4, -7)
      ..quadraticBezierTo(9, -12.4, 14.4, -7.4)
      ..quadraticBezierTo(9, -4, 4, -7)
      ..close(),
    Paint()..color = const Color(0xFFFFE89A),
  );
  c.drawCircle(
    g.translate(1, -0.4),
    1.4,
    Paint()..color = const Color(0xFF3A0A06),
  );
  c.drawPath(
    Path()
      ..moveTo(2, -10)
      ..quadraticBezierTo(8, -17, 16, -12),
    _stroke(Paint()..color = kontur, 2),
  );
  parca(
    Path()
      ..moveTo(17, -13)
      ..cubicTo(14, -28, -10, -28, -15, -14)
      ..quadraticBezierTo(-17, 0, -11, 9)
      ..quadraticBezierTo(-9, -6, 2, -13)
      ..quadraticBezierTo(10, -17, 17, -13)
      ..close(),
    const Color(0xFFA8301E),
    const Color(0xFF8A1A14),
    const Offset(0, -26),
    const Offset(-8, 8),
    w: 0.8,
  );
  // Alınlığı: dizi dizi eski paralar.
  for (var i = 0; i < 6; i++) {
    final o = Offset(
      16.4 - i * 5.2,
      -13.6 + 0.9 * i + 0.35 * (i - 2) * (i - 2),
    );
    c.drawCircle(o, 2.5, Paint()..color = const Color(0xFFD89A3C));
    c.drawCircle(o, 2.5, _stroke(Paint()..color = kontur, 0.7));
    c.drawCircle(o, 0.8, Paint()..color = kontur);
  }
  c.restore();
  sac(6, 2.4, const Color(0xFFA8301E), const Color(0xFF7A1C14));
  // Alnına düşen tutamlar.
  for (var i = 0; i < 4; i++) {
    final q = 2 * math.sin(time * 1.5 + i);
    parca(
      Path()
        ..moveTo(16.0 - i * 5, -140)
        ..cubicTo(
          28.0 - i * 5,
          -138,
          30.0 - i * 6 + q,
          -122,
          25.0 - i * 6 + q,
          -104 + i * 4,
        )
        ..cubicTo(23.0 - i * 6, -120, 18.0 - i * 5, -130, 8.0 - i * 5, -134)
        ..close(),
      const Color(0xFFA8301E),
      const Color(0xFF5E1610),
      const Offset(20, -140),
      const Offset(20, -104),
      w: 0.7,
    );
  }
  kol(
    const Offset(14, -94),
    0.95 - 0.95 * uzan - 0.9 * kork + 0.05 * nef,
    0.10 - 0.28 * uzan - 0.5 * kork,
    0,
  );
  c.restore();
}

/// Erlik: yerin dibinin efendisi. Karşıdan; boğa boynuzlu, demir taçlı,
/// kara sakalı göğsüne iner. Ayakları orijinde, boyu ~200. [uyan] gözleri
/// ve göğsündeki köz.
void _zErlik(Canvas c, Offset o, double s, double time, {double uyan = 1}) {
  final nef = math.sin(time * 0.9);
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  c.drawCircle(
    const Offset(0, -130),
    170,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(0, -130), 170, [
        const Color(0xFF6A2430).withValues(alpha: 0.62 * uyan),
        const Color(0x006A2430),
      ]),
  );
  final el = _Deri(c, 1);
  void deri(Path p, Color r, {double w = 1.4}) => el._deri(p, r, kontur: w);
  // Pelerin: iki yana dağ gibi yayılır.
  final pel = Path()
    ..moveTo(0, -150 - nef)
    ..cubicTo(-46, -152, -66, -128, -74, -92)
    ..cubicTo(-84, -50, -98, -20, -112, 6)
    ..lineTo(112, 6)
    ..cubicTo(98, -20, 84, -50, 74, -92)
    ..cubicTo(66, -128, 46, -152, 0, -150 - nef)
    ..close();
  deri(pel, const Color(0xFF2E2438), w: 2);
  c.save();
  c.clipPath(pel);
  for (var i = -5; i <= 5; i++) {
    c.drawPath(
      Path()
        ..moveTo(i * 9.0, -128)
        ..quadraticBezierTo(i * 14.0 + 3 * nef, -60, i * 21.0, 8),
      _stroke(Paint()..color = const Color(0x667A5A7E), 1.2),
    );
  }
  // Pelerininin ucunda koçboynuzu kuşağı, omuzdan inen çengeller.
  for (var i = -4; i <= 4; i++) {
    _mCiz(
      c,
      i.isEven ? _Mo.koc : _Mo.yildiz,
      Offset(i * 23.0, -50 + 0.9 * i * i),
      8.4,
      a: 0.62,
      rot: i * 0.045,
    );
  }
  for (final y in const [-1.0, 1.0]) {
    for (var i = 0; i < 2; i++) {
      _mCiz(
        c,
        _Mo.cengel,
        Offset(y * (56 + i * 10), -96 + i * 18),
        6.4,
        a: 0.5,
        ters: y < 0,
      );
    }
  }
  // Etekte közden damarlar.
  for (var i = 0; i < 7; i++) {
    final x = -90.0 + i * 30;
    c.drawPath(
      Path()
        ..moveTo(x, 8)
        ..lineTo(x + 7, -9)
        ..lineTo(x + 1, -21)
        ..lineTo(x + 9, -35),
      _stroke(
        Paint()
          ..color = const Color(0xFFE0602A)
              .withValues(alpha: (0.4 + 0.3 * math.sin(time * 2 + i)) * uyan),
        1.8,
      ),
    );
  }
  c.restore();
  // Omuz zırhı, göğüs.
  for (final y in const [-1.0, 1.0]) {
    for (var i = 2; i >= 0; i--) {
      deri(
        Path()
          ..moveTo(y * 20, -146 + i * 9)
          ..quadraticBezierTo(
            y * (50 + i * 6),
            -152 + i * 9,
            y * (64 + i * 7),
            -122 + i * 13,
          )
          ..quadraticBezierTo(y * 42, -128 + i * 11, y * 20, -128 + i * 9)
          ..close(),
        Color.lerp(const Color(0xFF5E5868), const Color(0xFF3A3444), i / 2)!,
      );
    }
    for (var i = 0; i < 3; i++) {
      el._delik(Offset(y * (34 + i * 10), -142.0 + i * 4), 1.6);
    }
  }
  deri(
    Path()
      ..moveTo(-24, -140)
      ..lineTo(24, -140)
      ..lineTo(30, -84)
      ..quadraticBezierTo(0, -70, -30, -84)
      ..close(),
    const Color(0xFF4A2A34),
  );
  // Kolları önünde, asasında.
  deri(
    el._uzuv(const Offset(0, 0), const Offset(0, -176), 4.4, 4),
    const Color(0xFF4A3A3A),
  );
  for (final y in const [-1.0, 1.0]) {
    deri(
      Path()
        ..moveTo(y * 50, -124)
        ..cubicTo(y * 58, -100, y * 44, -84, y * 8, -84 + (y > 0 ? 0 : 13))
        ..lineTo(y * 6, -70 + (y > 0 ? 0 : 13))
        ..cubicTo(y * 44, -62, y * 76, -78, y * 70, -114)
        ..close(),
      const Color(0xFF3A2E44),
    );
    for (var i = 0; i < 4; i++) {
      deri(
        el._uzuv(
          Offset(y * 8, -82.0 + (y > 0 ? 0 : 13) + i * 4.0),
          Offset(-y * 6, -82.0 + (y > 0 ? 0 : 13) + i * 4.0),
          2.6,
          2.2,
        ),
        const Color(0xFF8A7078),
        w: 0.8,
      );
    }
  }
  // Asasına dolanan kara yılan: Erlik'in kamçısı.
  for (var i = 0; i < 26; i++) {
    final t = i / 25;
    final q = t * 4.6 * math.pi + time * 0.5;
    if (math.cos(q) < -0.15) continue;
    final o = Offset(8.6 * math.sin(q), -10 - 52 * t);
    c.drawCircle(o, 4.4 - 1.6 * (1 - t), Paint()..color = _Deri._kontur);
    c.drawCircle(
      o,
      3.2 - 1.4 * (1 - t),
      Paint()..color = const Color(0xFF3E5230),
    );
    if (i.isEven) c.drawCircle(o, 0.9, Paint()..color = _zIsik);
  }
  // Boynuzlar.
  for (final y in const [-1.0, 1.0]) {
    final b = Path()
      ..moveTo(y * 14, -190)
      ..cubicTo(y * 46, -188, y * 74, -204, y * 70, -246)
      ..cubicTo(y * 62, -222, y * 44, -210, y * 15, -211)
      ..close();
    deri(b, const Color(0xFFB8A080), w: 1.8);
    c.save();
    c.clipPath(b);
    for (var i = 0; i < 7; i++) {
      c.drawArc(
        Rect.fromCircle(
          center: Offset(y * (20 + i * 8), -200.0 - i * i * 0.6),
          radius: 12,
        ),
        y > 0 ? -0.9 : math.pi - 0.9,
        1.8,
        false,
        _stroke(Paint()..color = const Color(0x994A3828), 1.4),
      );
    }
    c.restore();
  }
  // Yüz: kaşların altında iki köz.
  deri(
    Path()
      ..moveTo(-21, -196)
      ..cubicTo(-26, -170, -20, -152, 0, -146)
      ..cubicTo(20, -152, 26, -170, 21, -196)
      ..quadraticBezierTo(0, -208, -21, -196)
      ..close(),
    const Color(0xFF7A6068),
  );
  for (final y in const [-1.0, 1.0]) {
    final g = Offset(y * 9.4, -179);
    if (uyan > 0.02) {
      c.drawCircle(
        g,
        20,
        Paint()
          ..shader = ui.Gradient.radial(g, 20, [
            const Color(0xFFFF5A28).withValues(alpha: 0.9 * uyan),
            const Color(0x00FF5A28),
          ]),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(y * 3.6, -177)
        ..quadraticBezierTo(y * 9, -183 - 1.4 * uyan, y * 15.6, -182)
        ..quadraticBezierTo(y * 10, -174.6, y * 3.6, -177)
        ..close(),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF2A161A),
          const Color(0xFFFFD880),
          uyan,
        )!,
    );
    c.drawPath(
      Path()
        ..moveTo(y * 1.6, -180)
        ..quadraticBezierTo(y * 9, -189, y * 19, -188),
      _stroke(Paint()..color = const Color(0xFF14080C), 3.6),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(-2, -180)
      ..lineTo(-5, -167)
      ..lineTo(5, -167),
    _stroke(Paint()..color = const Color(0xFF3A2228), 1.6),
  );
  // Sakal: göğsüne iner, uçları duman.
  for (var i = 0; i < 9; i++) {
    final t = (i - 4) / 4;
    final f = 3 * math.sin(time * 1.1 + i);
    deri(
      Path()
        ..moveTo(t * 17 - 5, -166 - 6 * t.abs())
        ..cubicTo(
          t * 24 - 6,
          -140,
          t * 20 - 5 + f,
          -118,
          t * 14 + f,
          -92 + 16 * t.abs(),
        )
        ..cubicTo(
          t * 24 + 5 + f,
          -118,
          t * 26 + 5,
          -142,
          t * 17 + 5,
          -166 - 6 * t.abs(),
        )
        ..close(),
      i.isEven ? const Color(0xFF241A2A) : const Color(0xFF3A2E40),
      w: 0.9,
    );
  }
  // Kulağına dek kıvrılan bıyık, yaban domuzu dişleri.
  for (final y in const [-1.0, 1.0]) {
    deri(
      Path()
        ..moveTo(y * 1, -166)
        ..cubicTo(y * 12, -171, y * 24, -160, y * 33, -170)
        ..cubicTo(y * 40, -178, y * 34, -186, y * 28, -181)
        ..cubicTo(y * 33, -180, y * 32, -174, y * 28, -172)
        ..cubicTo(y * 20, -170, y * 12, -158, y * 1, -161)
        ..close(),
      const Color(0xFF2E2230),
      w: 0.9,
    );
    deri(
      Path()
        ..moveTo(y * 6, -160)
        ..quadraticBezierTo(y * 15, -162, y * 16, -176)
        ..quadraticBezierTo(y * 9, -170, y * 5, -165)
        ..close(),
      const Color(0xFFF4DCA8),
      w: 0.8,
    );
  }
  // Demir taç.
  final t = Path()..moveTo(-24, -192);
  for (var i = 0; i < 5; i++) {
    t
      ..lineTo(-25.0 + i * 11.4, -217.0 - (i == 2 ? 13 : (i.isOdd ? 0 : 3)))
      ..lineTo(-18.0 + i * 11.4, -205);
  }
  t
    ..lineTo(25, -218)
    ..lineTo(24, -192)
    ..quadraticBezierTo(0, -204, -24, -192)
    ..close();
  deri(t, const Color(0xFF6A6470), w: 1.7);
  final tm = const Offset(0, -207);
  c.drawCircle(
    tm,
    5,
    Paint()
      ..color = Color.lerp(
        const Color(0xFF4A1A14),
        const Color(0xFFFF7A38),
        uyan * (0.7 + 0.3 * math.sin(time * 3)),
      )!,
  );
  c.restore();
}

/// Ateşli dev: iri göğüslü, kısa bacaklı, sırım gibi kollu; alnında kısa
/// boynuzlar, çenesinden taşan dişler, saçı alev. Ayakları orijinde,
/// [h] boyu; sağa bakar. Kol açıları: 0 aşağı, artı ileri.
void _zDev(
  Canvas c,
  Offset ayak,
  double h,
  double time, {
  (double, double) on = (0.5, 0.6),
  (double, double) arka = (-0.2, 0.5),
  double egim = 0,
  double adim = 0,
  bool flip = false,
  double rot = 0,
  double ates = 1,
  double uyku = 0,
  bool golge = false,
}) {
  c.save();
  c.translate(ayak.dx, ayak.dy);
  if (rot != 0) {
    c.translate(0, -0.46 * h);
    c.rotate(rot);
    c.translate(0, 0.46 * h);
  }
  c.scale(flip ? -h / 100 : h / 100, h / 100);
  if (ates > 0 && !golge) {
    c.drawCircle(
      const Offset(0, -56),
      84,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(0, -56), 84, [
          const Color(0xFFFFA040).withValues(alpha: 0.42 * ates),
          const Color(0x00FF8A30),
        ]),
    );
  }
  const kontur = Color(0xFF1E0806);
  void parca(Path p, Color r0, Color r1, Offset a, Offset b, [double w = 1]) {
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(a, b, [r0, r1]));
    c.drawPath(
      p,
      _stroke(Paint()..color = kontur, w)..strokeJoin = StrokeJoin.round,
    );
  }

  const ten = Color(0xFF74321C), koyu = Color(0xFF2C100A);
  void uzuv(Offset a, Offset b, double r0, double r1, double k) => parca(
    _Deri(c, 1)._uzuv(a, b, r0, r1),
    Color.lerp(ten, koyu, 0.15 + k)!,
    Color.lerp(ten, koyu, 0.55 + k * 0.4)!,
    a,
    b,
  );
  // Bacaklar.
  for (final (x, k) in [(-adim, 0.45), (adim, 0.0)]) {
    final y = Offset(x * 1.5 + (k > 0 ? -7 : 8), -4);
    final d = Offset(x * 0.8 + (k > 0 ? -7 : 9), -17);
    uzuv(Offset(k > 0 ? -6 : 6, -34), d, 10, 8, k);
    uzuv(d, y, 7.6, 5.6, k);
    parca(
      Path()
        ..moveTo(y.dx - 7, 0)
        ..cubicTo(y.dx - 8, -9, y.dx + 4, -9, y.dx + 13, -3)
        ..quadraticBezierTo(y.dx + 15, 0, y.dx + 12, 0)
        ..close(),
      Color.lerp(ten, koyu, 0.3 + k)!,
      koyu,
      Offset(0, -9),
      Offset.zero,
    );
  }
  c.save();
  c.translate(0, -32);
  c.rotate(egim);
  c.translate(0, 32);
  void kol((double, double) q, double k) {
    final om = Offset(k > 0 ? -8 : 1, -71);
    final d = om + Offset(math.sin(q.$1), math.cos(q.$1)) * 21;
    final y = q.$1 + q.$2;
    final e = d + Offset(math.sin(y), math.cos(y)) * 21;
    uzuv(om, d, 9, 6.6, k);
    uzuv(d, e, 7.4, 5.4, k);
    // Bilezik ve yumruk.
    final n = Offset(math.sin(y), math.cos(y));
    c.drawLine(
      d + n * 13 + Offset(-n.dy, n.dx) * 6,
      d + n * 13 - Offset(-n.dy, n.dx) * 6,
      _stroke(Paint()..color = const Color(0xFF22140E), 4),
    );
    final m = e + n * 4;
    parca(
      Path()..addOval(Rect.fromCircle(center: m, radius: 7)),
      Color.lerp(ten, koyu, 0.1 + k)!,
      koyu,
      m.translate(-5, -5),
      m.translate(6, 7),
    );
    for (var i = 0; i < 3; i++) {
      final a = -0.6 + i * 0.6;
      c.drawLine(
        m,
        m + Offset(math.sin(y + a), math.cos(y + a)) * 6,
        _stroke(Paint()..color = const Color(0x991E0806), 0.9),
      );
    }
  }

  kol(arka, 0.45);
  // Gövde: fıçı göğüs, köz göbek.
  final nef = 1.2 * math.sin(time * 1.3);
  final gov = Path()
    ..moveTo(-15, -30)
    ..cubicTo(-28, -46, -30 - nef, -72, -17, -84)
    ..quadraticBezierTo(0, -92, 14, -83)
    ..cubicTo(26, -74, 30 + nef, -48, 17, -30)
    ..quadraticBezierTo(0, -24, -15, -30)
    ..close();
  parca(gov, ten, koyu, const Offset(6, -84), const Offset(-14, -26), 1.2);
  c.save();
  c.clipPath(gov);
  const gb = Offset(8, -50);
  final kor = 0.7 + 0.3 * math.sin(time * 2.7);
  c.drawCircle(
    gb,
    25,
    Paint()
      ..shader = ui.Gradient.radial(gb, 25, [
        const Color(0xFFFFB45A).withValues(alpha: (0.10 + 0.30 * ates) * kor),
        const Color(0x00FF8030),
      ]),
  );
  final cat = _stroke(
    Paint()
      ..color = const Color(0xFFFFD070)
          .withValues(alpha: (0.3 + 0.6 * ates) * kor),
    1.3,
  )..strokeJoin = StrokeJoin.round;
  for (final l in const [
    [(8.0, -50.0), (2.0, -58.0), (4.0, -66.0), (-3.0, -74.0)],
    [(8.0, -50.0), (17.0, -57.0), (18.0, -66.0), (26.0, -70.0)],
    [(8.0, -50.0), (-2.0, -46.0), (-9.0, -50.0), (-18.0, -44.0)],
    [(8.0, -50.0), (10.0, -41.0), (4.0, -34.0)],
    [(8.0, -50.0), (17.0, -45.0), (23.0, -48.0)],
  ]) {
    final p = Path()..moveTo(l.first.$1, l.first.$2);
    for (final o in l.skip(1)) {
      p.lineTo(o.$1, o.$2);
    }
    c.drawPath(p, cat);
  }
  // Göğüs ve kürek çizgisi.
  c.drawPath(
    Path()
      ..moveTo(-4, -70)
      ..quadraticBezierTo(8, -62, 22, -70),
    _stroke(Paint()..color = const Color(0x881E0806), 1.2),
  );
  c.restore();
  _mCiz(c, _Mo.burgu, const Offset(-14, -72), 7.5, a: 0.55, ters: true);
  // Post peştamal, demir kemer.
  final pes = Path()..moveTo(-20, -37);
  for (var i = 0; i < 6; i++) {
    pes
      ..lineTo(-22.0 + i * 7.6, -15.0 - (i % 2) * 3)
      ..lineTo(-18.0 + i * 7.6, -21);
  }
  pes
    ..lineTo(22, -37)
    ..quadraticBezierTo(0, -30, -20, -37)
    ..close();
  parca(
    pes,
    const Color(0xFF46301C),
    const Color(0xFF1C0E08),
    const Offset(0, -37),
    const Offset(0, -14),
  );
  final kem = Path()
    ..moveTo(-21, -41)
    ..quadraticBezierTo(0, -32, 23, -41)
    ..lineTo(22, -34)
    ..quadraticBezierTo(0, -25, -20, -34)
    ..close();
  parca(
    kem,
    const Color(0xFF5A4636),
    const Color(0xFF22140E),
    const Offset(0, -40),
    const Offset(0, -28),
  );
  c.drawCircle(
    const Offset(8, -33),
    4,
    Paint()..color = const Color(0xFFC08030),
  );
  c.drawCircle(const Offset(8, -33), 4, _stroke(Paint()..color = kontur, 0.9));
  _mCiz(c, _Mo.yildiz, const Offset(8, -33), 3, r: kontur);
  for (final (x, y) in const [(-14.0, -24.0), (-4.0, -21.0), (15.0, -23.0)]) {
    _mCiz(c, _Mo.koc, Offset(x, y), 4.4, a: 0.7);
  }
  // Baş: omuzlara gömülü.
  c.save();
  c.translate(7, -80);
  c.rotate(0.05 * math.sin(time * 1.1) - egim * 0.6);
  if (ates > 0) {
    for (final (x, q, b) in const [
      (-9.0, -0.75, 0.17),
      (-6.0, -0.3, 0.23),
      (0.0, 0.08, 0.25),
    ]) {
      c.save();
      c.translate(x, -7);
      c.rotate(q);
      _aAlev(c, Offset.zero, b * (0.45 + 0.55 * ates), time, 1, x.toInt() + 90);
      c.restore();
    }
  }
  final bas = Path()
    ..moveTo(-11, 2)
    ..cubicTo(-15, -12, -8, -21, 3, -21)
    ..cubicTo(10, -21, 14, -17, 14, -12)
    ..quadraticBezierTo(20, -9, 19, -5)
    ..lineTo(15, -4)
    ..quadraticBezierTo(21, 2, 17, 7)
    ..cubicTo(8, 12, -5, 11, -11, 2)
    ..close();
  parca(
    bas,
    const Color(0xFF83391F),
    koyu,
    const Offset(6, -20),
    const Offset(-4, 11),
  );
  // Kulak, kaş, göz, ağız, diş.
  parca(
    Path()
      ..moveTo(-5, -8)
      ..lineTo(-15, -14)
      ..lineTo(-7, -2)
      ..close(),
    ten,
    koyu,
    const Offset(-5, -10),
    const Offset(-15, -10),
    0.8,
  );
  // Kulağında halka.
  c.drawCircle(
    const Offset(-11, -6),
    3,
    _stroke(Paint()..color = const Color(0xFFE0A040), 1.3),
  );
  if (uyku < 0.5) {
    c.drawCircle(
      const Offset(9, -10),
      6,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(9, -10), 6, const [
          Color(0xEEFFD060),
          Color(0x00FF9030),
        ]),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(9, -10), width: 5, height: 3.4),
      Paint()..color = const Color(0xFFFFF0B0),
    );
    c.drawCircle(const Offset(10, -10), 1.1, Paint()..color = kontur);
  } else {
    c.drawPath(
      Path()
        ..moveTo(6, -10)
        ..quadraticBezierTo(9, -7.4, 12.4, -10),
      _stroke(Paint()..color = kontur, 1.3),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(3, -14 + 2 * uyku)
      ..quadraticBezierTo(9, -16, 15, -12),
    _stroke(Paint()..color = kontur, 3),
  );
  c.drawPath(
    Path()
      ..moveTo(18, 1)
      ..quadraticBezierTo(11, 5, 3, 1),
    _stroke(Paint()..color = kontur, 1.8),
  );
  for (final x in const [6.0, 14.0]) {
    parca(
      Path()
        ..moveTo(x - 1.8, 3)
        ..lineTo(x + 0.4, -4)
        ..lineTo(x + 2, 3)
        ..close(),
      const Color(0xFFFFDFA8),
      const Color(0xFFD0A060),
      Offset(x, -4),
      Offset(x, 3),
      0.6,
    );
  }
  // Boynuzlar.
  for (final x in const [-3.0, 8.0]) {
    parca(
      Path()
        ..moveTo(x - 3.4, -18)
        ..quadraticBezierTo(x - 2, -28, x + 7, -31)
        ..quadraticBezierTo(x + 3, -24, x + 4, -17)
        ..close(),
      const Color(0xFF7A5A38),
      const Color(0xFF38200F),
      Offset(x + 6, -30),
      Offset(x, -17),
      0.9,
    );
  }
  c.restore();
  kol(on, 0);
  c.restore();
  c.restore();
}

// --------------------------------------------------------- Kapadokya

/// Peri bacası: kara deri kesimi; katları ince oyma, kapısı ile
/// güvercinlikleri ışık geçirir. [uzak] deri incelir, bezin ışığı içinden
/// geçer. [yuz] başlığın altında uyuyan bir yüz oyulmuştur.
void _zBaca(
  Canvas c,
  double x,
  double dip,
  double h,
  double w,
  int t, {
  double uzak = 0,
  bool yuz = false,
}) => c.drawPicture(
  _sakli('baca $x $dip $h $w $t $uzak $yuz', (c) {
    double n(double v) => PerdePainter._noise1(v + t * 13.7) * 2 - 1;
    final isik = Paint()..color = _zIsik;
    final p = Path()..moveTo(x - w, dip + 40);
    double en(double k) =>
        w *
        (0.24 + 0.76 * math.pow(1 - k, 1.5)) *
        (1 + 0.05 * math.sin(k * 24));
    for (var i = 0; i <= 16; i++) {
      p.lineTo(x - en(i / 16) + 2 * n(i * 0.9), dip - h * i / 16);
    }
    for (var i = 16; i >= 0; i--) {
      p.lineTo(x + en(i / 16) + 2 * n(i * 0.9 + 40), dip - h * i / 16);
    }
    p
      ..lineTo(x + w, dip + 40)
      ..close();
    final bw = w * 0.50, by = dip - h;
    final bs = Path()
      ..moveTo(x - bw, by + bw * 0.16)
      ..cubicTo(
        x - bw * 1.18,
        by - bw * 0.42,
        x - bw * 0.5,
        by - bw * 0.98,
        x + bw * 0.1,
        by - bw * 0.96,
      )
      ..cubicTo(
        x + bw * 0.74,
        by - bw * 0.9,
        x + bw * 1.16,
        by - bw * 0.36,
        x + bw * 0.98,
        by + bw * 0.12,
      )
      ..quadraticBezierTo(x, by + bw * 0.34, x - bw, by + bw * 0.16)
      ..close();
    c.saveLayer(
      Rect.fromLTRB(x - w * 1.3, by - bw * 1.2, x + w * 1.3, dip + 42),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, math.pow(1 - uzak, 1.25).toDouble()),
    );
    c.drawPath(p, _zTas(by, dip));
    c.save();
    c.clipPath(p);
    for (var i = 1; i < 15; i++) {
      final y = dip - h * i / 15;
      final q = Path()..moveTo(x - w * 1.1, y);
      for (var xx = x - w; xx <= x + w * 1.1; xx += 8) {
        q.lineTo(xx, y + 3 * math.sin(xx / 13 + i) + 2 * n(xx * 0.05 + i));
      }
      c.drawPath(q, _aOyma(i % 4 == 0 ? 0.34 : 0.13, i % 4 == 0 ? 1.5 : 0.9));
    }
    if (uzak < 0.45) {
      for (var i = 0; i < 6; i++) {
        _aPencere(
          c,
          x - w * 0.16 + (i % 3) * w * 0.17,
          dip - h * (0.50 - (i ~/ 3) * 0.055),
          w * 0.085,
          h * 0.034,
          isik,
        );
      }
      final kap = Rect.fromLTWH(
        x - w * 0.15,
        dip - h * 0.18,
        w * 0.30,
        h * 0.18,
      );
      final r = RRect.fromRectAndCorners(
        kap,
        topLeft: Radius.circular(w * 0.15),
        topRight: Radius.circular(w * 0.15),
      );
      c.drawRRect(
        r,
        Paint()
          ..shader = ui.Gradient.linear(kap.topCenter, kap.bottomCenter, const [
            _zIsik,
            Color(0xFFB8692F),
          ]),
      );
      c.drawRRect(r.inflate(w * 0.045), _aOyma(0.4, 1));
    }
    c.restore();
    c.drawPath(p, _aOyma(0.26, 1));
    c.drawPath(bs, Paint()..color = const Color(0xFF180A05));
    c.drawPath(bs, _aOyma(0.34, 1));
    c.drawPath(
      Path()
        ..moveTo(x - bw * 0.62, by - bw * 0.36)
        ..quadraticBezierTo(x, by - bw * 0.66, x + bw * 0.6, by - bw * 0.28),
      _aOyma(0.3, 0.9),
    );
    if (yuz) {
      final f = by + h * 0.10;
      final k = _stroke(Paint()..color = _zIsik.withValues(alpha: 0.9), 1.9);
      for (final y in const [-1.0, 1.0]) {
        c.drawPath(
          Path()
            ..moveTo(x + y * w * 0.05, f)
            ..quadraticBezierTo(
              x + y * w * 0.13,
              f + 6,
              x + y * w * 0.21,
              f - 1,
            ),
          k,
        );
      }
      c.drawPath(
        Path()
          ..moveTo(x, f - 2)
          ..lineTo(x - w * 0.045, f + h * 0.07)
          ..lineTo(x + w * 0.04, f + h * 0.074),
        _aOyma(0.5, 1.3),
      );
      c.drawPath(
        Path()
          ..moveTo(x - w * 0.09, f + h * 0.112)
          ..quadraticBezierTo(x, f + h * 0.13, x + w * 0.10, f + h * 0.108),
        k,
      );
    }
    c.restore();
  }),
);

/// Ay: beze açılmış yuvarlak delik.
void _zAy(Canvas c, Offset o, double r) {
  c.drawCircle(
    o,
    r * 3.2,
    Paint()
      ..shader = ui.Gradient.radial(o, r * 3.2, const [
        Color(0x66FFD9A0),
        Color(0x00FFD9A0),
      ]),
  );
  c.drawCircle(o, r * 1.09, Paint()..color = const Color(0xFF4A2210));
  c.drawCircle(o, r, Paint()..color = const Color(0xFFFFE2B0));
}

/// Ova: kara deri; sırtı ince ışıklı, otları kesik.
void _zOva(Canvas c, double Function(double) y, {double koyu = 0}) {
  final p = Path()..moveTo(-60, 460);
  for (var x = -60.0; x <= 840; x += 10) {
    p.lineTo(x, y(x));
  }
  p
    ..lineTo(840, 460)
    ..close();
  c.drawPath(p, _zTas(y(390) - 10, 400, koyu: 0.3 + 0.7 * koyu));
  c.save();
  c.clipPath(p);
  c.drawPicture(
    _sakli(
      'ova $_mTakim ${y(0).round()} ${y(210).round()} ${y(430).round()} '
      '${y(777).round()}',
      (c) => _mZemin(c, y, _mTakim),
    ),
  );
  c.restore();
  if (koyu >= 1) return;
  final ot = _stroke(
    Paint()
      ..color = Color.lerp(
        const Color(0xFF3E2011),
        const Color(0xFF1C0C06),
        koyu,
      )!,
    1.3,
  );
  for (var i = 0; i < 38; i++) {
    final x = (i * 151 % 840) - 30.0;
    for (final d in const [-0.4, 0.0, 0.45]) {
      c.drawLine(
        Offset(x, y(x) + 1),
        Offset(x + d * 9, y(x) - 7 - (i % 4)),
        ot,
      );
    }
  }
}

double _zYer(double x) => 350 + 4 * math.sin(x / 83 + 1) + 2 * math.sin(x / 31);

/// Kapadokya'nın gecesi: ay, sıra sıra bacalar.
void _zVadi(
  Canvas c,
  double time, {
  double gece = 0.75,
  Offset ay = const Offset(640, 78),
}) {
  _zHava(c, gece, time, yildiz: 26);
  _zAy(c, ay, 23);
  _zDag(c, const Offset(150, 150), 420, 340, 0.45, tohum: 24);
  for (var i = 0; i < 13; i++) {
    _zBaca(
      c,
      -10 + i * 66.0,
      338,
      74.0 + (i * 37 % 62),
      26.0 + (i * 11 % 9),
      i,
      uzak: 0.58,
    );
  }
  _gSis(c, 220, 345, 0.6);
  for (final (i, (x, h, w)) in const [
    (70.0, 150.0, 42.0),
    (252.0, 118.0, 36.0),
    (470.0, 164.0, 44.0),
    (706.0, 140.0, 42.0),
  ].indexed) {
    _zBaca(c, x, 344, h, w, 20 + i, uzak: 0.26);
  }
  _gSis(c, 270, 350, 0.45);
}

// ------------------------------------------------------------------ p0

/// "Küçük Muşkara köyünün üstünde ay yükseliyordu."
void _zMuskara(Canvas c, double time, double u) {
  final k = _gEase(_span(u, 0.0, 0.95));
  final ay = Offset(560 + 20 * k, 300 - 206 * _gEase(_span(u, 0.10, 0.85)));
  _zHava(c, 0.72, time, yildiz: 24);
  _zAy(c, ay, 30);
  _zDag(c, const Offset(96, 92), 480, 352, 0.28, tohum: 25);
  _gSis(c, 230, 350, 0.55);
  // Köy: düz damlı taş evler, küçük bir mescit, yanan pencereler.
  c.drawPicture(
    _sakli('muskara', (c) {
      void ev(double x, double y, double w, double h, int t) {
        final r = Rect.fromLTRB(x, y - h, x + w, 372);
        c.drawRect(r, _zTas(y - h, y + 10, koyu: 0.12 + (t % 3) * 0.08));
        c.drawRect(r, _zCizgi(1.4));
        for (var j = 0; j < h ~/ 11; j++) {
          c.drawLine(
            Offset(x, y - h + 11 + j * 11.0),
            Offset(x + w, y - h + 11 + j * 11.0),
            _zCizgi(0.8, 0.35),
          );
        }
        c.drawRect(
          Rect.fromLTRB(x - 3, y - h - 5, x + w + 3, y - h + 1),
          _zTas(y - h - 5, y - h),
        );
        c.drawRect(
          Rect.fromLTRB(x - 3, y - h - 5, x + w + 3, y - h + 1),
          _zCizgi(1.2),
        );
        for (var i = 0; i < (w / 27).floor(); i++) {
          _aPencere(
            c,
            x + 15 + i * 25,
            y - h + 14,
            9,
            15,
            Paint()
              ..color = (i + t) % 3 == 0 ? const Color(0xFF3A1E12) : _zIsik,
          );
        }
        if (t.isEven) {
          c.drawRect(
            Rect.fromLTWH(x + w - 14, y - h - 18, 8, 14),
            _zTas(0, 1, koyu: 0.5),
          );
        }
      }

      ev(690, 332, 84, 62, 1);
      ev(608, 326, 70, 76, 2);
      ev(404, 330, 74, 58, 3);
      ev(740, 352, 90, 52, 4);
      // Mescit.
      c.drawRect(
        const Rect.fromLTRB(500, 262, 584, 372),
        _zTas(262, 350, koyu: 0.1),
      );
      c.drawRect(const Rect.fromLTRB(500, 262, 584, 372), _zCizgi(1.5));
      _aKubbeCiz(c, 542, 263, 38, 1);
      _aAlem(c, const Offset(542, 224), 0.8, 1);
      _aMinare(c, 596, 176, 4.6, 1, serefe: const [214], dip: 372);
      for (final x in const [518.0, 542.0, 566.0]) {
        _aPencere(c, x, 282, 11, 22, Paint()..color = _zIsik);
      }
      ev(450, 356, 78, 56, 5);
      ev(560, 360, 86, 50, 6);
      ev(652, 362, 72, 56, 8);
    }),
  );
  double yer(double x) =>
      _agLerp(232, 356, _gEase((x + 40) / 420)) + 4 * math.sin(x / 47);
  _zOva(c, yer, koyu: 0.12);
  // Yamacın karı aşağı indikçe erir.
  final kar = Path()..moveTo(-60, yer(-60) - 2);
  for (var x = -60.0; x <= 230; x += 8) {
    kar.lineTo(x, yer(x) - 2);
  }
  for (var x = 230.0; x >= -60; x -= 9) {
    kar.lineTo(
      x,
      yer(x) +
          (230 - x) * 0.20 +
          7 * math.sin(x * 0.21) * math.min(1, (230 - x) / 60),
    );
  }
  c.drawPath(kar..close(), Paint()..color = const Color(0xFFE8B070));
  final sx = _agLerp(-10, 318, _span(u, 0.0, 0.92));
  _agSaye(c, Offset(sx, yer(sx) + 4), 1.6, time, 1);
  _dKar(c, time, 0, 0.7 * (1 - _span(u, 0.25, 0.7)), n: 30);
  _zKelebekler(c, time, _span(u, 0.5, 0.8));
}

/// Ilık gecenin ateşböcekleri.
void _zKelebekler(Canvas c, double time, double a) {
  if (a <= 0) return;
  for (var i = 0; i < 12; i++) {
    final o = Offset(
      260 + (i * 97 % 520) + 26 * math.sin(time * 0.7 + i * 1.9),
      290 + (i * 41 % 60) + 14 * math.sin(time * 0.9 + i * 2.7),
    );
    final g = a * (0.45 + 0.55 * math.sin(time * 2.1 + i * 1.3).abs());
    c.drawCircle(
      o,
      9,
      Paint()
        ..shader = ui.Gradient.radial(o, 9, [
          const Color(0xFFFFE890).withValues(alpha: 0.7 * g),
          const Color(0x00FFE890),
        ]),
    );
    c.drawCircle(o, 1.4, _hole(g));
  }
}

// ------------------------------------------------------------------ p1

/// "Yağmurla rüzgâr eski yanardağların külünü oya oya taştan bacalar
/// yapmıştı." Atlar ülkesi.
void _zKapadokya(Canvas c, double time, double u) {
  final oy = _gEase(_span(u, 1.06, 1.52));
  final gun = _gEase(_span(u, 1.50, 1.66));
  _zHava(c, 0.35 + 0.3 * (1 - gun), time, yildiz: 10);
  // Uzakta sönmüş yanardağ: başta tüter.
  _zDag(c, const Offset(600, 88), 520, 344, 0.38, tohum: 26);
  if (oy < 1) {
    _katman2(
      c,
      1 - oy,
      () => _gDuman(c, const Offset(600, 92), time, 1.4, s: 1.5),
    );
  }
  _gSis(c, 220, 345, 0.55);
  void bacalar(bool arka) {
    final l = arka
        ? const [
            (40.0, 132.0, 38.0),
            (196.0, 108.0, 33.0),
            (330.0, 146.0, 40.0),
            (520.0, 116.0, 36.0),
            (650.0, 140.0, 40.0),
            (764.0, 112.0, 35.0),
          ]
        : const [
            (112.0, 232.0, 60.0),
            (432.0, 200.0, 54.0),
            (700.0, 246.0, 64.0),
          ];
    for (final (i, (x, h, w)) in l.indexed) {
      _zBaca(
        c,
        x,
        arka ? 344 : 356,
        h,
        w,
        40 + i + (arka ? 0 : 9),
        uzak: arka ? 0.30 : 0.0,
        yuz: !arka,
      );
    }
  }

  // Kül ovası yüksek başlar; yağmur ve rüzgâr oyar, bacalar kalır.
  for (final arka in const [true, false]) {
    if (oy >= 1) {
      bacalar(arka);
      continue;
    }
    final ust = arka ? 196.0 : 104.0;
    final kir = _agLerp(ust, 356, oy);
    c.save();
    bacalar(arka);
    // Henüz oyulmamış kütle: bacaların arasını doldurur.
    final m = Path()..moveTo(-60, 460);
    for (var x = -60.0; x <= 840; x += 8) {
      m.lineTo(
        x,
        kir +
            (12 + 34 * oy) *
                math.sin(x / 41 + (arka ? 2 : 0)) *
                math.sin(x / 17) *
                oy +
            3 * math.sin(x / 9),
      );
    }
    m
      ..lineTo(840, 460)
      ..close();
    c.drawPath(
      m,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, ust), const Offset(0, 360), [
          Color.lerp(
            const Color(0xFF4E2A16),
            const Color(0xFF9A5E30),
            arka ? 0.4 : 0,
          )!,
          Color.lerp(
            const Color(0xFF241109),
            const Color(0xFF7A4620),
            arka ? 0.4 : 0,
          )!,
        ]),
    );
    for (var j = 0; j < 9; j++) {
      final y = kir + 16 + j * 22;
      if (y > 350) break;
      final q = Path()..moveTo(-60, y);
      for (var x = -50.0; x <= 840; x += 12) {
        q.lineTo(x, y + 4 * math.sin(x / 60 + j));
      }
      c.drawPath(q, _zCizgi(j % 3 == 0 ? 3 : 1.1, 0.3));
    }
    c.restore();
  }
  final yag = _span(u, 1.04, 1.10) * (1 - _span(u, 1.42, 1.54));
  if (yag > 0) {
    _kBulutlar(c, 40, 240, 0.7, time * 26, tohum: 53, ara: 0.7);
    for (var i = 0; i < 70; i++) {
      final k = (time * 1.9 + i * 0.6180339) % 1;
      final p = Offset((i * 89 % 900) - 30 - 60 * k, 20 + 350 * k);
      c.drawLine(p, p.translate(-4, 20), _stroke(_hole(0.42 * yag), 1.3));
    }
    _kRuzgar(c, time, 0.6, yag);
  }
  _zOva(c, _zYer, koyu: 0.1);
  // Yılkı: güzel atlar.
  final kos = _span(u, 1.56, 1.98);
  if (kos > 0) {
    for (final (i, (d, h, don)) in const [
      (0.0, 92.0, (Color(0xFF5E3218), Color(0xFF381A0C))),
      (-104.0, 84.0, (Color(0xFF8A6440), Color(0xFF5A3A20))),
      (-186.0, 96.0, (Color(0xFF4A2C20), Color(0xFF2E1810))),
      (-300.0, 86.0, (Color(0xFF6E3E1E), Color(0xFF42200F))),
      (-392.0, 80.0, (Color(0xFF4E2A15), Color(0xFF2A130A))),
    ].indexed) {
      final x = -70 + d + 1290 * kos;
      if (x < -90 || x > 870) continue;
      final y = _zYer(x) + 12 + (i % 3) * 7;
      for (var j = 0; j < 5; j++) {
        final k = (time * 1.6 + j / 5 + i * 0.2) % 1;
        c.drawCircle(
          Offset(x - 40 - 50 * k, y - 4 - 14 * k),
          4 + 11 * k,
          Paint()
            ..color = const Color(0xFFE8C498).withValues(alpha: 0.38 * (1 - k)),
        );
      }
      _kAt(c, Offset(x, y), h, time + i * 0.23, kanatli: false, don: don);
    }
  }
  final sx = _agLerp(-30, 262, _span(u, 1.02, 1.4));
  _agSaye(c, Offset(sx, 372), 1.55, time, 1);
}

// ------------------------------------------------------------------ p2

/// "Bir bacanın tepesinde minicik bir ışık yandı… 'Ne zamandır gölge
/// görmemiştim.'"
void _zPeriGelir(Canvas c, double time, double u) {
  _zVadi(c, time);
  _zBaca(c, 566, 356, 238, 64, 60, yuz: true);
  _zBaca(c, 84, 356, 206, 58, 61);
  _zOva(c, _zYer, koyu: 0.3);
  final yan = _gEase(_span(u, 2.05, 2.12));
  final uc = _gEase(_span(u, 2.20, 2.44));
  const tepe = Offset(566, 90);
  const yan0 = Offset(384, 224);
  final o =
      Offset.lerp(tepe, yan0, uc)! +
      Offset(
        -70 * math.sin(math.pi * uc) * math.sin(uc * 5),
        -60 * math.sin(math.pi * uc),
      );
  if (uc < 1 && yan > 0) {
    // Önce minicik bir ışık; ardında kıvılcımdan iz.
    c.drawCircle(
      o,
      44 * yan,
      Paint()
        ..shader = ui.Gradient.radial(o, 44 * yan, [
          const Color(0xFFFFF4C8).withValues(alpha: 0.95 * yan),
          const Color(0x00FFF4C8),
        ]),
    );
    _fPirilti(c, o, 13 * yan * (0.8 + 0.2 * math.sin(time * 9)), yan);
  }
  for (var i = 0; i < 20; i++) {
    final t = uc - i * 0.028;
    if (t <= 0 || uc <= 0) break;
    final p =
        Offset.lerp(tepe, yan0, t)! +
        Offset(
          -70 * math.sin(math.pi * t) * math.sin(t * 5),
          -60 * math.sin(math.pi * t),
        );
    _fPirilti(c, p, 4.4 - i * 0.17, (1 - i / 20) * (1 - _span(u, 2.46, 2.6)));
  }
  final bel = _gEase(_span(u, 2.30, 2.46));
  if (bel > 0) {
    _katman2(
      c,
      bel,
      () => _zPeri(
        c,
        o,
        0.4 + 0.72 * bel,
        time,
        uzat: _gEase(_span(u, 2.52, 2.62)) * (0.8 + 0.2 * math.sin(time * 2)),
      ),
    );
  }
  _agSaye(
    c,
    Offset(214, _zYer(214) + 3),
    1.8,
    time,
    1,
    raise: 0.35 * _gEase(_span(u, 2.66, 2.76)),
  );
  _zKelebekler(c, time, 0.8);
}

// ------------------------------------------------------------------ p3

/// "Bir zamanlar devlerle savaştık, onları yerin altına sürdük." Peri
/// ışığını kısıp elini kaldırır: masal, beze düşen gölgelerle oynar.
void _zSavas(Canvas c, double time, double u) {
  final masal =
      _gEase(_span(u, 3.06, 3.16)) * (1 - _gEase(_span(u, 3.62, 3.74)));
  if (masal < 1)
    _katman2(c, 1 - masal, () => _zVadi(c, time, ay: const Offset(700, 70)));
  if (masal > 0) {
    // Bezin ortası ağarır: gölge oyunu başlar.
    const m = Offset(530, 210);
    c.drawCircle(
      m,
      360,
      Paint()
        ..shader = ui.Gradient.radial(m, 360, [
          const Color(0xFFFFE0A4).withValues(alpha: 0.42 * masal),
          const Color(0x00FFE0A4),
        ]),
    );
    final yar = _gEase(_span(u, 3.38, 3.46));
    final bat = _gEase(_span(u, 3.42, 3.60));
    final tit = 1.6 * math.sin(time * 2.3) + 0.8 * math.sin(time * 5.1);
    _zGolge(c, 0.86 * masal, () {
      c.translate(tit, 0);
      c.save();
      c.clipRect(const Rect.fromLTRB(-60, -60, 840, 352));
      for (final (i, (x, h, sol)) in const [
        (452.0, 178.0, false),
        (612.0, 222.0, true),
        (728.0, 158.0, true),
      ].indexed) {
        final q = math.sin(time * 2.6 + i * 2);
        _zDev(
          c,
          Offset(x + (570 - x) * 0.5 * bat, 352 + 250 * bat),
          h,
          time + i,
          egim: 0.08 + 0.05 * q * (1 - bat),
          on: (2.0 + 0.6 * q + 0.6 * bat, 0.4),
          arka: (0.9 - 0.5 * q + 1.4 * bat, 0.6),
          adim: 6,
          flip: sol,
          golge: true,
        );
      }
      c.restore();
      for (var i = 0; i < 5; i++) {
        final q = time * 0.8 + i * 1.3;
        _zPeri(
          c,
          Offset(
            372 + i * 84 + 20 * math.sin(q),
            70 + 30 * (i % 2) + 12 * math.cos(q * 1.4),
          ),
          0.50,
          time + i,
          sol: i > 2,
          uzat: 1,
          golge: true,
        );
      }
    });
    // Oklar: bezdeki ince kesikler.
    for (var i = 0; i < 10; i++) {
      final k = (time * 0.9 + i * 0.37) % 1;
      final a = Offset(390 + (i % 5) * 84, 104);
      final b = Offset(470 + (i % 5) * 58, 280);
      final p = Offset.lerp(a, b, k)!,
          q = Offset.lerp(a, b, math.min(1, k + 0.10))!;
      c.drawLine(
        p,
        q,
        _stroke(
          Paint()
            ..color = const Color(0xFFFFF0C8)
                .withValues(alpha: masal * math.sin(math.pi * k) * (1 - bat)),
          2,
        ),
      );
    }
    _katman2(c, masal, () {
      _zOva(c, (x) => _zYer(x) + 2, koyu: 0.5);
      if (yar > 0) {
        final p = Path()
          ..moveTo(570 - 180 * yar, 352)
          ..lineTo(510, 347)
          ..lineTo(558, 354)
          ..lineTo(614, 346)
          ..lineTo(570 + 180 * yar, 352)
          ..lineTo(612, 366 + 10 * yar)
          ..lineTo(560, 360 + 22 * yar)
          ..lineTo(504, 370)
          ..close();
        c.drawPath(
          p,
          Paint()
            ..shader = ui.Gradient.linear(
              const Offset(0, 346),
              const Offset(0, 384),
              const [_zIsik, Color(0xFF9A3A18)],
            ),
        );
      }
    });
  }
  if (masal < 1) _katman2(c, 1 - masal, () => _zOva(c, _zYer, koyu: 0.3));
  _zOvaOn(c);
  // Anlatan peri ve Sâye önde; sonunda ona uzun uzun bakar.
  final yak = _gEase(_span(u, 3.70, 3.84));
  _zPeri(
    c,
    Offset(300 - 44 * yak, 236),
    1.12 + 0.12 * yak,
    time,
    sol: masal < 0.5,
    uzat: math.max(masal, 0.6 * yak),
  );
  _agSaye(c, const Offset(140, 372), 1.85, time, 1);
}

/// Öndeki toprak set: masalın önünde kalır.
void _zOvaOn(Canvas c) {
  final p = Path()
    ..moveTo(-60, 366)
    ..quadraticBezierTo(150, 356, 330, 374)
    ..quadraticBezierTo(440, 386, 560, 440)
    ..lineTo(-60, 440)
    ..close();
  c.drawPath(
    p,
    _aDeri(
      356,
      410,
      1,
      ust: const Color(0xFF2A130A),
      alt: const Color(0xFF100604),
    ),
  );
  c.drawPath(
    Path()
      ..moveTo(-60, 366)
      ..quadraticBezierTo(150, 356, 330, 374)
      ..quadraticBezierTo(440, 386, 560, 440),
    _aOyma(0.5, 1.3),
  );
}

// ------------------------------------------------------------------ p4

/// Demir kapı: parmaklık, mızrak uçları, at nalı.
void _zDemir(Canvas c, double x, double y, double s) {
  c.save();
  c.translate(x, y);
  c.scale(s);
  void cubuk(Offset a, Offset b, double w) {
    c.drawLine(a, b, _stroke(Paint()..color = const Color(0xFF100604), w + 2));
    c.drawLine(a, b, _stroke(Paint()..color = const Color(0xFF2E1A10), w));
    c.drawLine(
      a.translate(-w * 0.2, 0),
      b.translate(-w * 0.2, 0),
      _stroke(Paint()..color = const Color(0xFFC48A4C), w * 0.22),
    );
  }

  for (var i = 0; i < 7; i++) {
    final xx = -48.0 + i * 16;
    cubuk(Offset(xx, 0), Offset(xx, -122), 4.4);
    final u = Path()
      ..moveTo(xx - 6, -120)
      ..quadraticBezierTo(xx - 7, -128, xx, -142)
      ..quadraticBezierTo(xx + 7, -128, xx + 6, -120)
      ..close();
    c.drawPath(u, Paint()..color = const Color(0xFF2E1A10));
    c.drawPath(u, _stroke(Paint()..color = const Color(0xFF100604), 1.4));
  }
  cubuk(const Offset(-56, -24), const Offset(56, -24), 5.4);
  cubuk(const Offset(-56, -100), const Offset(56, -100), 5.4);
  c.drawArc(
    const Rect.fromLTRB(-15, -80, 15, -46),
    math.pi * 0.82,
    math.pi * 1.36,
    false,
    _stroke(Paint()..color = const Color(0xFF100604), 8.4),
  );
  c.drawArc(
    const Rect.fromLTRB(-15, -80, 15, -46),
    math.pi * 0.82,
    math.pi * 1.36,
    false,
    _stroke(Paint()..color = const Color(0xFF5A3418), 5.8),
  );
  c.restore();
}

/// "Albastı geliyor! Demirin ardına saklan. O yalnız demirden korkar."
void _zAlbastiGelir(Canvas c, double time, double u) {
  final gel = _gEase(_span(u, 4.10, 4.62));
  final kork = _gEase(_span(u, 4.72, 4.82));
  _zVadi(c, time, gece: 1, ay: const Offset(420, 66));
  _zBaca(c, 700, 356, 230, 62, 62);
  // Al bir karartı vadiyi basar.
  c.drawCircle(
    const Offset(780, 300),
    420,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(780, 300), 420, [
        const Color(0xFF8A1A14).withValues(alpha: 0.46 * gel),
        const Color(0x008A1A14),
      ]),
  );
  _zOva(c, _zYer, koyu: 0.45);
  final ax = 880 - 420 * gel + 46 * kork;
  _zAlbasti(
    c,
    Offset(ax, _zYer(ax) + 2),
    1.24,
    time,
    uzan: _gEase(_span(u, 4.58, 4.68)) * (1 - kork),
    kork: kork,
  );
  _zBaca(c, 566, 366, 176, 52, 63);
  _zOva(c, (x) => 371 + 4 * math.sin(x / 71), koyu: 0.55);
  // Sâye kapının ardına geçer.
  final kac = _gEase(_span(u, 4.28, 4.50));
  final sx = _agLerp(236, 120, kac);
  _agSaye(
    c,
    Offset(sx, _zYer(sx) + 4),
    1.8,
    time,
    1,
    flip: kac > 0 && kac < 0.98,
    kneel: _gEase(_span(u, 4.52, 4.60)),
    jar: 1 - 0.7 * _span(u, 4.50, 4.58),
  );
  _zDemir(c, 142, 362, 1.0);
  if (kork > 0) {
    // Demirin ışıltısı onu geri iter.
    for (var i = 0; i < 6; i++) {
      final k = (time * 0.9 + i / 6) % 1;
      c.drawArc(
        Rect.fromCircle(center: const Offset(150, 290), radius: 40 + 170 * k),
        -0.6,
        1.2,
        false,
        _stroke(_hole(0.65 * kork * (1 - k)), 2.2),
      );
    }
  }
  _zPeri(
    c,
    Offset.lerp(const Offset(322, 226), const Offset(176, 176), kac)!,
    1.0 - 0.16 * kac,
    time,
    sol: u > 4.3,
    kork: 1,
  );
}

// ------------------------------------------------------------------ p5

/// Dördüncü perde: Periler.
void _zPeriler(Canvas c, double time, double u) {
  final k = _span(u, 5, 6);
  _gKamera(c, 1 + 0.07 * k, const Offset(470, 180), () {
    _zVadi(c, time, ay: const Offset(400, 76));
    _zBaca(c, 150, 356, 226, 60, 64, yuz: true);
    _zBaca(c, 612, 356, 250, 66, 65, yuz: true);
    _zBaca(c, 740, 362, 176, 50, 66);
    for (var i = 0; i < 7; i++) {
      final q = time * 0.36 + i * 0.9;
      _zPeri(
        c,
        Offset(
          400 + 260 * math.cos(q),
          158 + 58 * math.sin(q * 1.6) + (i % 3) * 16,
        ),
        0.40 + 0.10 * (i % 3),
        time + i * 0.7,
        sol: math.sin(q) > 0,
      );
    }
  });
  _zOva(c, _zYer, koyu: 0.3);
  final sx = 250 + 150 * _span(u, 5.02, 5.98);
  _agSaye(c, Offset(sx, _zYer(sx) + 4), 1.3, time, 1);
  _zKelebekler(c, time, 1);
}

// ================================================================= yer altı

/// Tüften oyulmuş kaya zemini: kesit. [deliklar] oyulan odalar.
void _zKaya(Canvas c, double ust, Path odalar) {
  final p = Path()..moveTo(-60, 470);
  for (var x = -60.0; x <= 840; x += 10) {
    p.lineTo(x, ust + 3 * math.sin(x / 57) + 1.6 * math.sin(x / 19));
  }
  p
    ..lineTo(840, 470)
    ..close();
  odalar = Path.combine(PathOperation.intersect, odalar, p);
  final k = Path.combine(PathOperation.difference, p, odalar);
  c.drawPath(
    odalar,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, ust),
        const Offset(0, 400),
        const [Color(0xFFE8B070), Color(0xFFB07038), Color(0xFF42200F)],
        const [0, 0.5, 1],
      ),
  );
  c.drawPath(
    k,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, ust),
        const Offset(0, 410),
        const [Color(0xFF3E2113), Color(0xFF241109), Color(0xFF100704)],
        const [0, 0.35, 1],
      ),
  );
  c.save();
  c.clipPath(k);
  for (var j = 0; j < 12; j++) {
    final y = ust + 18 + j * 27;
    final q = Path()..moveTo(-60, y);
    for (var x = -50.0; x <= 840; x += 14) {
      q.lineTo(x, y + 6 * math.sin(x / 71 + j * 1.3) + 2 * math.sin(x / 23));
    }
    c.drawPath(q, _aOyma(0.15, j % 3 == 0 ? 2.2 : 1));
  }
  for (var i = 0; i < 80; i++) {
    c.drawCircle(
      Offset((i * 157 % 860) - 30.0, ust + 12 + (i * 71 % 300)),
      1 + (i % 4) * 0.7,
      _zCizgi(1, 0.35)..style = PaintingStyle.fill,
    );
  }
  c.restore();
  c.drawPath(k, _zCizgi(2.2, 0.85));
  c.drawPath(odalar, _aOyma(0.45, 1.1));
}

Path _zOda(double l, double t, double r, double b, [double y = 20]) =>
    Path()..addRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(l, t, r, b),
        topLeft: Radius.circular(y),
        topRight: Radius.circular(y),
        bottomLeft: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ),
    );

Path _zBirlesik(List<Path> l) {
  var p = l.first;
  for (final q in l.skip(1)) {
    p = Path.combine(PathOperation.union, p, q);
  }
  return p;
}

// ------------------------------------------------------------------ u0

/// "Kandilcilerin fenerleri birer birer bir kuyunun ağzında
/// kayboluyordu."
void _zUchisar(Canvas c, double time, double u) {
  _zHava(c, 0.95, time, yildiz: 30);
  _zAy(c, const Offset(590, 74), 25);
  _zDag(c, const Offset(700, 150), 420, 330, 0.45, tohum: 27);
  for (var i = 0; i < 9; i++) {
    _zBaca(
      c,
      300 + i * 62.0,
      322,
      60.0 + (i * 41 % 46),
      22.0 + (i * 7 % 8),
      70 + i,
      uzak: 0.5,
    );
  }
  _gSis(c, 210, 340, 0.6);
  double yer(double x) => 336 + 4 * math.sin(x / 60);
  _zOva(c, yer, koyu: 0.4);
  // Kuyu bileziği.
  const kx = 640.0;
  // Fenerler sırayla iner.
  for (var i = 0; i < 5; i++) {
    final t = _span(u, 0.02 + i * 0.15, 0.30 + i * 0.15);
    final in_ = _span(u, 0.30 + i * 0.15, 0.38 + i * 0.15);
    if (in_ >= 1) continue;
    final x = 404 - i * 16 + (kx - 404 + i * 16) * t;
    c.save();
    c.clipRect(const Rect.fromLTRB(-60, -60, 840, 330));
    _tKandilci(
      c,
      Offset(
        x,
        yer(x) +
            2 +
            90 * in_ -
            16 *
                math.sin(
                  math.pi * 0.5 * math.min(1, math.max(0, (t - 0.9) * 10)),
                ),
      ),
      1.15,
      time,
      x / 1.15 / illustratedGuardStride(0) + i * 0.2,
      yuru: t < 1 ? 1 : 0,
    );
    c.restore();
  }
  c.drawPicture(
    _sakli('kuyu bilezigi', (c) {
      for (var i = 0; i < 6; i++) {
        final r = Rect.fromLTWH(kx - 45 + i * 15, 314, 15, 13);
        c.drawRect(r, _zTas(314, 340));
        c.drawRect(r, _zCizgi(1.2));
        final r2 = Rect.fromLTWH(kx - 48 + i * 16, 327, 16, 14);
        c.drawRect(r2, _zTas(314, 346, koyu: 0.12));
        c.drawRect(r2, _zCizgi(1.2));
      }
    }),
  );
  final kg = 0.5 + 0.5 * math.sin(time * 2);
  c.drawCircle(
    const Offset(kx, 312),
    60,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(kx, 312), 60, [
        Cartoon.danger.withValues(
          alpha: (0.32 + 0.12 * kg) * _span(u, 0.3, 0.5),
        ),
        Cartoon.danger.withValues(alpha: 0),
      ]),
  );
  // Uçhisar: oyuk oyuk kale kayası; tepesinde Sâye.
  c.drawPicture(
    _sakli('uchisar', (c) {
      final p = Path()
        ..moveTo(-60, 470)
        ..lineTo(-60, 176)
        ..lineTo(-18, 168)
        ..lineTo(6, 190)
        ..lineTo(40, 178)
        ..lineTo(64, 184)
        ..lineTo(216, 182)
        ..lineTo(230, 206)
        ..cubicTo(248, 240, 244, 276, 272, 312)
        ..cubicTo(286, 340, 318, 372, 330, 470)
        ..close();
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(-20, 170),
            const Offset(300, 420),
            const [Color(0xFF4A2815), Color(0xFF2C150B), Color(0xFF140804)],
            const [0, 0.45, 1],
          ),
      );
      c.save();
      c.clipPath(p);
      for (var j = 0; j < 14; j++) {
        final y = 196.0 + j * 20;
        final q = Path()..moveTo(-60, y);
        for (var x = -50.0; x <= 340; x += 12) {
          q.lineTo(x, y + 4 * math.sin(x / 31 + j));
        }
        c.drawPath(q, _zCizgi(j % 4 == 0 ? 2.6 : 1, 0.3));
      }
      for (var j = 0; j < 5; j++) {
        for (var i = 0; i < 7; i++) {
          final x = -34.0 + i * 42 + (j.isOdd ? 18 : 0) + (i * 7 % 9);
          final y = 208.0 + j * 38 + (i * 13 % 11);
          if (x > 200 + j * 20) continue;
          _aPencere(
            c,
            x,
            y,
            13 + (i % 3) * 3,
            19,
            Paint()
              ..color = (i * 3 + j) % 7 == 0 ? _zIsik : const Color(0xFF6E3E20),
          );
        }
      }
      c.restore();
      c.drawPath(p, _zCizgi(2));
    }),
  );
  final sx = _agLerp(40, 158, _span(u, 0.02, 0.26));
  _agSaye(c, Offset(sx, 185), 1.75, time, 1);
  final gel = _gEase(_span(u, 0.48, 0.64));
  if (gel > 0) {
    _zPeri(
      c,
      Offset(330 - 92 * gel, 40 + 82 * gel),
      0.92,
      time,
      uzat: 0,
      isik: gel,
    );
  }
}

// ------------------------------------------------------------------ u1

const _zUst = 108.0;

/// Yer altı şehrinin odaları ve dehlizleri.
Path _zSehirYolu() => _zBirlesik([
  _zOda(60, 138, 214, 194),
  _zOda(258, 138, 430, 194),
  _zOda(120, 222, 372, 278),
  _zOda(420, 222, 640, 278),
  _zOda(226, 304, 580, 362),
  Path()..addRect(const Rect.fromLTRB(536, 96, 562, 340)), // nefes bacası
  Path()..addRect(const Rect.fromLTRB(196, 172, 270, 194)),
  Path()..addRect(const Rect.fromLTRB(150, 188, 178, 262)),
  Path()..addRect(const Rect.fromLTRB(360, 256, 430, 278)),
  Path()..addRect(const Rect.fromLTRB(300, 270, 328, 350)),
  Path()..addRect(const Rect.fromLTRB(676, 96, 704, 244)), // giriş merdiveni
  Path()..addRect(const Rect.fromLTRB(620, 222, 704, 246)),
]);

/// "Yerin altında koca bir şehir var. Ahırları, mutfakları, nefes alan
/// bacaları…"
void _zSehir(Canvas c, double time, double u) {
  _zHava(c, 0.8, time, yildiz: 16);
  _zAy(c, const Offset(420, 44), 16);
  for (var i = 0; i < 7; i++) {
    _zBaca(
      c,
      170 + i * 86.0,
      _zUst + 6,
      38.0 + (i * 23 % 24),
      14.0 + i % 4,
      84 + i,
      uzak: 0.42,
    );
  }
  // Düşman atlıları sonunda yukarıdan geçer.
  final dus = _span(u, 1.52, 1.98);
  for (var i = 0; i < 4; i++) {
    final x = 860 + i * 62 - 1240 * dus;
    if (dus <= 0 || x < -70 || x > 850) continue;
    _kAt(
      c,
      Offset(x, _zUst + 5),
      52,
      time + i * 0.3,
      flip: true,
      kanatli: false,
      don: const (Color(0xFF4A2C20), Color(0xFF2A1610)),
    );
    _Deri.ciz(
      c,
      Offset(x - 1, _zUst - 8 - 2 * math.sin(time * 9 + i)),
      46,
      _zAkinci,
      const _DeriPose(
        egim: 0.2,
        omuzOn: 1.9,
        dirsekOn: 0.3,
        ayakOn: Offset(9, -12),
        ayakArka: Offset(3, -12),
      ),
      flip: true,
    );
    c.drawLine(
      Offset(x - 26, _zUst - 62),
      Offset(x - 2, _zUst - 18),
      _stroke(Paint()..color = const Color(0xFF2A1610), 2),
    );
  }
  c.drawPicture(
    _sakli('derinkuyu', (c) {
      _zKaya(c, _zUst, _zSehirYolu());
      // Merdiven basamakları ve eşyalar.
      for (var i = 0; i < 8; i++) {
        c.drawLine(
          Offset(677, 112.0 + i * 15),
          Offset(703, 112.0 + i * 15),
          _zCizgi(2.4, 0.7),
        );
      }
      final el = _Deri(c, 1);
      // Şırahane küpleri, yemlik, rafta çanaklar.
      for (var i = 0; i < 5; i++) {
        el._deri(
          Path()
            ..moveTo(446.0 + i * 19, 278)
            ..cubicTo(
              436.0 + i * 19,
              262,
              442.0 + i * 19,
              250,
              449.0 + i * 19,
              247,
            )
            ..lineTo(459.0 + i * 19, 247)
            ..cubicTo(
              467.0 + i * 19,
              250,
              472.0 + i * 19,
              262,
              462.0 + i * 19,
              278,
            )
            ..close(),
          i.isEven ? const Color(0xFFB4683A) : const Color(0xFF9A5A30),
          kontur: 1,
        );
      }
      c.drawRect(
        const Rect.fromLTRB(268, 176, 318, 194),
        _zTas(176, 194, koyu: 0.4),
      );
      c.drawRect(const Rect.fromLTRB(268, 176, 318, 194), _zCizgi(1.4));
      for (var i = 0; i < 5; i++) {
        c.drawOval(
          Rect.fromLTWH(76.0 + i * 14, 150, 10, 5),
          Paint()..color = const Color(0xFFB4683A),
        );
      }
      c.drawLine(
        const Offset(72, 156),
        const Offset(146, 156),
        _zCizgi(2, 0.8),
      );
    }),
  );
  // Mutfak: ocak ve kazan.
  _aAlev(c, const Offset(108, 192), 0.24, time, 1, 71);
  _Deri(c, 1)._deri(
    Path()
      ..moveTo(92, 172)
      ..quadraticBezierTo(94, 187, 108, 187)
      ..quadraticBezierTo(122, 187, 124, 172)
      ..close(),
    const Color(0xFF6A5A50),
    kontur: 1,
  );
  _Deri.ciz(
    c,
    const Offset(142, 194),
    46,
    _zKoylu[1],
    _DeriPose(omuzOn: 0.9 + 0.2 * math.sin(time * 3), dirsekOn: 0.5),
    flip: true,
  );
  // Ahır.
  _kAt(
    c,
    const Offset(352, 192),
    42,
    time * 0.3,
    flip: true,
    kos: 0,
    kanatli: false,
    don: const (Color(0xFF5E3218), Color(0xFF381A0C)),
  );
  _dKoyun(c, const Offset(404, 194), 0.62, time);
  // Bacadan süzülen hava.
  for (var i = 0; i < 10; i++) {
    final k = (time * 0.32 + i / 10) % 1;
    c.drawPath(
      Path()
        ..moveTo(545 + 3 * math.sin(i * 2.0), 104 + 224 * k)
        ..quadraticBezierTo(552, 110 + 224 * k, 550, 118 + 224 * k),
      _stroke(_hole(0.7 * math.sin(math.pi * k)), 1.4),
    );
  }
  // Halk iner, büyük odada toplanır; ardından taş kapı yuvarlanır.
  final kap = _gEase(_span(u, 1.44, 1.52));
  Offset yol(double t) {
    const d = [
      Offset(690, 104),
      Offset(690, 244),
      Offset(630, 278),
      Offset(430, 278),
      Offset(314, 278),
      Offset(314, 362),
    ];
    final q = (t.clamp(0.0, 1.0)) * (d.length - 1);
    final i = math.min(d.length - 2, q.floor());
    return Offset.lerp(d[i], d[i + 1], q - i)!;
  }

  for (var i = 0; i < 6; i++) {
    final t = _span(u, 1.06 + i * 0.045, 1.40 + i * 0.045);
    if (t <= 0) continue;
    var p = yol(t);
    if (t >= 1) {
      p = Offset(
        314 +
            (i * 38.0 + 14) *
                _gEase(_span(u, 1.40 + i * 0.045, 1.50 + i * 0.045)),
        362,
      );
    }
    final dur = t >= 1 && u > 1.52 + i * 0.045;
    _Deri.ciz(
      c,
      p,
      46,
      _zKoylu[i % 3],
      dur
          ? _DeriPose(
              kalca: 14 + 2 * math.sin(time + i),
              ayakOn: const Offset(12, 0),
              bas: -0.2,
            )
          : _DeriPose.yuru((p.dx + p.dy) * 100 / 46 * 0.8, 0.9),
      flip: t < 1,
    );
  }
  if (kap > 0) {
    _zDegirmen(c, Offset(640 + 34 * (1 - kap), 246), 23, -3 * kap);
  }
  // Yukarıda, kayanın ucunda peri ile Sâye.
  _agSaye(c, const Offset(44, _zUst + 3), 0.92, time, 1);
  _zPeri(c, const Offset(104, _zUst - 36), 0.46, time, sol: false, uzat: 0.8);
}

/// Değirmen taşı kapı.
void _zDegirmen(Canvas c, Offset m, double r, double q) {
  c.save();
  c.translate(m.dx, m.dy);
  c.rotate(q);
  c.scale(r / 100);
  c.drawPicture(
    _sakli('degirmen', (c) {
      c.drawCircle(
        Offset.zero,
        100,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(-30, -36),
            170,
            const [Color(0xFF6A3E22), Color(0xFF3E2011), Color(0xFF1C0C06)],
            const [0, 0.55, 1],
          ),
      );
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        c.drawLine(
          Offset(math.cos(a), math.sin(a)) * 30,
          Offset(math.cos(a + 0.24), math.sin(a + 0.24)) * 88,
          _zCizgi(3, 0.45),
        );
      }
      for (var i = 0; i < 46; i++) {
        final a = i * 2.4, k = 34.0 + (i * 29 % 60);
        c.drawCircle(
          Offset(math.cos(a), math.sin(a)) * k,
          1.6 + (i % 3),
          _zCizgi(1, 0.32)..style = PaintingStyle.fill,
        );
      }
      c.drawCircle(Offset.zero, 88, _zCizgi(2.4, 0.5));
      c.drawCircle(Offset.zero, 99, _zCizgi(5));
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4 + 0.2;
        _mCiz(
          c,
          i.isEven ? _Mo.yildiz : _Mo.koc,
          Offset(math.cos(a), math.sin(a)) * 60,
          12,
          a: 0.6,
          rot: a + math.pi / 2,
        );
      }
      c.drawCircle(Offset.zero, 17, Paint()..color = _zIsik);
      c.drawCircle(Offset.zero, 17, _zCizgi(4));
    }),
  );
  c.restore();
}

// ------------------------------------------------------------------ u2

/// "İnsanlar şehirlerini, bilmeden, uyuyan devlerin üstüne kazdı."
void _zUyuyanDevler(Canvas c, double time, double u) {
  final yar = _gEase(_span(u, 2.08, 2.14));
  final kapan = _gEase(_span(u, 2.38, 2.46));
  final sars = _span(u, 2.06, 2.09) * (1 - _span(u, 2.32, 2.42));
  const ust = 134.0;
  _zHava(c, 0.85, time, yildiz: 18);
  _zAy(c, const Offset(640, 44), 16);
  c.save();
  c.translate(3 * sars * math.sin(time * 41), 2 * sars * math.cos(time * 37));
  // Dipteki mağara: devler burada yatar.
  final magara = Path()
    ..moveTo(116, 384)
    ..cubicTo(100, 316, 190, 300, 300, 306)
    ..cubicTo(420, 292, 610, 290, 690, 322)
    ..cubicTo(716, 344, 706, 372, 696, 386)
    ..close();
  final gen = 40 * yar * (1 - kapan);
  final yarik = Path()
    ..moveTo(400 - gen, ust - 12)
    ..lineTo(392 - gen * 0.8, 190)
    ..lineTo(404 - gen, 250)
    ..lineTo(396 - gen, 320)
    ..lineTo(404 + gen, 320)
    ..lineTo(412 + gen * 0.9, 246)
    ..lineTo(398 + gen, 186)
    ..lineTo(402 + gen, ust - 12)
    ..close();
  _zKaya(c, ust, gen > 1 ? _zBirlesik([magara, yarik]) : magara);
  // Közün kızıllığı.
  c.save();
  c.clipPath(magara);
  c.drawCircle(
    const Offset(400, 370),
    320,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(400, 370), 320, [
        const Color(0xFFFF7A2C)
            .withValues(alpha: 0.55 + 0.10 * math.sin(time * 1.4)),
        const Color(0x00FF7A2C),
      ]),
  );
  c.restore();
  final uyu = _gEase(_span(u, 2.44, 2.60));
  for (final (i, (x, h, sag)) in const [
    (262.0, 134.0, true),
    (546.0, 146.0, false),
  ].indexed) {
    final d = _span(u, 2.12 + i * 0.10, 2.28 + i * 0.10);
    if (d <= 0) {
      // Yarığın kıyısında debelenir.
      if (u > 2.0) {
        _zDev(
          c,
          Offset(400 + (sag ? -92 : 96) * (1 - yar * 0.7), ust + 5),
          92,
          time + i,
          on: (2.0 + 0.4 * math.sin(time * 7 + i), 0.5),
          arka: (1.5 + 0.4 * math.cos(time * 7), 0.6),
          adim: 4,
          flip: !sag,
        );
      }
      continue;
    }
    final e = math.pow(math.min(1.0, d / 0.7), 2).toDouble();
    final o = Offset(
      _agLerp(400, x, _gEase(((d - 0.68) / 0.32).clamp(0.0, 1.0))),
      _agLerp(ust + 10, 372, e),
    );
    final nef = 0.03 * math.sin(time * 1.1 + i);
    _zDev(
      c,
      o + Offset(0, h * 0.22 * _gEase(((d - 0.66) / 0.34).clamp(0.0, 1.0))),
      92 + (h - 92) * _gEase(d * 1.3),
      time + i,
      egim: nef,
      on: (2.2 * (1 - d) + 0.12 * d + nef, 0.3 + 0.65 * d),
      arka: (1.7 * (1 - d) - 0.2 * d, 0.4),
      adim: 3,
      rot:
          (sag ? -1 : 1) *
          math.pi /
          2 *
          _gEase(((d - 0.66) / 0.34).clamp(0.0, 1.0)),
      flip: !sag,
      ates: 1 - 0.5 * uyu,
      uyku: uyu,
    );
    if (uyu > 0) {
      for (var j = 0; j < 4; j++) {
        final k = (time * 0.32 + j / 4 + i * 0.3) % 1;
        final m = Offset(
          x + (sag ? -96 : 104) + 8 * math.sin(k * 5),
          330 - 30 * k,
        );
        c.drawCircle(
          m,
          5 + 9 * k,
          Paint()
            ..shader = ui.Gradient.radial(m, 5 + 9 * k, [
              const Color(0xFFFFC080).withValues(alpha: 0.5 * uyu * (1 - k)),
              const Color(0x00FFC080),
            ]),
        );
      }
    }
  }
  c.restore();
  // Peri padişahı asasıyla yeri açar, kapar.
  final kral = 1 - _span(u, 2.54, 2.62);
  if (kral > 0) {
    _katman2(c, kral, () {
      for (var i = 0; i < 3; i++) {
        _zPeri(
          c,
          Offset(
            const [106.0, 214.0, 610.0][i] + 8 * math.sin(time + i),
            84 - (i == 1 ? 2 : 0),
          ),
          i == 1 ? 0.62 : 0.42,
          time + i,
          sol: i == 2,
          uzat: 1,
          tac: i == 1,
        );
      }
      // Padişahın tacı ve ışıktan asası.
      for (var i = 0; i < 18; i++) {
        final k = (time * 1.3 + i / 18) % 1;
        _fPirilti(
          c,
          Offset(236 + 164 * k, 76 + 56 * k * k + 9 * math.sin(k * 9 + i)),
          4.4 * (1 - k) + 1,
          0.95 * yar * (1 - k),
        );
      }
    });
  }
  // Yüzyıllar sonra: insanlar kazma kürekle odalarını oyar.
  final kaz = _span(u, 2.60, 2.90);
  if (kaz > 0) {
    final odalar = [
      (90.0, 146.0, 210.0, 194.0),
      (240.0, 146.0, 380.0, 194.0),
      (412.0, 146.0, 560.0, 194.0),
      (170.0, 222.0, 340.0, 270.0),
      (380.0, 222.0, 600.0, 270.0),
    ];
    for (final (i, (l, t, r, b)) in odalar.indexed) {
      final k = _gEase(((kaz * 6.4 - i) / 1.6).clamp(0.0, 1.0));
      if (k <= 0) continue;
      final sag = l + (r - l) * k;
      final o = _zOda(l, t, math.max(sag, l + 22), b, 18);
      c.drawPath(
        o,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, t), Offset(0, b), const [
            Color(0xFFE8B070),
            Color(0xFFA0622F),
          ]),
      );
      c.drawPath(o, _zCizgi(2.2));
      final kx = math.max(l + 14, sag - 20);
      final vur = math.sin(time * 6 + i * 1.7);
      final p = _DeriPose(
        egim: 0.16 + 0.12 * vur,
        omuzOn: 1.6 + 0.65 * vur,
        dirsekOn: 0.35,
        omuzArka: 1.4 + 0.65 * vur,
        ayakOn: const Offset(9, 0),
        ayakArka: const Offset(-8, 0),
      );
      final f = Offset(kx, b);
      _Deri.ciz(c, f, 39, _zKoylu[(i * 2) % 3], p);
      final e = _Deri.el(f, 39, _zKoylu[(i * 2) % 3], p);
      final d = Offset(
        math.cos(-0.9 + 0.7 * -vur),
        math.sin(-0.9 + 0.7 * -vur),
      );
      c.drawLine(
        e,
        e + d * 15,
        _stroke(Paint()..color = const Color(0xFF4A2A18), 2),
      );
      c.drawArc(
        Rect.fromCircle(center: e + d * 9, radius: 10),
        math.atan2(d.dy, d.dx) - 0.8,
        1.6,
        false,
        _stroke(Paint()..color = const Color(0xFF4A4A4E), 2.4),
      );
    }
  }
}

// ------------------------------------------------------------------ u3

/// "Taş kapılar değirmen taşı gibi yuvarlaktır, yalnız içeriden açılır."
void _zTasKapi(Canvas c, double time, double u) {
  final ac = _gEase(_span(u, 3.15, 3.46));
  c.drawPicture(
    _sakli('dehliz', (c) {
      final d = _zBirlesik([
        _zOda(-80, 84, 432, 352, 90),
        _zOda(392, 128, 560, 352, 70),
        _zOda(520, 96, 860, 352, 90),
      ]);
      c.drawRect(
        const Rect.fromLTRB(-60, -60, 840, 470),
        Paint()..color = const Color(0xFF241210),
      );
      _zKaya(c, -40, d);
      c.save();
      c.clipPath(d);
      c.drawRect(
        const Rect.fromLTRB(380, 60, 840, 360),
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(400, 0),
            const Offset(560, 0),
            const [Color(0x00140806), Color(0xDD140806)],
          ),
      );
      // Kazma izleri.
      for (var i = 0; i < 70; i++) {
        final x = -40 + (i * 83 % 450).toDouble(),
            y = 108 + (i * 47 % 230).toDouble();
        c.drawLine(Offset(x, y), Offset(x + 13, y + 9), _zCizgi(1.2, 0.28));
      }
      c.restore();
      // Kandil oyukları.
      for (final x in const [84.0, 300.0]) {
        _aPencere(c, x, 170, 26, 34, Paint()..color = const Color(0xFF3A1E12));
      }
      c.drawRect(
        const Rect.fromLTRB(-60, 350, 840, 470),
        _aDeri(
          350,
          412,
          1,
          ust: const Color(0xFF3A1C0E),
          alt: const Color(0xFF120704),
        ),
      );
      for (var i = 0; i < 14; i++) {
        c.drawLine(
          Offset(-40.0 + i * 66, 352),
          Offset(-60.0 + i * 70, 420),
          _aOyma(0.2, 1),
        );
      }
    }),
  );
  for (final x in const [84.0, 300.0]) {
    _aAlev(c, Offset(x, 200), 0.17, time, 1, x.toInt());
    c.drawCircle(
      Offset(x, 190),
      90,
      Paint()
        ..shader = ui.Gradient.radial(Offset(x, 190), 90, [
          const Color(0x77FFC060),
          const Color(0x00FFC060),
        ]),
    );
  }
  // Kapının ardı: dibe inen merdiven, uzak bir mavi ışık.
  _katman2(c, ac, () {
    const g = Offset(560, 270);
    c.drawCircle(
      g,
      110,
      Paint()
        ..shader = ui.Gradient.radial(g, 110, [
          Cartoon.danger.withValues(alpha: 0.38),
          Cartoon.danger.withValues(alpha: 0),
        ]),
    );
    c.drawRect(
      const Rect.fromLTRB(556, 350, 860, 470),
      Paint()..color = const Color(0xFF140806),
    );
    for (var i = 0; i < 9; i++) {
      final r = Rect.fromLTRB(
        556 + i * 34.0,
        351 + i * 9.0,
        590 + i * 34.0,
        470,
      );
      c.drawRect(r, _zTas(340, 440, koyu: 0.3 + i * 0.07));
      c.drawLine(r.topLeft, r.topRight, _aOyma(0.55, 1.4));
      c.drawLine(r.topRight, r.topRight.translate(0, 9), _zCizgi(1.6, 0.8));
    }
  });
  // Taş yuvarlanıp duvardaki yuvasına girer.
  final kx = 470 - 172 * ac;
  final yuva = Path()..addRect(const Rect.fromLTRB(-60, 60, 840, 352));
  c.save();
  c.clipPath(yuva);
  _zDegirmen(c, Offset(kx, 246), 106, -172 / 106 * ac);
  c.restore();
  if (ac > 0 && ac < 1) {
    for (var i = 0; i < 12; i++) {
      final k = (time * 1.2 + i / 12) % 1;
      final m = Offset(kx + 40 - (i * 31 % 110) + 20 * k, 348 - 28 * k);
      c.drawCircle(
        m,
        8 + 18 * k,
        Paint()
          ..shader = ui.Gradient.radial(m, 8 + 18 * k, [
            const Color(0xFFE8C498).withValues(alpha: 0.5 * (1 - k)),
            const Color(0x00E8C498),
          ]),
      );
    }
  }
  final git = _span(u, 3.74, 3.98);
  final sx = _agLerp(150, 680, git);
  final ay = 354 + math.max(0.0, sx - 556) * 9 / 34;
  _agSaye(
    c,
    Offset(sx, ay),
    1.8,
    time,
    1,
    raise: 0.4 * (1 - _span(u, 3.46, 3.52)) * _span(u, 3.10, 3.16),
  );
  // Sus işareti.
  final sus = _gEase(_span(u, 3.50, 3.58)) * (1 - _gEase(_span(u, 3.80, 3.88)));
  _zPeri(
    c,
    Offset(262 + 250 * _gEase(git), 196),
    1.02,
    time,
    sus: sus,
    uzat: 0.8 * _span(u, 3.05, 3.1) * (1 - _span(u, 3.40, 3.48)),
  );
}

// ------------------------------------------------------------------ u4

/// "Yerin en dibinde, boynuzlu kara bir gölge kıpırdadı: Erlik."
void _zKuyu(Canvas c, double time, double u) {
  final in_ =
      _gEase(_span(u, 4.04, 4.40)) * 0.55 + _gEase(_span(u, 4.48, 4.82)) * 0.45;
  final kam = _gEase(_span(u, 4.50, 4.74));
  c.save();
  c.translate(0, -286 * kam);
  c.drawPicture(
    _sakli('derin kuyu', (c) {
      c.drawRect(
        const Rect.fromLTRB(-60, -60, 840, 800),
        Paint()..color = const Color(0xFF180B0C),
      );
      final kuyu = Path()
        ..moveTo(312, -60)
        ..lineTo(306, 120)
        ..lineTo(314, 260)
        ..lineTo(304, 402)
        ..cubicTo(200, 414, 70, 440, 36, 560)
        ..lineTo(26, 704)
        ..lineTo(756, 704)
        ..lineTo(744, 560)
        ..cubicTo(712, 440, 580, 414, 476, 402)
        ..lineTo(466, 260)
        ..lineTo(474, 120)
        ..lineTo(468, -60)
        ..close();
      final dis = Path.combine(
        PathOperation.difference,
        Path()..addRect(const Rect.fromLTRB(-60, -60, 840, 800)),
        kuyu,
      );
      c.drawPath(
        kuyu,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -40),
            const Offset(0, 700),
            const [Color(0xFFD08C48), Color(0xFF9A4E24), Color(0xFF4A160C)],
            const [0, 0.5, 1],
          ),
      );
      c.drawPath(
        dis,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -40),
            const Offset(0, 720),
            const [Color(0xFF3E2113), Color(0xFF200E08), Color(0xFF0E0503)],
            const [0, 0.5, 1],
          ),
      );
      c.save();
      c.clipPath(dis);
      for (var j = 0; j < 30; j++) {
        final y = -40.0 + j * 27;
        final q = Path()..moveTo(-60, y);
        for (var x = -50.0; x <= 840; x += 16) {
          q.lineTo(x, y + 5 * math.sin(x / 57 + j * 1.7));
        }
        c.drawPath(q, _aOyma(0.12, j % 3 == 0 ? 2 : 1));
      }
      c.restore();
      c.drawPath(kuyu, _zCizgi(3));
      // Sarkıtlar, dipteki dikitler.
      for (var i = 0; i < 14; i++) {
        final t = 0.12 + (i % 7) * 0.115, k = 1 - t;
        final x0 =
            k * k * k * 304 +
            3 * k * k * t * 200 +
            3 * k * t * t * 70 +
            t * t * t * 36;
        final y =
            k * k * k * 402 +
            3 * k * k * t * 414 +
            3 * k * t * t * 440 +
            t * t * t * 560;
        final x = i < 7 ? x0 : 780 - x0;
        c.drawPath(
          Path()
            ..moveTo(x - 12, y - 14)
            ..lineTo(x + 1, y + 30 + (i * 23 % 34))
            ..lineTo(x + 13, y - 14)
            ..close(),
          Paint()..color = const Color(0xFF140805),
        );
      }
    }),
  );
  // Dibin kızıllığı.
  final uy = _gEase(_span(u, 4.60, 4.74));
  c.drawCircle(
    const Offset(390, 660),
    360,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(390, 660), 360, [
        const Color(0xFF8A2A24)
            .withValues(alpha: 0.30 + 0.32 * uy + 0.05 * math.sin(time * 1.3)),
        const Color(0x008A2A24),
      ]),
  );
  // Uğultu: dipten yükselen halkalar.
  for (var i = 0; i < 5; i++) {
    final k = (time * 0.33 + i / 5) % 1;
    c.drawOval(
      Rect.fromCenter(
        center: Offset(390, 640 - 330 * k),
        width: 300 - 170 * k,
        height: 54 - 30 * k,
      ),
      _stroke(_hole(0.30 * (1 - k)), 1.8),
    );
  }
  _zErlik(
    c,
    Offset(390 + 3 * math.sin(time * 0.8) * uy, 712 - 16 * uy),
    1.16,
    time,
    uyan: uy,
  );
  // İp ve Sâye.
  final sal = 5 * math.sin(time * 1.25);
  final y = 96 + 300 * in_;
  final o = Offset(390 + sal, y);
  final yol = Path()
    ..moveTo(390, -60)
    ..quadraticBezierTo(390 + sal * 0.4, y * 0.5, o.dx, y - 6);
  c.drawPath(yol, _stroke(Paint()..color = const Color(0xFF14080A), 4.4));
  c.drawPath(yol, _stroke(Paint()..color = const Color(0xFFC09A60), 2.6));
  PerdeSaye.riding = true;
  _agSaye(c, o.translate(-3, 6), 1.55, time, 1);
  PerdeSaye.riding = false;
  final dus = Rect.fromCenter(center: o.translate(0, 8), width: 58, height: 9);
  _Deri(c, 1)._deri(
    Path()..addRRect(RRect.fromRectAndRadius(dus, const Radius.circular(4))),
    const Color(0xFF8A5628),
  );
  // Ensesindeki nefes: karanlıktan süzülen al bir soluk.
  final nef = _span(u, 4.40, 4.46) * (1 - _span(u, 4.60, 4.68));
  if (nef > 0) {
    for (var i = 0; i < 12; i++) {
      final k = (time * 0.55 + i / 12) % 1;
      final m = o + Offset(-104 + 78 * k, -66 + 7 * math.sin(k * 7 + i));
      final r = 8 + 15 * math.sin(math.pi * k);
      c.drawCircle(
        m,
        r,
        Paint()
          ..shader = ui.Gradient.radial(m, r, [
            const Color(0xFFC03A2C)
                .withValues(alpha: 0.55 * nef * math.sin(math.pi * k)),
            const Color(0x00C03A2C),
          ]),
      );
    }
    final g = o + const Offset(-74, -84);
    for (final d in const [0.0, 13.0]) {
      c.drawCircle(
        g.translate(d, 0),
        9,
        Paint()
          ..shader = ui.Gradient.radial(g.translate(d, 0), 9, [
            const Color(0xFFFF7A38).withValues(alpha: 0.9 * nef),
            const Color(0x00FF7A38),
          ]),
      );
      c.drawOval(
        Rect.fromCenter(center: g.translate(d, 0), width: 5.4, height: 3.2),
        Paint()..color = const Color(0xFFFFE8A0).withValues(alpha: nef),
      );
    }
  }
  c.restore();
}
