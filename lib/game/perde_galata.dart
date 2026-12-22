part of 'perde.dart';

// Galata perdesi: açılıştaki gibi katmanlı (uzakta sisli şehir, ortada
// eklemli deri tasvirler, önde bulanık gölgeler). Hezarfen'in duvardaki
// gölgesi anlatır; arada kendi hikâyesi oynar.

const _gGok = Color(0xFFFFD9A0);

const _gKadin = _DeriLook(
  kaftan: Color(0xFF7A3A5A),
  astar: Color(0xFFD9A441),
  salvar: Color(0xFF274A6A),
  baslik: _DBaslik.tul,
  baslikRenk: Color(0xFFE8C890),
  sakal: _DSakal.yok,
  uzun: true,
  genis: 0.92,
);
const _gEsnaf = _DeriLook(
  kaftan: Color(0xFF8A5A24),
  astar: Color(0xFF2F6F73),
  salvar: Color(0xFF3A3A5A),
  baslik: _DBaslik.kulah,
  baslikRenk: Color(0xFFB04A28),
);
const _gCoban = _DeriLook(
  kaftan: Color(0xFF4A6A3A),
  astar: Color(0xFFC8862E),
  salvar: Color(0xFF6A3A24),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFF9A6428),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFB8A890),
);

double _gEase(double x) => PerdePainter._ease(x);

/// Kameranın ağır ağır yaklaşması: [odak] çevresinde.
void _gKamera(Canvas c, double k, Offset odak, void Function() ciz) {
  c.save();
  c.translate(odak.dx, odak.dy);
  c.scale(k);
  c.translate(-odak.dx, -odak.dy);
  // Sâye'nin adımı kameraya değil zemine göre.
  final zemin = PerdeSaye.stage;
  PerdeSaye.stage = c.getTransform();
  ciz();
  PerdeSaye.stage = zemin;
  c.restore();
}

/// Uzaktaki katmanların önüne inen ılık sis.
void _gSis(Canvas c, double y0, double y1, double a) => c.drawRect(
  Rect.fromLTRB(-200, y0, 980, y1),
  Paint()
    ..shader = ui.Gradient.linear(Offset(0, y0), Offset(0, y1), [
      _gGok.withValues(alpha: 0),
      _gGok.withValues(alpha: 0.55 * a),
    ]),
);

/// Yumuşak duman sütunu: doğar, büyür, dağılır.
void _gDuman(Canvas c, Offset dip, double time, double a, {double s = 1}) {
  final p = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11);
  for (var j = 0; j < 5; j++) {
    final y = (time * 13 + j * 32 + dip.dx * 0.7) % 160;
    final k = y / 160;
    p.color = const Color(0xFF1E0A04)
        .withValues(alpha: 0.34 * a * math.min(1, k * 5) * (1 - k));
    c.drawCircle(
      dip + Offset(math.sin(time * 0.6 + j * 1.9) * 9 + y * 0.32, -y) * s,
      (10 + y * 0.2) * s,
      p,
    );
  }
}

/// Martı: iki kanat vuruşu, sonra süzülüş.
void _gMarti(Canvas c, Offset at, double s, double time, double a) {
  final w = (time * 0.42) % 1;
  final f = w < 0.45 ? math.sin(w / 0.45 * 4 * math.pi) : 0.15;
  c.drawPath(
    Path()
      ..moveTo(at.dx - 13 * s, at.dy - 5 * f * s)
      ..quadraticBezierTo(at.dx - 6 * s, at.dy - 5 * s, at.dx, at.dy)
      ..quadraticBezierTo(
        at.dx + 6 * s,
        at.dy - 5 * s,
        at.dx + 13 * s,
        at.dy - 5 * f * s,
      )
      ..quadraticBezierTo(at.dx + 5 * s, at.dy - 1.5 * s, at.dx, at.dy + 3 * s)
      ..quadraticBezierTo(
        at.dx - 5 * s,
        at.dy - 1.5 * s,
        at.dx - 13 * s,
        at.dy - 5 * f * s,
      )
      ..close(),
    _ink(a),
  );
}

/// Yamaca dizilmiş evler ve camiler: uzak İstanbul.
void _gSehir(Canvas c, double y, double a, {double dx = 0, int tohum = 0}) {
  // Tek kat: üst üste binen evler, kubbeler birbirinin içinden görünmez.
  c.saveLayer(
    Rect.fromLTRB(-300, y - 140, 1080, 430),
    Paint()..color = Color.fromRGBO(0, 0, 0, a),
  );
  c.translate(dx, y);
  c.drawPicture(_sakli('sehir $tohum', (c) => _gSehirCiz(c, 0, 0, tohum)));
  c.restore();
}

void _gSehirCiz(Canvas c, double y, double dx, int tohum) {
  final ink = _ink(1);
  final p = Path()..moveTo(-240, 460);
  for (var i = 0; i < 34; i++) {
    final h = ((i * 73 + tohum * 31) % 17) / 17;
    final x = -240 + i * 36.0 + dx;
    final top = y - 14 - 26 * h - 16 * math.sin(i * 0.42 + tohum);
    p
      ..lineTo(x, top + 8)
      ..lineTo(x + 4, top + 8)
      ..lineTo(x + 17, top - 3)
      ..lineTo(x + 31, top + 8)
      ..lineTo(x + 36, top + 8);
  }
  p
    ..lineTo(1040, 460)
    ..close();
  c.drawPath(p, ink);
  // Kubbeler ve minareler.
  for (final (x0, r) in [(90.0, 34.0), (330.0, 24.0), (640.0, 40.0)]) {
    final x = x0 + dx + tohum * 47.0;
    final by = y - 34;
    c.drawPath(
      Path()
        ..moveTo(x - r, by)
        ..cubicTo(x - r, by - r * 1.25, x + r, by - r * 1.25, x + r, by)
        ..close(),
      ink,
    );
    c.drawRect(Rect.fromLTRB(x - r - 6, by - 2, x + r + 6, by + 40), ink);
    c.drawRect(Rect.fromLTWH(x - 0.8, by - r - 9, 1.6, 10), ink);
    for (final m in [x - r - 12, x + r + 12]) {
      final t = by - r * 1.9;
      c.drawPath(
        Path()
          ..moveTo(m - 2.6, by + 40)
          ..lineTo(m - 2.2, t)
          ..lineTo(m, t - 15)
          ..lineTo(m + 2.2, t)
          ..lineTo(m + 2.6, by + 40)
          ..close(),
        ink,
      );
      c.drawRect(Rect.fromLTWH(m - 4, t + 14, 8, 2.4), ink);
    }
  }
}

/// Su: yatay, kırık ışık çizgileri.
void _gSu(Canvas c, Rect r, double time, double a, {double kay = 0}) {
  c.drawRect(r, _ink(0.62 * a));
  for (var i = 0; i < 26; i++) {
    final u = ((i * 0.6180339) % 1);
    final y = r.top + 4 + u * u * (r.height - 6);
    final x =
        r.left + ((i * 97.0 + time * (5 + 12 * u) - kay) % (r.width + 60)) - 30;
    final w = 8 + 26 * u;
    final p = 0.5 + 0.5 * math.sin(time * 1.8 + i * 1.7);
    c.drawLine(
      Offset(math.max(r.left, x), y),
      Offset(math.min(r.right, math.max(r.left, x + w)), y),
      _hole((0.14 + 0.34 * p) * a)..strokeWidth = 1 + 0.8 * u,
    );
  }
}

/// Galata Kulesi: taş sıraları, konsollu seyir yeri, kurşun külah.
/// [fener]: Kandilcilerin fenerleri pencerelerde dolaşır.
void _gKule(
  Canvas c,
  Offset dip,
  double h,
  double time,
  double a, {
  bool fener = false,
}) {
  final w = h * 0.125;
  final ink = _ink(a);
  final ust = dip.dy - h * 0.66;
  final govde = Path()
    ..moveTo(dip.dx - w * 1.12, dip.dy)
    ..quadraticBezierTo(
      dip.dx - w * 0.94,
      dip.dy - h * 0.2,
      dip.dx - w * 0.92,
      ust,
    )
    ..lineTo(dip.dx + w * 0.92, ust)
    ..quadraticBezierTo(
      dip.dx + w * 0.94,
      dip.dy - h * 0.2,
      dip.dx + w * 1.12,
      dip.dy,
    )
    ..close();
  c.drawPath(govde, ink);
  // Taş sıraları: ince oyma.
  c.save();
  c.clipPath(govde);
  final tas = _stroke(_hole(0.13 * a), 0.8);
  for (var r = 0; r < 20; r++) {
    final y = dip.dy - r * h * 0.034;
    c.drawLine(Offset(dip.dx - w * 1.2, y), Offset(dip.dx + w * 1.2, y), tas);
    for (var k = 0; k < 6; k++) {
      final x = dip.dx - w * 1.1 + (k + (r.isEven ? 0.0 : 0.5)) * w * 0.44;
      c.drawLine(Offset(x, y), Offset(x, y - h * 0.034), tas);
    }
  }
  // Işığın vurduğu yan.
  c.drawRect(
    Rect.fromLTRB(dip.dx - w * 1.2, ust, dip.dx + w * 1.2, dip.dy),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(dip.dx - w, 0),
        Offset(dip.dx + w, 0),
        [
          const Color(0xFFFFB860).withValues(alpha: 0.20 * a),
          const Color(0x00FFB860),
          const Color(0xFF000000).withValues(alpha: 0.25 * a),
        ],
        const [0, 0.35, 1],
      ),
  );
  c.restore();
  // Silmeler.
  for (final k in const [0.24, 0.46]) {
    c.drawRect(
      Rect.fromLTRB(
        dip.dx - w * 1.02,
        dip.dy - h * k - 3,
        dip.dx + w * 1.02,
        dip.dy - h * k + 2,
      ),
      ink,
    );
    c.drawLine(
      Offset(dip.dx - w * 0.98, dip.dy - h * k - 2),
      Offset(dip.dx + w * 0.98, dip.dy - h * k - 2),
      _stroke(_hole(0.35 * a), 0.9),
    );
  }
  // Seyir yeri: konsollar, kemerler, korkuluk.
  final g0 = ust - h * 0.095, gw = w * 1.18;
  for (var i = 0; i < 9; i++) {
    final x = dip.dx - gw + i * gw * 2 / 8.4;
    c.drawPath(
      Path()
        ..moveTo(x, ust)
        ..lineTo(x + 5, ust)
        ..lineTo(x + 3.4, ust + 10)
        ..lineTo(x + 1.4, ust + 10)
        ..close(),
      ink,
    );
  }
  c.drawRect(Rect.fromLTRB(dip.dx - gw, g0, dip.dx + gw, ust), ink);
  for (var i = 0; i < 7; i++) {
    final x = dip.dx - gw + 6 + i * (gw * 2 - 12) / 6.6;
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x, g0 + h * 0.014, 5.4, h * 0.046),
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
      ),
      _hole(0.72 * a),
    );
  }
  c.drawLine(
    Offset(dip.dx - gw, ust - h * 0.022),
    Offset(dip.dx + gw, ust - h * 0.022),
    _stroke(_hole(0.45 * a), 1),
  );
  // Külah ve alem.
  final tepe = Offset(dip.dx, dip.dy - h);
  final kulah = Path()
    ..moveTo(dip.dx - gw * 1.04, g0)
    ..quadraticBezierTo(dip.dx - w * 0.34, g0 - h * 0.13, tepe.dx, tepe.dy)
    ..quadraticBezierTo(
      dip.dx + w * 0.34,
      g0 - h * 0.13,
      dip.dx + gw * 1.04,
      g0,
    )
    ..close();
  c.drawPath(kulah, ink);
  for (final k in const [-0.62, -0.22, 0.22, 0.62]) {
    c.drawPath(
      Path()
        ..moveTo(dip.dx + gw * k, g0)
        ..quadraticBezierTo(
          dip.dx + w * 0.3 * k,
          g0 - h * 0.13,
          tepe.dx,
          tepe.dy + 6,
        ),
      _stroke(_hole(0.28 * a), 0.9),
    );
  }
  c.drawLine(tepe, tepe.translate(0, -11), _stroke(_ink(a), 1.8));
  c.drawCircle(tepe.translate(0, -5), 2.2, ink);
  // Pencereler: Kandilcilerin nane ışığı kattan kata dolaşır.
  for (var kat = 0; kat < 4; kat++) {
    final y = dip.dy - h * (0.13 + kat * 0.145);
    final at = fener ? ((time * 0.16 + kat * 0.41) % 1) * 5 - 1 : -9.0;
    for (var k = 0; k < 3; k++) {
      final g = math.max(0.0, 1 - (at - k).abs() * 1.3);
      final m = Offset(dip.dx + (k - 1) * w * 0.56, y);
      if (g > 0.02) {
        c.drawCircle(
          m,
          30,
          Paint()
            ..shader = ui.Gradient.radial(m, 30, [
              Cartoon.danger.withValues(alpha: 0.6 * _gEase(g) * a),
              Cartoon.danger.withValues(alpha: 0),
            ]),
        );
      }
      c.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromCenter(center: m, width: 6.4, height: 14),
          topLeft: const Radius.circular(3.2),
          topRight: const Radius.circular(3.2),
        ),
        Paint()
          ..color = Color.lerp(
            PerdePainter._hole.withValues(alpha: 0.16 * a),
            Cartoon.danger.withValues(alpha: 0.95 * a),
            _gEase(g),
          )!,
      );
    }
  }
}

void _galataPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  final a0 = _gA(u, 0);
  if (a0 > 0) _katman(c, a0, () => _gVaris(c, time, u));
  final a1 = _gA(u, 1);
  if (a1 > 0) _katman(c, a1, () => _gKarsilama(c, time, u));
  final a2 = _gA(u, 2);
  if (a2 > 0) _katman(c, a2, () => _gBayir(c, time, u));
  final a3 = _gA(u, 3);
  if (a3 > 0) _katman(c, a3, () => _gUcus(c, time, u));
  final a4 = _gA(u, 4);
  if (a4 > 0) _katman(c, a4, () => _gPadisah(c, time, u));
  final a5 = _gA(u, 5);
  if (a5 > 0) _katman(c, a5, () => _gVeda(c, time, u));
}

/// Satırın sahnesi: çabuk belirir, satır bitene dek kalır (olan biten sisin
/// içinde geçmesin).
double _gA(double u, double k) =>
    _span(u, k, k + 0.09) * (1 - _span(u, k + 0.94, k + 1.0));

/// Sahne bütün olarak belirir ve söner (katmanlar birbirinin içinden
/// görünmez).
void _katman(Canvas c, double a, void Function() ciz) {
  if (a >= 0.995) {
    ciz();
    return;
  }
  c.saveLayer(
    const Rect.fromLTWH(0, 0, 780, 400),
    Paint()..color = Color.fromRGBO(0, 0, 0, a),
  );
  ciz();
  c.restore();
}

// ------------------------------------------------------------------ 0

/// Sâye merdivenden çıkar; tüten İstanbul'un içinden Galata yükselir.
void _gVaris(Canvas c, double time, double u) {
  final k = _span(u, 0, 1);
  _gKamera(c, 1 + 0.07 * _gEase(k), const Offset(520, 250), () {
    _gSehir(c, 318, 0.16, dx: 14 * k, tohum: 1);
    _gSis(c, 200, 340, 1);
    for (final (x, y, s) in [
      (70.0, 300.0, 1.2),
      (250.0, 288.0, 0.9),
      (690.0, 292.0, 1.3),
    ]) {
      _gDuman(c, Offset(x + 14 * k, y), time, 0.75, s: s);
    }
    _gSehir(c, 350, 0.36, dx: 4 * k, tohum: 3);
    _gSis(c, 260, 380, 0.7);
    for (var i = 0; i < 3; i++) {
      final m = (time * 0.018 + i * 0.31) % 1;
      _gMarti(
        c,
        Offset(-30 + m * 840, 96 + i * 34 + math.sin(time * 0.7 + i) * 8),
        0.8 - i * 0.12,
        time + i * 1.3,
        0.6 * math.min(1, math.min(m, 1 - m) * 12),
      );
    }
    _gKule(c, const Offset(560, 356), 312, time, 1, fener: true);
    // Kulenin dibindeki mahalle.
    for (final (x, w, h) in [
      (430.0, 58.0, 44.0),
      (478.0, 50.0, 62.0),
      (606.0, 54.0, 58.0),
      (652.0, 62.0, 42.0),
      (712.0, 50.0, 54.0),
    ]) {
      _gEv(c, x, 358, w, h, time);
    }
    _gDuman(c, const Offset(640, 300), time, 0.9, s: 0.8);
    c.drawRect(const Rect.fromLTRB(-60, 350, 840, 440), _ink(1));
    // Sarnıçtan çıkan merdivenin ağzı: taş bilezik, içinden sızan karanlık.
    c.drawPath(
      Path()
        ..moveTo(204, 352)
        ..lineTo(212, 338)
        ..lineTo(306, 338)
        ..lineTo(314, 352)
        ..close(),
      _ink(1),
    );
    _punchRow(c, const Offset(216, 345), const Offset(302, 345), 7, 1.3, 0.7);
    final cik = _gEase(_span(u, 0.06, 0.5));
    c.save();
    c.clipRect(const Rect.fromLTWH(0, 0, 780, 340));
    _tasvirSaye(c, Offset(258, 340 + 112 * (1 - cik)), 1.35, time, 1);
    c.restore();
  });
  // Önde, odak dışında: yanık saçak ve direk.
  final on = Paint()
    ..color = const Color(0xFF120703).withValues(alpha: 0.92)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
  final kay = -26.0 * k;
  c.drawPath(
    Path()
      ..moveTo(-40 + kay, -20)
      ..lineTo(150 + kay, -20)
      ..lineTo(118 + kay, 30)
      ..lineTo(56 + kay, 34)
      ..lineTo(48 + kay, 420)
      ..lineTo(-40 + kay, 420)
      ..close(),
    on,
  );
  c.drawPath(
    Path()
      ..moveTo(700 - kay, 420)
      ..lineTo(716 - kay, 366)
      ..lineTo(752 - kay, 352)
      ..lineTo(840 - kay, 360)
      ..lineTo(840 - kay, 420)
      ..close(),
    on,
  );
}

/// Cumbalı ahşap ev; penceresinde ışık.
void _gEv(Canvas c, double x, double dip, double w, double h, double time) {
  final ink = _ink(1);
  final t = dip - h;
  c.drawRect(Rect.fromLTRB(x + 4, t + h * 0.45, x + w - 4, dip), ink);
  c.drawRect(Rect.fromLTRB(x, t, x + w, t + h * 0.55), ink);
  c.drawPath(
    Path()
      ..moveTo(x - 6, t + 1)
      ..lineTo(x + w / 2, t - h * 0.34)
      ..lineTo(x + w + 6, t + 1)
      ..close(),
    ink,
  );
  c.drawLine(
    Offset(x - 4, t + 1),
    Offset(x + w + 4, t + 1),
    _stroke(_hole(0.3), 0.9),
  );
  final isik = 0.55 + 0.2 * math.sin(time * 1.9 + x);
  for (var i = 0; i < 3; i++) {
    if ((x.toInt() + i) % 3 == 1) continue;
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x + 7 + i * (w - 18) / 2.4, t + h * 0.14, 6, 10),
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
      ),
      _hole(isik),
    );
  }
}

// ---------------------------------------------------------------- 1, 5

/// Kulenin içi: düzensiz taşlar, mazgaldan inen ışık, döner merdiven.
void _gIc(Canvas c, double time, {double sandik = 0}) {
  final derz = _stroke(_ink(0.16), 1.3);
  for (var r = 0; r < 9; r++) {
    final y = 24.0 + r * 37;
    final s = 5 * math.sin(r * 2.1);
    c.drawPath(
      Path()
        ..moveTo(-20, y + s)
        ..quadraticBezierTo(390, y - 5 + s, 800, y + s * 0.4),
      derz,
    );
    for (var i = 0; i < 12; i++) {
      final x = -10 + i * 74.0 + ((r * 53 + i * 29) % 34);
      c.drawLine(Offset(x, y), Offset(x + 3, y + 36), derz);
      if ((r * 7 + i * 3) % 5 == 0) {
        c.drawRect(Rect.fromLTWH(x + 2, y + 1, 66, 34), _ink(0.05));
      }
    }
  }
  // Mazgal ve içeri düşen ışık demeti.
  final demet = Path()
    ..moveTo(92, 104)
    ..lineTo(116, 104)
    ..lineTo(330, 356)
    ..lineTo(196, 356)
    ..close();
  c.drawPath(
    demet,
    Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9)
      ..shader = ui.Gradient.linear(
        const Offset(104, 110),
        const Offset(260, 356),
        [
          const Color(0xFFFFEFC8).withValues(alpha: 0.42),
          const Color(0xFFFFEFC8).withValues(alpha: 0.04),
        ],
      ),
  );
  c.drawRRect(
    RRect.fromRectAndCorners(
      const Rect.fromLTWH(86, 92, 36, 86),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
    ),
    _ink(0.75),
  );
  c.drawRRect(
    RRect.fromRectAndCorners(
      const Rect.fromLTWH(94, 102, 20, 70),
      topLeft: const Radius.circular(10),
      topRight: const Radius.circular(10),
    ),
    _hole(0.95),
  );
  // Tavan kemeri.
  c.drawPath(
    Path()
      ..moveTo(-20, -20)
      ..lineTo(800, -20)
      ..lineTo(800, 66)
      ..quadraticBezierTo(390, -14, -20, 66)
      ..close(),
    _ink(1),
  );
  c.drawPath(
    Path()
      ..moveTo(-20, 58)
      ..quadraticBezierTo(390, -22, 800, 58),
    _stroke(_hole(0.22), 1.2),
  );
  // Döne döne çıkan merdiven: basamak yüzleri ışık alır.
  final ink = _ink(1);
  for (var i = 0; i < 11; i++) {
    final x = 626.0 + i * 15, y = 350.0 - (i + 1) * 25.5;
    c.drawRect(Rect.fromLTRB(x, y, 800, y + 27), ink);
    c.drawLine(
      Offset(x, y + 1),
      Offset(x + 15, y + 1),
      _stroke(_hole(0.4), 1.4),
    );
  }
  c.drawRect(const Rect.fromLTRB(-20, 350, 800, 440), ink);
  if (sandik > 0) {
    // Merdivenin ucunda, sandığın aralığından kanadın ışığı.
    final p = Offset(744, 62);
    final n = 0.85 + 0.15 * math.sin(time * 1.7);
    c.drawCircle(
      p,
      74,
      Paint()
        ..shader = ui.Gradient.radial(p, 74, [
          const Color(0xFFFFE6B0).withValues(alpha: 0.75 * sandik * n),
          const Color(0x00FFE6B0),
        ]),
    );
  }
}

/// Hezarfen'in duvara vuran gölgesi: eklemli tasvirin yumuşak, saydam
/// izdüşümü; Sâye'nin ışığı oynadıkça o da kıpırdar.
void _gGolge(
  Canvas c,
  Offset feet,
  double h,
  _DeriPose p,
  double time,
  double a, {
  double egil = 0,
}) {
  if (a <= 0.01) return;
  final oyn = 0.012 * math.sin(time * 2.3) + 0.008 * math.sin(time * 5.1);
  c.saveLayer(
    const Rect.fromLTWH(0, 0, 780, 400),
    Paint()
      ..colorFilter = ColorFilter.mode(
        PerdePainter._ink.withValues(alpha: 0.62 * a),
        BlendMode.srcIn,
      )
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
  );
  c.translate(feet.dx, feet.dy);
  c.rotate(egil);
  c.scale(1 + oyn, 1 - oyn);
  _Deri.ciz(c, Offset.zero, h, _dHezarfen, p, flip: true);
  c.restore();
}

/// "Hoş geldin, kardeş gölge."
void _gKarsilama(Canvas c, double time, double u) {
  final k = _span(u, 1, 2);
  _gKamera(c, 1 + 0.05 * k, const Offset(430, 230), () {
    _gIc(c, time);
    // Önce kapalı, hareketsiz bir leke; başını kaldırır, kanatlarını açar,
    // eğilip selamlar, sonra eliyle anlatır.
    final belir = _span(u, 1.06, 1.24);
    final ac = _gEase(_span(u, 1.3, 1.56));
    final selam =
        _gEase(_span(u, 1.5, 1.6)) * (1 - _gEase(_span(u, 1.68, 1.78)));
    final soz = _span(u, 1.74, 1.84);
    final p = _DeriPose(
      egim: 0.10 * (1 - ac) + 0.42 * selam,
      bas: 0.45 * (1 - _gEase(_span(u, 1.2, 1.36))) - 0.1 * selam,
      omuzOn: 0.25 + 0.75 * selam + (0.95 + 0.22 * math.sin(time * 2.1)) * soz,
      dirsekOn: 0.35 + 1.3 * selam + 0.35 * soz,
      omuzArka: -0.2 - 0.2 * ac,
      kanat: 0.06 + 0.94 * ac,
      cirpis: 0.25 * math.sin(time * 1.3) * ac + 0.5 * math.sin(math.pi * ac),
      ayakOn: const Offset(6, 0),
    );
    _gGolge(c, const Offset(505, 352), 272, p, time, belir);
    final gel = _gEase(_span(u, 1.02, 1.3));
    _tasvirSaye(c, Offset(168 + 56 * gel, 358), 1.85, time, 1);
  });
}

/// "Uçanlar sürgün edilir, Sâye. Yine de uç."
void _gVeda(Canvas c, double time, double u) {
  final k = _span(u, 5, 6);
  final isaret =
      _gEase(_span(u, 5.12, 5.26)) * (1 - _gEase(_span(u, 5.42, 5.54)));
  final egil = _gEase(_span(u, 5.5, 5.72));
  _gKamera(c, 1 + 0.05 * k, const Offset(420, 220), () {
    _gIc(c, time, sandik: _span(u, 5.1, 5.4));
    final p = _DeriPose(
      // Merdivenin tepesini gösterir (arkasındaki kol), sonra eğilir.
      egim: 0.30 * egil,
      bas: -0.25 * isaret + 0.18 * egil,
      omuzArka: -0.2 - 2.0 * isaret,
      dirsekArka: 0.3 - 0.2 * isaret,
      omuzOn: 0.3 + 0.8 * egil,
      dirsekOn: 0.4 + 0.3 * egil,
      kanat: 0.85 - 0.45 * egil,
      cirpis: 0.2 * math.sin(time * 1.2),
      ayakOn: const Offset(7, 0),
    );
    _gGolge(c, const Offset(505, 352), 272, p, time, 1, egil: -0.13 * egil);
    _tasvirSaye(c, const Offset(228, 358), 1.85, time, 1);
  });
}

// ------------------------------------------------------------------ 2

double _gYamac(double x) => 196 + x * 0.19 + (x / 780) * (x / 780) * 20;

/// Bayırda: koşar, sıçrar, düşer, silkinip kalkar; sonunda rüzgâr tutar.
void _gBayir(Canvas c, double time, double u) {
  final esinti = _gEase(_span(u, 2.68, 2.8));
  final kam = _span(u, 2.7, 3.0);
  _gKamera(c, 1 + 0.06 * kam, const Offset(620, 180), () {
    _gSehir(c, 330, 0.13, dx: -20, tohum: 2);
    _gSis(c, 190, 360, 1);
    for (var i = 0; i < 4; i++) {
      final x = (time * (4 + 26 * esinti) + i * 260) % 1040 - 130;
      _P._cloud(c, x, 82 + (i % 2) * 38, 0.55 + (i % 3) * 0.12, 0.10);
    }
    // Uzak sırt ve serviler: rüzgârla eğilir.
    final sirt = Path()..moveTo(-60, 420);
    for (var x = -60.0; x <= 840; x += 20) {
      sirt.lineTo(x, _gYamac(x) - 34 + 9 * math.sin(x / 90));
    }
    sirt.lineTo(840, 420);
    c.drawPath(sirt, _ink(0.34));
    for (final (x, h) in [
      (58.0, 74.0),
      (92.0, 58.0),
      (690.0, 84.0),
      (728.0, 62.0),
    ]) {
      _gServi(c, Offset(x, _gYamac(x) - 28), h, time, 0.5, 0.05 + 0.2 * esinti);
    }
    final yamac = Path()..moveTo(-60, 440);
    for (var x = -60.0; x <= 840; x += 12) {
      yamac.lineTo(x, _gYamac(x) + 1.6 * math.sin(x / 23));
    }
    yamac.lineTo(840, 440);
    c.drawPath(yamac, _ink(1));
    _gOt(c, time, esinti);
    _gHezarfenBayir(c, time, u);
    // Rüzgâr: uzun, kıvrılan ışık telleri.
    if (esinti > 0) {
      for (var i = 0; i < 7; i++) {
        final m = (time * 0.5 + i * 0.143) % 1;
        final y = 92.0 + i * 24 + 10 * math.sin(i * 2.0);
        final x = -160 + m * 1050;
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..cubicTo(x + 46, y - 12, x + 84, y + 10, x + 136, y - 6),
          _stroke(_hole(0.5 * esinti * math.sin(math.pi * m)), 1.8),
        );
      }
    }
    // Dokuz deneme: dokuz çentik.
    final p = ((u - 2.085) / (2.72 - 2.085)).clamp(0.0, 1.0) * 8;
    for (var i = 0; i < 9; i++) {
      final dolu = i < 8 ? _gEase((p - i) * 3) : _gEase(_span(u, 2.74, 2.8));
      c.drawCircle(
        Offset(552 + i * 22.0, 376),
        2.6 + 2.4 * dolu,
        _hole(0.28 + 0.62 * dolu),
      );
    }
  });
}

void _gServi(Canvas c, Offset dip, double h, double time, double a, double e) {
  c.save();
  c.translate(dip.dx, dip.dy);
  c.rotate(e + 0.03 * math.sin(time * 1.7 + dip.dx));
  c.drawPath(
    Path()
      ..moveTo(-2, 4)
      ..cubicTo(-h * 0.19, -h * 0.2, -h * 0.13, -h * 0.72, 0, -h)
      ..cubicTo(h * 0.13, -h * 0.72, h * 0.19, -h * 0.2, 2, 4)
      ..close(),
    _ink(a),
  );
  c.restore();
}

void _gOt(Canvas c, double time, double esinti) {
  final p = _stroke(_ink(1), 1.7);
  for (var i = 0; i < 96; i++) {
    final x = -20 + i * 8.6 + (i * 37 % 7);
    final h = 5.0 + (i * 29 % 9);
    final s =
        (0.12 + 0.75 * esinti) * h +
        math.sin(time * (2.2 + 3 * esinti) - x * 0.03) * (1.4 + 3 * esinti);
    final y = _gYamac(x) + 2;
    c.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + s * 0.2, y - h * 0.7, x + s, y - h),
      p,
    );
  }
}

void _gHezarfenBayir(Canvas c, double time, double u) {
  const h = 132.0;
  final uc = _span(u, 2.72, 2.98);
  if (uc > 0) {
    // Dokuzuncu: birkaç koşar adım, rüzgâr kanadın altına girer.
    final kos = _span(u, 2.72, 2.79);
    final kalk = _gEase(_span(u, 2.775, 2.86));
    final x = 520 + 54 * kos + 130 * _span(u, 2.78, 3.0);
    final y = _gYamac(x) - 118 * _gEase(_span(u, 2.78, 2.98));
    final p = const _DeriPose(kanat: 0.55)
        .lerp(
          _DeriPose.yuru(x * 100 / h, 1.5, guc01: 1 - kalk, kanat: 1),
          _gEase(kos * 2.5),
        )
        .lerp(_gUcusPoz(time), kalk);
    _Deri.ciz(c, Offset(x, y), h, _dHezarfen, p, rot: 0.85 * kalk);
    return;
  }
  final n = ((u - 2.085) / (2.72 - 2.085)).clamp(0.0, 1.0) * 4;
  final i = math.min(n.floor(), 3);
  final f = n >= 4 ? 1.0 : n - n.floor();
  // Her deneme biraz daha uzağa: koşu, sıçrayış, düşüş, yerde, kalkış.
  double s(double a, double b) => ((f - a) / (b - a)).clamp(0.0, 1.0);
  final kos = s(0.0, 0.30), hava = s(0.28, 0.50), yer = s(0.46, 0.58);
  final kalk = _gEase(s(0.70, 0.94));
  final x0 = 80.0 + i * 110;
  final x = x0 + 60 * kos * kos * (2 - kos) + 50 * hava + 8 * _gEase(yer);
  final yuk = math.sin(math.pi * hava) * (20 + i * 5);
  final y = _gYamac(x) - yuk;
  final dus = _gEase(yer) * (1 - kalk);
  // Koşarken kanatlar çırpar; düşünce katlanıp yayılır.
  final cirp = math.sin(time * 13) * (1 - _gEase(yer));
  final kosu = _DeriPose.yuru(
    x * 100 / h,
    1.35,
    guc01: math.min(1, kos * 6) * (1 - s(0.24, 0.32)),
    kanat: 0.55 + 0.45 * _gEase(kos * 2),
    cirpis: cirp,
  );
  final ucan = _DeriPose(
    egim: 0.25,
    bas: -0.3,
    omuzOn: 2.2,
    dirsekOn: 0.2,
    omuzArka: 1.7,
    kanat: 1,
    cirpis: cirp,
    ayakOn: const Offset(9, -9),
    ayakArka: const Offset(-12, -6),
    tabanArka: 0.5,
  );
  final yatan = _DeriPose(
    egim: 0.05,
    bas: -0.35 + 0.3 * math.sin(math.pi * s(0.58, 0.72)),
    omuzOn: 2.6 + 0.15 * math.sin(time * 9) * (1 - s(0.5, 0.66)),
    dirsekOn: 0.3,
    omuzArka: 2.1,
    kanat: 0.72,
    cirpis: -0.5,
    ayakOn: const Offset(3, -3),
    ayakArka: const Offset(-6, -9),
    tabanArka: 0.6,
  );
  // Doğrulurken bir dizine dayanır, üstünü silkeler.
  final cok = math.sin(math.pi * kalk);
  final dik = _DeriPose(
    egim: 0.35 * cok,
    bas: 0.22 * math.sin(f * 60) * s(0.88, 0.92) * (1 - s(0.94, 1.0)),
    omuzOn: 0.3 + 0.7 * cok,
    dirsekOn: 0.4 + 0.8 * cok,
    ayakOn: Offset(5 + 7 * cok, 0),
    ayakArka: Offset(-5 - 6 * cok, 0),
    tabanArka: 0.4 * cok,
    kalca: 15 * cok,
    kanat: 0.72 - 0.17 * kalk,
    cirpis: -0.5 + 0.5 * kalk,
  );
  var p = kosu.lerp(ucan, _gEase(s(0.26, 0.36)));
  p = p.lerp(yatan, _gEase(s(0.44, 0.58)));
  p = p.lerp(dik, _gEase(s(0.68, 0.82)));
  _Deri.ciz(
    c,
    // Yüzüstü yatarken gövde yamaca oturur.
    Offset(x - 34 * dus, y - 6 * dus),
    h,
    _dHezarfen,
    p,
    rot: 1.72 * dus,
    mihver: Offset(0, -46 + 34 * dus),
  );
  // Düşünce toz ve uçuşan tüyler.
  final t = s(0.52, 1.0);
  if (t > 0 && t < 1) {
    final toz = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
      ..color = const Color(0xFF3A1A0A).withValues(alpha: 0.4 * (1 - t));
    for (var j = 0; j < 6; j++) {
      c.drawCircle(
        Offset(
          x + 24 + (j - 2.5) * (12 + 34 * t),
          _gYamac(x + 24) - 3 - 16 * t * (j % 3),
        ),
        5 + 12 * t,
        toz,
      );
    }
    for (var j = 0; j < 4; j++) {
      final q = Offset(
        x - 6 + j * 15 + 26 * t * (j - 1.4) + math.sin(t * 9 + j) * 9,
        y -
            44 -
            46 * math.sin(math.pi * math.min(1, t * 1.15)) -
            j * 7 +
            34 * t,
      );
      c.save();
      c.translate(q.dx, q.dy);
      c.rotate(math.sin(t * 9 + j * 2) * 0.9 + j);
      c.drawPath(
        Path()
          ..moveTo(-8, 0)
          ..quadraticBezierTo(0, -4.4, 9, 0)
          ..quadraticBezierTo(0, 3.6, -8, 0)
          ..close(),
        Paint()
          ..color = _Deri._b(const Color(0xFFB8782C))
              .withValues(alpha: math.min(1, (1 - t) * 3)),
      );
      c.restore();
    }
  }
}

/// Süzülüş: gövde yatık, bacaklar geride, kanat ağır ağır vurur.
_DeriPose _gUcusPoz(double time) {
  // Birkaç güçlü vuruş, sonra uzun süzülüş.
  final t = (time * 0.26) % 1;
  final v = t < 0.5 ? math.sin(t / 0.5 * 4 * math.pi) : 0.0;
  final sus = math.sin(time * 1.1) * 0.12;
  return _DeriPose(
    egim: 0.18,
    bas: -0.62,
    omuzOn: 2.05,
    dirsekOn: 0.25,
    omuzArka: 1.8,
    dirsekArka: 0.2,
    ayakOn: Offset(-3 + 1.5 * math.sin(time * 1.9), -3),
    ayakArka: Offset(-10 + 1.5 * math.sin(time * 1.9 + 1), -6),
    tabanOn: 0.9,
    tabanArka: 1.0,
    kanat: 1,
    kanatAci: 0.42,
    cirpis: 0.7 * v + sus,
    etek: -0.12 + 0.05 * math.sin(time * 3.1),
  );
}

// ------------------------------------------------------------------ 3

/// Kuleden Üsküdar'a: kamera onunla birlikte Boğaz'ı geçer.
void _gUcus(Canvas c, double time, double u) {
  final k = _span(u, 3.10, 3.93);
  final kay = 745 * k;
  void kat(double hiz, void Function() ciz) {
    c.save();
    c.translate(-kay * hiz, 0);
    ciz();
    c.restore();
  }

  kat(0.10, () => _gSehir(c, 316, 0.13, tohum: 1));
  _gSis(c, 190, 330, 1);
  kat(0.26, () => _gSehir(c, 332, 0.26, dx: 60, tohum: 4));
  _gSis(c, 230, 350, 0.8);
  _gSu(c, const Rect.fromLTRB(-10, 332, 790, 420), time, 1, kay: kay);
  kat(0.62, () {
    // Kız Kulesi ve kayıklar.
    _gKizKulesi(c, const Offset(620, 344));
    for (final (x, s) in [(420.0, 0.8), (760.0, 0.62)]) {
      _gKayik(
        c,
        Offset(
          x + 6 * math.sin(time * 0.5 + x),
          352 + 1.6 * math.sin(time * 1.6 + x),
        ),
        s,
        time,
      );
    }
  });
  kat(1, () {
    // Galata yakası.
    c.drawPath(
      Path()
        ..moveTo(-60, 440)
        ..lineTo(-60, 336)
        ..quadraticBezierTo(200, 326, 330, 352)
        ..quadraticBezierTo(372, 362, 392, 440)
        ..close(),
      _ink(1),
    );
    _gKule(c, const Offset(96, 344), 262, time, 1);
    // Halk: başlar kalkar, kollar onu izler.
    if (kay < 420) _gHalk(c, time, u, k);
    // Üsküdar yakası.
    c.drawPath(
      Path()
        ..moveTo(1010, 440)
        ..quadraticBezierTo(1040, 366, 1120, 350)
        ..quadraticBezierTo(1280, 332, 1480, 330)
        ..lineTo(1480, 440)
        ..close(),
      _ink(1),
    );
    for (final (x, w, h) in [(1290.0, 52.0, 48.0), (1352.0, 46.0, 38.0)]) {
      _gEv(c, x, 344, w, h, time);
    }
    _gServi(c, const Offset(1268, 342), 76, time, 1, 0.04);
  });
  // Hezarfen: seyir yerinden boşluğa bırakır, süzülür, karşıda koşarak
  // konar.
  final at = _span(u, 3.05, 3.14);
  final kon = _gEase(_span(u, 3.86, 3.95));
  final hx = 142 + 54 * _gEase(at) + 250 * k;
  final suz = math.sin(math.pi * k);
  final hy =
      170 -
      14 * math.sin(math.pi * at) +
      64 * _gEase(_span(u, 3.1, 3.3)) -
      30 * _gEase(_span(u, 3.28, 3.6)) +
      14 * math.sin(time * 0.9) * suz;
  final yer = 346.0;
  final feet = Offset(hx, hy + (yer - hy) * kon);
  final dur = _DeriPose(
    omuzOn: 1.2,
    omuzArka: 1.0,
    kanat: 0.9,
    cirpis: 0.4,
    kalca: 4 * (1 - _span(u, 3.95, 4)),
  );
  final hazir = const _DeriPose(
    egim: 0.12,
    omuzOn: 1.7,
    omuzArka: 1.4,
    kanat: 1,
    cirpis: 0.7,
    bas: -0.1,
  );
  final ucan = _gUcusPoz(time);
  final bas = _gEase(at);
  final p = hazir.lerp(ucan, bas).lerp(dur, kon);
  _Deri.ciz(
    c,
    feet,
    118,
    _dHezarfen,
    p,
    rot: (1.18 + 0.10 * math.sin(time * 0.9)) * bas * (1 - kon),
  );
  // Yanında uçan martılar; öndekiler odak dışında.
  for (var i = 0; i < 4; i++) {
    _gMarti(
      c,
      Offset(
        hx + 96 + i * 46 + 26 * math.sin(time * 0.35 + i * 1.7),
        hy - 34 + i * 25 + 12 * math.sin(time * 0.8 + i),
      ),
      0.9 - i * 0.12,
      time + i * 0.8,
      0.8 * suz,
    );
  }
}

void _gKizKulesi(Canvas c, Offset dip) {
  final ink = _ink(0.62);
  c.drawPath(
    Path()
      ..moveTo(dip.dx - 46, dip.dy + 6)
      ..quadraticBezierTo(dip.dx, dip.dy - 12, dip.dx + 48, dip.dy + 6)
      ..close(),
    ink,
  );
  c.drawRect(Rect.fromLTRB(dip.dx - 26, dip.dy - 26, dip.dx + 30, dip.dy), ink);
  c.drawRect(Rect.fromLTRB(dip.dx - 11, dip.dy - 62, dip.dx + 11, dip.dy), ink);
  c.drawPath(
    Path()
      ..moveTo(dip.dx - 14, dip.dy - 62)
      ..quadraticBezierTo(dip.dx - 4, dip.dy - 78, dip.dx, dip.dy - 96)
      ..quadraticBezierTo(dip.dx + 4, dip.dy - 78, dip.dx + 14, dip.dy - 62)
      ..close(),
    ink,
  );
  for (final x in const [-17.0, 0.0, 19.0]) {
    c.drawCircle(dip.translate(x, x == 0 ? -46 : -14), 2, _hole(0.7));
  }
}

void _gKayik(Canvas c, Offset at, double s, double time) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(0.03 * math.sin(time * 1.3 + at.dx));
  c.scale(s);
  c.drawPath(
    Path()
      ..moveTo(-44, -7)
      ..quadraticBezierTo(0, 12, 50, -13)
      ..quadraticBezierTo(30, 13, 0, 13)
      ..quadraticBezierTo(-32, 13, -44, -7)
      ..close(),
    _ink(0.85),
  );
  c.drawLine(
    const Offset(2, 4),
    const Offset(2, -66),
    _stroke(_ink(0.85), 2.4),
  );
  c.drawPath(
    Path()
      ..moveTo(4, -64)
      ..quadraticBezierTo(40 + 3 * math.sin(time * 1.1), -34, 36, -8)
      ..lineTo(4, -8)
      ..close(),
    Paint()..color = _Deri._b(const Color(0xFF8A3A24)),
  );
  c.restore();
}

/// Galata'da toplanan halk: onu gösterir, el sallar, geriler.
void _gHalk(Canvas c, double time, double u, double k) {
  const kisi = [
    (170.0, 66.0, _gEsnaf),
    (204.0, 60.0, _gKadin),
    (238.0, 68.0, _gCoban),
    (272.0, 61.0, _gKadin),
    (306.0, 66.0, _gEsnaf),
  ];
  for (final (i, (x, h, l)) in kisi.indexed) {
    final gy = 341 + (x - 170) * 0.055;
    // Hezarfen'in açısı: kol ve baş ona döner.
    final hx = 196 + 995 * k, hy = 190.0;
    final sola = hx < x;
    final aci = math.atan2((hx - x).abs(), -(hy - gy + h * 0.7));
    final kalk = _gEase(_span(u, 3.08 + i * 0.03, 3.2 + i * 0.03));
    final salla = math.sin(time * 6 + i * 1.9);
    _Deri.ciz(
      c,
      Offset(x, gy),
      h,
      l,
      _DeriPose(
        egim: -0.07 * kalk,
        bas: -0.42 * kalk,
        omuzOn:
            0.2 +
            (aci + 0.4 - 0.2) * kalk +
            (i.isOdd ? 0.25 * salla * kalk : 0),
        dirsekOn: 0.4 * (1 - 0.8 * kalk),
        omuzArka: -0.1 + (i == 2 ? (aci + 0.2) * kalk : 0),
        kalca: 1.4 * kalk * math.max(0, math.sin(time * 5 + i * 2.2)),
      ),
      flip: sola,
    );
  }
}

// ------------------------------------------------------------------ 4

/// Padişah bir kese altın verir; sonra korkar; sürgün gemisi.
void _gPadisah(Canvas c, double time, double u) {
  final gemi = _gEase(_span(u, 4.60, 4.72));
  if (gemi < 1) {
    _katman(c, 1 - gemi, () => _gHuzur(c, time, u));
  }
  if (gemi > 0) _katman(c, gemi, () => _gSurgun(c, time, u));
}

/// Köşk: sivri kemerler, asılı kandiller; ardında sisli Boğaz.
void _gHuzur(Canvas c, double time, double u) {
  final korku = _gEase(_span(u, 4.36, 4.44));
  final k = _span(u, 4, 4.6);
  _gKamera(c, 1 + 0.08 * k, const Offset(330, 210), () {
    _gSehir(c, 322, 0.14, dx: -30, tohum: 5);
    _gSis(c, 200, 350, 1);
    final ink = _ink(1);
    // Kemerli revak.
    final duvar = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(const Rect.fromLTRB(-60, -40, 840, 360));
    for (var i = 0; i < 4; i++) {
      final x = -8.0 + i * 212;
      duvar
        ..moveTo(x, 330)
        ..lineTo(x, 138)
        ..cubicTo(x + 4, 84, x + 58, 66, x + 84, 34)
        ..cubicTo(x + 110, 66, x + 164, 84, x + 168, 138)
        ..lineTo(x + 168, 330)
        ..close();
    }
    c.drawPath(duvar, _ink(0.86));
    for (var i = 0; i < 4; i++) {
      final x = -8.0 + i * 212;
      c.drawPath(
        Path()
          ..moveTo(x - 7, 330)
          ..lineTo(x - 7, 136)
          ..cubicTo(x - 3, 78, x + 54, 60, x + 84, 24)
          ..cubicTo(x + 114, 60, x + 171, 78, x + 175, 136)
          ..lineTo(x + 175, 330),
        _stroke(_hole(0.34), 1.4),
      );
      // Kemer üstü rumi oymalar.
      _rosette(c, Offset(x + 190, 60), 13, 0.6);
      _punchRow(c, Offset(x + 180, 150), Offset(x + 180, 316), 11, 1.2, 0.55);
      _punchRow(c, Offset(x + 200, 150), Offset(x + 200, 316), 11, 1.2, 0.55);
      // Korkuluk.
      for (var j = 0; j < 9; j++) {
        c.drawRect(Rect.fromLTWH(x + 6 + j * 18.6, 300, 4, 32), _ink(0.7));
      }
      c.drawRect(Rect.fromLTWH(x - 4, 296, 176, 5), _ink(0.8));
    }
    // Kandiller.
    for (final (x, y) in [(182.0, 92.0), (606.0, 92.0)]) {
      final s = 0.03 * math.sin(time * 1.1 + x) * (1 + 1.5 * korku);
      final at = Offset(x + s * 90, y);
      c.drawLine(Offset(x, -20), at, _stroke(ink, 1.4));
      c.drawCircle(
        at.translate(0, 8),
        58,
        Paint()
          ..shader = ui.Gradient.radial(at.translate(0, 8), 58, [
            const Color(0xFFFFDC98).withValues(alpha: 0.6 * (1 - 0.55 * korku)),
            const Color(0x00FFDC98),
          ]),
      );
      c.drawPath(
        Path()
          ..moveTo(at.dx - 9, at.dy)
          ..quadraticBezierTo(at.dx - 13, at.dy + 16, at.dx, at.dy + 20)
          ..quadraticBezierTo(at.dx + 13, at.dy + 16, at.dx + 9, at.dy)
          ..close(),
        Paint()
          ..color = const Color(0xFFFFE2A0)
              .withValues(alpha: 0.95 - 0.4 * korku),
      );
      c.drawRect(
        Rect.fromLTRB(at.dx - 10, at.dy - 4, at.dx + 10, at.dy + 1),
        ink,
      );
    }
    c.drawRect(const Rect.fromLTRB(-60, 350, 840, 440), ink);
    // Halı.
    for (var i = 0; i < 26; i++) {
      final x = 100 + i * 21.0;
      c.drawPath(
        Path()
          ..moveTo(x - 7, 368)
          ..lineTo(x, 362)
          ..lineTo(x + 7, 368)
          ..lineTo(x, 374)
          ..close(),
        _hole(0.34),
      );
    }

    // Padişah: keseyi uzatır; sonra irkilir, geri çekilir, kapıyı gösterir.
    final uzat =
        _gEase(_span(u, 4.05, 4.14)) * (1 - _gEase(_span(u, 4.24, 4.32)));
    final kov = _gEase(_span(u, 4.44, 4.50));
    final geri = _span(u, 4.36, 4.45);
    final px = 226 - 34 * _gEase(geri);
    final pp =
        _DeriPose.yuru(
          -34 * geri * 0.42,
          0.55,
          guc01: math.sin(math.pi * geri),
        ).lerp(
          _DeriPose(
            egim: 0.06 * uzat - 0.13 * korku + 0.10 * kov,
            bas:
                0.10 * uzat -
                0.10 * korku +
                0.05 * math.sin(time * 7) * korku * (1 - kov),
            omuzOn: 0.30 + 0.86 * uzat + 0.55 * korku + 0.75 * kov,
            dirsekOn:
                0.75 - 0.35 * uzat + 0.55 * korku * (1 - kov) - 0.45 * kov,
            omuzArka: -0.15 + 0.9 * korku * (1 - kov),
            dirsekArka: 0.4 + 0.8 * korku,
            ayakOn: const Offset(7, 0),
            etek: 0.05 * math.sin(time * 1.3) - 0.10 * korku * (1 - kov),
          ),
          1 - 0.3 * math.sin(math.pi * geri),
        );
    final pf = Offset(px, 358);
    _Deri.ciz(c, pf, 232, _dPadisah, pp);

    // Hezarfen: saygıyla eğilir, keseyi alır; kovulunca başı öne düşer,
    // döner, ağır ağır gider.
    final al = _gEase(_span(u, 4.12, 4.2));
    final egil =
        _gEase(_span(u, 4.02, 4.10)) * (1 - 0.7 * _gEase(_span(u, 4.28, 4.36)));
    final git = _span(u, 4.50, 4.66);
    final hx = 432 + 190 * git;
    final cokuk = _gEase(_span(u, 4.44, 4.52));
    final dur = _DeriPose(
      egim: 0.30 * egil * (1 - cokuk) + 0.10 * cokuk,
      bas: 0.10 * egil + 0.42 * cokuk,
      omuzOn: 0.3 + 0.95 * al * (1 - 0.6 * _span(u, 4.28, 4.36)) * (1 - cokuk),
      dirsekOn: 0.4 + 0.7 * _gEase(_span(u, 4.28, 4.36)) * (1 - cokuk),
      omuzArka: 0.5 * egil * (1 - cokuk),
      dirsekArka: 0.4 + 1.0 * egil * (1 - cokuk),
      kanat: 0,
    );
    final yur = _DeriPose.yuru(190 * git * 100 / 184, 0.8, kanat: 0);
    final p = dur.lerp(
      _DeriPose(
        egim: 0.12,
        bas: 0.42,
        omuzOn: yur.omuzOn * 0.4,
        dirsekOn: 0.3,
        omuzArka: yur.omuzArka * 0.4,
        ayakOn: yur.ayakOn,
        ayakArka: yur.ayakArka,
        tabanOn: yur.tabanOn,
        tabanArka: yur.tabanArka,
        kalca: yur.kalca,
        kanat: 0,
      ),
      _gEase(git * 5),
    );
    final hf = Offset(hx, 358);
    // Dönüş: ince bir tasvir gibi yan döner.
    final yon = math.cos(math.pi * _span(u, 4.48, 4.53));
    c.save();
    c.translate(hf.dx, 0);
    c.scale(math.max(0.12, yon.abs()), 1);
    c.translate(-hf.dx, 0);
    _Deri.ciz(c, hf, 184, _dHezarfen, p, flip: yon > 0);
    c.restore();
    // Kese: padişahın elinden Hezarfen'in eline geçer, ipinden sallanır.
    final e0 = _Deri.el(pf, 232, _dPadisah, pp);
    final e1 = _Deri.el(hf, 184, _dHezarfen, p, flip: yon > 0);
    final gec = _gEase(_span(u, 4.17, 4.23));
    final ka = _span(u, 4.04, 4.07) * (1 - _span(u, 4.44, 4.48));
    if (ka > 0) {
      final el =
          Offset.lerp(e0, e1, gec)! + Offset(0, -10 * math.sin(math.pi * gec));
      _gKese(c, el, 0.16 * math.sin(time * 4.2) * (1 - 0.5 * gec), ka);
    }
  });
  // Korku: perdenin kenarları kararır.
  if (korku > 0) {
    c.drawRect(
      const Rect.fromLTWH(0, 0, 780, 400),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(300, 220),
          470,
          [
            const Color(0x001A0B05),
            const Color(0xFF1A0B05).withValues(alpha: 0.62 * korku),
          ],
          const [0.35, 1],
        ),
    );
  }
}

/// Altın kesesi: büzgülü deri, ağzından parlayan altınlar.
void _gKese(Canvas c, Offset el, double sal, double a) {
  c.save();
  c.translate(el.dx, el.dy);
  c.rotate(sal);
  c.drawLine(Offset.zero, const Offset(0, 10), _stroke(_ink(a), 1.6));
  c.drawCircle(
    const Offset(0, 24),
    34,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(0, 24), 34, [
        const Color(0xFFFFD880).withValues(alpha: 0.45 * a),
        const Color(0x00FFD880),
      ]),
  );
  final kese = Path()
    ..moveTo(-4, 9)
    ..quadraticBezierTo(-15, 20, -12, 30)
    ..quadraticBezierTo(0, 39, 12, 30)
    ..quadraticBezierTo(15, 20, 4, 9)
    ..close();
  c.drawPath(
    kese,
    Paint()..color = _Deri._b(const Color(0xFF9A5A20)).withValues(alpha: a),
  );
  c.drawPath(kese, _stroke(_ink(a), 1.4));
  c.drawLine(
    const Offset(-6, 11),
    const Offset(6, 11),
    _stroke(_hole(0.8 * a), 1.6),
  );
  for (final (x, y) in [(-5.0, 24.0), (3.0, 21.0), (0.0, 29.0), (7.0, 27.0)]) {
    c.drawCircle(
      Offset(x, y),
      1.9,
      Paint()..color = const Color(0xFFFFDC78).withValues(alpha: 0.9 * a),
    );
  }
  c.restore();
}

/// Sürgün: gemi sisin içine gider; Hezarfen kıçta, dönüp kuleye bakar.
void _gSurgun(Canvas c, double time, double u) {
  final k = _span(u, 4.60, 5.02);
  final t = time;
  _gSehir(c, 318, 0.14, dx: 24 * k, tohum: 1);
  _gSis(c, 190, 330, 1);
  _gKule(c, Offset(112 - 16 * k, 336), 176 - 10 * k, t, 0.5);
  _gSis(c, 230, 350, 0.7);
  _gSu(c, const Rect.fromLTRB(-10, 326, 790, 420), t, 1, kay: -60 * k);
  final x = 420 + 90 * k;
  final sal = 0.028 * math.sin(t * 0.9);
  final y = 348 + 2.6 * math.sin(t * 1.2);
  c.save();
  c.translate(x, y);
  c.rotate(sal);
  // Yelkenler: rüzgârla dolu, içinden ışık geçer.
  final direk = _stroke(_ink(1), 4);
  c.drawLine(const Offset(-24, -10), const Offset(-24, -190), direk);
  c.drawLine(const Offset(62, -10), const Offset(66, -160), direk);
  for (final (sx, ty, w, h) in [
    (-24.0, -178.0, 58.0, 66.0),
    (-24.0, -108.0, 72.0, 68.0),
    (65.0, -150.0, 48.0, 56.0),
    (64.0, -90.0, 58.0, 56.0),
  ]) {
    final d = 9 + 2.5 * math.sin(t * 1.4 + sx + ty);
    final yel = Path()
      ..moveTo(sx - w / 2, ty)
      ..lineTo(sx + w / 2, ty)
      ..quadraticBezierTo(
        sx + w / 2 + d,
        ty + h * 0.55,
        sx + w / 2 + d * 0.3,
        ty + h,
      )
      ..quadraticBezierTo(sx + d, ty + h - 9, sx - w / 2 + d * 0.3, ty + h)
      ..quadraticBezierTo(sx - w / 2 + d, ty + h * 0.5, sx - w / 2, ty)
      ..close();
    c.drawPath(
      yel,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(sx - w / 2, ty),
          Offset(sx + w / 2, ty + h),
          [const Color(0xFF8A5A30), const Color(0xFF4A2A16)],
        ),
    );
    c.drawPath(yel, _stroke(_ink(1), 1.8));
    c.drawLine(
      Offset(sx - w / 2 - 4, ty),
      Offset(sx + w / 2 + 4, ty),
      _stroke(_ink(1), 3),
    );
  }
  final halat = _stroke(_ink(0.8), 1);
  for (final (p, q) in const [
    (Offset(-24, -188), Offset(-104, -36)),
    (Offset(-24, -188), Offset(66, -158)),
    (Offset(66, -158), Offset(148, -36)),
  ]) {
    c.drawLine(p, q, halat);
  }
  // Hezarfen kıç kasarada, geriye (sola) bakar.
  _Deri.ciz(
    c,
    const Offset(-84, -34),
    62,
    _dHezarfen,
    _DeriPose(
      egim: 0.10,
      bas: 0.12 - 0.2 * _span(u, 4.78, 4.9),
      omuzOn: 0.75 + 0.95 * _gEase(_span(u, 4.80, 4.9)),
      dirsekOn: 0.7 - 0.4 * _span(u, 4.80, 4.9),
    ),
    flip: true,
  );
  final tekne = Path()
    ..moveTo(-118, -40)
    ..lineTo(-64, -34)
    ..quadraticBezierTo(20, -14, 96, -26)
    ..lineTo(156, -44)
    ..quadraticBezierTo(136, 4, 104, 20)
    ..lineTo(-86, 20)
    ..quadraticBezierTo(-112, -4, -118, -40)
    ..close();
  c.drawPath(tekne, _ink(1));
  c.drawPath(
    Path()
      ..moveTo(-110, -30)
      ..quadraticBezierTo(16, -2, 146, -32),
    _stroke(_hole(0.4), 1.3),
  );
  for (var i = 0; i < 7; i++) {
    c.drawCircle(
      Offset(-78 + i * 27.0, 1 - (i - 3).abs() * 0.8),
      2.3,
      _hole(0.65),
    );
  }
  c.restore();
  // Teknenin önünde su ve köpük.
  c.drawRect(Rect.fromLTRB(-10, y + 14, 790, 420), _ink(0.78));
  for (var i = 0; i < 9; i++) {
    final m = (t * 0.3 + i / 9) % 1;
    c.drawLine(
      Offset(x - 92 - 150 * m, y + 15 + 9 * m),
      Offset(x - 92 - 150 * m + 26, y + 15 + 9 * m),
      _hole(0.6 * (1 - m) * math.min(1, m * 8))..strokeWidth = 1.6,
    );
  }
  for (var i = 0; i < 3; i++) {
    _gMarti(
      c,
      Offset(
        x - 150 - i * 40 + 20 * math.sin(t * 0.4 + i),
        130 + i * 26 + 9 * math.sin(t * 0.8 + i),
      ),
      0.75,
      t + i,
      0.7,
    );
  }
  // Uzaklaştıkça sis iner.
  c.drawRect(
    const Rect.fromLTWH(-10, 0, 800, 420),
    Paint()..color = _gGok.withValues(alpha: 0.22 * k),
  );
}
