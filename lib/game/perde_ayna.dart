part of 'perde.dart';

// Ayna perdesi: Kaf'ın aynası, çobanların ateşi, Hakob'un masalı, tipi ve
// Ayaz Ata, sonra ikinci perdenin dağı.

const _dCobanGenc = _DeriLook(
  kaftan: Color(0xFF8A5A2C),
  astar: Color(0xFFB4452A),
  salvar: Color(0xFF3F5A3A),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFFB08850),
  pelerin: Color(0xFFA88A60),
);
const _dCobanYasli = _DeriLook(
  kaftan: Color(0xFF4A6A5A),
  astar: Color(0xFFD9A441),
  salvar: Color(0xFF6A3A24),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFF7A4A28),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFE0D0B4),
  pelerin: Color(0xFFC0A47A),
);
const _dKesis = _DeriLook(
  kaftan: Color(0xFF4A3A4E),
  astar: Color(0xFF7A5A3A),
  salvar: Color(0xFF3A2A2A),
  kusak: Color(0xFFB89A60),
  baslik: _DBaslik.kulah,
  baslikRenk: Color(0xFF3E3040),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFB8A890),
  uzun: true,
);
const _dMelek = _DeriLook(
  kaftan: Color(0xFFF4E4C0),
  astar: Color(0xFFE8B860),
  salvar: Color(0xFFE0C898),
  kusak: Color(0xFFE0A848),
  cizme: Color(0xFFD8A860),
  baslik: _DBaslik.acik,
  sakal: _DSakal.yok,
  sakalRenk: Color(0xFFC88A40),
  uzun: true,
  genis: 0.94,
);
const _dAyaz = _DeriLook(
  kaftan: Color(0xFFA8C0C8),
  astar: Color(0xFFE8F0EC),
  salvar: Color(0xFF7A98A4),
  kusak: Color(0xFFE8F4F4),
  cizme: Color(0xFF6A8894),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFFD8E6E8),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFFFFFFF),
  pelerin: Color(0xFF88A8B4),
  uzun: true,
  genis: 1.25,
);

/// Birkaç satır süren sahnenin belirip sönmesi.
double _dA(double u, double k0, double k1) =>
    _span(u, k0, k0 + 0.09) * (1 - _span(u, k1 - 0.06, k1));

void _aynaPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  void sahne(double k0, double k1, void Function() ciz) {
    final a = _dA(u, k0, k1);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, 3, () => _dAynaOnu(c, time, u));
  sahne(3, 5, () => _dAtesBasi(c, time, u));
  sahne(5, 6, () => _dTipiYolu(c, time, u));
  sahne(6, 99, () => _dAgri(c, time, u));
}

// ---------------------------------------------------------------- dağlar

/// Karlı dağ: kırık sırtlar, gölgeli ve aydınlık yüz, oyma damarlar.
void _dDag(
  Canvas c,
  Offset tepe,
  double w,
  double dip,
  double uzak, {
  int tohum = 0,
  double kar = 0.42,
  double sag = 0.5,
}) => c.drawPicture(
  _sakli(
    'dag ${tepe.dx} ${tepe.dy} $w $dip $uzak $tohum',
    (c) => _dDagCiz(c, tepe, w, dip, uzak, tohum, kar, sag),
  ),
);

void _dDagCiz(
  Canvas c,
  Offset tepe,
  double w,
  double dip,
  double uzak,
  int tohum,
  double kar,
  double sag,
) {
  double n(double x) => PerdePainter._noise1(x + tohum * 31.7) * 2 - 1;
  final boy = dip - tepe.dy;
  final sol = tepe.dx - w * (1 - sag), son = tepe.dx + w * sag;
  final sirt = <Offset>[];
  for (var i = 0; i <= 60; i++) {
    final x = sol + (son - sol) * i / 60;
    final t = x < tepe.dx
        ? (x - sol) / (tepe.dx - sol)
        : (son - x) / (son - tepe.dx);
    final h = math.pow(t, 1.12) * boy;
    final pay = math.min(1.0, (1 - t) * 6) * math.min(1.0, t * 5);
    sirt.add(
      Offset(
        x,
        dip - h - (n(i * 0.55) * 0.05 + n(i * 1.7) * 0.022) * boy * pay,
      ),
    );
  }
  final p = Path()..moveTo(sol, dip + 60);
  for (final o in sirt) {
    p.lineTo(o.dx, o.dy);
  }
  p
    ..lineTo(son, dip + 60)
    ..close();
  Color r(int v) => Color.lerp(Color(v), const Color(0xFFCB8E58), uzak)!;
  c.save();
  c.clipPath(p);
  c.drawRect(
    p.getBounds(),
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, tepe.dy), Offset(0, dip), [
        r(0xFF4E2A16),
        r(0xFF200F08),
      ]),
  );
  // Doruktan inen kırık sırt: sağı gölgede kalır.
  final omurga = <Offset>[tepe];
  for (var i = 1; i <= 9; i++) {
    final t = i / 9;
    omurga.add(
      Offset(
        tepe.dx + w * 0.05 * t + n(i * 2.3) * w * 0.05 * (0.4 + t),
        tepe.dy + (boy + 60) * t,
      ),
    );
  }
  final golge = Path()..moveTo(tepe.dx, tepe.dy - 30);
  for (final o in omurga) {
    golge.lineTo(o.dx, o.dy);
  }
  golge
    ..lineTo(son + 40, dip + 60)
    ..lineTo(son + 40, tepe.dy - 30)
    ..close();
  c.drawPath(golge, Paint()..color = r(0xFF26120A).withValues(alpha: 0.40));
  // Kar: doruktan sarkan diller.
  final ks = tepe.dy + boy * kar;
  final ka = Path()..moveTo(sol, tepe.dy - 40);
  for (var i = 0; i <= 44; i++) {
    final x = sol + (son - sol) * i / 44;
    ka.lineTo(
      x,
      ks +
          (i.isEven ? 1 : -1) * boy * 0.055 +
          n(i * 0.9 + 5) * boy * 0.13 -
          (x - tepe.dx).abs() / w * boy * 0.5,
    );
  }
  ka
    ..lineTo(son, tepe.dy - 40)
    ..close();
  c.drawPath(
    ka,
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, tepe.dy), Offset(0, ks + 30), [
        Color.lerp(const Color(0xFFF0BE7C), const Color(0xFFE0A860), uzak)!,
        Color.lerp(const Color(0xFFB87840), const Color(0xFFC48A4C), uzak)!,
      ]),
  );
  c.save();
  c.clipPath(ka);
  c.drawPath(
    golge,
    Paint()..color = r(0xFF4A2412).withValues(alpha: 0.46 * (1 - uzak)),
  );
  c.restore();
  // Yan sırtlar: oyma.
  for (var i = 1; i < 9; i++) {
    final o = omurga[i];
    for (final y in const [-1.0, 1.0]) {
      final b = w * (0.05 + 0.028 * i);
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..lineTo(o.dx + y * b * 0.5, o.dy + boy * 0.055 + n(i + y) * 5)
          ..lineTo(o.dx + y * b, o.dy + boy * 0.16),
        _aOyma(0.26 * (1 - uzak * 0.6), 1),
      );
    }
  }
  c.restore();
  c.drawPath(p, _aOyma(0.42 * (1 - uzak * 0.7), 1.1));
}

/// Kar örtülü zemin: [y] üst kenar; rüzgârın yığdığı dalgalar.
void _dKarYer(Canvas c, double Function(double) y, {double koyu = 0}) {
  final p = Path()..moveTo(-60, 440);
  for (var x = -60.0; x <= 840; x += 10) {
    p.lineTo(x, y(x));
  }
  p
    ..lineTo(840, 440)
    ..close();
  c.drawPath(
    p,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, y(390) - 20),
        const Offset(0, 412),
        [
          Color.lerp(const Color(0xFF6E4022), const Color(0xFF42230F), koyu)!,
          Color.lerp(const Color(0xFF1E0E07), const Color(0xFF120805), koyu)!,
        ],
      ),
  );
  final kenar = Path()..moveTo(-60, y(-60) + 1.5);
  for (var x = -60.0; x <= 840; x += 10) {
    kenar.lineTo(x, y(x) + 1.5);
  }
  c.drawPath(kenar, _aOyma(0.75 - 0.35 * koyu, 3));
  c.save();
  c.clipPath(p);
  for (var j = 1; j < 6; j++) {
    for (var i = 0; i < 7; i++) {
      final x = -50 + i * 132.0 + j * 47 % 90;
      final yy = y(x) + j * 11.0;
      c.drawPath(
        Path()
          ..moveTo(x, yy)
          ..quadraticBezierTo(x + 34, yy - 7, x + 84, y(x + 84) + j * 11 + 1),
        _stroke(
          Paint()
            ..color = const Color(0xFFFFC27A)
                .withValues(alpha: 0.26 - 0.03 * j),
          1.1,
        ),
      );
    }
  }
  c.restore();
}

/// Kar ve tipi: [guc] 0 ağır ağır yağar, 1 yatay savrulur.
void _dKar(Canvas c, double time, double guc, double a, {int n = 60}) {
  for (var i = 0; i < n; i++) {
    final d = 0.4 + 0.6 * ((i * 37 % 100) / 100);
    final om = (0.10 + 0.05 * (i % 4) + 0.75 * guc * d);
    final k = (time * om + i * 0.6180339) % 1;
    final y0 = (i * 71 % 430) - 20.0;
    final Offset p;
    if (guc < 0.5) {
      p = Offset(
        (i * 97 % 860) - 40 + 14 * math.sin(time * 0.9 + i) - 60 * k,
        -20 + 440 * k,
      );
    } else {
      p = Offset(840 - 940 * k, y0 + 74 * k + 10 * math.sin(time * 2 + i));
    }
    final g = a * math.min(1, math.min(k, 1 - k) * 9);
    final renk = Paint()
      ..color = const Color(0xFFFFF8EA).withValues(alpha: 0.85 * g * d);
    if (guc < 0.5) {
      c.drawCircle(p, 0.9 + 1.7 * d, renk);
    } else {
      c.drawLine(
        p,
        p.translate(17 + 30 * d * guc, -3 - 2.4 * d),
        renk
          ..strokeWidth = 0.9 + 1.5 * d
          ..strokeCap = StrokeCap.round,
      );
    }
  }
}

/// Çatılmış odun ve üstünde alev; yere vuran ışık.
void _dAtes(Canvas c, Offset dip, double s, double time) {
  final h = dip.translate(0, -20 * s);
  c.drawCircle(
    h,
    150 * s,
    Paint()
      ..shader = ui.Gradient.radial(h, 150 * s, [
        const Color(0xFFFFB050)
            .withValues(alpha: 0.46 + 0.05 * PerdePainter._noise1(time * 5)),
        const Color(0x00FFB050),
      ]),
  );
  _aAlev(c, dip.translate(0, -5 * s), 0.95 * s, time, 1, 41);
  final el = _Deri(c, 1);
  for (final (x0, y0, x1, y1) in const [
    (-30.0, 2.0, 16.0, -9.0),
    (30.0, 2.0, -16.0, -9.0),
    (-24.0, 4.0, 26.0, 3.0),
  ]) {
    el._deri(
      el._uzuv(
        dip + Offset(x0, y0) * s,
        dip + Offset(x1, y1) * s,
        4.4 * s,
        3.8 * s,
      ),
      const Color(0xFF6A3A1E),
      kontur: 0.9,
    );
  }
  for (var i = 0; i < 9; i++) {
    final k = (time * 0.55 + i / 9) % 1;
    c.drawCircle(
      dip +
          Offset(
            16 * math.sin(i * 2.4 + time * 1.2) * k * s,
            (-30 - 92 * k) * s,
          ),
      1.5 * (1 - k) + 0.3,
      Paint()..color = const Color(0xFFFFC060).withValues(alpha: 0.9 * (1 - k)),
    );
  }
}

/// Asa: elden yere.
void _dAsa(Canvas c, Offset el, Offset dip, double s, {double ust = 46}) {
  final d = (el - dip) / math.max(0.01, (el - dip).distance);
  final t = el + d * ust * s;
  c.drawLine(dip, t, _stroke(Paint()..color = _Deri._kontur, 5.0 * s));
  c.drawLine(
    dip,
    t,
    _stroke(Paint()..color = const Color(0xFF7A4A24), 3.0 * s),
  );
}

// -------------------------------------------------------------- 0, 1, 2

const _dAynaM = Offset(492, 176);
const _dAynaRx = 78.0, _dAynaRy = 116.0;

double _dKafYer(double x) =>
    352 - 14 * math.exp(-math.pow((x - 480) / 190, 2).toDouble());

/// Yaldızlı çerçeve: rumi kıvrımlar, tepede altı kollu yıldız.
void _dCerceve(Canvas c) {
  const m = _dAynaM;
  final el = _Deri(c, 1);
  Rect e(double p) => Rect.fromCenter(
    center: m,
    width: 2 * (_dAynaRx + p),
    height: 2 * (_dAynaRy + p),
  );
  // Ayak: iki kıvrım ve kaide.
  for (final y in const [-1.0, 1.0]) {
    el._deri(
      Path()
        ..moveTo(m.dx + y * 6, m.dy + _dAynaRy + 8)
        ..cubicTo(
          m.dx + y * 34,
          m.dy + _dAynaRy + 6,
          m.dx + y * 52,
          m.dy + _dAynaRy + 24,
          m.dx + y * 62,
          m.dy + _dAynaRy + 48,
        )
        ..lineTo(m.dx + y * 40, m.dy + _dAynaRy + 48)
        ..cubicTo(
          m.dx + y * 34,
          m.dy + _dAynaRy + 32,
          m.dx + y * 20,
          m.dy + _dAynaRy + 24,
          m.dx + y * 2,
          m.dy + _dAynaRy + 24,
        )
        ..close(),
      const Color(0xFFC8862E),
    );
  }
  // Dilimli dış kenar.
  final dis = Path();
  for (var i = 0; i <= 200; i++) {
    final q = i / 200 * 2 * math.pi;
    final k = 17 + 3.4 * math.cos(q * 18).abs();
    final o =
        m + Offset(math.cos(q) * (_dAynaRx + k), math.sin(q) * (_dAynaRy + k));
    i == 0 ? dis.moveTo(o.dx, o.dy) : dis.lineTo(o.dx, o.dy);
  }
  final halka = Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(dis..close(), Offset.zero)
    ..addOval(e(0));
  el._deri(halka, const Color(0xFFD9A441), kontur: 1.6);
  c.drawOval(e(12.5), _stroke(Paint()..color = _Deri._kontur, 1));
  c.drawOval(e(3), _stroke(Paint()..color = _Deri._kontur, 1.2));
  for (var i = 0; i < 26; i++) {
    final q = i / 26 * 2 * math.pi;
    final o =
        m +
        Offset(math.cos(q) * (_dAynaRx + 7.6), math.sin(q) * (_dAynaRy + 7.6));
    if (i.isEven) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(q + math.pi / 2);
      el._lale(Offset.zero, 3.6);
      c.restore();
    } else {
      el._delik(o, 1.7);
    }
  }
  // Tepelik.
  final t = m.translate(0, -_dAynaRy - 18);
  el._deri(
    Path()
      ..moveTo(t.dx - 34, t.dy + 8)
      ..cubicTo(t.dx - 24, t.dy - 4, t.dx - 12, t.dy - 6, t.dx, t.dy - 26)
      ..cubicTo(t.dx + 12, t.dy - 6, t.dx + 24, t.dy - 4, t.dx + 34, t.dy + 8)
      ..quadraticBezierTo(t.dx, t.dy - 2, t.dx - 34, t.dy + 8)
      ..close(),
    const Color(0xFFC8862E),
  );
  _fPirilti(c, t.translate(0, -7), 7, 1);
}

/// "Meğer Simurg, otuz kuş demekmiş." "Sâye, gölge demekti." "Ustanı
/// doğuya, Ağrı Dağı'na götürüyorlar!"
void _dAynaOnu(Canvas c, double time, double u) {
  final kam = _span(u, 0.2, 2.9);
  final derin = _gEase(_span(u, 2.02, 2.22));
  _gKamera(c, 1 + 0.07 * kam, const Offset(440, 210), () {
    _kBulutlar(c, 80, 150, 0.03, time * 3, tohum: 13, ara: 2.3);
    _kDeniz(c, time, 322, hiz: 3, t: 8);
    c.drawPicture(
      _sakli('ayna yer', (c) {
        for (final (x, h, w, y) in const [
          (22.0, 118.0, 26.0, -8.0),
          (-14.0, 168.0, 34.0, -6.0),
          (58.0, 66.0, 20.0, 6.0),
          (676.0, 96.0, 24.0, 4.0),
          (724.0, 170.0, 34.0, 10.0),
          (770.0, 118.0, 28.0, 14.0),
          (636.0, 54.0, 18.0, -4.0),
        ]) {
          c.save();
          c.translate(0, 372);
          _fKristal(c, x, h, w, y, uzak: 0.12, isik: 0.4);
          c.restore();
        }
        final yer = Path()..moveTo(-60, 440);
        for (var x = -60.0; x <= 840; x += 10) {
          yer.lineTo(x, _dKafYer(x));
        }
        yer
          ..lineTo(840, 440)
          ..close();
        c.drawPath(
          yer,
          _aDeri(
            336,
            420,
            1,
            ust: const Color(0xFF2F6A52),
            alt: const Color(0xFF0A1E19),
          ),
        );
        c.save();
        c.clipPath(yer);
        for (var i = 0; i < 15; i++) {
          final x = -40 + i * 60.0;
          c.drawPath(
            Path()
              ..moveTo(x, 330)
              ..lineTo(x + 18 * (i.isEven ? 1 : -1), 366)
              ..lineTo(x + 40, 410),
            _stroke(
              Paint()..color = const Color(0xFFBFE8B8).withValues(alpha: 0.24),
              1,
            ),
          );
        }
        c.restore();
        final ust = Path()..moveTo(-60, _dKafYer(-60));
        for (var x = -50.0; x <= 840; x += 10) {
          ust.lineTo(x, _dKafYer(x));
        }
        c.drawPath(
          ust,
          _stroke(
            Paint()..color = const Color(0xFFD8F4C8).withValues(alpha: 0.65),
            1.5,
          ),
        );
      }),
    );
    // Aynanın ışığı.
    c.drawCircle(
      _dAynaM,
      210,
      Paint()
        ..shader = ui.Gradient.radial(_dAynaM, 210, [
          const Color(0xFFFFF4D0).withValues(alpha: 0.55 * (1 - 0.6 * derin)),
          const Color(0x00FFF4D0),
        ]),
    );
    final sx = _agLerp(112, 268, _span(u, 0.05, 0.75));
    final el = _span(u, 1.25, 1.42) * (1 - _span(u, 1.8, 1.95));
    // Sâye'yi önce kukla yürütür, aynadaki aynı duruşun kopyasıdır.
    _agSaye(c, Offset(sx, _dKafYer(sx) + 1), 1.9, time, 1, raise: el);
    _dCam(c, time, u, el, derin);
    c.drawPicture(_sakli('ayna cerceve', _dCerceve));
    // Otuz kuş: aynanın çevresinde döner, sağdaki kristallere konarlar.
    for (var i = 0; i < 32; i++) {
      // On ikisi çerçevenin üstüne, ötekiler kristal zemine konar.
      final ust = i < 12;
      final ca = -math.pi * (0.10 + 0.80 * (i / 11));
      final k = (i - 12) % 9, sira = (i - 12) ~/ 9;
      final kon = ust
          ? _dAynaM +
                Offset(
                  math.cos(ca) * (_dAynaRx + 19),
                  math.sin(ca) * (_dAynaRy + 19) + 1,
                )
          : Offset(
              572.0 + k * 25 + sira * 12,
              _dKafYer(572.0 + k * 25) + 5 + sira * 17,
            );
      if (ust && (i == 5 || i == 6)) continue; // tepelik
      final t = _span(u, 0.02 + (i % 7) * 0.012, 0.40 + (i % 9) * 0.018);
      if (t >= 1) {
        _nKonuk(
          c,
          kon,
          ust ? 0.62 : 0.74,
          time + i * 1.7,
          sol: ust ? i < 6 : i % 4 != 1,
          renk: _fRenkler[i % _fRenkler.length],
        );
        continue;
      }
      final e = _gEase(t);
      final q = -0.7 - 5.2 * e + (i % 5) * 0.16;
      final tur =
          _dAynaM +
          Offset(math.cos(q) * (190 + (i % 4) * 16), math.sin(q) * 120 - 12);
      final giris = Offset(860.0 + (i % 6) * 24, 60.0 + (i % 5) * 24);
      final p = t < 0.3
          ? Offset.lerp(giris, tur, _gEase(t / 0.3))!
          : Offset.lerp(tur, kon, _gEase((t - 0.55) / 0.45))!;
      c.save();
      c.translate(p.dx, p.dy);
      c.scale(math.sin(q) < 0 && t < 0.75 ? -1 : 1, 1);
      _fKus(c, Offset.zero, 0.72, time * (10 + i % 4) + i * 1.7, i);
      c.restore();
    }
    // Hüdhüd: aynanın sağında anlatır; sonra güneşin parçalarına uçar.
    final git = _span(u, 2.72, 2.97);
    const hk = Offset(616, 341);
    if (git <= 0) {
      _kHudhud(
        c,
        hk,
        1.85,
        time,
        flip: true,
        tac: 0.6 + 0.4 * _span(u, 0.5, 0.6),
        soz:
            _span(u, 0.42, 0.46) * (1 - _span(u, 0.9, 0.93)) +
            _span(u, 2.24, 2.28) * (1 - _span(u, 2.68, 2.71)),
      );
    } else {
      final e = git * git;
      c.save();
      c.translate(hk.dx + 230 * e, hk.dy - 40 - 330 * e);
      c.rotate(-0.35);
      _kHudhud(
        c,
        const Offset(0, 40),
        1.85 - 0.5 * e,
        time,
        tac: 0.2,
        kanat: 1.15 + 0.85 * math.sin(time * 13),
        ucus: true,
      );
      c.restore();
    }
  });
}

/// Aynanın içi.
void _dCam(Canvas c, double time, double u, double el, double derin) {
  const m = _dAynaM;
  final oval = Rect.fromCenter(
    center: m,
    width: 2 * _dAynaRx,
    height: 2 * _dAynaRy,
  );
  c.save();
  c.clipPath(Path()..addOval(oval));
  c.drawOval(
    oval,
    Paint()
      ..shader = ui.Gradient.radial(
        m.translate(0, -20),
        140,
        [
          Color.lerp(const Color(0xFFFFFAEA), const Color(0xFF6A6070), derin)!,
          Color.lerp(const Color(0xFFE4D4B0), const Color(0xFF2A2230), derin)!,
          Color.lerp(const Color(0xFFB49468), const Color(0xFF120C14), derin)!,
        ],
        const [0, 0.6, 1],
      ),
  );
  // Otuz kuş tek bir kuşa toplanır: Simurg.
  final sim = _span(u, 0.30, 0.56);
  final son = 1 - _span(u, 0.94, 1.06);
  if (sim > 0 && son > 0) {
    final ol = _gEase(_span(u, 0.52, 0.66));
    if (ol > 0) {
      _katman2(c, ol * son, () => _fSimurg(c, m.translate(0, -8), 0.52, time));
    }
    final kus = (1 - _span(u, 0.58, 0.68)) * son;
    if (kus > 0) {
      _katman2(c, kus, () {
        for (var i = 0; i < 30; i++) {
          final yan = i.isEven ? -1.0 : 1.0;
          final k = (i ~/ 2) / 14;
          final hedef = i < 24
              ? Offset(yan * (6 + 62 * k), -16 - 34 * math.sin(k * 2.2))
              : Offset((i - 26.5) * 4, 8.0 + (i - 24) * 12);
          final q = i * 2.4;
          final bas = Offset(math.cos(q) * 120, math.sin(q) * 150);
          final p = m + Offset.lerp(bas, hedef, _gEase(sim))!;
          c.save();
          c.translate(p.dx, p.dy);
          c.scale(yan, 1);
          _fKus(c, Offset.zero, 0.5, time * 11 + i, i);
          c.restore();
        }
      });
    }
  }
  // Bir çocuk değil, bir gölge.
  final yansi = _span(u, 1.04, 1.2) * (1 - _span(u, 2.0, 2.12));
  if (yansi > 0) {
    c.drawOval(
      Rect.fromCenter(
        center: m.translate(0, _dAynaRy - 4),
        width: 150,
        height: 34,
      ),
      Paint()..color = const Color(0xFF6A5238).withValues(alpha: 0.5 * yansi),
    );
    _agSaye(
      c,
      m + const Offset(6, _dAynaRy - 9),
      1.75,
      time,
      yansi,
      flip: true,
      jar: 0,
      raise: el,
    );
  }
  // Derinde: zincirli el, titreyen kandil.
  if (derin > 0) {
    for (var i = 0; i < 4; i++) {
      final k = (time * 0.24 + i / 4) % 1;
      c.drawOval(
        Rect.fromCenter(
          center: m.translate(0, 10),
          width: 190 * k,
          height: 230 * k,
        ),
        _stroke(_hole(0.30 * derin * (1 - k)), 1.4),
      );
    }
    _katman2(c, derin, () => _dZincirliEl(c, m, time));
  }
  // Camın parıltısı.
  c.drawPath(
    Path()
      ..moveTo(m.dx - 66, m.dy - 40)
      ..quadraticBezierTo(m.dx - 52, m.dy - 88, m.dx - 14, m.dy - 104)
      ..quadraticBezierTo(m.dx - 44, m.dy - 76, m.dx - 56, m.dy - 30)
      ..close(),
    _hole(0.42 * (1 - 0.6 * derin)),
  );
  c.restore();
}

void _dZincirliEl(Canvas c, Offset m, double time) {
  final tit = math.sin(time * 9) * 0.6 + math.sin(time * 14.3) * 0.4;
  // Kandil: üç zincirle asılı cam tas, alevi titrer.
  final k = m + Offset(26 + 2 * tit, -34);
  for (final x in const [-13.0, 0.0, 13.0]) {
    c.drawLine(
      k.translate(-2 * tit, -84),
      k.translate(x, -6),
      _stroke(Paint()..color = const Color(0xFFB8803A), 1.2),
    );
  }
  final h = k.translate(0, -10);
  final n = PerdePainter._noise1(time * 7);
  c.drawCircle(
    h,
    66,
    Paint()
      ..shader = ui.Gradient.radial(h, 66, [
        const Color(0xFFFFD070).withValues(alpha: 0.50 + 0.3 * n),
        const Color(0x00FFD070),
      ]),
  );
  c.drawPath(
    Path()
      ..moveTo(k.dx - 5, k.dy - 4)
      ..quadraticBezierTo(
        k.dx - 6 + 2 * tit,
        k.dy - 14,
        k.dx + 3 * tit,
        k.dy - 20 - 8 * n,
      )
      ..quadraticBezierTo(k.dx + 7 + tit, k.dy - 12, k.dx + 5, k.dy - 4)
      ..close(),
    Paint()..color = const Color(0xFFFFE8A0),
  );
  final d = _Deri(c, 1);
  d._deri(
    Path()
      ..moveTo(k.dx - 17, k.dy - 6)
      ..quadraticBezierTo(k.dx - 13, k.dy + 13, k.dx, k.dy + 15)
      ..quadraticBezierTo(k.dx + 13, k.dy + 13, k.dx + 17, k.dy - 6)
      ..quadraticBezierTo(k.dx, k.dy - 1, k.dx - 17, k.dy - 6)
      ..close(),
    const Color(0xFF3E8A80),
  );
  // Ustanın eli: hırkasının yeni, demir bilezik, uzanan parmaklar.
  c.save();
  c.translate(m.dx - 26, m.dy + 44 + tit);
  c.rotate(-0.10 + 0.02 * tit);
  d._deri(
    Path()
      ..moveTo(-24, 90)
      ..lineTo(-15, 26)
      ..lineTo(15, 26)
      ..lineTo(26, 90)
      ..close(),
    const Color(0xFFC07A34),
  );
  d._deri(d._uzuv(const Offset(0, 40), const Offset(1, 6), 9, 7.4), _Deri._ten);
  for (final (x, b, r) in const [
    (-7.0, 27.0, -0.30),
    (-2.4, 33.0, -0.09),
    (2.6, 32.0, 0.09),
    (7.2, 26.0, 0.27),
  ]) {
    final q = r + 0.05 * math.sin(time * 1.9 + x);
    final p0 = Offset(x, -8);
    d._deri(
      d._uzuv(p0, p0 + Offset(math.sin(q), -math.cos(q)) * b, 3.4, 2.5),
      _Deri._ten,
      kontur: 0.8,
    );
  }
  d._deri(
    d._uzuv(const Offset(-8, 4), const Offset(-22, -12), 3.8, 2.8),
    _Deri._ten,
    kontur: 0.8,
  );
  d._deri(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-10.5, -13, 10.5, 9),
        const Radius.circular(8),
      ),
    ),
    _Deri._ten,
    kontur: 0.8,
  );
  d._deri(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-12, 14, 12, 24),
        const Radius.circular(3),
      ),
    ),
    const Color(0xFF7A7A80),
  );
  c.restore();
  // Zincir aşağıya sarkar.
  for (var i = 0; i < 9; i++) {
    final t = i / 8;
    final o = Offset(
      m.dx - 38 - 44 * t,
      m.dy + 64 + 34 * math.sin(math.pi * t * 0.8) + 0.8 * tit,
    );
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(0.9 - 1.5 * t + (i.isEven ? 0 : 1.57));
    c.drawOval(
      const Rect.fromLTWH(-5, -2.6, 10, 5.2),
      _stroke(Paint()..color = const Color(0xFFA89A8A), 2),
    );
    c.restore();
  }
}

// ----------------------------------------------------------------- 3, 4

/// Akşamın laciverdi: yukarıdan iner.
void _dGece(Canvas c, double a, double time, {int yildiz = 26}) {
  c.drawRect(
    const Rect.fromLTRB(-60, -40, 840, 420),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -10),
        const Offset(0, 330),
        [
          const Color(0xFF1E0B05).withValues(alpha: 0.74 * a),
          const Color(0xFF3A170A).withValues(alpha: 0.30 * a),
          const Color(0x003A170A),
        ],
        const [0, 0.55, 1],
      ),
  );
  for (var i = 0; i < yildiz; i++) {
    _fPirilti(
      c,
      Offset((i * 173 % 800) - 10, 14 + (i * 59 % 150)),
      1.8 + (i % 4) * 0.9,
      (0.40 + 0.35 * math.sin(time * 1.8 + i * 2.1)) * a,
    );
  }
}

/// Yatan koyun.
void _dKoyun(Canvas c, Offset o, double s, double time, {bool sol = false}) {
  final el = _Deri(c, 1, 0.45);
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(sol ? -s : s, s);
  final nefes = 0.6 * math.sin(time * 1.1 + o.dx);
  final p = Path();
  for (var i = 0; i < 9; i++) {
    final q = i / 9 * 2 * math.pi;
    p.addOval(
      Rect.fromCircle(
        center: Offset(math.cos(q) * 13, -10 - nefes * 0.4 + math.sin(q) * 6),
        radius: 6.4,
      ),
    );
  }
  p.addRect(const Rect.fromLTRB(-12, -15, 12, -3));
  c.drawPath(p, _stroke(Paint()..color = _Deri._kontur, 2));
  c.drawPath(
    p,
    Paint()
      ..shader = ui.Gradient.linear(const Offset(0, -24), Offset.zero, [
        const Color(0xFFE8CFA4),
        const Color(0xFF8A6444),
      ]),
  );
  for (var i = 0; i < 6; i++) {
    c.drawArc(
      Rect.fromLTWH(-13.0 + (i % 3) * 8, -18.0 + (i ~/ 3) * 7, 6, 5),
      0.3,
      math.pi,
      false,
      _stroke(Paint()..color = const Color(0xFF6A4428), 0.9),
    );
  }
  el._deri(
    Path()
      ..moveTo(12, -17)
      ..cubicTo(19, -20, 27, -14, 26, -8)
      ..cubicTo(22, -4, 15, -6, 12, -10)
      ..close(),
    const Color(0xFF4A2E20),
    kontur: 0.9,
  );
  c.drawCircle(const Offset(20.5, -13), 0.9, Paint()..color = _Deri._isik);
  c.restore();
}

/// Ağrı'nın bütünü: büyük ve küçük doruk, omzunda gemi.
void _dAgriDag(Canvas c, double isik, {double uzak = 0.12}) {
  _dDag(c, const Offset(620, 176), 430, 346, uzak + 0.2, tohum: 2, sag: 0.52);
  _dDag(c, const Offset(262, 44), 760, 346, uzak, tohum: 1, sag: 0.46);
  // Omuzdaki düzlük ve gemi.
  const g = Offset(388, 168);
  if (isik > 0) {
    c.drawCircle(
      g.translate(0, -16),
      70,
      Paint()
        ..shader = ui.Gradient.radial(g.translate(0, -16), 70, [
          const Color(0xFFFFF0C0).withValues(alpha: 0.8 * isik),
          const Color(0x00FFF0C0),
        ]),
    );
  }
  // Dağın omzundaki kaya sekisi: gemi havada durmaz.
  final seki = Path()
    ..moveTo(g.dx - 92, g.dy + 16)
    ..quadraticBezierTo(g.dx - 66, g.dy - 6, g.dx - 40, g.dy - 3)
    ..lineTo(g.dx + 50, g.dy - 1)
    ..quadraticBezierTo(g.dx + 74, g.dy + 4, g.dx + 82, g.dy + 26)
    ..quadraticBezierTo(g.dx + 96, g.dy + 62, g.dx + 122, g.dy + 92)
    ..lineTo(g.dx - 40, g.dy + 96)
    ..close();
  c.drawPath(
    seki,
    Paint()
      ..shader = ui.Gradient.linear(g, g.translate(0, 92), [
        const Color(0xFF3A1E10),
        const Color(0x005A3420),
      ]),
  );
  c.save();
  c.translate(g.dx, g.dy);
  c.scale(0.24);
  c.rotate(0.05);
  c.drawPicture(_sakli('gemi', (c) => _nGemiCiz(c, 0.8)));
  c.restore();
  // Dibini örten kar.
  c.drawPath(
    Path()
      ..moveTo(g.dx - 88, g.dy + 14)
      ..quadraticBezierTo(g.dx - 40, g.dy - 9, g.dx, g.dy - 4)
      ..quadraticBezierTo(g.dx + 44, g.dy - 9, g.dx + 80, g.dy + 22)
      ..lineTo(g.dx + 56, g.dy + 13)
      ..lineTo(g.dx + 40, g.dy + 24)
      ..lineTo(g.dx + 14, g.dy + 11)
      ..lineTo(g.dx - 12, g.dy + 21)
      ..lineTo(g.dx - 40, g.dy + 9)
      ..close(),
    Paint()..color = const Color(0xFFD89C58),
  );
}

/// "Nuh'un gemisi onun omzunda uyur." "Hakob adında bir keşiş…"
void _dAtesBasi(Canvas c, double time, double u) {
  double yer(double x) => 344 + 4 * math.sin(x / 74) + 2.4 * math.sin(x / 27);
  _dGece(c, 1, time);
  _dAgriDag(c, _span(u, 3.60, 3.75) * (1 - 0.6 * _span(u, 4.0, 4.1)));
  if (u >= 4) _dHakob(c, time, u);
  _gSis(c, 250, 350, 0.55);
  _dKarYer(c, yer, koyu: 0.38);
  for (final (x, s, sol) in const [
    (706.0, 1.15, true),
    (748.0, 1.3, false),
    (672.0, 0.95, false),
  ]) {
    _dKoyun(c, Offset(x, yer(x) + 2), s, time, sol: sol);
  }
  final genc = _span(u, 3.12, 3.16) * (1 - _span(u, 3.36, 3.42));
  final yasli =
      _span(u, 3.42, 3.47) * (1 - _span(u, 3.84, 3.92)) +
      _span(u, 4.04, 4.08) * (1 - _span(u, 4.90, 4.94));
  // Oturdukları taşlar.
  for (final x in const [422.0, 618.0]) {
    _aSet(c, Rect.fromLTRB(x - 20, yer(x) - 19, x + 20, yer(x) + 6), 1);
  }
  const otur = Offset(20, 0);
  _Deri.ciz(
    c,
    Offset(422, yer(422) + 2),
    132,
    _dCobanGenc,
    _DeriPose(
      kalca: 25,
      egim: 0.10 + 0.02 * math.sin(time * 1.2),
      bas: -0.05 - 0.18 * genc + 0.05 * math.sin(time * 5) * genc,
      // Dağı gösterir: arkasında kalan kolu kalkar.
      omuzArka: -0.2 - 1.9 * genc,
      dirsekArka: 0.3 - 0.2 * genc,
      omuzOn: 0.95 + 0.06 * math.sin(time * 1.7),
      dirsekOn: 0.55,
      ayakOn: otur,
      ayakArka: const Offset(13, 0),
    ),
  );
  final yp = _DeriPose(
    kalca: 25,
    egim: 0.14 + 0.02 * math.sin(time * 1.1 + 1),
    bas: -0.06 + 0.07 * math.sin(time * 4.6) * yasli,
    omuzOn: 0.85,
    dirsekOn: 0.62,
    omuzArka: 0.5 + (1.15 + 0.28 * math.sin(time * 2.2)) * yasli,
    dirsekArka: 0.5 - 0.2 * yasli,
    ayakOn: otur,
    ayakArka: const Offset(13, 0),
  );
  final ye = Offset(618, yer(618) + 2);
  final el = _Deri.el(ye, 136, _dCobanYasli, yp, flip: true);
  _dAsa(c, el, Offset(el.dx - 8, yer(el.dx) + 4), 1, ust: 40);
  _Deri.ciz(c, ye, 136, _dCobanYasli, yp, flip: true);
  _dAtes(c, Offset(520, yer(520) + 4), 1.05, time);
  final sx = _agLerp(70, 262, _span(u, 3.02, 3.30));
  _agSaye(c, Offset(sx, yer(sx) + 3), 1.7, time, 1);
  _dKar(c, time, 0, 0.7, n: 34);
}

/// Keşiş Hakob: her gece tırmanır, her sabah etekte uyanır; melek ona
/// gemiden bir tahta getirir. Dağın yüzünde ışıklı bir masal.
void _dHakob(Canvas c, double time, double u) {
  // Sol sırt: etekten doruğa.
  Offset yol(double t) {
    final x = 26 + 176 * t;
    return Offset(
      x,
      346 - 302 * math.pow((x + 148) / 410, 1.12).toDouble() + 30,
    );
  }

  final a = _span(u, 4.03, 4.10) * (1 - _span(u, 4.93, 4.98));
  if (a <= 0) return;
  // Üç gece: tırmanış, sonra gün doğar.
  const tur = [(4.08, 4.24), (4.27, 4.43), (4.46, 4.58)];
  var t = 0.0, sabah = 0.0;
  for (final (b, s) in tur) {
    if (u >= b) t = _span(u, b, s) * 0.78;
    sabah = math.max(
      sabah,
      _span(u, s - 0.015, s + 0.01) * (1 - _span(u, s + 0.02, s + 0.05)),
    );
  }
  final melek = _gEase(_span(u, 4.60, 4.74));
  if (u >= 4.592) t = 0.10;
  // Ay ile gün.
  final g = Offset(60 + 60 * t, 74 - 26 * t);
  c.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: g, radius: 15)),
      Path()..addOval(Rect.fromCircle(center: g.translate(7, -4), radius: 13)),
    ),
    _hole(0.9 * a * (1 - sabah)),
  );
  if (sabah > 0) {
    const s = Offset(20, 250);
    c.drawCircle(
      s,
      220,
      Paint()
        ..shader = ui.Gradient.radial(s, 220, [
          const Color(0xFFFFD890).withValues(alpha: 0.55 * sabah),
          const Color(0x00FFD890),
        ]),
    );
  }
  final p = yol(0.10 + t);
  // Gün doğunca silinir, eteklerde yeniden belirir.
  final gor = a * (1 - sabah);
  if (gor > 0.02) {
    final h = p.translate(0, -30);
    c.drawCircle(
      h,
      46,
      Paint()
        ..shader = ui.Gradient.radial(h, 46, [
          const Color(0xFFFFE8B0).withValues(alpha: 0.42 * gor),
          const Color(0x00FFE8B0),
        ]),
    );
    final pose = melek > 0.2
        ? _DeriPose(
            egim: 0.05,
            bas: -0.42,
            omuzOn: 1.5 * melek,
            dirsekOn: 0.5,
            omuzArka: 1.2 * melek,
          )
        : _DeriPose.yuru(t * 262 * 100 / 66, 0.9, omuz: 0.7);
    if (melek <= 0.2) {
      final e = _Deri.el(p, 66, _dKesis, pose);
      _dAsa(c, e, e.translate(3, 40), 0.55, ust: 24);
    }
    _Deri.ciz(c, p, 66, _dKesis, pose, a: gor, rot: 0.06);
  }
  if (melek > 0) {
    final o = Offset(
      p.dx + 62,
      p.dy - 20 - 170 * (1 - melek) + 4 * math.sin(time * 1.5),
    );
    final h = o.translate(0, -44);
    c.drawCircle(
      h,
      120,
      Paint()
        ..shader = ui.Gradient.radial(h, 120, [
          const Color(0xFFFFF4D0).withValues(alpha: 0.75 * a * melek),
          const Color(0x00FFF4D0),
        ]),
    );
    final mp = _DeriPose(
      egim: 0.12,
      bas: 0.12,
      omuzOn: 1.15,
      dirsekOn: 0.35,
      omuzArka: 1.0,
      kanat: 1,
      cirpis: math.sin(time * 2.6),
      ayakOn: const Offset(-2, 3),
      ayakArka: const Offset(-9, 1),
      tabanOn: 0.7,
      tabanArka: 0.8,
      etek: -0.14 + 0.05 * math.sin(time * 1.8),
    );
    _Deri.ciz(
      c,
      o,
      88,
      _dMelek,
      mp,
      flip: true,
      nur: 0.9,
      a: a * math.min(1, melek * 3),
    );
    // Tahta: uzatır, keşişin eline geçer.
    final e = _Deri.el(o, 88, _dMelek, mp, flip: true);
    final ver = _gEase(_span(u, 4.78, 4.86));
    final t0 = Offset.lerp(e, p.translate(24, -42), ver)!;
    c.save();
    c.translate(t0.dx, t0.dy);
    c.rotate(-0.12);
    _Deri(c, 1, 0.3)._deri(
      Path()..addRect(const Rect.fromLTWH(-17, -4, 34, 7.4)),
      const Color(0xFFB07A40),
      kontur: 1,
    );
    c.drawLine(const Offset(-14, -0.6), const Offset(14, -0.2), _aOyma(0.5));
    c.restore();
  }
}

// -------------------------------------------------------------------- 5

/// "Tipinin içinden ak sakallı, buz gözlü bir ihtiyar çıktı: Ayaz Ata."
void _dTipiYolu(Canvas c, double time, double u) {
  double yer(double x) =>
      374 - 0.14 * x + 6 * math.sin(x / 62) + 2.6 * math.sin(x / 21);
  c.drawRect(
    const Rect.fromLTRB(-60, -40, 840, 420),
    Paint()
      ..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 380), [
        const Color(0xFF7A8694).withValues(alpha: 0.72),
        const Color(0xFFC0A48C).withValues(alpha: 0.42),
      ]),
  );
  _dDag(c, const Offset(500, 40), 900, 360, 0.55, tohum: 5, sag: 0.5);
  c.drawRect(
    const Rect.fromLTRB(-60, -40, 840, 420),
    Paint()..color = const Color(0xFFC8B8A8).withValues(alpha: 0.42),
  );
  _dKar(c, time * 0.8, 1, 0.55, n: 46);
  _dKarYer(c, yer, koyu: 0.45);
  // Karın içinden belirir: önce kar girdabı, sonra o.
  final cik = _gEase(_span(u, 5.14, 5.44));
  final dur = _gEase(_span(u, 5.52, 5.62));
  final x = 640 - 74 * cik;
  final f = Offset(x, yer(x) + 6);
  if (cik > 0) {
    final h = f.translate(0, -120);
    c.drawCircle(
      h,
      210,
      Paint()
        ..shader = ui.Gradient.radial(h, 210, [
          const Color(0xFFF4FBFF).withValues(alpha: 0.62 * cik),
          const Color(0x00F4FBFF),
        ]),
    );
    final p = _DeriPose(
      egim: 0.10 + 0.012 * math.sin(time * 1.2),
      bas: 0.10 + 0.05 * math.sin(time * 4.2) * dur,
      omuzOn: 0.30 + 1.45 * dur,
      dirsekOn: 0.45 - 0.3 * dur,
      omuzArka: 0.80,
      dirsekArka: 0.45,
      ayakOn: const Offset(7, 0),
      etek: 0.16 + 0.06 * math.sin(time * 2.4),
    );
    final e = _Deri.elArka(f, 236, _dAyaz, p, flip: true);
    _katman2(c, cik, () {
      _dAsa(c, e, Offset(e.dx - 14, yer(e.dx - 14) + 4), 1.5, ust: 58);
      _Deri.ciz(c, f, 236, _dAyaz, p, flip: true, nur: 0.55);
      // Asasının ucunda buz.
      _fPirilti(c, e.translate(15, -88), 13 + 2 * math.sin(time * 3), 0.95);
    });
    // Çevresinde dönen kar.
    for (var i = 0; i < 40; i++) {
      final q = time * (1.4 + (i % 3) * 0.3) + i * 0.71;
      final r = 66.0 + (i * 29 % 70) + 60 * (1 - cik);
      final yk = -((time * 26 + i * 41) % 236);
      c.drawCircle(
        f + Offset(math.cos(q) * r, yk + math.sin(q) * 16),
        1.2 + (i % 3) * 0.8,
        Paint()
          ..color = const Color(0xFFFFFFFF)
              .withValues(alpha: 0.75 * cik * (0.6 + 0.4 * math.sin(q))),
      );
    }
  }
  // Sâye rüzgâra karşı yürür; Ayaz Ata'yı görünce durur.
  final sx = _agLerp(70, 228, _span(u, 5.0, 5.40));
  final kork = _span(u, 5.5, 5.56);
  _agSaye(
    c,
    Offset(sx, yer(sx) + 3),
    1.8,
    time,
    1,
    rot: 0.07 * (1 - kork),
    jar: 1 - kork * (0.35 + 0.4 * PerdePainter._noise1(time * 6)),
  );
  _dKar(c, time, 1, 0.95);
}

// -------------------------------------------------------------------- 6

/// İkinci perde: Dağ.
void _dAgri(Canvas c, double time, double u) {
  final k = _span(u, 6, 7);
  double yer(double x) => 352 - 0.05 * x + 7 * math.sin(x / 88 + 1);
  _dGece(c, 0.55, time, yildiz: 16);
  _gKamera(c, 1 + 0.07 * k, const Offset(330, 170), () {
    _dAgriDag(c, 0.45 + 0.2 * math.sin(time * 1.2));
    _kBulutlar(c, 214, 200, 0.02, time * 6, tohum: 28, ara: 1.9);
    _gSis(c, 236, 350, 0.8);
  });
  _dKarYer(c, yer, koyu: 0.2);
  final x = 90 + 190 * _span(u, 6.02, 6.98);
  _agSaye(c, Offset(x, yer(x) + 2), 0.95, time, 1);
  _dKar(c, time, 0, 0.9, n: 50);
}
