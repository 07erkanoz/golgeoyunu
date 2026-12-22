part of 'perde.dart';

// Gök Katları ile Ülgen'in kapısı: kat kat gök, Demir Kazık, Yel Ana, Hüma,
// Süge Toyon'un yıldırımı.

void _gokPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.yildiz, _Mo.agac];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _xDorukta(c, time, u));
  sahne(1, () => _xUcAlem(c, time, u));
  sahne(2, () => _xDemirKazik(c, time, u));
  sahne(3, () => _xYelAnaGecer(c, time, u));
  sahne(4, () => _xSonVurus(c, time, u), 99);
}

void _ulgenPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.yildiz, _Mo.cinte];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _xEsik(c, time, u));
  sahne(1, () => _xUlgenKapisi(c, time, u));
  sahne(2, () => _xFirtina(c, time, u));
  sahne(3, () => _xHumaSuzulur(c, time, u));
  sahne(4, () => _xSuge(c, time, u), 99);
}

// ------------------------------------------------------------- figürler

/// Davulun vuruşu: [hiz]·[time] tam sayıya dönünce tokmak iner.
double _xVurus(double time, double hiz) {
  final f = (time * hiz) % 1;
  return f < 0.2 ? 1 - f / 0.2 : math.pow((f - 0.2) / 0.8, 6).toDouble();
}

/// Vuruşla yayılan ses halkaları.
void _xSes(
  Canvas c,
  Offset o,
  double time,
  double hiz,
  double a, {
  double b = 190,
}) {
  for (var i = 0; i < 3; i++) {
    final k = ((time * hiz) % 1 + i) / 3;
    c.drawCircle(o, 14 + b * k, _stroke(_hole(0.55 * a * (1 - k)), 2 - k));
  }
}

/// Ülgen: aydınlığın kaynağı. Karşıdan, altın tahtında; uzun ak sakallı,
/// başında güneş tacı, iki yanında ay ile güneş. Ayağı orijinde, boyu ~210.
void _xUlgen(Canvas c, Offset o, double s, double time) {
  const altin = Color(0xFFE2A440), nar = Color(0xFFA23A28);
  const ten = Color(0xFFF2C493),
      cam = Color(0xFF3A7470),
      ak = Color(0xFFF4E2BC);
  final el = _Deri(c, 1, 0.5);
  void deri(Path p, Color r, {double w = 1.2}) => el._deri(p, r, kontur: w);
  final nef = math.sin(time * 0.9);
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  // Işığı: dönen kollar.
  const m = Offset(0, -165);
  c.drawCircle(
    m,
    250,
    Paint()
      ..shader = ui.Gradient.radial(
        m,
        250,
        const [Color(0xE6FFF0C4), Color(0x66FFDFA0), Color(0x00FFDFA0)],
        const [0, 0.4, 1],
      ),
  );
  for (var i = 0; i < 24; i++) {
    final q = i * math.pi / 12 + time * 0.05;
    final b = i.isEven ? 118.0 : 92.0;
    final d = Offset(math.cos(q), math.sin(q)), n = Offset(-d.dy, d.dx);
    c.drawPath(
      Path()
        ..moveTo((m + d * 58 + n * 5).dx, (m + d * 58 + n * 5).dy)
        ..lineTo((m + d * b).dx, (m + d * b).dy)
        ..lineTo((m + d * 58 - n * 5).dx, (m + d * 58 - n * 5).dy)
        ..close(),
      Paint()..color = const Color(0xFFFFEFC0).withValues(alpha: 0.85),
    );
  }
  // Taht: altın, iki yanı koç başlı.
  deri(
    Path()
      ..moveTo(-52, 0)
      ..lineTo(-58, -150)
      ..quadraticBezierTo(-46, -172, -34, -152)
      ..lineTo(34, -152)
      ..quadraticBezierTo(46, -172, 58, -150)
      ..lineTo(52, 0)
      ..close(),
    altin,
    w: 1.8,
  );
  for (final y in const [-1.0, 1.0]) {
    for (var i = 0; i < 5; i++) {
      _mCiz(
        c,
        i.isEven ? _Mo.koc : _Mo.yildiz,
        Offset(y * 47, -132.0 + i * 27),
        6.6,
        a: 0.85,
      );
    }
  }
  // Kaftan.
  deri(
    Path()
      ..moveTo(-20, -138 - nef)
      ..cubicTo(-40, -132, -44, -104, -40, -78)
      ..cubicTo(-46, -50, -52, -20, -58, 2)
      ..quadraticBezierTo(0, 12, 58, 2)
      ..cubicTo(52, -20, 46, -50, 40, -78)
      ..cubicTo(44, -104, 40, -132, 20, -138 - nef)
      ..close(),
    ak,
    w: 1.5,
  );
  deri(
    Path()
      ..moveTo(-9, -136)
      ..lineTo(9, -136)
      ..lineTo(15, 6)
      ..lineTo(-15, 6)
      ..close(),
    nar,
  );
  for (var i = 0; i < 3; i++) {
    _mCiz(c, _Mo.agac, Offset(0, -42.0 + i * 19), 7.4);
  }
  for (final y in const [-1.0, 1.0]) {
    for (final (i, yy) in const [-58.0, -34.0, -11.0].indexed) {
      _mCiz(
        c,
        i.isEven ? _Mo.yildiz : _Mo.cinte,
        Offset(y * (26 + i * 5.0), yy),
        7,
        r: const Color(0xFF9A5A24),
        a: 0.9,
      );
    }
    // Kolları açık: bir elinde ay, birinde güneş.
    deri(
      Path()
        ..moveTo(y * 18, -134)
        ..cubicTo(y * 46, -130, y * 62, -114, y * 78, -122)
        ..lineTo(y * 84, -104)
        ..cubicTo(y * 62, -84, y * 40, -86, y * 28, -100)
        ..close(),
      ak,
      w: 1.4,
    );
    deri(
      el._uzuv(Offset(y * 78, -114), Offset(y * 90, -120), 5, 4),
      ten,
      w: 0.9,
    );
    final g = Offset(y * 97, -138 + 2.5 * math.sin(time * 1.3 + y));
    c.drawCircle(
      g,
      34,
      Paint()
        ..shader = ui.Gradient.radial(g, 34, const [
          Color(0xCCFFF0C4),
          Color(0x00FFF0C4),
        ]),
    );
    if (y > 0) {
      c.drawCircle(g, 13, Paint()..color = const Color(0xFFFFE6A0));
      for (var i = 0; i < 12; i++) {
        final q = i * math.pi / 6 + time * 0.3;
        c.drawLine(
          g + Offset(math.cos(q), math.sin(q)) * 15,
          g + Offset(math.cos(q), math.sin(q)) * 20,
          _stroke(Paint()..color = const Color(0xFFFFE6A0), 2),
        );
      }
    } else {
      c.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: g, radius: 14)),
          Path()
            ..addOval(Rect.fromCircle(center: g.translate(6, -3), radius: 12)),
        ),
        Paint()..color = const Color(0xFFFFF4D8),
      );
    }
  }
  // Baş: sakin yüz, göğsüne inen ak sakal.
  deri(
    Path()
      ..moveTo(-17, -176)
      ..cubicTo(-20, -156, -14, -142, 0, -139)
      ..cubicTo(14, -142, 20, -156, 17, -176)
      ..quadraticBezierTo(0, -188, -17, -176)
      ..close(),
    ten,
  );
  const sac = Color(0xFF3A2010);
  for (final y in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(y * 3, -166)
        ..quadraticBezierTo(y * 7.6, -170.4, y * 12.6, -166)
        ..quadraticBezierTo(y * 7.6, -163, y * 3, -166)
        ..close(),
      Paint()..color = const Color(0xFFFFFBEC),
    );
    c.drawCircle(Offset(y * 7.6, -166.6), 2, Paint()..color = sac);
    c.drawPath(
      Path()
        ..moveTo(y * 2.6, -172)
        ..quadraticBezierTo(y * 8, -176, y * 14, -172),
      _stroke(Paint()..color = const Color(0xFFEBD8B0), 2.6),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(0, -168)
      ..lineTo(-3, -157)
      ..lineTo(3, -156.6),
    _stroke(Paint()..color = const Color(0xFF8A5030), 1.2),
  );
  for (var i = 0; i < 7; i++) {
    final t = (i - 3) / 3;
    final f = 2 * math.sin(time * 1.1 + i);
    deri(
      Path()
        ..moveTo(t * 13 - 4, -154 - 5 * t.abs())
        ..cubicTo(
          t * 18 - 5,
          -130,
          t * 15 - 4 + f,
          -108,
          t * 9 + f,
          -84 + 14 * t.abs(),
        )
        ..cubicTo(
          t * 17 + 4 + f,
          -108,
          t * 20 + 4,
          -130,
          t * 13 + 4,
          -154 - 5 * t.abs(),
        )
        ..close(),
      i.isEven ? ak : const Color(0xFFE0CDA4),
      w: 0.8,
    );
  }
  // Güneş tacı.
  final t = Path()..moveTo(-21, -174);
  for (var i = 0; i < 7; i++) {
    t
      ..lineTo(-22.0 + i * 7.3, -194.0 - (i == 3 ? 12 : (i.isOdd ? 6 : 0)))
      ..lineTo(-18.4 + i * 7.3, -184);
  }
  t
    ..lineTo(21, -174)
    ..quadraticBezierTo(0, -186, -21, -174)
    ..close();
  deri(t, altin, w: 1.3);
  c.drawCircle(const Offset(0, -190), 4, Paint()..color = cam);
  el._sira(const Offset(-15, -181), const Offset(15, -181), 6, 1.1);
  c.restore();
}

/// Yel Ana: rüzgârların anası. Uçar; saçı, şeritleri, yeni rüzgâra karışır.
/// Orijin belinde; sağa uçar.
void _xYelAna(Canvas c, Offset o, double s, double time, {bool sol = false}) {
  const cam = Color(0xFF3A7470),
      altin = Color(0xFFDC9C40),
      ak = Color(0xFFE8CFA0);
  const ten = Color(0xFFF2C493), sac = Color(0xFF3A2418);
  final el = _Deri(c, 1, 0.36);
  c.save();
  c.translate(o.dx, o.dy + 6 * s * math.sin(time * 1.4));
  c.scale(sol ? -s : s, s);
  // Rüzgârı: ardında kıvrılan yeller.
  for (var i = 0; i < 6; i++) {
    final k = (time * 0.5 + i / 6) % 1;
    final y = -50.0 + i * 22;
    c.drawPath(
      Path()
        ..moveTo(-70 - 150 * k, y)
        ..cubicTo(
          -120 - 150 * k,
          y - 16,
          -150 - 150 * k,
          y + 14,
          -190 - 150 * k,
          y - 2,
        )
        ..cubicTo(
          -208 - 150 * k,
          y - 12,
          -190 - 150 * k,
          y - 22,
          -182 - 150 * k,
          y - 10,
        ),
      _stroke(_hole(0.55 * math.sin(math.pi * k)), 1.8),
    );
  }
  Path serit(Offset p, double b, double en, double ev, double eg) {
    final u = <Offset>[], v = <Offset>[];
    for (var i = 0; i <= 14; i++) {
      final t = i / 14;
      final q =
          p +
          Offset(-b * t, eg * t + 11 * t * math.sin(time * 3.2 - t * 5 + ev));
      final w = en * (1 - 0.75 * t);
      u.add(q.translate(0, -w));
      v.add(q.translate(0, w));
    }
    return Path()..addPolygon([...u, ...v.reversed], true);
  }

  // Saçı: uzun uzun savrulur.
  for (var i = 0; i < 7; i++) {
    el._deri(
      serit(
        Offset(38 - i * 0.6, -42 + i * 3.0),
        104 - i * 6,
        4.6,
        i * 0.7,
        -26 + i * 9,
      ),
      i.isEven ? sac : const Color(0xFF5A3A24),
      kontur: 0.7,
    );
  }
  for (final (i, r) in const [(0, altin), (1, ak), (2, cam)]) {
    el._deri(
      serit(Offset(4, -10.0 + i * 5), 128 - i * 14, 5, 1.6 * i, 8 + i * 14),
      r,
      kontur: 0.8,
    );
  }
  // Gövde: öne uzanmış, etekleri ardında bulut kıvrımı.
  final f = math.sin(time * 1.6);
  el._deri(
    Path()
      ..moveTo(34, -26)
      ..cubicTo(26, -36, 8, -28, -4, -16)
      ..cubicTo(-34, -8, -66, -6 + 4 * f, -98, 8 + 6 * f)
      ..quadraticBezierTo(-86, 12 + 5 * f, -92, 24 + 6 * f)
      ..quadraticBezierTo(-74, 18 + 4 * f, -72, 30 + 4 * f)
      ..quadraticBezierTo(-54, 20 + 3 * f, -48, 30 + 3 * f)
      ..cubicTo(-22, 18, 6, 16, 22, 0)
      ..quadraticBezierTo(38, -8, 34, -26)
      ..close(),
    cam,
    kontur: 1.2,
  );
  for (final (x, y, m) in [
    (8.0, -8.0, _Mo.rumi),
    (-16.0, 3.0, _Mo.burgu),
    (-41.0, 10.0 + 2 * f, _Mo.rumi),
    (-66.0, 13.0 + 4 * f, _Mo.burgu),
  ]) {
    _mCiz(c, m, Offset(x, y), 7, a: 0.85, ters: true, rot: -0.2);
  }
  // Kolu: ileri uzanır, yeni rüzgârla dolar.
  el._deri(
    Path()
      ..moveTo(26, -26)
      ..cubicTo(42, -34, 56, -34, 70, -36)
      ..lineTo(72, -30)
      ..cubicTo(60, -22, 58, -6, 42, 6 + 3 * f)
      ..quadraticBezierTo(44, -12, 26, -14)
      ..close(),
    altin,
  );
  el._deri(
    el._uzuv(const Offset(69, -33), const Offset(80, -37), 2.6, 1.8),
    ten,
    kontur: 0.7,
  );
  // Baş: yanakları şişkin, üfler.
  c.save();
  c.translate(42, -36);
  c.rotate(0.18);
  el._deri(
    Path()
      ..moveTo(-6, 2)
      ..cubicTo(-13, -8, -8, -21, 4, -20)
      ..cubicTo(11, -19, 13, -14, 12, -10)
      ..lineTo(16, -5)
      ..lineTo(13, -3)
      ..quadraticBezierTo(17, 0, 13, 1.6)
      ..quadraticBezierTo(12, 7, 5, 7)
      ..quadraticBezierTo(-2, 7, -6, 2)
      ..close(),
    ten,
  );
  c.drawCircle(
    const Offset(6, 0),
    3.4,
    Paint()..color = const Color(0x66C0442E),
  );
  c.drawPath(
    Path()
      ..moveTo(5, -9)
      ..quadraticBezierTo(8.4, -6.6, 11.6, -9),
    _stroke(Paint()..color = sac, 1.2),
  );
  el._deri(
    Path()
      ..moveTo(9, -18)
      ..quadraticBezierTo(0, -14, -2, -4)
      ..lineTo(-5, 5)
      ..cubicTo(-17, -2, -14, -24, 1, -25)
      ..quadraticBezierTo(8, -24, 9, -18)
      ..close(),
    sac,
    kontur: 0.8,
  );
  el._deri(
    Path()
      ..moveTo(-9, -20)
      ..lineTo(-13, -31)
      ..lineTo(-4, -26)
      ..lineTo(0, -36)
      ..lineTo(4, -26)
      ..lineTo(11, -29)
      ..lineTo(9, -18)
      ..quadraticBezierTo(0, -23, -9, -20)
      ..close(),
    altin,
    kontur: 0.8,
  );
  el._delik(const Offset(0, -28), 1.3);
  // Nefesi.
  for (var i = 0; i < 3; i++) {
    final k = (time * 0.9 + i / 3) % 1;
    c.drawLine(
      Offset(18 + 30 * k, 0.6 + (i - 1) * 4 * (1 + k)),
      Offset(28 + 38 * k, 0.6 + (i - 1) * 6 * (1 + k)),
      _stroke(_hole(0.8 * (1 - k)), 1.5),
    );
  }
  c.restore();
  c.restore();
}

/// Hüma: yere konmayan cennet kuşu; uzun kuyruklu, ibikli. Sağa süzülür.
void _xHuma(Canvas c, Offset o, double s, double time, {bool sol = false}) {
  const altin = Color(0xFFE0A040),
      nar = Color(0xFFA23A28),
      cam = Color(0xFF2F7A6C);
  final f = math.sin(time * 1.5);
  final el = _Deri(c, 1, 0.42);
  c.save();
  c.translate(o.dx, o.dy);
  c.drawCircle(
    Offset.zero,
    150 * s,
    Paint()
      ..shader = ui.Gradient.radial(Offset.zero, 150 * s, const [
        Color(0x99FFE8B0),
        Color(0x00FFE8B0),
      ]),
  );
  c.scale(sol ? -s : s, s);
  c.rotate(-0.06 + 0.04 * f);
  // Kuyruk: göz göz, dalgalı.
  for (var i = 0; i < 6; i++) {
    final yy = (i - 2.5) * 9.0;
    final u = Offset(
      -150 + (i - 2.5).abs() * 11,
      yy * 1.7 + 10 * math.sin(time * 1.7 - 1.4 + i * 0.5),
    );
    final m = Offset(-82, yy * 0.8 + 7 * math.sin(time * 1.7 + i * 0.5));
    el._deri(
      Path()
        ..moveTo(-26, yy * 0.10 - 3)
        ..quadraticBezierTo(m.dx, m.dy - 5, u.dx, u.dy)
        ..quadraticBezierTo(m.dx, m.dy + 5, -26, yy * 0.10 + 3)
        ..close(),
      i.isEven ? cam : nar,
      kontur: 0.9,
    );
    c.drawCircle(u, 7, Paint()..color = altin);
    c.drawCircle(u, 7, _stroke(Paint()..color = _Deri._kontur, 0.9));
    c.drawCircle(u, 3.4, Paint()..color = cam);
    el._delik(u, 1.5);
  }
  void kanat(double k) {
    c.save();
    c.translate(4 - 7 * k, -5);
    c.rotate(-0.10 - 0.26 * f + 0.22 * k);
    c.drawPicture(
      _sakli('huma kanadi', (c) {
        final el = _Deri(c, 1, 0.42);
        for (var i = 0; i < 11; i++) {
          final t = i / 10;
          _wTuy(
            el,
            Offset(-6 - 22 * t, -62 * t),
            2.85 + 1.25 * t,
            42 + 30 * t,
            6.4,
            i.isEven ? cam : const Color(0xFF3E8A7A),
          );
        }
        for (var i = 0; i < 8; i++) {
          final t = i / 7;
          _wTuy(
            el,
            Offset(-3 - 18 * t, -56 * t),
            2.9 + 1.15 * t,
            26 + 10 * t,
            5.8,
            altin,
          );
        }
        for (var i = 0; i < 6; i++) {
          final t = i / 5;
          _wTuy(
            el,
            Offset(-1 - 14 * t, -46 * t),
            2.95 + 1.0 * t,
            14 + 5 * t,
            5,
            nar,
          );
        }
      }),
    );
    c.restore();
  }

  kanat(1);
  el._deri(
    Path()
      ..moveTo(-32, 0)
      ..cubicTo(-14, -16, 12, -17, 26, -15)
      ..cubicTo(32, -26, 44, -30, 52, -24)
      ..lineTo(66, -17)
      ..lineTo(53, -14)
      ..cubicTo(44, -6, 38, 6, 22, 11)
      ..cubicTo(4, 15, -18, 11, -32, 0)
      ..close(),
    altin,
    kontur: 1.3,
  );
  _mCiz(c, _Mo.burgu, const Offset(14, -3), 7, r: nar, a: 0.9);
  _mCiz(c, _Mo.rumi, const Offset(-8, 0), 6, r: nar, a: 0.9, ters: true);
  c.drawPath(
    Path()
      ..moveTo(54, -23)
      ..lineTo(67, -17)
      ..lineTo(53, -15)
      ..close(),
    Paint()..color = nar,
  );
  c.drawCircle(const Offset(47, -21), 2.8, _hole(1));
  c.drawCircle(const Offset(47.6, -21), 1.4, Paint()..color = _Deri._kontur);
  for (var i = 0; i < 4; i++) {
    final q = -1.9 - i * 0.26 + 0.05 * f;
    final u =
        const Offset(42, -28) +
        Offset(math.cos(q), math.sin(q)) * (24 - i * 2.0);
    c.drawLine(
      const Offset(42, -27),
      u,
      _stroke(Paint()..color = _Deri._kontur, 1.8),
    );
    c.drawCircle(u, 3, Paint()..color = altin);
    el._delik(u, 1.1);
  }
  kanat(0);
  c.restore();
}

/// Süge Toyon: yıldırımın baltacısı. Yandan; [kal] 0-1 baltasını kaldırır.
void _xSugeToyon(Canvas c, Offset yer, double h, double time, double kal) {
  final p = _DeriPose(
    egim: 0.18 - 0.22 * kal,
    bas: 0.06 - 0.1 * kal,
    omuzOn: 0.7 + 1.9 * kal,
    dirsekOn: 0.2 + 0.4 * kal,
    omuzArka: 1.0 + 0.3 * kal,
    dirsekArka: 0.3,
    ayakOn: const Offset(12, 0),
    ayakArka: const Offset(-11, 0),
  );
  _Deri.ciz(c, yer, h, _xSugeLook, p, flip: true);
  final e = _Deri.el(yer, h, _xSugeLook, p, flip: true);
  final q = math.pi + 0.3 + 1.5 * kal;
  final d = Offset(math.cos(q), math.sin(q)), n = Offset(-d.dy, d.dx);
  final s = h / 100;
  final u = e + d * 34 * s;
  c.drawLine(
    e - d * 14 * s,
    u,
    _stroke(Paint()..color = const Color(0xFF1E0D06), 4.4 * s),
  );
  c.drawLine(
    e - d * 14 * s,
    u,
    _stroke(Paint()..color = const Color(0xFF7A4A24), 2.8 * s),
  );
  final el = _Deri(c, 1, 0.2);
  final b = u - d * 5 * s;
  Offset k(double x, double y) => b + d * x * s + n * y * s;
  Path yol(List<Offset> l) => Path()..addPolygon(l, true);
  el._deri(
    Path()
      ..moveTo(k(-5, -3).dx, k(-5, -3).dy)
      ..quadraticBezierTo(
        k(-8, -14).dx,
        k(-8, -14).dy,
        k(-16, -21).dx,
        k(-16, -21).dy,
      )
      ..quadraticBezierTo(
        k(2, -27).dx,
        k(2, -27).dy,
        k(16, -18).dx,
        k(16, -18).dy,
      )
      ..quadraticBezierTo(k(8, -12).dx, k(8, -12).dy, k(5, -3).dx, k(5, -3).dy)
      ..close(),
    const Color(0xFFB8B0A0),
    kontur: 1.3,
  );
  el._deri(yol([k(-4, 3), k(0, 12), k(4, 3)]), const Color(0xFFB8B0A0));
  _mCiz(c, _Mo.koc, k(0, -15), 4.6 * s, r: _Deri._kontur);
}

const _xSugeLook = _DeriLook(
  kaftan: Color(0xFF3E5A7A),
  astar: Color(0xFFB0702E),
  salvar: Color(0xFF6A3A2A),
  kusak: Color(0xFFD9A441),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFFB07A3A),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFF5A3420),
  pelerin: Color(0xFF6A3A2A),
  genis: 1.25,
  motif: _Mo.cinte,
);

/// Yıldırım: [a]'dan [b]'ye kırık ışık; [k] 1 çakar, 0 söner.
void _xYildirim(Canvas c, Offset a, Offset b, double k, int t) {
  if (k <= 0.02) return;
  final p = Path()..moveTo(a.dx, a.dy);
  final d = b - a, n = Offset(-d.dy, d.dx) / math.max(1, d.distance);
  for (var i = 1; i < 8; i++) {
    final v = (PerdePainter._noise1(i * 3.7 + t * 11.3) * 2 - 1) * 24;
    final o = a + d * (i / 8) + n * v;
    p.lineTo(o.dx, o.dy);
    if (i == 3 || i == 5) {
      final u = o + d * 0.16 + n * (v > 0 ? 42.0 : -42.0);
      c.drawLine(o, u, _stroke(_hole(0.8 * k), 2));
    }
  }
  p.lineTo(b.dx, b.dy);
  c.drawPath(
    p,
    _stroke(
      Paint()..color = const Color(0xFFFFD890).withValues(alpha: 0.4 * k),
      11,
    ),
  );
  c.drawPath(p, _stroke(_hole(k), 3.6));
}

/// Şimşeğin sönüşü: vuruştan sonra çabucak.
double _xCak(double time, double ara, [double faz = 0]) {
  final f = ((time - faz) / ara) % 1 * ara;
  return f < 0.42 ? math.pow(1 - f / 0.42, 1.6).toDouble() : 0;
}

/// Göğün katları: iç içe kemerler, her biri bir kilim kuşağı.
void _xKatlar(Canvas c, Offset m, double time, double Function(int) yan) {
  const dizi = [
    [_Mo.su, _Mo.eli],
    [_Mo.goz, _Mo.lale],
    [_Mo.koc, _Mo.yildiz],
    [_Mo.agac, _Mo.cinte],
    [_Mo.yildiz, _Mo.burgu],
  ];
  for (var j = 0; j < 5; j++) {
    final a = yan(j);
    final r = 178.0 + j * 47;
    c.drawCircle(m, r, _aOyma(0.16 + 0.5 * a, 1.2));
    c.drawCircle(m, r + 22, _aOyma(0.16 + 0.5 * a, 1.2));
    if (a > 0.02) {
      c.drawCircle(
        m,
        r + 11,
        _stroke(
          Paint()..color = const Color(0xFFFFE0A0).withValues(alpha: 0.20 * a),
          21,
        ),
      );
    }
    final n = (math.pi * r / 34).round();
    for (var i = 0; i < n; i++) {
      final q =
          -math.pi +
          (i + 0.5) * math.pi / n +
          (j.isEven ? 1 : -1) * time * 0.012;
      final o = m + Offset(math.cos(q), math.sin(q)) * (r + 11);
      if (o.dx < -20 || o.dx > 800 || o.dy < -20) continue;
      _mCiz(c, dizi[j][i % 2], o, 7, a: 0.20 + 0.72 * a, rot: q + math.pi / 2);
    }
  }
}

// ------------------------------------------------------------------ g0

double _xDoruk(double x) =>
    352 -
    74 * math.exp(-math.pow((x - 520) / 210, 2).toDouble()) +
    3 * math.sin(x / 31);

/// "Davul çaldıkça can göğe yükselir, küçük gölge. Gök kat kattır."
void _xDorukta(Canvas c, double time, double u) {
  _zHava(c, 0.75, time, yildiz: 20);
  _xKatlar(
    c,
    const Offset(520, 356),
    time,
    (j) => _gEase(_span(u, 0.34 + j * 0.10, 0.46 + j * 0.10)),
  );
  _zDag(c, const Offset(130, 190), 420, 352, 0.42, tohum: 61);
  _zDag(c, const Offset(720, 210), 360, 352, 0.5, tohum: 62);
  _gSis(c, 250, 352, 0.5);
  _zOva(c, _xDoruk, koyu: 0.35);
  final o = Offset(520, _xDoruk(520) + 5);
  _xSes(c, o + const Offset(-62, -66), time, 1.1, 1);
  _wKamOtur(
    c,
    o,
    158,
    time,
    sol: true,
    vur: _xVurus(time, 1.1),
    soz: _span(u, 0.3, 0.36),
  );
  final sx = _agLerp(40, 372, _span(u, 0.0, 0.42));
  _agSaye(c, Offset(sx, _xDoruk(sx) + 4), 1.7, time, 1);
}

// ------------------------------------------------------------------ g1

/// "En yüksek katta Ülgen… Yerin dibinde Erlik'in karanlığı."
void _xUcAlem(Canvas c, double time, double u) {
  final ust = _gEase(_span(u, 1.05, 1.32)), alt = _gEase(_span(u, 1.50, 1.74));
  _zHava(c, 0.3, time, yildiz: 0);
  // Yerin altı.
  c.drawRect(
    const Rect.fromLTRB(-60, 262, 840, 460),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 262),
        const Offset(0, 400),
        const [Color(0xFF3A170C), Color(0xFF0E0403)],
      ),
  );
  _katman2(
    c,
    0.15 + 0.85 * ust,
    () => _xUlgen(c, const Offset(470, 214), 0.90, time),
  );
  _katman2(
    c,
    0.2 + 0.8 * ust,
    () => _kBulut(c, const Offset(470, 226), 270, 0.6, tohum: 78),
  );
  if (alt > 0) {
    c.save();
    c.clipRect(const Rect.fromLTRB(-60, 268, 840, 460));
    _katman2(
      c,
      math.min(1, alt * 3),
      () =>
          _zErlik(c, Offset(470, 540 + 60 * (1 - alt)), 1.02, time, uyan: alt),
    );
    c.restore();
  }
  // Orta dünya: ince yer, ağaç, kam ile Sâye.
  double y(double x) => 238 + 3 * math.sin(x / 60) + 1.5 * math.sin(x / 19);
  final p = Path()..moveTo(-60, 272);
  for (var x = -60.0; x <= 840; x += 10) {
    p.lineTo(x, y(x));
  }
  for (var x = 840.0; x >= -60; x -= 14) {
    p.lineTo(x, 268 + 7 * math.sin(x / 23) * math.sin(x / 9));
  }
  c.drawPath(p..close(), _zTas(236, 274, koyu: 0.4));
  c.drawPath(p, _aOyma(0.35, 1.1));
  c.drawPicture(
    _sakli(
      'uc alem kusagi',
      (c) => _mZemin(c, y, const [_Mo.agac, _Mo.koc], dy: 14, h: 11, a: 0.5),
    ),
  );
  c.drawPicture(
    _sakli('uc alem agaclari', (c) {
      for (final (x, h) in const [
        (40.0, 66.0),
        (72.0, 50.0),
        (690.0, 70.0),
        (730.0, 54.0),
        (764.0, 74.0),
      ]) {
        _wCam(c, x, y(x), h);
      }
      // Kökler dibe iner.
      for (final (i, x) in const [120.0, 260.0, 640.0, 700.0].indexed) {
        _wKok(
          c,
          _wKivrim(
            Offset(x, 262),
            Offset(x + 14, 330 + (i * 23 % 40)),
            14,
            i * 1.0,
          ),
          10,
          1.5,
        );
      }
    }),
  );
  _xSes(c, const Offset(176, 200), time, 1.1, 0.9, b: 90);
  _wKamOtur(
    c,
    Offset(206, y(206) + 3),
    96,
    time,
    sol: true,
    vur: _xVurus(time, 1.1),
    soz: 0.8,
  );
  _agSaye(c, Offset(110, y(110) + 2), 0.96, time, 1);
}

// ------------------------------------------------------------------ g2

/// "Bir katta ay… bir başkasında yıldızlar Demir Kazık'ın çevresinde."
void _xDemirKazik(Canvas c, double time, double u) {
  final cik = _gEase(_span(u, 2.40, 2.62));
  _zHava(c, 0.85, time, yildiz: 30);
  c.save();
  c.translate(0, 400 * cik);
  // Ay katı.
  final ay = Offset(520, 176 + 3 * math.sin(time * 0.8));
  if (cik < 1) {
    c.drawCircle(
      ay,
      240,
      Paint()
        ..shader = ui.Gradient.radial(ay, 240, const [
          Color(0xB3FFF6E0),
          Color(0x00FFF6E0),
        ]),
    );
    c.drawCircle(ay, 82, Paint()..color = const Color(0xFF4A2210));
    c.drawCircle(ay, 77, Paint()..color = const Color(0xFFFFF0D0));
    // Ay Ata'nın yüzü ile çevresindeki kuşak.
    final k = _stroke(Paint()..color = const Color(0xFFB07A44), 3);
    for (final y in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(ay.dx + y * 12, ay.dy - 12)
          ..quadraticBezierTo(
            ay.dx + y * 26,
            ay.dy - 2,
            ay.dx + y * 40,
            ay.dy - 13,
          ),
        k,
      );
    }
    c.drawPath(
      Path()
        ..moveTo(ay.dx, ay.dy - 12)
        ..lineTo(ay.dx - 7, ay.dy + 14)
        ..lineTo(ay.dx + 6, ay.dy + 15),
      k,
    );
    c.drawPath(
      Path()
        ..moveTo(ay.dx - 17, ay.dy + 32)
        ..quadraticBezierTo(ay.dx, ay.dy + 41, ay.dx + 17, ay.dy + 32),
      k,
    );
    for (var i = 0; i < 16; i++) {
      final q = i * math.pi / 8 + time * 0.03;
      _mCiz(
        c,
        i.isEven ? _Mo.yildiz : _Mo.lale,
        ay + Offset(math.cos(q), math.sin(q)) * 102,
        9,
        a: 0.8,
        rot: q + math.pi / 2,
      );
    }
    _kBulutlar(c, 330, 220, 0.5, time * 6, tohum: 71, ara: 0.7);
  }
  c.restore();
  if (cik > 0) {
    c.save();
    c.translate(0, -470 * (1 - cik));
    const m = Offset(500, 176);
    // Yıldızlar kazığın çevresinde döner.
    for (var j = 0; j < 4; j++) {
      c.drawCircle(m, 66.0 + j * 38, _aOyma(0.2, 0.9));
      for (var i = 0; i < 7 + j * 2; i++) {
        final q = i * 2 * math.pi / (7 + j * 2) + time * (0.16 - 0.02 * j) + j;
        _fPirilti(
          c,
          m + Offset(math.cos(q), math.sin(q)) * (66.0 + j * 38),
          4.5 + (i * 7 + j) % 4,
          0.65 + 0.3 * math.sin(time * 2 + i),
        );
      }
    }
    // Demir Kazık: göğün direği; Akboz ile Gökboz at ona bağlı.
    for (var i = 0; i < 2; i++) {
      final q = time * 0.35 + i * math.pi;
      final o = m + Offset(math.cos(q) * 142, 74 + math.sin(q) * 34);
      c.drawPath(
        Path()
          ..moveTo(m.dx, m.dy + 30)
          ..quadraticBezierTo(
            (m.dx + o.dx) / 2,
            (m.dy + o.dy) / 2 + 6,
            o.dx - math.sin(q).sign * 28,
            o.dy - 50,
          ),
        _stroke(Paint()..color = const Color(0xFFC08A4C), 1.6),
      );
      _kAt(
        c,
        o,
        72,
        time + i * 0.4,
        flip: math.sin(q) > 0,
        kanatli: false,
        don: i == 0
            ? const (Color(0xFFF4E4C4), Color(0xFFC8A070))
            : const (Color(0xFF6A84A4), Color(0xFF34465E)),
        cul: _vTulparCul,
      );
    }
    final kz = Path()
      ..moveTo(m.dx - 5, m.dy)
      ..lineTo(m.dx + 5, m.dy)
      ..lineTo(m.dx + 10, 460)
      ..lineTo(m.dx - 10, 460)
      ..close();
    c.drawPath(kz, _zTas(m.dy, 400, koyu: 0.5));
    c.drawPath(kz, _aOyma(0.5, 1.2));
    for (var i = 0; i < 6; i++) {
      _mCiz(
        c,
        i.isEven ? _Mo.burgu : _Mo.goz,
        Offset(m.dx, m.dy + 34.0 + i * 30),
        4.4,
        a: 0.85,
      );
    }
    c.drawCircle(
      m,
      74,
      Paint()
        ..shader = ui.Gradient.radial(m, 74, const [
          Color(0xF2FFF4D0),
          Color(0x00FFF4D0),
        ]),
    );
    _fPirilti(c, m, 36 + 3 * math.sin(time * 2.4), 1);
    c.restore();
  }
  // Sâye katlar arasında yükselir.
  final yk = _gEase(_span(u, 2.06, 2.30));
  final o = Offset(
    170 + 10 * math.sin(time * 0.9),
    470 - 200 * yk + 7 * math.sin(time * 1.3),
  );
  for (var i = 0; i < 9; i++) {
    final k = (time * 0.7 + i / 9) % 1;
    c.drawCircle(
      o + Offset(-16 + (i * 13 % 34), 10 + 80 * k),
      2 * (1 - k) + 0.4,
      _hole(0.8 * (1 - k)),
    );
  }
  PerdeSaye.riding = true;
  _agSaye(c, o, 1.85, time, 1, raise: 0.5);
  PerdeSaye.riding = false;
}

// ------------------------------------------------------------------ g3

/// "Yel Ana esiyordu… 'Hüma kuşu. Gölgesi kimin başına düşerse…'"
void _xYelAnaGecer(Canvas c, double time, double u) {
  _zHava(c, 0.45, time, yildiz: 12);
  final yel = _span(u, 3.02, 3.52);
  final hum = _span(u, 3.40, 4.05);
  _kBulutlar(c, 88, 200, 0.12, time * 9, tohum: 72, ara: 1.6);
  final hx = -170 + 880 * _gEase(hum * 0.92);
  if (hum > 0)
    _xHuma(c, Offset(hx, 118 + 12 * math.sin(time * 0.8)), 0.92, time);
  _kBulutlar(c, 268, 260, 0.4, time * 14, tohum: 73, ara: 0.62);
  if (yel > 0 && yel < 1) {
    _xYelAna(
      c,
      Offset(-190 + 1330 * yel, 196 - 40 * math.sin(math.pi * yel)),
      1.35,
      time,
    );
  }
  _kBulutlar(c, 330, 300, 0.72, time * 22, tohum: 74, ara: 0.6);
  // Hüma'nın gölgesi bulutlarda gezer.
  if (hum > 0) {
    _zGolge(c, 0.5, () {
      c.translate(hx + 24, 330);
      c.scale(1, 0.34);
      _xHuma2(c, time);
    });
  }
  final sx = 250.0;
  final golgede = math.exp(-math.pow((hx + 24 - sx) / 70, 2).toDouble());
  final o = Offset(
    sx + 16 * math.sin(yel * math.pi),
    304 + 5 * math.sin(time * 1.2),
  );
  c.drawCircle(
    o.translate(0, -50),
    100,
    Paint()
      ..shader = ui.Gradient.radial(o.translate(0, -50), 100, [
        const Color(0xFFFFE8B0).withValues(alpha: 0.7 * golgede),
        const Color(0x00FFE8B0),
      ]),
  );
  _agSaye(c, o, 1.8, time, 1);
  _kBulut(c, Offset(sx, 378), 380, 0.86, tohum: 75);
}

/// Hüma'nın yalnız biçimi (gölgesi için).
void _xHuma2(Canvas c, double time) {
  final f = math.sin(time * 1.5);
  final d = Paint();
  c.drawOval(Rect.fromCenter(center: Offset.zero, width: 90, height: 26), d);
  for (final y in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(18, 0)
        ..quadraticBezierTo(4, y * 60, -36, y * (104 + 10 * f))
        ..quadraticBezierTo(-44, y * 44, -18, 0)
        ..close(),
      d,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(-30, -6)
      ..lineTo(-150, -22)
      ..lineTo(-130, 0)
      ..lineTo(-150, 22)
      ..lineTo(-30, 6)
      ..close(),
    d,
  );
}

// ------------------------------------------------------------------ g4

/// "Davuluna son kez vurdu. Sâye bulutların üstüne fırladı."
void _xSonVurus(Canvas c, double time, double u) {
  final fir = _gEase(_span(u, 4.15, 4.62));
  _zHava(c, 0.4, time, yildiz: 14);
  // En yüksek kat: Kandilciler güneşin parçasını merdivenden çıkarır.
  const g = Offset(652, 74);
  c.drawPicture(
    _sakli('gok merdiveni', (c) {
      for (var i = 0; i < 7; i++) {
        final r = Rect.fromLTRB(430 + i * 34.0, 184 - i * 13.0, 860, 200);
        c.drawRect(r, _zTas(100, 210, koyu: 0.1 + i * 0.06));
        c.drawLine(r.topLeft, r.topRight, _aOyma(0.5, 1.2));
      }
      _mKusak(c, const Offset(440, 192), const Offset(800, 192), 11, const [
        _Mo.yildiz,
        _Mo.cinte,
      ], a: 0.6);
    }),
  );
  c.drawCircle(
    g,
    150,
    Paint()
      ..shader = ui.Gradient.radial(g, 150, const [
        Color(0xE6FFEFB8),
        Color(0x00FFEFB8),
      ]),
  );
  final par = Path()
    ..moveTo(g.dx - 20, g.dy + 16)
    ..lineTo(g.dx - 26, g.dy - 14)
    ..quadraticBezierTo(g.dx + 4, g.dy - 34, g.dx + 28, g.dy - 8)
    ..lineTo(g.dx + 6, g.dy + 4)
    ..close();
  c.drawPath(par, Paint()..color = const Color(0xFFFFE8A0));
  c.drawPath(par, _stroke(Paint()..color = const Color(0xFF9A5A24), 1.6));
  for (final (x, y, s) in const [
    (700.0, 106.0, true),
    (598.0, 119.0, false),
    (532.0, 145.0, false),
  ]) {
    _tKandilci(c, Offset(x, y), 0.86, time, 0.3 + x * 0.01, sol: s, isik: 0.8);
  }
  _kBulutlar(c, 214, 240, 0.34, time * 8, tohum: 76, ara: 0.66);
  double yer(double x) => 352 + 4 * math.sin(x / 70);
  _zOva(c, yer, koyu: 0.45);
  _xSes(c, const Offset(292, 292), time, 1.5, 1 - 0.5 * fir, b: 300);
  _wKamOtur(
    c,
    const Offset(228, 362),
    172,
    time,
    vur: _xVurus(time, 1.5),
    soz: 0.4,
  );
  final o = Offset(410 + 60 * fir, 360 - 214 * fir + 60 * math.pow(fir, 3));
  for (var i = 0; i < 14 && fir > 0; i++) {
    final k = (i / 14 + time * 0.8) % 1;
    c.drawCircle(
      o + Offset(-18 + (i * 17 % 40), 20 + 110 * k),
      3 * (1 - k),
      _hole(0.8 * (1 - k)),
    );
  }
  PerdeSaye.riding = fir > 0.01;
  _agSaye(c, o, 1.7, time, 1, raise: 0.8 * fir);
  PerdeSaye.riding = false;
  if (fir > 0.3) {
    _katman2(
      c,
      _span(fir, 0.3, 0.8),
      () => _kBulut(c, const Offset(470, 268), 300, 0.7, tohum: 77),
    );
  }
}

// ================================================================= Ülgen

double _xKat(double x) => 340 + 5 * math.sin(x / 64) + 3 * math.sin(x / 27);

/// En üst katın zemini: bulut kabartmalı deri.
void _xZemin(Canvas c, double time) {
  _kBulutlar(c, 330, 280, 0.45, time * 5, tohum: 81, ara: 0.6);
  _zOva(c, _xKat, koyu: 1);
}

/// "Sâye hiç bu kadar yükseğe, hiç bu kadar yalnız çıkmamıştı."
void _xEsik(Canvas c, double time, double u) {
  _zHava(c, 0.55, time, yildiz: 26);
  final git = _span(u, 0.30, 0.86);
  _kBulutlar(c, 120, 240, 0.12, time * 7, tohum: 82, ara: 1.7);
  final o = Offset(250 + 190 * _gEase(_span(u, 0.0, 0.24)) - 60, 206);
  if (git < 1) {
    _xYelAna(c, o + Offset(760 * git * git, -90 * git), 1.25 - 0.3 * git, time);
  }
  // Uzakta, ışığın geldiği yer.
  const g = Offset(800, 300);
  c.drawCircle(
    g,
    260,
    Paint()
      ..shader = ui.Gradient.radial(g, 260, const [
        Color(0x80FFEBC0),
        Color(0x00FFEBC0),
      ]),
  );
  _xZemin(c, time);
  // Eşik taşı.
  c.drawPicture(
    _sakli('esik tasi', (c) {
      final r = RRect.fromRectAndRadius(
        const Rect.fromLTRB(268, 328, 440, 350),
        const Radius.circular(4),
      );
      c.drawRRect(r, _zTas(326, 352));
      c.drawRRect(r, _aOyma(0.5, 1.2));
      _mKusak(c, const Offset(274, 339), const Offset(434, 339), 13, const [
        _Mo.yildiz,
        _Mo.koc,
      ], a: 0.8);
    }),
  );
  final in_ = _gEase(_span(u, 0.10, 0.32));
  PerdeSaye.riding = in_ < 1;
  _agSaye(c, Offset(352, 330 - 120 * (1 - in_)), 1.75, time, 1);
  PerdeSaye.riding = false;
}

/// Taç kapı: Selçuklu işi; mukarnaslı niş, yıldız geçmeleri.
void _xTacKapi(Canvas c, double x, double isik) {
  final g = Offset(x, 236);
  c.drawCircle(
    g,
    240,
    Paint()
      ..shader = ui.Gradient.radial(g, 240, [
        const Color(0xFFFFF0C4).withValues(alpha: 0.95 * isik),
        const Color(0x00FFE0A0),
      ]),
  );
  c.save();
  c.translate(x, 0);
  c.drawPicture(
    _sakli('tac kapi', (c) {
      final dis = Path()..addRect(const Rect.fromLTRB(-112, 44, 112, 360));
      final nis = Path()
        ..moveTo(-52, 360)
        ..lineTo(-52, 196)
        ..cubicTo(-50, 150, -24, 128, 0, 104)
        ..cubicTo(24, 128, 50, 150, 52, 196)
        ..lineTo(52, 360)
        ..close();
      final p = Path.combine(PathOperation.difference, dis, nis);
      c.drawPath(p, _zTas(44, 360));
      c.drawPath(p, _aOyma(0.55, 1.5));
      // Mukarnas: nişin içine sarkan petekler.
      for (var j = 0; j < 4; j++) {
        final y = 132.0 + j * 17, w = 14.0 + j * 13;
        for (var i = 0; i <= j * 2 + 1; i++) {
          final xx = -w + i * 2 * w / (j * 2 + 1);
          final h = Path()
            ..moveTo(xx - 7, y - 4)
            ..quadraticBezierTo(xx - 7, y + 8, xx, y + 13)
            ..quadraticBezierTo(xx + 7, y + 8, xx + 7, y - 4)
            ..close();
          c.drawPath(h, Paint()..color = const Color(0xFF4A2814));
          c.drawPath(h, _aOyma(0.6, 0.9));
        }
      }
      for (final y in const [-1.0, 1.0]) {
        _mKusak(c, Offset(y * 98, 58), Offset(y * 98, 352), 20, const [
          _Mo.yildiz,
          _Mo.koc,
          _Mo.agac,
        ], a: 0.85);
        _mKusak(c, Offset(y * 72, 100), Offset(y * 72, 352), 18, const [
          _Mo.goz,
          _Mo.yildiz,
        ], a: 0.7);
        _mCiz(c, _Mo.rumi, Offset(y * 36, 118), 15, a: 0.85, ters: y > 0);
      }
      _mKusak(c, const Offset(-86, 70), const Offset(86, 70), 22, const [
        _Mo.yildiz,
        _Mo.lale,
      ], a: 0.9);
      // Dendanlar.
      for (var i = 0; i < 8; i++) {
        final r = Path()
          ..moveTo(-112 + i * 28.0 + 3, 44)
          ..lineTo(-112 + i * 28.0 + 3, 32)
          ..lineTo(-112 + i * 28.0 + 14, 20)
          ..lineTo(-112 + i * 28.0 + 25, 32)
          ..lineTo(-112 + i * 28.0 + 25, 44)
          ..close();
        c.drawPath(r, _zTas(20, 46));
        c.drawPath(r, _aOyma(0.5, 1));
      }
    }),
  );
  c.restore();
}

/// Kırık güneşin parçası: küçük bir güneş gibi yanar.
void _xParca(Canvas c, Offset o, double r, double time, double a) {
  c.drawCircle(
    o,
    r * 5,
    Paint()
      ..shader = ui.Gradient.radial(o, r * 5, [
        const Color(0xFFFFF0B8).withValues(alpha: 0.9 * a),
        const Color(0x00FFD070),
      ]),
  );
  for (var i = 0; i < 9; i++) {
    final q = -2.7 + i * 0.36 + 0.03 * math.sin(time * 2 + i);
    c.drawLine(
      o + Offset(math.cos(q), math.sin(q)) * r * 1.3,
      o + Offset(math.cos(q), math.sin(q)) * r * (i.isEven ? 2.0 : 1.7),
      _stroke(
        Paint()..color = const Color(0xFFFFE6A0).withValues(alpha: a),
        r * 0.12,
      ),
    );
  }
  final p = Path()
    ..moveTo(o.dx - r * 0.8, o.dy + r * 0.7)
    ..lineTo(o.dx - r, o.dy - r * 0.4)
    ..quadraticBezierTo(o.dx, o.dy - r * 1.3, o.dx + r, o.dy - r * 0.3)
    ..lineTo(o.dx + r * 0.2, o.dy + r * 0.2)
    ..close();
  c.drawPath(p, Paint()..color = const Color(0xFFFFE8A0).withValues(alpha: a));
  c.drawPath(
    p,
    _stroke(
      Paint()..color = const Color(0xFF9A5A24).withValues(alpha: a),
      r * 0.08,
    ),
  );
  _mCiz(
    c,
    _Mo.yildiz,
    o.translate(-r * 0.1, -r * 0.25),
    r * 0.38,
    r: const Color(0xFFB06A24),
    a: a,
  );
}

/// "Ötede Ülgen'in kapısı parlıyordu."
void _xUlgenKapisi(Canvas c, double time, double u) {
  final yan = _gEase(_span(u, 1.02, 1.30));
  _gKamera(c, 1 + 0.08 * _span(u, 1.3, 2.0), const Offset(560, 230), () {
    _zHava(c, 0.6 - 0.3 * yan, time, yildiz: 20);
    _kBulutlar(c, 110, 240, 0.14, time * 5, tohum: 83, ara: 1.6);
    _xTacKapi(c, 580, 0.35 + 0.65 * yan);
    // Kapının içinde, ışıkta belli belirsiz Ülgen.
    c.save();
    c.clipRect(const Rect.fromLTRB(530, 176, 630, 360));
    _katman2(
      c,
      0.55 * yan,
      () => _xUlgen(c, const Offset(580, 322), 0.62, time),
    );
    c.restore();
    _xZemin(c, time);
    _xParca(
      c,
      Offset(404, 272 + 5 * math.sin(time * 1.4)),
      21,
      time,
      0.5 + 0.5 * yan,
    );
    final sx = _agLerp(40, 236, _span(u, 1.05, 1.6));
    _agSaye(
      c,
      Offset(sx, _xKat(sx) + 5),
      1.75,
      time,
      1,
      raise: 0.4 * _gEase(_span(u, 1.66, 1.76)),
    );
  });
}

/// "Göğün en tepesinde bile Erlik'in fırtınası dinmiyordu."
void _xFirtina(Canvas c, double time, double u) {
  final kap = _gEase(_span(u, 2.02, 2.34));
  final cak = _xCak(time, 1.25) * _span(u, 2.02, 2.06);
  _zHava(c, 0.4 + 0.6 * kap, time, yildiz: 0);
  _xTacKapi(c, 640, 1 - 0.75 * kap);
  if (cak > 0) {
    c.drawRect(
      const Rect.fromLTRB(-60, -60, 840, 460),
      Paint()..color = const Color(0xFFFFF0D0).withValues(alpha: 0.42 * cak),
    );
  }
  // Fırtınanın içinde Erlik'in gölgesi: şimşekte görünür.
  _zGolge(
    c,
    (0.35 + 0.6 * cak) * kap,
    () => _zErlik(c, const Offset(470, 462), 1.46, time, uyan: 0),
  );
  for (final x in const [440.0, 500.0]) {
    c.drawPath(
      Path()
        ..moveTo(x - (x < 470 ? 14 : -14), 198)
        ..lineTo(x + (x < 470 ? 14 : -14), 206)
        ..lineTo(x, 211)
        ..close(),
      Paint()
        ..color = const Color(0xFFFFB060)
            .withValues(alpha: kap * (0.6 + 0.4 * cak)),
    );
  }
  final n = (time / 1.25).floor();
  _xYildirim(
    c,
    Offset(330 + (n * 97 % 300), 40),
    Offset(300 + (n * 61 % 360), 336),
    cak,
    n,
  );
  // Kara bulutlar iki yandan kapanır.
  for (final (i, (x, y, w, s)) in const [
    (180.0, 92.0, 420.0, -1.0),
    (640.0, 74.0, 460.0, 1.0),
    (420.0, 2.0, 520.0, 1.0),
    (720.0, 214.0, 380.0, 1.0),
    (60.0, 196.0, 340.0, -1.0),
  ].indexed) {
    _xKaraBulut(
      c,
      Offset(x + s * 420 * (1 - kap) + 7 * math.sin(time * 0.7 + i), y),
      w,
      i,
    );
  }
  _xZemin(c, time);
  final sx = 210.0;
  _agSaye(
    c,
    Offset(sx, _xKat(sx) + 5),
    1.8,
    time,
    1,
    jar: 1 - 0.55 * kap * (0.6 + 0.4 * math.sin(time * 19)),
    kneel: 0.5 * _gEase(_span(u, 2.42, 2.52)),
  );
}

/// Kara bulut: kıvrımları oyma.
void _xKaraBulut(Canvas c, Offset o, double w, int t) {
  c.save();
  c.translate(o.dx, o.dy);
  c.drawPicture(
    _sakli('kara bulut ${w.round()} $t', (c) {
      var p = Path();
      for (var i = 0; i < 9; i++) {
        final x = -w / 2 + w * (i + 0.5) / 9;
        final r =
            w *
            (0.10 + 0.07 * math.sin(math.pi * (i + 0.5) / 9)) *
            (0.85 + 0.3 * ((i * 37 + t * 13) % 10) / 10);
        p = Path.combine(
          PathOperation.union,
          p,
          Path()..addOval(
            Rect.fromCircle(
              center: Offset(x, 8 * math.sin(i * 1.7 + t)),
              radius: r,
            ),
          ),
        );
      }
      c.drawPath(p, _zTas(-w * 0.16, w * 0.16, koyu: 0.75));
      c.save();
      c.clipPath(p);
      for (var i = 0; i < 7; i++) {
        _mCiz(
          c,
          _Mo.burgu,
          Offset(-w * 0.40 + i * w * 0.133, 10 * math.sin(i * 2.1 + t)),
          w * 0.055,
          a: 0.32,
          ters: i.isEven,
        );
      }
      c.restore();
      c.drawPath(p, _aOyma(0.3, 1.3));
    }),
  );
  c.restore();
}

/// "Hüma kuşu süzülüyordu… Kimin başına düşecekti?"
void _xHumaSuzulur(Canvas c, double time, double u) {
  _zHava(c, 0.7, time, yildiz: 8);
  final k = _span(u, 3.02, 3.98);
  final sol = k > 0.52;
  final x = k < 0.52
      ? -160 + 1000 * _gEase(k / 0.52)
      : 840 - 560 * _gEase((k - 0.52) / 0.48);
  for (final (i, (bx, by, w)) in const [
    (150.0, 218.0, 260.0),
    (420.0, 246.0, 300.0),
    (690.0, 210.0, 280.0),
  ].indexed) {
    _xKaraBulut(c, Offset(bx + 8 * math.sin(time * 0.6 + i), by), w, i + 5);
  }
  // Gölgesi buluttan buluta geçer: değdiği yer aydınlanır.
  final gy = 226 + 18 * math.sin(x / 90);
  c.save();
  c.translate(x, gy);
  c.scale(1, 0.37);
  c.drawCircle(
    Offset.zero,
    125,
    Paint()
      ..shader = ui.Gradient.radial(Offset.zero, 125, const [
        Color(0x99FFE8B0),
        Color(0x00FFE8B0),
      ]),
  );
  c.restore();
  _zGolge(c, 0.8, () {
    c.translate(x, gy);
    c.scale(sol ? -0.8 : 0.8, 0.3);
    _xHuma2(c, time);
  });
  _xHuma(c, Offset(x, 130 + 10 * math.sin(time * 0.9)), 0.9, time, sol: sol);
  _xZemin(c, time);
  _agSaye(
    c,
    Offset(300, _xKat(300) + 5),
    1.7,
    time,
    1,
    raise: 0.35 * _gEase(_span(u, 3.6, 3.7)),
  );
}

/// "Süge Toyon, kötü ruhlara şimşek yağdırıyordu."
void _xSuge(Canvas c, double time, double u) {
  const ara = 0.9091, faz = 0.7273;
  final cak = _xCak(time, ara, faz);
  final f = ((time - faz) / ara) % 1;
  final kal = f < 0.75
      ? _gEase(f / 0.75)
      : 1 - math.pow((f - 0.75) / 0.25, 2).toDouble();
  final n = ((time - faz) / ara).floor();
  _zHava(c, 0.95, time, yildiz: 0);
  c.drawRect(
    const Rect.fromLTRB(-60, -60, 840, 460),
    Paint()..color = const Color(0xFFFFF0D0).withValues(alpha: 0.34 * cak),
  );
  const g = Offset(590, 180);
  c.drawCircle(
    g,
    230,
    Paint()
      ..shader = ui.Gradient.radial(g, 230, [
        const Color(0xFFFFE0A0).withValues(alpha: 0.45 + 0.4 * cak),
        const Color(0x00FFE0A0),
      ]),
  );
  _xSugeToyon(c, const Offset(610, 268), 164, time, kal);
  _xKaraBulut(c, Offset(620 + 5 * math.sin(time * 0.6), 276), 440, 11);
  final hed = Offset(120 + (n * 131 % 330), 316);
  _xYildirim(c, const Offset(520, 196), hed, cak, n);
  _xZemin(c, time);
  // Kaçışan kötü ruhlar.
  final kac = _span(u, 4.10, 4.9);
  for (var i = 0; i < 5; i++) {
    final x =
        90.0 + i * 92 - 460 * _gEase(((kac - i * 0.08) / 0.68).clamp(0.0, 1.0));
    if (x < -90) continue;
    _vKormos(
      c,
      Offset(x, 176 + (i * 47 % 76) + 12 * math.sin(time * 2 + i)),
      1.0,
      time + i * 0.5,
      sol: true,
      uzan: 0.9,
    );
  }
  _agSaye(c, Offset(420, _xKat(420) + 5), 1.6, time, 1, kneel: 0.6, jar: 0.8);
}
