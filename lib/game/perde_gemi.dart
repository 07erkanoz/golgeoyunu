part of 'perde.dart';

// Nuh'un gemisi perdesi: buzun altındaki gemi, tufan, kuzgun ile güvercin,
// ambarda koparılan gölgeler, suların anası.

const _dNuh = _DeriLook(
  kaftan: Color(0xFF6A5AA0),
  astar: Color(0xFFD9A441),
  salvar: Color(0xFF8A4A24),
  kusak: Color(0xFFC8862E),
  cizme: Color(0xFF7A4A24),
  baslikRenk: Color(0xFFF0E0C0),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFF4EAD4),
  uzun: true,
  genis: 1.08,
  nurlu: true,
);
void _gemiPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  void sahne(double k, void Function() ciz) {
    final a = _gA(u, k);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _nBuz(c, time, u));
  sahne(1, () => _nTufan(c, time, u));
  sahne(2, () => _nZeytin(c, time, u));
  sahne(3, () => _nKopan(c, time, u));
  sahne(4, () => _nArayan(c, time, u));
  sahne(5, () => _nSuAnasi(c, time, u));
}

/// Gemi: kaburgalı gövde, ahşap ev, kemerli pencereler. Omurgası orijinde,
/// eni ~420, direğin ucu -238. [isik] pencerelerin ışığı.
void _nGemiCiz(Canvas c, double isik) {
  final el = _Deri(c, 1);
  // Direk ve toplanmış yelken.
  el._deri(
    el._uzuv(const Offset(-18, -120), const Offset(-18, -236), 4.6, 3),
    const Color(0xFF7A4A24),
  );
  el._deri(
    el._uzuv(const Offset(-74, -204), const Offset(40, -208), 2.6, 2.4),
    const Color(0xFF7A4A24),
    kontur: 0.9,
  );
  final yel = Path()..moveTo(-68, -202);
  for (var i = 0; i < 6; i++) {
    yel.quadraticBezierTo(-60.0 + i * 17, -184, -51.0 + i * 17, -203);
  }
  yel
    ..lineTo(33, -207)
    ..lineTo(-68, -206)
    ..close();
  el._deri(yel, const Color(0xFFD8B888));
  // Ev: tahta duvar, dört pencere, kiremitli çatı.
  el._deri(
    Path()..addRect(const Rect.fromLTRB(-122, -126, 92, -56)),
    const Color(0xFF9A6030),
  );
  for (var y = -118.0; y < -58; y += 8) {
    c.drawLine(Offset(-121, y), Offset(91, y), _aOyma(0.16, 0.9));
  }
  for (var i = 0; i < 4; i++) {
    final x = -92.0 + i * 52;
    _aPencere(c, x, -110, 22, 38, _ink(1));
    _aPencere(
      c,
      x,
      -106,
      15,
      33,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF3A1C0E),
          const Color(0xFFFFD88A),
          isik,
        )!,
    );
    c.drawLine(Offset(x, -106), Offset(x, -73), _stroke(_ink(1), 1.6));
    c.drawLine(Offset(x - 7, -88), Offset(x + 7, -88), _stroke(_ink(1), 1.6));
  }
  final cati = Path()
    ..moveTo(-142, -122)
    ..quadraticBezierTo(-104, -134, -84, -160)
    ..lineTo(54, -160)
    ..quadraticBezierTo(74, -134, 112, -122)
    ..close();
  el._deri(cati, const Color(0xFF9A3E20), kontur: 1.4);
  c.save();
  c.clipPath(cati);
  for (var j = 0; j < 5; j++) {
    for (var x = -146.0 + (j.isOdd ? 6 : 0); x < 116; x += 12) {
      c.drawArc(
        Rect.fromLTWH(x, -160 + j * 8.4, 12, 9),
        0,
        math.pi,
        false,
        _aOyma(0.26, 0.9),
      );
    }
  }
  c.restore();
  // Gövde.
  final gv = Path()
    ..moveTo(-212, -92)
    ..quadraticBezierTo(-196, -62, -150, -60)
    ..lineTo(140, -60)
    ..quadraticBezierTo(192, -64, 214, -106)
    ..quadraticBezierTo(218, -56, 168, -18)
    ..quadraticBezierTo(140, 0, 96, 0)
    ..lineTo(-104, 0)
    ..quadraticBezierTo(-190, -6, -212, -92)
    ..close();
  el._deri(gv, const Color(0xFFA0602C), kontur: 1.8);
  c.save();
  c.clipPath(gv);
  for (var j = 0; j < 7; j++) {
    final y = -52.0 + j * 8.4;
    c.drawPath(
      Path()
        ..moveTo(-216, y - 22 + j * 2)
        ..quadraticBezierTo(-150, y + 2, -60, y + 2)
        ..lineTo(80, y + 2)
        ..quadraticBezierTo(170, y, 216, y - 34 + j * 3),
      _stroke(Paint()..color = _Deri._kontur.withValues(alpha: 0.75), 1.4),
    );
    c.drawPath(
      Path()
        ..moveTo(-216, y - 20 + j * 2)
        ..quadraticBezierTo(-150, y + 4, -60, y + 4)
        ..lineTo(80, y + 4)
        ..quadraticBezierTo(170, y + 2, 216, y - 32 + j * 3),
      _aOyma(0.18, 0.8),
    );
  }
  for (var i = 0; i < 9; i++) {
    final x = -168.0 + i * 42;
    c.drawLine(
      Offset(x, -60),
      Offset(x * 0.86, 2),
      _stroke(Paint()..color = _Deri._kontur.withValues(alpha: 0.55), 3.4),
    );
  }
  c.restore();
  el._deri(
    Path()
      ..moveTo(-212, -92)
      ..quadraticBezierTo(-196, -62, -150, -60)
      ..lineTo(140, -60)
      ..quadraticBezierTo(192, -64, 214, -106)
      ..lineTo(207, -108)
      ..quadraticBezierTo(188, -72, 138, -69)
      ..lineTo(-148, -69)
      ..quadraticBezierTo(-190, -70, -206, -95)
      ..close(),
    const Color(0xFFD09040),
  );
  for (var i = 0; i < 15; i++) {
    el._delik(Offset(-142.0 + i * 20, -64.4), 1.7);
  }
}

void _nGemi(
  Canvas c,
  Offset dip,
  double s, {
  double rot = 0,
  double isik = 0.85,
}) {
  c.save();
  c.translate(dip.dx, dip.dy);
  c.rotate(rot);
  c.scale(s);
  c.drawPicture(
    isik > 0.5
        ? _sakli('gemi isik', (c) => _nGemiCiz(c, 1))
        : _sakli('gemi karanlik', (c) => _nGemiCiz(c, 0.05)),
  );
  c.restore();
}

const _nAk = (Color(0xFFF4E8D0), Color(0xFFD8C4A0));
const _nKara = (Color(0xFF2A2430), Color(0xFF14101A));

/// Uçan güvercin; [dal] gagasında zeytin dalı.
void _nGuvercin(
  Canvas c,
  Offset p,
  double s,
  double time, {
  bool sol = false,
  bool dal = false,
  double hiz = 11,
}) {
  c.save();
  c.translate(p.dx, p.dy);
  c.scale(sol ? -1 : 1, 1);
  _fKus(c, Offset.zero, s, time * hiz, 0, renk: _nAk, nur: 0.95);
  if (dal) {
    c.translate(20 * s, -1 * s + 1.8 * s * math.cos(time * hiz));
    _nDal(c, s, kuru: false);
  }
  c.restore();
}

/// Zeytin dalı: kökü orijinde.
void _nDal(Canvas c, double s, {bool kuru = true}) {
  c.drawLine(
    Offset.zero,
    Offset(12 * s, 7 * s),
    _stroke(Paint()..color = const Color(0xFF5A3A1E), 1.1 * s),
  );
  for (var i = 0; i < 6; i++) {
    c.save();
    c.translate((2.0 + i * 1.9) * s, (1.2 + i * 1.1) * s);
    c.rotate(i.isEven ? -0.7 : 1.7);
    c.drawOval(
      Rect.fromLTWH(0, -1.3 * s, 6.4 * s, 2.6 * s),
      Paint()..color = kuru ? const Color(0xFF8A7040) : const Color(0xFF6A8A3A),
    );
    c.restore();
  }
}

/// Konmuş güvercin: başı oynar, konuşurken göğsü kabarır.
void _nKonuk(
  Canvas c,
  Offset ayak,
  double s,
  double time, {
  bool sol = false,
  bool dal = false,
  double soz = 0,
  double huzun = 0,
  (Color, Color)? renk,
}) {
  final (g1, g2) = renk ?? _nAk;
  final el = _Deri(c, 1, renk == null ? 0.9 : 0.12);
  final b = 0.10 * math.sin(time * 5.2) * soz + 0.04 * math.sin(time * 1.4);
  c.save();
  c.translate(ayak.dx, ayak.dy);
  c.scale(sol ? -s : s, s);
  for (final x in const [-1.5, 2.5]) {
    c.drawLine(
      Offset(x, -6),
      Offset(x + 0.6, 0),
      _stroke(Paint()..color = const Color(0xFFB4452A), 1.2),
    );
  }
  el
    .._deri(
      Path()
        ..moveTo(-9, -8)
        ..lineTo(-24, -3)
        ..lineTo(-23, 1)
        ..lineTo(-7, -4)
        ..close(),
      g2,
      kontur: 0.8,
    )
    .._deri(
      Path()
        ..moveTo(-12, -9)
        ..cubicTo(-8, -17, 2, -20, 8, -19)
        ..cubicTo(13, -13, 9, -5, 2, -4)
        ..cubicTo(-4, -3, -10, -4, -12, -9)
        ..close(),
      g1,
      kontur: 0.8,
    )
    .._deri(
      Path()
        ..moveTo(4, -15)
        ..cubicTo(-4, -16, -12, -11, -19, -4)
        ..cubicTo(-9, -3, 1, -5, 4, -15)
        ..close(),
      g2,
      kontur: 0.7,
    );
  for (var i = 0; i < 3; i++) {
    c.drawLine(
      Offset(-1.0 - i * 3.4, -12.0 + i * 1.6),
      Offset(-8.0 - i * 3.0, -6.4 + i * 0.8),
      _stroke(Paint()..color = const Color(0xFF9A7A50), 0.6),
    );
  }
  c.save();
  c.translate(7, -18);
  c.rotate(b + 0.42 * huzun);
  el._deri(
    Path()
      ..moveTo(-4, 3)
      ..cubicTo(-4, -5, -1, -10, 4, -9.5)
      ..cubicTo(8.5, -9, 9, -4, 6.6, -1.6)
      ..cubicTo(4.4, 0, 3, 3, 1.6, 5)
      ..close(),
    g1,
    kontur: 0.8,
  );
  c.drawPath(
    Path()
      ..moveTo(7.8, -6.6)
      ..lineTo(12.6, -4.6)
      ..lineTo(7.8, -3.6)
      ..close(),
    Paint()..color = const Color(0xFFC07A34),
  );
  c.drawCircle(const Offset(4.6, -6), 1, Paint()..color = _Deri._kontur);
  if (dal) {
    c.translate(12, -4.8);
    _nDal(c, 0.95);
  }
  c.restore();
  c.restore();
}

// ------------------------------------------------------------------ 0

/// "İşte oradaydı: Nuh'un Gemisi!"
void _nBuz(Canvas c, double time, double u) {
  const yer = 350.0;
  c.drawRect(
    const Rect.fromLTRB(-60, -40, 840, 420),
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(450, 190),
        430,
        [
          const Color(0xFFFFE2B0).withValues(alpha: 0.62),
          const Color(0xFF4A5E54).withValues(alpha: 0.46),
          const Color(0xFF160E0A).withValues(alpha: 0.72),
        ],
        const [0, 0.5, 1],
      ),
  );
  _gKamera(c, 1 + 0.06 * _span(u, 0, 1), const Offset(380, 260), () {
    // Arkada buz perdeleri.
    c.drawPicture(
      _sakli('buz arka', (c) {
        for (var i = 0; i < 13; i++) {
          final x = -40 + i * 70.0;
          final h = 120.0 + (i * 53 % 90);
          c.drawPath(
            Path()
              ..moveTo(x - 30, -40)
              ..lineTo(x - 12, h * 0.6)
              ..lineTo(x + 4, h)
              ..lineTo(x + 20, h * 0.5)
              ..lineTo(x + 44, -40)
              ..close(),
            Paint()
              ..shader = ui.Gradient.linear(const Offset(0, 0), Offset(0, h), [
                const Color(0xFF1E3836).withValues(alpha: 0.75),
                const Color(0xFF6E9488).withValues(alpha: 0.32),
              ]),
          );
        }
      }),
    );
    _nGemi(c, const Offset(470, yer + 10), 1.12, rot: -0.03, isik: 0);
    // Geminin böğrünü tutan buz kütleleri.
    c.drawPicture(
      _sakli('buz on', (c) {
        for (final (x, h, w) in const [
          (300.0, 54.0, 46.0),
          (372.0, 34.0, 52.0),
          (640.0, 76.0, 50.0),
          (712.0, 128.0, 56.0),
          (560.0, 30.0, 58.0),
          (770.0, 176.0, 52.0),
        ]) {
          final p = Path()
            ..moveTo(x - w, yer + 14)
            ..lineTo(x - w * 0.7, yer - h * 0.62)
            ..lineTo(x - w * 0.1, yer - h)
            ..lineTo(x + w * 0.6, yer - h * 0.72)
            ..lineTo(x + w, yer + 14)
            ..close();
          c.drawPath(
            p,
            Paint()
              ..shader = ui.Gradient.linear(
                Offset(0, yer - h),
                Offset(0, yer + 14),
                [
                  const Color(0xFF8FB4A6).withValues(alpha: 0.82),
                  const Color(0xFF1C3836).withValues(alpha: 0.80),
                ],
              ),
          );
          c.drawPath(p, _stroke(_hole(0.75), 1.2));
          c.drawLine(
            Offset(x - w * 0.1, yer - h),
            Offset(x - w * 0.2, yer + 10),
            _stroke(_hole(0.55), 1),
          );
        }
        // Zemin: donmuş göl.
        c.drawRect(
          const Rect.fromLTRB(-80, yer, 860, 440),
          Paint()
            ..shader = ui.Gradient.linear(
              const Offset(0, yer),
              const Offset(0, 410),
              [const Color(0xFF3E5C56), const Color(0xFF0E1A18)],
            ),
        );
        for (var i = 0; i < 14; i++) {
          final x = -40.0 + i * 64;
          c.drawPath(
            Path()
              ..moveTo(x + (i * 37 % 41), yer + 3)
              ..lineTo(x + 24 - (i * 23 % 47), yer + 16 + (i % 3) * 6)
              ..lineTo(x + 40 - (i * 53 % 67), yer + 58),
            _stroke(_hole(0.42), 1),
          );
        }
        c.drawLine(
          const Offset(-80, yer),
          const Offset(860, yer),
          _stroke(_hole(0.8), 1.4),
        );
      }),
    );
    final sx = _agLerp(70, 232, _span(u, 0.04, 0.34));
    final dok = _gEase(_span(u, 0.36, 0.44));
    _agSaye(c, Offset(sx, yer + 3), 1.85, time, 1, raise: 0.5 * dok);
    // Dokunduğu tahtadan eski denizin ışığı yayılır.
    final dal = _span(u, 0.42, 0.72);
    if (dal > 0 && dal < 1) {
      for (var i = 0; i < 3; i++) {
        final k = (dal * 1.5 - i * 0.18).clamp(0.0, 1.0);
        c.drawArc(
          Rect.fromCircle(center: const Offset(284, 300), radius: 150 * k),
          -1.1,
          2.2,
          false,
          _stroke(_hole(0.7 * (1 - k)), 2),
        );
      }
    }
    // Güvercin süzülüp direğe konar.
    const kon = Offset(442, 98);
    final gel = _span(u, 0.55, 0.74);
    if (gel > 0 && gel < 1) {
      final e = _gEase(gel);
      _nGuvercin(
        c,
        Offset(840 - 398 * e, 30 + 60 * e - 34 * math.sin(math.pi * e)),
        1.25,
        time,
        sol: true,
      );
    } else if (gel >= 1) {
      _nKonuk(c, kon, 1.35, time, sol: true, dal: true);
    }
  });
  // Önde mağaranın ağzı: sarkıtlar, odak dışında.
  final on = Path()
    ..moveTo(-60, -60)
    ..lineTo(840, -60)
    ..lineTo(840, 420)
    ..lineTo(772, 420)
    ..quadraticBezierTo(786, 210, 724, 84);
  for (var i = 0; i < 12; i++) {
    final x = 724.0 - i * 56;
    final t = (i + 1) / 12;
    final y = 84 - 60 * math.sin(math.pi * t);
    on
      ..lineTo(x - 20, y + 42 + (i * 31 % 46))
      ..lineTo(x - 44, y - 4);
  }
  on
    ..quadraticBezierTo(-4, 210, 14, 420)
    ..lineTo(-60, 420)
    ..close();
  c.drawPath(
    on,
    Paint()
      ..color = const Color(0xFF140C08).withValues(alpha: 0.94)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
  );
}

// ------------------------------------------------------------------ 1

/// "Kırk gün kırk gece yağmur yağdı. Bütün dünya su oldu."
void _nTufan(Canvas c, double time, double u) {
  c.drawRect(
    const Rect.fromLTRB(-60, -40, 840, 420),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -20),
        const Offset(0, 340),
        [
          const Color(0xFF1A0C07).withValues(alpha: 0.88),
          const Color(0xFF3A1C10).withValues(alpha: 0.66),
          const Color(0xFF8A4A22).withValues(alpha: 0.35),
        ],
        const [0, 0.6, 1],
      ),
  );
  // Günler geçer: ay ile güneş bulutların ardında döner.
  final gun = _span(u, 1.06, 1.94) * 5;
  for (var i = 0; i < 6; i++) {
    final t = gun - i + 0.5;
    if (t < 0 || t > 1) continue;
    final o = Offset(60 + 660 * t, 150 - 96 * math.sin(math.pi * t));
    final g = math.sin(math.pi * t);
    c.drawCircle(
      o,
      46,
      Paint()
        ..shader = ui.Gradient.radial(o, 46, [
          const Color(0xFFFFF0D0).withValues(alpha: 0.5 * g),
          const Color(0x00FFF0D0),
        ]),
    );
    if (i.isEven) {
      c.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: o, radius: 14)),
          Path()
            ..addOval(Rect.fromCircle(center: o.translate(7, -3), radius: 12)),
        ),
        _hole(0.75 * g),
      );
    } else {
      c.drawCircle(o, 13, _hole(0.7 * g));
    }
  }
  _kBulutlar(c, 44, 260, 0.9, time * 16, tohum: 35, ara: 0.6);
  _kBulutlar(c, 92, 210, 0.62, -time * 9 - 4000, tohum: 36, ara: 0.9);
  const w = Color(0xFF2E170D);
  _kDalga(c, 262, time * 0.9, 9, const Color(0xFF5E3820), 1);
  _kDalga(c, 284, time, 12, const Color(0xFF462614), 2);
  final y = 330 + 11 * math.sin(time * 1.15) + 4 * math.sin(time * 2.1);
  final rot = 0.10 * math.sin(time * 1.15 + 1.1);
  final x = 330 + 70 * _span(u, 1, 2);
  _nGemi(c, Offset(x, y), 0.86, rot: rot);
  // Güvercin direğin ucunda, rüzgâra karşı.
  c.save();
  c.translate(x, y);
  c.rotate(rot);
  _nKonuk(c, const Offset(-15, -204), 1.0, time);
  c.restore();
  _kDalga(c, 316, time * 1.1, 13, w, 3);
  // Pruvada patlayan köpük.
  for (var i = 0; i < 22; i++) {
    final k = (time * 0.85 + i * 0.137) % 1;
    c.drawCircle(
      Offset(
        x + 156 + (i * 17 % 40) + 30 * k,
        312 - 74 * math.sin(math.pi * k) * (0.5 + (i % 4) / 6) + 20 * k,
      ),
      2.6 * (1 - k) + 0.6,
      _hole(0.75 * (1 - k)),
    );
  }
  _kDalga(c, 352, time * 1.25, 15, const Color(0xFF180B06), 4);
  // Fırtınanın karanlığı bulutları da boyar.
  c.drawRect(
    const Rect.fromLTRB(-60, -40, 840, 230),
    Paint()
      ..shader = ui.Gradient.linear(const Offset(0, 40), const Offset(0, 230), [
        const Color(0xFF160905).withValues(alpha: 0.62),
        const Color(0x00160905),
      ]),
  );
  // Yağmur.
  for (var i = 0; i < 90; i++) {
    final d = 0.5 + 0.5 * ((i * 41 % 100) / 100);
    final k = (time * (1.5 + d) + i * 0.6180339) % 1;
    final p = Offset((i * 89 % 940) - 20 - 74 * k, -20 + 440 * k);
    c.drawLine(
      p,
      p.translate(-4.4 * d, 25 * d),
      _stroke(_hole(0.34 * d), 0.8 + 0.7 * d),
    );
  }
}

// ------------------------------------------------------------------ 2

/// "Önce bir kuzgun saldı; dönmedi. Sonra beni saldı."
void _nZeytin(Canvas c, double time, double u) {
  final gun = _gEase(_span(u, 2.3, 2.9));
  final yes = _gEase(_span(u, 2.70, 2.95));
  final o = Offset(610, 250 - 86 * gun);
  c.drawCircle(
    o,
    250,
    Paint()
      ..shader = ui.Gradient.radial(o, 250, [
        const Color(0xFFFFF0C0).withValues(alpha: 0.35 + 0.5 * gun),
        const Color(0x00FFF0C0),
      ]),
  );
  c.drawCircle(o, 25, Paint()..color = const Color(0xFFFFE6A0));
  _kBulutlar(c, 74, 160, 0.03, time * 4, tohum: 37, ara: 2.0);
  // Sudan çıkan tepeler yeşerir.
  final tepe = Path()..moveTo(350, 320);
  for (var x = 350.0; x <= 840; x += 10) {
    final t = (x - 350) / 490;
    tepe.lineTo(
      x,
      306 -
          (62 * math.sin(math.pi * math.min(1, t * 1.15)) +
                  9 * math.sin(x / 23)) *
              _gEase(_span(u, 2.1, 2.7)) *
              math.min(1, t * 6),
    );
  }
  tepe
    ..lineTo(840, 330)
    ..close();
  c.drawPath(
    tepe,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 226),
        const Offset(0, 320),
        [
          Color.lerp(const Color(0xFFA06A40), const Color(0xFF6A8A3E), yes)!,
          Color.lerp(const Color(0xFF6A3E22), const Color(0xFF2E4A28), yes)!,
        ],
      ),
  );
  if (yes > 0) {
    for (var i = 0; i < 17; i++) {
      final x = 430.0 + i * 22;
      final t = (x - 350) / 490;
      final y =
          306 -
          62 * math.sin(math.pi * math.min(1, t * 1.15)) -
          9 * math.sin(x / 23);
      final b =
          (18.0 + (i * 7 % 12)) *
          _gEase((yes * 1.6 - i * 0.035).clamp(0.0, 1.0));
      c.drawLine(
        Offset(x, y + 4),
        Offset(x, y - b * 0.5),
        _stroke(Paint()..color = const Color(0xFF5A3A1E), 1.8),
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x, y - b * 0.8),
          width: b * 0.8,
          height: b,
        ),
        Paint()..color = Color(i.isEven ? 0xFF5E7E38 : 0xFF48662E),
      );
    }
  }
  _kDalga(c, 304, time * 0.6, 2, const Color(0xFF7A4622), 1);
  final y = 344 + 2.5 * math.sin(time * 0.9);
  final rot = 0.014 * math.sin(time * 0.9 + 1);
  const gx = 214.0;
  _nGemi(c, Offset(gx, y), 0.92, rot: rot);
  // Nuh pruvada.
  final kuz = _span(u, 2.02, 2.07);
  final sal = _span(u, 2.38, 2.42);
  final don = _span(u, 2.66, 2.80);
  final kol =
      _gEase(_span(u, 2.0, 2.05)) * (1 - _gEase(_span(u, 2.14, 2.2))) +
      _gEase(_span(u, 2.34, 2.40)) *
          (1 - 0.35 * _span(u, 2.46, 2.52)) *
          (1 - _span(u, 2.94, 2.97));
  final bak = _gEase(_span(u, 2.2, 2.26)) * (1 - _gEase(_span(u, 2.32, 2.36)));
  final np = _DeriPose(
    egim: 0.02 - 0.03 * kol,
    bas: -0.12 * kol - 0.1 * bak + 0.02 * math.sin(time * 1.2),
    omuzOn: 0.35 + 1.45 * kol + 1.7 * bak,
    dirsekOn: 0.45 - 0.2 * kol + 0.5 * bak,
    omuzArka: -0.1 + 0.5 * kol,
    etek: 0.04 * math.sin(time * 1.3),
  );
  final nf = Offset(gx + 118, y - 60);
  _Deri.ciz(c, nf, 126, _dNuh, np);
  final el = _Deri.el(nf, 126, _dNuh, np).translate(4, -4);
  // Kuzgun: uzaklaşır, dönmez.
  if (kuz > 0 && u < 2.36) {
    final k = _span(u, 2.06, 2.34);
    _fKus(
      c,
      el + Offset(480 * k, -120 * math.sin(k * 2.2) - 10),
      1.5 - 0.9 * k,
      time * 8,
      0,
      renk: _nKara,
      yat: -0.12,
    );
  }
  // Güvercin: gider, dalla döner, avucuna konar.
  if (sal > 0 && don < 1) {
    final k = _span(u, 2.42, 2.56);
    if (don <= 0) {
      if (k < 1) {
        _nGuvercin(
          c,
          el + Offset(430 * _gEase(k), -96 * math.sin(k * 2.0) - 8),
          1.35 - 0.7 * k,
          time,
        );
      }
    } else {
      final e = _gEase(don);
      _nGuvercin(
        c,
        Offset.lerp(Offset(el.dx + 430, el.dy - 96), el.translate(0, -12), e)! +
            Offset(0, 40 * math.sin(math.pi * e)),
        0.65 + 0.75 * e,
        time,
        sol: true,
        dal: true,
      );
    }
  } else if (don >= 1) {
    _nKonuk(c, el.translate(9, 1), 1.2, time, sol: true, dal: true);
  }
  _kDalga(c, 336, time * 0.7, 2.6, const Color(0xFF4A4640), 3);
  // Güneşin sudaki yolu.
  for (var i = 0; i < 12; i++) {
    final yy = 312 + i * 7.0;
    final g = 10 + i * 5 + 8 * math.sin(time * 1.6 + i * 1.4);
    c.drawLine(
      Offset(o.dx - g, yy),
      Offset(o.dx + g, yy),
      _stroke(_hole(0.42 * gun * (1 - i / 14)), 1.6),
    );
  }
}

// ------------------------------------------------------------------ 3-5

/// Ambarın içi: kaburgalar, tahta duvar, kirişler.
void _nAmbar(Canvas c, {double koyu = 0}) {
  c.drawPicture(
    _sakli('ambar', (c) {
      final duvar = Paint()
        ..shader = ui.Gradient.radial(
          const Offset(390, 170),
          470,
          const [Color(0xFFB87A44), Color(0xFF7A4522), Color(0xFF2E170C)],
          const [0, 0.5, 1],
        );
      c.drawRect(const Rect.fromLTRB(-60, -40, 840, 440), duvar);
      for (var y = 6.0; y < 344; y += 21) {
        final e = 4 * math.sin(y);
        c.drawPath(
          Path()
            ..moveTo(-60, y + e)
            ..quadraticBezierTo(390, y - 9, 840, y + e * 0.5),
          _stroke(
            Paint()..color = const Color(0xFF2A1409).withValues(alpha: 0.5),
            1.3,
          ),
        );
        c.drawPath(
          Path()
            ..moveTo(-60, y + e + 2)
            ..quadraticBezierTo(390, y - 7, 840, y + e * 0.5 + 2),
          _aOyma(0.12, 0.9),
        );
      }
      // Kaburgalar.
      for (var i = 0; i < 8; i++) {
        final x = -10.0 + i * 114;
        final yon = (x - 390) / 390;
        final p = Path()
          ..moveTo(x - 9, -40)
          ..quadraticBezierTo(x - 9 + 40 * yon, 170, x - 9 + 4 * yon, 352)
          ..lineTo(x + 9 + 4 * yon, 352)
          ..quadraticBezierTo(x + 9 + 40 * yon, 170, x + 9, -40)
          ..close();
        _Deri(c, 1)._deri(p, const Color(0xFF6A3C1E), kontur: 1.2);
      }
      // Tavan kirişi.
      _Deri(c, 1)
        .._deri(
          Path()..addRect(const Rect.fromLTRB(-60, -40, 840, 26)),
          const Color(0xFF5A3218),
          kontur: 1.4,
        )
        .._sira(const Offset(-20, 18), const Offset(800, 18), 34, 1.4);
      // Döşeme: tahta, üstünde saman.
      c.drawRect(
        const Rect.fromLTRB(-60, 344, 840, 440),
        _aDeri(
          344,
          410,
          1,
          ust: const Color(0xFF5E3419),
          alt: const Color(0xFF1C0D06),
        ),
      );
      for (var i = 0; i < 12; i++) {
        final x = -40.0 + i * 74;
        c.drawLine(Offset(x, 346), Offset(x - 34 + i * 6, 410), _aOyma(0.2, 1));
      }
      c.drawLine(
        const Offset(-60, 345),
        const Offset(840, 345),
        _aOyma(0.5, 1.3),
      );
      for (var i = 0; i < 90; i++) {
        final x = (i * 97 % 860) - 40.0, y = 346.0 + (i * 13 % 16);
        final q = (i * 37 % 60 - 30) / 40;
        c.drawLine(
          Offset(x, y),
          Offset(x + 13 * math.cos(q), y + 6 * math.sin(q)),
          _stroke(
            Paint()..color = const Color(0xFFD9A85A).withValues(alpha: 0.65),
            1.2,
          ),
        );
      }
    }),
  );
  if (koyu > 0) {
    c.drawRect(
      const Rect.fromLTRB(-60, -40, 840, 440),
      Paint()..color = const Color(0xFF0C0608).withValues(alpha: koyu),
    );
  }
}

/// Hiç sönmeyen ışık: kirişe asılı kandil.
void _nKandil(Canvas c, Offset o, double time, double a) {
  c.drawCircle(
    o,
    190,
    Paint()
      ..shader = ui.Gradient.radial(o, 190, [
        const Color(0xFFFFE0A0)
            .withValues(alpha: (0.62 + 0.05 * math.sin(time * 5)) * a),
        const Color(0x00FFE0A0),
      ]),
  );
  for (final x in const [-12.0, 0.0, 12.0]) {
    c.drawLine(
      Offset(o.dx, 22),
      o.translate(x, 2),
      _stroke(Paint()..color = const Color(0xFFC8903A), 1.2),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(o.dx - 4.6, o.dy + 2)
      ..quadraticBezierTo(
        o.dx - 6,
        o.dy - 8,
        o.dx + math.sin(time * 6),
        o.dy - 19 - 2 * math.sin(time * 9),
      )
      ..quadraticBezierTo(o.dx + 6, o.dy - 8, o.dx + 4.6, o.dy + 2)
      ..close(),
    Paint()..color = const Color(0xFFFFF0B8).withValues(alpha: a),
  );
  _Deri(c, 1)._deri(
    Path()
      ..moveTo(o.dx - 16, o.dy)
      ..quadraticBezierTo(o.dx - 12, o.dy + 17, o.dx, o.dy + 19)
      ..quadraticBezierTo(o.dx + 12, o.dy + 17, o.dx + 16, o.dy)
      ..quadraticBezierTo(o.dx, o.dy + 5, o.dx - 16, o.dy)
      ..close(),
    const Color(0xFFE0A040),
  );
}

/// Hayvan tasviri: boyalı deri, oymalı; ya da yalnız gölgesi.
void _nHayvan(
  Canvas c,
  Path yol,
  Offset ayak,
  double h,
  Color boya, {
  bool sol = false,
  bool golge = false,
  double a = 1,
  double rot = 0,
  double isik = 0,
  bool ak = false,
}) {
  if (a <= 0.01) return;
  final b = yol.getBounds();
  final s = h / b.height;
  c.save();
  c.translate(ayak.dx, ayak.dy);
  c.rotate(rot);
  c.scale(sol ? -s : s, s);
  c.translate(-b.center.dx, -b.bottom);
  if (golge) {
    c.drawPath(
      yol,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF120A0C),
          const Color(0xFF7A5A48),
          isik,
        )!.withValues(alpha: a)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.6 / s),
    );
    if (isik > 0.05) {
      c.drawPath(yol, _stroke(_hole(0.8 * isik * a), 1.3 / s));
    }
  } else {
    final el = _Deri(c, 1, ak ? 0.95 : 0).._deri(yol, boya, kontur: 1.5 / s);
    c.save();
    c.clipPath(yol);
    for (var i = 0; i < 16; i++) {
      el._delik(
        Offset(
          b.left + b.width * (0.24 + 0.5 * ((i * 37 % 100) / 100)),
          b.top + b.height * (0.34 + 0.26 * ((i * 61 % 100) / 100)),
        ),
        1.1 / s,
      );
    }
    c.restore();
  }
  c.restore();
}

/// Kafes: kalın ahşap çerçeve, demir çubuklar.
void _nKafes(Canvas c, Rect r, {double kapak = 1}) {
  final el = _Deri(c, 1);
  c.save();
  c.clipRect(r.inflate(12));
  c.translate(0, -(r.height + 14) * (1 - kapak));
  for (var x = r.left + 14; x < r.right - 4; x += 17) {
    c.drawLine(
      Offset(x, r.top),
      Offset(x, r.bottom),
      _stroke(Paint()..color = const Color(0xFF140B08), 5),
    );
    c.drawLine(
      Offset(x - 1, r.top),
      Offset(x - 1, r.bottom),
      _stroke(Paint()..color = const Color(0xFF6A5444), 1.4),
    );
  }
  c.restore();
  for (final q in [
    Rect.fromLTRB(r.left - 7, r.top - 7, r.right + 7, r.top + 6),
    Rect.fromLTRB(r.left - 7, r.bottom - 5, r.right + 7, r.bottom + 7),
    Rect.fromLTRB(r.left - 7, r.top - 7, r.left + 5, r.bottom + 7),
    Rect.fromLTRB(r.right - 5, r.top - 7, r.right + 7, r.bottom + 7),
  ]) {
    el._deri(Path()..addRect(q), const Color(0xFF7A4822), kontur: 1.2);
  }
}

/// "Hayvanların gölgelerini eşlerinden kopardılar."
void _nKopan(Canvas c, double time, double u) {
  const yer = 356.0;
  _nAmbar(c);
  final cal = _gEase(_span(u, 3.60, 3.76));
  _nKandil(c, const Offset(300, 92), time, 1 - 0.75 * cal);
  // Geriden bir çift geyik.
  for (final (x, sol, f) in const [(96.0, false, 0.0), (178.0, true, 1.0)]) {
    _nHayvan(
      c,
      MythShapes.deer,
      Offset(x + 12, yer - 10),
      118,
      const Color(0xFF000000),
      sol: sol,
      golge: true,
      a: 0.34,
    );
    _nHayvan(
      c,
      MythShapes.deer,
      Offset(x, yer - 6),
      112,
      const Color(0xFFB4773A),
      sol: sol,
      rot: 0.012 * math.sin(time * 1.3 + f),
    );
  }
  const kafes = Rect.fromLTRB(628, 196, 764, 350);
  c.drawRect(
    kafes,
    Paint()..color = const Color(0xFF0E0708).withValues(alpha: 0.72),
  );
  final cek = _gEase(_span(u, 3.34, 3.76));
  final ger = _gEase(_span(u, 3.25, 3.34));
  // Aslan ile eşi; eşinin gölgesi zincirle kopar.
  _nHayvan(
    c,
    MythShapes.lion,
    const Offset(316, yer - 2),
    92,
    const Color(0xFF000000),
    golge: true,
    a: 0.36,
  );
  _nHayvan(
    c,
    MythShapes.lion,
    const Offset(304, yer + 2),
    86,
    const Color(0xFFD08A34),
    rot: -0.03 * ger + 0.01 * math.sin(time * 1.4),
  );
  final gx = 442 + 8 * ger + 246 * cek;
  final dir = 1 - _span(u, 3.80, 3.86);
  void golgesi() => _nHayvan(
    c,
    MythShapes.lion,
    Offset(gx, yer - 5 - 6 * math.sin(math.pi * cek)),
    92,
    const Color(0xFF000000),
    sol: true,
    golge: true,
    a: 0.40 + 0.42 * ger,
    rot: (0.10 * ger + 0.05 * math.sin(time * 13)) * dir * ger,
    isik: 0.12 * ger,
  );
  golgesi();
  _nHayvan(
    c,
    MythShapes.lion,
    const Offset(428, yer + 2),
    82,
    Color.lerp(const Color(0xFFD08A34), const Color(0xFF7A6250), cek)!,
    sol: true,
    rot: 0.05 * ger * (1 - cek) + 0.10 * cek,
  );
  _nKafes(c, kafes, kapak: _gEase(_span(u, 3.79, 3.84)));
  // Kandilci: girer, zinciri atar, çeker; gölge kafese kapanınca çıkar.
  final gel = _gEase(_span(u, 3.04, 3.22));
  final git = _gEase(_span(u, 3.86, 3.97));
  final kx = 910 - 318 * gel + 40 * cek + 330 * git;
  final yuz = u < 3.86;
  if (ShadowArt.ready) {
    const s = 3.3;
    final faz = (kx / s / illustratedGuardStride(0) * (yuz ? -1 : 1)) % 1.0;
    final sal = 0.06 * math.sin(time * 1.6);
    final art = guardLampArt(faz, 1, 0, 0, sal, illustrated: true);
    final d = (art - guardArtFeet) * (guardArtScale * s);
    final l = Offset(kx + (yuz ? -d.dx : d.dx), yer + 6 + d.dy);
    if (ger > 0 && cek < 1) {
      final e = Offset(kx - 18, yer - 92);
      final t = Offset(gx + 28, yer - 52);
      final uc = Offset.lerp(e, t, ger)!;
      for (var i = 0; i <= 13; i++) {
        final q = i / 13;
        final o =
            Offset.lerp(e, uc, q)! +
            Offset(0, 16 * math.sin(math.pi * q) * (1 - cek * 0.8));
        c.save();
        c.translate(o.dx, o.dy);
        c.rotate(i.isEven ? 0.2 : 1.5);
        c.drawOval(
          const Rect.fromLTWH(-6, -3, 12, 6),
          _stroke(Paint()..color = const Color(0xFFB8A894), 2.2),
        );
        c.restore();
      }
    }
    // Kandilin ışığı da fenere akar.
    for (var i = 0; i < 12; i++) {
      final q = _span(u, 3.58 + i * 0.008, 3.72 + i * 0.008);
      if (q <= 0 || q >= 1) continue;
      c.drawCircle(
        Offset.lerp(const Offset(300, 84), l, q)! +
            Offset(0, -46 * math.sin(math.pi * q)),
        4.4 - i * 0.24,
        _hole(0.95 * math.sin(math.pi * q)),
      );
    }
    c.drawCircle(
      l,
      92,
      Paint()
        ..shader = ui.Gradient.radial(l, 92, [
          Cartoon.danger.withValues(alpha: 0.42 + 0.3 * cal),
          Cartoon.danger.withValues(alpha: 0),
        ]),
    );
    c.save();
    c.translate(kx, yer + 6);
    // Dönerken kâğıt gibi incelir.
    final don = _span(u, 3.835, 3.885) * 2 - 1;
    c.scale(s * (don.abs() < 0.12 ? (don < 0 ? -0.12 : 0.12) : don), s);
    drawShadowGuard(
      c,
      feet: Offset.zero,
      phase: faz,
      weight: 1,
      run: 0,
      lean: 0,
      lampAngle: sal,
      doubt: 0,
      flameTime: time,
      silhouette: true,
      deri: true,
      ink: PerdePainter._ink,
      rim: Cartoon.danger.withValues(alpha: 0.4),
      eye: Cartoon.danger,
      lampGlass: Cartoon.danger.withValues(alpha: 0.95),
    );
    c.restore();
  }
  // Güvercin kirişten anlatır.
  _nKonuk(
    c,
    const Offset(700, 189),
    1.5,
    time,
    sol: true,
    soz: 0.6,
    huzun: 0.6 * cek,
  );
}

/// "Ayrı düşen gölgeler birbirini arıyordu… O da birini arıyordu."
void _nArayan(Canvas c, double time, double u) {
  _nAmbar(c, koyu: 0.42);
  final sx = _agLerp(60, 640, _span(u, 4.02, 4.78));
  final isik = Offset(sx + 30, 300);
  c.drawCircle(
    isik,
    230,
    Paint()
      ..shader = ui.Gradient.radial(isik, 230, [
        const Color(0xFFFFD080).withValues(alpha: 0.40),
        const Color(0x00FFD080),
      ]),
  );
  // Kafesler: yan yana iki eş, aralarında tahta; ışık geçerken seçilirler.
  for (final (i, (l, yol, h)) in [
    (40.0, MythShapes.lion, 74.0),
    (286.0, MythShapes.deer, 100.0),
    (532.0, MythShapes.horse, 104.0),
  ].indexed) {
    for (final k in const [0, 1]) {
      final r = Rect.fromLTRB(l + k * 112, 108, l + k * 112 + 100, 236);
      c.drawRect(
        r,
        Paint()..color = const Color(0xFF0A0506).withValues(alpha: 0.7),
      );
      final yak = (1 - (r.center.dx - sx).abs() / 230).clamp(0.0, 1.0);
      final yon = k == 0 ? 1.0 : -1.0;
      final ara = yon * (11 + 9 * math.sin(time * 0.9 + i * 2 + k * 0.4));
      c.save();
      c.clipRect(r);
      _nHayvan(
        c,
        yol,
        Offset(r.center.dx + ara, r.bottom - 4),
        h,
        const Color(0xFF000000),
        sol: k == 1,
        golge: true,
        a: 0.92,
        isik: 0.10 + 0.85 * _gEase(yak),
        rot: 0.02 * math.sin(time * 1.3 + i + k),
      );
      c.restore();
      _nKafes(c, r);
    }
  }
  final uz = _gEase(_span(u, 4.80, 4.88));
  _agSaye(c, Offset(sx, 358), 1.8, time, 1, raise: 0.4 * uz);
}

/// Ak Ana: suların anası. Karşıdan, anaç; kapalı gözleri gülümser, iki
/// ak örgüsü göğsüne iner, entarisi belden aşağı suya karışır. Orijin
/// suyun yüzü, boyu ~205. [kucak] kollarını açar.
void _nAkAna(
  Canvas c,
  Offset su,
  double s,
  double time,
  double kucak,
  double isik,
) {
  const kenar = Color(0xFF4A2A18);
  final nefes = math.sin(time * 1.1);
  Paint boya(Offset a, Offset b, List<Color> r, [List<double>? d]) =>
      Paint()..shader = ui.Gradient.linear(a, b, r, d);
  void parca(Path p, Paint b, {double w = 0.9}) {
    c.drawPath(p, b);
    c.drawPath(
      p,
      _stroke(Paint()..color = kenar.withValues(alpha: 0.75), w)
        ..strokeJoin = StrokeJoin.round,
    );
  }

  c.save();
  c.translate(su.dx, su.dy);
  c.scale(s);
  // Başının ardında ışıktan şemse.
  const hm = Offset(0, -170);
  c.drawCircle(
    hm,
    92,
    Paint()
      ..shader = ui.Gradient.radial(
        hm,
        92,
        const [Color(0xF2FFF8E0), Color(0x88FFEBC0), Color(0x00FFEBC0)],
        const [0, 0.42, 1],
      )
      ..color = Color.fromRGBO(0, 0, 0, isik),
  );
  // Çevresinde ağır ağır dönen su damlaları.
  for (var i = 0; i < 16; i++) {
    final q = i * math.pi / 8 + time * 0.12;
    final r = (i.isEven ? 53.0 : 48.0) + 2 * math.sin(time * 1.4 + i * 1.9);
    c.save();
    c.translate(hm.dx + math.cos(q) * r, hm.dy + math.sin(q) * r);
    c.rotate(q + math.pi / 2);
    final b = i.isEven ? 1.0 : 0.66;
    c.drawPath(
      Path()
        ..moveTo(0, -7 * b)
        ..cubicTo(4.6 * b, -1 * b, 4 * b, 5 * b, 0, 5 * b)
        ..cubicTo(-4 * b, 5 * b, -4.6 * b, -1 * b, 0, -7 * b)
        ..close(),
      Paint()
        ..color = (i.isEven ? const Color(0xFFD8F0EA) : const Color(0xFFFFF0C8))
            .withValues(alpha: 0.85 * isik),
    );
    c.restore();
  }
  c.drawCircle(hm, 38, _stroke(_hole(0.65), 1.2));

  // Sırtındaki saç: iki yana açılıp suda çözülür.
  for (final yan in const [-1.0, 1.0]) {
    for (var i = 5; i >= 0; i--) {
      final f = math.sin(time * 0.9 + i * 0.7 + yan);
      final x0 = yan * (6.0 + i * 1.4), en = 9.0;
      final uc = Offset(yan * (30 + i * 9 + 4 * f), -34.0 - i * 9 + 3 * f);
      final p = Path()
        ..moveTo(x0, -186)
        ..cubicTo(
          yan * (26 + i * 3),
          -172,
          yan * (24 + i * 6 + 5 * f),
          -110,
          uc.dx,
          uc.dy,
        )
        ..cubicTo(
          yan * (15 + i * 5 + 5 * f),
          -96,
          yan * (14 + i * 2),
          -150,
          x0 - yan * en,
          -176,
        )
        ..close();
      parca(
        p,
        boya(const Offset(0, -186), const Offset(0, -34), [
          Color(i.isEven ? 0xFFFFF6E4 : 0xFFF4E2C4),
          Color(i.isEven ? 0xFFDDE8DC : 0xFFC4DAD2),
        ]),
        w: 0.6,
      );
    }
  }

  // Entari: omuzlardan bele süzülür, suya doğru dalga dalga açılır.
  final ent = Path()
    ..moveTo(-9, -153)
    ..cubicTo(-20, -150, -30, -146, -32, -136)
    ..cubicTo(-31, -118, -23, -106, -21, -92)
    ..cubicTo(-28, -62, -48, -32, -66 + 2 * nefes, 10)
    ..lineTo(66 - 2 * nefes, 10)
    ..cubicTo(48, -32, 28, -62, 21, -92)
    ..cubicTo(23, -106, 31, -118, 32, -136)
    ..cubicTo(30, -146, 20, -150, 9, -153)
    ..close();
  parca(
    ent,
    boya(
      const Offset(0, -153),
      const Offset(0, 8),
      const [
        Color(0xFFFFFDF4),
        Color(0xFFF8EBD2),
        Color(0xFFCFE4DC),
        Color(0xFF8FC0BC),
      ],
      const [0, 0.42, 0.74, 1],
    ),
    w: 1,
  );
  c.save();
  c.clipPath(ent);
  for (var i = -4; i <= 4; i++) {
    final f = 3 * math.sin(time * 1.1 + i);
    c.drawPath(
      Path()
        ..moveTo(i * 3.6, -88)
        ..cubicTo(i * 6.0, -62, i * 9.5 + f, -34, i * 15.0 + f, 10),
      _stroke(
        Paint()..color = const Color(0xFF9AB4A8).withValues(alpha: 0.55),
        1.1,
      ),
    );
  }
  // Etekte ışıktan dalgalar yukarı yürür.
  for (var j = 0; j < 4; j++) {
    final k = (time * 0.16 + j / 4) % 1;
    final y = 4 - 62 * k;
    final p = Path()..moveTo(-70, y);
    for (var x = -70.0; x <= 70; x += 14) {
      p.quadraticBezierTo(x + 3.5, y - 5, x + 7, y);
      p.quadraticBezierTo(x + 10.5, y + 5, x + 14, y);
    }
    c.drawPath(
      p,
      _stroke(
        Paint()
          ..color = const Color(0xFFFFFFFF)
              .withValues(alpha: 0.75 * math.sin(math.pi * k)),
        1.3,
      ),
    );
  }
  c.restore();
  // Yakada ve göğüste altın işleme.
  c.drawPath(
    Path()
      ..moveTo(-12, -151)
      ..quadraticBezierTo(0, -132, 12, -151),
    _stroke(Paint()..color = const Color(0xFFDCA63E), 2.4),
  );
  for (var i = 0; i < 5; i++) {
    c.drawCircle(
      Offset(-8.0 + i * 4, -140.6 - (i - 2).abs() * 1.9),
      1.5,
      Paint()..color = const Color(0xFFE8BC54),
    );
  }

  // Kollar: geniş yenleri su gibi dökülür, avuçları açık.
  for (final yan in const [-1.0, 1.0]) {
    c.save();
    c.scale(yan, 1);
    final kal = kucak * 20 + 1.2 * nefes;
    final dir = Offset(47 + 5 * kucak, -104 - kal * 0.30);
    final el = Offset(62 + 22 * kucak, -94 - kal * 1.15);
    // El.
    c.save();
    c.translate(el.dx, el.dy);
    c.rotate(-0.10 - 0.42 * kucak);
    const ten = [Color(0xFFFBE0C2), Color(0xFFE8BE98)];
    for (final (q, b) in const [
      (0.30, 12.0),
      (0.08, 13.6),
      (-0.14, 13.0),
      (-0.36, 11.0),
    ]) {
      final u = Offset(5 + math.cos(q) * b, math.sin(q) * b);
      c.drawLine(
        const Offset(3, 0),
        u,
        _stroke(Paint()..color = kenar.withValues(alpha: 0.8), 4.4),
      );
      c.drawLine(const Offset(3, 0), u, _stroke(Paint()..color = ten[0], 3.1));
    }
    c.drawLine(
      const Offset(2, -2),
      const Offset(8, -9),
      _stroke(Paint()..color = kenar.withValues(alpha: 0.8), 4.2),
    );
    c.drawLine(
      const Offset(2, -2),
      const Offset(8, -9),
      _stroke(Paint()..color = ten[0], 2.9),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(3, 0), width: 12, height: 9),
      Paint()..color = ten[0],
    );
    c.restore();
    final f = 2.5 * math.sin(time * 1.3 + yan);
    final yen = Path()
      ..moveTo(22, -146)
      ..cubicTo(33, -146, 42, -130, dir.dx + 4, dir.dy - 9)
      ..quadraticBezierTo(
        (dir.dx + el.dx) / 2 + 2,
        (dir.dy + el.dy) / 2 - 8,
        el.dx + 2,
        el.dy - 6,
      )
      ..quadraticBezierTo(el.dx + 5, el.dy + 1, el.dx + 1, el.dy + 7)
      ..cubicTo(
        el.dx + 3 + f,
        el.dy + 26,
        el.dx - 4 + f,
        el.dy + 46,
        el.dx - 12 + f,
        el.dy + 60,
      )
      ..cubicTo(el.dx - 20, el.dy + 40, dir.dx - 9, dir.dy + 20, 26, -112)
      ..close();
    parca(
      yen,
      boya(
        const Offset(0, -146),
        Offset(0, el.dy + 58),
        const [Color(0xFFFFFDF4), Color(0xFFF6E8D0), Color(0xFFB4D6CE)],
        const [0, 0.5, 1],
      ),
    );
    for (var i = 0; i < 3; i++) {
      c.drawPath(
        Path()
          ..moveTo(dir.dx - 6 + i * 6, dir.dy + 1)
          ..quadraticBezierTo(
            el.dx - 14 + i * 5,
            el.dy + 18,
            el.dx - 13 + i * 4 + f,
            el.dy + 44 - i * 6,
          ),
        _stroke(
          Paint()..color = const Color(0xFF9AB4A8).withValues(alpha: 0.6),
          0.9,
        ),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(el.dx + 2, el.dy - 6)
        ..quadraticBezierTo(el.dx + 5, el.dy + 1, el.dx + 1, el.dy + 7),
      _stroke(Paint()..color = const Color(0xFFDCA63E), 2.2),
    );
    // Yeninin ucundan süzülen su.
    for (var i = 0; i < 6; i++) {
      final k = (time * 0.75 + i / 6 + yan * 0.13) % 1;
      final y0 = el.dy + 56;
      c.drawCircle(
        Offset(el.dx - 12 + f + (i % 3) - 1, y0 + (4 - y0) * k * k),
        1.7 - 0.7 * k,
        _hole(0.9 * math.min(1, k * 8)),
      );
    }
    c.restore();
  }

  // Kuşak: altın, al şeritli; uçları sarkar.
  final kus = Path()
    ..moveTo(-21.5, -97)
    ..quadraticBezierTo(0, -91, 21.5, -97)
    ..lineTo(22.5, -87)
    ..quadraticBezierTo(0, -80, -22.5, -87)
    ..close();
  for (final x in const [-3.0, 3.0]) {
    parca(
      Path()
        ..moveTo(x - 3, -84)
        ..quadraticBezierTo(x * 1.6, -64, x * 2.2 - 3 + nefes, -46)
        ..lineTo(x * 2.2 + 4 + nefes, -47)
        ..quadraticBezierTo(x * 1.6 + 5, -64, x + 3, -84)
        ..close(),
      Paint()..color = const Color(0xFFE0B050),
      w: 0.7,
    );
  }
  parca(kus, Paint()..color = const Color(0xFFE4B654), w: 0.8);
  c.drawPath(
    Path()
      ..moveTo(-22, -92)
      ..quadraticBezierTo(0, -85.5, 22, -92),
    _stroke(Paint()..color = const Color(0xFFB8432E), 1.7),
  );

  // Baş: Sâye'ye doğru hafifçe eğik.
  c.save();
  c.translate(0, -152);
  c.rotate(-0.07 - 0.05 * kucak + 0.012 * nefes);
  parca(
    Path()
      ..moveTo(-6, 4)
      ..lineTo(-5.4, -10)
      ..lineTo(5.4, -10)
      ..lineTo(6, 4)
      ..quadraticBezierTo(0, 9, -6, 4)
      ..close(),
    Paint()..color = const Color(0xFFEFC8A2),
    w: 0.7,
  );
  final yuz = Path()
    ..moveTo(0, -4)
    ..cubicTo(-9, -5.4, -14.6, -14, -14.4, -25)
    ..cubicTo(-14, -39, 14, -39, 14.4, -25)
    ..cubicTo(14.6, -14, 9, -5.4, 0, -4)
    ..close();
  parca(
    yuz,
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(-2, -22),
        24,
        const [Color(0xFFFFF0DC), Color(0xFFF8D8B4), Color(0xFFE2B48C)],
        const [0, 0.55, 1],
      ),
    w: 0.8,
  );
  final ince = _stroke(Paint()..color = const Color(0xFF7A4E38), 1.05);
  for (final x in const [-1.0, 1.0]) {
    // Gülümseyen kapalı göz, kirpikler, kaş.
    c.drawPath(
      Path()
        ..moveTo(x * 3.2, -20.4)
        ..quadraticBezierTo(x * 6.4, -17.6, x * 9.8, -20.8),
      ince,
    );
    for (final k in const [0.45, 0.72, 0.96]) {
      final o = Offset(
        x * (3.2 + 6.6 * k),
        -20.4 + 1.7 * math.sin(math.pi * k),
      );
      c.drawLine(
        o,
        o.translate(x * 1.0 * k, 1.7),
        _stroke(Paint()..color = const Color(0xFF7A4E38), 0.6),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(x * 3, -25.6)
        ..quadraticBezierTo(x * 6.6, -28.2, x * 10.2, -25.6),
      _stroke(Paint()..color = const Color(0xFFB08A60), 1),
    );
    final y = Offset(x * 8.6, -14.6);
    c.drawCircle(
      y,
      4,
      Paint()
        ..shader = ui.Gradient.radial(y, 4, const [
          Color(0x88F08878),
          Color(0x00F08878),
        ]),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(-0.6, -18.6)
      ..quadraticBezierTo(-2.2, -14.6, 0.6, -14.4),
    _stroke(Paint()..color = const Color(0xFFB87E5C), 0.8),
  );
  c.drawPath(
    Path()
      ..moveTo(-3.8, -10.8)
      ..quadraticBezierTo(0, -7.6, 3.8, -10.8),
    _stroke(Paint()..color = const Color(0xFFB4523E), 1.3),
  );
  // Saç: ortadan ayrılmış.
  parca(
    Path()
      ..moveTo(0, -37)
      ..cubicTo(-20, -40, -19, -18, -15, -12)
      ..cubicTo(-14.6, -22, -10, -29, 0, -32)
      ..cubicTo(10, -29, 14.6, -22, 15, -12)
      ..cubicTo(19, -18, 20, -40, 0, -37)
      ..close(),
    boya(const Offset(0, -38), const Offset(0, -12), const [
      Color(0xFFFFF8E8),
      Color(0xFFEAD4AE),
    ]),
    w: 0.7,
  );
  for (final x in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(x * 1, -34)
        ..quadraticBezierTo(x * 12, -32, x * 15, -18),
      _stroke(Paint()..color = const Color(0xFFC8A878), 0.6),
    );
  }
  // Alın bağı ve sikkeler.
  c.drawPath(
    Path()
      ..moveTo(-14.4, -27.6)
      ..quadraticBezierTo(0, -33.4, 14.4, -27.6),
    _stroke(Paint()..color = const Color(0xFFDCA63E), 2),
  );
  for (var i = -3; i <= 3; i++) {
    c.drawCircle(
      Offset(i * 3.8, -28.4 + i * i * 0.26),
      1.5,
      Paint()..color = const Color(0xFFF2CC6A),
    );
  }
  // Tül: tepesinden omuzlarına, saydam.
  final tul = Path()
    ..moveTo(0, -42)
    ..cubicTo(-22, -43, -25, -20, -28, 2)
    ..cubicTo(-31, 14, -34, 20, -38 + nefes, 30)
    ..cubicTo(-28, 24, -20, 10, -17, -8)
    ..cubicTo(-16, -26, -10, -35, 0, -35)
    ..cubicTo(10, -35, 16, -26, 17, -8)
    ..cubicTo(20, 10, 28, 24, 38 - nefes, 30)
    ..cubicTo(34, 20, 31, 14, 28, 2)
    ..cubicTo(25, -20, 22, -43, 0, -42)
    ..close();
  c.drawPath(
    tul,
    boya(const Offset(0, -42), const Offset(0, 30), const [
      Color(0xE6FFFFFF),
      Color(0xB4DCEFE8),
    ]),
  );
  c.drawPath(
    tul,
    _stroke(
      Paint()..color = const Color(0xFFDCA63E).withValues(alpha: 0.85),
      0.8,
    ),
  );
  c.restore();

  // İki örgü: göğsünden beline, uçları al bağlı.
  for (final yan in const [-1.0, 1.0]) {
    for (var i = 0; i < 9; i++) {
      final t = i / 8;
      final o = Offset(
        yan * (14 + 5 * math.sin(t * 2.4)) +
            2.2 * t * math.sin(time * 1.2 + yan),
        -154 + 66 * t,
      );
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(i.isEven ? 0.5 : -0.5);
      parca(
        Path()..addOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 8.6 - 2.4 * t,
            height: 10.6 - 2 * t,
          ),
        ),
        boya(const Offset(-4, -4), const Offset(4, 4), const [
          Color(0xFFFFF8E8),
          Color(0xFFDCC096),
        ]),
        w: 0.6,
      );
      c.restore();
    }
    final u = Offset(
      yan * (14 + 5 * math.sin(2.4)) + 2.2 * math.sin(time * 1.2 + yan),
      -83,
    );
    c.drawCircle(u, 3, Paint()..color = const Color(0xFFB8432E));
    parca(
      Path()
        ..moveTo(u.dx - 2.4, u.dy + 2)
        ..quadraticBezierTo(u.dx - 4, u.dy + 9, u.dx + yan, u.dy + 15)
        ..quadraticBezierTo(u.dx + 4, u.dy + 9, u.dx + 2.4, u.dy + 2)
        ..close(),
      Paint()..color = const Color(0xFFF0DCB8),
      w: 0.6,
    );
  }
  c.restore();
}

/// "Ben Ak Ana'yım, suların anası. Korkma, kızım."
void _nSuAnasi(Canvas c, double time, double u) {
  const su = 330.0;
  final cik = _gEase(_span(u, 5.08, 5.46));
  final kucak = _gEase(_span(u, 5.62, 5.76));
  _nAmbar(c, koyu: 0.40 - 0.22 * cik);
  const ax = 520.0;
  final m = Offset(ax, su - 128 * cik);
  c.drawCircle(
    m,
    330,
    Paint()
      ..shader = ui.Gradient.radial(
        m,
        330,
        [
          const Color(0xFFF4FFF4).withValues(alpha: 0.80 * cik),
          const Color(0xFFBFE8DC).withValues(alpha: 0.30 * cik),
          const Color(0x00BFE8DC),
        ],
        const [0, 0.4, 1],
      ),
  );
  _kDalga(c, su - 6, time * 0.7, 2.4, const Color(0xFF3A5450), 1);
  if (cik > 0) {
    c.save();
    c.clipRect(const Rect.fromLTRB(-60, -60, 840, su + 26));
    // Deri tasvir: arkadan vuran ışık ak boyayı bala çevirir.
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
      Offset(ax, su + 8 + 262 * (1 - cik) + 2.5 * math.sin(time * 1.1)),
      1.24,
      time,
      0.25 + 0.75 * kucak,
      math.min(1, cik * 3),
    );
    c.restore();
    c.restore();
    // Üstünden süzülen damlalar.
    for (var i = 0; i < 22; i++) {
      final k = (time * 0.7 + i * 0.217) % 1;
      c.drawCircle(
        Offset(ax - 62 + (i * 43 % 130), su - 170 * cik + 176 * cik * k * k),
        2.1 - k,
        _hole(0.85 * cik * (1 - k * 0.6)),
      );
    }
  }
  _kDalga(c, su + 4, time * 0.8, 2.8, const Color(0xFF1C3432), 2);
  // Eteğinin suya karıştığı yerde köpük.
  for (var i = 0; i < 9; i++) {
    final h = 0.5 + 0.5 * math.sin(time * 1.5 + i * 1.3);
    final x = ax - 88 + i * 20.0;
    c.drawPath(
      Path()
        ..moveTo(x, su + 8 - h)
        ..quadraticBezierTo(x + 9, su + 1 - 3 * h, x + 18, su + 8 - h),
      _stroke(_hole((0.35 + 0.4 * h) * cik), 1.8),
    );
  }
  // Çevresinde açılan halkalar.
  for (var i = 0; i < 4; i++) {
    final k = (time * 0.32 + i / 4) % 1;
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(ax, su + 11),
        width: 90 + 330 * k,
        height: 10 + 26 * k,
      ),
      _stroke(_hole(0.55 * (1 - k) * _span(u, 5.04, 5.14)), 1.5),
    );
  }
  // Işıktan balıklar suda dolanır.
  for (var i = 0; i < 5; i++) {
    final q = time * 0.5 + i * 1.3;
    final o = Offset(
      ax + math.cos(q) * (150 + i * 12),
      su + 34 + math.sin(q) * 13,
    );
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(math.sin(q) > 0 ? -1 : 1, 1);
    c.drawPath(
      Path()
        ..moveTo(12, 0)
        ..quadraticBezierTo(2, -6, -8, 0)
        ..lineTo(-14, -4 + 2 * math.sin(time * 9 + i))
        ..lineTo(-14, 4 + 2 * math.sin(time * 9 + i))
        ..lineTo(-8, 0)
        ..quadraticBezierTo(2, 6, 12, 0)
        ..close(),
      _hole(0.6 * cik),
    );
    c.restore();
  }
  // Tahta zemin suya doğru iner.
  final z = Path()
    ..moveTo(-60, su + 2)
    ..lineTo(236, su + 4)
    ..quadraticBezierTo(290, su + 8, 372, 430)
    ..lineTo(-60, 430)
    ..close();
  c.drawPath(
    z,
    _aDeri(
      su,
      410,
      1,
      ust: const Color(0xFF6A3C1E),
      alt: const Color(0xFF1C0D06),
    ),
  );
  c.save();
  c.clipPath(z);
  for (var i = 0; i < 7; i++) {
    final x = -30.0 + i * 52;
    c.drawLine(Offset(x, su), Offset(x + 24, 420), _aOyma(0.24, 1));
  }
  c.restore();
  c.drawPath(
    Path()
      ..moveTo(-60, su + 2)
      ..lineTo(236, su + 4)
      ..quadraticBezierTo(290, su + 8, 372, 430),
    _aOyma(0.6, 1.4),
  );
  final geri =
      _gEase(_span(u, 5.10, 5.18)) * (1 - _gEase(_span(u, 5.66, 5.84)));
  _agSaye(
    c,
    Offset(206 - 44 * geri, su + 5),
    1.85,
    time,
    1,
    raise: 0.45 * _gEase(_span(u, 5.84, 5.92)),
  );
}
