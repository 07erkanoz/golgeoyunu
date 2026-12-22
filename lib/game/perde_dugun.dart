part of 'perde.dart';

// Düğün: Konya, semâ, Yeşil Kubbe ve son. Işık ölmez, kavuşur.

const _qBasiLook = _DeriLook(
  kaftan: Color(0xFF34405E),
  astar: Color(0xFF6E8CB4),
  salvar: Color(0xFF2A3048),
  kusak: Color(0xFF8A9AB4),
  cizme: Color(0xFF2A3048),
  baslik: _DBaslik.kulah,
  baslikRenk: Color(0xFF4A5A7E),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFF0E4CC),
  pelerin: Color(0xFF2A3452),
  uzun: true,
  genis: 1.2,
  motif: _Mo.goz,
);

void _semaPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.lale, _Mo.yildiz];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _qInis(c, time, u));
  sahne(1, () => _qKonyaGorunur(c, time, u));
  sahne(2, () => _qSema(c, time, u));
  sahne(3, () => _qDugunGecesi(c, time, u));
  sahne(4, () => _qSonecekti(c, time, u));
  sahne(5, () => _qAceleEt(c, time, u));
  sahne(6, () => _qDugun(c, time, u), 99);
}

void _kubbePerdesi(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.lale, _Mo.yildiz];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _qTasanIsik(c, time, u));
  sahne(1, () => _qTepedekiler(c, time, u));
  sahne(2, () => _qKandilciBasi(c, time, u));
  sahne(3, () => _qTitreyen(c, time, u), 99);
}

void _sonPerde(Canvas c, double time, double u) {
  _P._c = c;
  _mTakim = const [_Mo.lale, _Mo.yildiz];
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _qSonBasamak(c, time, u));
  sahne(1, () => _qHalka(c, time, u), 5.98);
  sahne(6, () => _qAvuc(c, time, u), 9.75);
  sahne(9.75, () => _qIctenIsik(c, time, u), 11);
  sahne(11, () => _qGogeYukselir(c, time, u));
  sahne(12, () => _qHudhud(c, time, u));
  sahne(13, () => _qYol(c, time, u), 99);
}

// ------------------------------------------------------------- dekor

/// Yeşil Kubbe: dilimli gövde, külâhı çini; kuşakları motifli, alemi ayda.
void _qKubbe(
  Canvas c,
  double x,
  double dip,
  double h, {
  double isik = 0,
  double uzak = 0,
}) {
  if (isik > 0) {
    final m = Offset(x, dip - h * 0.62);
    c.drawCircle(
      m,
      h * 1.05,
      Paint()
        ..shader = ui.Gradient.radial(
          m,
          h * 1.05,
          [
            const Color(0xFFD8F0C8).withValues(alpha: 0.75 * isik),
            const Color(0xFFFFE8B0).withValues(alpha: 0.30 * isik),
            const Color(0x00FFE8B0),
          ],
          const [0, 0.42, 1],
        ),
    );
  }
  c.save();
  c.translate(x, dip);
  c.scale(h / 200);
  c.drawPicture(
    _sakli('yesil kubbe $uzak', (c) {
      c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - uzak));
      // Kaide.
      c.drawRect(
        const Rect.fromLTRB(-62, -46, 62, 30),
        _zTas(-46, 20, koyu: 0.3),
      );
      c.drawRect(const Rect.fromLTRB(-62, -46, 62, 30), _aOyma(0.4, 1.2));
      _mKusak(c, const Offset(-58, -36), const Offset(58, -36), 13, const [
        _Mo.yildiz,
        _Mo.lale,
      ], a: 0.8);
      for (final xx in const [-40.0, 0.0, 40.0]) {
        _aPencere(c, xx, -20, 13, 26, Paint()..color = _zIsik);
      }
      // Dilimli gövde: çini.
      Paint cini(double y0, double y1) => Paint()
        ..shader = ui.Gradient.linear(Offset(0, y0), Offset(0, y1), const [
          Color(0xFF2F6E62),
          Color(0xFF14302C),
        ]);
      final g = Path()
        ..moveTo(-46, -46)
        ..lineTo(-44, -118)
        ..lineTo(44, -118)
        ..lineTo(46, -46)
        ..close();
      c.drawPath(g, cini(-118, -46));
      c.save();
      c.clipPath(g);
      for (var i = -5; i <= 5; i++) {
        c.drawLine(
          Offset(i * 8.6, -118),
          Offset(i * 8.9, -46),
          _aOyma(0.30, 1.4),
        );
        c.drawLine(
          Offset(i * 8.6 + 2.6, -118),
          Offset(i * 8.9 + 2.6, -46),
          _stroke(Paint()..color = const Color(0x660A1A16), 2.6),
        );
      }
      c.restore();
      c.drawPath(g, _aOyma(0.45, 1.3));
      c.drawRect(
        const Rect.fromLTRB(-48, -124, 48, -110),
        Paint()..color = const Color(0xFF1C0D07),
      );
      _mKusak(c, const Offset(-46, -117), const Offset(46, -117), 12, const [
        _Mo.yildiz,
        _Mo.koc,
      ], a: 0.95);
      // Külâh.
      final k = Path()
        ..moveTo(-50, -124)
        ..quadraticBezierTo(-24, -160, 0, -206)
        ..quadraticBezierTo(24, -160, 50, -124)
        ..close();
      c.drawPath(k, cini(-206, -124));
      c.save();
      c.clipPath(k);
      for (var i = -6; i <= 6; i++) {
        c.drawPath(
          Path()
            ..moveTo(0, -206)
            ..quadraticBezierTo(i * 4.2, -160, i * 8.6, -124),
          _aOyma(0.34, 1.3),
        );
      }
      c.restore();
      c.drawPath(k, _aOyma(0.5, 1.3));
      c.restore();
    }),
  );
  _aAlem(c, const Offset(0, -204), 1.5, 1 - uzak);
  c.restore();
}

/// Konya: kubbeler, minareler, ışıklı pencereler; ortasında Yeşil Kubbe.
void _qKonya(
  Canvas c,
  double x,
  double y,
  double s, {
  double isik = 1,
  double uzak = 0.2,
}) {
  final m = Offset(x, y - 30 * s);
  c.save();
  c.translate(m.dx, m.dy);
  c.scale(1, 0.56);
  c.drawCircle(
    Offset.zero,
    250 * s,
    Paint()
      ..shader = ui.Gradient.radial(Offset.zero, 250 * s, [
        const Color(0xFFFFEBC0).withValues(alpha: 0.8 * isik),
        const Color(0x00FFEBC0),
      ]),
  );
  c.restore();
  c.save();
  c.translate(x, y);
  c.scale(s);
  _qKubbe(c, 16, 0, 118, uzak: uzak);
  c.drawPicture(
    _sakli('konya $uzak', (c) {
      c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - uzak));
      for (final (xx, r) in const [
        (-96.0, 28.0),
        (-48.0, 19.0),
        (92.0, 32.0),
        (140.0, 18.0),
        (-146.0, 17.0),
      ]) {
        c.drawRect(
          Rect.fromLTRB(xx - r - 4, -r * 1.0, xx + r + 4, 20),
          _zTas(-r, 10, koyu: 0.4),
        );
        _aKubbeCiz(c, xx, -r * 1.0, r, 1);
        _aAlem(c, Offset(xx, -r * 2.0), 0.6, 1);
        for (final k in const [-0.5, 0.1, 0.6]) {
          _aPencere(c, xx + k * r, -r * 0.7, 4.4, 8, Paint()..color = _zIsik);
        }
      }
      for (final xx in const [-120.0, -70.0, 62.0, 122.0]) {
        _aMinare(c, xx, -92, 2.6, 1, serefe: const [-66], dip: 20);
      }
      for (var i = 0; i < 20; i++) {
        final xx = -206 + i * 21.6, hh = 12.0 + (i * 37 % 15);
        c.drawRect(
          Rect.fromLTRB(xx, -hh, xx + 20, 20),
          _zTas(-hh, 10, koyu: 0.6),
        );
        c.drawLine(Offset(xx - 1, -hh), Offset(xx + 21, -hh), _aOyma(0.4, 1));
        if (i % 3 != 1) {
          c.drawRect(
            Rect.fromLTWH(xx + 7, -hh + 4, 4, 5),
            Paint()..color = _zIsik,
          );
        }
      }
      c.restore();
    }),
  );
  c.restore();
}

double _qOva(double x) => 348 + 4 * math.sin(x / 97) + 2 * math.sin(x / 37);

/// Semâzen: beyaz tennuresi açılmış, sağ eli göğe, sol eli yere. Karşıdan;
/// [q] dönüşü. Ayağı orijinde, boyu ~150.
void _qSemazen(Canvas c, Offset o, double s, double q) {
  const ak = Color(0xFFF2DDB4),
      hirka = Color(0xFF3A2418),
      sikke = Color(0xFFB88848);
  const ten = Color(0xFFE8B888);
  final el = _Deri(c, 1, 0.72);
  final cz = math.cos(q), sz = math.sin(q);
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  // Ayak, etek: dönüşle dalgalanan geniş çan.
  el._deri(
    el._uzuv(const Offset(0, -14), const Offset(1, -3), 3.4, 2.6),
    hirka,
  );
  const n = 26;
  final alt = <Offset>[];
  for (var i = 0; i <= n; i++) {
    final a = math.pi * i / n;
    final r = 60 + 4.5 * math.sin(a * 5 + q * 2);
    alt.add(
      Offset(
        -math.cos(a) * r,
        -17 + math.sin(a) * 10 + 3.2 * math.sin(a * 6 + q * 3),
      ),
    );
  }
  final etek = Path()..moveTo(-9, -74);
  etek.cubicTo(-14, -58, -34, -32, alt.first.dx, alt.first.dy);
  for (final p in alt) {
    etek.lineTo(p.dx, p.dy);
  }
  etek
    ..cubicTo(34, -32, 14, -58, 9, -74)
    ..close();
  el._deri(etek, ak, kontur: 1.3);
  c.save();
  c.clipPath(etek);
  for (var i = 0; i < 14; i++) {
    final a = (i * 2 * math.pi / 14 + q) % (2 * math.pi);
    if (a > math.pi) continue;
    final x = -math.cos(a) * 58;
    c.drawPath(
      Path()
        ..moveTo(x * 0.13, -72)
        ..quadraticBezierTo(x * 0.46, -44, x, -6),
      _stroke(Paint()..color = const Color(0x8A9A6A3A), 1.6),
    );
    _mCiz(
      c,
      i.isEven ? _Mo.lale : _Mo.yildiz,
      Offset(x * 0.82, -20 + 6 * math.sin(a)),
      3.6 * math.sin(a) + 0.4,
      r: const Color(0xFFA85A2A),
      a: 0.8,
    );
  }
  c.restore();
  // Destegül, kuşak.
  el._deri(
    Path()
      ..moveTo(-9, -73)
      ..cubicTo(-12, -86, -12, -98, -9, -105)
      ..quadraticBezierTo(0, -109, 9, -105)
      ..cubicTo(12, -98, 12, -86, 9, -73)
      ..close(),
    ak,
  );
  el._deri(
    Path()
      ..moveTo(-9.6, -78)
      ..quadraticBezierTo(0, -75, 9.6, -78)
      ..lineTo(9.6, -72)
      ..quadraticBezierTo(0, -69, -9.6, -72)
      ..close(),
    hirka,
  );
  // Kollar: ekranda dönüşle yer değiştirir.
  void kol(double y, bool goge) {
    if (y.abs() < 0.08) y = y < 0 ? -0.08 : 0.08;
    final om = Offset(y * 8, -101);
    final d = om + Offset(y * 19, goge ? -7 : 5);
    final e = d + Offset(y * 15, goge ? -17 : 7);
    el._deri(el._uzuv(om, d, 5, 4.2), ak);
    el._deri(el._uzuv(d, e, 4.6, 4), ak);
    c.drawOval(
      Rect.fromCenter(
        center: e + Offset(y * 4, goge ? -3 : 2),
        width: 6.6,
        height: goge ? 3.4 : 4.4,
      ),
      Paint()..color = ten,
    );
  }

  kol(cz, true);
  kol(-cz, false);
  // Baş: sağa eğik; sikkesi.
  c.save();
  c.translate(0, -106);
  c.rotate(0.16);
  el._deri(
    Path()..addOval(
      Rect.fromCenter(center: const Offset(0, -8), width: 15, height: 18),
    ),
    ten,
  );
  if (sz > -0.3) {
    final k = _stroke(Paint()..color = const Color(0xFF3A2010), 1);
    for (final y in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(y * 1.6 + cz * 2, -9)
          ..quadraticBezierTo(y * 3.6 + cz * 2, -7.6, y * 5.4 + cz * 2, -9),
        k,
      );
    }
    c.drawPath(
      Path()
        ..moveTo(-4 + cz * 2, -3.6)
        ..quadraticBezierTo(cz * 2, 1.6, 4 + cz * 2, -3.6),
      _stroke(Paint()..color = const Color(0xFF5A3420), 2),
    );
  }
  el._deri(
    Path()
      ..moveTo(-8.4, -13)
      ..lineTo(-6.6, -36)
      ..quadraticBezierTo(0, -40, 6.6, -36)
      ..lineTo(8.4, -13)
      ..quadraticBezierTo(0, -9.6, -8.4, -13)
      ..close(),
    sikke,
  );
  c.restore();
  c.restore();
}

/// Semâhane: sütunlar, kemerler, asılı kandiller, döşemede yıldızlar.
void _qSemahane(Canvas c, double time, {bool orta = true}) {
  c.drawPicture(
    _sakli('semahane', (c) {
      final p = Path()..addRect(const Rect.fromLTRB(-60, -60, 840, 356));
      var ac = Path();
      for (final x in const [-20.0, 180.0, 390.0, 600.0, 800.0]) {
        ac = Path.combine(
          PathOperation.union,
          ac,
          Path()
            ..moveTo(x - 84, 360)
            ..lineTo(x - 84, 160)
            ..cubicTo(x - 80, 108, x - 36, 84, x, 58)
            ..cubicTo(x + 36, 84, x + 80, 108, x + 84, 160)
            ..lineTo(x + 84, 360)
            ..close(),
        );
      }
      final d = Path.combine(PathOperation.difference, p, ac);
      c.drawPath(d, _zTas(-40, 350, koyu: 0.35));
      c.drawPath(d, _aOyma(0.45, 1.4));
      _mKusak(c, const Offset(-40, 24), const Offset(820, 24), 22, const [
        _Mo.yildiz,
        _Mo.rumi,
        _Mo.lale,
      ], a: 0.65);
      for (final x in const [80.0, 285.0, 495.0, 700.0]) {
        _mCiz(c, _Mo.yildiz, Offset(x, 86), 15, a: 0.8);
        for (var i = 0; i < 5; i++) {
          _mCiz(
            c,
            i.isEven ? _Mo.lale : _Mo.goz,
            Offset(x, 150.0 + i * 38),
            7.5,
            a: 0.6,
          );
        }
      }
      c.drawRect(
        const Rect.fromLTRB(-60, 350, 840, 470),
        _zTas(350, 410, koyu: 0.5),
      );
      _mKusak(c, const Offset(-40, 374), const Offset(820, 374), 22, const [
        _Mo.yildiz,
        _Mo.lale,
      ], a: 0.4);
    }),
  );
  for (final (x, y) in const [(180.0, 128.0), (390.0, 112.0), (600.0, 128.0)]) {
    if (!orta && x == 390) continue;
    c.drawLine(
      Offset(x, 60),
      Offset(x, y),
      _stroke(Paint()..color = const Color(0xFF1C0D07), 1.8),
    );
    final o = Offset(x, y);
    c.drawCircle(
      o,
      96,
      Paint()
        ..shader = ui.Gradient.radial(o, 96, [
          const Color(0xFFFFEBB8)
              .withValues(alpha: 0.75 + 0.05 * math.sin(time * 5 + x)),
          const Color(0x00FFEBB8),
        ]),
    );
    _Deri(c, 1)._deri(
      Path()
        ..moveTo(x - 13, y)
        ..quadraticBezierTo(x - 10, y + 15, x, y + 17)
        ..quadraticBezierTo(x + 10, y + 15, x + 13, y)
        ..close(),
      const Color(0xFFE0A040),
    );
    c.drawOval(
      Rect.fromCenter(center: o.translate(0, -3), width: 6, height: 11),
      _hole(1),
    );
  }
}

/// Kırmızı post: Hazret-i Mevlânâ'nın makamı.
void _qPost(Canvas c, Offset o, double s) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  final p = Path()..moveTo(-46, 0);
  for (var i = 0; i <= 14; i++) {
    final x = -50 + i * 100 / 14;
    p.lineTo(x, (i.isEven ? -11 : -7) - 7 * math.sin(math.pi * i / 14));
  }
  for (var i = 14; i >= 0; i--) {
    p.lineTo(-54 + i * 108 / 14, i.isEven ? 7 : 3);
  }
  _Deri(c, 1, 0.3)._deri(p..close(), const Color(0xFFB02A22), kontur: 1.4);
  c.restore();
}

/// Usta: kandilini tutar. Dönen değer kandilin yeri.
Offset _qUsta(
  Canvas c,
  Offset yer,
  double h,
  double time, {
  bool sol = false,
  double kalca = 0,
  double egim = 0.14,
  double bas = 0.3,
  double kol = 0.62,
  double dirsek = 1.3,
  double arka = 0.45,
  double alev = 0.5,
}) {
  final nef = 0.015 * math.sin(time * 1.2);
  final p = _DeriPose(
    kalca: kalca,
    egim: egim + nef,
    bas: bas,
    omuzOn: kol,
    dirsekOn: dirsek,
    omuzArka: arka,
    dirsekArka: 1.1,
    ayakOn: kalca > 10 ? const Offset(16, 0) : const Offset(5, 0),
    ayakArka: kalca > 10 ? const Offset(8, 0) : const Offset(-5, 0),
  );
  final e = _Deri.el(yer, h, _dUsta, p, flip: sol);
  final k = e.translate(0, -h * 0.03);
  if (alev > 0) _qAlevIsik(c, k, h * (0.3 + 0.9 * alev), alev);
  _Deri.ciz(c, yer, h, _dUsta, p, flip: sol);
  _qKandil(c, k, h / 170, time, alev);
  return k;
}

void _qAlevIsik(Canvas c, Offset o, double r, double a) => c.drawCircle(
  o,
  r,
  Paint()
    ..shader = ui.Gradient.radial(
      o,
      r,
      [
        const Color(0xFFFFE0A0).withValues(alpha: math.min(1, 0.35 + 0.6 * a)),
        const Color(0xFFFFC870).withValues(alpha: 0.28 * a),
        const Color(0x00FFC870),
      ],
      const [0, 0.4, 1],
    ),
);

/// Ustanın toprak kandili; [alev] 0 söner.
void _qKandil(Canvas c, Offset k, double s, double time, double alev) {
  _Deri(c, 1, 0.2)._deri(
    Path()
      ..moveTo(k.dx - 13 * s, k.dy)
      ..quadraticBezierTo(k.dx - 10 * s, k.dy + 12 * s, k.dx, k.dy + 13 * s)
      ..quadraticBezierTo(
        k.dx + 10 * s,
        k.dy + 12 * s,
        k.dx + 14 * s,
        k.dy - 1 * s,
      )
      ..quadraticBezierTo(k.dx, k.dy + 4 * s, k.dx - 13 * s, k.dy)
      ..close(),
    const Color(0xFFE0A040),
    kontur: 1,
  );
  _mCiz(c, _Mo.lale, k.translate(0, 7.6 * s), 3.2 * s, a: 0.9);
  if (alev <= 0.02) return;
  final b = (6 + 20 * alev) * s, t = math.sin(time * 7) * 1.6 * s;
  c.drawPath(
    Path()
      ..moveTo(k.dx - 4 * s, k.dy + 1.5 * s)
      ..quadraticBezierTo(k.dx - 6 * s, k.dy - b * 0.5, k.dx + t, k.dy - b)
      ..quadraticBezierTo(
        k.dx + 6 * s,
        k.dy - b * 0.5,
        k.dx + 4 * s,
        k.dy + 1.5 * s,
      )
      ..close(),
    Paint()
      ..color = const Color(0xFFFFF4C0)
          .withValues(alpha: math.min(1, alev * 4)),
  );
}

/// Kandilci Başı: yüzyıllık; asasında mavi fener. Dönen değer fenerin yeri.
Offset _qBasi(
  Canvas c,
  Offset yer,
  double h,
  double time, {
  bool sol = false,
  double guler = 0,
  double kaldir = 0,
}) {
  final p = _DeriPose(
    egim: 0.06 - 0.10 * guler + 0.03 * math.sin(time * 9) * guler,
    bas: 0.02 - 0.16 * guler,
    omuzOn: 0.95 + 0.7 * kaldir,
    dirsekOn: 0.55 - 0.3 * kaldir,
    omuzArka: 0.25 + 0.3 * guler,
    dirsekArka: 0.9,
    etek: 0.02 * math.sin(time * 1.2),
  );
  final y = sol ? -1.0 : 1.0;
  final e = _Deri.el(yer, h, _qBasiLook, p, flip: sol);
  final ust = Offset(e.dx + y * h * 0.03, e.dy - h * 0.52);
  final f = ust + Offset(y * h * 0.10 + 2 * math.sin(time * 1.5), h * 0.13);
  c.drawCircle(
    f,
    h * 0.55,
    Paint()
      ..shader = ui.Gradient.radial(f, h * 0.55, [
        Cartoon.danger.withValues(alpha: 0.55),
        Cartoon.danger.withValues(alpha: 0),
      ]),
  );
  final asa = Path()
    ..moveTo(e.dx - y * h * 0.02, yer.dy)
    ..lineTo(ust.dx - y * h * 0.02, ust.dy + h * 0.06)
    ..quadraticBezierTo(ust.dx, ust.dy - h * 0.06, f.dx, ust.dy + h * 0.02);
  c.drawPath(asa, _stroke(Paint()..color = const Color(0xFF120806), h * 0.030));
  c.drawPath(asa, _stroke(Paint()..color = const Color(0xFF5A4636), h * 0.017));
  _Deri.ciz(c, yer, h, _qBasiLook, p, flip: sol);
  // Fener: sekiz köşeli, kafesli.
  c.drawLine(
    Offset(f.dx, ust.dy + h * 0.02),
    f.translate(0, -h * 0.055),
    _stroke(Paint()..color = const Color(0xFF120806), 1.6),
  );
  final r = Rect.fromCenter(center: f, width: h * 0.085, height: h * 0.11);
  c.drawRRect(
    RRect.fromRectAndRadius(r, Radius.circular(h * 0.012)),
    Paint()..color = Cartoon.danger,
  );
  c.drawRRect(
    RRect.fromRectAndRadius(r, Radius.circular(h * 0.012)),
    _stroke(Paint()..color = const Color(0xFF120806), h * 0.014),
  );
  _mCiz(c, _Mo.yildiz, f, h * 0.034, r: const Color(0xFF120806));
  c.drawPath(
    Path()
      ..moveTo(r.left - h * 0.01, r.top)
      ..lineTo(f.dx, r.top - h * 0.045)
      ..lineTo(r.right + h * 0.01, r.top)
      ..close(),
    Paint()..color = const Color(0xFF120806),
  );
  return f;
}

/// Kubbenin tepesi: karlı, dilimli çini külâh; arkada alem.
void _qTepe(Canvas c, double time, {double gece = 0.9, double sehir = 1}) {
  _zHava(c, gece, time, yildiz: 26);
  if (sehir > 0.01) {
    _katman2(c, sehir, () {
      c.drawPicture(
        _sakli('asagida konya', (c) {
          c.saveLayer(null, Paint()..color = const Color(0x73000000));
          for (var i = 0; i < 24; i++) {
            final x = -40 + i * 37.0, h = 20.0 + (i * 53 % 34);
            c.drawRect(
              Rect.fromLTRB(x, 332 - h, x + 35, 380),
              Paint()..color = const Color(0xFF241109),
            );
            if (i % 4 == 1) _aKubbeCiz(c, x + 17, 332 - h, 16, 1);
            if (i % 7 == 3)
              _aMinare(c, x + 34, 236, 2.8, 1, serefe: const [262], dip: 380);
            if (i % 3 == 0)
              c.drawRect(
                Rect.fromLTWH(x + 13, 340 - h, 5, 7),
                Paint()..color = _zIsik,
              );
          }
          c.restore();
        }),
      );
    });
  }
  c.drawPicture(
    _sakli('kubbe tepesi', (c) {
      final p = Path()
        ..moveTo(-60, 470)
        ..lineTo(-60, 372)
        ..quadraticBezierTo(180, 344, 390, 342)
        ..quadraticBezierTo(600, 344, 840, 372)
        ..lineTo(840, 470)
        ..close();
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 342),
            const Offset(0, 410),
            const [Color(0xFF2A5E56), Color(0xFF0E211E)],
          ),
      );
      c.save();
      c.clipPath(p);
      for (var i = -12; i <= 12; i++) {
        c.drawLine(
          Offset(390 + i * 26.0, 330),
          Offset(390 + i * 62.0, 470),
          _aOyma(0.28, 1.4),
        );
      }
      c.restore();
      // Kar örtüsü ile motifli saçak.
      final k = Path()..moveTo(-60, 372);
      double y(double x) =>
          342 + 30 * math.pow((x - 390).abs() / 450, 1.8).toDouble();
      for (var x = -60.0; x <= 840; x += 10) {
        k.lineTo(x, y(x) - 3);
      }
      for (var x = 840.0; x >= -60; x -= 13) {
        k.lineTo(x, y(x) + 8 + 2.4 * math.sin(x / 29) + 1.2 * math.sin(x / 11));
      }
      c.drawPath(k..close(), Paint()..color = const Color(0xFFE0AC6C));
      _mZemin(c, y, const [_Mo.yildiz, _Mo.lale], dy: 34, h: 15, a: 0.55);
    }),
  );
}

double _qTepeY(double x) =>
    342 + 30 * math.pow((x - 390).abs() / 450, 1.8).toDouble() + 3;

// ================================================================== semâ

/// Tulpar ile sırtındaki Sâye.
void _qBinici(
  Canvas c,
  Offset o,
  double h,
  double time,
  double kos,
  double kanat,
) {
  c.drawCircle(
    o.translate(0, -h * 0.6),
    h * 1.3,
    Paint()
      ..shader = ui.Gradient.radial(o.translate(0, -h * 0.6), h * 1.3, const [
        Color(0x80FFEFC4),
        Color(0x00FFEFC4),
      ]),
  );
  _kAt(
    c,
    o,
    h,
    time,
    kos: kos,
    kanat: kanat,
    cirpis: time * (2 + 5 * kos),
    cul: _vTulparCul,
  );
  PerdeSaye.riding = true;
  _agSaye(
    c,
    o + Offset(0.03 * h, -h * 0.60 - 2 * math.sin(time * 9.7) * kos),
    h * 0.0082,
    time,
    1,
    kneel: 1,
  );
  PerdeSaye.riding = false;
}

/// "Tulpar Sâye'yi sırtına alıp bulutların arasından indi."
void _qInis(Canvas c, double time, double u) {
  final k = _gEase(_span(u, 0.02, 0.62));
  _zHava(c, 0.9, time, yildiz: 30);
  _zAy(c, const Offset(612, 82), 32);
  c.save();
  c.translate(0, 120 * (1 - k));
  _zDag(c, const Offset(120, 214), 460, 350, 0.55, tohum: 91);
  _zDag(c, const Offset(560, 236), 520, 350, 0.62, tohum: 92);
  _dKarYer(c, _qOva, koyu: 0.2);
  c.restore();
  final kon = _span(u, 0.62, 0.72);
  final x = -40 + 400 * k + 240 * _span(u, 0.62, 1.0);
  final y = 170 + 186 * k;
  // Bulutlar yukarı kayar; at aralarından iner.
  void bulut(double y, double w, double d, int t) {
    if (k >= 1) return;
    c.save();
    c.translate(0, -420 * k);
    _kBulutlar(c, y, w, d, time * 14, tohum: t, ara: 0.6);
    c.restore();
  }

  bulut(230, 280, 0.35, 92);
  bulut(360, 320, 0.7, 93);
  _qBinici(
    c,
    Offset(x, math.min(y, _qOva(x) + 6)),
    134,
    time,
    1,
    1 - 0.6 * kon,
  );
  _dKar(c, time, 0.1, 0.7, n: 36);
}

/// "Batıda bir şehrin kubbeleri parlıyordu: Konya."
void _qKonyaGorunur(Canvas c, double time, double u) {
  final yak = _gEase(_span(u, 1.0, 1.9));
  _zHava(c, 0.9, time, yildiz: 26);
  _zAy(c, const Offset(150, 76), 26);
  _qKonya(
    c,
    560 - 30 * yak,
    346,
    0.88 + 0.16 * yak,
    isik: 0.7 + 0.3 * _span(u, 1.1, 1.4),
  );
  _dKarYer(c, _qOva, koyu: 0.2);
  _qBinici(c, Offset(200, _qOva(200) + 6), 134, time * 0.4, 0, 0.5);
  // Kalbi küt küt atar.
  final at = math.pow(math.sin(time * 4.6).abs(), 6).toDouble();
  final kp = _span(u, 1.5, 1.6);
  for (var i = 0; i < 2; i++) {
    c.drawCircle(
      const Offset(208, 232),
      16 + 26 * at + i * 13,
      _stroke(_hole(0.6 * kp * (1 - at * 0.6) / (i + 1)), 2),
    );
  }
  _dKar(c, time, 0.1, 0.7, n: 36);
}

/// "Semâhanesinde semâzenler beyaz eteklerini açmış, dönüyordu."
void _qSema(Canvas c, double time, double u) {
  final yak = _span(u, 2.0, 3.0);
  _gKamera(c, 1 + 0.10 * yak, const Offset(390, 260), () {
    _qSemahane(c, time);
    final hiz = 1.5 + 0.8 * _gEase(_span(u, 2.0, 2.4));
    for (final (i, (x, y, s)) in const [
      (96.0, 350.0, 0.98),
      (686.0, 350.0, 0.98),
      (242.0, 358.0, 1.18),
      (540.0, 358.0, 1.18),
      (390.0, 372.0, 1.46),
    ].indexed) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 118 * s, height: 13 * s),
        Paint()..color = const Color(0x660E0503),
      );
      _qSemazen(c, Offset(x, y), s, time * hiz + i * 1.1);
    }
  });
}

/// "'Ağlamayın,' demişti. 'Bu benim düğün gecemdir.'"
void _qDugunGecesi(Canvas c, double time, double u) {
  _qSemahane(c, time, orta: false);
  final g = _gEase(_span(u, 3.10, 3.42));
  const m = Offset(390, 220);
  c.drawCircle(
    m,
    270,
    Paint()
      ..shader = ui.Gradient.radial(m, 270, [
        const Color(0xFFFFF0C8).withValues(alpha: 0.85 * g),
        const Color(0x00FFE8B0),
      ]),
  );
  // Yalnız gölgesi: sikkesi, hırkası; yüzü çizilmez.
  _zGolge(c, 0.62 * g, () {
    final n = 1.2 * math.sin(time * 0.8);
    // Postunda oturur: hırkası omzunda, başında destarlı sikke.
    c.drawPath(
      Path()
        ..moveTo(296, 352)
        ..cubicTo(284, 330, 316, 312, 334, 306)
        ..cubicTo(330, 270, 330, 238, 356, 224 - n)
        ..quadraticBezierTo(374, 214, 381, 206)
        ..lineTo(399, 206)
        ..quadraticBezierTo(406, 214, 424, 224 - n)
        ..cubicTo(450, 238, 450, 270, 446, 306)
        ..cubicTo(464, 312, 496, 330, 484, 352)
        ..close(),
      Paint(),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(390, 186 - n), width: 34, height: 46),
      Paint(),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(390, 164 - n), width: 56, height: 24),
      Paint(),
    );
    c.drawPath(
      Path()
        ..moveTo(371, 160 - n)
        ..lineTo(375, 108 - n)
        ..quadraticBezierTo(390, 98 - n, 405, 108 - n)
        ..lineTo(409, 160 - n)
        ..close(),
      Paint(),
    );
  });
  _qPost(c, const Offset(390, 352), 1.5);
  // Dönenler sevinçle sürer.
  for (final (x, i) in const [(110.0, 0), (670.0, 1)]) {
    _qSemazen(c, Offset(x, 360), 1.2, time * 2.1 + i * 1.7);
  }
  // Gül yaprakları: düğün.
  for (var i = 0; i < 30; i++) {
    final k = (time * 0.10 + i * 0.618) % 1;
    final o = Offset(
      (i * 97 % 780) + 26 * math.sin(time * 0.9 + i),
      -20 + 400 * k,
    );
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(time * 1.2 + i);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 9, height: 5),
      Paint()
        ..color = const Color(0xFFB02A22)
            .withValues(alpha: 0.85 * g * math.sin(math.pi * k)),
    );
    c.restore();
  }
}

/// "Kandili tam bu gece yakacaklardı… Ama ustanın kendisi sönecekti."
void _qSonecekti(Canvas c, double time, double u) {
  final son = _gEase(_span(u, 4.20, 4.72));
  _qTepe(c, time);
  final alev = 0.75 * (1 - son) * (0.85 + 0.15 * math.sin(time * 13)) + 0.06;
  // Tükenen usta: kandili eksildikçe kendisi de silinir.
  _katman2(c, 1 - 0.55 * son, () {
    _qUsta(
      c,
      Offset(390, _qTepeY(390)),
      178,
      time,
      alev: alev,
      egim: 0.12 + 0.16 * son,
      bas: 0.12 + 0.3 * son,
    );
  });
  for (final (x, s, sol) in const [
    (118.0, 1.9, false),
    (226.0, 2.05, false),
    (566.0, 2.05, true),
    (678.0, 1.9, true),
  ]) {
    _tKandilci(
      c,
      Offset(x, _qTepeY(x) + 4),
      s,
      time,
      x * 0.013,
      sol: sol,
      isik: 0.8 + 0.4 * son,
    );
    // Işığını emerler: kandilden fenerlere akan teller.
    for (var i = 0; i < 5; i++) {
      final k = (time * 0.5 + i / 5 + x * 0.01) % 1;
      final a = const Offset(426, 236),
          b = Offset(x + (sol ? -34 : 34) * s * 0.8, 236);
      final o = Offset.lerp(a, b, k)! + Offset(0, -26 * math.sin(math.pi * k));
      c.drawCircle(
        o,
        2.4,
        _hole(0.85 * math.sin(math.pi * k) * (1 - 0.6 * son)),
      );
    }
  }
  _dKar(c, time, 0.15, 0.8, n: 40);
}

double _qTepecik(double x) =>
    348 -
    118 * math.exp(-math.pow((x - 250) / 120, 2).toDouble()) +
    3 * math.sin(x / 41);

/// "Gök yeleli kurt… bir kez uludu: 'Acele et!'"
void _qAceleEt(Canvas c, double time, double u) {
  final ulu = _gEase(_span(u, 5.10, 5.18)) * (1 - _gEase(_span(u, 5.46, 5.56)));
  _zHava(c, 0.9, time, yildiz: 30);
  _zAy(c, const Offset(270, 112), 66);
  _qKonya(c, 640, 348, 0.62, isik: 1);
  _dKarYer(c, _qTepecik, koyu: 0.25);
  _yKurt(
    c,
    Offset(256, _qTepecik(256) + 8),
    124,
    time,
    guc: 0,
    ulu: ulu,
    bak: _gEase(_span(u, 5.62, 5.72)) * (1 - _gEase(_span(u, 5.86, 5.94))),
  );
  for (var i = 0; i < 4; i++) {
    final k = (time * 0.6 + i / 4) % 1;
    c.drawArc(
      Rect.fromCircle(center: const Offset(318, 122), radius: 26 + 170 * k),
      -1.25,
      1.1,
      false,
      _stroke(_hole(0.7 * ulu * (1 - k)), 2.2),
    );
  }
  final sx =
      _agLerp(-20, 90, _span(u, 5.0, 5.3)) +
      420 * _gEase(_span(u, 5.62, 6.0)) * 0;
  _agSaye(
    c,
    Offset(sx, _qTepecik(sx) + 6),
    1.7,
    time,
    1,
    raise: 0.4 * _span(u, 5.5, 5.6),
  );
  _dKar(c, time, 0.2, 0.8, n: 44);
}

/// SON PERDE · DÜĞÜN
void _qDugun(Canvas c, double time, double u) {
  final k = _span(u, 6, 7);
  _gKamera(c, 1.02 + 0.06 * k, const Offset(390, 200), () {
    _zHava(c, 0.85, time, yildiz: 30);
    _qKubbe(c, 390, 344, 250, isik: 0.8 + 0.08 * math.sin(time * 1.4));
    _dKarYer(c, _qOva, koyu: 0.25);
    for (var i = 0; i < 6; i++) {
      final x = 74.0 + i * 52 + (i > 2 ? 370 : 0);
      _qSemazen(c, Offset(x, _qOva(x) + 6), 0.66, time * 2 + i);
    }
  });
  _dKar(c, time, 0.1, 0.8, n: 40);
}

// ================================================================= kubbe

/// "Yüzyıllardır biriktirilen ışık kubbeye sığmıyor, dışarı taşıyordu."
void _qTasanIsik(Canvas c, double time, double u) {
  _zHava(c, 0.95, time, yildiz: 26);
  final g = 0.75 + 0.25 * math.sin(time * 1.6);
  _gKamera(c, 1 + 0.05 * _span(u, 0, 1), const Offset(540, 200), () {
    _qKubbe(c, 560, 352, 292, isik: g);
    // Dilimlerin arasından sızan ışık.
    for (var i = 0; i < 26; i++) {
      final k = (time * 0.22 + i / 26) % 1;
      final q = -math.pi / 2 + (i * 0.618 % 1 - 0.5) * 2.4;
      final o =
          const Offset(560, 160) +
          Offset(math.cos(q), math.sin(q)) * (40 + 200 * k);
      c.drawCircle(
        o,
        11 * (1 - k) + 3,
        Paint()
          ..shader = ui.Gradient.radial(o, 11 * (1 - k) + 3, [
            const Color(0xFFFFF0C0)
                .withValues(alpha: 0.85 * math.sin(math.pi * k)),
            const Color(0x00FFF0C0),
          ]),
      );
    }
    // Semâhanenin damı.
    c.drawPicture(
      _sakli('semahane dami', (c) {
        c.drawRect(
          const Rect.fromLTRB(-60, 300, 380, 470),
          _zTas(300, 400, koyu: 0.4),
        );
        c.drawRect(const Rect.fromLTRB(-70, 290, 390, 304), _zTas(286, 306));
        c.drawRect(const Rect.fromLTRB(-70, 290, 390, 304), _aOyma(0.5, 1.2));
        _aKubbeCiz(c, 74, 292, 44, 1);
        _aAlem(c, const Offset(74, 247), 0.9, 1);
        _mKusak(c, const Offset(-50, 322), const Offset(376, 322), 20, const [
          _Mo.yildiz,
          _Mo.lale,
        ], a: 0.6);
        for (var i = 0; i < 6; i++) {
          _aPencere(c, 6.0 + i * 64, 344, 20, 40, Paint()..color = _zIsik);
        }
        final k = Path()..moveTo(-70, 291);
        for (var x = -70.0; x <= 390; x += 11) {
          k.lineTo(x, 286 + 3 * math.sin(x / 19));
        }
        k
          ..lineTo(390, 292)
          ..close();
        c.drawPath(k, Paint()..color = const Color(0xFFE0AC6C));
      }),
    );
  });
  final sx = _agLerp(150, 300, _span(u, 0.05, 0.4));
  _agSaye(c, Offset(sx, 288), 1.7, time, 1);
  _dKar(c, time, 0.12, 0.8, n: 40);
}

/// "Yanında Kandilcilerin en yaşlısı duruyordu: Kandilci Başı."
void _qTepedekiler(Canvas c, double time, double u) {
  _qTepe(c, time);
  final ba = _gEase(_span(u, 1.42, 1.62));
  for (final (x, s, sol) in const [
    (70.0, 1.6, false),
    (160.0, 1.75, false),
    (712.0, 1.6, true),
  ]) {
    _tKandilci(
      c,
      Offset(x, _qTepeY(x) + 4),
      s,
      time,
      x * 0.017,
      sol: sol,
      isik: 0.7,
    );
  }
  _qUsta(
    c,
    Offset(330, _qTepeY(330)),
    168,
    time,
    alev: 0.42 + 0.06 * math.sin(time * 11),
    egim: 0.2,
    bas: 0.36,
  );
  _katman2(
    c,
    0.12 + 0.88 * ba,
    () => _qBasi(
      c,
      Offset(560 + 40 * (1 - ba), _qTepeY(560)),
      246,
      time,
      sol: true,
    ),
  );
  _dKar(c, time, 0.15, 0.85, n: 44);
}

/// Sâye'nin beze düşen gölgesi: iki örgülü, etekli.
void _qSayeGolge(Canvas c, Offset o, double s) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  final p = Paint();
  c.drawOval(const Rect.fromLTRB(-9, -62, 11, -42), p);
  c.drawPath(
    Path()
      ..moveTo(-7, -52)
      ..quadraticBezierTo(-18, -50, -20, -43)
      ..quadraticBezierTo(-13, -45, -6, -46)
      ..close(),
    p,
  );
  c.drawPath(
    Path()
      ..moveTo(-4, -43)
      ..lineTo(5, -43)
      ..lineTo(12, -17)
      ..lineTo(5, -16)
      ..lineTo(5, 0)
      ..lineTo(-3, 0)
      ..lineTo(-4, -16)
      ..lineTo(-11, -17)
      ..close(),
    p,
  );
  c.restore();
}

/// "Işığımı kimseyle bölüşmemek için kandilimi kapattım. Gölgemi o gün
/// yitirdim."
void _qKandilciBasi(Canvas c, double time, double u) {
  final masal =
      _gEase(_span(u, 2.26, 2.36)) * (1 - _gEase(_span(u, 2.80, 2.90)));
  final kapat = _gEase(_span(u, 2.48, 2.62));
  _qTepe(c, time, sehir: 1 - masal);
  if (masal > 0) {
    // Bir zamanlar o da hayalîydi: perdesi, tasviri, kandili.
    const m = Offset(330, 190);
    c.drawCircle(
      m,
      290,
      Paint()
        ..shader = ui.Gradient.radial(m, 290, [
          const Color(0xFFFFE8B0)
              .withValues(alpha: 0.80 * masal * (1 - 0.75 * kapat)),
          const Color(0x00FFE8B0),
        ]),
    );
    final p = _DeriPose(
      egim: 0.12,
      bas: 0.1,
      omuzOn: 1.05,
      dirsekOn: 0.5 + 0.5 * kapat,
      omuzArka: 0.7 + 0.5 * kapat,
      dirsekArka: 0.6 + 0.4 * kapat,
    );
    _zGolge(c, 0.85 * masal * (1 - 0.8 * _span(u, 2.62, 2.76)), () {
      _Deri.ciz(c, const Offset(236, 346), 200, _dUsta, p);
      // Elindeki tasvir çubuğuyla küçük bir kukla.
      final e = _Deri.elArka(const Offset(236, 346), 200, _dUsta, p);
      c.drawLine(e, const Offset(352, 196), _stroke(Paint(), 3));
      _Deri.ciz(
        c,
        const Offset(372, 262),
        88 * (1 - 0.6 * kapat) + 2,
        _dUsta,
        _DeriPose(omuzOn: 1.2 + 0.5 * math.sin(time * 4)),
        flip: true,
      );
    });
    final k = _Deri.el(const Offset(236, 346), 200, _dUsta, p);
    _qAlevIsik(c, k, 74 * (1 - kapat) + 6, masal * (1 - kapat));
    c.drawCircle(
      k.translate(0, -7),
      7 * (1 - kapat),
      _hole(masal * (1 - kapat)),
    );
  }
  final gul = _gEase(_span(u, 2.10, 2.18)) * (1 - _span(u, 2.28, 2.34));
  _qBasi(
    c,
    Offset(590, _qTepeY(590)),
    262,
    time,
    sol: true,
    guler: gul,
    kaldir: 0.4 * _gEase(_span(u, 2.86, 2.93)),
  );
  // Sâye'nin gölgesi karda uzanır; onunki yoktur.
  const sx = 128.0;
  _zGolge(c, 0.42, () => _qSayeGolge(c, Offset(sx - 34, _qTepeY(sx) + 4), 1.9));
  _agSaye(c, Offset(sx, _qTepeY(sx) + 4), 1.75, time, 1);
  _dKar(c, time, 0.15, 0.85, n: 44);
}

/// "Kavanozundaki ateşböcekleri de titredi; sanki onlar da biliyordu."
void _qTitreyen(Canvas c, double time, double u) {
  _qTepe(c, time, gece: 1);
  _zAy(c, const Offset(388, 58), 26);
  final t = 0.5 + 0.5 * math.sin(time * 17) * math.sin(time * 5.3);
  final alev = 0.16 + 0.22 * t;
  _qUsta(
    c,
    Offset(560, _qTepeY(560)),
    206,
    time,
    sol: true,
    alev: alev,
    egim: 0.24,
    bas: 0.42,
  );
  const sx = 214.0;
  _agSaye(
    c,
    Offset(sx, _qTepeY(sx) + 4),
    2.0,
    time,
    1,
    jar: 0.4 + 0.6 * t,
    raise: 0.45,
  );
  // Ateşböcekleri kavanozdan taşıp ustaya doğru titrer.
  for (var i = 0; i < 12; i++) {
    final k = (time * 0.16 + i / 12) % 1;
    final o = Offset(
      262 + 220 * k + 5 * math.sin(time * 8 + i * 2),
      276 - 44 * math.sin(math.pi * k) + 5 * math.cos(time * 7 + i),
    );
    c.drawCircle(
      o,
      10,
      Paint()
        ..shader = ui.Gradient.radial(o, 10, [
          const Color(0xFFFFE890)
              .withValues(alpha: 0.8 * (0.4 + 0.6 * t) * math.sin(math.pi * k)),
          const Color(0x00FFE890),
        ]),
    );
    c.drawCircle(o, 1.8, _hole(math.sin(math.pi * k)));
  }
  _dKar(c, time, 0.2, 0.9, n: 50);
}

// =================================================================== son

/// "Sâye son basamağı da çıktı ve olduğu yerde kaldı."
void _qSonBasamak(Canvas c, double time, double u) {
  _qTepe(c, time, gece: 1);
  final cik = _span(u, 0.05, 0.62);
  final yer = Offset(560, _qTepeY(560));
  _qUsta(
    c,
    yer,
    118,
    time,
    sol: true,
    kalca: 24,
    alev: 0.34 + 0.08 * math.sin(time * 9),
    egim: 0.24,
    bas: 0.42,
  );
  final sx = _agLerp(-24, 176, cik);
  final sy =
      _qTepeY(math.max(sx, 40)) +
      4 +
      22 * (1 - _span(u, 0.05, 0.34)) -
      5 * math.sin(cik * math.pi * 5).abs() * (cik < 1 ? 1 : 0);
  _agSaye(c, Offset(sx, sy), 1.7, time, 1);
  _dKar(c, time, 0.1, 0.95, n: 60);
}

/// 1–5: halka, "Geldin", Sâye koşar, kırık güneş, "kavuşur".
void _qHalka(Canvas c, double time, double u) {
  final gel = _gEase(_span(u, 2.02, 2.16));
  final kos = _gEase(_span(u, 3.04, 3.40));
  final gunes =
      _gEase(_span(u, 4.04, 4.24)) * (1 - _gEase(_span(u, 4.92, 5.04)));
  final gul = _gEase(_span(u, 5.04, 5.20));
  final yak =
      _gEase(_span(u, 2.0, 2.3)) * 0.14 + 0.16 * _gEase(_span(u, 4.96, 5.3));
  _gKamera(c, 1 + yak, const Offset(420, 262), () {
    _qTepe(c, time, gece: 1 - 0.25 * gul);
    if (gunes > 0) {
      // Masal beze düşer: güneşi kendilerine isteyenler, kırılan güneş.
      const m = Offset(286, 116);
      c.drawCircle(
        m,
        240,
        Paint()
          ..shader = ui.Gradient.radial(m, 240, [
            const Color(0xFFFFE8B0).withValues(alpha: 0.75 * gunes),
            const Color(0x00FFE8B0),
          ]),
      );
      final kir = _gEase(_span(u, 4.36, 4.56));
      for (var i = 0; i < 6; i++) {
        final q = i * math.pi / 3 + 0.3;
        final d = Offset(math.cos(q), math.sin(q)) * (4 + 30 * kir);
        c.drawPath(
          Path()
            ..moveTo((m + d).dx, (m + d).dy)
            ..arcTo(
              Rect.fromCircle(center: m + d, radius: 44),
              q - math.pi / 6,
              math.pi / 3,
              false,
            )
            ..close(),
          Paint()..color = const Color(0xFFFFE8A0).withValues(alpha: gunes),
        );
        _mCiz(
          c,
          _Mo.yildiz,
          m + d + Offset(math.cos(q), math.sin(q)) * 28,
          6,
          r: const Color(0xFFB06A24),
          a: gunes,
          rot: q,
        );
      }
      // Çevresini saran Kandilcilerin gölgeleri.
      _zGolge(c, 0.75 * gunes, () {
        for (final (dx, dy, sol) in const [
          (-150.0, 78.0, false),
          (-96.0, 98.0, false),
          (98.0, 98.0, true),
          (150.0, 78.0, true),
        ]) {
          _tKandilci(
            c,
            m + Offset(dx + (sol ? -14 : 14) * (1 - kir), dy),
            1.35,
            time,
            dx * 0.02,
            sol: sol,
            isik: 0,
          );
        }
      });
    }
    for (final (x, s, sol) in const [
      (60.0, 1.75, false),
      (166.0, 1.95, false),
      (618.0, 1.95, true),
      (722.0, 1.75, true),
    ]) {
      _tKandilci(
        c,
        Offset(x, _qTepeY(x) + 4),
        s,
        time,
        x * 0.013,
        sol: sol,
        isik: 0.95 - 0.4 * gul,
      );
    }
    final uy = Offset(440, _qTepeY(440));
    _qUsta(
      c,
      uy,
      182,
      time,
      sol: true,
      kalca: 24,
      alev: 0.4 + 0.2 * gul + 0.05 * math.sin(time * 9),
      egim: 0.22 - 0.10 * gel,
      bas: 0.42 - 0.44 * gel + 0.16 * kos,
      arka: 0.45 + 0.5 * kos,
    );
    final sx = u < 1.98
        ? -60.0
        : _agLerp(-90, 96, _span(u, 2.0, 2.24)) + 226 * kos;
    if (sx > -85) {
      _agSaye(
        c,
        Offset(sx, _qTepeY(sx) + 4),
        1.72,
        time,
        1,
        kneel:
            _gEase(_span(u, 3.40, 3.54)) * (1 - _gEase(_span(u, 5.30, 5.46))),
      );
    }
  });
  _dKar(c, time, 0.1, 0.9, n: 56);
}

/// 6–9: kandil avuçlara geçer, alın alına, söner.
void _qAvuc(Canvas c, double time, double u) {
  final ver = _gEase(_span(u, 6.12, 6.36));
  final egil = _gEase(_span(u, 7.04, 7.36));
  final son = _gEase(_span(u, 7.96, 8.10));
  final git = _gEase(_span(u, 8.30, 9.30));
  _gKamera(c, 1.24 + 0.16 * egil, const Offset(380, 268), () {
    _qTepe(c, time, gece: 1, sehir: 0);
    // Semâhaneden yükselen ney: incecik ezgi.
    for (var i = 0; i < 4; i++) {
      final k = (time * 0.16 + i / 4) % 1;
      final p = Path()..moveTo(90 + 300 * k, 330 - 190 * k);
      for (var j = 1; j < 14; j++) {
        p.lineTo(
          90 + 300 * k + j * 8,
          330 - 190 * k - j * 3 + 7 * math.sin(j * 0.9 + time * 2),
        );
      }
      c.drawPath(
        p,
        _stroke(
          _hole(0.35 * math.sin(math.pi * k) * _span(u, 6.0, 6.1) * (1 - son)),
          1.4,
        ),
      );
    }
    final alev = (0.62 + 0.06 * math.sin(time * 8)) * (1 - son);
    const sx = 330.0;
    final sy = _qTepeY(sx) + 4;
    final eller = Offset(sx + 39, sy - 58);
    final uy = Offset(462 - 24 * egil, _qTepeY(450));
    if (git < 1) {
      _katman2(c, 1 - git, () {
        final p = _DeriPose(
          kalca: 24 - 3 * egil,
          egim: 0.20 + 0.20 * ver + 0.20 * egil,
          bas: 0.12 + 0.14 * egil,
          omuzOn: 0.75 + 0.35 * ver,
          dirsekOn: 1.1 - 0.75 * ver,
          omuzArka: 0.75 + 0.3 * ver,
          dirsekArka: 0.9 - 0.5 * ver,
          ayakOn: const Offset(16, 0),
          ayakArka: const Offset(8, 0),
        );
        final e = _Deri.el(uy, 182, _dUsta, p, flip: true).translate(0, -5);
        final k = Offset.lerp(e, eller, ver)!;
        _qAlevIsik(c, k, 40 + 170 * alev, alev);
        _Deri.ciz(c, uy, 182, _dUsta, p, flip: true);
        // Usta ışığa karışır: kaftanından kopan taneler.
        if (son > 0) {
          for (var i = 0; i < 26; i++) {
            final q = (time * 0.3 + i / 26) % 1;
            c.drawCircle(
              uy +
                  Offset(
                    -30 + (i * 37 % 66) + 18 * math.sin(q * 6 + i),
                    -20 - (i * 23 % 110) - 120 * q,
                  ),
              2.2 * (1 - q) + 0.5,
              _hole(0.9 * son * (1 - q)),
            );
          }
        }
      });
    }
    _agSaye(c, Offset(sx, sy), 1.8, time, 1, jar: 1 - ver, raise: 0.55 * ver);
    if (git > 0 || ver > 0) {
      final e0 = _Deri.el(
        uy,
        182,
        _dUsta,
        _DeriPose(kalca: 24, egim: 0.2, omuzOn: 0.75, dirsekOn: 1.1),
        flip: true,
      ).translate(0, -5);
      _qKandil(c, Offset.lerp(e0, eller, ver)!, 0.92, time, alev);
      // Söndüğünde ince bir duman.
      if (son > 0 && u < 9.2)
        _gDuman(
          c,
          eller.translate(0, -8),
          time,
          0.7 * son * (1 - _span(u, 8.6, 9.2)),
          s: 0.4,
        );
    } else {
      final e0 = _Deri.el(
        uy,
        182,
        _dUsta,
        const _DeriPose(kalca: 24, egim: 0.2, omuzOn: 0.75, dirsekOn: 1.1),
        flip: true,
      ).translate(0, -5);
      _qKandil(c, e0, 0.92, time, alev);
    }
  });
  _dKar(c, time, 0.05, 0.8, n: 40);
}

/// "Sâye'nin avuçlarında, kendi içinden bir ışık doğdu."
void _qIctenIsik(Canvas c, double time, double u) {
  final dog = _gEase(_span(u, 10.06, 10.62));
  _gKamera(c, 1.40 - 0.18 * dog, const Offset(380, 268), () {
    _qTepe(c, time, gece: 1 - 0.7 * dog, sehir: 0);
    const sx = 372.0;
    final sy = _qTepeY(sx) + 4;
    final o = Offset(sx + 4, sy - 58);
    c.drawCircle(
      o,
      30 + 340 * dog,
      Paint()
        ..shader = ui.Gradient.radial(
          o,
          30 + 340 * dog,
          [
            const Color(0xFFFFF4D0).withValues(alpha: 0.95 * dog),
            const Color(0xFFFFE0A0).withValues(alpha: 0.45 * dog),
            const Color(0x00FFE0A0),
          ],
          const [0, 0.35, 1],
        ),
    );
    for (var i = 0; i < 28; i++) {
      final q = i * math.pi / 14 + time * 0.06;
      final b = 90 + 130 * dog + (i.isEven ? 36 : 0);
      final d = Offset(math.cos(q), math.sin(q)), n = Offset(-d.dy, d.dx) * 4;
      c.drawPath(
        Path()
          ..moveTo((o + d * 66 + n).dx, (o + d * 66 + n).dy)
          ..lineTo((o + d * b).dx, (o + d * b).dy)
          ..lineTo((o + d * 66 - n).dx, (o + d * 66 - n).dy)
          ..close(),
        Paint()..color = const Color(0xFFFFF0C0).withValues(alpha: 0.42 * dog),
      );
    }
    _agSaye(c, Offset(sx, sy), 1.9, time, 1, jar: 0, raise: 0.55);
    // Göğsündeki ışık: bir motif gibi parlar.
    final g = Offset(sx + 2, sy - 62);
    c.drawCircle(
      g,
      24,
      Paint()
        ..shader = ui.Gradient.radial(g, 24, [
          const Color(0xFFFFF4C8).withValues(alpha: dog),
          const Color(0x00FFE8A0),
        ]),
    );
    _mCiz(c, _Mo.lale, g, 6.4, r: const Color(0xFFFFF8E0), a: dog);
    _qKandil(
      c,
      Offset(sx + 50, sy - 60),
      0.92,
      time,
      dog * (0.85 + 0.06 * math.sin(time * 8)),
    );
    _qAlevIsik(c, Offset(sx + 41, sy - 70), 70 * dog + 1, dog);
  });
  _dKar(c, time, 0.05, 0.8, n: 40);
}

/// "Bütün ışık göğe yükseldi… Gölgeleri geri gelmişti."
void _qGogeYukselir(Canvas c, double time, double u) {
  final yuk = _gEase(_span(u, 11.0, 11.34));
  final golge = _gEase(_span(u, 11.44, 11.70));
  _zHava(c, 0.9 * (1 - 0.7 * yuk), time, yildiz: 20);
  const m = Offset(390, 66);
  // Işık sütunu: göğe doğru genişleyip bezde erir.
  for (final w in const [58.0, 34.0, 16.0]) {
    c.drawPath(
      Path()
        ..moveTo(390 - w * 0.4, 360)
        ..lineTo(390 - w * 1.3, 360 - 420 * yuk)
        ..lineTo(390 + w * 1.3, 360 - 420 * yuk)
        ..lineTo(390 + w * 0.4, 360)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 0),
          const Offset(0, 360),
          const [Color(0x0DFFF4D0), Color(0x66FFF0C8)],
        ),
    );
  }
  // Kırık güneş: parçalarından yalnız biri yerine oturur.
  _kGunes(c, m, 40, time, 0.35 + 0.65 * yuk);
  for (var i = 0; i < 34; i++) {
    final k = (time * 0.45 + i / 34) % 1;
    final o = Offset(
      390 + 26 * math.sin(k * 12 + i) * (1 - k * 0.6),
      350 - 280 * k,
    );
    c.drawCircle(o, 3 * (1 - k) + 1, _hole(0.95 * math.sin(math.pi * k) * yuk));
  }
  _qKubbe(c, 390, 356, 176, isik: 0.8);
  _dKarYer(c, _qOva, koyu: 0.15);
  // Kandilciler: fenerleri söner, ayaklarının dibinde gölgeleri uzar.
  for (final (x, s, sol) in const [
    (92.0, 1.75, false),
    (196.0, 1.9, false),
    (590.0, 1.9, true),
    (694.0, 1.75, true),
  ]) {
    final y = _qOva(x) + 8;
    final dis = sol ? 1.0 : -1.0;
    // Gölgesi geri gelir: ardındaki beze, kendinden büyük düşer.
    _zGolge(
      c,
      0.62 * golge,
      () => _tKandilci(
        c,
        Offset(x + dis * 30, y + 4),
        s * (1.2 + 0.45 * golge),
        time,
        x * 0.013,
        sol: sol,
        isik: 0,
      ),
    );
    _tKandilci(
      c,
      Offset(x, y + 3 * golge * math.sin(time * 6 + x)),
      s,
      time,
      x * 0.013,
      sol: sol,
      isik: 1 - golge,
    );
    // Gözyaşları.
    for (var i = 0; i < 2; i++) {
      final k = (time * 0.6 + i / 2 + x * 0.01) % 1;
      c.drawCircle(
        Offset(x - dis * 14, y - 92 + 80 * k * k),
        2,
        _hole(0.9 * golge * math.sin(math.pi * k)),
      );
    }
  }
  _zGolge(
    c,
    0.4 * golge,
    () => _qSayeGolge(c, Offset(372, _qOva(390) + 6), 2.3),
  );
  _agSaye(c, Offset(390, _qOva(390) + 10), 1.55, time, 1, raise: 0.85);
  _dKar(c, time, 0.05, 0.6, n: 34);
}

/// "Hüdhüd sözünü tutmuş, gelip Sâye'nin omzuna konmuştu."
void _qHudhud(Canvas c, double time, double u) {
  final gel = _gEase(_span(u, 12.0, 12.20));
  _gKamera(c, 1.16, const Offset(380, 260), () {
    _qTepe(c, time, gece: 0.55);
    _kGunes(c, const Offset(566, 104), 36, time, 0.85);
    const sx = 330.0;
    final sy = _qTepeY(sx) + 4;
    _agSaye(c, Offset(sx, sy), 2.0, time, 1);
    final omuz = Offset(sx - 26, sy - 76);
    _kHudhud(
      c,
      Offset.lerp(Offset(sx - 330, 40), omuz, gel)! +
          Offset(0, -30 * math.sin(math.pi * gel)),
      0.74,
      time,
      kanat: gel < 1 ? math.sin(time * 16) : 0,
      ucus: gel < 0.94,
      soz: _span(u, 12.52, 12.56) * (1 - _span(u, 12.94, 12.97)),
    );
    // Ötekiler dünyanın dört bir yanında: ufka dağılan parçalar.
    final dag = _span(u, 12.60, 12.92);
    for (final (i, (x, y)) in const [
      (130.0, 180.0),
      (236.0, 130.0),
      (664.0, 214.0),
      (712.0, 142.0),
    ].indexed) {
      final k = _gEase(((dag * 1.4 - i * 0.12) / 0.8).clamp(0.0, 1.0));
      if (k <= 0) continue;
      final o = Offset.lerp(const Offset(566, 104), Offset(x, y), k)!;
      _xParca(c, o, 9, time + i, k * 0.9);
    }
  });
  _dKar(c, time, 0.05, 0.6, n: 34);
}

/// "Önünde, yeni yağmış karın üstünde bir yol uzanıyordu… 'Yürü, Sâye.'"
void _qYol(Canvas c, double time, double u) {
  final ses =
      _gEase(_span(u, 14.04, 14.24)) * (1 - _gEase(_span(u, 14.66, 14.86)));
  final yuru = _span(u, 14.42, 15.8);
  final gun = _gEase(_span(u, 13.0, 14.0));
  _zHava(c, 0.7 * (1 - gun), time, yildiz: 20);
  const g = Offset(560, 212);
  c.drawCircle(
    g,
    360,
    Paint()
      ..shader = ui.Gradient.radial(g, 360, [
        const Color(0xFFFFEFC4).withValues(alpha: 0.4 + 0.5 * gun),
        const Color(0x00FFE8B0),
      ]),
  );
  _kGunes(c, Offset(560, 236 - 70 * gun), 38, time, 0.9);
  // Ustanın sesi: göğü dolduran gölgesi.
  if (ses > 0) {
    _zGolge(c, 0.34 * ses, () {
      _Deri.ciz(
        c,
        const Offset(300, 506),
        440,
        _dUsta,
        _DeriPose(
          egim: 0.08,
          bas: 0.10 + 0.02 * math.sin(time),
          omuzOn: 1.5,
          dirsekOn: 0.2,
          omuzArka: 0.3,
        ),
      );
    });
  }
  _zDag(c, const Offset(170, 150), 460, 330, 0.55, tohum: 95);
  _zDag(c, const Offset(690, 170), 440, 330, 0.5, tohum: 96);
  _qKonya(c, 90, 318, 0.36, isik: 0.6, uzak: 0.3);
  _dKarYer(
    c,
    (x) => 318 + 7 * math.sin(x / 110 + 1) + 2 * math.sin(x / 31),
    koyu: 0.1,
  );
  // Yol: ufka kıvrılan ışık; iki yanı kilim kuşağı.
  c.drawPicture(
    _sakli('son yol', (c) {
      final sol = <Offset>[], sag = <Offset>[];
      for (var i = 0; i <= 40; i++) {
        final t = i / 40;
        final y = 412 - 96 * math.pow(t, 0.62).toDouble();
        final x = 230 + 330 * t + 62 * math.sin(t * 5.4) * (1 - t * 0.6);
        final w = 88 * math.pow(1 - t, 1.5).toDouble() + 3;
        sol.add(Offset(x - w, y));
        sag.add(Offset(x + w, y));
      }
      final p = Path()..addPolygon([...sol, ...sag.reversed], true);
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 316),
            const Offset(0, 410),
            const [Color(0xFFFFECC0), Color(0xFFC08448)],
          ),
      );
      c.drawPath(p, _stroke(Paint()..color = const Color(0xFF3A1E10), 1.6));
      for (var i = 1; i < 24; i++) {
        final a = sol[i], b = sag[i];
        final s = 8.4 * math.pow(1 - i / 40, 1.4).toDouble();
        if (s < 1.2) continue;
        for (final (q, m) in [(0.14, _Mo.lale), (0.86, _Mo.yildiz)]) {
          if (i.isOdd)
            _mCiz(
              c,
              m,
              Offset.lerp(a, b, q)!,
              s,
              r: const Color(0xFF8A4A20),
              a: 0.8,
            );
        }
      }
    }),
  );
  // Sâye yürüdükçe küçülür, omzunda Hüdhüd.
  final t = 0.06 + 0.66 * yuru;
  final o = Offset(
    230 + 330 * t + 62 * math.sin(t * 5.4) * (1 - t * 0.6),
    412 - 96 * math.pow(t, 0.62).toDouble(),
  );
  final s = 1.75 * (1 - 0.72 * yuru);
  _qAlevIsik(c, o.translate(20 * s, -44 * s), 90 * s, 0.7);
  _agSaye(c, o, s, time, 1);
  _kHudhud(c, o + Offset(-13 * s, -38 * s), 0.37 * s, time);
  _dKar(c, time, 0.05, 0.6, n: 30);
}
