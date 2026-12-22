part of 'perde.dart';

// Yollar: Hikâye tiyatrosunda her perdeden sonra Sâye'nin o bölümde
// yaşadıkları. Perdelerle aynı tasvirler, aynı bez, aynı motifler.

typedef _Rs = void Function(Canvas c, double t, double k);

/// Satır satır sahneler; [k] sahnenin kendi 0–1 zamanı.
void _rYol(Canvas c, double time, double u, List<_Mo> motif, List<_Rs> l) {
  _P._c = c;
  _mTakim = motif;
  for (var i = 0; i < l.length; i++) {
    final a = i == l.length - 1
        ? _dA(u, i.toDouble(), 99)
        : _gA(u, i.toDouble());
    if (a > 0) _katman(c, a, () => l[i](c, time, (u - i).clamp(0.0, 1.0)));
  }
}

bool _rKoprule(Canvas c, int level, double t, double u) {
  switch (level) {
    case 0:
      _rYol(c, t, u, const [_Mo.su, _Mo.goz], [_sOnceSu, _sIkiBas, _sSalla]);
    case 1:
      _rYol(c, t, u, const [_Mo.yildiz, _Mo.lale], [_rKule, _rSandik, _rKulah]);
    case 2:
      _rYol(
        c,
        t,
        u,
        const [_Mo.burgu, _Mo.goz],
        [_rKargalar, _rGolgeKopru, _rKafGorunur],
      );
    case 3:
      _rYol(
        c,
        t,
        u,
        const [_Mo.lale, _Mo.goz],
        [_rKarakol, _rUcTuy, _rAynaKapisi],
      );
    case 4:
      _rYol(
        c,
        t,
        u,
        const [_Mo.goz, _Mo.koc],
        [_rIpler, _rAkori, (c, t, k) => _nBuz(c, t, k * 0.98)],
      );
    case 5:
      _rYol(
        c,
        t,
        u,
        const [_Mo.su, _Mo.eli],
        [_rAmbarlar, _rKuyuSuyu, _rGuverte],
      );
    case 6:
      _rYol(c, t, u, const [_Mo.yildiz, _Mo.cinte], [_rYarilan, _rTasKartal]);
    case 7:
      _rYol(c, t, u, const [_Mo.yildiz, _Mo.cinte], [_rTasDev, _rIlkIsik]);
    case 8:
      _rYol(c, t, u, const [_Mo.kurt, _Mo.goz], [_rKurtIzi, _rHanaVaris]);
    case 9:
      _rYol(c, t, u, const [_Mo.cengel, _Mo.koc], [_rKizakAl, _rEjderSirti]);
    case 10:
      _rYol(
        c,
        t,
        u,
        const [_Mo.kurt, _Mo.goz],
        [(c, t, k) => _yArdimdanGel(c, t, 4 + k * 0.999), _rKayaDibi],
      );
    case 11:
      _rYol(
        c,
        t,
        u,
        const [_Mo.eli, _Mo.lale],
        [_rPeriDansi, _rDemirArdi, _rDoruk],
      );
    case 12:
      _rYol(
        c,
        t,
        u,
        const [_Mo.goz, _Mo.yildiz],
        [_rMahzenler, _rTekGoz, _rKokler],
      );
    case 13:
      _rYol(
        c,
        t,
        u,
        const [_Mo.lale, _Mo.yildiz],
        [_rIkonion, _rKaratay, _rKubbeyeTirman],
      );
    case 14:
      _rYol(
        c,
        t,
        u,
        const [_Mo.cengel, _Mo.goz],
        [_rKaraKapi, _rCanlarUcar, _rBinSirtima],
      );
    case 15:
      _rYol(
        c,
        t,
        u,
        const [_Mo.koc, _Mo.kurt],
        [_rOcakYanar, _rErimisDemir, _rNevruzOrsu],
      );
    case 16:
      _rYol(c, t, u, const [_Mo.yildiz, _Mo.agac], [_rKatKat, _rYediKarakci]);
    case 17:
      _rYol(
        c,
        t,
        u,
        const [_Mo.agac, _Mo.koc],
        [_rGolgeyeBasma, _rAkGeyik, _rKaraBataklik],
      );
    case 18:
      _rYol(c, t, u, const [_Mo.yildiz, _Mo.cinte], [_rKutDustu, _rBinicisi]);
    case 19:
      _rYol(
        c,
        t,
        u,
        const [_Mo.lale, _Mo.yildiz],
        [_rSadirvan, _rKandiller, _rKaburgalar, _rUcAyna],
      );
    case 20:
      _rYol(
        c,
        t,
        u,
        const [_Mo.su, _Mo.eli],
        [_rSandallar, _rKaplumbaga, _rAkNefes],
      );
    default:
      return false;
  }
  return true;
}

// ------------------------------------------------------------- yardımcı

/// Yürüyen Sâye: [x0]'dan [x1]'e.
double _rYuru(
  Canvas c,
  double t,
  double k,
  double x0,
  double x1,
  double Function(double) y, {
  double s = 1.75,
  double k0 = 0.03,
  double k1 = 0.9,
  double raise = 0,
  double jar = 1,
  double kneel = 0,
}) {
  final x = _agLerp(x0, x1, _span(k, k0, k1));
  _agSaye(
    c,
    Offset(x, y(x) + 4),
    s,
    t,
    1,
    raise: raise,
    jar: jar,
    kneel: kneel,
  );
  return x;
}

double _rDuz(double x) => 350 + 3 * math.sin(x / 71) + 2 * math.sin(x / 29);

void _rIsik(
  Canvas c,
  Offset o,
  double r,
  double a, [
  Color renk = const Color(0xFFFFE6B0),
]) {
  if (a <= 0.01) return;
  c.drawCircle(
    o,
    r,
    Paint()
      ..shader = ui.Gradient.radial(o, r, [
        renk.withValues(alpha: math.min(1, a)),
        renk.withValues(alpha: 0),
      ]),
  );
}

/// Kaya oda: bezin ışığı içinde, kara kaya çevresinde.
void _rOda(Canvas c, String ad, Path oda) =>
    c.drawPicture(_sakli('oda $ad', (c) => _zKaya(c, -60, oda)));

/// Kanatlı ya da yüzen Sâye gövdesinin ortasından döner.
void _rYuzen(
  Canvas c,
  Offset o,
  double s,
  double t,
  double rot, {
  double raise = 0.6,
  double jar = 1,
}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(rot);
  PerdeSaye.riding = true;
  _agSaye(c, Offset(0, 31 * s), s, t, 1, raise: raise, jar: jar);
  PerdeSaye.riding = false;
  c.restore();
}

/// Ayna: yaldız çerçeveli, ayaklı; [q] eğimi.
void _rAyna(Canvas c, Offset dip, double h, double q, double isik) {
  final el = _Deri(c, 1, 0.2);
  final m = dip.translate(0, -h);
  c.drawLine(dip, m, _stroke(Paint()..color = const Color(0xFF1C0D07), 5));
  c.drawLine(
    dip.translate(-14, 0),
    dip.translate(14, 0),
    _stroke(Paint()..color = const Color(0xFF1C0D07), 5),
  );
  _rIsik(c, m, 60, isik * 0.8);
  c.save();
  c.translate(m.dx, m.dy);
  c.rotate(q);
  el._deri(
    Path()
      ..addOval(Rect.fromCenter(center: Offset.zero, width: 34, height: 50)),
    const Color(0xFFD09438),
    kontur: 1.4,
  );
  c.drawOval(
    Rect.fromCenter(center: Offset.zero, width: 24, height: 39),
    Paint()
      ..color = Color.lerp(
        const Color(0xFF6A5238),
        const Color(0xFFFFF4D4),
        isik,
      )!,
  );
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    el._delik(Offset(math.cos(a) * 14.6, math.sin(a) * 22.4), 1.1);
  }
  _mCiz(c, _Mo.lale, const Offset(0, -31), 6, r: const Color(0xFFD09438));
  c.restore();
}

/// Işın: iki nokta arasında sızan ışık.
void _rIsin(Canvas c, Offset a, Offset b, double w, double g) {
  if (g <= 0.01) return;
  c.drawLine(
    a,
    b,
    _stroke(
      Paint()..color = const Color(0xFFFFE8B0).withValues(alpha: 0.35 * g),
      w * 2.4,
    ),
  );
  c.drawLine(
    a,
    b,
    _stroke(
      Paint()..color = const Color(0xFFFFF6DC).withValues(alpha: 0.9 * g),
      w,
    ),
  );
}

/// Tahta kızak; üstünde Sâye.
void _rKizak(Canvas c, Offset o, double rot, double t, {bool binili = true}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(rot);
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
  for (var i = 0; i < 3; i++) {
    _mCiz(c, _Mo.koc, Offset(-22.0 + i * 18, -8.6), 2.8, a: 0.9);
  }
  if (binili) {
    PerdeSaye.riding = true;
    _agSaye(c, const Offset(-2, -11), 1.6, t, 1, kneel: 0.8);
    PerdeSaye.riding = false;
  }
  c.restore();
}

/// Işıktan can kuşu.
void _rCan(Canvas c, Offset o, double s, double t, double a) {
  final f = math.sin(t * 9);
  _rIsik(c, o, 24 * s, 0.75 * a);
  c.drawPath(
    Path()
      ..moveTo(o.dx - 13 * s, o.dy + 2 * s)
      ..quadraticBezierTo(o.dx, o.dy - 5 * s, o.dx + 9 * s, o.dy - 3 * s)
      ..lineTo(o.dx + 14 * s, o.dy - 1 * s)
      ..quadraticBezierTo(
        o.dx + 6 * s,
        o.dy + 7 * s,
        o.dx - 13 * s,
        o.dy + 2 * s,
      )
      ..moveTo(o.dx + 3 * s, o.dy - 1 * s)
      ..quadraticBezierTo(
        o.dx - 5 * s,
        o.dy - 16 * f * s,
        o.dx - 12 * s,
        o.dy - 15 * f * s,
      )
      ..quadraticBezierTo(o.dx - 8 * s, o.dy - 3 * f * s, o.dx - 4 * s, o.dy)
      ..close(),
    _hole(0.95 * a),
  );
}

// ================================================================ 1 Galata

/// "Fener duvarı taradıkça Sâye bir gölgeden ötekine kaçtı."
void _rKule(Canvas c, double t, double k) {
  _gIc(c, t);
  _mKusak(c, const Offset(-10, 376), const Offset(800, 376), 20, const [
    _Mo.yildiz,
    _Mo.lale,
  ], a: 0.4);
  // Gölgesine sığındığı payeler.
  for (final x in const [178.0, 346.0]) {
    c.drawPicture(
      _sakli('paye $x', (c) {
        final r = Rect.fromLTRB(x - 26, 40, x + 26, 352);
        c.drawRect(r, _zTas(40, 350, koyu: 0.5));
        c.drawRect(r, _aOyma(0.35, 1.2));
        for (var i = 0; i < 6; i++) {
          _mCiz(
            c,
            i.isEven ? _Mo.yildiz : _Mo.goz,
            Offset(x, 82.0 + i * 46),
            9,
            a: 0.5,
          );
        }
      }),
    );
  }
  final q = 0.34 * math.sin(t * 1.1);
  const f = Offset(516, 226);
  final u = f + Offset(math.cos(math.pi + q), math.sin(math.pi + q)) * 620;
  final n = Offset(-(u - f).dy, (u - f).dx) / (u - f).distance;
  c.drawPath(
    Path()..addPolygon([f, u + n * 96, u - n * 96], true),
    Paint()
      ..shader = ui.Gradient.linear(f, u, [
        Cartoon.danger.withValues(alpha: 0.42),
        Cartoon.danger.withValues(alpha: 0),
      ]),
  );
  _tKandilci(c, const Offset(566, 354), 2.1, t, 0.1, sol: true, isik: 1);
  final x =
      60 +
      118 * _gEase(_span(k, 0.10, 0.24)) +
      168 * _gEase(_span(k, 0.52, 0.68));
  _agSaye(c, Offset(x, 354), 1.7, t, 1, jar: 0.45);
}

/// "Kartal tüyünden iki kanat yatıyordu. Hezarfen'in kanatlarıydı."
void _rSandik(Canvas c, double t, double k) {
  final ac = _gEase(_span(k, 0.30, 0.52));
  c.drawPicture(
    _sakli('kule cati ici', (c) {
      final p = Path()
        ..addRect(const Rect.fromLTRB(-60, -60, 840, 460))
        ..addPolygon(const [
          Offset(40, 352),
          Offset(120, 190),
          Offset(390, 22),
          Offset(660, 190),
          Offset(740, 352),
        ], true)
        ..fillType = PathFillType.evenOdd;
      c.drawPath(p, _zTas(-20, 380, koyu: 0.45));
      c.drawPath(p, _aOyma(0.4, 1.4));
      for (final (a, b) in const [
        (Offset(120, 190), Offset(660, 190)),
        (Offset(390, 22), Offset(390, 190)),
        (Offset(255, 106), Offset(300, 190)),
        (Offset(525, 106), Offset(480, 190)),
      ]) {
        c.drawLine(a, b, _stroke(Paint()..color = const Color(0xFF1C0D07), 11));
        c.drawLine(a, b, _aOyma(0.25, 1.1));
      }
      _mKusak(c, const Offset(60, 376), const Offset(720, 376), 20, const [
        _Mo.yildiz,
        _Mo.lale,
      ], a: 0.5);
    }),
  );
  const s = Offset(500, 352);
  _rIsik(c, s.translate(0, -80), 220, 0.85 * ac);
  // Kanatlar kalkar, tüy tüy açılır.
  for (final y in const [-1.0, 1.0]) {
    c.save();
    c.translate(s.dx + y * 8, s.dy - 58 - 34 * ac);
    c.scale(y * (0.4 + 0.6 * ac), 0.4 + 0.6 * ac);
    c.rotate(0.03 * math.sin(t * 1.6) + 0.5 * (1 - ac));
    if (ac > 0) {
      c.drawPicture(
        _sakli('hezarfen kanadi', (c) {
          final el = _Deri(c, 1, 0.3);
          for (var i = 0; i < 9; i++) {
            final q = i / 8;
            _wTuy(
              el,
              Offset(8 + 54 * q, -34 * q),
              1.25 - 1.5 * q,
              54 + 26 * q,
              7.4,
              const Color(0xFF7A4A24),
            );
          }
          for (var i = 0; i < 7; i++) {
            final q = i / 6;
            _wTuy(
              el,
              Offset(6 + 48 * q, -32 * q),
              1.2 - 1.35 * q,
              32 + 9 * q,
              6.4,
              const Color(0xFFC08A48),
            );
          }
        }),
      );
    }
    c.restore();
  }
  final el = _Deri(c, 1, 0.12);
  c.save();
  c.translate(s.dx - 62, s.dy - 62);
  c.rotate(-1.15 * ac);
  el._deri(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-2, -17, 126, 2),
        const Radius.circular(8),
      ),
    ),
    const Color(0xFF8A5628),
    kontur: 1.4,
  );
  _mKusak(c, const Offset(6, -8), const Offset(118, -8), 11, const [
    _Mo.koc,
    _Mo.goz,
  ], a: 0.8);
  c.restore();
  final r = Rect.fromLTRB(s.dx - 62, s.dy - 62, s.dx + 62, s.dy + 4);
  el._deri(Path()..addRect(r), const Color(0xFF7A4822), kontur: 1.4);
  for (var i = 0; i < 3; i++) {
    _mCiz(
      c,
      i == 1 ? _Mo.yildiz : _Mo.koc,
      Offset(s.dx - 38 + i * 38, s.dy - 28),
      13,
      a: 0.85,
    );
  }
  _rYuru(
    c,
    t,
    k,
    120,
    392,
    (x) => 350,
    k1: 0.28,
    raise: 0.6 * _gEase(_span(k, 0.55, 0.66)),
    s: 1.85,
  );
}

/// "'Yine de uç,' dedi kendi kendine. Ve kendini rüzgâra bıraktı."
void _rKulah(Canvas c, double t, double k) {
  final at = _gEase(_span(k, 0.62, 1.0));
  _zHava(c, 0.4, t, yildiz: 10);
  _rIsik(c, const Offset(520, 230), 300, 0.6);
  _gSehir(c, 300, 0.45, dx: -20);
  _gSu(c, const Rect.fromLTRB(-60, 306, 840, 460), t, 1);
  c.drawPicture(
    _sakli('kule kulahi', (c) {
      final p = Path()
        ..moveTo(110, 460)
        ..lineTo(236, 168)
        ..lineTo(250, 156)
        ..lineTo(264, 168)
        ..lineTo(390, 460)
        ..close();
      c.drawPath(p, _zTas(156, 420, koyu: 0.3));
      c.save();
      c.clipPath(p);
      for (var i = -4; i <= 4; i++) {
        c.drawLine(
          const Offset(250, 156),
          Offset(250 + i * 38.0, 470),
          _aOyma(0.35, 1.2),
        );
      }
      for (var j = 0; j < 4; j++) {
        _mKusak(
          c,
          Offset(90, 236.0 + j * 52),
          Offset(410, 236.0 + j * 52),
          16,
          const [_Mo.yildiz, _Mo.goz],
          a: 0.45,
        );
      }
      c.restore();
      c.drawPath(p, _aOyma(0.5, 1.4));
    }),
  );
  final o = Offset(
    252 + 460 * at,
    158 - 24 * math.sin(math.pi * math.min(1, at * 1.2)) + 60 * at * at,
  );
  _kRuzgar(c, t, 1, 0.6);
  _wingedSaye(
    c,
    o,
    1.7,
    t,
    1,
    spread: 0.35 + 0.65 * _gEase(_span(k, 0.2, 0.6)),
    flap: 0.12 + 0.2 * at,
    rot: 0.5 * at,
    fly: at > 0,
  );
}

// =============================================================== 2 Gökyolu

/// Gökte asılı ada: altı sarkık kaya, üstünde ot.
void _rAda(Canvas c, Offset o, double w) {
  c.save();
  c.translate(o.dx, o.dy);
  c.drawPicture(
    _sakli('ada ${w.round()}', (c) {
      final p = Path()..moveTo(-w / 2, 0);
      p.quadraticBezierTo(0, -10, w / 2, 0);
      for (var i = 1; i <= 7; i++) {
        final x = w / 2 - w * i / 7;
        p.lineTo(
          x + w / 16,
          (i.isOdd ? 0.42 : 0.22) * w * math.sin(math.pi * (i - 0.4) / 7) + 6,
        );
      }
      p.close();
      c.drawPath(p, _zTas(-6, w * 0.4, koyu: 0.35));
      c.drawPath(p, _aOyma(0.45, 1.2));
      _mKusak(c, Offset(-w * 0.36, 8), Offset(w * 0.36, 8), w * 0.075, const [
        _Mo.burgu,
        _Mo.goz,
      ], a: 0.7);
    }),
  );
  c.restore();
}

/// "Kargalar 'Gak! Gak!' diye arkalarından bağırdı."
void _rKargalar(Canvas c, double t, double k) {
  _zHava(c, 0.3, t, yildiz: 0);
  _kBulutlar(c, 110, 220, 0.12, t * 14, tohum: 101, ara: 1.5);
  final kay = 420 * _span(k, 0, 1);
  for (final (i, (x, y, w)) in const [
    (180.0, 250.0, 170.0),
    (430.0, 292.0, 130.0),
    (690.0, 236.0, 190.0),
  ].indexed) {
    final o = Offset(x - kay * 0.6 + 6 * math.sin(t * 0.7 + i), y);
    _rAda(c, o, w);
    for (var j = 0; j < 4; j++) {
      final q = t * 1.6 + j * 1.6 + i;
      _fKus(
        c,
        o +
            Offset(
              -w * 0.3 + j * w * 0.2 + 12 * math.cos(q),
              -26 - 26 * _span(k, 0.1, 0.3) + 12 * math.sin(q * 1.3),
            ),
        0.62,
        t * 10 + j,
        j,
        renk: const (Color(0xFF2A1A18), Color(0xFF5A3A2A)),
      );
    }
  }
  // Kandilcilerin bulut kampı.
  final cx = 1150 - kay * 1.25;
  _kBulut(c, Offset(cx, 200), 320, 0.75, tohum: 102);
  for (final (dx, s) in const [(-70.0, 1.05), (6.0, 1.2), (78.0, 1.05)]) {
    _tKandilci(c, Offset(cx + dx, 164), s, t, dx * 0.02, sol: true, isik: 0.9);
  }
  _kBulutlar(c, 338, 280, 0.5, t * 26, tohum: 103, ara: 0.6);
  _wingedSaye(
    c,
    Offset(210, 214 + 8 * math.sin(t * 1.3)),
    1.6,
    t,
    1,
    spread: 1,
    flap: 0.22,
    rot: 0.4,
    fly: true,
  );
  _kHudhud(
    c,
    Offset(372, 176 + 8 * math.sin(t * 1.3 + 1)),
    0.8,
    t,
    ucus: true,
    kanat: math.sin(t * 7),
  );
}

/// "Gölgeden örülmüş bir köprünün üstünden uçup kaçtı."
void _rGolgeKopru(Canvas c, double t, double k) {
  final cak = _xCak(t, 1.7);
  _zHava(c, 0.95 * (1 - 0.8 * cak), t, yildiz: 0);
  c.drawRect(
    const Rect.fromLTRB(-60, -60, 840, 460),
    Paint()..color = const Color(0xFFFFF4DC).withValues(alpha: 0.55 * cak),
  );
  _rAda(c, const Offset(70, 270), 220);
  _rAda(c, const Offset(716, 262), 230);
  final n = (t / 1.7).floor();
  _xYildirim(
    c,
    Offset(250 + (n * 83 % 300), -20),
    Offset(230 + (n * 57 % 340), 330),
    cak,
    n,
  );
  // Köprü: örülmüş gölge telleri, arasında çengeller.
  for (var j = 0; j < 4; j++) {
    final p = Path()..moveTo(150, 266.0 + j * 7);
    for (var i = 1; i <= 24; i++) {
      final x = 150 + i * 20.0;
      p.lineTo(
        x,
        266 -
            66 * math.sin(math.pi * i / 24) +
            j * 7 +
            3.4 * math.sin(i * 1.4 + j * 1.6 + t * 2),
      );
    }
    c.drawPath(p, _stroke(Paint()..color = const Color(0xFF160907), 5));
  }
  for (var i = 1; i < 12; i++) {
    _mCiz(
      c,
      _Mo.cengel,
      Offset(150 + i * 40.0, 277 - 66 * math.sin(math.pi * i / 12)),
      7,
      a: 0.75,
    );
  }
  for (final (i, (x, y, w)) in const [
    (120.0, 60.0, 340.0),
    (600.0, 42.0, 420.0),
  ].indexed) {
    _xKaraBulut(c, Offset(x + 6 * math.sin(t * 0.6 + i), y), w, i + 20);
  }
  final x = _agLerp(90, 690, _span(k, 0.05, 0.95));
  _wingedSaye(
    c,
    Offset(
      x,
      268 -
          66 * math.sin(math.pi * ((x - 150) / 480).clamp(0.0, 1.0)) -
          16 +
          5 * math.sin(t * 3),
    ),
    1.55,
    t,
    1,
    spread: 1,
    flap: 0.3,
    rot: 0.55,
    fly: true,
  );
}

/// "Tulpar'ın yelesi bir an parladı… 'Kaf. Dünyanın kıyısı.'"
void _rKafGorunur(Canvas c, double t, double k) {
  final kaf = _gEase(_span(k, 0.30, 0.85));
  final tul = math.sin(math.pi * _span(k, 0.04, 0.40));
  _zHava(c, 0.35, t, yildiz: 0);
  _rIsik(
    c,
    const Offset(590, 220),
    320,
    0.5 + 0.4 * kaf,
    const Color(0xFFE8F4C8),
  );
  _kKaf(c, Offset(600, 372 + 150 * (1 - kaf)), 1.0, t, 0.2 + 0.8 * kaf);
  _kBulutlar(c, 232, 240, 0.25, t * 7, tohum: 104, ara: 0.9);
  if (tul > 0) {
    _katman2(c, tul, () {
      _rIsik(c, const Offset(300, 170), 160, 0.8);
      _kAt(
        c,
        Offset(230 + 180 * _span(k, 0.04, 0.40), 226),
        120,
        t,
        kos: 1,
        kanat: 1,
        cirpis: t * 6,
        cul: _vTulparCul,
      );
    });
  }
  _kBulutlar(c, 318, 280, 0.55, t * 13, tohum: 105, ara: 0.6);
  _kBulutlar(c, 392, 340, 0.8, t * 16, tohum: 108, ara: 0.5);
  _wingedSaye(
    c,
    Offset(180, 322 + 7 * math.sin(t * 1.2)),
    1.6,
    t,
    1,
    spread: 1,
    flap: 0.18,
    rot: 0.35,
    fly: true,
  );
  _kHudhud(
    c,
    Offset(300, 306 + 7 * math.sin(t * 1.2 + 1)),
    0.72,
    t,
    ucus: true,
    kanat: math.sin(t * 6),
    soz: _span(k, 0.6, 0.64),
  );
}

// =================================================================== 3 Kaf

/// "Gölgesini rüzgâra bıraktı, süzülüp burunlarının dibinden geçti."
void _rKarakol(Canvas c, double t, double k) {
  _zHava(c, 0.4, t, yildiz: 0);
  _fKaf(c, const Offset(150, 424), 0.86, t, uzak: 0.35);
  _kBulutlar(c, 300, 260, 0.35, t * 8, tohum: 106, ara: 0.7);
  // Zümrüt köprü.
  c.drawPicture(
    _sakli('zumrut kopru', (c) {
      final p = Path()
        ..addPolygon(const [
          Offset(-60, 300),
          Offset(430, 262),
          Offset(452, 272),
          Offset(420, 288),
          Offset(-60, 332),
        ], true);
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 262),
            const Offset(0, 330),
            const [Color(0xFF3E8A70), Color(0xFF143A32)],
          ),
      );
      c.drawPath(p, _aOyma(0.6, 1.3));
      _mKusak(c, const Offset(-40, 312), const Offset(410, 277), 15, const [
        _Mo.lale,
        _Mo.goz,
      ], a: 0.8);
    }),
  );
  // Karakol: bulut üstünde burç.
  _kBulut(c, const Offset(630, 260), 330, 0.8, tohum: 107);
  c.drawPicture(
    _sakli('gok karakolu', (c) {
      c.drawRect(
        const Rect.fromLTRB(580, 148, 720, 236),
        _zTas(148, 236, koyu: 0.4),
      );
      for (var i = 0; i < 6; i++) {
        c.drawRect(
          Rect.fromLTWH(580 + i * 24.0, 134, 14, 16),
          _zTas(134, 150, koyu: 0.4),
        );
      }
      c.drawRect(const Rect.fromLTRB(580, 148, 720, 236), _aOyma(0.45, 1.2));
      _mKusak(c, const Offset(586, 166), const Offset(714, 166), 15, const [
        _Mo.goz,
        _Mo.yildiz,
      ], a: 0.7);
      _aPencere(
        c,
        640,
        186,
        20,
        34,
        Paint()..color = Cartoon.danger.withValues(alpha: 0.8),
      );
    }),
  );
  final g = _span(k, 0.30, 0.9);
  final don = g > 0.3 && g < 0.96;
  _tKandilci(c, const Offset(618, 134), 1.35, t, 0.2, sol: !don);
  _tKandilci(c, const Offset(690, 134), 1.35, t, 0.6, sol: !don);
  // Sâye'nin gölgesi rüzgârla yükselir, bekçiler ona bakar.
  _zGolge(c, 0.75 * _span(k, 0.24, 0.34), () {
    c.save();
    c.translate(360 + 470 * g, 250 - 200 * math.sin(math.pi * 0.62 * g));
    c.rotate(0.5 * g);
    _qSayeGolge(c, const Offset(0, 60), 1.5);
    c.restore();
  });
  _kRuzgar(c, t, 1.2, 0.7);
  final x =
      _agLerp(120, 390, _span(k, 0.02, 0.3)) +
      420 * _gEase(_span(k, 0.45, 1.0));
  final uc = x > 402;
  if (uc) {
    _wingedSaye(
      c,
      Offset(
        x,
        262 + 74 * math.sin(math.pi * 0.5 * ((x - 402) / 300).clamp(0.0, 1.0)),
      ),
      1.5,
      t,
      1,
      spread: 1,
      flap: 0.1,
      rot: 0.6,
      fly: true,
    );
  } else {
    _wingedSaye(
      c,
      Offset(x, 298 - 0.077 * x),
      1.5,
      t,
      1,
      spread: 0.2,
      flap: 0.02,
    );
  }
}

/// "Her tüye dokunduğunda dağın bir yerinde bir kuş ötüyordu."
void _rUcTuy(Canvas c, double t, double k) {
  _zHava(c, 0.45, t, yildiz: 0);
  _fKaf(c, const Offset(420, 392), 1.05, t, uzak: 0.1);
  for (final (i, (x, y, ka, kb)) in const [
    (196.0, 232.0, Color(0xFF8E2A1C), Color(0xFFE09A3A)),
    (420.0, 196.0, Color(0xFF1F5258), Color(0xFF6ABFA8)),
    (640.0, 226.0, Color(0xFF7A4A1C), Color(0xFFF0C860)),
  ].indexed) {
    final al = _gEase(_span(k, 0.12 + i * 0.28, 0.22 + i * 0.28));
    final o = Offset(x, y + 4 * math.sin(t * 1.5 + i * 2));
    _rIsik(c, o, 70, 0.4 + 0.55 * al);
    c.save();
    c.translate(o.dx, o.dy + 24);
    c.rotate(-1.5 + 0.1 * math.sin(t * 1.3 + i));
    _fTuy(c, 62, 17, ka, kb);
    c.restore();
    // Öten kuş ve sesi.
    if (al > 0) {
      final b = Offset(x + (i == 1 ? 96 : 60), y - 96);
      _katman2(c, al, () => _fKus(c, b, 0.8, t * 6 + i, i));
      for (var j = 0; j < 3; j++) {
        final q = (t * 0.7 + j / 3) % 1;
        c.drawCircle(b, 10 + 34 * q, _stroke(_hole(0.6 * al * (1 - q)), 1.5));
      }
    }
  }
  c.drawPicture(
    _sakli('zumrut yer', (c) {
      final p = Path()..moveTo(-60, 460);
      for (var x = -60.0; x <= 840; x += 30) {
        p.lineTo(x, 338 + 7 * math.sin(x / 60) + ((x ~/ 30).isEven ? 4 : 0));
      }
      p
        ..lineTo(840, 460)
        ..close();
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 330),
            const Offset(0, 410),
            const [Color(0xFF2E6E5A), Color(0xFF0E2A24)],
          ),
      );
      c.drawPath(p, _aOyma(0.5, 1.3));
      _mZemin(c, (x) => 340 + 7 * math.sin(x / 60), const [
        _Mo.lale,
        _Mo.goz,
      ], a: 0.55);
    }),
  );
  _rYuru(
    c,
    t,
    k,
    60,
    700,
    (x) => 340 + 7 * math.sin(x / 60),
    raise: 0.5 * math.sin(math.pi * ((k * 3.5) % 1)).clamp(0.0, 1.0),
  );
}

/// "Karanlığın içinde bir ayna onu bekliyordu."
void _rAynaKapisi(Canvas c, double t, double k) {
  final ac = _gEase(_span(k, 0.24, 0.62));
  _zHava(c, 0.6, t, yildiz: 0);
  c.drawPicture(
    _sakli('ayna salonu', (c) {
      final nis = Path()
        ..moveTo(446, 360)
        ..lineTo(446, 170)
        ..cubicTo(450, 110, 500, 84, 540, 56)
        ..cubicTo(580, 84, 630, 110, 634, 170)
        ..lineTo(634, 360)
        ..close();
      final d = Path.combine(
        PathOperation.difference,
        Path()..addRect(const Rect.fromLTRB(330, -60, 840, 360)),
        nis,
      );
      c.drawPath(nis, Paint()..color = const Color(0xFF0E0504));
      c.drawPath(d, _zTas(-20, 360, koyu: 0.2));
      c.drawPath(d, _aOyma(0.5, 1.4));
      _mKusak(c, const Offset(368, 30), const Offset(368, 350), 26, const [
        _Mo.lale,
        _Mo.goz,
      ], a: 0.7);
      _mKusak(c, const Offset(414, 40), const Offset(414, 350), 20, const [
        _Mo.yildiz,
        _Mo.koc,
      ], a: 0.6);
      _mKusak(c, const Offset(666, 40), const Offset(666, 350), 20, const [
        _Mo.yildiz,
        _Mo.koc,
      ], a: 0.6);
      _mKusak(c, const Offset(712, 30), const Offset(712, 350), 26, const [
        _Mo.lale,
        _Mo.goz,
      ], a: 0.7);
    }),
  );
  // İçerideki ayna.
  _rIsik(c, const Offset(540, 216), 130, 0.7 * ac, const Color(0xFFE8F0D8));
  _rAyna(c, const Offset(540, 352), 132, 0.05 * math.sin(t), 0.35 + 0.5 * ac);
  // Kapı kanatları menteşesinde daralır.
  for (final y in const [-1.0, 1.0]) {
    c.save();
    c.translate(540 + y * 94, 0);
    c.scale(-y * (1 - 0.86 * ac), 1);
    c.clipPath(
      Path()
        ..moveTo(0, 360)
        ..lineTo(0, 170)
        ..cubicTo(4, 110, 54, 84, 94, 56)
        ..lineTo(94, 360)
        ..close(),
    );
    c.drawRect(const Rect.fromLTRB(0, 40, 94, 360), _zTas(60, 360, koyu: 0.6));
    c.drawRect(const Rect.fromLTRB(5, 60, 90, 354), _aOyma(0.5, 1.4));
    for (var i = 0; i < 4; i++) {
      _mCiz(
        c,
        i.isEven ? _Mo.yildiz : _Mo.rumi,
        Offset(48, 150.0 + i * 56),
        17,
        a: 0.8,
      );
    }
    c.restore();
  }
  _zOva(c, _rDuz, koyu: 1);
  _rYuru(
    c,
    t,
    k,
    60,
    330,
    _rDuz,
    k1: 0.62,
    s: 1.85,
    raise: 0.4 * _span(k, 0.7, 0.8),
  );
}

// ================================================================== 4 Ağrı

/// "Terk edilmiş bir ağıla sığındı; ateşböceklerini göğsüne bastırdı."
void _rIpler(Canvas c, double t, double k) {
  double y(double x) => 366 - 0.27 * x + 4 * math.sin(x / 34);
  _zHava(c, 0.9, t, yildiz: 0);
  _dDag(c, const Offset(560, 40), 700, 350, 0.45, tohum: 111);
  _dKarYer(c, y, koyu: 0.3);
  c.drawPicture(
    _sakli('agil', (c) {
      c.translate(0, -15);
      c.drawRect(
        const Rect.fromLTRB(600, 118, 760, 220),
        _zTas(118, 210, koyu: 0.4),
      );
      for (var j = 0; j < 5; j++) {
        c.drawLine(
          Offset(600, 134.0 + j * 17),
          Offset(760, 132.0 + j * 17),
          _aOyma(0.25, 1),
        );
      }
      _aPencere(c, 640, 148, 40, 62, Paint()..color = const Color(0xFF0E0504));
      c.drawPath(
        Path()
          ..moveTo(586, 122)
          ..quadraticBezierTo(680, 80, 776, 116)
          ..lineTo(772, 128)
          ..quadraticBezierTo(680, 98, 590, 132)
          ..close(),
        Paint()..color = const Color(0xFFDCA260),
      );
      _mKusak(c, const Offset(690, 150), const Offset(752, 150), 14, const [
        _Mo.koc,
        _Mo.goz,
      ], a: 0.6);
    }),
  );
  for (var i = 0; i < 6; i++) {
    final x = 60.0 + i * 100;
    c.drawLine(
      Offset(x, y(x) + 6),
      Offset(x + 3, y(x) - 52),
      _stroke(Paint()..color = const Color(0xFF1C0D07), 5),
    );
    if (i < 5) {
      final e = Offset(x + 103, y(x + 100) - 48);
      c.drawPath(
        Path()
          ..moveTo(x + 3, y(x) - 48)
          ..quadraticBezierTo(
            x + 53,
            y(x + 50) - 36 + 5 * math.sin(t * 6 + i),
            e.dx,
            e.dy,
          ),
        _stroke(Paint()..color = const Color(0xFF8A5A30), 2.6),
      );
    }
  }
  final x = _rYuru(
    c,
    t,
    k,
    70,
    656,
    y,
    k1: 0.72,
    s: 1.6,
    raise: 0.7 * (1 - _span(k, 0.68, 0.74)),
    kneel: _gEase(_span(k, 0.76, 0.86)),
  );
  _rIsik(c, Offset(x, y(x) - 40), 80, 0.7 * _span(k, 0.80, 0.92));
  _dKar(c, t, 1, 0.95, n: 90);
}

/// "'Işığını neden koruyorsun?' 'Ustam için.'"
void _rAkori(Canvas c, double t, double k) {
  _zHava(c, 0.6, t, yildiz: 12);
  _dDag(c, const Offset(560, 60), 620, 350, 0.42, tohum: 112);
  c.drawPicture(
    _sakli('manastir', (c) {
      c.drawRect(
        const Rect.fromLTRB(596, 190, 770, 360),
        _zTas(190, 350, koyu: 0.3),
      );
      c.drawRect(const Rect.fromLTRB(596, 190, 770, 360), _aOyma(0.45, 1.3));
      c.drawRect(
        const Rect.fromLTRB(656, 118, 712, 192),
        _zTas(118, 192, koyu: 0.3),
      );
      c.drawPath(
        Path()..addPolygon(const [
          Offset(648, 120),
          Offset(684, 62),
          Offset(720, 120),
        ], true),
        _zTas(62, 120, koyu: 0.5),
      );
      c.drawLine(
        const Offset(684, 62),
        const Offset(684, 42),
        _stroke(Paint()..color = const Color(0xFF1C0D07), 3),
      );
      c.drawLine(
        const Offset(677, 49),
        const Offset(691, 49),
        _stroke(Paint()..color = const Color(0xFF1C0D07), 3),
      );
      for (final x in const [668.0, 690.0]) {
        _aPencere(c, x, 134, 10, 26, Paint()..color = _zIsik);
      }
      _aPencere(c, 656, 262, 56, 90, Paint()..color = _zIsik);
      _mKusak(c, const Offset(604, 212), const Offset(762, 212), 20, const [
        _Mo.agac,
        _Mo.goz,
      ], a: 0.7);
    }),
  );
  _dKarYer(c, _rDuz, koyu: 0.35);
  // Nuh'un asmaları.
  c.drawPicture(
    _sakli('asmalar', (c) {
      for (var i = 0; i < 4; i++) {
        final x = 50.0 + i * 86;
        _wKok(
          c,
          _wKivrim(Offset(x, 354), Offset(x + 10, 262), 9, i * 1.4, 10),
          9,
          5,
        );
        _wKok(
          c,
          _wKivrim(Offset(x - 38, 266), Offset(x + 52, 262), 0, 0, 8),
          5,
          3,
        );
        for (var j = 0; j < 5; j++) {
          final o = Offset(x - 32 + j * 19, 262 - (j % 2) * 7);
          c.drawPath(
            Path()
              ..moveTo(o.dx, o.dy - 11)
              ..lineTo(o.dx + 6, o.dy - 4)
              ..lineTo(o.dx + 12, o.dy)
              ..lineTo(o.dx + 4, o.dy + 9)
              ..lineTo(o.dx - 4, o.dy + 9)
              ..lineTo(o.dx - 12, o.dy)
              ..lineTo(o.dx - 6, o.dy - 4)
              ..close(),
            Paint()
              ..color = j.isEven
                  ? const Color(0xFF4A5A28)
                  : const Color(0xFF6A5A28),
          );
        }
        for (var j = 0; j < 9; j++) {
          c.drawCircle(
            Offset(
              x + 6 + (j % 3 - 1) * 7.0 * (1 - (j ~/ 3) * 0.3),
              280.0 + (j ~/ 3) * 7,
            ),
            4,
            Paint()..color = const Color(0xFF6A2438),
          );
        }
      }
    }),
  );
  final cek = _gEase(_span(k, 0.70, 0.86));
  final p = _DeriPose(
    egim: 0.05,
    bas: 0.16,
    omuzOn: 0.4 + 0.5 * (1 - cek),
    dirsekOn: 0.5,
    omuzArka: 0.7,
    dirsekArka: 0.5,
  );
  final yer = Offset(560 - 70 * cek, 358);
  _rIsik(c, yer.translate(0, -110), 150, 0.5, const Color(0xFFD8E8F0));
  _Deri.ciz(c, yer, 206, _dAyaz, p, flip: true, nur: 0.5);
  _dAsa(
    c,
    _Deri.elArka(yer, 206, _dAyaz, p, flip: true),
    Offset(yer.dx - 34, 358),
    1.2,
  );
  final x =
      _agLerp(60, 400, _span(k, 0.02, 0.36)) +
      230 * _gEase(_span(k, 0.84, 1.0));
  _agSaye(c, Offset(x, _rDuz(x) + 5), 1.75, t, 1);
  _dKar(c, t, 0.1, 0.7, n: 34);
}

// ================================================================== 5 Gemi

/// "Aslanın gölgesi aslanına, kuşun gölgesi kuşuna koştu."
void _rAmbarlar(Canvas c, double t, double k) {
  final ac = _gEase(_span(k, 0.28, 0.44)), kav = _gEase(_span(k, 0.40, 0.66));
  _nAmbar(c);
  _rIsik(c, const Offset(420, 260), 240, 0.6 * kav);
  _nHayvan(
    c,
    MythShapes.lion,
    Offset(690 - 262 * kav, 348),
    100,
    const Color(0xFF000000),
    sol: true,
    golge: true,
    a: 0.45,
  );
  _nHayvan(
    c,
    MythShapes.lion,
    const Offset(420, 352),
    98,
    const Color(0xFFB4773A),
    isik: 0.4 * kav,
  );
  final kz = Offset(700 - 180 * kav, 150 + 26 * kav);
  _zGolge(
    c,
    0.6 * (1 - 0.5 * kav),
    () => _fKus(c, kz + Offset(10 * math.sin(t * 3), 0), 1.1, t * 9, 1, yat: 0),
  );
  _fKus(c, Offset(520, 178 + 6 * math.sin(t * 3)), 1.1, t * 9 + 1, 1);
  c.save();
  c.clipRect(const Rect.fromLTRB(-60, -60, 840, 356));
  c.translate(0, -300 * ac);
  _nKafes(c, const Rect.fromLTRB(606, 160, 772, 350));
  c.restore();
  for (var i = 0; i < 16 && kav > 0.4; i++) {
    final q = (t * 0.6 + i / 16) % 1;
    _fPirilti(
      c,
      Offset(330 + (i * 41 % 240), 330 - 190 * q),
      4,
      kav * math.sin(math.pi * q),
    );
  }
  _rYuru(
    c,
    t,
    k,
    60,
    250,
    (x) => 350,
    k1: 0.26,
    raise: 0.7 * _gEase(_span(k, 0.26, 0.32)),
    s: 1.8,
  );
}

/// "Su yükseldi, Sâye'yi kucaklayıp güverteye taşıdı."
void _rKuyuSuyu(Canvas c, double t, double k) {
  final y = 336 - 190 * _gEase(_span(k, 0.34, 0.92));
  _rOda(
    c,
    'gemi kuyusu',
    Path()
      ..moveTo(206, 470)
      ..lineTo(212, 160)
      ..quadraticBezierTo(214, 90, 180, -80)
      ..lineTo(610, -80)
      ..quadraticBezierTo(570, 90, 572, 160)
      ..lineTo(580, 470)
      ..close(),
  );
  for (final x in const [160.0, 626.0]) {
    _mKusak(c, Offset(x, 20), Offset(x, 390), 24, const [
      _Mo.su,
      _Mo.eli,
    ], a: 0.4);
  }
  _rIsik(c, const Offset(392, 40), 220, 0.7);
  c.save();
  c.clipRect(const Rect.fromLTRB(208, -80, 578, 470));
  _rIsik(c, Offset(470, y - 60), 170, 0.7);
  _wAkAna(c, Offset(476, y + 6), 0.86, t, 0.5 + 0.4 * math.sin(t * 0.8));
  final sy = math.min(y + 14, 350.0);
  PerdeSaye.riding = k > 0.34;
  _agSaye(
    c,
    Offset(312, sy + 4 * math.sin(t * 1.6)),
    1.75,
    t,
    1,
    raise: 0.5 * _span(k, 0.34, 0.5),
  );
  PerdeSaye.riding = false;
  _wSu(c, y, t);
  _wHalka(c, Offset(312, y + 8), t, 0.8);
  _wHalka(c, Offset(476, y + 10), t, 0.7);
  c.restore();
}

/// "Güverte boştu… Yumruklarını sıktı: 'Bir dahakine yetişeceğim.'"
void _rGuverte(Canvas c, double t, double k) {
  _zHava(c, 0.95, t, yildiz: 30);
  _zAy(c, const Offset(160, 84), 26);
  _dDag(c, const Offset(600, 180), 520, 330, 0.5, tohum: 113);
  c.drawPicture(
    _sakli('guverte', (c) {
      final p = Path()
        ..moveTo(-60, 470)
        ..lineTo(-60, 340)
        ..quadraticBezierTo(390, 372, 840, 316)
        ..lineTo(840, 470)
        ..close();
      c.drawPath(p, _zTas(320, 410, koyu: 0.2));
      c.drawPath(p, _aOyma(0.5, 1.4));
      for (var i = 0; i < 15; i++) {
        c.drawLine(
          Offset(-40.0 + i * 60, 340),
          Offset(-60.0 + i * 64, 470),
          _aOyma(0.18, 1.1),
        );
      }
      _mZemin(
        c,
        (x) => 340 + 0.0868 * (x + 60) - 0.000127 * (x + 60) * (x + 60),
        const [_Mo.su, _Mo.eli],
        a: 0.4,
      );
      // Boş kandillik: zinciri kopuk.
      c.drawLine(
        const Offset(560, 350),
        const Offset(560, 196),
        _stroke(Paint()..color = const Color(0xFF1C0D07), 9),
      );
      c.drawLine(
        const Offset(560, 200),
        const Offset(620, 184),
        _stroke(Paint()..color = const Color(0xFF1C0D07), 7),
      );
      _mCiz(c, _Mo.yildiz, const Offset(560, 188), 13, a: 0.85);
    }),
  );
  _yZincirCiz(
    c,
    const Offset(616, 186),
    Offset(620 + 5 * math.sin(t * 1.2), 240),
    0,
    s: 0.9,
  );
  c.drawCircle(
    const Offset(622, 264),
    20,
    _aOyma(0.25 + 0.12 * math.sin(t * 2), 1.4),
  );
  // Uzaklaşan fenerler.
  for (var i = 0; i < 4; i++) {
    _rIsik(
      c,
      Offset(700 + i * 18 + 60 * k, 298 - i * 3 - 14 * k),
      13,
      0.8 * (1 - 0.6 * k),
      Cartoon.danger,
    );
  }
  final x = _agLerp(40, 440, _span(k, 0.03, 0.44));
  _agSaye(c, Offset(x, 356), 1.85, t, 1, fist: _gEase(_span(k, 0.62, 0.72)));
}

// ================================================================ 6 Nemrut

/// "Ayağının altında yer yarılıyor, sonra yeniden kapanıyordu."
void _rYarilan(Canvas c, double t, double k) {
  _zHava(c, 0.7, t, yildiz: 20);
  _tTumulus(c, 420, 350, 360, 240, uzak: 0.35);
  // Başsız tanrılar.
  c.save();
  c.clipRect(const Rect.fromLTRB(-60, 206, 840, 470));
  for (var i = 0; i < 5; i++) {
    _tHeykel(c, 84.0 + i * 156, 352, 196, 0.2);
  }
  c.restore();
  _dKarYer(c, _tYer, koyu: 0.3);
  for (final (i, tur) in const [(0, 1), (1, 3), (2, 2)]) {
    _tBas(
      c,
      Offset(166.0 + i * 236, 366),
      58,
      tur,
      t,
      rot: 0.3 - i * 0.3,
      koyu: 0.2,
    );
  }
  for (var i = 0; i < 4; i++) {
    final a = math.max(
      0.0,
      math.sin(math.pi * _span(k, 0.19 + i * 0.235, 0.46 + i * 0.235)),
    );
    if (a <= 0) continue;
    final x = 130.0 + i * 170;
    final p = Path()
      ..moveTo(x - 34 * a, _tYer(x))
      ..lineTo(x - 8, 372)
      ..lineTo(x - 16 * a, 392)
      ..lineTo(x + 4, 430)
      ..lineTo(x + 14 * a, 390)
      ..lineTo(x + 6, 372)
      ..lineTo(x + 36 * a, _tYer(x))
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 350),
          const Offset(0, 430),
          const [Color(0xFF0C0403), Color(0xFFD0702A)],
        ),
    );
    c.drawPath(p, _aOyma(0.5, 1.2));
  }
  final x = _agLerp(40, 740, _span(k, 0.02, 0.98));
  _agSaye(c, Offset(x, _tYer(x) + 5), 1.7, t, 1);
}

/// "Taş kartalın gözünden süzüldü… gizli bir yol buldu."
void _rTasKartal(Canvas c, double t, double k) {
  final gun = _gEase(_span(k, 0.5, 1.0));
  _zHava(c, 0.7 * (1 - gun), t, yildiz: 16);
  _tSafak(c, gun, m: const Offset(700, 300));
  _tTumulus(c, 200, 350, 330, 230, uzak: 0.4);
  _tBas(c, const Offset(250, 356), 250, 2, t, koyu: 0.1);
  c.drawPicture(
    _sakli('dogu terasi', (c) {
      for (var i = 0; i < 6; i++) {
        final r = Rect.fromLTRB(470 + i * 46.0, 352 - i * 20.0, 840, 380);
        c.drawRect(r, _tTas(250, 370, koyu: 0.5 - i * 0.05));
        c.drawLine(r.topLeft, r.topRight, _aOyma(0.45, 1.2));
        c.drawLine(r.topLeft, r.bottomLeft, _tCizgi(1.4));
      }
      _mKusak(c, const Offset(706, 268), const Offset(830, 268), 15, const [
        _Mo.yildiz,
        _Mo.cinte,
      ], a: 0.6);
    }),
  );
  _dKarYer(c, _tYer, koyu: 0.3);
  final su = _gEase(_span(k, 0.10, 0.42));
  if (su < 1) {
    _wingedSaye(
      c,
      Offset(276 + 160 * su, 190 + 164 * su * su),
      0.7 + 0.85 * su,
      t,
      1,
      spread: 1 - 0.7 * _span(su, 0.8, 1),
      flap: 0.1,
      rot: 0.4 * (1 - su),
      fly: true,
    );
  } else {
    final x = _agLerp(436, 740, _span(k, 0.44, 0.96));
    final b = ((x - 470) / 46).floor().clamp(-1, 5);
    _wingedSaye(
      c,
      Offset(x, b < 0 ? _tYer(x) + 4 : 354 - b * 20.0),
      1.55,
      t,
      1,
      spread: 0.2,
      flap: 0.02,
    );
  }
}

// ============================================================= 7 Gün doğumu

/// "Her adımında dağ sarsıldı… gölgelerinin arasından kaçtı."
void _rTasDev(Canvas c, double t, double k) {
  final vur = math.pow(math.sin(t * 2).abs(), 8).toDouble();
  c.save();
  c.translate(0, 4 * vur * math.sin(t * 43));
  _zHava(c, 0.55, t, yildiz: 14);
  _tSafak(c, 0.35, m: const Offset(120, 320));
  _tTumulus(c, 300, 350, 380, 220, uzak: 0.4);
  // Gölgesi beze ondan büyük düşer.
  _zGolge(
    c,
    0.4,
    () =>
        _tDev(c, Offset(470 - 60 * k, 352), 1.75, t, 1, adim: math.sin(t * 2)),
  );
  _tDev(c, Offset(560 - 90 * k, 356), 1.24, t, 1, adim: math.sin(t * 2));
  _dKarYer(c, _tYer, koyu: 0.35);
  for (var i = 0; i < 14; i++) {
    final q = (t * 0.9 + i * 0.173) % 1;
    c.drawCircle(
      Offset(330 + (i * 53 % 330), 354 - 60 * math.sin(math.pi * q)),
      3 + i % 3,
      Paint()..color = const Color(0xFF2A140A).withValues(alpha: 1 - q),
    );
  }
  // Sivrisinek gibi bir o yana bir bu yana.
  final o = Offset(
    250 + 210 * math.sin(k * 11),
    262 + 62 * math.sin(k * 17 + 1),
  );
  for (var i = 1; i < 9; i++) {
    final kk = k - i * 0.006;
    c.drawCircle(
      Offset(250 + 210 * math.sin(kk * 11), 230 + 62 * math.sin(kk * 17 + 1)),
      2.4,
      _hole(0.7 * (1 - i / 9)),
    );
  }
  _wingedSaye(c, o, 1.2, t, 1, spread: 1, flap: 0.5, rot: 0.3, fly: true);
  c.restore();
}

/// "Güneşin ilk ışığı taş yüzlere değerken Sâye ışığa dokundu."
void _rIlkIsik(Canvas c, double t, double k) {
  final gun = _gEase(_span(k, 0.0, 0.7)), dok = _gEase(_span(k, 0.60, 0.72));
  _tSafak(c, 0.3 + 0.7 * gun, m: const Offset(390, 330));
  _kGunes(c, Offset(390, 350 - 130 * gun), 46, t, 1);
  for (final (i, (x, h)) in const [
    (70.0, 150.0),
    (190.0, 176.0),
    (300.0, 146.0),
  ].indexed) {
    _tBas(
      c,
      Offset(x, 360),
      h,
      i,
      t,
      goz: gun,
      bak: 0.7,
      koyu: 0.35 * (1 - gun),
    );
  }
  _dKarYer(c, _tYer, koyu: 0.25 * (1 - gun));
  _aSet(c, const Rect.fromLTRB(560, 304, 640, 358), 1);
  _mCiz(c, _Mo.yildiz, const Offset(600, 330), 14, a: 0.8);
  _rIsik(c, const Offset(600, 280), 80 + 190 * dok, 0.95);
  _aAlev(c, const Offset(600, 304), 0.34 + 0.12 * dok, t, 1, 121);
  _tKandilci(
    c,
    Offset(700 + 90 * dok, 358),
    2.1,
    t,
    0.3,
    sol: dok < 0.4,
    isik: 1 - 0.6 * dok,
  );
  final x = _agLerp(400, 524, _span(k, 0.3, 0.58));
  _agSaye(
    c,
    Offset(x, _tYer(x) + 5),
    1.8,
    t,
    1,
    raise: 0.9 * _gEase(_span(k, 0.54, 0.64)),
  );
}

// =============================================================== 8 Kar yolu

/// "Gökbörü'nün izinde yürüyene kimse dokunamazdı."
void _rKurtIzi(Canvas c, double t, double k) {
  _zHava(c, 0.95, t, yildiz: 22);
  _zAy(c, const Offset(610, 80), 28);
  c.drawPicture(
    _sakli('kurt ormani', (c) {
      c.saveLayer(null, Paint()..color = const Color(0x80000000));
      for (var i = 0; i < 18; i++) {
        _wCam(c, -30 + i * 50.0, 350, 120.0 + (i * 47 % 70));
      }
      c.restore();
    }),
  );
  _gSis(c, 220, 350, 0.4);
  // Kurtlar kıyıdan bakar, dokunmaz.
  for (final (x, s, h) in const [
    (150.0, false, 74.0),
    (430.0, true, 70.0),
    (680.0, true, 82.0),
  ]) {
    _katman2(
      c,
      0.62,
      () => _yKurt(c, Offset(x, 346), h, t + x, guc: 0, sol: s, egil: 0.4),
    );
  }
  _dKarYer(c, _rDuz, koyu: 0.3);
  final x = _agLerp(60, 640, _span(k, 0.02, 0.98));
  for (var i = 0; i < 17; i++) {
    final px = 40.0 + i * 46;
    final o = Offset(px, _rDuz(px) + (i.isEven ? 8 : 13));
    final a =
        0.45 + 0.4 * math.sin(t * 2 - i * 0.7).abs() + (px < x ? 0.15 : 0);
    _rIsik(c, o, 17, 0.55 * a, const Color(0xFFBFE4FF));
    _mCiz(c, _Mo.kurt, o, 6, r: const Color(0xFFD8F0FF), a: math.min(1, a));
  }
  _agSaye(c, Offset(x, _rDuz(x) + 5), 1.75, t, 1);
  c.drawPicture(
    _sakli('kurt ormani on', (c) {
      _wCam(c, 20, 390, 300);
      _wCam(c, 770, 390, 330);
    }),
  );
  _dKar(c, t, 0.15, 0.85, n: 44);
}

/// "Ocağı sönmeye yüz tutmuş bir hana sığındı."
void _rHanaVaris(Canvas c, double t, double k) {
  _zHava(c, 0.85, t, yildiz: 24);
  _dDag(c, const Offset(190, 70), 480, 350, 0.34, tohum: 114);
  _dDag(c, const Offset(520, 104), 440, 350, 0.40, tohum: 115);
  _dKarYer(c, _rDuz, koyu: 0.3);
  c.drawPicture(
    _sakli('donmus gol', (c) {
      final p = Path()..addOval(const Rect.fromLTRB(-10, 344, 400, 380));
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 344),
            const Offset(0, 380),
            const [Color(0xFFD8B078), Color(0xFF6A4E38)],
          ),
      );
      c.drawPath(p, _aOyma(0.6, 1.2));
      for (var i = 0; i < 9; i++) {
        c.drawLine(
          Offset(30 + i * 40.0, 350),
          Offset(52 + i * 36.0, 374),
          _stroke(Paint()..color = const Color(0x55301808), 1),
        );
      }
    }),
  );
  c.drawPicture(
    _sakli('yol hani', (c) {
      c.drawRect(
        const Rect.fromLTRB(520, 218, 770, 364),
        _zTas(218, 360, koyu: 0.35),
      );
      c.drawRect(const Rect.fromLTRB(520, 218, 770, 364), _aOyma(0.45, 1.3));
      _aPencere(c, 602, 252, 78, 108, Paint()..color = _zIsik);
      _aPencere(c, 546, 268, 26, 40, Paint()..color = const Color(0xFFD08A48));
      _aPencere(c, 712, 268, 26, 40, Paint()..color = const Color(0xFFD08A48));
      _mKusak(c, const Offset(528, 236), const Offset(762, 236), 19, const [
        _Mo.goz,
        _Mo.koc,
      ], a: 0.75);
      c.drawRect(
        const Rect.fromLTRB(716, 160, 744, 220),
        _zTas(160, 220, koyu: 0.5),
      );
      c.drawPath(
        Path()
          ..moveTo(506, 222)
          ..quadraticBezierTo(640, 176, 784, 220)
          ..lineTo(784, 226)
          ..quadraticBezierTo(640, 198, 506, 230)
          ..close(),
        Paint()..color = const Color(0xFFDCA260),
      );
    }),
  );
  _gDuman(c, const Offset(730, 160), t, 0.5, s: 0.7);
  _rIsik(c, const Offset(641, 320), 110, 0.55 + 0.1 * math.sin(t * 5));
  final x = _agLerp(40, 630, _span(k, 0.02, 0.86));
  _katman2(
    c,
    1 - _span(k, 0.84, 0.94),
    () => _agSaye(c, Offset(x, _rDuz(x) + 6), 1.7, t, 1),
  );
  _dKar(c, t, 0.3, 0.9, n: 54);
}

// ============================================================= 9 Palandöken

/// "'Al, yolun açık olsun.'"
void _rKizakAl(Canvas c, double t, double k) {
  double y(double x) => x < 470
      ? 316 + 3 * math.sin(x / 40)
      : 316 + 0.0026 * (x - 470) * (x - 470) + 3 * math.sin(x / 40);
  final ver = _gEase(_span(k, 0.24, 0.46)),
      bin = _span(k, 0.60, 0.66),
      git = _span(k, 0.68, 1.0);
  _zHava(c, 0.75, t, yildiz: 20);
  _dDag(c, const Offset(600, 90), 560, 350, 0.42, tohum: 116);
  _dKarYer(c, y, koyu: 0.3);
  // Ejderin sırt dikenleri kardan çıkar.
  for (var i = 0; i < 7; i++) {
    final x = 520.0 + i * 46;
    _Deri(c, 1)._deri(
      Path()
        ..moveTo(x - 11, y(x) + 4)
        ..quadraticBezierTo(x - 4, y(x) - 14, x - 8, y(x) - 30)
        ..quadraticBezierTo(x + 9, y(x) - 14, x + 13, y(x) + 6)
        ..close(),
      const Color(0xFF9A2E22),
    );
  }
  c.drawPicture(
    _sakli('kervanci kulubesi', (c) {
      c.drawRect(
        const Rect.fromLTRB(20, 216, 150, 322),
        _zTas(216, 320, koyu: 0.4),
      );
      for (var j = 0; j < 6; j++) {
        c.drawLine(
          Offset(20, 232.0 + j * 16),
          Offset(150, 232.0 + j * 16),
          _aOyma(0.3, 1.1),
        );
      }
      c.drawPath(
        Path()..addPolygon(const [
          Offset(4, 220),
          Offset(85, 158),
          Offset(168, 220),
        ], true),
        Paint()..color = const Color(0xFFDCA260),
      );
      _aPencere(c, 68, 250, 40, 70, Paint()..color = _zIsik);
      _mCiz(c, _Mo.koc, const Offset(88, 200), 12, r: const Color(0xFF6A3A1C));
    }),
  );
  const ky = Offset(216, 322);
  final p = _DeriPose(
    egim: 0.10 * ver,
    omuzOn: 0.5 + 0.7 * ver,
    dirsekOn: 0.4,
    omuzArka: 0.2 + 0.7 * ver + 0.9 * git,
    dirsekArka: 0.3,
  );
  _Deri.ciz(c, ky, 164, _vEr, p);
  final gx = 336 + 520 * git * git;
  if (git < 1) {
    _rKizak(
      c,
      Offset(_agLerp(270, gx, ver), y(gx) + 2 - 26 * math.sin(math.pi * ver)),
      math.atan((y(gx + 8) - y(gx - 8)) / 16) * git.sign,
      t,
      binili: bin >= 1,
    );
  }
  if (bin < 1)
    _agSaye(
      c,
      Offset(_agLerp(470, 340, bin), y(400) + 3 - 20 * math.sin(math.pi * bin)),
      1.6,
      t,
      1,
      flip: bin == 0,
      raise: 0.6 * ver,
    );
  _dKar(c, t, 0.2, 0.85, n: 44);
}

/// "Tümsekte havalandı; bir an uçtu, sonra Erzurum'a doğru süzüldü."
void _rEjderSirti(Canvas c, double t, double k) {
  double y(double x) =>
      206 +
      0.21 * x -
      46 * math.exp(-math.pow((x - 380) / 46, 2).toDouble()) +
      4 * math.sin(x / 33);
  _zHava(c, 0.9, t, yildiz: 26);
  _dDag(c, const Offset(160, 60), 460, 350, 0.45, tohum: 117);
  _yErzurumKent(c, const Offset(640, 330));
  // Fenerli balonlar.
  for (var i = 0; i < 6; i++) {
    final o = Offset(
      70 + i * 126.0 + 6 * math.sin(t * 0.6 + i),
      66 + (i * 37 % 44) + 5 * math.sin(t * 0.9 + i),
    );
    _rIsik(c, o, 44, 0.75);
    _Deri(c, 1, 0.3)._deri(
      Path()
        ..moveTo(o.dx - 8, o.dy + 15)
        ..cubicTo(o.dx - 21, o.dy, o.dx - 14, o.dy - 19, o.dx, o.dy - 19)
        ..cubicTo(o.dx + 14, o.dy - 19, o.dx + 21, o.dy, o.dx + 8, o.dy + 15)
        ..close(),
      const Color(0xFFC05A2A),
    );
    _mCiz(c, i.isEven ? _Mo.yildiz : _Mo.lale, o.translate(0, -3), 8);
  }
  _dKarYer(c, y, koyu: 0.3);
  for (var i = 0; i < 14; i++) {
    final x = 24.0 + i * 54;
    if ((x - 380).abs() < 40) continue;
    _Deri(c, 1)._deri(
      Path()
        ..moveTo(x - 9, y(x) + 5)
        ..quadraticBezierTo(x - 5, y(x) - 10, x - 9, y(x) - 22)
        ..quadraticBezierTo(x + 7, y(x) - 10, x + 11, y(x) + 7)
        ..close(),
      const Color(0xFF9A2E22),
    );
  }
  final x = _agLerp(-40, 800, _span(k, 0.02, 0.96));
  final h = x < 380 || x > 600 ? 0.0 : 96 * math.sin(math.pi * (x - 380) / 220);
  final yy = x < 380 || x > 600
      ? y(x)
      : _agLerp(y(380), y(600), (x - 380) / 220);
  for (var i = 0; i < 10; i++) {
    final q = (t * 1.8 + i / 10) % 1;
    if (h > 0) break;
    c.drawCircle(
      Offset(x - 40 - 60 * q, yy - 20 * math.sin(math.pi * q)),
      2 + 5 * q,
      Paint()..color = const Color(0xFFE8B878).withValues(alpha: 0.8 * (1 - q)),
    );
  }
  _rKizak(
    c,
    Offset(x, yy - h),
    h > 0 ? 0.24 - 0.5 * math.cos(math.pi * (x - 380) / 220) : 0.21,
    t,
  );
  _dKar(c, t, 0.7, 0.9, n: 50);
}

// ================================================================== 10 Çığ

/// "Çığ başının üstünden gürleyerek geçip gitti."
void _rKayaDibi(Canvas c, double t, double k) {
  final ak = _span(k, 0.10, 0.18) * (1 - _span(k, 0.62, 0.76));
  c.save();
  c.translate(3 * ak * math.sin(t * 47), 2 * ak * math.cos(t * 41));
  _zHava(c, 0.8, t, yildiz: 18);
  _dDag(c, const Offset(560, 80), 620, 350, 0.42, tohum: 118);
  _dKarYer(c, _rDuz, koyu: 0.35);
  _rIsik(c, const Offset(420, 300), 150, 0.6);
  _yKurt(c, const Offset(486, 356), 96, t, guc: 0, sol: true, egil: 0.4 * ak);
  _agSaye(
    c,
    const Offset(382, 356),
    1.65,
    t,
    1,
    kneel: math.max(ak, 1 - _span(k, 0.80, 0.88)),
    raise: 0.7 * _gEase(_span(k, 0.86, 0.94)),
  );
  c.drawPicture(
    _sakli('siper kaya', (c) {
      final p = Path()
        ..moveTo(150, 380)
        ..lineTo(186, 250)
        ..lineTo(250, 196)
        ..lineTo(420, 178)
        ..lineTo(600, 206)
        ..lineTo(604, 224)
        ..lineTo(470, 232)
        ..lineTo(330, 250)
        ..lineTo(296, 380)
        ..close();
      c.drawPath(p, _zTas(180, 370, koyu: 0.4));
      c.drawPath(p, _aOyma(0.45, 1.4));
      _mKusak(c, const Offset(256, 220), const Offset(560, 208), 18, const [
        _Mo.kurt,
        _Mo.goz,
      ], a: 0.5);
    }),
  );
  // Üstünden akan kar.
  if (ak > 0) {
    for (var i = 0; i < 46; i++) {
      final q = (t * 0.9 + i * 0.6180339) % 1;
      final x = -120 + 1080 * q;
      final yy = x < 230
          ? 120.0 + 30 * math.sin(i * 1.0)
          : (x < 600
                ? 128.0 + 26 * math.sin(i * 1.3)
                : 128 + (x - 600) * 0.95 + 26 * math.sin(i * 1.3));
      _yToz(c, Offset(x, yy), 46.0 + (i * 19 % 26), t * 2.2 + i, ak);
    }
  }
  c.restore();
  _dKar(c, t, 0.4, 0.9, n: 50);
}

// =============================================================== 11 Periler

/// "Kayaya oyulmuş kiliselerin arasında periler dans ediyordu."
void _rPeriDansi(Canvas c, double t, double k) {
  _zVadi(c, t, ay: const Offset(610, 76));
  c.drawPicture(
    _sakli('oyma kilise', (c) {
      final p = Path()
        ..moveTo(520, 372)
        ..lineTo(536, 214)
        ..quadraticBezierTo(566, 150, 640, 130)
        ..quadraticBezierTo(730, 124, 800, 176)
        ..lineTo(860, 372)
        ..close();
      c.drawPath(p, _zTas(130, 366, koyu: 0.2));
      c.drawPath(p, _aOyma(0.4, 1.3));
      for (final (x, w, y0) in const [
        (566.0, 34.0, 268.0),
        (622.0, 60.0, 240.0),
        (706.0, 34.0, 268.0),
      ]) {
        _aPencere(c, x, y0, w, 356 - y0, Paint()..color = _zIsik);
      }
      for (var i = 0; i < 5; i++) {
        _aPencere(c, 572 + i * 36.0, 196, 13, 22, Paint()..color = _zIsik);
      }
      _mKusak(c, const Offset(556, 178), const Offset(752, 178), 14, const [
        _Mo.goz,
        _Mo.yildiz,
      ], a: 0.7);
    }),
  );
  _zOva(c, _zYer, koyu: 0.3);
  for (var i = 0; i < 6; i++) {
    final q = t * 0.7 + i * math.pi / 3;
    _zPeri(
      c,
      Offset(330 + 170 * math.cos(q), 170 + 62 * math.sin(q)),
      0.52,
      t + i,
      sol: math.sin(q) > 0,
      uzat: 0.8,
    );
  }
  _rYuru(c, t, k, 50, 300, _zYer, s: 1.7);
  _zKelebekler(c, t, 1);
}

/// "Albastı tısladı ama bir adım bile yaklaşamadı."
void _rDemirArdi(Canvas c, double t, double k) {
  final gel = _gEase(_span(k, 0.04, 0.44)), kork = _gEase(_span(k, 0.58, 0.72));
  _zVadi(c, t, gece: 1, ay: const Offset(300, 70));
  _rIsik(c, const Offset(700, 250), 360, 0.45 * gel, const Color(0xFF9A2A1C));
  _zOva(c, _zYer, koyu: 0.5);
  // Gölgesi önden uzanır.
  _zGolge(
    c,
    0.55 * gel * (1 - 0.6 * kork),
    () => _zAlbasti(
      c,
      Offset(560 - 60 * gel, 372),
      1.95,
      t,
      uzan: 0.8,
      golge: true,
    ),
  );
  _zAlbasti(
    c,
    Offset(880 - 380 * gel + 60 * kork, 356),
    1.2,
    t,
    uzan: 0.9 * (1 - kork),
    kork: kork,
  );
  _agSaye(
    c,
    const Offset(150, 358),
    1.8,
    t,
    1,
    kneel: _gEase(_span(k, 0.24, 0.34)),
    jar: 1 - 0.6 * _span(k, 0.24, 0.34),
  );
  _zDemir(c, 170, 366, 1.12);
  if (kork > 0) {
    for (var i = 0; i < 5; i++) {
      final q = (t * 0.9 + i / 5) % 1;
      c.drawArc(
        Rect.fromCircle(center: const Offset(180, 290), radius: 50 + 190 * q),
        -0.6,
        1.2,
        false,
        _stroke(_hole(0.65 * kork * (1 - q)), 2.2),
      );
    }
  }
}

/// "Ay tepeye vardığında Sâye de Uçhisar'ın doruğuna varmıştı."
void _rDoruk(Canvas c, double t, double k) {
  final c1 = _gEase(_span(k, 0.0, 0.85));
  _zHava(c, 0.95, t, yildiz: 30);
  _zAy(c, Offset(700 - 220 * c1, 250 - 176 * c1), 30);
  for (var i = 0; i < 11; i++) {
    _zBaca(
      c,
      -10 + i * 80.0,
      350,
      70.0 + (i * 37 % 50),
      24.0 + (i * 11 % 8),
      90 + i,
      uzak: 0.55,
    );
  }
  c.drawPicture(
    _sakli('uchisar doruk', (c) {
      final p = Path()
        ..addPolygon(const [
          Offset(180, 480),
          Offset(246, 330),
          Offset(290, 262),
          Offset(330, 190),
          Offset(372, 152),
          Offset(440, 148),
          Offset(476, 186),
          Offset(520, 262),
          Offset(566, 340),
          Offset(620, 480),
        ], true);
      c.drawPath(p, _zTas(150, 390, koyu: 0.3));
      c.save();
      c.clipPath(p);
      for (var j = 0; j < 7; j++) {
        for (var i = 0; i < 12; i++) {
          _aPencere(
            c,
            206 + i * 32.0 + (j.isOdd ? 14 : 0),
            186 + j * 32.0,
            11,
            16,
            Paint()
              ..color = (i * 3 + j) % 5 == 0 ? _zIsik : const Color(0xFF6E3E20),
          );
        }
      }
      c.restore();
      c.drawPath(p, _aOyma(0.45, 1.4));
    }),
  );
  _zOva(c, (x) => 372 + 3 * math.sin(x / 50), koyu: 0.6);
  // Sırttan doruğa.
  const l = [
    Offset(180, 376),
    Offset(246, 332),
    Offset(290, 264),
    Offset(330, 192),
    Offset(372, 154),
    Offset(408, 151),
  ];
  final q = c1 * (l.length - 1), i = math.min(l.length - 2, q.floor());
  _agSaye(
    c,
    Offset.lerp(l[i], l[i + 1], q - i)!,
    1.45,
    t,
    1,
    raise: 0.5 * _span(k, 0.88, 0.95),
  );
  _zPeri(c, Offset(560 - 40 * c1, 150 - 30 * c1), 0.8, t);
}

// ============================================================ 12 Derinkuyu

/// "Yuvarlak taş kapılar içeriden yuvarlanıp ona yol verdi."
void _rMahzenler(Canvas c, double t, double k) {
  _zHava(c, 0.8, t, yildiz: 14);
  c.drawPicture(
    _sakli('derinkuyu yol', (c) {
      _zKaya(c, _zUst, _zSehirYolu());
      for (var i = 0; i < 8; i++) {
        c.drawLine(
          Offset(677, 112.0 + i * 15),
          Offset(703, 112.0 + i * 15),
          _zCizgi(2.4, 0.9),
        );
      }
      // Şapel: kemerli niş, kandili; kurganlar.
      _aPencere(c, 300, 146, 34, 46, Paint()..color = const Color(0xFF6E3E20));
      _aPencere(c, 346, 146, 34, 46, Paint()..color = const Color(0xFF6E3E20));
      _mKusak(c, const Offset(270, 146), const Offset(420, 146), 9, const [
        _Mo.goz,
        _Mo.yildiz,
      ], a: 0.0 + 0.9);
      for (var i = 0; i < 5; i++) {
        _Deri(c, 1)._deri(
          Path()..addOval(Rect.fromLTWH(140.0 + i * 24, 252, 22, 27)),
          const Color(0xFFB4683A),
        );
      }
    }),
  );
  const d = [
    Offset(690, 118),
    Offset(690, 246),
    Offset(630, 278),
    Offset(400, 278),
    Offset(314, 278),
    Offset(314, 362),
    Offset(520, 362),
  ];
  final q = _span(k, 0.02, 0.98) * (d.length - 1),
      i = math.min(d.length - 2, q.floor());
  final o = Offset.lerp(d[i], d[i + 1], q - i)!;
  final k1 = _gEase(_span(k, 0.22, 0.34)), k2 = _gEase(_span(k, 0.62, 0.74));
  _zDegirmen(
    c,
    Offset(590 - 0 + 0 * k1, 250 - 64 * k1 * 0),
    22 * (1 - 0.0 * k1),
    3 * k1,
  );
  _zDegirmen(c, Offset(396 + 58 * k2, 334), 27, 2.2 * k2);
  _rIsik(c, o.translate(0, -18), 70, 0.6);
  _agSaye(c, o, 0.92, t, 1, flip: i >= 1 && i < 5);
}

/// "Uyuyan dev bir gözünü açtı… Karanlıkta iki göz parladı: Gökbörü!"
void _rTekGoz(Canvas c, double t, double k) {
  final ac = _gEase(_span(k, 0.24, 0.32)), kurt = _gEase(_span(k, 0.66, 0.84));
  _rOda(
    c,
    'dev kapisi',
    _zBirlesik([_zOda(40, 60, 470, 356, 120), _zOda(430, 180, 860, 356, 60)]),
  );
  _rIsik(c, const Offset(240, 330), 300, 0.7, const Color(0xFFFF8A3C));
  c.drawRect(
    const Rect.fromLTRB(470, 170, 840, 360),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(470, 0),
        const Offset(600, 0),
        const [Color(0x00100604), Color(0xD9100604)],
      ),
  );
  _zDev(
    c,
    const Offset(240, 396),
    250,
    t,
    on: (0.12 + 0.3 * ac, 0.95),
    arka: (-0.2, 0.4),
    adim: 3,
    rot: -math.pi / 2,
    ates: 0.45 + 0.5 * ac,
    uyku: ac > 0.5 ? 0 : 1,
  );
  final kac = _gEase(_span(k, 0.36, 0.66));
  final x = _agLerp(430, 560, kac);
  _agSaye(c, Offset(x, 358), 1.65, t, 1, flip: k < 0.36);
  _katman2(c, kurt, () {
    _rIsik(c, const Offset(712, 290), 150, 0.55, const Color(0xFF9CC4E4));
    _yKurt(c, const Offset(712, 360), 112, t, guc: 0, sol: true);
  });
  if (kurt < 1 && k > 0.5) {
    for (final xx in const [648.0, 664.0]) {
      _rIsik(
        c,
        Offset(xx, 284),
        13,
        _span(k, 0.52, 0.6) * (1 - kurt),
        const Color(0xFFD8F0FF),
      );
    }
  }
}

/// "Taze yaprak kokusu geldi. Sâye köklere uzandı."
void _rKokler(Canvas c, double t, double k) {
  _rOda(c, 'kok odasi', _wOyuk());
  _rIsik(c, const Offset(400, 6), 340, 0.95);
  c.save();
  c.clipPath(_wOyuk());
  for (var i = 0; i < 11; i++) {
    final x = 100.0 + i * 60;
    _wKok(
      c,
      _wKivrim(
        Offset(x, 20),
        Offset(
          x + 14 * math.sin(i * 2.0),
          190 + (i * 47 % 90) + (i == 5 ? 26 : 0),
        ),
        15,
        i * 1.7 + 0.25 * math.sin(t * 0.8 + i),
      ),
      15 - (i % 3) * 3,
      1.8,
    );
  }
  for (var i = 0; i < 9; i++) {
    final q = (t * 0.12 + i / 9) % 1;
    c.save();
    c.translate(360 + (i * 43 % 100) + 24 * math.sin(q * 8 + i), 30 + 310 * q);
    c.rotate(q * 9 + i);
    c.drawPath(
      Path()
        ..moveTo(-8, 0)
        ..quadraticBezierTo(0, -6, 8, 0)
        ..quadraticBezierTo(0, 6, -8, 0),
      Paint()
        ..color = const Color(0xFF6A7A30)
            .withValues(alpha: math.sin(math.pi * q)),
    );
    c.restore();
  }
  c.restore();
  _yKurt(c, const Offset(212, 356), 104, t, guc: 0, bak: 0);
  _rYuru(
    c,
    t,
    k,
    300,
    392,
    (x) => 350,
    k1: 0.3,
    s: 1.85,
    raise: 0.95 * _gEase(_span(k, 0.42, 0.58)),
  );
}

// ================================================================ 13 Konya

/// "Eski İkonion kapısından geçip Alâeddin Tepesi'ne vardı."
void _rIkonion(Canvas c, double t, double k) {
  double y(double x) =>
      350 -
      62 * math.exp(-math.pow((x - 640) / 130, 2).toDouble()) -
      26 * math.exp(-math.pow((x - 90) / 90, 2).toDouble()) +
      3 * math.sin(x / 40);
  _zHava(c, 0.9, t, yildiz: 26);
  _zAy(c, const Offset(420, 70), 24);
  c.drawPicture(
    _sakli('alaeddin', (c) {
      c.save();
      c.translate(640, 296);
      c.drawRect(
        const Rect.fromLTRB(-90, -44, 90, 20),
        _zTas(-44, 16, koyu: 0.35),
      );
      _mKusak(c, const Offset(-84, -32), const Offset(84, -32), 13, const [
        _Mo.yildiz,
        _Mo.lale,
      ], a: 0.8);
      for (var i = 0; i < 5; i++) {
        _aPencere(c, -74 + i * 32.0, -20, 14, 26, Paint()..color = _zIsik);
      }
      // Selçuklu kümbeti: konik külâh.
      c.drawRect(
        const Rect.fromLTRB(-24, -84, 24, -44),
        _zTas(-84, -44, koyu: 0.3),
      );
      c.drawPath(
        Path()..addPolygon(const [
          Offset(-29, -84),
          Offset(0, -140),
          Offset(29, -84),
        ], true),
        _zTas(-140, -84, koyu: 0.5),
      );
      c.drawPath(
        Path()..addPolygon(const [
          Offset(-29, -84),
          Offset(0, -140),
          Offset(29, -84),
        ], true),
        _aOyma(0.5, 1.2),
      );
      c.restore();
      _aMinare(c, 752, 150, 4, 1, serefe: const [190], dip: 340);
    }),
  );
  _dKarYer(c, y, koyu: 0.25);
  c.save();
  c.translate(330, 190);
  c.scale(0.80, 0.52);
  _xTacKapi(c, 0, 0.6);
  c.restore();
  final x = _agLerp(70, 640, _span(k, 0.02, 0.96));
  _agSaye(c, Offset(x, y(x) + 5), 1.6, t, 1);
  _dKar(c, t, 0.1, 0.8, n: 40);
}

/// "Karatay'ın yıldızlı kubbesinin altından, İnce Minare'nin önünden."
void _rKaratay(Canvas c, double t, double k) {
  final kay = 300 * _gEase(_span(k, 0.15, 0.85));
  _zHava(c, 0.85, t, yildiz: 20);
  c.save();
  c.translate(-kay, 0);
  c.drawPicture(
    _sakli('karatay', (c) {
      // Yıldızlı kubbe: içi görünür, çini lacivert.
      final p = Path()
        ..moveTo(60, 352)
        ..lineTo(60, 200)
        ..arcToPoint(const Offset(340, 200), radius: const Radius.circular(142))
        ..lineTo(340, 352)
        ..close();
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 60),
            const Offset(0, 352),
            const [Color(0xFF1C4A52), Color(0xFF0E2024)],
          ),
      );
      c.save();
      c.clipPath(p);
      for (var j = 0; j < 6; j++) {
        for (var i = 0; i < 10; i++) {
          _mCiz(
            c,
            _Mo.yildiz,
            Offset(70 + i * 30.0 + (j.isOdd ? 15 : 0), 78 + j * 28.0),
            9 + 0.0 * j,
            a: 0.85,
          );
        }
      }
      c.restore();
      c.drawPath(p, _stroke(Paint()..color = const Color(0xFF1C0D07), 15));
      c.drawPath(p, _aOyma(0.6, 1.4));
      _mKusak(c, const Offset(66, 250), const Offset(334, 250), 22, const [
        _Mo.goz,
        _Mo.koc,
      ], a: 0.8);
      // İnce Minare: dilimli gövde, taç kapı yazısı yerine geçmeler.
      c.drawRect(
        const Rect.fromLTRB(450, 236, 620, 360),
        _zTas(236, 356, koyu: 0.3),
      );
      _aPencere(c, 506, 268, 58, 88, Paint()..color = _zIsik);
      _mKusak(c, const Offset(456, 254), const Offset(614, 254), 18, const [
        _Mo.rumi,
        _Mo.yildiz,
      ], a: 0.8);
      _mKusak(c, const Offset(478, 268), const Offset(478, 352), 16, const [
        _Mo.lale,
        _Mo.cengel,
      ], a: 0.7);
      _mKusak(c, const Offset(592, 268), const Offset(592, 352), 16, const [
        _Mo.lale,
        _Mo.cengel,
      ], a: 0.7);
      _aMinare(c, 660, 60, 11, 1, serefe: const [132], dip: 356);
      c.save();
      c.translate(860, 352);
      c.restore();
    }),
  );
  for (var i = 0; i < 3; i++) {
    _qSemazen(c, Offset(800 + i * 104.0, 358), 0.95, t * 2 + i * 1.3);
  }
  c.restore();
  _dKarYer(c, _rDuz, koyu: 0.25);
  _rYuru(c, t, k, 90, 430, _rDuz, k1: 0.95, s: 1.75);
  _dKar(c, t, 0.1, 0.8, n: 40);
}

/// "Kar yağıyordu. Sâye Yeşil Kubbe'ye tırmanmaya başladı."
void _rKubbeyeTirman(Canvas c, double t, double k) {
  _zHava(c, 0.95, t, yildiz: 26);
  _qKubbe(c, 430, 372, 330, isik: 0.7);
  _dKarYer(c, (x) => 366 + 3 * math.sin(x / 60), koyu: 0.25);
  final c1 = _span(k, 0.06, 1.0);
  final o = Offset(_agLerp(318, 392, c1), _agLerp(372, 176, c1));
  // İp: kubbenin eteğinden sarkar.
  c.drawLine(
    const Offset(396, 150),
    o.translate(12, 4),
    _stroke(Paint()..color = const Color(0xFF1C0D07), 3),
  );
  PerdeSaye.riding = true;
  _agSaye(c, o, 1.35, t, 1, raise: 0.9, rot: 0.12);
  PerdeSaye.riding = false;
  _dKar(c, t, 0.2, 0.95, n: 60);
}

// ================================================================ 14 Erlik

/// "Körmösler ışığının kokusunu aldı. Sâye nefesini tutup saklandı."
void _rKaraKapi(Canvas c, double t, double k) {
  _vDip(c, t);
  // Mürekkep köprüler.
  c.drawPicture(
    _sakli('murekkep kopru', (c) {
      for (final (x, w, y) in const [
        (430.0, 330.0, 250.0),
        (700.0, 260.0, 196.0),
      ]) {
        final p = Path()
          ..moveTo(x - w / 2, y + 40)
          ..quadraticBezierTo(x, y - 44, x + w / 2, y + 40)
          ..lineTo(x + w / 2, y + 54)
          ..quadraticBezierTo(x, y - 20, x - w / 2, y + 54)
          ..close();
        c.drawPath(p, Paint()..color = const Color(0xFF120604));
        c.drawPath(p, _aOyma(0.4, 1.1));
        for (var i = 0; i < 6; i++) {
          _wKok(
            c,
            _wKivrim(
              Offset(x - w * 0.36 + i * w * 0.145, y + 16),
              Offset(x - w * 0.36 + i * w * 0.145, y + 56 + (i * 17 % 26)),
              5,
              i * 1.0,
              8,
            ),
            6,
            1,
          );
        }
      }
      // Kara kapı.
      final d = Path()
        ..addPolygon(const [
          Offset(-20, 360),
          Offset(-20, 76),
          Offset(150, 76),
          Offset(150, 360),
          Offset(112, 360),
          Offset(112, 128),
          Offset(18, 128),
          Offset(18, 360),
        ], true);
      c.drawPath(d, Paint()..color = const Color(0xFF120604));
      c.drawPath(d, _aOyma(0.5, 1.4));
      _mKusak(c, const Offset(-10, 102), const Offset(142, 102), 26, const [
        _Mo.cengel,
        _Mo.goz,
      ], a: 0.75);
      _mKusak(c, const Offset(131, 134), const Offset(131, 350), 19, const [
        _Mo.cengel,
        _Mo.koc,
      ], a: 0.6);
    }),
  );
  _zOva(c, _vYer, koyu: 1);
  final sak = _gEase(_span(k, 0.44, 0.56));
  final x = _agLerp(60, 270, _span(k, 0.03, 0.42));
  final kok = _gEase(_span(k, 0.30, 0.50));
  for (var i = 0; i < 4; i++) {
    final q = t * 0.8 + i * 1.7;
    _vKormos(
      c,
      Offset(
        700 - i * 78 - 150 * kok + 26 * math.cos(q) + 90 * _span(k, 0.80, 0.98),
        170 + (i % 2) * 62 + 14 * math.sin(q * 1.3),
      ),
      1.1,
      t + i,
      sol: k < 0.8,
      uzan: 0.4 + 0.5 * kok,
    );
  }
  _agSaye(
    c,
    Offset(x, _vYer(x) + 6),
    1.7,
    t,
    1,
    jar: 1 - 0.94 * sak,
    kneel: sak,
  );
  c.drawPicture(
    _sakli('karanlik kaya', (c) {
      final p = Path()
        ..addPolygon(const [
          Offset(280, 390),
          Offset(292, 322),
          Offset(326, 288),
          Offset(372, 300),
          Offset(398, 390),
        ], true);
      c.drawPath(p, _zTas(288, 380, koyu: 0.9));
      c.drawPath(p, _aOyma(0.35, 1.2));
    }),
  );
}

/// "Çalınan canlar birer kuşa dönüştü, yukarıya uçtu."
void _rCanlarUcar(Canvas c, double t, double k) {
  _vDip(c, t);
  _zOva(c, _vYer, koyu: 1);
  final x = _agLerp(60, 640, _span(k, 0.02, 0.94));
  for (final (i, (cx, cy, s)) in const [
    (180.0, 156.0, 1.2),
    (330.0, 128.0, 1.0),
    (480.0, 156.0, 1.2),
    (630.0, 130.0, 1.0),
  ].indexed) {
    final ac = _gEase(_span(k, 0.14 + i * 0.2, 0.24 + i * 0.2));
    _vKafes(c, cx, cy, s, t, 1 - ac);
    if (ac > 0) {
      for (var j = 0; j < 3; j++) {
        final q = ((k - 0.18 - i * 0.2) * 2.2 - j * 0.14).clamp(0.0, 1.0);
        if (q <= 0 || q >= 1) continue;
        _rCan(
          c,
          Offset(cx + 40 * math.sin(q * 7 + j * 2) + 60 * q, cy - 190 * q),
          1.1,
          t + j,
          math.min(1, (1 - q) * 3),
        );
      }
    }
  }
  _agSaye(
    c,
    Offset(x, _vYer(x) + 6),
    1.75,
    t,
    1,
    raise: 0.85 * math.pow(math.sin(math.pi * k * 4.8).abs(), 2).toDouble(),
  );
}

/// "'Bin sırtıma.' Ve Sâye'yi yukarıya çıkan yola taşıdı."
void _rBinSirtima(Canvas c, double t, double k) {
  final bin = _span(k, 0.26, 0.40), git = _gEase(_span(k, 0.48, 1.0));
  _vDip(c, t);
  _rIsik(c, const Offset(720, 30), 380, 0.9);
  double y(double x) => x < 330 ? 352 : 352 - 0.56 * (x - 330);
  c.drawPicture(
    _sakli('cikan yol', (c) {
      final p = Path()
        ..addPolygon([
          const Offset(-60, 470),
          const Offset(-60, 352),
          const Offset(330, 352),
          Offset(840, y(840)),
          const Offset(840, 470),
        ], true);
      c.drawPath(p, _zTas(70, 400, koyu: 0.6));
      c.drawPath(p, _aOyma(0.45, 1.4));
      _mZemin(c, y, const [_Mo.cengel, _Mo.koc], a: 0.45);
    }),
  );
  final x = 250 + 560 * git;
  final o = Offset(x, y(x) + 4);
  final rot = git > 0 && x > 330 ? -0.50 * math.min(1, (x - 330) / 50) : 0.0;
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(rot);
  _rIsik(c, const Offset(0, -80), 170, 0.45);
  _kAt(
    c,
    Offset.zero,
    150,
    t * (git > 0 ? 1 : 0.4),
    kos: git > 0 ? 1 : 0,
    bak: 0.5 * math.sin(math.pi * _span(k, 0.02, 0.24)),
    kanatli: false,
    don: _vYagiz,
    cul: _vYagizCul,
  );
  if (bin >= 1) {
    PerdeSaye.riding = true;
    _agSaye(c, const Offset(4, -92), 1.25, t, 1, kneel: 1);
    PerdeSaye.riding = false;
  }
  c.restore();
  if (bin < 1)
    _agSaye(
      c,
      Offset(
        _agLerp(90, 254, bin),
        356 - 94 * bin - 40 * math.sin(math.pi * bin),
      ),
      1.7 - 0.45 * bin,
      t,
      1,
    );
}

// ============================================================ 15 Ergenekon

/// "Körükleri bir iki, bir iki diye bastı. Ateş yükseldi."
void _rOcakYanar(Canvas c, double t, double k) {
  final at = _gEase(_span(k, 0.30, 0.86));
  _zHava(c, 0.7, t, yildiz: 16);
  _vDemirDag(c, 560, 1);
  _rIsik(c, const Offset(540, 320), 320, 0.85 * at, const Color(0xFFFF9A40));
  _zOva(c, _rDuz, koyu: 0.6);
  c.drawPicture(
    _sakli('buyuk ocak', (c) {
      final p = Path()
        ..moveTo(452, 372)
        ..lineTo(462, 262)
        ..quadraticBezierTo(540, 206, 618, 262)
        ..lineTo(630, 372)
        ..close();
      c.drawPath(p, _zTas(210, 368, koyu: 0.4));
      c.drawPath(p, _aOyma(0.5, 1.4));
      _mKusak(c, const Offset(474, 270), const Offset(608, 270), 20, const [
        _Mo.koc,
        _Mo.kurt,
      ], a: 0.8);
      _aPencere(c, 494, 290, 92, 78, Paint()..color = const Color(0xFF120604));
    }),
  );
  _aAlev(c, const Offset(540, 366), 0.25 + 0.75 * at, t, 1, 131);
  for (var i = 0; i < 12; i++) {
    final q = (t * 0.7 + i / 12) % 1;
    c.drawCircle(
      Offset(
        540 + 40 * math.sin(i * 2.4) + 24 * math.sin(q * 6 + i),
        300 - 220 * q,
      ),
      2.2,
      Paint()..color = const Color(0xFFFFB050).withValues(alpha: at * (1 - q)),
    );
  }
  final b = 0.5 + 0.5 * math.sin(t * 5.5);
  for (final (i, x) in const [318.0, 404.0].indexed) {
    final p = _vKorukYol(Offset(x, 366), 1.5, i == 0 ? b : 1 - b);
    c.drawPath(p, _zTas(320, 368, koyu: 0));
    c.drawPath(p, _aOyma(0.6, 1.2));
    _mCiz(c, _Mo.koc, Offset(x - 16, 358), 6, a: 0.8);
  }
  // Kömür sandığı.
  final kut = _agLerp(120, 236, _span(k, 0.04, 0.26));
  _Deri(c, 1)._deri(
    Path()..addRect(Rect.fromLTWH(kut, 326, 44, 38)),
    const Color(0xFF6A4222),
    kontur: 1.3,
  );
  _mCiz(c, _Mo.cengel, Offset(kut + 22, 345), 11, a: 0.8);
  final gec = _span(k, 0.28, 0.36);
  _agSaye(
    c,
    Offset(
      _agLerp(kut - 30, 300, gec),
      354 - (gec >= 1 ? 25 * b - 4 : 34 * math.sin(math.pi * 0.5 * gec)),
    ),
    1.6,
    t,
    1,
    raise: gec < 0.05 ? 0.6 : 0,
  );
}

/// "Asena'nın mağarasında boz kurdun gözleri parladı."
void _rErimisDemir(Canvas c, double t, double k) {
  _zHava(c, 0.75, t, yildiz: 10);
  _rIsik(c, const Offset(300, 380), 420, 0.6, const Color(0xFFFF8A30));
  _vDemirDag(c, 150, 0.6);
  // Erimiş demir dalgaları.
  for (final (i, y) in const [(0, 336.0), (1, 350.0), (2, 366.0)]) {
    final p = Path()..moveTo(-60, 470);
    for (var x = -60.0; x <= 640; x += 8) {
      p.lineTo(
        x,
        y +
            6 * math.sin(x / 34 + t * (1.4 + i * 0.3) + i * 2) +
            2 * math.sin(x / 11 + t * 2),
      );
    }
    p
      ..lineTo(640, 470)
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, y - 6), const Offset(0, 420), [
          const [Color(0xFFB0481A), Color(0xFFD0601E), Color(0xFFF08A30)][i],
          const Color(0xFF4A1408),
        ]),
    );
    c.drawPath(
      p,
      _stroke(
        Paint()..color = const Color(0xFFFFD890).withValues(alpha: 0.7),
        1.6,
      ),
    );
  }
  c.drawPicture(
    _sakli('asena magarasi', (c) {
      final p = Path()
        ..addPolygon(const [
          Offset(560, 480),
          Offset(586, 250),
          Offset(640, 176),
          Offset(730, 150),
          Offset(860, 170),
          Offset(860, 480),
        ], true);
      c.drawPath(p, _zTas(150, 380, koyu: 0.4));
      c.drawPath(p, _aOyma(0.45, 1.4));
      c.drawPath(
        Path()
          ..moveTo(630, 356)
          ..cubicTo(628, 276, 660, 240, 716, 238)
          ..cubicTo(772, 240, 800, 280, 800, 356)
          ..close(),
        Paint()..color = const Color(0xFF0C0403),
      );
      _mKusak(c, const Offset(622, 214), const Offset(800, 200), 18, const [
        _Mo.kurt,
        _Mo.burgu,
      ], a: 0.7);
    }),
  );
  final go = _gEase(_span(k, 0.60, 0.80));
  _katman2(
    c,
    0.25 + 0.75 * go,
    () => _yKurt(c, const Offset(716, 356), 100, t, guc: 0, sol: true),
  );
  for (final x in const [660.0]) {
    _rIsik(c, Offset(x, 290), 26, go, const Color(0xFFD8F0FF));
  }
  const ada = [70.0, 200.0, 330.0, 460.0, 600.0];
  for (final x in ada.take(4)) {
    final p = Path()
      ..addPolygon([
        Offset(x - 42, 344),
        Offset(x + 42, 342),
        Offset(x + 28, 372),
        Offset(x - 26, 374),
      ], true);
    c.drawPath(p, _zTas(340, 374, koyu: 0.7));
    c.drawPath(p, _aOyma(0.5, 1.2));
    _mCiz(c, _Mo.koc, Offset(x, 357), 8, a: 0.7);
  }
  final q = _span(k, 0.04, 0.66) * 4, i = math.min(3, q.floor()), f = q - i;
  final a = _gEase(((f - 0.35) / 0.65).clamp(0.0, 1.0));
  PerdeSaye.riding = a > 0 && a < 1;
  _agSaye(
    c,
    Offset(_agLerp(ada[i], ada[i + 1], a), 346 - 66 * math.sin(math.pi * a)),
    1.55,
    t,
    1,
  );
  PerdeSaye.riding = false;
}

/// "Nevruz örsüne üç kez vurdu: tak, tak, tak. Kapı açıldı."
void _rNevruzOrsu(Canvas c, double t, double k) {
  final ac = _gEase(_span(k, 0.62, 0.90));
  _zHava(c, 0.7 * (1 - 0.7 * ac), t, yildiz: 14);
  _vDemirDag(c, 580, 1);
  _vYarik(c, 580, 46 * ac + 0.1, ac);
  _rIsik(c, const Offset(580, 300), 330, 0.8 * ac);
  _zOva(c, _rDuz, koyu: 0.5);
  const o = Offset(330, 360);
  c.drawPath(_vOrs(o, 1.5), _zTas(312, 362, koyu: 0.4));
  c.drawPath(_vOrs(o, 1.5), _aOyma(0.6, 1.4));
  _mCiz(c, _Mo.koc, o.translate(0, -36), 7, a: 0.9);
  // Üç vuruş.
  var kal = 0.0, cak = 0.0;
  for (final v in const [0.24, 0.38, 0.52]) {
    kal = math.max(
      kal,
      _span(k, v - 0.10, v - 0.03) *
          (k < v ? 1 - math.pow(_span(k, v - 0.03, v), 2).toDouble() : 0),
    );
    if (k >= v && k < v + 0.08) cak = 1 - (k - v) / 0.08;
  }
  final u = o.translate(-4, -46);
  _rIsik(c, u, 30 + 90 * cak, 0.35 + 0.6 * cak);
  for (var i = 0; i < 14 && cak > 0; i++) {
    final q = -math.pi * (i + 0.5) / 14,
        r = (30 + i * 37 % 50) * (1 - cak * cak);
    c.drawCircle(
      u + Offset(math.cos(q) * r * 1.4, math.sin(q) * r),
      2.6 * cak + 0.4,
      _hole(cak),
    );
  }
  final x =
      _agLerp(100, 262, _span(k, 0.0, 0.12)) +
      300 * _gEase(_span(k, 0.78, 1.0));
  _agSaye(
    c,
    Offset(x, _rDuz(x) + 6),
    1.8,
    t,
    1,
    raise: 0.35 + 0.65 * kal,
    flip: false,
  );
  if (k < 0.7 && k > 0.1) {
    // Çekiç elinde.
    final e = Offset(x + 31, 300 - 44 * kal);
    final d = Offset(math.cos(0.5 - 1.6 * kal), math.sin(0.5 - 1.6 * kal));
    c.drawLine(
      e,
      e + d * 34,
      _stroke(Paint()..color = const Color(0xFF6A3E20), 5),
    );
    final m = e + d * 36, n = Offset(-d.dy, d.dx);
    c.drawLine(
      m - n * 10,
      m + n * 13,
      _stroke(Paint()..color = const Color(0xFF241109), 13)
        ..strokeCap = StrokeCap.butt,
    );
  }
}

// ================================================================== 16 Gök

/// "Davulun her vuruşunda biraz daha yükseldi."
void _rKatKat(Canvas c, double t, double k) {
  final v = _xVurus(t, 1.1);
  _zHava(c, 0.85, t, yildiz: 26);
  c.save();
  c.translate(0, 190 * _gEase(k));
  _xKatlar(
    c,
    const Offset(390, 356),
    t,
    (j) => _gEase(_span(k, 0.04 + j * 0.16, 0.14 + j * 0.16)),
  );
  c.save();
  c.translate(0, 0);
  _zAy(c, const Offset(560, 60), 30);
  c.restore();
  _kBulutlar(c, 330, 280, 0.55, t * 6, tohum: 121, ara: 0.6);
  _wKamOtur(c, const Offset(390, 368), 128, t, vur: v, soz: 0.3);
  c.restore();
  final y = 330 - 210 * _gEase(k) + 3 * math.sin(t * 1.1);
  for (var i = 0; i < 12; i++) {
    final q = (t * 0.7 + i / 12) % 1;
    c.drawCircle(
      Offset(226 + (i * 17 % 44), y + 14 + 110 * q),
      2.4 * (1 - q) + 0.4,
      _hole(0.8 * (1 - q)),
    );
  }
  PerdeSaye.riding = true;
  _agSaye(c, Offset(246, y), 1.75, t, 1, raise: 0.7);
  PerdeSaye.riding = false;
}

/// "Demir Kazık'a bağlı iki atı Yedi Karakçı çalmaya uğraşıyordu."
void _rYediKarakci(Canvas c, double t, double k) {
  final yel = _gEase(_span(k, 0.52, 0.86));
  _zHava(c, 0.95, t, yildiz: 40);
  const m = Offset(420, 120);
  for (var j = 0; j < 3; j++) {
    c.drawCircle(m, 90.0 + j * 60, _aOyma(0.2, 0.9));
  }
  final kz = Path()
    ..addPolygon(const [
      Offset(414, 120),
      Offset(426, 120),
      Offset(434, 470),
      Offset(406, 470),
    ], true);
  c.drawPath(kz, _zTas(120, 400, koyu: 0.5));
  c.drawPath(kz, _aOyma(0.5, 1.2));
  _rIsik(c, m, 90, 0.95);
  _fPirilti(c, m, 38 + 3 * math.sin(t * 2.4), 1);
  _kBulutlar(c, 340, 280, 0.5, t * 6, tohum: 122, ara: 0.6);
  for (final (i, (x, don)) in const [
    (276.0, (Color(0xFFF4E4C4), Color(0xFFC8A070))),
    (566.0, (Color(0xFF6A84A4), Color(0xFF34465E))),
  ].indexed) {
    final o = Offset(x, 306 + 5 * math.sin(t * 1.4 + i));
    c.drawPath(
      Path()
        ..moveTo(420, 190)
        ..quadraticBezierTo(
          (420 + x) / 2,
          236,
          x + (i == 0 ? 42 : -42),
          o.dy - 92,
        ),
      _stroke(Paint()..color = const Color(0xFFC08A4C), 2),
    );
    _kAt(
      c,
      o,
      118,
      t + i * 0.4,
      flip: i == 1,
      kos: 0.8,
      kanatli: false,
      don: don,
      cul: _vTulparCul,
    );
  }
  // Yedi Karakçı: yıldız gözlü hırsızlar; rüzgârda savrulur.
  for (var i = 0; i < 7; i++) {
    final q = t * 0.9 + i * 0.9;
    final o =
        Offset(
          500 + i * 42.0 + 14 * math.cos(q),
          96 + (i % 3) * 50 + 12 * math.sin(q),
        ) +
        Offset(430 * yel * yel, -90 * yel);
    if (o.dx > 860) continue;
    final f = 7 * math.sin(q * 3);
    final p = Path()
      ..moveTo(o.dx, o.dy - 24)
      ..quadraticBezierTo(o.dx + 14, o.dy - 14, o.dx + 13, o.dy + 4)
      ..lineTo(o.dx + 20 + f, o.dy + 25)
      ..lineTo(o.dx + 4, o.dy + 18)
      ..lineTo(o.dx - 9 + f, o.dy + 28)
      ..lineTo(o.dx - 13, o.dy + 4)
      ..quadraticBezierTo(o.dx - 14, o.dy - 14, o.dx, o.dy - 24)
      ..close();
    c.drawPath(p, Paint()..color = const Color(0xFF160A08));
    c.drawPath(p, _aOyma(0.5, 1.1));
    c.drawLine(
      o.translate(-8, 0),
      o.translate(-26, 5 + f),
      _stroke(Paint()..color = const Color(0xFF160A08), 4),
    );
    _fPirilti(c, o.translate(-2, -9), 7, 0.95);
    _mCiz(c, _Mo.cengel, o.translate(0, 8), 6, a: 0.6);
  }
  if (yel > 0 && yel < 1) _xYelAna(c, Offset(-160 + 700 * yel, 120), 1.1, t);
  // Sâye atın sırtında, elinde yada taşı.
  PerdeSaye.riding = true;
  _agSaye(
    c,
    Offset(276, 234 + 5 * math.sin(t * 1.4)),
    1.2,
    t,
    1,
    kneel: 0.9,
    raise: 0.8 * _span(k, 0.44, 0.52),
  );
  PerdeSaye.riding = false;
  final y = Offset(320, 182 + 5 * math.sin(t * 1.4));
  final a = _span(k, 0.42, 0.50);
  _rIsik(c, y, 50, 0.9 * a, const Color(0xFFBFE8E0));
  c.drawCircle(y, 6 * a, Paint()..color = const Color(0xFFE0F8F0));
  _mCiz(c, _Mo.burgu, y, 4, r: const Color(0xFF2E6A66), a: a);
}

// =============================================================== 17 Ötüken

/// "Karabasan'ın gözleri karanlıkta açılıp kapanıyordu."
void _rGolgeyeBasma(Canvas c, double t, double k) {
  _wOrman(c, t, gece: 0.8);
  for (final (i, (x, y, r)) in const [
    (96.0, 190.0, 1.0),
    (340.0, 150.0, 0.8),
    (520.0, 210.0, 1.1),
    (716.0, 170.0, 0.9),
  ].indexed) {
    final a = math.max(0.0, math.sin(t * 0.7 + i * 1.7));
    _rIsik(c, Offset(x, y), 70 * r, 0.75 * a, const Color(0xFF0E0504));
    for (final dx in const [-11.0, 11.0]) {
      c.drawPath(
        Path()
          ..moveTo(x + (dx - 8) * r, y - 3 * r)
          ..quadraticBezierTo(
            x + dx * r,
            y + 1 * r - 6 * a,
            x + (dx + 8) * r,
            y + 3 * r,
          )
          ..quadraticBezierTo(
            x + dx * r,
            y + 6 * r * a,
            x + (dx - 8) * r,
            y - 3 * r,
          ),
        Paint()..color = const Color(0xFFFFC080).withValues(alpha: a),
      );
    }
  }
  // Yaprakların arasından düşen ışık onunla birlikte ilerler.
  final x = _agLerp(70, 700, _span(k, 0.03, 0.97));
  for (final (d, a) in const [
    (-250.0, 0.35),
    (-125.0, 0.6),
    (0.0, 1.0),
    (125.0, 0.7),
    (250.0, 0.4),
  ]) {
    _wHuzme(c, x + d + 34, x + d, d == 0 ? 120 : 74, a);
  }
  _zOva(c, _wYer, koyu: 0.6);
  _agSaye(c, Offset(x, _wYer(x) + 5), 1.7, t, 1);
}

/// "Kam davulunu çaldı; kökler kalktı. Ak bir geyik…"
void _rAkGeyik(Canvas c, double t, double k) {
  final v = _xVurus(t, 1.1);
  _wOrman(c, t, gece: 0.45);
  _zOva(c, _wYer, koyu: 0.45);
  _xSes(c, const Offset(172, 290), t, 1.1, 1, b: 150);
  // Davulla kalkan kökler örülüp yol olur; Sâye üstünde yürür.
  double kok(double x) {
    final u = ((x - 226) / 330).clamp(0.0, 1.0);
    return 40 *
        _gEase((u / 0.22).clamp(0.0, 1.0)) *
        _gEase(((1 - u) / 0.22).clamp(0.0, 1.0)) *
        _gEase(_span(k, 0.04, 0.22));
  }

  for (var j = 0; j < 3; j++) {
    _wKok(
      c,
      [
        for (var i = 0; i <= 30; i++)
          Offset(
            226 + 330 * i / 30,
            366 -
                kok(226 + 330 * i / 30) +
                5 * math.sin(i * 0.8 + j * 2.1) * math.sin(math.pi * i / 30) +
                j * 5,
          ),
      ],
      11,
      9,
    );
  }
  for (var i = 1; i < 7; i++) {
    final x = 226 + i * 47.0;
    _wKok(
      c,
      _wKivrim(Offset(x, 372 - kok(x)), Offset(x + 6, 384), 4, i * 1.3, 8),
      9,
      5,
    );
  }
  _wKamOtur(c, const Offset(116, 366), 148, t, vur: v, soz: 0.3);
  // Ak geyik ışıkların ardından gider, kök kapı açılır.
  final gx = _agLerp(470, 640, _gEase(_span(k, 0.30, 0.85)));
  _rIsik(c, Offset(gx, 290), 150, 0.75, const Color(0xFFFFF4DC));
  // Eklemli yürüyüş: adım yola göre, toynak yerde kaymaz.
  const gs = 0.95;
  final gf = DeerRig.frame(gx / (DeerRig.walkStride * gs) % 1);
  c.save();
  c.translate(gx, 362);
  c.scale(gs);
  _Deri(c, 1, 0.95)._deri(gf.shape, const Color(0xFFF4E4C4), kontur: 1.4);
  c.drawCircle(gf.eye, 1.7, Paint()..color = _Deri._kontur);
  _mCiz(
    c,
    _Mo.burgu,
    const Offset(-24, -66),
    8,
    r: const Color(0xFFA8683A),
    a: 0.85,
    ters: true,
  );
  _mCiz(
    c,
    _Mo.burgu,
    const Offset(20, -68),
    7.4,
    r: const Color(0xFFA8683A),
    a: 0.85,
  );
  _mCiz(
    c,
    _Mo.agac,
    const Offset(-2, -64),
    6.4,
    r: const Color(0xFFA8683A),
    a: 0.75,
  );
  c.restore();
  for (var i = 0; i < 9; i++) {
    final o = Offset(
      gx + 60 + i * 13 + 8 * math.sin(t * 2 + i),
      262 - 40 * math.sin(i * 0.5) + 8 * math.cos(t * 1.7 + i),
    );
    _rIsik(c, o, 11, 0.9, const Color(0xFFFFE890));
  }
  final ac = _gEase(_span(k, 0.62, 0.86));
  for (final y in const [-1.0, 1.0]) {
    _wKok(
      c,
      [
        for (var j = 0; j <= 16; j++)
          Offset(
            756 +
                y * (4 + 44 * ac) * math.sin(math.pi * j / 32 + 0.6) +
                4 * math.sin(j * 1.1 + y),
            370 - 230 * j / 16,
          ),
      ],
      26,
      10,
    );
  }
  final x = _agLerp(190, 560, _span(k, 0.10, 0.96));
  _agSaye(c, Offset(x, 362 - kok(x)), 1.6, t, 1);
}

/// "Aynalarla gün ışığını aşağıya çevirdi… Karabasan dağılıp gitti."
void _rKaraBataklik(Canvas c, double t, double k) {
  final cok = _gEase(_span(k, 0.0, 0.26)),
      isik = _gEase(_span(k, 0.52, 0.66)),
      dag = _gEase(_span(k, 0.66, 0.92));
  _wOrman(c, t, gece: 1 - 0.8 * isik, on: false);
  _rIsik(c, const Offset(660, -10), 260, 0.4 + 0.5 * isik);
  _wAgac(c, 580);
  _zOva(c, _wYer, koyu: 0.8);
  // Bataklık suyu.
  for (var i = 0; i < 7; i++) {
    c.drawOval(
      Rect.fromCenter(
        center: Offset(60 + i * 62.0, 366 + (i % 2) * 9),
        width: 96,
        height: 12,
      ),
      Paint()..color = const Color(0xFF0E0706),
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(60 + i * 62.0, 366 + (i % 2) * 9),
        width: 96,
        height: 12,
      ),
      _aOyma(0.3, 1),
    );
  }
  if (dag < 1) {
    _wKarabasan(
      c,
      Offset(_agLerp(60, 270, cok), 366),
      1.4 - 0.4 * dag,
      t,
      uzan: 0.75 * (1 - dag),
      a: 1 - dag,
      kork: isik,
    );
  }
  for (var i = 0; i < 24 && dag > 0; i++) {
    final q = (dag * 1.3 - (i % 6) * 0.05).clamp(0.0, 1.0);
    c.drawCircle(
      Offset(
        250 + (i * 47 % 170) + 90 * q * math.sin(i * 2.0),
        330 - (i * 31 % 190) - 120 * q,
      ),
      11 * (1 - q),
      Paint()..color = const Color(0xFF0E0504).withValues(alpha: 0.8 * (1 - q)),
    );
  }
  // Aynalar: gün ışığını köklere indirir.
  const a0 = Offset(700, -40), a1 = Offset(452, 150), a2 = Offset(560, 352);
  _rIsin(c, a0, const Offset(690, 112), 4, isik);
  _rIsin(c, const Offset(690, 112), a1, 4, isik);
  _rIsin(c, a1, a2, 5, isik);
  _rAyna(c, const Offset(690, 158), 46, 0.8, isik);
  _rAyna(c, const Offset(452, 196), 46, -0.7, isik);
  _rIsik(c, a2, 200, 0.9 * isik);
  final ti = _gEase(_span(k, 0.26, 0.50));
  _agSaye(
    c,
    Offset(_agLerp(470, 410, ti), _agLerp(356, 197, ti)),
    1.35,
    t,
    1,
    raise: 0.8 * _span(k, 0.50, 0.56),
  );
}

// ================================================================ 18 Ülgen

/// "Hüma'nın gölgesi Sâye'nin başına düştü!"
void _rKutDustu(Canvas c, double t, double k) {
  final cak = _xCak(t, 1.4);
  final kut = _gEase(_span(k, 0.16, 0.28));
  final yuk = _gEase(_span(k, 0.74, 1.0));
  _zHava(c, 0.8 - 0.4 * yuk, t, yildiz: 6);
  c.drawRect(
    const Rect.fromLTRB(-60, -60, 840, 460),
    Paint()
      ..color = const Color(0xFFFFF0D0)
          .withValues(alpha: 0.3 * cak * (1 - yuk)),
  );
  final x = _agLerp(60, 620, _span(k, 0.04, 0.72));
  final n = (t / 1.4).floor();
  _xYildirim(
    c,
    Offset(x + 120 + (n * 47 % 90), -20),
    Offset(x + 150 + (n * 31 % 70), 300),
    cak * (1 - yuk),
    n,
  );
  _xHuma(
    c,
    Offset(_agLerp(-160, 720, _span(k, 0.0, 0.8)), 92 + 9 * math.sin(t)),
    0.8,
    t,
  );
  for (final (i, bx) in const [40.0, 210.0, 390.0, 570.0, 750.0].indexed) {
    _xKaraBulut(
      c,
      Offset(bx, 346 + 7 * math.sin(t * 0.8 + i) - (i.isOdd ? 18 : 0)),
      230,
      i + 30,
    );
  }
  _rIsik(c, Offset(x, 240), 130, 0.85 * kut);
  _agSaye(
    c,
    Offset(x, 304 + 6 * math.sin(x / 60)),
    1.65,
    t,
    1,
    raise: 0.9 * _gEase(_span(k, 0.66, 0.74)),
  );
  // Güneşin parçası göğe yükselir.
  _xParca(c, Offset(690, 226 - 260 * yuk * yuk), 22, t, 1);
}

/// "Bembeyaz kanatlarını açtı, başını eğdi. Binicisini seçmişti."
void _rBinicisi(Canvas c, double t, double k) {
  final ac = _gEase(_span(k, 0.26, 0.56));
  _zHava(c, 0.35, t, yildiz: 10);
  _xTacKapi(c, 640, 1);
  _xZemin(c, t);
  _rIsik(c, const Offset(490, 240), 220, 0.6 + 0.3 * ac);
  _kAt(
    c,
    Offset(500, _xKat(500) + 8),
    196,
    t * 0.45,
    flip: true,
    kos: 0,
    kanat: 0.2 + 0.75 * ac,
    cirpis: t * 0.9,
    bak: -0.9 * _gEase(_span(k, 0.56, 0.76)),
    cul: _vTulparCul,
  );
  _rYuru(
    c,
    t,
    k,
    50,
    296,
    _xKat,
    k1: 0.5,
    s: 1.85,
    raise: 0.75 * _gEase(_span(k, 0.74, 0.86)),
  );
}

// ========================================================== 19 Yeşil Kubbe

/// "Ay ışığını aynalarla yakaladı, gümüş kapıya taşıdı."
void _rSadirvan(Canvas c, double t, double k) {
  final a = _gEase(_span(k, 0.20, 0.32)),
      b = _gEase(_span(k, 0.44, 0.56)),
      d = _gEase(_span(k, 0.66, 0.82));
  _zHava(c, 0.95, t, yildiz: 28);
  _zAy(c, const Offset(150, 62), 28);
  c.drawPicture(
    _sakli('sadirvan', (c) {
      c.drawRect(
        const Rect.fromLTRB(66, 310, 262, 356),
        _zTas(310, 356, koyu: 0.3),
      );
      _mKusak(c, const Offset(72, 334), const Offset(256, 334), 24, const [
        _Mo.lale,
        _Mo.yildiz,
      ], a: 0.75);
      for (final x in const [84.0, 164.0, 244.0]) {
        c.drawRect(
          Rect.fromLTRB(x - 5, 196, x + 5, 312),
          _zTas(196, 312, koyu: 0.5),
        );
      }
      c.drawPath(
        Path()..addPolygon(const [
          Offset(44, 198),
          Offset(164, 128),
          Offset(284, 198),
        ], true),
        _zTas(128, 198, koyu: 0.5),
      );
      c.drawPath(
        Path()..addPolygon(const [
          Offset(44, 198),
          Offset(164, 128),
          Offset(284, 198),
        ], true),
        _aOyma(0.5, 1.3),
      );
      _aAlem(c, const Offset(164, 130), 0.9, 1);
      // Gümüş kapı.
      c.drawRect(
        const Rect.fromLTRB(620, 120, 840, 360),
        _zTas(120, 356, koyu: 0.35),
      );
      _mKusak(c, const Offset(626, 140), const Offset(800, 140), 22, const [
        _Mo.yildiz,
        _Mo.rumi,
      ], a: 0.7);
    }),
  );
  _rIsin(c, const Offset(150, 62), const Offset(164, 312), 5, a);
  c.drawOval(
    const Rect.fromLTRB(84, 304, 244, 318),
    Paint()..color = const Color(0xFFF0DCB0).withValues(alpha: 0.5 + 0.5 * a),
  );
  _rIsin(c, const Offset(164, 310), const Offset(380, 232), 4, a);
  _rIsin(c, const Offset(380, 232), const Offset(520, 196), 4, b);
  _rIsin(c, const Offset(520, 196), const Offset(706, 260), 4, d);
  _rIsik(c, const Offset(706, 270), 130, 0.9 * d);
  final kp = Path()
    ..moveTo(660, 358)
    ..lineTo(660, 226)
    ..quadraticBezierTo(662, 190, 706, 168)
    ..quadraticBezierTo(750, 190, 752, 226)
    ..lineTo(752, 358)
    ..close();
  c.drawPath(
    kp,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(660, 0),
        const Offset(752, 0),
        [
          Color.lerp(const Color(0xFF6A6258), const Color(0xFFF4ECDC), d)!,
          Color.lerp(const Color(0xFF3A342E), const Color(0xFFC8BCA8), d)!,
        ],
      ),
  );
  c.drawPath(kp, _stroke(Paint()..color = const Color(0xFF1C0D07), 2));
  for (var i = 0; i < 3; i++) {
    _mCiz(
      c,
      i.isEven ? _Mo.yildiz : _Mo.rumi,
      Offset(706, 224.0 + i * 44),
      16,
      r: const Color(0xFF3A2A1E),
      a: 0.8,
    );
  }
  _zOva(c, _rDuz, koyu: 0.7);
  _rAyna(
    c,
    const Offset(380, 354),
    122,
    -0.5 + 0.3 * (1 - a),
    math.max(a * 0.8, b),
  );
  _rAyna(
    c,
    const Offset(520, 354),
    158,
    0.5 - 0.3 * (1 - b),
    math.max(b * 0.8, d),
  );
  _agSaye(
    c,
    Offset(
      300 +
          60 * _span(k, 0.02, 0.18) +
          126 * _span(k, 0.34, 0.44) +
          90 * _span(k, 0.86, 0.98),
      354,
    ),
    1.65,
    t,
    1,
    raise:
        0.6 *
        math.max(a * (1 - _span(k, 0.32, 0.36)), b * (1 - _span(k, 0.8, 0.86))),
  );
}

/// "Çalınan ışıklar kime ait olduklarını hatırladı."
void _rKandiller(Canvas c, double t, double k) {
  _qSemahane(c, t);
  final x = _agLerp(70, 650, _span(k, 0.02, 0.94));
  for (final (i, (cx, cy)) in const [
    (80.0, 214.0),
    (285.0, 214.0),
    (495.0, 214.0),
    (700.0, 214.0),
  ].indexed) {
    final ac = _gEase(_span(k, 0.10 + i * 0.21, 0.20 + i * 0.21));
    _vKafes(c, cx, cy, 1.1, t, 1 - ac);
    for (var j = 0; j < 7; j++) {
      final q = ((k - 0.14 - i * 0.21) * 3.0 - j * 0.07).clamp(0.0, 1.0);
      if (q <= 0 || q >= 1) continue;
      final o =
          Offset.lerp(Offset(cx, cy), Offset(x + 32, 288), _gEase(q))! +
          Offset(18 * math.sin(q * 8 + j), -30 * math.sin(math.pi * q));
      _rIsik(c, o, 13, 0.95);
      c.drawCircle(o, 2.2, _hole(1));
    }
  }
  final dol = _span(k, 0.15, 0.95);
  _rIsik(c, Offset(x + 32, 296), 50 + 90 * dol, 0.7);
  _agSaye(c, Offset(x, 356), 1.8, t, 1, raise: 0.5);
}

/// "Kubbenin yeşil kaburgalarına tutunarak tırmandı."
void _rKaburgalar(Canvas c, double t, double k) {
  final c1 = _span(k, 0.02, 1.0);
  _zHava(c, 0.95, t, yildiz: 26);
  // Aşağıdan taşan ışık.
  _rIsik(c, const Offset(390, 420), 420, 0.75 + 0.1 * math.sin(t * 1.6));
  c.drawPicture(
    _sakli('kaburgalar', (c) {
      final p = Path()
        ..moveTo(60, 470)
        ..quadraticBezierTo(250, 260, 390, -30)
        ..quadraticBezierTo(530, 260, 720, 470)
        ..close();
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 0),
            const Offset(0, 420),
            const [Color(0xFF2F6E62), Color(0xFF123029)],
          ),
      );
      c.save();
      c.clipPath(p);
      for (var i = -6; i <= 6; i++) {
        final e = Path()
          ..moveTo(390, -30)
          ..quadraticBezierTo(390 + i * 23.0, 260, 390 + i * 55.0, 470);
        c.drawPath(e, _stroke(Paint()..color = const Color(0x990A1A16), 8));
        c.drawPath(e, _aOyma(0.5, 1.8));
      }
      for (final y in const [110.0, 230.0, 350.0]) {
        _mKusak(c, Offset(60, y), Offset(720, y), 20, const [
          _Mo.yildiz,
          _Mo.lale,
        ], a: 0.55);
      }
      c.restore();
      c.drawPath(p, _aOyma(0.6, 1.6));
    }),
  );
  for (var i = 0; i < 26; i++) {
    final q = (t * 0.2 + i / 26) % 1;
    final o = Offset(
      60 + (i * 137 % 660) + 16 * math.sin(q * 7 + i),
      400 - 380 * q,
    );
    _rIsik(c, o, 15, 0.8 * math.sin(math.pi * q));
  }
  final o = Offset(_agLerp(272, 366, c1), _agLerp(372, 112, c1));
  PerdeSaye.riding = true;
  _agSaye(c, o, 1.6, t, 1, raise: 0.9, rot: 0.2);
  PerdeSaye.riding = false;
  _dKar(c, t, 0.15, 0.9, n: 50);
}

/// "Yüzyıllar sonra ilk kez kendi gölgesini görüyordu."
void _rUcAyna(Canvas c, double t, double k) {
  final a = _gEase(_span(k, 0.10, 0.20)),
      b = _gEase(_span(k, 0.26, 0.36)),
      d = _gEase(_span(k, 0.42, 0.52));
  final g = _gEase(_span(k, 0.52, 0.76));
  _qTepe(c, t, gece: 1 - 0.4 * d);
  // Gölgesi beze düşer: ondan büyük, eski mesleğiyle.
  _rIsik(c, const Offset(600, 170), 300, 0.85 * g);
  _zGolge(
    c,
    0.72 * g,
    () => _Deri.ciz(
      c,
      Offset(650, _qTepeY(650) + 4),
      318,
      _dUsta,
      _DeriPose(
        omuzOn: 1.3 + 0.12 * math.sin(t * 1.4),
        dirsekOn: 0.4,
        omuzArka: 0.6,
      ),
      flip: true,
    ),
  );
  // Işığa sırtını döner; dönerken tasvir gibi incelir.
  final don = 1 - 2 * _gEase(_span(k, 0.56, 0.66));
  c.save();
  c.translate(556, 0);
  c.scale(don.abs() < 0.1 ? 0.1 : don, 1);
  _qBasi(c, Offset(0, _qTepeY(556)), 224, t, sol: true);
  c.restore();
  _rIsin(c, const Offset(60, -30), const Offset(110, 246), 4, a);
  _rIsin(c, const Offset(110, 246), const Offset(238, 196), 4, b);
  _rIsin(c, const Offset(238, 196), const Offset(360, 236), 4, d);
  _rIsin(c, const Offset(360, 236), const Offset(536, 232), 6, d);
  _rAyna(c, Offset(110, _qTepeY(110)), 112, 0.5 - 0.5 * a, math.max(0.2, a));
  _rAyna(c, Offset(238, _qTepeY(238)), 154, -0.4 + 0.4 * b, math.max(0.2, b));
  _rAyna(c, Offset(360, _qTepeY(360)), 110, 0.4 - 0.4 * d, math.max(0.2, d));
  final x = 60 + 116 * _span(k, 0.16, 0.26) + 120 * _span(k, 0.32, 0.42);
  _agSaye(c, Offset(x, _qTepeY(x) + 4), 1.6, t, 1, raise: 0.6);
  _dKar(c, t, 0.08, 0.8, n: 40);
}

// ================================================================= 20 Deniz

/// Suyun altı: bezin ışığı yeşile çalar; yosunlar salınır.
void _rDerin(Canvas c, double t, {double koyu = 0, double yuzey = 58}) {
  c.drawRect(
    Rect.fromLTRB(-60, yuzey, 840, 460),
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, yuzey), const Offset(0, 400), [
        Color.lerp(const Color(0x804A6E5E), const Color(0xCC1E3A32), koyu)!,
        Color.lerp(const Color(0xD9142621), const Color(0xF50A1512), koyu)!,
      ]),
  );
  for (var i = 0; i < 15; i++) {
    final x = -10 + i * 57.0 + (i * 23 % 19);
    _wKok(
      c,
      [
        for (var j = 0; j <= 14; j++)
          Offset(
            x + 13 * (j / 14) * math.sin(t * 1.1 + i + j * 0.4),
            400 - (90 + (i * 47 % 110)) * j / 14,
          ),
      ],
      9,
      1.5,
    );
  }
  for (var i = 0; i < 16; i++) {
    final q = (t * 0.14 + i / 16) % 1;
    c.drawCircle(
      Offset(
        (i * 137 % 800) + 8 * math.sin(q * 9 + i),
        400 - (400 - yuzey) * q,
      ),
      2 + i % 3,
      _stroke(_hole(0.5 * math.sin(math.pi * q)), 1.1),
    );
  }
}

/// "Fenerlerin altından geçti; fenerbalığının parlak yemine kanmadı."
void _rSandallar(Canvas c, double t, double k) {
  _zHava(c, 0.8, t, yildiz: 10);
  const su = 82.0;
  for (final (i, x0) in const [200.0, 520.0].indexed) {
    final x = x0 + 26 * math.sin(t * 0.4 + i),
        y = su + 3 * math.sin(t * 1.2 + i);
    final s = 0.22 * math.sin(t * 0.7 + i * 2);
    c.drawPath(
      Path()..addPolygon([
        Offset(x + 34, y),
        Offset(x + 34 - 84 + s * 300, 410),
        Offset(x + 34 + 84 + s * 300, 410),
      ], true),
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, y), const Offset(0, 400), [
          Cartoon.danger.withValues(alpha: 0.45),
          Cartoon.danger.withValues(alpha: 0),
        ]),
    );
  }
  _rDerin(c, t, yuzey: su);
  for (final (i, x0) in const [200.0, 520.0].indexed) {
    final x = x0 + 26 * math.sin(t * 0.4 + i),
        y = su + 3 * math.sin(t * 1.2 + i);
    c.save();
    c.clipRect(Rect.fromLTRB(-60, -60, 840, y - 4));
    _tKandilci(c, Offset(x, y + 4), 0.92, t, 0.2 + i, isik: 1);
    c.restore();
    _Deri(c, 1)._deri(
      Path()
        ..moveTo(x - 66, y - 17)
        ..quadraticBezierTo(x - 40, y + 16, x, y + 16)
        ..quadraticBezierTo(x + 40, y + 16, x + 66, y - 17)
        ..quadraticBezierTo(x, y - 2, x - 66, y - 17)
        ..close(),
      const Color(0xFF5A3418),
      kontur: 1.4,
    );
    _mKusak(c, Offset(x - 40, y + 5), Offset(x + 40, y + 5), 9, const [
      _Mo.su,
      _Mo.goz,
    ], a: 0.8);
  }
  c.drawLine(const Offset(-60, su), const Offset(840, su), _aOyma(0.7, 1.8));
  // Fenerbalığı.
  final fx = 640 + 10 * math.sin(t * 0.8);
  final el = _Deri(c, 1);
  el._deri(
    Path()
      ..moveTo(fx - 74, 300)
      ..cubicTo(fx - 50, 236, fx + 30, 232, fx + 66, 284)
      ..lineTo(fx + 104, 256)
      ..lineTo(fx + 98, 300)
      ..lineTo(fx + 106, 340)
      ..lineTo(fx + 66, 314)
      ..cubicTo(fx + 30, 362, fx - 40, 358, fx - 72, 322)
      ..lineTo(fx - 34, 314)
      ..close(),
    const Color(0xFF4A3A44),
    kontur: 1.5,
  );
  for (var i = 0; i < 6; i++) {
    c.drawPath(
      Path()..addPolygon([
        Offset(fx - 70 + i * 7.0, 303),
        Offset(fx - 66 + i * 7.0, 316),
        Offset(fx - 63 + i * 7.0, 304),
      ], true),
      Paint()..color = const Color(0xFFF4DCA8),
    );
  }
  _rIsik(c, Offset(fx - 28, 280), 13, 0.9);
  c.drawCircle(Offset(fx - 28, 280), 4, _hole(1));
  _mCiz(c, _Mo.goz, Offset(fx + 14, 292), 13, a: 0.6);
  _mCiz(c, _Mo.burgu, Offset(fx + 44, 296), 10, a: 0.6);
  c.drawPath(
    Path()
      ..moveTo(fx - 20, 254)
      ..quadraticBezierTo(fx - 60, 190, fx - 118, 238),
    _stroke(Paint()..color = const Color(0xFF1C0D07), 3),
  );
  _rIsik(c, Offset(fx - 118, 246), 54, 0.95);
  c.drawCircle(Offset(fx - 118, 246), 6, _hole(1));
  final x = _agLerp(-20, 560, _span(k, 0.0, 1.0));
  _rYuzen(
    c,
    Offset(x, 330 + 10 * math.sin(t * 1.6) + 26 * _gEase(_span(k, 0.6, 0.8))),
    1.35,
    t,
    1.25,
    jar: 0.6,
  );
}

/// "Yaşlı bir su kaplumbağası onu sırtına alıp Kişi'nin taşına taşıdı."
void _rKaplumbaga(Canvas c, double t, double k) {
  _rOda(
    c,
    'deniz magarasi',
    Path()
      ..moveTo(-80, 470)
      ..lineTo(-80, 120)
      ..cubicTo(120, 40, 260, 110, 420, 66)
      ..cubicTo(600, 30, 700, 110, 860, 70)
      ..lineTo(860, 470)
      ..close(),
  );
  _rDerin(c, t, koyu: 0.5, yuzey: -60);
  for (var i = 0; i < 6; i++) {
    final o = Offset(
      80 + i * 128.0 + 10 * math.sin(t * 0.5 + i),
      130 + (i * 53 % 90) + 14 * math.sin(t * 0.9 + i * 1.7),
    );
    final n = 1 + 0.12 * math.sin(t * 2 + i);
    _rIsik(c, o, 70, 0.7, const Color(0xFFD8F0D8));
    final p = Path()
      ..moveTo(o.dx - 21 * n, o.dy + 5)
      ..cubicTo(
        o.dx - 22 * n,
        o.dy - 24,
        o.dx + 22 * n,
        o.dy - 24,
        o.dx + 21 * n,
        o.dy + 5,
      )
      ..quadraticBezierTo(o.dx, o.dy - 2, o.dx - 21 * n, o.dy + 5)
      ..close();
    c.drawPath(p, Paint()..color = const Color(0xCCE8F0D0));
    c.drawPath(p, _stroke(Paint()..color = const Color(0xFF3A5A4E), 1.2));
    _mCiz(
      c,
      _Mo.lale,
      o.translate(0, -7),
      6,
      r: const Color(0xFF3A6A5C),
      a: 0.8,
    );
    for (var j = -2; j <= 2; j++) {
      c.drawPath(
        Path()
          ..moveTo(o.dx + j * 7.0, o.dy + 3)
          ..quadraticBezierTo(
            o.dx + j * 8 + 6 * math.sin(t * 2 + j + i),
            o.dy + 22,
            o.dx + j * 7 + 8 * math.sin(t * 2 - 1 + j + i),
            o.dy + 42,
          ),
        _stroke(Paint()..color = const Color(0xB3E8F0D0), 1.6),
      );
    }
  }
  // Kişi'nin taşı.
  c.drawPicture(
    _sakli('kisinin tasi', (c) {
      final p = Path()
        ..addPolygon(const [
          Offset(640, 400),
          Offset(652, 300),
          Offset(690, 262),
          Offset(748, 268),
          Offset(780, 312),
          Offset(796, 400),
        ], true);
      c.drawPath(p, _zTas(262, 390, koyu: 0.5));
      c.drawPath(p, _aOyma(0.5, 1.4));
      _mCiz(c, _Mo.eli, const Offset(716, 322), 26, a: 0.85);
    }),
  );
  final x = _agLerp(80, 520, _gEase(_span(k, 0.02, 0.96)));
  final y = 290 + 9 * math.sin(t * 1.1);
  final f = math.sin(t * 1.8);
  final el = _Deri(c, 1, 0.1);
  for (final (dx, dy, q) in [
    (-46.0, 10.0, 2.5 + 0.3 * f),
    (38.0, 12.0, 0.9 - 0.6 * f),
    (18.0, 14.0, 1.3 + 0.6 * f),
  ]) {
    el._deri(
      el._uzuv(
        Offset(x + dx, y + dy),
        Offset(x + dx, y + dy) + Offset(math.cos(q), math.sin(q)) * 44,
        11,
        5,
      ),
      const Color(0xFF5A6A3A),
    );
  }
  el._deri(
    Path()
      ..moveTo(x + 62, y + 2)
      ..cubicTo(x + 78, y - 20, x + 106, y - 24, x + 116, y - 8)
      ..quadraticBezierTo(x + 116, y + 8, x + 98, y + 10)
      ..quadraticBezierTo(x + 80, y + 18, x + 62, y + 16)
      ..close(),
    const Color(0xFF6A7A44),
  );
  c.drawCircle(Offset(x + 100, y - 8), 2.6, _hole(1));
  final kb = Path()
    ..moveTo(x - 74, y + 14)
    ..cubicTo(x - 62, y - 48, x + 52, y - 50, x + 72, y + 12)
    ..quadraticBezierTo(x, y + 30, x - 74, y + 14)
    ..close();
  el._deri(kb, const Color(0xFF7A5A2A), kontur: 1.6);
  for (final (dx, dy, m) in const [
    (-38.0, -8.0, _Mo.yildiz),
    (-2.0, -16.0, _Mo.koc),
    (34.0, -8.0, _Mo.yildiz),
  ]) {
    _mCiz(c, m, Offset(x + dx, y + dy), 13, a: 0.85);
  }
  PerdeSaye.riding = true;
  _agSaye(c, Offset(x - 4, y - 32), 1.35, t, 1, kneel: 1);
  PerdeSaye.riding = false;
}

/// "Ak Ana Sâye'ye ak bir nefes verdi. Sâye yarıktan aşağı süzüldü."
void _rAkNefes(Canvas c, double t, double k) {
  final ne = _gEase(_span(k, 0.36, 0.52)), in_ = _gEase(_span(k, 0.66, 1.0));
  _rDerin(c, t, koyu: 0.7, yuzey: -60);
  c.drawPicture(
    _sakli('deniz dibi yarik', (c) {
      final p = Path()
        ..addPolygon(const [
          Offset(-60, 480),
          Offset(-60, 330),
          Offset(140, 318),
          Offset(290, 326),
          Offset(330, 352),
          Offset(346, 480),
          Offset(440, 480),
          Offset(452, 350),
          Offset(486, 324),
          Offset(640, 316),
          Offset(840, 330),
          Offset(840, 480),
        ], true);
      c.drawPath(p, _zTas(316, 400, koyu: 0.7));
      c.drawPath(p, _aOyma(0.45, 1.4));
      _mKusak(c, const Offset(-40, 354), const Offset(300, 350), 18, const [
        _Mo.su,
        _Mo.cengel,
      ], a: 0.5);
      _mKusak(c, const Offset(480, 350), const Offset(820, 352), 18, const [
        _Mo.su,
        _Mo.cengel,
      ], a: 0.5);
    }),
  );
  _rIsik(c, const Offset(394, 410), 150, 0.65, const Color(0xFFC0442A));
  for (var i = 0; i < 4; i++) {
    final q = t * 0.9 + i * 1.6;
    _vKormos(
      c,
      Offset(
        70 + i * 66 - 130 * ne + 14 * math.cos(q),
        200 + (i % 2) * 66 + 10 * math.sin(q),
      ),
      1.05,
      t + i,
      uzan: 0.8 * (1 - ne),
    );
  }
  _rIsik(c, const Offset(600, 200), 260, 0.75);
  c.save();
  c.clipRect(const Rect.fromLTRB(-80, -80, 860, 322));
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
    Offset(600, 326 + 200 * (1 - _gEase(_span(k, 0.10, 0.34)))),
    1.12,
    t,
    0.4 + 0.6 * ne,
    1,
  );
  c.restore();
  c.restore();
  final o = Offset(394, 240 + 8 * math.sin(t * 1.4) + 190 * in_);
  for (var i = 0; i < 16; i++) {
    final q = (t * 0.5 + i / 16) % 1;
    final p =
        Offset.lerp(const Offset(584, 150), o.translate(10, -20), q)! +
        Offset(0, -26 * math.sin(math.pi * q));
    _rIsik(
      c,
      p,
      16,
      0.8 * ne * (1 - in_) * math.sin(math.pi * q),
      const Color(0xFFFFF8E8),
    );
  }
  c.drawCircle(o, 56, _stroke(_hole(0.6 * ne), 1.6));
  _rIsik(c, o, 60, 0.5 * ne, const Color(0xFFF4F8E8));
  _rYuzen(c, o, 1.35, t, 0.25 + 0.2 * math.sin(t) * (1 - in_), raise: 0.4);
}
