part of 'perde.dart';

// Kar perdeleri: ustanın kervanı ve Palandöken; iki ejder kardeş; çığ.

const _dKervanci = _DeriLook(
  kaftan: Color(0xFF7A4A2C),
  astar: Color(0xFFC89A50),
  salvar: Color(0xFF3E5A5A),
  kusak: Color(0xFFB8432E),
  baslikRenk: Color(0xFFD8C08A),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFE8DCC4),
  pelerin: Color(0xFF9A7A50),
);
const _dDervis = _DeriLook(
  kaftan: Color(0xFFE8D8B4),
  astar: Color(0xFFC8A870),
  salvar: Color(0xFFD8C49A),
  kusak: Color(0xFF6A4A2A),
  baslik: _DBaslik.kulah,
  baslikRenk: Color(0xFFC09A64),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFF4EAD8),
  pelerin: Color(0xFF6A5A4A),
  uzun: true,
);

double _yKar(double x) => 348 + 5 * math.sin(x / 74) + 2.6 * math.sin(x / 26);

void _kervanPerdesi(Canvas c, double time, double u) {
  _mTakim = const [_Mo.goz, _Mo.koc];
  _P._c = c;
  void sahne(double k, void Function() ciz, [double? son]) {
    final a = son == null ? _gA(u, k) : _dA(u, k, son);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _yBelirir(c, time, u));
  sahne(1, () => _yZincir(c, time, u));
  sahne(2, () => _ySonen(c, time, u));
  sahne(3, () => _yErzurum(c, time, u));
  sahne(4, () => _yPalandoken(c, time, u));
  sahne(5, () => _yGokboru(c, time, u));
  sahne(6, () => _yKarPerdesi(c, time, u), 99);
}

void _ejderPerdesi(Canvas c, double time, double u) {
  _mTakim = const [_Mo.cengel, _Mo.koc];
  _P._c = c;
  void sahne(double k, void Function() ciz) {
    final a = _gA(u, k);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _yHan(c, time, u));
  sahne(1, () => _yIkiEjder(c, time, u));
  sahne(2, () => _yDua(c, time, u));
  sahne(3, () => _yUyku(c, time, u));
  sahne(4, () => _yKayis(c, time, u));
}

void _cigPerdesi(Canvas c, double time, double u) {
  _mTakim = const [_Mo.kurt, _Mo.goz];
  _P._c = c;
  void sahne(double k0, double k1, void Function() ciz) {
    final a = _dA(u, k0, k1);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, 3, () => _yUyuyanDag(c, time, u));
  sahne(3, 4, () => _yCigAkar(c, time, u));
  sahne(4, 5, () => _yArdimdanGel(c, time, u));
}

// ---------------------------------------------------------------- ortak

/// Karlı gece ve sıradağlar.
void _yKarArka(Canvas c, double time, {double gece = 0.7, double kay = 0}) {
  _dGece(c, gece, time, yildiz: 18);
  c.save();
  c.translate(-kay * 0.25, 0);
  _dDag(c, const Offset(190, 116), 520, 346, 0.42, tohum: 7, sag: 0.5);
  _dDag(c, const Offset(560, 62), 680, 346, 0.30, tohum: 8, sag: 0.5);
  _dDag(c, const Offset(960, 130), 560, 346, 0.42, tohum: 9, sag: 0.5);
  c.restore();
  _gSis(c, 230, 350, 0.65);
}

/// Usta: kandilini göğsüne bastırır. [alev] kandilin ışığı.
Offset _yUsta(
  Canvas c,
  Offset yer,
  double h,
  double time, {
  double yol = 0,
  double yuru = 0,
  double alev = 0.6,
  double yorgun = 0,
  bool sol = false,
  double a = 1,
  double oksa = 0,
}) {
  final ad = _DeriPose.yuru(yol * 100 / h, 0.62, guc01: yuru);
  final p = _DeriPose(
    egim: 0.10 + 0.16 * yorgun + ad.egim,
    bas: 0.10 + 0.24 * yorgun + 0.02 * math.sin(time * 1.3),
    omuzOn: 0.62,
    dirsekOn: 1.35,
    omuzArka: 0.45 * (1 - oksa) - 0.9 * oksa,
    dirsekArka: 1.35 * (1 - oksa) + 0.2 * oksa,
    ayakOn: ad.ayakOn,
    ayakArka: ad.ayakArka,
    tabanOn: ad.tabanOn,
    tabanArka: ad.tabanArka,
    kalca: ad.kalca + 2 * yorgun,
    etek: ad.etek + 0.03 * math.sin(time * 1.4),
  );
  final e = _Deri.el(yer, h, _dUsta, p, flip: sol);
  final k = e.translate(0, -h * 0.03);
  final r = h * (0.20 + 0.55 * alev);
  c.drawCircle(
    k,
    r,
    Paint()
      ..shader = ui.Gradient.radial(k, r, [
        const Color(0xFFFFD880).withValues(alpha: (0.35 + 0.45 * alev) * a),
        const Color(0x00FFD880),
      ]),
  );
  _Deri.ciz(c, yer, h, _dUsta, p, flip: sol, a: a);
  final s = h / 170;
  _Deri(c, a)._deri(
    Path()
      ..moveTo(k.dx - 12 * s, k.dy)
      ..quadraticBezierTo(k.dx - 9 * s, k.dy + 11 * s, k.dx, k.dy + 12 * s)
      ..quadraticBezierTo(k.dx + 9 * s, k.dy + 11 * s, k.dx + 12 * s, k.dy)
      ..quadraticBezierTo(k.dx, k.dy + 4 * s, k.dx - 12 * s, k.dy)
      ..close(),
    const Color(0xFFE0A040),
    kontur: 1,
  );
  final b = (5 + 15 * alev) * s, t = math.sin(time * 7) * 1.5 * s;
  c.drawPath(
    Path()
      ..moveTo(k.dx - 3.6 * s, k.dy + 1.5 * s)
      ..quadraticBezierTo(k.dx - 5 * s, k.dy - b * 0.5, k.dx + t, k.dy - b)
      ..quadraticBezierTo(
        k.dx + 5 * s,
        k.dy - b * 0.5,
        k.dx + 3.6 * s,
        k.dy + 1.5 * s,
      )
      ..close(),
    Paint()..color = const Color(0xFFFFF0B0).withValues(alpha: a),
  );
  return k;
}

/// İki nokta arasında sarkan zincir.
void _yZincirCiz(Canvas c, Offset p, Offset q, double sark, {double s = 1}) {
  final n = math.max(4, ((p - q).distance / (8.5 * s)).round());
  for (var i = 0; i <= n; i++) {
    final t = i / n;
    final o = Offset.lerp(p, q, t)! + Offset(0, sark * 4 * t * (1 - t));
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(s);
    c.rotate(
      math.atan2(q.dy - p.dy + sark * 4 * (1 - 2 * t), q.dx - p.dx) +
          (i.isEven ? 0 : 0.5),
    );
    final r = Rect.fromCenter(
      center: Offset.zero,
      width: 11,
      height: i.isEven ? 6 : 2.4,
    );
    c.drawOval(r, _stroke(Paint()..color = const Color(0xFF2A1A12), 3.4));
    c.drawOval(r, _stroke(Paint()..color = const Color(0xFFB8A48C), 1.9));
    c.restore();
  }
}

/// Bütün kervan: önde deve, Kandilci, zincirli usta, Kandilci, kurt.
/// [x] ustanın yeri, [yol] yürüdükleri yol.
void _yKervan(
  Canvas c,
  double x,
  double s,
  double time,
  double yol,
  double Function(double) yer, {
  bool kurt = false,
  double alev = 0.45,
  int deve = 2,
}) {
  double k(double d) => x + d * s;
  void kan(double d) => _tKandilci(
    c,
    Offset(k(d), yer(k(d)) + 3),
    2.5 * s,
    time,
    yol / (2.5 * s) / illustratedGuardStride(0) + d * 0.01,
    yuru: 1,
  );
  for (var i = deve - 1; i >= 0; i--) {
    final d = k(262 + i * 142.0);
    _yDeve(c, Offset(d, yer(d) + 4), 122 * s, time + i, yol: yol + i * 21);
  }
  kan(120);
  final uy = Offset(x, yer(x) + 3);
  _yUsta(c, uy, 152 * s, time, yol: yol, yuru: 1, alev: alev, yorgun: 0.6);
  _yZincirCiz(
    c,
    uy + Offset(16, -78) * s,
    Offset(k(104), yer(k(104)) - 62 * s),
    11 * s,
    s: 0.9 * s,
  );
  kan(-112);
  if (kurt) {
    final d = k(-236);
    _yKurt(c, Offset(d, yer(d) + 3), 98 * s, time, yol: yol);
  }
}

// ------------------------------------------------------------------ k0

/// "Işığa dokunduğu anda gözlerinin önünde ustası belirdi."
void _yBelirir(Canvas c, double time, double u) {
  _yKarArka(c, time);
  _dKarYer(c, _yKar, koyu: 0.42);
  final ac = _gEase(_span(u, 0.10, 0.42));
  const m = Offset(500, 206);
  // Işık açılır: içinde ustanın yürüdüğü yol.
  c.drawCircle(
    m,
    250,
    Paint()
      ..shader = ui.Gradient.radial(
        m,
        250,
        [
          const Color(0xFFFFF0C8).withValues(alpha: 0.85 * ac),
          const Color(0xFFFFD890).withValues(alpha: 0.38 * ac),
          const Color(0x00FFD890),
        ],
        const [0, 0.5, 1],
      ),
  );
  for (var i = 0; i < 46; i++) {
    final q = i * 2.4 + time * 0.55;
    final r = (150 + 26 * math.sin(i * 1.7 + time)) * (0.35 + 0.65 * ac);
    c.drawCircle(
      m + Offset(math.cos(q) * r, math.sin(q) * r * 0.92),
      1.3 + (i % 4) * 0.7,
      _hole((0.5 + 0.4 * math.sin(time * 2 + i)) * ac),
    );
  }
  for (var i = 0; i < 3; i++) {
    final q = Path();
    for (var j = 0; j <= 60; j++) {
      final t = j / 60;
      final w = t * 4.6 + time * 0.5 + i * 2.1;
      final r = (40 + 128 * t) * ac;
      final o = m + Offset(math.cos(w) * r, math.sin(w) * r * 0.92);
      j == 0 ? q.moveTo(o.dx, o.dy) : q.lineTo(o.dx, o.dy);
    }
    c.drawPath(q, _stroke(_hole(0.30 * ac), 1.6));
  }
  _yUsta(
    c,
    Offset(506 + 26 * _span(u, 0.3, 1), 346),
    196,
    time,
    yol: 26 * _span(u, 0.3, 1),
    yuru: _span(u, 0.3, 0.36) * (1 - _span(u, 0.92, 0.98)),
    alev: 0.55,
    yorgun: 0.5,
    a: _gEase(_span(u, 0.22, 0.48)) * 0.96,
  );
  // Seslenir: ses halkaları ona varmadan söner.
  final ses = _span(u, 0.56, 0.60) * (1 - _span(u, 0.92, 0.98));
  final sx = _agLerp(128, 214, _span(u, 0.46, 0.66));
  if (ses > 0) {
    for (var i = 0; i < 4; i++) {
      final k = (time * 0.8 + i / 4) % 1;
      c.drawArc(
        Rect.fromCircle(center: Offset(sx + 22, 262), radius: 14 + 74 * k),
        -0.55,
        1.1,
        false,
        _stroke(_hole(0.85 * ses * (1 - k)), 2),
      );
    }
  }
  _agSaye(
    c,
    Offset(sx, _yKar(sx) + 3),
    1.85,
    time,
    1,
    raise: 0.6 * _gEase(_span(u, 0.50, 0.60)),
  );
  _dKar(c, time, 0, 0.85, n: 44);
}

// ------------------------------------------------------------------ k1

/// "Usta karda yürüyordu, ellerinde zincir, bir kervanın ortasında."
void _yZincir(Canvas c, double time, double u) {
  final yol = 210 * _span(u, 1, 2);
  _yKarArka(c, time, kay: yol * 1.4);
  c.save();
  c.translate(-yol, 0);
  _dKarYer2(c, yol, koyu: 0.44);
  c.restore();
  double yer(double x) => _yKar(x + yol);
  _yKervan(c, 372, 1.18, time, yol, yer, deve: 1);
  _dKar(c, time, 0.0, 0.9, n: 50);
  _dKar(c, time * 0.5, 0.6, 0.35, n: 18);
}

/// Kayan zemin: dünya koordinatında, görünen parça.
void _dKarYer2(Canvas c, double kay, {double koyu = 0}) {
  final x0 = ((kay - 80) / 10).floor() * 10.0, x1 = kay + 860;
  final p = Path()..moveTo(x0, 440);
  for (var x = x0; x <= x1; x += 10) {
    p.lineTo(x, _yKar(x));
  }
  p
    ..lineTo(x1, 440)
    ..close();
  c.drawPath(
    p,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 330),
        const Offset(0, 412),
        [
          Color.lerp(const Color(0xFF6E4022), const Color(0xFF42230F), koyu)!,
          Color.lerp(const Color(0xFF1E0E07), const Color(0xFF120805), koyu)!,
        ],
      ),
  );
  final kenar = Path()..moveTo(x0, _yKar(x0) + 1.5);
  for (var x = x0; x <= x1; x += 10) {
    kenar.lineTo(x, _yKar(x) + 1.5);
  }
  c.drawPath(kenar, _aOyma(0.75 - 0.35 * koyu, 3));
  // Zeminin kuşağı kervanla birlikte kayar.
  const ad = 23.25;
  for (var i = (x0 / ad).floor(); i * ad < x1; i++) {
    final x = i * ad;
    _mCiz(
      c,
      _mTakim[i % _mTakim.length],
      Offset(x, _yKar(x) + 25),
      6.3,
      a: 0.28,
    );
  }
  for (final dy in const [15.7, 34.3]) {
    final p = Path()..moveTo(x0, _yKar(x0) + dy);
    for (var x = x0; x <= x1; x += 12) {
      p.lineTo(x, _yKar(x) + dy);
    }
    c.drawPath(p, _aOyma(0.25, 1));
  }
}

// ------------------------------------------------------------------ k2

/// "Her yeni alevde usta biraz daha sönüyordu."
void _ySonen(Canvas c, double time, double u) {
  _yKarArka(c, time, gece: 0.85);
  _dKarYer(c, _yKar, koyu: 0.5);
  const kx = [462.0, 584.0, 702.0];
  var al = 0.0;
  for (var i = 0; i < 3; i++) {
    al += _span(u, 2.12 + i * 0.13, 2.22 + i * 0.13);
  }
  final kan = 1 - _span(u, 2.58, 2.70);
  // Görüntü cam gibi kırılıp dağılır.
  if (kan > 0) {
    void goru() {
      final k = _yUsta(
        c,
        const Offset(236, 350),
        206,
        time,
        alev: 0.85 - 0.26 * al,
        yorgun: 0.25 + 0.25 * al,
      );
      for (var i = 2; i >= 0; i--) {
        const s = 3.2;
        final al1 = _span(u, 2.12 + i * 0.13, 2.22 + i * 0.13);
        final sal = 0.055 * math.sin(time * 1.6 + (0.2 + i * 0.3) * 9);
        final art = guardLampArt(
          0.2 + i * 0.3,
          0,
          0,
          0,
          sal,
          illustrated: true,
        );
        final d = (art - guardArtFeet) * (guardArtScale * s);
        final l = Offset(kx[i] - d.dx, _yKar(kx[i]) + 3 + d.dy);
        _tKandilci(
          c,
          Offset(kx[i], _yKar(kx[i]) + 3),
          s,
          time,
          0.2 + i * 0.3,
          sol: true,
          isik: 0.35 + 0.9 * al1,
        );
        // Alev zerreleri ustanın kandilinden fenere akar.
        for (var j = 0; j < 14; j++) {
          final q = _span(
            u,
            2.06 + i * 0.13 + j * 0.006,
            2.18 + i * 0.13 + j * 0.006,
          );
          if (q <= 0 || q >= 1) continue;
          c.drawCircle(
            Offset.lerp(k, l, q)! +
                Offset(
                  5 * math.sin(j * 2.0),
                  -70 * math.sin(math.pi * q) + 4 * math.cos(j * 1.7),
                ),
            4.6 - j * 0.24,
            _hole(0.95 * math.min(1, math.sin(math.pi * q) * 3)),
          );
        }
      }
    }

    if (kan >= 1) {
      goru();
    } else {
      // Parçalar: her biri kendi yönüne süzülür.
      final e = 1 - kan;
      for (var j = 0; j < 3; j++) {
        for (var i = 0; i < 5; i++) {
          final r = Rect.fromLTWH(i * 160.0 - 10, 60 + j * 104.0, 160, 104);
          final t = (i + j).isEven;
          for (final alt in const [false, true]) {
            final v = Path()
              ..moveTo(alt ? r.right : r.left, alt ? r.bottom : r.top)
              ..lineTo(t ? r.right : r.left, t ? r.top : r.bottom)
              ..lineTo(t ? r.left : r.right, t ? r.bottom : r.top)
              ..close();
            final h = (i * 7 + j * 13 + (alt ? 5 : 0)) % 11 / 11;
            c.save();
            c.translate(
              (r.center.dx - 390) * 0.5 * e,
              (r.center.dy - 230) * 0.4 * e + 90 * e * e * h,
            );
            c.translate(r.center.dx, r.center.dy);
            c.rotate((h - 0.5) * 1.3 * e);
            c.translate(-r.center.dx, -r.center.dy);
            c.clipPath(v);
            _katman2(c, (1 - e * 1.05).clamp(0.0, 1.0), goru);
            c.drawPath(v, _stroke(_hole(0.7 * (1 - e)), 1.6));
            c.restore();
          }
        }
      }
    }
  }
  // Geriye titreyen elleriyle Sâye kalır.
  final sa = _gEase(_span(u, 2.62, 2.74));
  _agSaye(
    c,
    Offset(
      226 + 1.1 * math.sin(time * 26) * _span(u, 2.72, 2.78),
      _yKar(226) + 3,
    ),
    1.9,
    time,
    sa,
    raise: 0.35,
    jar: 0.75 + 0.25 * math.sin(time * 13),
  );
  _dKar(c, time, 0, 0.8, n: 40);
}

// ------------------------------------------------------------------ k3

/// Erzurum: surlar, kale, çifte minare, damlarda kar.
void _yErzurumKent(Canvas c, Offset o) {
  c.save();
  c.translate(o.dx, o.dy);
  c.drawPicture(
    _sakli('erzurum', (c) {
      void kar(double l, double r, double y) => c.drawPath(
        Path()
          ..moveTo(l - 2, y + 2)
          ..quadraticBezierTo((l + r) / 2, y - 6, r + 2, y + 2)
          ..lineTo(r + 1, y + 5)
          ..quadraticBezierTo((l + r) / 2, y + 1, l - 1, y + 5)
          ..close(),
        Paint()..color = const Color(0xFFDCA260),
      );
      // Kale tepesi.
      final t = Path()
        ..moveTo(96, 10)
        ..quadraticBezierTo(130, -70, 178, -74)
        ..lineTo(262, -74)
        ..quadraticBezierTo(306, -66, 332, 10)
        ..close();
      c.drawPath(t, _tTas(-74, 10, koyu: 0.45));
      for (final (l, y, w) in const [
        (172.0, -112.0, 34.0),
        (206.0, -100.0, 40.0),
        (244.0, -150.0, 24.0),
      ]) {
        final r = Rect.fromLTRB(l, y, l + w, -66);
        c.drawRect(r, _tTas(y, -66, koyu: 0.3));
        c.drawRect(r, _tCizgi(1.4));
        for (var x = l; x < l + w - 3; x += 9) {
          c.drawRect(Rect.fromLTWH(x, y - 6, 5, 7), _tTas(y - 6, y, koyu: 0.3));
        }
        kar(l, l + w, y - 6);
      }
      // Çifte Minare.
      for (final x in const [30.0, 74.0]) {
        final m = Path()
          ..moveTo(x - 10, 4)
          ..lineTo(x - 8, -128)
          ..lineTo(x + 8, -128)
          ..lineTo(x + 10, 4)
          ..close();
        c.drawPath(m, _tTas(-128, 4, koyu: 0.22));
        c.save();
        c.clipPath(m);
        for (var i = 0; i < 16; i++) {
          c.drawLine(
            Offset(x - 12, -124.0 + i * 8.4),
            Offset(x + 12, -130.0 + i * 8.4),
            _tCizgi(1, 0.5),
          );
        }
        c.restore();
        c.drawPath(m, _tCizgi(1.5));
        c.drawRect(
          Rect.fromLTRB(x - 11, -134, x + 11, -127),
          _tTas(-134, -127),
        );
        kar(x - 11, x + 11, -135);
      }
      c.drawRect(const Rect.fromLTRB(18, -62, 86, 6), _tTas(-62, 6, koyu: 0.3));
      _aPencere(c, 52, -48, 30, 54, _tTas(-40, 6, koyu: 0.95));
      kar(18, 86, -63);
      // Surlar ve kapı.
      c.drawRect(
        const Rect.fromLTRB(-10, -34, 400, 40),
        _tTas(-34, 40, koyu: 0.38),
      );
      for (var x = -10.0; x < 400; x += 14) {
        c.drawRect(Rect.fromLTWH(x, -42, 8, 9), _tTas(-42, -32, koyu: 0.38));
      }
      for (var j = 0; j < 4; j++) {
        for (var i = 0; i < 17; i++) {
          c.drawRect(
            Rect.fromLTWH(
              -10.0 + i * 25 + (j.isOdd ? 12 : 0),
              -30.0 + j * 13,
              25,
              13,
            ),
            _tCizgi(0.9, 0.35),
          );
        }
      }
      for (final x in const [-8.0, 104.0, 176.0, 300.0]) {
        final r = Rect.fromLTRB(x, -62, x + 34, 40);
        c.drawRect(r, _tTas(-62, 40, koyu: 0.28));
        c.drawRect(r, _tCizgi(1.6));
        kar(x, x + 34, -63);
      }
      _aPencere(
        c,
        157,
        -26,
        32,
        62,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -26),
            const Offset(0, 30),
            const [Color(0xFFFFD890), Color(0xFFB87038)],
          ),
      );
    }),
  );
  c.restore();
}

/// "Kervan kuzeye, Erzurum'a gidiyordu. Sâye kervanın ardından koştu."
void _yErzurum(Canvas c, double time, double u) {
  _yKarArka(c, time, gece: 0.6);
  _yErzurumKent(c, const Offset(486, 318));
  _gSis(c, 270, 352, 0.45);
  _dKarYer(c, _yKar, koyu: 0.36);
  final yol = 190 * _span(u, 3, 4);
  _yKervan(
    c,
    236 + yol,
    0.46,
    time,
    yol,
    (x) => _yKar(x) - 5,
    deve: 3,
    kurt: true,
  );
  final sx = _agLerp(-20, 250, _span(u, 3.10, 3.92));
  _agSaye(c, Offset(sx, _yKar(sx) + 14), 1.55, time, 1);
  _dKar(c, time, 0, 0.9, n: 50);
}

// ------------------------------------------------------------------ k4

double _yYamac(double x) => 366 - 0.345 * (x - 60) + 4 * math.sin(x / 40);

/// "Hayvanların sırtındaki palanlar kayar, yükler uçuruma dökülürdü."
void _yPalandoken(Canvas c, double time, double u) {
  _dGece(c, 0.6, time, yildiz: 16);
  _dDag(c, const Offset(150, 150), 520, 420, 0.45, tohum: 10);
  _kBulutlar(c, 372, 220, 0.12, time * 5, tohum: 51, ara: 0.8);
  // Dik yamaç: solu uçurum.
  c.drawPicture(
    _sakli('palandoken', (c) {
      final p = Path()
        ..moveTo(176, 460)
        ..lineTo(168, 400)
        ..lineTo(186, 372)
        ..lineTo(172, 344)
        ..lineTo(190, 326)
        ..lineTo(178, _yYamac(178));
      for (var x = 180.0; x <= 860; x += 8) {
        p.lineTo(x, _yYamac(x));
      }
      p
        ..lineTo(860, 460)
        ..close();
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(420, 120),
            const Offset(520, 430),
            const [Color(0xFF9A6E50), Color(0xFF2E1A12)],
          ),
      );
      c.save();
      c.clipPath(p);
      for (var i = 0; i < 15; i++) {
        final x = 186.0 + i * 48;
        c.drawPath(
          Path()
            ..moveTo(x, _yYamac(x) + 22)
            ..lineTo(x + 18, _yYamac(x) + 64)
            ..lineTo(x + 6, _yYamac(x) + 118)
            ..lineTo(x + 26, _yYamac(x) + 190),
          _aOyma(0.24, 1.2),
        );
      }
      final k = Path()..moveTo(172, _yYamac(172) - 2);
      for (var x = 180.0; x <= 860; x += 8) {
        k.lineTo(x, _yYamac(x) - 1);
      }
      for (var x = 860.0; x >= 172; x -= 12) {
        k.lineTo(
          x,
          _yYamac(x) + 15 + 8 * math.sin(x * 0.19) + 4 * math.sin(x * 0.47),
        );
      }
      c.drawPath(k..close(), Paint()..color = const Color(0xFFDCA260));
      c.restore();
      c.drawPath(p, _aOyma(0.45, 1.3));
    }),
  );
  const eg = -0.34;
  // Önde Kandilci çeker; ardında üç deve tırmanır.
  final yol = 120 * _span(u, 4, 5);
  for (final (i, x0, dus) in const [
    (0, 618.0, 9.0),
    (1, 474.0, 4.97),
    (2, 330.0, 4.75),
  ]) {
    final x = x0 + yol * (i == 2 ? 0.75 : 1);
    final kay = _gEase(_span(u, dus - 0.17, dus));
    final o = Offset(x, _yYamac(x) + 3);
    final v = u >= dus;
    _yDeve(
      c,
      o,
      122,
      time + i * 0.7,
      yol: yol + i * 33,
      rot:
          eg * 0.72 +
          (v ? 0.05 * math.sin(time * 9) * (1 - _span(u, dus, dus + 0.05)) : 0),
      yuklu: !v,
      palan: kay,
    );
    if (v) {
      // Yamaçtan aşağı yuvarlanır, uçurumdan düşer.
      final t = _span(u, dus, dus + 0.26) * 1.0;
      // Devenin sağrısından ayrıldığı yerden başlar.
      final bx = x - 129 - (x - 129 - 136) * t * (0.4 + 0.6 * t);
      final ucu = bx < 176;
      final by = ucu
          ? _yYamac(176) - 16 + math.pow((176 - bx) / 9, 2) * 1.6
          : _yYamac(bx) -
                16 -
                20 * (1 - _gEase(t / 0.12)) -
                20 * (math.sin(t * 15)).abs() * (1 - t);
      c.save();
      c.translate(bx, by.toDouble());
      c.rotate(-1.145 - 9 * t);
      c.scale(1.22);
      c.translate(0, 76);
      _yPalan(c, 0);
      c.restore();
      for (var j = 0; j < 6; j++) {
        final q = (t * 3 + j / 6) % 1;
        if (ucu || t >= 1) break;
        c.drawCircle(
          Offset(bx + 16 + 26 * q, _yYamac(bx) - 4 - 20 * q),
          3 + 8 * q,
          Paint()
            ..color = const Color(0xFFDCA260).withValues(alpha: 0.7 * (1 - q)),
        );
      }
    }
  }
  final kx = 716 + yol * 0.7;
  _tKandilci(
    c,
    Offset(kx, _yYamac(kx) + 2),
    2.4,
    time,
    yol / 2.4 / illustratedGuardStride(0),
    yuru: 1,
  );
  _kBulutlar(c, 420, 280, 0.35, time * 9, tohum: 52, ara: 0.7);
  _dKar(c, time, 0.7, 0.6, n: 34);
}

// ------------------------------------------------------------------ k5

/// "Gökbörü… zincirli ustayı bir an bile yalnız bırakmıyordu."
void _yGokboru(Canvas c, double time, double u) {
  final yol = 190 * _span(u, 5, 6);
  _yKarArka(c, time, kay: 300 + yol * 1.4, gece: 0.8);
  c.save();
  c.translate(-yol, 0);
  _dKarYer2(c, yol, koyu: 0.46);
  c.restore();
  double yer(double x) => _yKar(x + yol);
  // Ay ışığı kurdun yelesinde.
  const m = Offset(248, 220);
  c.drawCircle(
    m,
    200,
    Paint()
      ..shader = ui.Gradient.radial(m, 200, [
        const Color(0xFFBFE0FF).withValues(alpha: 0.34),
        const Color(0x00BFE0FF),
      ]),
  );
  _tKandilci(
    c,
    Offset(668, yer(668) + 3),
    3.3,
    time,
    yol / 3.3 / illustratedGuardStride(0),
    yuru: 1,
  );
  final ok = _gEase(_span(u, 5.42, 5.52)) * (1 - _gEase(_span(u, 5.84, 5.94)));
  final uy = Offset(468, yer(468) + 3);
  _yUsta(
    c,
    uy,
    204,
    time,
    yol: yol,
    yuru: 1,
    alev: 0.32,
    yorgun: 0.55,
    oksa: ok,
  );
  _yZincirCiz(
    c,
    uy + const Offset(24, -104),
    Offset(646, yer(646) - 82),
    16,
    s: 1.25,
  );
  final x = 236 + 40 * _gEase(_span(u, 5.1, 5.4));
  _yKurt(
    c,
    Offset(x, yer(x) + 4),
    176,
    time,
    yol: yol + x - 236,
    egil: 0.25 * ok,
  );
  _dKar(c, time, 0, 0.95, n: 56);
}

// ------------------------------------------------------------------ k6

/// Üçüncü perde: Kar.
void _yKarPerdesi(Canvas c, double time, double u) {
  final k = _span(u, 6, 7);
  _dGece(c, 0.95, time, yildiz: 34);
  _gKamera(c, 1 + 0.07 * k, const Offset(420, 160), () {
    const ay = Offset(610, 82);
    c.drawCircle(
      ay,
      120,
      Paint()
        ..shader = ui.Gradient.radial(ay, 120, [
          const Color(0xAAFFF4D8),
          const Color(0x00FFF4D8),
        ]),
    );
    c.drawCircle(ay, 27, _hole(0.95));
    _dDag(c, const Offset(180, 110), 560, 350, 0.30, tohum: 11);
    _dDag(c, const Offset(470, 46), 700, 350, 0.18, tohum: 12);
    _dDag(c, const Offset(800, 150), 480, 350, 0.32, tohum: 13);
    _gSis(c, 236, 352, 0.7);
  });
  _dKarYer(c, _yKar, koyu: 0.4);
  final yol = 230 * _span(u, 6, 7.2);
  _yKervan(c, 250 + yol, 0.40, time, yol, _yKar, deve: 3, kurt: true);
  _agSaye(c, Offset(20 + yol * 0.9, _yKar(20 + yol * 0.9) + 8), 0.8, time, 1);
  _dKar(c, time, 0, 1, n: 70);
}

// ================================================================= ejderler

/// "Büyük Ejder ile Küçük Ejder. Sakın uyandırma onları, kızım."
void _yHan(Canvas c, double time, double u) {
  // Taş duvar, ahşap tavan, pencere.
  c.drawPicture(
    _sakli('han', (c) {
      c.drawRect(
        const Rect.fromLTRB(-60, -40, 840, 440),
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(170, 260),
            620,
            const [Color(0xFFD08A4C), Color(0xFF7A4A28), Color(0xFF2A150C)],
            const [0, 0.5, 1],
          ),
      );
      for (var j = 0; j < 10; j++) {
        for (var i = 0; i < 12; i++) {
          final x = -50 + i * 76.0 + (j.isOdd ? 38 : 0), y = 28 + j * 33.0;
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 2, y + 2, 72, 29),
              const Radius.circular(6),
            ),
            _tCizgi(1.2, 0.35),
          );
        }
      }
      // Pencere.
      const w = Rect.fromLTRB(404, 66, 704, 236);
      c.save();
      c.clipRect(w);
      c.drawRect(
        w,
        Paint()
          ..shader = ui.Gradient.linear(w.topCenter, w.bottomCenter, const [
            Color(0xFF3A1C10),
            Color(0xFFC09070),
          ]),
      );
      _dDagCiz(c, const Offset(500, 88), 250, 240, 0.10, 14, 0.62, 0.5);
      _dDagCiz(c, const Offset(628, 126), 190, 240, 0.16, 15, 0.62, 0.5);
      c.restore();
      final el = _Deri(c, 1);
      for (final r in [
        Rect.fromLTRB(w.left - 12, w.top - 12, w.right + 12, w.top + 2),
        Rect.fromLTRB(w.left - 18, w.bottom - 2, w.right + 18, w.bottom + 12),
        Rect.fromLTRB(w.left - 12, w.top - 12, w.left + 2, w.bottom + 4),
        Rect.fromLTRB(w.right - 2, w.top - 12, w.right + 12, w.bottom + 4),
        Rect.fromLTRB(549, w.top, 558, w.bottom),
      ]) {
        el._deri(Path()..addRect(r), const Color(0xFF7A4A24), kontur: 1.2);
      }
      // Ocak: yaşmak ve baca.
      el._deri(
        Path()
          ..moveTo(86, 176)
          ..lineTo(118, -40)
          ..lineTo(216, -40)
          ..lineTo(248, 176)
          ..close(),
        const Color(0xFFA07850),
        kontur: 1.6,
      );
      c.drawRect(const Rect.fromLTRB(74, 172, 260, 190), _tTas(172, 190));
      c.drawRect(const Rect.fromLTRB(74, 172, 260, 190), _tCizgi(1.8));
      c.drawRect(
        const Rect.fromLTRB(88, 190, 246, 350),
        _tTas(190, 350, koyu: 0.3),
      );
      c.drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTRB(106, 212, 228, 350),
          topLeft: const Radius.circular(60),
          topRight: const Radius.circular(60),
        ),
        Paint()..color = const Color(0xFF160A06),
      );
      el._lale(const Offset(167, 120), 17);
      el._sira(const Offset(84, 181), const Offset(250, 181), 13, 1.6);
      // Tavan kirişleri.
      for (var i = 0; i < 9; i++) {
        el._deri(
          Path()..addRect(Rect.fromLTWH(-40.0 + i * 98, -40, 22, 62)),
          const Color(0xFF6A3E20),
          kontur: 1.2,
        );
      }
      el._deri(
        Path()..addRect(const Rect.fromLTRB(-60, 16, 840, 32)),
        const Color(0xFF5A3218),
        kontur: 1.4,
      );
      // Zemin ve kilim.
      c.drawRect(
        const Rect.fromLTRB(-60, 348, 840, 440),
        _aDeri(
          348,
          410,
          1,
          ust: const Color(0xFF6A3E20),
          alt: const Color(0xFF1C0D06),
        ),
      );
      c.drawLine(
        const Offset(-60, 348),
        const Offset(840, 348),
        _aOyma(0.5, 1.4),
      );
      final kl = Path()
        ..moveTo(286, 354)
        ..lineTo(640, 354)
        ..lineTo(690, 386)
        ..lineTo(250, 386)
        ..close();
      el._deri(kl, const Color(0xFFA83A2A), kontur: 1.2);
      for (var i = 0; i < 9; i++) {
        final x = 300.0 + i * 41;
        c.drawPath(
          Path()
            ..moveTo(x, 360)
            ..lineTo(x + 13, 369)
            ..lineTo(x, 379)
            ..lineTo(x - 13, 369)
            ..close(),
          Paint()..color = const Color(0xFFE0B868),
        );
      }
    }),
  );
  _dAtes(c, const Offset(167, 344), 0.86, time);
  // Pencerede kar; gösterince doruklar ışır.
  final gos = _gEase(_span(u, 0.42, 0.54)) * (1 - _gEase(_span(u, 0.82, 0.92)));
  c.save();
  c.clipRect(const Rect.fromLTRB(406, 68, 702, 234));
  for (final o in const [Offset(500, 110), Offset(628, 146)]) {
    c.drawCircle(
      o,
      70,
      Paint()
        ..shader = ui.Gradient.radial(o, 70, [
          const Color(0xFFFFF0C8).withValues(alpha: 0.55 * gos),
          const Color(0x00FFF0C8),
        ]),
    );
  }
  for (var i = 0; i < 26; i++) {
    final k = (time * 0.17 + i * 0.137) % 1;
    c.drawCircle(
      Offset(404 + (i * 67 % 300) + 8 * math.sin(time + i), 64 + 176 * k),
      1.3 + (i % 3) * 0.5,
      _hole(0.8),
    );
  }
  c.restore();
  // Kervancı taburede; maşayla küllerini karıştırır.
  _aSet(c, const Rect.fromLTRB(300, 326, 344, 350), 1);
  final kar = (1 - gos) * (1 - _span(u, 0.92, 0.96));
  final p = _DeriPose(
    kalca: 23,
    egim: 0.22 - 0.18 * gos,
    bas: 0.10 - 0.28 * gos + 0.05 * math.sin(time * 4.8) * gos,
    omuzOn: 0.75 + 0.16 * math.sin(time * 2.6) * kar + 0.1 * gos,
    dirsekOn: 0.35 + 0.12 * math.cos(time * 2.6) * kar,
    // Pencereyi gösterir (ardındaki kol).
    omuzArka: 0.2 - 2.35 * gos,
    dirsekArka: 0.5 - 0.35 * gos,
    ayakOn: const Offset(19, 0),
    ayakArka: const Offset(11, 0),
  );
  const f = Offset(322, 350);
  final e = _Deri.el(f, 158, _dKervanci, p, flip: true);
  c.drawLine(
    e.translate(12, -9),
    Offset(196 + 8 * math.sin(time * 2.6) * kar, 334),
    _stroke(Paint()..color = const Color(0xFF2A1A14), 4),
  );
  _Deri.ciz(c, f, 158, _dKervanci, p, flip: true);
  final sx = _agLerp(800, 470, _span(u, 0.02, 0.34));
  _agSaye(c, Offset(sx, 356), 1.75, time, 1, flip: true);
}

/// Omurga: ilerleyen dalga. [kafa] ense, [yon] gidiş yönü.
List<Offset> _yDalga(
  Offset kafa,
  double yon,
  double boy,
  double gen,
  double faz, {
  int n = 46,
  double kiv = 1.6,
}) {
  final d = Offset(math.cos(yon), math.sin(yon));
  final m = Offset(-d.dy, d.dx);
  return [
    for (var i = 0; i < n; i++)
      () {
        final t = 1 - i / (n - 1); // 1 kuyruk, 0 ense
        return kafa -
            d * boy * t +
            m *
                gen *
                math.min(1, t * 2.4) *
                math.sin(faz - t * kiv * 2 * math.pi);
      }(),
  ];
}

/// "Kış gelince ovaya iner, sürüleri de kervanları da yutarlardı."
void _yIkiEjder(Canvas c, double time, double u) {
  _dGece(c, 0.72, time, yildiz: 20);
  _dDag(c, const Offset(250, 96), 560, 350, 0.40, tohum: 14);
  _dDag(c, const Offset(590, 140), 460, 350, 0.42, tohum: 15);
  _gSis(c, 230, 352, 0.6);
  // Büyük ejder yüksekten, Küçük ejder alçaktan dalar.
  final k1 = _span(u, 1.0, 1.46), k2 = _span(u, 1.28, 1.92);
  Offset y1(double t) =>
      Offset(980 - 1400 * t, 40 + 170 * math.sin(math.pi * t));
  if (k1 > 0 && k1 < 1) {
    final a = y1(k1), b = y1(k1 + 0.02);
    _yEjder(
      c,
      _yDalga(a, math.atan2(b.dy - a.dy, b.dx - a.dx), 460, 34, time * 5),
      24,
      _yKizilEjder,
      time,
      bas: 0.62,
      ag: 0.35 + 0.5 * _span(u, 1.16, 1.22),
      kanat: 1,
      cirpis: time * 6,
    );
  }
  _dKarYer(c, _yKar, koyu: 0.42);
  // Sürü ve deve kaçışır.
  final kac = _span(u, 1.10, 1.96);
  for (var i = 0; i < 7; i++) {
    final x = 330 - i * 36 - 420 * kac * (0.9 + 0.1 * (i % 3));
    final z = 7 * (math.sin(time * 9 + i * 1.3)).abs() * (kac > 0 ? 1 : 0);
    _dKoyun(c, Offset(x, _yKar(x) + 3 - z), 1.15, time * 3 + i, sol: true);
  }
  final dx = 560 - 330 * kac;
  _yDeve(
    c,
    Offset(dx, _yKar(dx) + 4),
    116,
    time * 1.6,
    sol: true,
    yol: 560 - dx + 460 * kac,
    palan: 0.10 * kac,
  );
  if (k2 > 0) {
    Offset y2(double t) =>
        Offset(1080 - 640 * t, 60 + 190 * _gEase(math.min(1, t * 1.2)));
    final a = y2(k2);
    _yEjder(
      c,
      _yDalga(a, math.pi - 0.42 + 0.30 * _gEase(k2), 520, 30, time * 3.4),
      30,
      _yYesilEjder,
      time,
      bas: 0.86,
      ag: 0.25 + 0.75 * _gEase(_span(u, 1.62, 1.80)),
      kanat: 1,
      cirpis: time * 4.4,
    );
  }
  _dKar(c, time, 0.65, 0.7, n: 40);
}

/// "Bir derviş tepeye çıktı, ellerini açıp dua etti. Ardından kar başladı."
void _yDua(Canvas c, double time, double u) {
  final kar = _span(u, 2.36, 2.7);
  _dGece(c, 0.88, time, yildiz: (30 * (1 - kar)).round());
  _dDag(c, const Offset(620, 120), 560, 352, 0.42, tohum: 14);
  // Ufukta dönüp duran iki ejder: kar indikçe ağırlaşırlar.
  final ag = 1 - 0.8 * kar;
  for (final (i, r) in const [(0, _yKizilEjder), (1, _yYesilEjder)]) {
    final q =
        0.7 * math.sin(time * 0.35 * ag + i * 2.6) + (i == 0 ? 0.4 : -0.2);
    final a = Offset(
      560 + i * 96 + 60 * math.sin(q),
      108 + i * 74 + 70 * kar + 16 * math.cos(q * 2),
    );
    _katman2(
      c,
      0.82,
      () => _yEjder(
        c,
        _yDalga(
          a,
          math.pi + 0.25 * math.sin(q),
          250,
          22,
          time * 3 * ag,
          kiv: 1.3,
        ),
        13,
        r,
        time,
        bas: 0.36,
        ag: 0.5 * (1 - kar),
        kanat: 1,
        cirpis: time * 5 * ag,
        kar: 0.8 * kar,
      ),
    );
  }
  _gSis(c, 220, 352, 0.6);
  double tepe(double x) =>
      352 -
      118 * math.exp(-math.pow((x - 250) / 130, 2).toDouble()) +
      3 * math.sin(x / 23);
  _dKarYer(c, tepe, koyu: 0.4);
  // Duanın ışığı göğe yükselir.
  final dua = _gEase(_span(u, 2.16, 2.32));
  const m = Offset(262, 130);
  c.drawPath(
    Path()
      ..moveTo(230, 170)
      ..lineTo(150, -40)
      ..lineTo(390, -40)
      ..lineTo(298, 170)
      ..close(),
    Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16)
      ..shader = ui.Gradient.linear(
        const Offset(0, 180),
        const Offset(0, -40),
        [
          const Color(0xFFFFF0C8).withValues(alpha: 0.62 * dua),
          const Color(0xFFFFF0C8).withValues(alpha: 0.12 * dua),
        ],
      ),
  );
  for (var i = 0; i < 24; i++) {
    final k = (time * 0.24 + i / 24) % 1;
    c.drawCircle(
      m + Offset((i * 37 % 60 - 30) * (0.6 + 1.6 * k), 40 - 210 * k),
      2.2 * (1 - k) + 0.6,
      _hole(0.9 * dua * math.sin(math.pi * k)),
    );
  }
  // Derviş: çıkar, durur, ellerini açar.
  final cik = _span(u, 2.02, 2.16);
  final x = _agLerp(120, 250, cik);
  final ad = _DeriPose.yuru((x - 120) * 100 / 146, 0.8, guc01: cik < 1 ? 1 : 0);
  const el = _DeriPose(
    egim: -0.05,
    bas: -0.26,
    omuzOn: 1.15,
    dirsekOn: 1.05,
    omuzArka: 0.95,
    dirsekArka: 1.15,
  );
  final p = ad.lerp(el, dua);
  _Deri.ciz(c, Offset(x, tepe(x) + 3), 146, _dDervis, p, nur: 0.25);
  _dKar(c, time, 0, kar, n: 90);
  _dKar(c, time + 31, 0, kar * _span(u, 2.6, 2.9), n: 90);
}

/// "Fırtına onların nefesi, sis onların uykusudur."
void _yUyku(Canvas c, double time, double u) {
  final uyu = _gEase(_span(u, 3.04, 3.30));
  final ort = _gEase(_span(u, 3.14, 3.56));
  _dGece(c, 0.8, time, yildiz: 14);
  _gSis(c, 180, 352, 0.7);
  final nef = math.sin(time * 1.15);
  // Kıvrılıp yatmış iki kardeş; üstlerini kar örter.
  List<Offset> yat(Offset o, double w, double h, bool sol) => [
    for (var i = 0; i < 52; i++)
      () {
        final t = i / 51;
        final y = sol ? -1.0 : 1.0;
        return o +
            Offset(
              y * w * (0.52 - 1.06 * t),
              -h *
                      (math.pow(
                        math.sin(math.pi * math.min(1, t * 1.08)),
                        0.8,
                      )) *
                      (0.74 + 0.26 * math.sin(t * 9.6)) -
                  (2 + 2 * nef) * math.sin(math.pi * t),
            );
      }(),
  ];
  // Dağa dönüşleri: sırtlarının üstünde doruklar kabarır.
  if (ort > 0.25) {
    final d = _gEase((ort - 0.25) / 0.75);
    c.save();
    c.translate(0, 190 * (1 - d));
    _katman2(c, d, () {
      _dDag(c, const Offset(250, 52), 560, 352, 0.06, tohum: 16, kar: 0.7);
      _dDag(c, const Offset(590, 112), 430, 352, 0.10, tohum: 17, kar: 0.7);
    });
    c.restore();
  }
  for (final (o, w, h, kal, r, sol, b) in const [
    (Offset(312, 344), 292.0, 50.0, 40.0, _yKizilEjder, false, 0.66),
    (Offset(566, 346), 214.0, 34.0, 28.0, _yYesilEjder, true, 0.50),
  ]) {
    final gor = 1 - _gEase(_span(u, 3.44, 3.60));
    if (gor <= 0) continue;
    _katman2(
      c,
      gor,
      () => _yEjder(
        c,
        yat(o, w, h, sol),
        kal,
        r,
        time * 0.3,
        bas: b,
        goz: 1 - uyu,
        kar: ort,
      ),
    );
  }
  _dKarYer(c, (x) => _yKar(x) - 8 - 6 * ort, koyu: 0.36);
  // Nefesleri: fırtına; uykuları: sis.
  final fir = _span(u, 3.58, 3.66);
  if (fir > 0) {
    for (final (o, y) in const [
      (Offset(118, 300), -1.0),
      (Offset(704, 306), 1.0),
    ]) {
      for (var i = 0; i < 12; i++) {
        final k = (time * 0.34 + i / 12) % 1;
        final r = 26 + 80 * k;
        final m =
            o +
            Offset(y * 170 * k, -56 * k * k + 14 * math.sin(i * 2.0 + time));
        c.drawCircle(
          m,
          r,
          Paint()
            ..shader = ui.Gradient.radial(m, r, [
              const Color(0xFFE2AC6A)
                  .withValues(alpha: 0.42 * fir * (1 - k) * math.min(1, k * 6)),
              const Color(0x00E2AC6A),
            ]),
        );
      }
    }
    // Dağın yüzünde kapalı gözler seçilir.
    for (final (o, s) in const [
      (Offset(176, 262), 1.0),
      (Offset(640, 276), 0.8),
    ]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx - 26 * s, o.dy)
          ..quadraticBezierTo(o.dx, o.dy + 15 * s, o.dx + 26 * s, o.dy - 3),
        _stroke(
          Paint()
            ..color = const Color(0xFF3A2014).withValues(alpha: 0.75 * fir),
          3.4 * s,
        ),
      );
    }
    _dKar(c, time, 0.6 + 0.4 * fir, fir, n: 60);
  }
  _dKar(c, time, 0, 1 - 0.6 * fir, n: 90);
}

/// "Önünde tek yol vardı: ejderin sırtından aşağı kaymak."
void _yKayis(Canvas c, double time, double u) {
  final kay = _span(u, 4.60, 4.99);
  double sirt(double x) =>
      168 +
      0.30 * (x - 120) +
      26 * math.sin((x - 40) / 105) * math.exp(-x / 900);
  _dGece(c, 0.72, time, yildiz: 24);
  _gKamera(c, 1 + 0.10 * kay, Offset(220 + 300 * kay, 230), () {
    _dDag(c, const Offset(610, 74), 620, 420, 0.34, tohum: 18, sag: 0.5);
    // Karşı yamaçtan inen kervan.
    final yol = 90 * _span(u, 4, 5);
    _yKervan(
      c,
      560 + yol,
      0.30,
      time,
      yol,
      (x) => 214 + 0.24 * (x - 480),
      deve: 3,
      kurt: true,
    );
    _gSis(c, 236, 420, 0.75);
    // Ejderin sırtı: karın altından çıkan dikenler.
    c.drawPicture(
      _sakli('ejder sirti', (c) {
        for (var i = 0; i < 17; i++) {
          final x = 20.0 + i * 50;
          final y = sirt(x) + 6;
          final h = 40.0 - (i - 6).abs() * 1.6;
          final p = Path()
            ..moveTo(x - 15, y + 12)
            ..quadraticBezierTo(x - 8, y - h * 0.5, x - 16, y - h)
            ..quadraticBezierTo(x + 8, y - h * 0.5, x + 17, y + 16)
            ..close();
          c.drawPath(
            p,
            Paint()
              ..shader = ui.Gradient.linear(
                Offset(x, y - h),
                Offset(x, y + 8),
                const [Color(0xFFDCA260), Color(0xFF7A5642)],
              ),
          );
          c.drawPath(p, _tCizgi(1.3, 0.6));
        }
      }),
    );
    _dKarYer(c, (x) => sirt(x) + 6, koyu: 0.3);
    // Karın altından seçilen pullar.
    for (var i = 0; i < 26; i++) {
      final x = 10.0 + (i * 97 % 780), y = sirt(x) + 34 + (i * 41 % 110);
      c.drawArc(
        Rect.fromLTWH(x, y, 30, 24),
        0.3,
        2.5,
        false,
        _stroke(Paint()..color = const Color(0x5A5A3420), 1.5),
      );
    }
    final yur = _span(u, 4.04, 4.36);
    final x = _agLerp(-20, 176, yur) + 640 * kay * kay;
    final o = Offset(x, sirt(x) + 8);
    final eg = math.atan((sirt(x + 8) - sirt(x - 8)) / 16);
    final bin = _gEase(_span(u, 4.44, 4.54));
    // Kızak.
    if (bin > 0) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(eg);
      _katman2(c, bin, () {
        _Deri(c, 1, 0.15)
          .._deri(
            Path()
              ..moveTo(-34, -12)
              ..lineTo(26, -12)
              ..quadraticBezierTo(42, -12, 45, -25)
              ..lineTo(50, -23)
              ..quadraticBezierTo(47, -4, 27, -5)
              ..lineTo(-34, -5)
              ..close(),
            const Color(0xFFA0622C),
          )
          .._deri(
            Path()..addRect(const Rect.fromLTRB(-34, -2, 36, 1.6)),
            const Color(0xFFB8A48C),
            kontur: 0.8,
          );
      });
      c.restore();
    }
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(eg * bin);
    PerdeSaye.riding = kay > 0;
    _agSaye(c, Offset(-2, -11 * bin), 1.6, time, 1, kneel: bin * 0.8);
    PerdeSaye.riding = false;
    c.restore();
    if (kay > 0) {
      for (var i = 0; i < 16; i++) {
        final k = (time * 1.9 + i / 16) % 1;
        c.drawCircle(
          o + Offset(-24 - 86 * k, -4 - 40 * k * (0.4 + (i % 4) * 0.2)),
          3 + 9 * k,
          Paint()
            ..color = const Color(0xFFFFF6E4)
                .withValues(alpha: 0.75 * (1 - k) * math.min(1, kay * 5)),
        );
      }
    }
  });
  _dKar(c, time, kay > 0 ? 0.9 : 0, 0.8, n: 46);
}

// ===================================================================== çığ

/// Dağın içindeki ejder başı ve önündeki Kandilciler.
void _yUyuyanDag(Canvas c, double time, double u) {
  // Kalbinin atışı (davulla aynı anda): 0,625 sn'de bir.
  final v = ((time - 0.0625) / 0.625) % 1;
  final at = math.exp(-v * 6) * _span(u, 1.0, 1.04) * (1 - _span(u, 2.10, 2.2));
  final nefes =
      _gEase(_span(u, 2.06, 2.36)) * (1 - _gEase(_span(u, 2.90, 2.99)));
  final goz = _gEase(_span(u, 2.72, 2.80));
  final uyku = 0.5 + 0.5 * math.sin(time * 0.95);
  _dGece(c, 0.8, time, yildiz: 24);
  c.save();
  final sars = 2.4 * _span(u, 2.70, 2.74) * (1 - 0.5 * _span(u, 2.9, 3));
  c.translate(sars * math.sin(time * 41), sars * math.cos(time * 37));
  _gKamera(c, 1 + 0.08 * _span(u, 1.9, 2.9), const Offset(520, 190), () {
    // Boynu ve gövdesi dağın sırtı.
    _dDag(
      c,
      const Offset(640, 26 - 0),
      720,
      360,
      0.10,
      tohum: 19,
      kar: 0.62,
      sag: 0.5,
    );
    final sis = 6.0 * nefes + 2.5 * uyku;
    c.save();
    c.translate(608, 218 - sis * 0.5);
    c.scale(1.52 + 0.012 * at + 0.03 * nefes);
    c.rotate(0.07 - 0.03 * nefes);
    _yEjderBas(
      c,
      const (Color(0xFF3E2414), Color(0xFFB09A84), Color(0xFF4A2C18)),
      time * 0.35,
      goz: goz,
      ag: 0.05 * uyku + 0.10 * nefes + 0.25 * goz * _span(u, 2.8, 2.95),
      kar: 1,
    );
    c.restore();
    // Kalp: göğsünden yayılan solgun halka.
    if (at > 0.02) {
      const m = Offset(700, 262);
      c.drawCircle(m, 60 + 190 * v, _stroke(_hole(0.40 * at), 3));
      for (var i = 0; i < 9; i++) {
        c.drawCircle(
          Offset(430 + i * 37.0, 116 + (i * 47 % 60) + 60 * v),
          2.4,
          Paint()..color = const Color(0xFFFFF4E0).withValues(alpha: at),
        );
      }
    }
    // Uykuda burnundan süzülen buhar; nefes alınca kar içine çekilir.
    const bur = Offset(396, 190);
    if (nefes < 0.5) {
      for (var i = 0; i < 7; i++) {
        final k = (time * 0.30 + i / 7) % 1;
        c.drawCircle(
          bur + Offset(-90 * k, 8 + 12 * math.sin(k * 5 + i) - 12 * k),
          7 + 22 * k,
          Paint()
            ..color = const Color(0xFFFFF6E8)
                .withValues(alpha: 0.32 * (1 - k) * (1 - nefes * 2)),
        );
      }
    }
    if (nefes > 0) {
      for (var i = 0; i < 44; i++) {
        final k = (time * 0.85 + i * 0.6180339) % 1;
        final q = 2.2 + (i * 1.7 % 2.4);
        final r = 330 * (1 - k * k);
        final o = bur + Offset(math.cos(q) * r, math.sin(q) * r * 0.75);
        final o2 = Offset.lerp(o, bur, 0.09)!;
        c.drawLine(
          o,
          o2,
          _stroke(_hole(0.8 * nefes * math.min(1, k * 4)), 1.2 + (i % 3) * 0.6),
        );
      }
    }
  });
  _dKarYer(c, _yKar, koyu: 0.42);
  // Üç Kandilci: gelir, fenerlerini burnuna tutar; göz açılınca ürker.
  final gel = _gEase(_span(u, 0.04, 0.46));
  final urk = _gEase(_span(u, 2.74, 2.86));
  for (var i = 2; i >= 0; i--) {
    final x = -150 + i * 78 + (300 + i * 14) * gel - 46 * urk;
    const s = 2.35;
    final sal = 0.055 * math.sin(time * 1.6 + 0.3 * i * 9);
    final d =
        (guardLampArt(0, 0, 0, 0, sal, illustrated: true) - guardArtFeet) *
        (guardArtScale * s);
    final kal = _gEase(_span(u, 0.50 + i * 0.05, 0.64 + i * 0.05));
    // Fenerden dağın burnuna uzanan ışık.
    if (kal > 0) {
      final l = Offset(x + d.dx, _yKar(x) + 3 + d.dy);
      c.drawPath(
        Path()
          ..moveTo(l.dx, l.dy - 5)
          ..lineTo(404, 150)
          ..lineTo(404, 226)
          ..lineTo(l.dx, l.dy + 5)
          ..close(),
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
          ..shader = ui.Gradient.linear(l, const Offset(404, 188), [
            Cartoon.danger.withValues(alpha: 0.42 * kal),
            Cartoon.danger.withValues(alpha: 0.10 * kal),
          ]),
      );
    }
    _tKandilci(
      c,
      Offset(x, _yKar(x) + 3),
      s,
      time,
      gel < 1
          ? x / s / illustratedGuardStride(0)
          : (x + 46 * urk) / s / illustratedGuardStride(0),
      yuru: 1 - _span(u, 0.42, 0.50),
      isik: 1 + 0.8 * kal,
    );
  }
  c.restore();
  // Önde, kayanın ardında Sâye.
  final sk = _gEase(_span(u, 0.96, 1.12));
  if (sk > 0) {
    c.save();
    c.translate(-60 * (1 - sk), 30 * (1 - sk));
    _agSaye(
      c,
      Offset(66, 372 + 1.2 * at),
      1.8,
      time,
      sk,
      kneel: 1,
      jar: 0.55 + 0.45 * at,
    );
    final kaya = Path()
      ..moveTo(76, 460)
      ..lineTo(84, 352)
      ..lineTo(104, 330)
      ..lineTo(134, 322)
      ..lineTo(166, 340)
      ..lineTo(182, 380)
      ..lineTo(190, 460)
      ..close();
    c.drawPath(kaya, _tTas(320, 420, koyu: 0.55));
    c.drawPath(kaya, _tCizgi(2));
    c.drawPath(
      Path()
        ..moveTo(84, 352)
        ..lineTo(104, 330)
        ..lineTo(134, 322)
        ..lineTo(166, 340)
        ..quadraticBezierTo(150, 340, 138, 334)
        ..quadraticBezierTo(116, 336, 104, 346)
        ..close(),
      Paint()..color = const Color(0xFFDCA260),
    );
    c.restore();
  }
  _dKar(c, time, 0, 0.7 * (1 - nefes * 0.7), n: 40);
}

/// Kabaran kar tozu: kıvrımlı, ışıklı bir öbek.
void _yToz(Canvas c, Offset o, double r, double don, double a) {
  if (a <= 0.02 || r < 1) return;
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(don);
  c.scale(r / 50);
  final p = _sakli('kar tozu', (c) {
    final y = Path();
    for (var i = 0; i < 9; i++) {
      final q = i / 9 * 2 * math.pi;
      y.addOval(
        Rect.fromCircle(
          center: Offset(math.cos(q) * 28, math.sin(q) * 28),
          radius: 19.0 + (i * 7 % 5),
        ),
      );
    }
    y.addOval(Rect.fromCircle(center: Offset.zero, radius: 34));
    c.drawPath(
      y,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(-10, -16),
          62,
          const [Color(0xFFFFFCF2), Color(0xFFD09A5C), Color(0xFFB8947A)],
          const [0, 0.55, 1],
        ),
    );
    for (var i = 0; i < 5; i++) {
      final q = i * 1.26;
      c.drawArc(
        Rect.fromCircle(
          center: Offset(math.cos(q) * 22, math.sin(q) * 22),
          radius: 13,
        ),
        q,
        3.4,
        false,
        _stroke(Paint()..color = const Color(0x779A7456), 1.6),
      );
    }
  });
  if (a < 0.99) {
    c.saveLayer(
      const Rect.fromLTRB(-60, -60, 60, 60),
      Paint()..color = Color.fromRGBO(0, 0, 0, a),
    );
    c.drawPicture(p);
    c.restore();
  } else {
    c.drawPicture(p);
  }
  c.restore();
}

/// "Ve kar aktı."
void _yCigAkar(Canvas c, double time, double u) {
  final k = _span(u, 3.02, 3.86);
  final sars = 5 * _span(u, 3.0, 3.04) * (1 - 0.6 * _span(u, 3.5, 3.95));
  double yam(double x) =>
      344 - 0.40 * math.max(0, x - 210) + 3 * math.sin(x / 31);
  _dGece(c, 0.72, time, yildiz: 16);
  c.save();
  c.translate(sars * math.sin(time * 47), 0.7 * sars * math.cos(time * 41));
  _dDag(c, const Offset(150, 150), 480, 350, 0.40, tohum: 20);
  // Yamaç, tepesinde uyanan ejder.
  c.save();
  c.translate(690, 76);
  c.scale(0.86);
  c.rotate(-0.12 - 0.10 * _span(u, 3.0, 3.1));
  _yEjderBas(
    c,
    const (Color(0xFF3E2414), Color(0xFFB09A84), Color(0xFF4A2C18)),
    time,
    ag: 0.95 * _gEase(_span(u, 3.0, 3.06)),
    kar: 0.75,
  );
  c.restore();
  _dKarYer(c, yam, koyu: 0.32);
  // Kaçan Kandilciler: kar önüne katar.
  final on = 700 - 830 * k; // çığın burnu
  for (var i = 0; i < 3; i++) {
    final kos = _span(u, 3.05, 3.9);
    final x0 = 300 - i * 74 - 190 * kos;
    final al = on < x0 + 24;
    final t = al ? _span(u, 3.0, 4.0) : 0.0;
    final x = al ? x0 - 40 : x0;
    c.save();
    if (al) {
      c.translate(x, yam(x) - 40 - 26 * math.sin(time * 5 + i));
      c.rotate(-0.8 * t - 0.5 * math.sin(time * 4 + i));
      c.translate(-x, -yam(x) + 40);
    }
    _tKandilci(
      c,
      Offset(x, yam(x) + 3),
      2.1,
      time,
      -x / 2.1 / illustratedGuardStride(0),
      sol: true,
      yuru: 1,
    );
    c.restore();
  }
  // Akan kütle: arkadan öne üç kat.
  if (k > 0) {
    final kutle = Path()..moveTo(on + 30, yam(on + 30) + 30);
    for (var x = on + 30; x <= 860; x += 12) {
      final d = x - on;
      kutle.lineTo(
        x,
        yam(x) -
            math.min(1, d / 170) *
                (58 +
                    14 * math.sin(x / 34 + time * 7) +
                    8 * math.sin(x / 15 - time * 9)),
      );
    }
    for (var x = 860.0; x >= on + 30; x -= 12) {
      kutle.lineTo(x, yam(x) + 14 + 5 * math.sin(x / 19));
    }
    kutle.close();
    c.drawPath(
      kutle,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 60),
          const Offset(0, 400),
          const [Color(0xFFFFF8EA), Color(0xFFBE9A7C)],
        ),
    );
    for (var kat = 0; kat < 3; kat++) {
      for (var i = 0; i < 20; i++) {
        final q = (time * (0.9 + 0.25 * kat) + i * 0.6180339) % 1;
        final d = i * 44.0 + 26 * kat - 60 * q;
        final x = on + d;
        if (x > 880 || x < -90) continue;
        final r =
            (26 + (i * 17 % 22) + 12 * kat) *
            (0.7 + 0.5 * math.min(1, d.abs() / 200));
        _yToz(
          c,
          Offset(
            x,
            yam(x) -
                24 -
                62 * math.sin(math.pi * q) * (1.1 - 0.3 * kat) +
                16 * kat,
          ),
          r,
          -time * 2.2 + i,
          math.min(1, math.sin(math.pi * q) * 2.4),
        );
      }
    }
    // Sıçrayan kar ve taş.
    for (var i = 0; i < 36; i++) {
      final q = (time * 1.25 + i * 0.137) % 1;
      c.drawCircle(
        Offset(
          on + 40 + (i * 53 % 260) - 130 * q,
          yam(on + 40) -
              60 -
              120 * math.sin(math.pi * q) * (0.4 + (i % 5) * 0.15),
        ),
        1.6 + (i % 4),
        Paint()
          ..color =
              (i % 5 == 0 ? const Color(0xFF7A5642) : const Color(0xFFFFFAEE))
                  .withValues(alpha: 1 - q),
      );
    }
  }
  c.restore();
  // Sonunda perdeyi beyaz toz kaplar.
  final ort = _gEase(_span(u, 3.72, 3.94));
  if (ort > 0) {
    for (var i = 0; i < 22; i++) {
      _yToz(
        c,
        Offset(
          -40 + (i * 157 % 860),
          420 - (i * 71 % 400) * ort + 60 * (1 - ort),
        ),
        90.0 + (i * 23 % 50),
        time * 0.5 + i,
        ort * 0.92,
      );
    }
  }
}

/// "Beyazlığın önünde gök yeleli kurt koşuyordu… 'Ardımdan gel!'"
void _yArdimdanGel(Canvas c, double time, double u) {
  final yol = 1500 * _span(u, 4, 5);
  double egim(double x) => _yKar(x) + 6;
  _dGece(c, 0.72, time, yildiz: 18);
  c.save();
  c.translate(-(yol * 0.10), 0);
  _dDag(c, const Offset(240, 104), 560, 350, 0.40, tohum: 21);
  _dDag(c, const Offset(640, 140), 520, 350, 0.42, tohum: 22);
  _dDag(c, const Offset(980, 90), 600, 350, 0.40, tohum: 23);
  c.restore();
  _gSis(c, 230, 352, 0.7);
  c.save();
  c.translate(-yol, 0);
  _dKarYer2(c, yol, koyu: 0.34);
  // Yanlarından geçen çamlar.
  for (var i = (yol / 210).floor() - 1; i * 210 < yol + 900; i++) {
    final x = i * 210.0 + (i * 37 % 60);
    _yCam(c, Offset(x, _yKar(x) + 4), 110.0 + (i * 53 % 60));
  }
  c.restore();
  double yer(double x) => egim(x + yol);
  // Kurt: önde koşar, bir an dönüp bakar.
  final bak = _gEase(_span(u, 4.34, 4.40)) * (1 - _gEase(_span(u, 4.60, 4.66)));
  final kx = 560 - 40 * bak + 16 * math.sin(time * 0.9);
  final h = Offset(kx, yer(kx) - 70);
  c.drawCircle(
    h,
    170,
    Paint()
      ..shader = ui.Gradient.radial(h, 170, [
        const Color(0xFFBFE0FF).withValues(alpha: 0.40),
        const Color(0x00BFE0FF),
      ]),
  );
  _yKurt(c, Offset(kx, yer(kx)), 156, time, kos: 1, bak: bak);
  for (var i = 0; i < 14; i++) {
    final k = (time * 1.8 + i / 14) % 1;
    for (final x in [kx - 40, 300.0]) {
      c.drawCircle(
        Offset(
          x - 90 * k,
          yer(x) - 26 * math.sin(math.pi * k) * (0.5 + i % 3 * 0.3),
        ),
        2.6 + 5 * k,
        Paint()
          ..color = const Color(0xFFFFF8EA).withValues(alpha: 0.75 * (1 - k)),
      );
    }
  }
  // Sâye kızağıyla ardında.
  final sx = 296 + 26 * _span(u, 4.4, 4.7) + 6 * math.sin(time * 1.7);
  final o = Offset(sx, yer(sx) + 1 - 3 * (math.sin(time * 6)).abs());
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(0.05 * math.sin(time * 5));
  _Deri(c, 1, 0.15)
    .._deri(
      Path()
        ..moveTo(-34, -12)
        ..lineTo(26, -12)
        ..quadraticBezierTo(42, -12, 45, -25)
        ..lineTo(50, -23)
        ..quadraticBezierTo(47, -4, 27, -5)
        ..lineTo(-34, -5)
        ..close(),
      const Color(0xFFA0622C),
    )
    .._deri(
      Path()..addRect(const Rect.fromLTRB(-34, -2, 36, 1.6)),
      const Color(0xFFB8A48C),
      kontur: 0.8,
    );
  PerdeSaye.riding = true;
  _agSaye(c, const Offset(-2, -11), 1.65, time, 1, kneel: 0.8);
  PerdeSaye.riding = false;
  c.restore();
  // Arkadan bastıran çığ duvarı.
  for (var kat = 0; kat < 2; kat++) {
    for (var i = 0; i < 17; i++) {
      final q = (time * (1.0 + 0.3 * kat) + i * 0.6180339) % 1;
      final y = 384 - i * 25.0;
      final x =
          118 -
          0.00125 * (y - 250) * (y - 250) +
          34 * math.sin(q * 2 * math.pi) -
          40 * kat;
      _yToz(c, Offset(x, y), 58.0 + (i * 19 % 30), time * 2.4 + i, 1);
    }
  }
  c.drawRect(
    const Rect.fromLTRB(-80, -60, 46, 460),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-20, 0),
        const Offset(46, 0),
        const [Color(0xFFDCA260), Color(0x00DCA260)],
      ),
  );
  _dKar(c, time, 1, 0.95, n: 60);
}

/// Karlı çam.
void _yCam(Canvas c, Offset dip, double h) {
  c.save();
  c.translate(dip.dx, dip.dy);
  c.scale(h / 100);
  c.drawPicture(
    _sakli('karli cam', (c) {
      final el = _Deri(c, 1);
      el._deri(
        Path()..addRect(const Rect.fromLTRB(-4, -20, 4, 4)),
        const Color(0xFF6A4024),
      );
      for (var i = 0; i < 4; i++) {
        final y = -12.0 - i * 22, w = 34.0 - i * 7;
        final p = Path()
          ..moveTo(-w, y)
          ..quadraticBezierTo(-w * 0.4, y - 12, 0, y - 36)
          ..quadraticBezierTo(w * 0.4, y - 12, w, y)
          ..quadraticBezierTo(w * 0.5, y - 5, 0, y + 1)
          ..quadraticBezierTo(-w * 0.5, y - 5, -w, y)
          ..close();
        el._deri(p, const Color(0xFF3E5E48));
        c.drawPath(
          Path()
            ..moveTo(-w * 0.8, y - 3)
            ..quadraticBezierTo(-w * 0.34, y - 14, 0, y - 36)
            ..quadraticBezierTo(w * 0.16, y - 20, w * 0.28, y - 13)
            ..quadraticBezierTo(-w * 0.1, y - 13, -w * 0.8, y - 3)
            ..close(),
          Paint()..color = const Color(0xFFDCA260),
        );
      }
    }),
  );
  c.restore();
}
