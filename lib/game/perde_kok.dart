part of 'perde.dart';

// Ötüken ile Ak Ana'nın Denizi: kök, orman, yazılı taş, Hayat Ağacı ve
// Umay, Karabasan; dünyanın ilk suyu. Masallar beze düşen gölgedir.

const _wKam = _DeriLook(
  kaftan: Color(0xFF7A4A2A),
  astar: Color(0xFFB4452A),
  salvar: Color(0xFF3A4A4A),
  kusak: Color(0xFFB4452A),
  baslik: _DBaslik.acik,
  motif: _Mo.agac,
  uzun: true,
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFD8C8A8),
);
const _wKisi = _DeriLook(
  kaftan: Color(0xFF6A4A2A),
  astar: Color(0xFF8A5A2A),
  salvar: Color(0xFF5A3A22),
  baslik: _DBaslik.acik,
);

void _otukenPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.agac, _Mo.koc];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _wKokCeker(c, time, u));
  sahne(1, () => _wSafak(c, time, u));
  sahne(2, () => _wYaziliTas(c, time, u));
  sahne(3, () => _wHayatAgaci(c, time, u));
  sahne(4, () => _wSizan(c, time, u));
  sahne(5, () => _wCoken(c, time, u));
  sahne(6, () => _wIsiktaYuru(c, time, u));
  sahne(7, () => _wOtuken(c, time, u), 99);
}

void _akAnaPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.su, _Mo.eli];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _wSuSesi(c, time, u));
  sahne(1, () => _wIlkSu(c, time, u));
  sahne(2, () => _wYarat(c, time, u));
  sahne(3, () => _wKisiDuser(c, time, u));
  sahne(4, () => _wDalis(c, time, u), 99);
}

// ------------------------------------------------------------- figürler

/// Tek tüy: [p]'den [q] yönüne, [b] boyunda.
void _wTuy(_Deri el, Offset p, double q, double b, double en, Color r) {
  final c = el.c;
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
  c.drawLine(Offset(b * 0.14, 0), Offset(b * 0.74, 0), _aOyma(0.45, 0.7));
  el._delik(Offset(b * 0.86, 0), en * 0.2);
  c.restore();
}

/// Umay: çocukları koruyan ana. Karşıdan, dalda oturur; üç dilimli tacı,
/// ak tüylü iki geniş kanadı. Orijin oturduğu yer; boyu yukarı ~105.
/// [ac] 0-1 kanatlarını açar.
void _wUmay(Canvas c, Offset o, double s, double time, {double ac = 0.6}) {
  const ak = Color(0xFFF2D6A4), altin = Color(0xFFDC9C40);
  const cam = Color(0xFF3A7470), nar = Color(0xFF9A2E28);
  const ten = Color(0xFFF2C493), sac = Color(0xFF24110B);
  final nefes = math.sin(time * 1.2);
  final el = _Deri(c, 1, 0.45);
  c.save();
  c.translate(o.dx, o.dy);
  c.drawCircle(
    Offset(0, -50 * s),
    150 * s,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset(0, -50 * s),
        150 * s,
        const [Color(0xBFFFE2A8), Color(0x44FFC878), Color(0x00FFC878)],
        const [0, 0.45, 1],
      ),
  );
  c.scale(s);
  for (final y in const [-1.0, 1.0]) {
    c.save();
    c.scale(y, 1);
    c.translate(8, -56);
    c.rotate(0.62 - 0.62 * ac + 0.035 * nefes);
    c.drawPicture(
      _sakli('umay kanadi', (c) {
        final el = _Deri(c, 1, 0.45);
        Offset kemik(double t) => Offset(50 * t, -44 * t * (1.5 - 0.6 * t));
        for (var i = 0; i < 9; i++) {
          final t = i / 8;
          _wTuy(el, kemik(0.10 + 0.9 * t), 1.30 - 1.62 * t, 46 + 20 * t, 6, ak);
        }
        for (var i = 0; i < 7; i++) {
          final t = i / 6;
          _wTuy(
            el,
            kemik(0.10 + 0.86 * t),
            1.28 - 1.5 * t,
            28 + 9 * t,
            5.4,
            altin,
          );
        }
        for (var i = 0; i < 6; i++) {
          final t = i / 5;
          _wTuy(
            el,
            kemik(0.08 + 0.84 * t),
            1.25 - 1.4 * t,
            14 + 4 * t,
            4.4,
            nar,
          );
        }
      }),
    );
    c.restore();
  }
  // Saçı ardında, entarisi daldan sarkar.
  el._deri(
    Path()
      ..moveTo(-12, -90)
      ..cubicTo(-22, -70, -17, -56, -15, -46)
      ..lineTo(15, -46)
      ..cubicTo(17, -56, 22, -70, 12, -90)
      ..close(),
    sac,
  );
  final d = 1.6 * math.sin(time * 1.4);
  el._deri(
    Path()
      ..moveTo(-10, -62)
      ..cubicTo(-15, -44, -12, -22, -22, -6)
      ..cubicTo(-29, 12, -24, 32, -29 + d, 50)
      ..quadraticBezierTo(-14 + d, 46, -9 + d, 54)
      ..quadraticBezierTo(0 + d, 47, 9 + d, 54)
      ..quadraticBezierTo(14 + d, 46, 29 + d, 50)
      ..cubicTo(24, 32, 29, 12, 22, -6)
      ..cubicTo(12, -22, 15, -44, 10, -62)
      ..quadraticBezierTo(0, -67, -10, -62)
      ..close(),
    cam,
  );
  el._deri(
    Path()
      ..moveTo(-4.6, -62)
      ..lineTo(4.6, -62)
      ..lineTo(8 + d, 50)
      ..lineTo(-8 + d, 50)
      ..close(),
    altin,
    kontur: 0.8,
  );
  for (var i = 0; i < 6; i++) {
    _mCiz(
      c,
      const [_Mo.eli, _Mo.agac][i % 2],
      Offset(d * i / 6, -16 + i * 11.4),
      4.6,
    );
  }
  for (final y in const [-1.0, 1.0]) {
    _mCiz(c, _Mo.koc, Offset(y * 16, 6), 5, a: 0.8);
    _mCiz(c, _Mo.eli, Offset(y * 18 + d * 0.5, 23), 5, a: 0.8);
    _mCiz(c, _Mo.koc, Offset(y * 20 + d, 39), 5, a: 0.8);
  }
  el._deri(
    Path()
      ..moveTo(-13, -33)
      ..quadraticBezierTo(0, -28, 13, -33)
      ..lineTo(13.6, -27)
      ..quadraticBezierTo(0, -22, -13.6, -27)
      ..close(),
    nar,
    kontur: 0.8,
  );
  // Kolları kucağında, avuçları açık.
  for (final y in const [-1.0, 1.0]) {
    el._deri(
      Path()
        ..moveTo(y * 9, -61)
        ..cubicTo(y * 22, -56, y * 28, -38, y * 25, -24)
        ..quadraticBezierTo(y * 24, -10, y * 14, -7)
        ..lineTo(y * 11, -14)
        ..quadraticBezierTo(y * 18, -26, y * 13, -44)
        ..close(),
      cam,
    );
    el._deri(
      Path()
        ..moveTo(y * 14, -13)
        ..quadraticBezierTo(y * 7, -16, y * 2, -12)
        ..quadraticBezierTo(y * 6, -7, y * 13, -7.4)
        ..close(),
      ten,
      kontur: 0.7,
    );
    // Örgüler.
    for (var i = 0; i < 9; i++) {
      final yy = -72.0 + i * 5;
      c.save();
      c.translate(y * (11 + 1.4 * math.sin(i * 0.6)), yy);
      c.rotate(i.isEven ? 0.4 : -0.4);
      el._deri(
        Path()..addOval(
          Rect.fromCenter(center: Offset.zero, width: 5.4, height: 6.6),
        ),
        sac,
        kontur: 0.6,
      );
      c.restore();
      if (i.isOdd) el._delik(Offset(y * 11, yy), 0.7);
    }
    c.drawCircle(Offset(y * 11.6, -27), 2, Paint()..color = altin);
  }
  // Ant kadehi: çocuklara içirdiği sütlü su.
  el._deri(
    Path()
      ..moveTo(-7.4, -21)
      ..lineTo(7.4, -21)
      ..quadraticBezierTo(6.4, -13.6, 1.8, -12.6)
      ..lineTo(3.4, -9.4)
      ..lineTo(-3.4, -9.4)
      ..lineTo(-1.8, -12.6)
      ..quadraticBezierTo(-6.4, -13.6, -7.4, -21)
      ..close(),
    altin,
    kontur: 0.8,
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(0, -21), width: 13.6, height: 2.8),
    _hole(0.95),
  );
  // Baş.
  c.save();
  c.translate(0, -66);
  c.rotate(0.03 * math.sin(time * 0.9));
  el._deri(
    el._uzuv(const Offset(0, 5), const Offset(0, -5), 4, 3.6),
    ten,
    kontur: 0.7,
  );
  el._deri(
    Path()
      ..moveTo(0, 0)
      ..cubicTo(-7, -1, -11, -8, -10.6, -16)
      ..cubicTo(-10, -27, 10, -27, 10.6, -16)
      ..cubicTo(11, -8, 7, -1, 0, 0)
      ..close(),
    ten,
    kontur: 0.9,
  );
  final k = _stroke(Paint()..color = sac, 1.1);
  for (final y in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(y * 1.8, -12.6)
        ..quadraticBezierTo(y * 4.6, -10.4, y * 8, -13),
      k,
    );
    c.drawPath(
      Path()
        ..moveTo(y * 1.4, -16.4)
        ..quadraticBezierTo(y * 5, -18.8, y * 8.6, -15.8),
      k,
    );
    c.drawCircle(
      Offset(y * 6, -7.6),
      2.2,
      Paint()..color = const Color(0x66C0442E),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(0.6, -13)
      ..quadraticBezierTo(-1.8, -8.6, 0.8, -8),
    _stroke(Paint()..color = const Color(0xAA6A3820), 0.8),
  );
  c.drawPath(
    Path()
      ..moveTo(-2.6, -4.8)
      ..quadraticBezierTo(0, -2.8, 2.6, -4.8),
    _stroke(Paint()..color = const Color(0xFF8E2A22), 1.2),
  );
  el._deri(
    Path()
      ..moveTo(-11, -13)
      ..cubicTo(-14, -30, 14, -30, 11, -13)
      ..quadraticBezierTo(8, -21, 0, -22)
      ..quadraticBezierTo(-8, -21, -11, -13)
      ..close(),
    sac,
    kontur: 0.8,
  );
  el._deri(
    Path()
      ..moveTo(-12, -20)
      ..quadraticBezierTo(-17, -34, -13, -38)
      ..quadraticBezierTo(-8, -33, -5.4, -29)
      ..quadraticBezierTo(-4, -40, 0, -46)
      ..quadraticBezierTo(4, -40, 5.4, -29)
      ..quadraticBezierTo(8, -33, 13, -38)
      ..quadraticBezierTo(17, -34, 12, -20)
      ..quadraticBezierTo(0, -28, -12, -20)
      ..close(),
    altin,
    kontur: 0.9,
  );
  el._delik(const Offset(0, -37), 1.6);
  el._delik(const Offset(-11.4, -30), 1.1);
  el._delik(const Offset(11.4, -30), 1.1);
  c.drawCircle(const Offset(0, -29.4), 2, Paint()..color = nar);
  c.restore();
  c.restore();
}

/// Oturan kam: tüylü başlık, davul. [vur] tokmağın inişi, [soz] konuşur.
void _wKamOtur(
  Canvas c,
  Offset yer,
  double h,
  double time, {
  bool sol = false,
  double vur = 0,
  double soz = 0,
}) {
  final p = _DeriPose(
    kalca: 25,
    egim: 0.08 + 0.02 * math.sin(time * 1.1),
    bas: -0.04 + 0.06 * math.sin(time * 4.4) * soz,
    omuzOn: 0.95,
    dirsekOn: 0.5,
    omuzArka: 0.9 - 0.5 * vur,
    dirsekArka: 0.9 - 0.3 * vur,
    ayakOn: const Offset(21, 0),
    ayakArka: const Offset(13, 0),
  );
  final y = sol ? -1.0 : 1.0;
  // Başındaki tüyler gövdenin ardında.
  final bas = yer + Offset(y * h * 0.085, -h * 0.68);
  final el = _Deri(c, 1);
  c.save();
  c.translate(bas.dx, bas.dy);
  c.scale(y * h / 100, h / 100);
  for (var i = 0; i < 8; i++) {
    final q = -math.pi / 2 - 1.15 + i * 0.27;
    _wTuy(
      el,
      Offset(math.cos(q) * 6, math.sin(q) * 6),
      q + 0.03 * math.sin(time * 1.7 + i),
      19 + (i % 2) * 4,
      2.7,
      i.isEven ? const Color(0xFFB08A50) : const Color(0xFF8A2E22),
    );
  }
  c.restore();
  final t = _Deri.elArka(yer, h, _wKam, p, flip: sol);
  final e = _Deri.el(yer, h, _wKam, p, flip: sol);
  c.drawLine(
    t,
    t + Offset(y * h * 0.10, -h * 0.05 + h * 0.07 * vur),
    _stroke(Paint()..color = const Color(0xFF1E0D06), h * 0.022),
  );
  _Deri.ciz(c, yer, h, _wKam, p, flip: sol);
  // Manyağı (kam cübbesi): demir çıngıraklar, göğsünde ayna, şeritler.
  c.save();
  c.translate(yer.dx, yer.dy);
  c.scale(y * h / 100, h / 100);
  c.translate(0, -21);
  c.rotate(p.egim);
  for (var i = 0; i < 6; i++) {
    final x = -8.4 + i * 1.1, yy = -25.0 + i * 3.6;
    final s0 = 0.25 * math.sin(time * 2.1 + i);
    c.drawLine(
      Offset(x, yy),
      Offset(x - 9 + 3 * s0, yy + 11),
      _stroke(
        Paint()
          ..color = [
            const Color(0xFF9A2E22),
            const Color(0xFF2F6460),
            const Color(0xFFC08A3C),
          ][i % 3],
        1.7,
      ),
    );
    c.drawPath(
      Path()
        ..moveTo(x - 9 + 3 * s0, yy + 10)
        ..lineTo(x - 11.4 + 3 * s0, yy + 15)
        ..lineTo(x - 7 + 3 * s0, yy + 15)
        ..close(),
      Paint()..color = const Color(0xFF6A5A4A),
    );
  }
  c.drawCircle(
    const Offset(-1.6, -19),
    4.4,
    Paint()..color = const Color(0xFFD89A3C),
  );
  c.drawCircle(
    const Offset(-1.6, -19),
    4.4,
    _stroke(Paint()..color = _Deri._kontur, 0.9),
  );
  _mCiz(c, _Mo.yildiz, const Offset(-1.6, -19), 3, r: _Deri._kontur);
  c.restore();
  c.save();
  c.translate(e.dx + y * h * 0.045, e.dy - h * 0.02);
  c.rotate(y * 0.12);
  c.scale(h / 100);
  el._deri(
    Path()
      ..addOval(Rect.fromCenter(center: Offset.zero, width: 19, height: 27)),
    const Color(0xFF8A5628),
    kontur: 1.8,
  );
  // Davulun yüzü: gök, yer, ağaç; ışık geçirir.
  final iz = _stroke(Paint()..color = _zIsik.withValues(alpha: 0.9), 0.9);
  c.drawOval(Rect.fromCenter(center: Offset.zero, width: 15, height: 22.6), iz);
  c.drawLine(const Offset(-7, 0), const Offset(7, 0), iz);
  c.drawLine(const Offset(0, 10), const Offset(0, -8), iz);
  for (final q in const [-3.0, 3.0]) {
    c.drawLine(Offset(0, -1), Offset(q, -5), iz);
    c.drawLine(Offset(0, -4), Offset(q * 0.8, -8), iz);
  }
  c.restore();
}

/// Karabasan: göğse çöken karanlık. Biçimi titrer, kolları uzar; yalnız
/// gözleri ışık geçirir. Ayağı orijinde, boyu ~200, sağa eğilir.
void _wKarabasan(
  Canvas c,
  Offset o,
  double s,
  double time, {
  bool sol = false,
  double uzan = 0.3,
  double a = 1,
  double kork = 0,
  bool bulanik = true,
}) {
  if (a <= 0.01) return;
  double w(double f, double k) => k * math.sin(time * f + k * 3.1);
  if (bulanik) {
    c.saveLayer(
      Rect.fromLTRB(
        math.min(-60, o.dx - 320 * s),
        math.min(-60, o.dy - 260 * s),
        math.max(840, o.dx + 320 * s),
        math.max(460, o.dy + 80 * s),
      ),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, 0.95 * a)
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 2.4, sigmaY: 2.4),
    );
  } else if (a < 0.99) {
    // Katman yalnız gövdenin kapladığı yer kadar: oyunda bütün ekranı
    // kaplayan katman telefonda, belirdiği ve söndüğü an takılma yapıyordu.
    c.saveLayer(
      Rect.fromLTRB(
        o.dx - 330 * s,
        o.dy - 260 * s,
        o.dx + 330 * s,
        o.dy + 80 * s,
      ),
      Paint()..color = Color.fromRGBO(0, 0, 0, a),
    );
  } else {
    c.save();
  }
  c.translate(o.dx, o.dy);
  c.scale(sol ? -s : s, s);
  final kara = Paint()..color = const Color(0xFF0E0504);
  c.drawPath(
    Path()
      ..moveTo(-135 + w(1.1, 6), 6)
      ..cubicTo(-112, -34, -118 + w(1.3, 7), -92, -78 + w(0.9, 5), -138)
      ..cubicTo(-52, -172, -30, -190 + w(1.2, 5), 8, -196 + w(1.4, 4))
      ..cubicTo(48, -200, 82, -178, 80 + w(1.0, 4), -146)
      ..cubicTo(78, -118, 52, -112, 58, -76)
      ..cubicTo(64, -40, 92, -22, 122 + w(1.5, 6), 6)
      ..close(),
    kara,
  );
  // Sırtından kopan dumanlar.
  for (var i = 0; i < 9; i++) {
    final t = i / 8;
    final p = Offset(-124 + 118 * t, -18 - 172 * math.pow(t, 0.8).toDouble());
    final b = 26 + 14 * math.sin(time * 1.4 + i * 1.9);
    c.drawPath(
      Path()
        ..moveTo(p.dx - 9, p.dy + 13)
        ..quadraticBezierTo(
          p.dx - b * 0.6,
          p.dy - 4,
          p.dx - b,
          p.dy - b * 0.7 + w(1.6, 5),
        )
        ..quadraticBezierTo(p.dx - 2, p.dy - 12, p.dx + 15, p.dy - 9)
        ..close(),
      kara,
    );
  }
  // Kollar: uzun, dört parmak.
  for (final (i, (y0, k)) in const [(-128.0, 1.0), (-96.0, 0.72)].indexed) {
    final uz = (60 + 130 * uzan) * k;
    final om = Offset(44, y0);
    final d = om + Offset(uz * 0.5, 16 - 26 * uzan + w(1.2, 5));
    final e =
        om + Offset(uz, 44 - 20 * uzan + 9 * math.sin(time * 1.3 + i * 2));
    final kol = Path()
      ..moveTo(om.dx - 14, om.dy - 15)
      ..quadraticBezierTo(d.dx, d.dy - 9, e.dx, e.dy - 4)
      ..lineTo(e.dx, e.dy + 5)
      ..quadraticBezierTo(d.dx, d.dy + 10, om.dx - 14, om.dy + 18)
      ..close();
    c.drawPath(kol, kara);
    for (var j = 0; j < 4; j++) {
      final q = -0.55 + j * 0.42 + 0.08 * math.sin(time * 2.2 + j + i);
      final m = e + Offset(math.cos(q), math.sin(q)) * 17;
      final u = m + Offset(math.cos(q + 0.55), math.sin(q + 0.55)) * 21;
      c.drawPath(
        Path()
          ..moveTo(e.dx, e.dy - 3)
          ..lineTo(m.dx + 1, m.dy - 3)
          ..lineTo(u.dx, u.dy)
          ..lineTo(m.dx - 2, m.dy + 3)
          ..lineTo(e.dx - 1, e.dy + 4)
          ..close(),
        kara,
      );
    }
  }
  c.restore();
  // İçinde açılıp kapanan nazar gözleri: yuttuğu düşler.
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(sol ? -s : s, s);
  for (final (i, (x, y, b)) in const [
    (-58.0, -74.0, 13.0),
    (-18.0, -112.0, 11.0),
    (12.0, -62.0, 14.0),
    (-34.0, -30.0, 11.0),
    (44.0, -26.0, 10.0),
    (-82.0, -34.0, 9.0),
  ].indexed) {
    final ac = math.max(0.0, math.sin(time * 0.9 + i * 1.7));
    c.save();
    c.translate(x, y);
    c.scale(1, 0.15 + 0.85 * ac);
    _mCiz(
      c,
      _Mo.goz,
      Offset.zero,
      b,
      r: const Color(0xFFD0602A),
      a: 0.42 * ac * a,
    );
    c.restore();
  }
  c.restore();
  // Gözler: iki kesik.
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(sol ? -s : s, s);
  final g = (0.75 + 0.25 * math.sin(time * 2.9)) * a * (1 - 0.5 * kork);
  for (final (x, b) in const [(30.0, 1.0), (56.0, 0.85)]) {
    final m = Offset(x, -158);
    c.drawCircle(
      m,
      20,
      Paint()
        ..shader = ui.Gradient.radial(m, 20, [
          const Color(0xFFD0502A).withValues(alpha: 0.6 * g),
          const Color(0x00D0502A),
        ]),
    );
    c.drawPath(
      Path()
        ..moveTo(x - 9 * b, -163)
        ..quadraticBezierTo(x + 1, -159, x + 9 * b, -153 + 3 * kork)
        ..quadraticBezierTo(x - 3, -151, x - 9 * b, -163)
        ..close(),
      Paint()..color = _zIsik.withValues(alpha: g),
    );
  }
  c.restore();
}

/// Kara kaz: suların üstünde uçan Kayra Han. Orijin gövdesinde; sağa uçar.
void _wKaz(Canvas c, Offset o, double s, double time, {bool sol = false}) {
  final f = math.sin(time * 2.6);
  final el = _Deri(c, 1);
  const kara = Color(0xFF3A2A24);
  c.save();
  c.translate(o.dx, o.dy + 4 * s * math.cos(time * 2.6));
  c.scale(sol ? -s : s, s);
  void kanat(double k) {
    c.save();
    c.translate(4 - 6 * k, -5);
    c.scale(1, 1 - 0.1 * k);
    c.rotate(0.15 - 0.55 * f + 0.2 * k);
    c.drawPicture(
      _sakli('kaz kanadi', (c) {
        final el = _Deri(c, 1);
        for (var i = 0; i < 10; i++) {
          final t = i / 9;
          _wTuy(
            el,
            Offset(-8 - 20 * t, -46 * t),
            2.9 + 1.35 * t,
            32 + 22 * t,
            5.4,
            kara,
          );
        }
        for (var i = 0; i < 7; i++) {
          final t = i / 6;
          _wTuy(
            el,
            Offset(-4 - 16 * t, -42 * t),
            2.95 + 1.2 * t,
            18 + 7 * t,
            5,
            const Color(0xFF6A3A22),
          );
        }
      }),
    );
    c.restore();
  }

  kanat(1);
  for (var i = 0; i < 5; i++) {
    _wTuy(el, const Offset(-34, 0), math.pi - 0.36 + i * 0.18, 26, 4.4, kara);
  }
  el._deri(
    Path()
      ..moveTo(-42, -1)
      ..cubicTo(-24, -19, 14, -19, 32, -7)
      ..cubicTo(50, -4, 62, -13, 78, -17)
      ..quadraticBezierTo(84, -24, 92, -20)
      ..lineTo(105, -14)
      ..lineTo(91, -12)
      ..cubicTo(80, -6, 62, 6, 40, 6)
      ..cubicTo(20, 17, -20, 13, -42, -1)
      ..close(),
    kara,
    kontur: 1.3,
  );
  el._sira(const Offset(-28, -1), const Offset(34, 0), 9, 1.2);
  _mCiz(c, _Mo.burgu, const Offset(15, -5), 7, a: 0.8);
  _mCiz(c, _Mo.goz, const Offset(-14, -3), 6, a: 0.7);
  // Han'dır: başında üç dilimli taç.
  el._deri(
    Path()
      ..moveTo(80, -22)
      ..lineTo(77, -33)
      ..lineTo(83, -28)
      ..lineTo(86, -37)
      ..lineTo(89, -28)
      ..lineTo(96, -31)
      ..lineTo(92, -20)
      ..close(),
    const Color(0xFFD89A3C),
    kontur: 0.9,
  );
  el._delik(const Offset(88, -17.4), 1.7);
  c.drawPath(
    Path()
      ..moveTo(93, -18)
      ..lineTo(105, -14)
      ..lineTo(93, -13)
      ..close(),
    Paint()..color = const Color(0xFFB87A30),
  );
  kanat(0);
  c.restore();
}

/// Deri kök: [n] noktalarından geçer, kalınlığı w0'dan w1'e iner.
void _wKok(Canvas c, List<Offset> n, double w0, double w1) {
  final sol = <Offset>[], sag = <Offset>[];
  for (var i = 0; i < n.length; i++) {
    final d = n[math.min(n.length - 1, i + 1)] - n[math.max(0, i - 1)];
    final nn = Offset(-d.dy, d.dx) / math.max(0.01, d.distance);
    final w = _agLerp(w0, w1, i / (n.length - 1)) / 2;
    sol.add(n[i] + nn * w);
    sag.add(n[i] - nn * w);
  }
  final p = Path()..addPolygon([...sol, ...sag.reversed], true);
  c.drawPath(p, Paint()..color = const Color(0xFF1C0D07));
  c.drawPath(p, _aOyma(0.24, 0.9));
  final m = Path()..moveTo(n.first.dx, n.first.dy);
  for (final o in n) {
    m.lineTo(o.dx, o.dy);
  }
  c.drawPath(m, _aOyma(0.16, 0.8));
}

List<Offset> _wKivrim(
  Offset a,
  Offset b,
  double gen,
  double evre, [
  int n = 22,
]) => [
  for (var i = 0; i <= n; i++)
    Offset.lerp(a, b, i / n)! +
        Offset(gen * math.sin(i / n * 7 + evre) * math.sin(math.pi * i / n), 0),
];

// ------------------------------------------------------------- orman

/// Çam: kat kat kara dallar.
void _wCam(Canvas c, double x, double dip, double h) {
  final p = Path()..moveTo(x, dip - h);
  for (final y in const [1.0, -1.0]) {
    final l = <Offset>[];
    for (var i = 1; i <= 6; i++) {
      final t = i / 6, w = h * 0.23 * t;
      l
        ..add(Offset(x + y * w, dip - h + h * 0.86 * t + h * 0.03))
        ..add(Offset(x + y * w * 0.45, dip - h + h * 0.86 * t));
    }
    for (final o in y > 0 ? l : l.reversed) {
      p.lineTo(o.dx, o.dy);
    }
    if (y > 0) {
      p
        ..lineTo(x + h * 0.02, dip + 20)
        ..lineTo(x - h * 0.02, dip + 20);
    }
  }
  p.close();
  c.drawPath(p, _zTas(dip - h, dip));
  for (var i = 1; i < 6; i++) {
    final t = i / 6, w = h * 0.17 * t;
    c.drawPath(
      Path()
        ..moveTo(x - w, dip - h + h * 0.86 * t)
        ..quadraticBezierTo(
          x,
          dip - h + h * 0.80 * t,
          x + w,
          dip - h + h * 0.86 * t,
        ),
      _aOyma(0.20, 0.9),
    );
  }
}

/// Ak kayın: gövdesi ışık geçirir, çizikleri kara; tepesinde yapraklar.
void _wKayin(Canvas c, double x, double dip, double h, int t) {
  double n(double v) => PerdePainter._noise1(v + t * 9.1) * 2 - 1;
  final w = h * 0.032;
  final p = Path()
    ..moveTo(x - w * 1.5, dip + 20)
    ..quadraticBezierTo(x - w + 6 * n(1), dip - h * 0.5, x - w * 0.4, dip - h)
    ..lineTo(x + w * 0.4, dip - h)
    ..quadraticBezierTo(x + w + 6 * n(1), dip - h * 0.5, x + w * 1.5, dip + 20)
    ..close();
  for (var i = 0; i < 5; i++) {
    final y = dip - h * (0.60 + 0.08 * i);
    final s = i.isEven ? -1.0 : 1.0;
    c.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(
          x + s * h * 0.07,
          y - h * 0.03,
          x + s * h * 0.13,
          y - h * 0.10,
        ),
      _stroke(Paint()..color = const Color(0xFF2A140A), w * 0.7),
    );
  }
  c.drawPath(
    p,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(x - w * 1.5, 0),
        Offset(x + w * 1.6, 0),
        const [Color(0xFFF0BE78), Color(0xFFD0904E), Color(0xFF7A4622)],
        const [0, 0.55, 1],
      ),
  );
  c.save();
  c.clipPath(p);
  for (var i = 0; i < 17; i++) {
    final y = dip - h * (i + 0.5) / 17 + 3 * n(i * 1.7);
    final b = w * (0.6 + 0.7 * n(i * 2.3).abs());
    final xx = x + (i.isEven ? -w * 1.2 : w * 0.2);
    c.drawOval(
      Rect.fromLTWH(xx, y, b * 1.5, h * 0.010 + 1),
      Paint()..color = const Color(0xFF2A140A),
    );
  }
  c.restore();
  c.drawPath(p, _stroke(Paint()..color = const Color(0xFF2A140A), 1.1));
  for (var i = 0; i < 46; i++) {
    final q = i * 2.4, r = h * 0.19 * math.sqrt((i + 0.5) / 46);
    final o = Offset(
      x + math.cos(q) * r * 0.9,
      dip - h * 0.94 + math.sin(q) * r,
    );
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(q * 1.7);
    c.drawPath(
      Path()
        ..moveTo(-h * 0.030, 0)
        ..quadraticBezierTo(0, -h * 0.024, h * 0.032, 0)
        ..quadraticBezierTo(0, h * 0.024, -h * 0.030, 0),
      Paint()
        ..color = i % 6 == 0
            ? const Color(0xFFD8944A)
            : (i.isEven ? const Color(0xFF3A1E10) : const Color(0xFF26120A)),
    );
    c.restore();
  }
}

/// Ötüken ormanı: uzakta ince deri, önde kayınlar ile çamlar.
void _wOrman(Canvas c, double time, {double gece = 0.25, bool on = true}) {
  _zHava(c, gece, time, yildiz: gece > 0.5 ? 18 : 0);
  _zDag(c, const Offset(560, 96), 640, 344, 0.55, tohum: 31);
  _zDag(c, const Offset(120, 140), 520, 344, 0.62, tohum: 32);
  c.drawPicture(
    _sakli('orman uzak', (c) {
      c.saveLayer(null, Paint()..color = const Color(0x66000000));
      for (var i = 0; i < 26; i++) {
        _wCam(c, -20 + i * 32.0, 344, 70.0 + (i * 37 % 54));
      }
      c.restore();
    }),
  );
  _gSis(c, 220, 346, 0.6);
  if (!on) return;
  c.drawPicture(
    _sakli('orman orta', (c) {
      c.saveLayer(null, Paint()..color = const Color(0xB8000000));
      for (final (i, x) in const [
        14.0,
        118.0,
        236.0,
        372.0,
        470.0,
        604.0,
        700.0,
        786.0,
      ].indexed) {
        if (i.isEven) {
          _wCam(c, x, 348, 168.0 + (i * 29 % 50));
        } else {
          _wKayin(c, x, 348, 190.0 + (i * 31 % 40), i);
        }
      }
      c.restore();
    }),
  );
  _gSis(c, 260, 350, 0.35);
}

double _wYer(double x) => 350 + 4 * math.sin(x / 91 + 2) + 2 * math.sin(x / 33);

/// Yapraklardan süzülen gün ışığı.
void _wHuzme(Canvas c, double x0, double x1, double w, double a) {
  if (a <= 0) return;
  c.drawPath(
    Path()
      ..moveTo(x0 - w * 0.35, -40)
      ..lineTo(x0 + w * 0.35, -40)
      ..lineTo(x1 + w * 0.6, 356)
      ..lineTo(x1 - w * 0.6, 356)
      ..close(),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -20),
        const Offset(0, 360),
        [
          const Color(0xFFFFE8B4).withValues(alpha: 0.60 * a),
          const Color(0xFFFFE8B4).withValues(alpha: 0.24 * a),
        ],
      ),
  );
  c.drawOval(
    Rect.fromCenter(center: Offset(x1, 357), width: w * 1.35, height: 15),
    Paint()..color = const Color(0xFFFFE8B4).withValues(alpha: 0.16 * a),
  );
}

/// Hayat Ağacı: göğe uzanan gövde, dalları, ışık kesikli yaprakları.
void _wAgacCiz(Canvas c, double x) {
  const dip = 352.0;
  final deri = _zTas(-40, dip);
  void dal(Offset a, Offset k, Offset b, double w0, double w1) {
    final l = [
      for (var i = 0; i <= 14; i++)
        Offset.lerp(
          Offset.lerp(a, k, i / 14)!,
          Offset.lerp(k, b, i / 14)!,
          i / 14,
        )!,
    ];
    _wKok(c, l, w0, w1);
  }

  final dallar = [
    (Offset(x - 20, 236), Offset(x - 90, 214), Offset(x - 232, 196), 26.0, 7.0),
    (Offset(x + 18, 214), Offset(x + 90, 196), Offset(x + 210, 150), 24.0, 6.0),
    (Offset(x - 14, 150), Offset(x - 80, 110), Offset(x - 200, 78), 22.0, 6.0),
    (Offset(x + 14, 136), Offset(x + 70, 84), Offset(x + 180, 48), 20.0, 5.0),
    (Offset(x - 6, 90), Offset(x - 40, 30), Offset(x - 120, -20), 18.0, 6.0),
    (Offset(x + 6, 90), Offset(x + 30, 30), Offset(x + 90, -20), 18.0, 6.0),
    (Offset(x - 84, 214), Offset(x - 120, 196), Offset(x - 150, 160), 9.0, 3.0),
    (
      Offset(x + 110, 188),
      Offset(x + 140, 176),
      Offset(x + 170, 194),
      8.0,
      3.0,
    ),
  ];
  for (final (a, k, b, w0, w1) in dallar) {
    dal(a, k, b, w0, w1);
  }
  final g = Path()
    ..moveTo(x - 104, dip + 14)
    ..cubicTo(x - 56, dip - 14, x - 42, 280, x - 34, 214)
    ..cubicTo(x - 28, 140, x - 20, 70, x - 12, -40)
    ..lineTo(x + 14, -40)
    ..cubicTo(x + 20, 70, x + 28, 140, x + 34, 214)
    ..cubicTo(x + 42, 280, x + 60, dip - 14, x + 110, dip + 14)
    ..lineTo(x + 52, dip + 5)
    ..lineTo(x + 30, dip + 20)
    ..lineTo(x, dip + 6)
    ..lineTo(x - 34, dip + 20)
    ..lineTo(x - 52, dip + 5)
    ..close();
  c.drawPath(g, deri);
  c.save();
  c.clipPath(g);
  for (var i = -5; i <= 5; i++) {
    final p = Path()..moveTo(x + i * 3.0, -40);
    for (var y = -40.0; y <= dip + 10; y += 16) {
      final w =
          13 +
          22 * math.pow((y + 40) / 390, 1.6) +
          (y > 280 ? (y - 280) * 0.6 : 0);
      p.lineTo(x + i / 5 * w + 2.4 * math.sin(y / 23 + i), y);
    }
    c.drawPath(p, _aOyma(0.17, i.isEven ? 1.4 : 0.9));
  }
  c.restore();
  c.drawPath(g, _aOyma(0.30, 1.1));
  // Yaprak bulutları.
  var j = 0;
  for (final (ox, oy, r) in [
    (x - 226, 176.0, 40.0),
    (x - 200, 58.0, 58.0),
    (x - 120, 14.0, 66.0),
    (x - 40, -10.0, 64.0),
    (x + 44, -8.0, 66.0),
    (x + 120, 14.0, 62.0),
    (x + 196, 38.0, 56.0),
    (x + 216, 134.0, 46.0),
    (x - 150, 146.0, 24.0),
  ]) {
    j++;
    final n = (r * 1.7).round();
    for (var i = 0; i < n; i++) {
      final q = i * 2.39996 + j, rr = r * math.sqrt((i + 0.5) / n);
      final o = Offset(
        ox + math.cos(q) * rr * 1.25,
        oy + math.sin(q) * rr * 0.8,
      );
      final b = 7.5 + (i * 13 % 5);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(q * 1.3);
      c.drawPath(
        Path()
          ..moveTo(-b, 0)
          ..quadraticBezierTo(0, -b * 0.74, b, 0)
          ..quadraticBezierTo(0, b * 0.74, -b, 0),
        Paint()
          ..color = i % 9 == 0
              ? _zIsik
              : (i % 3 == 0
                    ? const Color(0xFF3E2212)
                    : const Color(0xFF1E0E07)),
      );
      c.restore();
    }
  }
}

void _wAgac(Canvas c, double x) =>
    c.drawPicture(_sakli('hayat agaci $x', (c) => _wAgacCiz(c, x)));

/// Dallardaki can kuşları: ışıktan küçük kuşlar.
void _wCanlar(Canvas c, double x, double time, double a) {
  for (final (i, (dx, y)) in const [
    (-180.0, 188.0),
    (130.0, 176.0),
    (170.0, 158.0),
    (-120.0, 88.0),
    (92.0, 88.0),
    (-164.0, 74.0),
  ].indexed) {
    final o = Offset(x + dx, y - 7 - 3 * math.sin(time * 3 + i * 2).abs());
    c.drawCircle(
      o,
      17,
      Paint()
        ..shader = ui.Gradient.radial(o, 17, [
          _zIsik.withValues(alpha: 0.6 * a),
          _zIsik.withValues(alpha: 0),
        ]),
    );
    c.drawPath(
      Path()
        ..moveTo(o.dx - 9, o.dy - 1)
        ..quadraticBezierTo(o.dx - 1, o.dy - 6, o.dx + 5, o.dy - 4)
        ..lineTo(o.dx + 9, o.dy - 3)
        ..quadraticBezierTo(o.dx + 5, o.dy + 5, o.dx - 3, o.dy + 3)
        ..close(),
      Paint()..color = const Color(0xFFFFEFC4).withValues(alpha: a),
    );
  }
}

// ------------------------------------------------------------------ o0

/// Kökün indiği oyuk.
Path _wOyuk() => Path()
  ..moveTo(360, -60)
  ..cubicTo(350, 40, 330, 70, 210, 110)
  ..cubicTo(80, 150, 40, 250, 60, 352)
  ..lineTo(730, 352)
  ..cubicTo(760, 240, 700, 150, 600, 112)
  ..cubicTo(480, 72, 450, 40, 440, -60)
  ..close();

/// "Kök kıpırdadı; canlı gibi Sâye'yi sardı, yukarıya, ışığa çekti."
void _wKokCeker(Canvas c, double time, double u) {
  final sar = _gEase(_span(u, 0.10, 0.36));
  final cik = _gEase(_span(u, 0.40, 0.98));
  // Yukarıdan sızan ışık.
  const g = Offset(400, 6);
  c.drawPicture(
    _sakli('yer alti kok', (c) {
      _zKaya(c, -50, _wOyuk());
    }),
  );
  c.drawCircle(
    g,
    330,
    Paint()
      ..shader = ui.Gradient.radial(g, 330, [
        const Color(0xFFFFEBC0).withValues(alpha: 0.75 + 0.2 * cik),
        const Color(0x00FFEBC0),
      ]),
  );
  c.save();
  c.clipPath(_wOyuk());
  for (var i = 0; i < 11; i++) {
    final x = 96.0 + i * 62;
    if ((x - 400).abs() < 46) continue;
    final y0 =
        (x < 210
            ? 110 + (210 - x) * 0.80
            : x < 400
            ? 110 - (x - 210) * 0.36
            : x < 600
            ? 60 + (x - 440) * 0.33
            : 112 + (x - 600) * 0.42) -
        34;
    _wKok(
      c,
      _wKivrim(
        Offset(x, y0),
        Offset(x + 16 * math.sin(i * 2.0), y0 + 74 + (i * 47 % 96)),
        15,
        i * 1.7 + 0.25 * math.sin(time * 0.8 + i),
      ),
      13 - (i % 3) * 3,
      1.6,
    );
  }
  c.restore();
  const s = 1.85;
  final feet = Offset(400 + 5 * math.sin(time * 1.6) * cik, 350 - 236 * cik);
  final bel = feet + const Offset(0, -30 * s);
  final uc = Offset.lerp(
    const Offset(430, 236),
    bel + const Offset(20, -6),
    sar,
  )!;
  final kipir = 26 * (1 - sar) + 5;
  // Ana kök, ardındaki sargı, Sâye, önündeki sargı.
  List<Offset> sargi(double dy, double r, double q0, double q1) => [
    for (var i = 0; i <= 16; i++)
      bel +
          Offset(
            r * math.cos(q0 + (q1 - q0) * i / 16),
            dy + 5.4 * math.sin(q0 + (q1 - q0) * i / 16) + 5 * i / 16,
          ),
  ];
  _wKok(c, _wKivrim(const Offset(404, -50), uc, kipir, time * 2.2), 21, 10);
  if (sar > 0.05) {
    _wKok(c, sargi(-7, 21, 0, -math.pi * sar), 9, 7);
    _wKok(c, sargi(8, 20, 0, -math.pi * sar), 7, 6);
  }
  PerdeSaye.riding = cik > 0.02;
  _agSaye(c, feet, s, time, 1, raise: 0.5 * sar * (1 - cik) + 0.8 * cik);
  PerdeSaye.riding = false;
  if (sar > 0.5) {
    final q = (sar - 0.5) * 2;
    _wKok(c, sargi(-3, 21, math.pi, math.pi * (1 - q)), 8, 7);
    _wKok(c, sargi(12, 20, math.pi, math.pi * (1 - q)), 7, 4);
  }
  // Dökülen toprak.
  for (var i = 0; i < 16; i++) {
    final k = (time * 0.7 + i / 16) % 1;
    c.drawCircle(
      Offset(362 + (i * 31 % 78), 40 + 310 * k * k),
      1.2 + (i % 3) * 0.8,
      Paint()
        ..color = const Color(0xFF2A140A)
            .withValues(alpha: (1 - k) * _span(u, 0.06, 0.2)),
    );
  }
}

// ------------------------------------------------------------------ o1

/// "Topraktan çıktığında gün ağarıyordu… derin bir nefes aldı."
void _wSafak(Canvas c, double time, double u) {
  final gun = _gEase(_span(u, 1.05, 1.80));
  final o = Offset(590, 340 - 120 * gun);
  c.drawCircle(
    o,
    330,
    Paint()
      ..shader = ui.Gradient.radial(o, 330, [
        const Color(0xFFFFEBC0).withValues(alpha: 0.35 + 0.5 * gun),
        const Color(0x00FFEBC0),
      ]),
  );
  c.drawCircle(o, 34, Paint()..color = const Color(0xFFFFE8BC));
  _wOrman(c, time, gece: 0.75 * (1 - gun));
  for (var i = 0; i < 7; i++) {
    final k = (time * 0.05 + i * 0.147) % 1;
    _gMarti(
      c,
      Offset(-30 + 860 * k, 66 + (i * 37 % 80) + 9 * math.sin(time + i)),
      0.62,
      time + i * 0.7,
      _span(u, 1.3, 1.5),
    );
  }
  _zOva(c, _wYer, koyu: 0.25);
  final cik = _gEase(_span(u, 1.02, 1.28));
  final sx = 236 + 90 * _span(u, 1.34, 1.62);
  final nefes =
      _gEase(_span(u, 1.66, 1.78)) * (1 - _gEase(_span(u, 1.86, 1.96)));
  c.save();
  c.clipRect(Rect.fromLTRB(-60, -60, 840, cik < 1 ? 359 : 460));
  _agSaye(
    c,
    Offset(sx, _wYer(sx) + 4 + 128 * (1 - cik)),
    1.85,
    time,
    1,
    raise: 0.6 * nefes + 0.7 * (1 - cik),
  );
  c.restore();
  if (u < 1.5) {
    // Açılan toprak.
    final a = 1 - _span(u, 1.36, 1.5);
    c.drawPath(
      Path()
        ..moveTo(196, 358)
        ..quadraticBezierTo(204, 341, 222, 346)
        ..quadraticBezierTo(236, 352, 252, 345)
        ..quadraticBezierTo(270, 341, 278, 358)
        ..close(),
      Paint()..color = const Color(0xFF1E0E07).withValues(alpha: a),
    );
    for (var i = 0; i < 12; i++) {
      final k = _span(u, 1.02 + i * 0.012, 1.18 + i * 0.012);
      if (k <= 0 || k >= 1) continue;
      c.drawCircle(
        Offset(236 + (i - 5.5) * 13 * k, 346 - 58 * math.sin(math.pi * k)),
        2.2 + (i % 3),
        Paint()..color = const Color(0xFF1E0E07),
      );
    }
  }
}

// ------------------------------------------------------------------ o2

/// Göktürk harfi: 24×30'luk kutuda çizgiler.
Path _wHarf(int i) {
  const h = [
    [(4, 28), (4, 2), (18, 10)],
    [(4, 2), (18, 14), (4, 28)],
    [(11, 28), (11, 2), (3, 10), (11, 2), (19, 10)],
    [(4, 2), (4, 28), (18, 28)],
    [(3, 28), (11, 2), (19, 28)],
    [(4, 2), (18, 28), (18, 2), (4, 28)],
    [(4, 28), (4, 2), (18, 2), (18, 28)],
    [(18, 2), (6, 9), (18, 16), (6, 28)],
    [(11, 2), (3, 15), (11, 28), (19, 15), (11, 2)],
  ];
  final l = h[i % h.length];
  final p = Path()..moveTo(l.first.$1 + 0.0, l.first.$2 + 0.0);
  for (final o in l.skip(1)) {
    p.lineTo(o.$1 + 0.0, o.$2 + 0.0);
  }
  return p;
}

/// "Taşın dibinde yaşlı bir kam… 'Ötüken'de otur, yurdun hep yaşar.'"
void _wYaziliTas(Canvas c, double time, double u) {
  _wOrman(c, time, gece: 0.2);
  const t = Rect.fromLTRB(430, 58, 580, 356);
  c.drawPicture(
    _sakli('yazili tas', (c) {
      final p = Path()
        ..moveTo(t.left - 8, 372)
        ..lineTo(t.left, 120)
        ..cubicTo(t.left + 6, 74, 474, 56, 505, 54)
        ..cubicTo(540, 56, t.right - 6, 78, t.right, 122)
        ..lineTo(t.right + 8, 372)
        ..close();
      c.drawPath(p, _zTas(54, 360));
      c.save();
      c.clipPath(p);
      for (var i = 0; i < 9; i++) {
        c.drawPath(
          Path()
            ..moveTo(430 + (i * 53 % 150), 60 + (i * 71 % 280))
            ..relativeLineTo(12, 14)
            ..relativeLineTo(-4, 13),
          _aOyma(0.16, 1),
        );
      }
      c.restore();
      c.drawPath(p, _aOyma(0.4, 1.3));
      // Tepesinde dağ keçisi damgası.
      c.drawPath(
        Path()
          ..moveTo(486, 100)
          ..lineTo(488, 86)
          ..lineTo(514, 86)
          ..lineTo(516, 100)
          ..moveTo(514, 86)
          ..lineTo(520, 76)
          ..cubicTo(512, 60, 496, 64, 492, 74),
        _stroke(Paint()..color = _zIsik, 2.6)..strokeJoin = StrokeJoin.round,
      );
      // Kaide: kaplumbağa.
      final k = Path()
        ..moveTo(396, 372)
        ..quadraticBezierTo(410, 336, 460, 334)
        ..lineTo(552, 334)
        ..quadraticBezierTo(604, 338, 616, 372)
        ..close();
      c.drawPath(k, _zTas(330, 370, koyu: 0.6));
      c.drawPath(k, _aOyma(0.3, 1.1));
    }),
  );
  // Harfler okundukça ışır.
  for (var j = 0; j < 6; j++) {
    for (var i = 0; i < 6; i++) {
      final n = j * 6 + i;
      final ok = _gEase(_span(u, 2.30 + n * 0.014, 2.36 + n * 0.014));
      c.save();
      c.translate(554 - j * 22.0, 118 + i * 34.0);
      c.scale(0.72);
      c.drawPath(
        _wHarf(n * 5 + j),
        _stroke(
          Paint()..color = _zIsik.withValues(alpha: 0.30 + 0.70 * ok),
          3.2,
        )..strokeJoin = StrokeJoin.round,
      );
      c.restore();
    }
  }
  _zOva(c, _wYer, koyu: 0.3);
  final soz = _span(u, 2.40, 2.45) * (1 - _span(u, 2.90, 2.94));
  _wKamOtur(
    c,
    Offset(400, _wYer(400) + 10),
    196,
    time,
    sol: true,
    vur: math.pow(math.sin(time * 1.6).abs(), 5).toDouble(),
    soz: soz,
  );
  final sx = _agLerp(40, 178, _span(u, 2.02, 2.34));
  _agSaye(c, Offset(sx, _wYer(sx) + 12), 1.85, time, 1);
}

// ------------------------------------------------------------------ o3

/// "Dalında ak kanatlı bir ana oturuyordu: Umay. Sâye onu tanıdı."
void _wHayatAgaci(Canvas c, double time, double u) {
  final ac = _gEase(_span(u, 3.25, 3.46));
  final yak = _gEase(_span(u, 3.42, 3.86));
  _gKamera(c, 1 + 0.16 * yak, const Offset(330, 230), () {
    _wOrman(c, time, gece: 0.2, on: false);
    final hu = _span(u, 3.05, 3.3);
    _wHuzme(c, 250, 200, 80, 0.5 * hu);
    _wHuzme(c, 380, 350, 130, 0.7 * hu);
    _wAgac(c, 560);
    _wCanlar(c, 560, time, _span(u, 3.1, 3.4));
    _zOva(c, _wYer, koyu: 0.35);
    _wUmay(c, const Offset(390, 194), 1.02, time, ac: 0.15 + 0.85 * ac);
    final sx = _agLerp(30, 176, _span(u, 3.0, 3.34));
    _agSaye(
      c,
      Offset(sx, _wYer(sx) + 6),
      1.7,
      time,
      1,
      raise: 0.45 * _gEase(_span(u, 3.60, 3.72)),
    );
  });
}

// ------------------------------------------------------------------ o4

/// "Ama Sâye yalnız çıkmamıştı… 'Karabasan. Kaç, kızım!'"
void _wSizan(Canvas c, double time, double u) {
  final siz = _gEase(_span(u, 4.10, 4.72));
  _wOrman(c, time, gece: 0.3 + 0.7 * siz, on: false);
  _wAgac(c, 560);
  _zOva(c, _wYer, koyu: 0.4 + 0.4 * siz);
  _wUmay(
    c,
    const Offset(390, 194),
    1.02,
    time,
    ac: 1 + 0.10 * math.sin(time * 7) * _span(u, 4.70, 4.76),
  );
  final kac = _gEase(_span(u, 4.76, 4.98));
  // Topraktan sızar, Sâye'nin ardında yükselir.
  c.save();
  c.clipRect(const Rect.fromLTRB(-60, -60, 840, 356));
  _wKarabasan(
    c,
    Offset(76, 356 + 196 * (1 - siz)),
    0.86,
    time,
    uzan: 0.55 * _span(u, 4.62, 4.84),
    a: math.min(1, siz * 5),
  );
  c.restore();
  final sx = 226 + 60 * kac;
  _agSaye(
    c,
    Offset(sx, _wYer(sx) + 6),
    1.7,
    time,
    1,
    flip: u > 4.60 && u < 4.76,
    jar: 1 - 0.35 * siz,
  );
}

// ------------------------------------------------------------------ o5

/// "Karabasan, uyuyanın göğsüne çöken kara bir ağırlıktı."
void _wCoken(Canvas c, double time, double u) {
  final cok = _gEase(_span(u, 5.05, 5.30));
  final yak = _gEase(_span(u, 5.55, 5.95));
  _wOrman(c, time, gece: 1);
  c.drawRect(
    const Rect.fromLTRB(-60, -60, 840, 460),
    Paint()..color = const Color(0xFF120604).withValues(alpha: 0.42 * cok),
  );
  _zOva(c, _wYer, koyu: 0.8);
  // İki yandan kapanan karanlık.
  _wKarabasan(
    c,
    Offset(_agLerp(20, 214, cok) + 24 * yak, 366),
    _agLerp(0.9, 1.62, cok),
    time,
    uzan: 0.25 + 0.5 * yak,
  );
  final sx = 470.0 + 26 * cok;
  _agSaye(
    c,
    Offset(sx, _wYer(sx) + 8),
    1.85,
    time,
    1,
    flip: true,
    kneel: _gEase(_span(u, 5.34, 5.50)),
    jar: 1 - 0.5 * yak * (0.7 + 0.3 * math.sin(time * 17)),
  );
}

// ------------------------------------------------------------------ o6

/// "Ama ışığa basamaz… Işıkta yürü."
void _wIsiktaYuru(Canvas c, double time, double u) {
  final isik = _gEase(_span(u, 6.0, 6.16));
  final geri = _gEase(_span(u, 6.10, 6.42));
  final yuru = _span(u, 6.40, 6.98);
  _wOrman(c, time, gece: 1 - 0.8 * isik);
  _wHuzme(c, 300, 262, 104, isik);
  _wHuzme(c, 470, 440, 92, _gEase(_span(u, 6.10, 6.26)));
  _wHuzme(c, 640, 616, 104, _gEase(_span(u, 6.22, 6.38)));
  _zOva(c, _wYer, koyu: 0.45);
  for (final (x, a) in [
    (262.0, isik),
    (440.0, _gEase(_span(u, 6.10, 6.26))),
    (616.0, _gEase(_span(u, 6.22, 6.38))),
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 360), width: 132, height: 15),
      Paint()..color = const Color(0xFFFFE8B4).withValues(alpha: 0.13 * a),
    );
  }
  // Ucu ışığa değen gölge yanar gibi çekilir.
  _wKarabasan(
    c,
    Offset(110 - 150 * geri, 364),
    1.45 - 0.35 * geri,
    time,
    uzan: 0.62 * (1 - geri),
    a: 1 - 0.55 * _span(u, 6.5, 6.9),
    kork: geri,
  );
  for (var i = 0; i < 10; i++) {
    final k = (time * 0.8 + i / 10) % 1;
    final a = geri * (1 - _span(u, 6.42, 6.6)) * math.sin(math.pi * k);
    final o = Offset(206 - 60 * k - 90 * geri, 250 + (i * 23 % 90) - 40 * k);
    c.drawCircle(
      o,
      4 + 9 * k,
      Paint()..color = const Color(0xFF160805).withValues(alpha: 0.5 * a),
    );
  }
  final sx = 262 + 370 * yuru;
  _agSaye(c, Offset(sx, _wYer(sx) + 8), 1.85, time, 1);
  for (var i = 0; i < 14; i++) {
    final k = (time * 0.12 + i / 14) % 1;
    final o = Offset(
      240 + (i * 71 % 430) + 14 * math.sin(time + i),
      40 + 300 * k,
    );
    _fPirilti(c, o, 1.8, 0.7 * isik * math.sin(math.pi * k));
  }
}

// ------------------------------------------------------------------ o7

/// Beşinci perde: Ötüken.
void _wOtuken(Canvas c, double time, double u) {
  final k = _span(u, 7, 8);
  _gKamera(c, 1.10 - 0.08 * k, const Offset(420, 200), () {
    _wOrman(c, time, gece: 0.15, on: false);
    _wAgac(c, 470);
    _wCanlar(c, 470, time, 1);
    _wUmay(c, const Offset(300, 194), 0.8, time, ac: 0.8);
    _wHuzme(c, 150, 120, 80, 0.8);
    _wHuzme(c, 640, 660, 96, 0.8);
    _zOva(c, _wYer, koyu: 0.4);
    c.drawPicture(
      _sakli('orman on', (c) {
        _wKayin(c, 22, 372, 330, 3);
        _wCam(c, 764, 372, 330);
      }),
    );
    final sx = 130 + 130 * _span(u, 7.0, 7.95);
    _agSaye(c, Offset(sx, _wYer(sx) + 8), 1.45, time, 1);
  });
}

// ============================================================== Ak Ana

/// Ak Ana'nın deri tasviri: suyun üstünde kalan yanı.
void _wAkAna(
  Canvas c,
  Offset su,
  double s,
  double time,
  double kucak, {
  double isik = 1,
  double dalan = 0,
}) {
  c.save();
  c.clipRect(Rect.fromLTRB(-80, -200, 860, su.dy + 7));
  c.saveLayer(
    null,
    Paint()
      ..colorFilter = const ColorFilter.mode(
        Color(0xFFDDAA6C),
        BlendMode.modulate,
      ),
  );
  _nAkAna(
    c,
    su + Offset(0, dalan * 230 * s + 2.5 * math.sin(time * 1.1)),
    s,
    time,
    kucak,
    isik,
  );
  // Eteğinin suya değen kuşağı: analığın elibelindesi, su yolu.
  if (dalan < 0.4) {
    for (var i = -2; i <= 2; i++) {
      _mCiz(
        c,
        i.isEven ? _Mo.eli : _Mo.su,
        su + Offset(i * 12.5, -22 + 0.9 * i * i) * s,
        6.4 * s,
        r: const Color(0xFF8A4A24),
        a: 0.85,
      );
    }
  }
  c.restore();
  c.restore();
}

/// İlk su: ağır, koyu; üstünde ışık kırıkları.
void _wSu(Canvas c, double y, double time) {
  _kDalga(c, y, time * 0.55, 3, const Color(0xFF4A5E50), 1);
  _kDalga(c, y + 16, time * 0.7, 4, const Color(0xFF31483F), 2);
  c.drawRect(
    Rect.fromLTRB(-60, y + 14, 840, 460),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, y + 14),
        const Offset(0, 420),
        const [Color(0x0010201C), Color(0xE60B1613)],
      ),
  );
  for (var i = 0; i < 24; i++) {
    final yy = y + 10 + (i * 29 % 100) * (1 - 0.0) * (400 - y) / 110;
    final x = (i * 137 % 820) - 20 + 9 * math.sin(time * 0.8 + i);
    c.drawLine(
      Offset(x, yy),
      Offset(x + 13 + (i % 4) * 7, yy),
      _aOyma(0.22 + 0.22 * math.sin(time * 1.3 + i * 1.7).abs(), 1.2),
    );
  }
}

/// Sudaki halkalar.
void _wHalka(Canvas c, Offset o, double time, double a, {double w = 90}) {
  if (a <= 0) return;
  for (var i = 0; i < 4; i++) {
    final k = (time * 0.45 + i / 4) % 1;
    c.drawOval(
      Rect.fromCenter(
        center: o,
        width: w * (0.4 + 1.5 * k),
        height: w * (0.05 + 0.18 * k),
      ),
      _stroke(_hole(0.55 * a * (1 - k)), 1.5),
    );
  }
}

/// Sıçrayan su.
void _wSicra(Canvas c, Offset o, double k, {double s = 1}) {
  if (k <= 0 || k >= 1) return;
  for (var i = 0; i < 18; i++) {
    final v = (i / 17 - 0.5) * 2;
    c.drawCircle(
      o +
          Offset(
                v * 74 * k,
                -math.sin(math.pi * k) *
                    (92 - 60 * v.abs()) *
                    (0.6 + (i % 3) * 0.2),
              ) *
              s,
      (3.4 * (1 - k) + 0.8) * s,
      _hole(0.85 * (1 - k)),
    );
  }
}

// ------------------------------------------------------------------ a0

/// "Kulağını bir taşa dayadı… su bir ses oldu: 'Hoş geldin, kızım.'"
void _wSuSesi(Canvas c, double time, double u) {
  final ses = _gEase(_span(u, 0.40, 0.56));
  final an = _gEase(_span(u, 0.62, 0.86));
  c.drawPicture(
    _sakli('su oyugu', (c) {
      final sol = Path()
        ..moveTo(-90, -90)
        ..lineTo(330, -90)
        ..cubicTo(372, 20, 348, 70, 366, 140)
        ..cubicTo(384, 210, 352, 270, 372, 356)
        ..lineTo(-90, 356)
        ..close();
      final sag = Path()
        ..moveTo(486, 470)
        ..cubicTo(470, 250, 500, 110, 620, 84)
        ..cubicTo(740, 90, 800, 190, 860, 210)
        ..lineTo(860, 470)
        ..close();
      c.drawRect(
        const Rect.fromLTRB(-60, -60, 840, 470),
        Paint()..color = const Color(0xFF100705),
      );
      _zKaya(c, -60, _zBirlesik([sol, sag]));
    }),
  );
  // Taşın ardı: su ışığı.
  const g = Offset(650, 250);
  c.save();
  c.clipRect(const Rect.fromLTRB(480, -60, 840, 366));
  c.drawCircle(
    g,
    190,
    Paint()
      ..shader = ui.Gradient.radial(g, 190, [
        const Color(0xFFFFEBC0).withValues(alpha: 0.25 + 0.6 * an),
        const Color(0x00FFEBC0),
      ]),
  );
  c.restore();
  if (an > 0) {
    _wAkAna(
      c,
      const Offset(650, 316),
      0.92,
      time,
      0.2 + 0.6 * an,
      isik: an,
      dalan: 1 - an,
    );
  }
  c.save();
  c.clipPath(
    Path()
      ..moveTo(486, 470)
      ..cubicTo(482, 340, 482, 330, 484, 306)
      ..lineTo(840, 306)
      ..lineTo(840, 470)
      ..close(),
  );
  _wSu(c, 316, time);
  _wHalka(c, const Offset(650, 324), time, an);
  c.restore();
  // Sesi: taştan geçen halkalar.
  for (var i = 0; i < 5; i++) {
    final k = (time * 0.42 + i / 5) % 1;
    c.drawArc(
      Rect.fromCircle(center: const Offset(520, 262), radius: 30 + 190 * k),
      math.pi - 0.5,
      1.0,
      false,
      _stroke(_hole(0.62 * ses * (1 - k)), 1.8),
    );
  }
  // Hayat Ağacı'nın kökleri.
  for (var i = 0; i < 7; i++) {
    final x = 8.0 + i * 58;
    _wKok(
      c,
      _wKivrim(
        Offset(x + 20, -50),
        Offset(x - 8 + 12 * math.sin(i * 1.7), 190 + (i * 71 % 150)),
        22,
        i * 1.3 + 0.15 * math.sin(time * 0.7 + i),
      ),
      24 - (i % 3) * 6,
      2.4,
    );
  }
  _aDeriZemin(c, 352);
  final kay = _gEase(_span(u, 0.04, 0.34));
  final yur = _span(u, 0.34, 0.44);
  final sx = _agLerp(150, 196, kay) + 118 * yur;
  PerdeSaye.riding = kay < 0.98;
  _agSaye(
    c,
    Offset(sx, _agLerp(40, 356, kay)),
    1.85,
    time,
    1,
    raise: 0.9 * (1 - kay) + 0.42 * ses,
    rot: 0.10 * ses,
  );
  PerdeSaye.riding = false;
}

/// Kaya zemini: düz, oymalı.
void _aDeriZemin(Canvas c, double y) {
  final p = Path()..moveTo(-60, 460);
  for (var x = -60.0; x <= 484; x += 12) {
    p.lineTo(x, y + 2 * math.sin(x / 37));
  }
  p
    ..lineTo(500, 460)
    ..close();
  c.drawPath(p, _zTas(y, 410, koyu: 0.5));
  c.drawPath(p, _aOyma(0.3, 1.1));
}

// ------------------------------------------------------------------ a1

/// Masalın kişisi: suyun üstünde uçar.
void _wKisiUc(Canvas c, Offset o, double h, double time, {double rot = 1.25}) =>
    _Deri.ciz(
      c,
      o,
      h,
      _wKisi,
      _DeriPose(
        omuzOn: 2.7 + 0.12 * math.sin(time * 2),
        dirsekOn: 0.15,
        omuzArka: -0.5,
        dirsekArka: 0.2,
        ayakOn: const Offset(3, 0),
        ayakArka: const Offset(-7, -4),
      ),
      rot: rot,
    );

/// "Kayra Han, bu suyun üstünde kara bir kaz gibi uçardı."
void _wIlkSu(Canvas c, double time, double u) {
  _zHava(c, 0.45, time, yildiz: 20);
  const su = 268.0;
  final gel = _gEase(_span(u, 1.05, 1.5));
  const m = Offset(330, 150);
  c.drawCircle(
    m,
    300,
    Paint()
      ..shader = ui.Gradient.radial(m, 300, const [
        Color(0x66FFE8B8),
        Color(0x00FFE8B8),
      ]),
  );
  _zGolge(c, 0.9, () {
    final x = -160 + 500 * gel + 14 * math.sin(time * 0.6);
    _wKaz(c, Offset(x, 128 + 8 * math.sin(time * 0.9)), 1.22, time);
    _wKisiUc(c, Offset(x - 118, 262 + 6 * math.sin(time * 0.9 + 1)), 112, time);
  });
  _wAkAna(
    c,
    const Offset(628, su + 6),
    1.05,
    time,
    0.4 + 0.3 * math.sin(time * 0.7),
  );
  _wSu(c, su, time);
  _wHalka(c, const Offset(628, su + 14), time, 0.8);
  // Kazın sudaki aksi.
  _zGolge(c, 0.28, () {
    final x = -160 + 500 * gel + 14 * math.sin(time * 0.6);
    c.translate(0, 700);
    c.scale(1, -1);
    c.translate(0, 352);
    _wKaz(c, Offset(x, 0), 0.9, time);
  });
}

// ------------------------------------------------------------------ a2

/// "Sudan yükseldim, 'Yarat,' dedim. Dünya o sözle başladı."
void _wYarat(Canvas c, double time, double u) {
  const su = 292.0;
  final cik = _gEase(_span(u, 2.05, 2.30)) * (1 - _gEase(_span(u, 2.66, 2.90)));
  final soz = _span(u, 2.36, 2.44);
  final dag = _gEase(_span(u, 2.46, 2.86));
  _zHava(c, 0.6 - 0.5 * dag, time, yildiz: 20);
  const o = Offset(390, 150);
  c.drawCircle(
    o,
    380,
    Paint()
      ..shader = ui.Gradient.radial(o, 380, [
        const Color(0xFFFFEBC0).withValues(alpha: 0.30 + 0.40 * soz),
        const Color(0x00FFEBC0),
      ]),
  );
  // Söz halka halka yayılır; ardında dünya belirir.
  if (dag > 0) {
    c.save();
    c.translate(0, 190 * (1 - dag));
    _zDag(c, const Offset(150, 118), 420, 306, 0.34, tohum: 41);
    _zDag(c, const Offset(640, 96), 460, 306, 0.30, tohum: 42);
    c.drawPicture(
      _sakli('ilk agaclar', (c) {
        for (var i = 0; i < 8; i++) {
          _wCam(
            c,
            i < 4 ? 20 + i * 34.0 : 560 + i * 34.0 - 0,
            304,
            50.0 + (i * 23 % 30),
          );
        }
      }),
    );
    c.restore();
  }
  for (var i = 0; i < 5; i++) {
    final k = _span(u, 2.36 + i * 0.05, 2.70 + i * 0.05);
    if (k <= 0 || k >= 1) continue;
    c.drawCircle(o, 30 + 420 * k, _stroke(_hole(0.7 * (1 - k)), 2.4));
  }
  _zGolge(c, 0.88 * (1 - _span(u, 2.80, 2.94)), () {
    _wKaz(
      c,
      Offset(140 - 30 * dag, 110 - 24 * dag + 8 * math.sin(time)),
      0.96,
      time,
    );
  });
  _wAkAna(
    c,
    const Offset(390, su + 6),
    1.28,
    time,
    0.25 + 0.75 * soz,
    dalan: 1 - cik,
  );
  _wSu(c, su, time);
  _wHalka(c, const Offset(390, su + 14), time, 0.9, w: 130);
  _wSicra(c, const Offset(390, su + 6), _span(u, 2.05, 2.24), s: 1.1);
}

// ------------------------------------------------------------------ a3

/// "Kişi yükseğe çıkmak istedi ama suya düştü… bir avucunu ağzında
/// sakladı."
void _wKisiDuser(Canvas c, double time, double u) {
  const su = 176.0;
  final sakla = _gEase(_span(u, 3.76, 3.82));
  _zHava(c, 0.4, time, yildiz: 12);
  const m = Offset(330, 120);
  c.drawCircle(
    m,
    300,
    Paint()
      ..shader = ui.Gradient.radial(m, 300, const [
        Color(0x66FFE8B8),
        Color(0x00FFE8B8),
      ]),
  );
  if (sakla < 1) {
    _katman2(c, 1 - sakla, () {
      // Suyun altı: bezin ışığı yeşile çalar.
      c.drawRect(
        const Rect.fromLTRB(-60, su, 840, 460),
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, su),
            const Offset(0, 400),
            const [Color(0x8C4A6E5E), Color(0xE6142621)],
          ),
      );
      c.drawPath(
        Path()
          ..moveTo(-60, 376)
          ..quadraticBezierTo(180, 352, 330, 366)
          ..quadraticBezierTo(520, 380, 840, 356)
          ..lineTo(840, 460)
          ..lineTo(-60, 460)
          ..close(),
        _zTas(352, 410, koyu: 0.4),
      );
      final yuk = _gEase(_span(u, 3.05, 3.28));
      final dus = _span(u, 3.30, 3.44);
      final dal = _gEase(_span(u, 3.46, 3.60));
      final don = _gEase(_span(u, 3.64, 3.76));
      Offset o;
      double r;
      if (dus <= 0) {
        o = Offset(200 + 70 * yuk, 176 - 84 * yuk);
        r = 1.25 - 0.55 * yuk;
      } else if (dal <= 0) {
        o = Offset(270 + 40 * dus, 92 + 96 * dus * dus);
        r = 0.7 + 1.9 * dus;
      } else {
        o = Offset(310 + 20 * dal, 188 + 178 * dal - 150 * don);
        r = 2.6 + 0.5 * dal - 3.0 * don;
      }
      _zGolge(c, 0.9, () {
        _wKaz(c, Offset(300, 84 + 6 * math.sin(time)), 0.86, time);
        _wKisiUc(c, o + const Offset(0, 36), 96, time, rot: r);
      });
      // Avucundaki toprak ışır.
      final av = _span(u, 3.60, 3.64);
      if (av > 0) {
        final p = o + const Offset(26, -10);
        c.drawCircle(
          p,
          22,
          Paint()
            ..shader = ui.Gradient.radial(p, 22, [
              _zIsik.withValues(alpha: 0.9 * av),
              _zIsik.withValues(alpha: 0),
            ]),
        );
      }
      if (dal > 0) {
        for (var i = 0; i < 12; i++) {
          final k = (time * 0.7 + i / 12) % 1;
          final p = o + Offset(6 * math.sin(k * 9 + i), -30 - 120 * k);
          if (p.dy < su + 6) continue;
          c.drawCircle(
            p,
            2 + (i % 3) * 1.3,
            _stroke(_hole(0.6 * (1 - k)), 1.1),
          );
        }
      }
      _wAkAna(c, const Offset(668, su + 6), 0.72, time, 0.4);
      final kenar = Path()..moveTo(-60, su);
      for (var x = -60.0; x <= 840; x += 8) {
        kenar.lineTo(x, su + 2.6 * math.sin(x / 27 + time * 1.4));
      }
      c.drawPath(kenar, _aOyma(0.85, 2.2));
      _wHalka(c, const Offset(668, su + 8), time, 0.7, w: 70);
      _wSicra(c, const Offset(312, su), _span(u, 3.43, 3.58), s: 1.15);
    });
  }
  if (sakla > 0) {
    // Yakından: toprağı ağzına saklar.
    final ag = _gEase(_span(u, 3.82, 3.90));
    _zGolge(c, 0.92 * sakla, () {
      _Deri.ciz(
        c,
        const Offset(300, 690),
        640,
        _wKisi,
        _DeriPose(
          bas: 0.10,
          egim: 0.06,
          omuzOn: 0.80 + 0.28 * ag,
          dirsekOn: 1.62 + 0.62 * ag,
          omuzArka: 0.2,
        ),
      );
    });
    final e = _Deri.el(
      const Offset(300, 690),
      640,
      _wKisi,
      _DeriPose(
        bas: 0.10,
        egim: 0.06,
        omuzOn: 0.80 + 0.28 * ag,
        dirsekOn: 1.62 + 0.62 * ag,
        omuzArka: 0.2,
      ),
    );
    c.drawCircle(
      e,
      54,
      Paint()
        ..shader = ui.Gradient.radial(e, 54, [
          _zIsik.withValues(alpha: 0.85 * sakla * (1 - 0.6 * ag)),
          _zIsik.withValues(alpha: 0),
        ]),
    );
    for (var i = 0; i < 9; i++) {
      final q = i * 2.4;
      c.drawCircle(
        e + Offset(math.cos(q), math.sin(q)) * (4 + i * 1.4),
        3.2,
        Paint()
          ..color = const Color(0xFF6A3A1A).withValues(alpha: sakla * (1 - ag)),
      );
    }
  }
}

// ------------------------------------------------------------------ a4

/// "Derin bir nefes aldı ve kendini dünyanın ilk suyuna bıraktı."
void _wDalis(Canvas c, double time, double u) {
  const su = 214.0;
  _zHava(c, 0.7, time, yildiz: 14);
  final dal = _span(u, 4.62, 4.83);
  final bat = _gEase(_span(u, 4.83, 5.0));
  c.drawRect(
    const Rect.fromLTRB(-60, su, 840, 460),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, su),
        const Offset(0, 400),
        const [Color(0x994A6E5E), Color(0xF20E1B17)],
      ),
  );
  // Dipte boynuzlu gölge bekler.
  _katman2(
    c,
    0.5,
    () => _zErlik(c, const Offset(470, 520), 0.95, time, uyan: 0.55),
  );
  // Çalınan ışıklar dibe akar.
  for (var i = 0; i < 26; i++) {
    final k = (time * 0.10 + i / 26) % 1;
    final o = Offset(
      _agLerp(760, 470, _gEase(k)) + 26 * math.sin(k * 9 + i),
      _agLerp(-20, 372, k),
    );
    final a = math.min(1.0, (1 - k) * 4);
    c.drawCircle(
      o,
      13,
      Paint()
        ..shader = ui.Gradient.radial(o, 13, [
          _zIsik.withValues(alpha: 0.75 * a),
          _zIsik.withValues(alpha: 0),
        ]),
    );
    c.drawCircle(o, 2.2, _hole(0.95 * a));
  }
  _wAkAna(
    c,
    const Offset(640, su + 6),
    0.86,
    time,
    0.3 + 0.6 * _span(u, 4.0, 4.2),
  );
  // Kök iskele.
  c.drawPicture(
    _sakli('kok iskele', (c) {
      _wKok(
        c,
        _wKivrim(const Offset(-60, 196), const Offset(318, 226), 0, 0),
        56,
        5,
      );
      _wKok(
        c,
        _wKivrim(const Offset(40, 214), const Offset(96, 330), 20, 1),
        22,
        3,
      );
      _wKok(
        c,
        _wKivrim(const Offset(150, 214), const Offset(190, 372), 24, 2),
        18,
        3,
      );
      _wKok(
        c,
        _wKivrim(const Offset(-20, 214), const Offset(-10, 400), 24, 3),
        26,
        5,
      );
      _wKok(
        c,
        _wKivrim(const Offset(30, -60), const Offset(16, 190), 20, 4),
        30,
        22,
      );
    }),
  );
  final nefes =
      _gEase(_span(u, 4.30, 4.44)) * (1 - _gEase(_span(u, 4.52, 4.60)));
  final yur = _span(u, 4.05, 4.28);
  var o = Offset(_agLerp(76, 196, yur), 201 + 3 * yur);
  var r = 0.0;
  if (dal > 0) {
    o = Offset(
      196 + 134 * dal,
      204 - 118 * dal * (1 - dal) * 1.6 + 50 * dal * dal,
    );
    r = 2.7 * _gEase(dal);
  }
  if (bat > 0) o = Offset(330 + 30 * bat, 254 + 96 * bat);
  PerdeSaye.riding = dal > 0;
  final kat = 1 - 0.35 * bat;
  _katman2(c, kat, () {
    c.save();
    if (dal > 0) {
      // Gövdesinin ortasından döner.
      c.translate(o.dx, o.dy - 54);
      c.rotate(r);
      c.translate(-o.dx, -o.dy + 54);
    }
    _agSaye(c, o, 1.75, time, 1, raise: 0.6 * nefes + dal);
    c.restore();
  });
  PerdeSaye.riding = false;
  final kenar = Path()..moveTo(-60, su);
  for (var x = -60.0; x <= 840; x += 8) {
    kenar.lineTo(x, su + 2.6 * math.sin(x / 27 + time * 1.4));
  }
  c.drawPath(kenar, _aOyma(0.8, 2.2));
  _wHalka(c, const Offset(640, su + 8), time, 0.7, w: 80);
  _wSicra(c, const Offset(326, su), _span(u, 4.82, 4.98), s: 1.2);
  _wHalka(c, const Offset(326, su + 6), time, _span(u, 4.84, 4.9), w: 120);
}
