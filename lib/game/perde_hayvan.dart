part of 'perde.dart';

// Eklemli hayvan tasvirleri: deve, Gökbörü, ejder. Hepsi boyalı deri;
// ayakları orijinin hizasında, boyları ~100 birim, sağa bakarlar.

/// İki kemikli bacak: [f] adım evresi, [faz] bacağın sırası. [kos] 0 yürüyüş,
/// 1 dörtnala; [guc] 0 durur.
void _yBacak(
  void Function(Path, double) boya,
  _Deri el,
  Offset hip,
  double f,
  double faz, {
  required bool arka,
  required double ust,
  required double alt,
  required double r0,
  required double r1,
  required double r2,
  required Path pati,
  double kos = 0,
  double guc = 1,
  double adim = 16,
  double kalk = 9,
  double koyu = 0,
}) {
  final q = (f + faz) % 1;
  final basma = 0.62 - 0.20 * kos;
  final Offset ayak;
  final double don;
  if (q < basma) {
    final t = q / basma;
    ayak = Offset(adim * (1 - 2 * t), 0);
    don = 0.35 * math.max(0, t - 0.6) / 0.4;
  } else {
    final t = (q - basma) / (1 - basma);
    ayak = Offset(
      adim * (2 * sm3(t) - 1),
      -kalk * (1 + 1.2 * kos) * math.sin(math.pi * t),
    );
    don = 0.35 * (1 - t) + 0.75 * math.sin(math.pi * t) * (0.5 + 0.5 * kos);
  }
  const pay = 5.0;
  final hedef = Offset(hip.dx, -pay) + ayak * guc;
  var d = hedef - hip;
  final dist = d.distance.clamp((ust - alt).abs() + 1, ust + alt - 0.1);
  d = d / math.max(0.01, d.distance) * dist;
  final al = math.acos(
    ((ust * ust + dist * dist - alt * alt) / (2 * ust * dist)).clamp(-1.0, 1.0),
  );
  final yon = math.atan2(d.dy, d.dx) + (arka ? al : -al);
  final diz = hip + Offset(math.cos(yon), math.sin(yon)) * ust;
  final bilek = hip + d;
  boya(el._uzuv(diz, bilek, r1 * 0.92, r2), koyu);
  boya(el._uzuv(hip, diz, r0, r1), koyu);
  el.c.save();
  el.c.translate(bilek.dx, bilek.dy);
  el.c.rotate(don * guc);
  boya(pati, koyu);
  el.c.restore();
}

// ------------------------------------------------------------------ deve

/// Yük devesi. [palan] palanın kayması: 0 yerinde, 1 sağrıdan düşmek
/// üzere; [yuklu] değilse sırtı boş.
void _yDeve(
  Canvas c,
  Offset yer,
  double h,
  double time, {
  double yol = 0,
  double guc = 1,
  bool sol = false,
  bool yuklu = true,
  double palan = 0,
  double rot = 0,
}) {
  final el = _Deri(c, 1, 0.10);
  const tuy = Color(0xFFC08A4E);
  void boya(Path p, double k) =>
      el._deri(p, Color.lerp(tuy, const Color(0xFF3A2010), k)!, kontur: 1.1);
  final s = h / 100;
  final f = (yol / (h * 0.66)) % 1;
  final sal = 1.4 * math.sin(4 * math.pi * f) * guc;
  c.save();
  c.translate(yer.dx, yer.dy);
  c.scale(sol ? -s : s, s);
  c.rotate(rot);
  final toynak = Path()
    ..moveTo(-3.4, -2)
    ..lineTo(3.4, -2)
    ..quadraticBezierTo(8, 1, 7.4, 5)
    ..lineTo(-4, 5)
    ..close();
  void bacak(Offset hip, double faz, bool arka, double koyu) => _yBacak(
    boya,
    el,
    hip,
    f,
    faz,
    arka: arka,
    ust: 22.4,
    alt: 22,
    r0: arka ? 8 : 6.4,
    r1: 4.4,
    r2: 3.1,
    pati: toynak,
    guc: guc,
    adim: 13,
    kalk: 7,
    koyu: koyu,
  );
  bacak(const Offset(21, -48), 0.0, false, 0.5);
  bacak(const Offset(-23, -48), 0.80, true, 0.5);
  c.save();
  c.translate(0, sal * 0.5);
  // Kuyruk.
  c.drawPath(
    Path()
      ..moveTo(-34, -58)
      ..quadraticBezierTo(-41, -46, -38 + sal, -32),
    _stroke(Paint()..color = const Color(0xFF6A4424), 2.4),
  );
  // Boyun ve baş.
  final bn = 0.05 * math.sin(2 * math.pi * f * 2 + 1) * guc;
  c.save();
  c.translate(28, -58);
  c.rotate(bn);
  boya(
    Path()
      ..moveTo(-8, -10)
      ..cubicTo(6, -6, 14, -14, 15, -30)
      ..lineTo(23, -30)
      ..cubicTo(25, -10, 14, 8, -6, 10)
      ..close(),
    0,
  );
  boya(
    Path()
      ..moveTo(13, -28)
      ..cubicTo(11, -38, 18, -43, 26, -41)
      ..cubicTo(33, -40, 41, -37, 42, -32)
      ..cubicTo(41, -27, 32, -27, 25, -26)
      ..quadraticBezierTo(18, -23, 13, -28)
      ..close(),
    0,
  );
  boya(
    Path()
      ..moveTo(16, -39)
      ..lineTo(13, -46)
      ..lineTo(20, -42)
      ..close(),
    0.2,
  );
  c.drawCircle(const Offset(26, -36), 1.5, Paint()..color = _Deri._kontur);
  c.drawCircle(const Offset(26.5, -36.5), 0.5, _hole(1));
  c.drawLine(
    const Offset(41, -30.5),
    const Offset(34, -29.6),
    _stroke(Paint()..color = _Deri._kontur, 0.8),
  );
  // Yular ve püskül; boynunda çan.
  c.drawPath(
    Path()
      ..moveTo(33, -40)
      ..lineTo(32, -27)
      ..moveTo(33, -35)
      ..lineTo(18, -34),
    _stroke(Paint()..color = const Color(0xFFB8432E), 1.6),
  );
  el._deri(
    Path()..addOval(
      Rect.fromCenter(center: Offset(11 + sal, 9), width: 7, height: 8.6),
    ),
    const Color(0xFFE0A840),
    kontur: 0.8,
  );
  c.restore();
  // Gövde: iki hörgüç.
  boya(
    Path()
      ..moveTo(-36, -54)
      ..cubicTo(-38, -66, -28, -72, -22, -73)
      ..cubicTo(-18, -86, -8, -86, -5, -73)
      ..quadraticBezierTo(0, -70, 4, -73)
      ..cubicTo(8, -85, 18, -84, 21, -71)
      ..cubicTo(30, -70, 36, -62, 34, -52)
      ..cubicTo(30, -42, 14, -40, 0, -40)
      ..cubicTo(-16, -39, -33, -42, -36, -54)
      ..close(),
    0,
  );
  for (var i = 0; i < 7; i++) {
    c.drawLine(
      Offset(-26.0 + i * 8, -44),
      Offset(-27.0 + i * 8, -39.6 + (i % 2)),
      _stroke(Paint()..color = const Color(0xAA3A2010), 0.9),
    );
  }
  if (yuklu) {
    c.save();
    // Palan sağrıya doğru kayar.
    c.translate(-46 * palan, 30 * palan * palan);
    c.rotate(-0.9 * palan);
    _yPalan(c, sal);
    c.restore();
  }
  c.restore();
  bacak(const Offset(24, -48), 0.5, false, 0);
  bacak(const Offset(-24, -48), 0.30, true, 0);
  c.restore();
}

/// Kilim örtülü palan, iki denk ve sandık.
void _yPalan(Canvas c, double sal) {
  final el = _Deri(c, 1, 0.12);
  el._deri(
    Path()
      ..moveTo(-24, -80)
      ..lineTo(24, -80)
      ..lineTo(28, -50)
      ..lineTo(-28, -50)
      ..close(),
    const Color(0xFFA83A2A),
  );
  for (var i = 0; i < 5; i++) {
    final x = -18.0 + i * 9;
    c.drawPath(
      Path()
        ..moveTo(x, -72)
        ..lineTo(x + 4, -65)
        ..lineTo(x, -58)
        ..lineTo(x - 4, -65)
        ..close(),
      Paint()..color = const Color(0xFFF0C878),
    );
  }
  for (var i = 0; i < 12; i++) {
    c.drawLine(
      Offset(-26.0 + i * 4.7, -50),
      Offset(-26.0 + i * 4.7 + sal * 0.5, -44),
      _stroke(Paint()..color = const Color(0xFFE0B050), 1.1),
    );
  }
  el
    .._deri(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-27, -100, -1, -78),
          const Radius.circular(8),
        ),
      ),
      const Color(0xFFB08A50),
    )
    .._deri(
      Path()..addRect(const Rect.fromLTRB(1, -101, 26, -79)),
      const Color(0xFF7A4A28),
    );
  for (final x in const [-20.0, -8.0, 7.0, 20.0]) {
    c.drawLine(
      Offset(x, -100),
      Offset(x, -78),
      _stroke(Paint()..color = const Color(0xFF4A2A16), 1.5),
    );
  }
}

// -------------------------------------------------------------- Gökbörü

/// Gök yeleli kurt. [kos] 0 yürür, 1 dörtnala; [guc] 0 durur; [bak] başını
/// geriye çevirir; [ulu] uluması.
void _yKurt(
  Canvas c,
  Offset yer,
  double h,
  double time, {
  double yol = 0,
  double kos = 0,
  double guc = 1,
  bool sol = false,
  double bak = 0,
  double ulu = 0,
  double egil = 0,
  double? evre,
  bool isikli = false,
}) {
  // Karanlık bölümde yol gösterirken gök ışığıyla aydınlanır.
  final el = _Deri(c, 1, isikli ? 0.92 : 0.22);
  final kurk = isikli ? const Color(0xFFB4CEE8) : const Color(0xFF7C8CA4);
  void boya(Path p, double k) =>
      el._deri(p, Color.lerp(kurk, const Color(0xFF1E222E), k)!, kontur: 1.1);
  final s = h / 100;
  final f = (evre ?? (kos > 0.5 ? time * 2.3 : yol / (h * 0.60))) % 1;
  final zip = kos * 5 * math.sin(2 * math.pi * (f + 0.1));
  final eg = kos * 0.09 * math.sin(2 * math.pi * (f + 0.32)) * guc;
  c.save();
  c.translate(yer.dx, yer.dy - zip * s);
  c.scale(sol ? -s : s, s);
  c.translate(0, -48);
  c.rotate(eg);
  c.translate(0, 48);
  final pati = Path()
    ..moveTo(-3.4, -3)
    ..lineTo(3, -3)
    ..quadraticBezierTo(9, 0, 9, 4)
    ..quadraticBezierTo(4, 6, -3.6, 5)
    ..close();
  void bacak(Offset hip, double faz, bool arka, double koyu) => _yBacak(
    boya,
    el,
    hip,
    f,
    faz,
    arka: arka,
    ust: arka ? 22 : 20,
    alt: arka ? 22.5 : 20.5,
    r0: arka ? 10 : 7.4,
    r1: 4.6,
    r2: 3.2,
    pati: pati,
    kos: kos,
    guc: guc,
    adim: 13 + 13 * kos,
    kalk: 7 + 5 * kos,
    koyu: koyu,
  );
  // Tüy demeti: köke göre [yon], dalgalı.
  void tuy(Offset p, double yon, double b, double en, Color r, int t) {
    final q = yon + 0.16 * math.sin(time * (2.4 + 3 * kos) + t * 0.8);
    final u = p + Offset(math.cos(q), math.sin(q)) * b;
    final n = Offset(-math.sin(q), math.cos(q)) * en;
    final m = Offset.lerp(p, u, 0.45)!;
    final y = Path()
      ..moveTo((p + n * 0.6).dx, (p + n * 0.6).dy)
      ..quadraticBezierTo((m + n).dx, (m + n).dy, u.dx, u.dy)
      ..quadraticBezierTo(
        (m - n).dx,
        (m - n).dy,
        (p - n * 0.6).dx,
        (p - n * 0.6).dy,
      )
      ..close();
    c.drawPath(y, Paint()..color = r);
    c.drawPath(y, _stroke(Paint()..color = const Color(0xAA14202E), 0.7));
  }

  bacak(const Offset(23, -44), kos > 0.5 ? 0.12 : 0.0, false, 0.45);
  bacak(const Offset(-25, -45), kos > 0.5 ? 0.62 : 0.78, true, 0.45);
  // Kuyruk: gür, aşağı sarkar; koşarken arkaya uzanır.
  for (var i = 0; i < 9; i++) {
    tuy(
      Offset(-33 - i * 0.5, -56 + i * 0.6),
      math.pi - 1.02 + 0.80 * kos + (i - 4) * 0.085,
      44.0 - (i - 4).abs() * 4,
      7.4,
      Color.lerp(
        const Color(0xFF5E7492),
        const Color(0xFF2E3A50),
        (i * 5 % 9) / 9,
      )!,
      i,
    );
  }
  bacak(const Offset(-24, -45), kos > 0.5 ? 0.52 : 0.28, true, 0);
  boya(
    Path()
      ..moveTo(-37, -50)
      ..cubicTo(-38, -64, -26, -68, -12, -64)
      ..cubicTo(2, -61, 12, -66, 26, -69)
      ..cubicTo(42, -64, 41, -44, 31, -33)
      ..cubicTo(18, -25, 4, -33, -10, -39)
      ..cubicTo(-22, -36, -35, -38, -37, -50)
      ..close(),
    0,
  );
  // Omuzda ve sağrıda bozkır kıvrımı, böğründe gök damgası.
  const gok = Color(0xFFBFE4FF);
  _mCiz(c, _Mo.burgu, const Offset(-24, -51), 8, r: gok, a: 0.85, ters: true);
  _mCiz(c, _Mo.burgu, const Offset(27, -47), 7.4, r: gok, a: 0.85);
  _mCiz(c, _Mo.kurt, const Offset(2, -48), 7, r: gok, a: 0.8);
  // Sırtı boyunca kabarık tüy, karnında saçak.
  for (var i = 0; i < 11; i++) {
    tuy(
      Offset(20.0 - i * 5, -64 + 1.6 * math.sin(i * 1.1)),
      math.pi + 0.32 - 0.10 * kos,
      15,
      4,
      Color.lerp(const Color(0xFF3E6EA6), const Color(0xFF56687F), i / 10)!,
      i + 40,
    );
  }
  for (var i = 0; i < 9; i++) {
    tuy(
      Offset(24.0 - i * 6, -35 - (i < 3 ? 0 : 3)),
      math.pi - 0.95,
      9,
      3.2,
      const Color(0xFF66788F),
      i + 60,
    );
  }
  bacak(const Offset(25, -44), kos > 0.5 ? 0.0 : 0.5, false, 0);
  // Boynun kürkü ve gök yele; baş omuz hizasında, ileri uzanır.
  c.save();
  c.translate(27, -58);
  c.rotate(
    -0.10 + 0.02 * kos - 0.95 * ulu + 0.34 * egil + 0.03 * math.sin(time * 1.5),
  );
  boya(
    Path()
      ..moveTo(-14, -9)
      ..cubicTo(-4, -20, 10, -24, 22, -20)
      ..lineTo(26, 2)
      ..cubicTo(18, 14, 6, 21, -6, 22)
      ..close(),
    0,
  );
  for (var i = 0; i < 10; i++) {
    final t = i / 9;
    tuy(
      Offset(24 - 27 * t, 4 + 14 * t),
      math.pi - 1.05 - 0.25 * kos,
      17,
      5,
      Color.lerp(const Color(0xFFA8B8CC), const Color(0xFF6E8098), t)!,
      i + 20,
    );
  }
  for (var i = 0; i < 17; i++) {
    final t = i / 16;
    tuy(
      Offset(19 - 38 * t, -21 + 13 * t * t + (i.isEven ? 0 : 5)),
      math.pi + 0.34 - 0.55 * t - 0.12 * kos,
      25 + 7 * math.sin(math.pi * t),
      5.8,
      Color.lerp(
        const Color(0xFF2E5E9A),
        const Color(0xFF7EB2E4),
        (i * 7 % 6) / 6,
      )!,
      i + 9,
    );
  }
  c.save();
  c.translate(27, -13);
  c.scale(1.18);
  // Geri bakarken baş incelip öbür yana döner.
  final don = 1 - 2 * bak;
  c.scale(don.abs() < 0.14 ? (don < 0 ? -0.14 : 0.14) : don, 1);
  for (final (x, k) in const [(-3.0, 0.35), (3.0, 0.0)]) {
    boya(
      Path()
        ..moveTo(x - 7, -6)
        ..lineTo(x - 6 - 4 * kos, -20)
        ..lineTo(x + 4.6, -10)
        ..close(),
      k,
    );
  }
  final ag = 2.4 * kos + 6 * ulu;
  boya(
    Path()
      ..moveTo(6, 3)
      ..lineTo(20.5, 4 + ag)
      ..quadraticBezierTo(16, 8 + ag, 3, 7)
      ..close(),
    0.3,
  );
  boya(
    Path()
      ..moveTo(-8, 4)
      ..cubicTo(-13, -8, -5, -14, 5, -11)
      ..cubicTo(11, -9.6, 12.6, -5.4, 22, -3.8)
      ..quadraticBezierTo(26, -0.4, 23, 2.4)
      ..cubicTo(20, 5, 10, 6, 4, 9)
      ..quadraticBezierTo(-4, 10, -8, 4)
      ..close(),
    0,
  );
  c.drawCircle(const Offset(23.8, -1.4), 2.1, Paint()..color = _Deri._kontur);
  const g = Offset(8.4, -4.4);
  c.drawCircle(
    g,
    8,
    Paint()
      ..shader = ui.Gradient.radial(g, 8, [
        const Color(0xAAC8ECFF),
        const Color(0x00C8ECFF),
      ]),
  );
  c.drawPath(
    Path()
      ..moveTo(5, -4)
      ..quadraticBezierTo(8.6, -7.6, 12, -3.6)
      ..quadraticBezierTo(8.4, -2, 5, -4)
      ..close(),
    Paint()..color = const Color(0xFFE8F8FF),
  );
  c.drawCircle(
    g.translate(0.6, 0),
    1.2,
    Paint()..color = const Color(0xFF14202E),
  );
  c.restore();
  c.restore();
  c.restore();
}

// ----------------------------------------------------------------- ejder

const _yKizilEjder = (Color(0xFF9A2E22), Color(0xFFE0A048), Color(0xFF3A5A4A));
const _yYesilEjder = (Color(0xFF2E6A54), Color(0xFFD8B860), Color(0xFF8A3A24));

/// Ejder başı: sola bakar; ensesi orijinde, uzunluğu ~170. [goz] kapak,
/// [ag] ağız, [kar] üstüne yağan kar.
void _yEjderBas(
  Canvas c,
  (Color, Color, Color) r,
  double time, {
  double goz = 1,
  double ag = 0,
  double kar = 0,
}) {
  final (ust, karin, yele) = r;
  final el = _Deri(c, 1, 0.10);
  // Yele dikenleri ve boynuzlar.
  for (var i = 0; i < 6; i++) {
    final q = -0.5 + i * 0.27 + 0.05 * math.sin(time * 2 + i);
    final p = Offset(4 - i * 1.5, -44 + i * 13);
    final d = Offset(math.cos(q), math.sin(q));
    final n = Offset(-d.dy, d.dx) * 7;
    el._deri(
      Path()
        ..moveTo((p + n).dx, (p + n).dy)
        ..quadraticBezierTo(
          (p + d * 28 + n * 0.8).dx,
          (p + d * 28 + n * 0.8).dy,
          (p + d * (50 - (i - 2).abs() * 5)).dx,
          (p + d * (50 - (i - 2).abs() * 5)).dy,
        )
        ..quadraticBezierTo(
          (p + d * 22 - n * 0.4).dx,
          (p + d * 22 - n * 0.4).dy,
          (p - n).dx,
          (p - n).dy,
        )
        ..close(),
      yele,
    );
  }
  for (final (k, o) in const [
    (0.45, Offset(-26, -50)),
    (0.0, Offset(-14, -52)),
  ]) {
    el._deri(
      Path()
        ..moveTo(o.dx - 7, o.dy + 3)
        ..cubicTo(
          o.dx + 2,
          o.dy - 34,
          o.dx + 34,
          o.dy - 40,
          o.dx + 58,
          o.dy - 62,
        )
        ..cubicTo(
          o.dx + 46,
          o.dy - 26,
          o.dx + 22,
          o.dy - 12,
          o.dx + 9,
          o.dy + 4,
        )
        ..close(),
      Color.lerp(const Color(0xFFE8CC94), const Color(0xFF5A3A20), k)!,
    );
  }
  // Ağzın içi, alt çene, dişler.
  final a = 34 * ag;
  if (ag > 0.02) {
    c.drawPath(
      Path()
        ..moveTo(-14, 8)
        ..lineTo(-146, -2)
        ..lineTo(-134, 14 + a)
        ..lineTo(-10, 28)
        ..close(),
      Paint()..color = const Color(0xFF4A0E0A),
    );
    c.drawPath(
      Path()
        ..moveTo(-20, 20)
        ..quadraticBezierTo(
          -90,
          4 + a * 0.5,
          -150 - 8 * math.sin(time * 9),
          4 + a * 0.7,
        )
        ..quadraticBezierTo(-90, 14 + a * 0.6, -20, 26)
        ..close(),
      Paint()..color = const Color(0xFFD8482E),
    );
  }
  el._deri(
    Path()
      ..moveTo(6, 14)
      ..lineTo(-30, 10)
      ..quadraticBezierTo(-84, 6 + a * 0.6, -134, 6 + a)
      ..quadraticBezierTo(-142, 14 + a, -130, 20 + a)
      ..quadraticBezierTo(-70, 30 + a * 0.6, -14, 40)
      ..lineTo(10, 38)
      ..close(),
    karin,
  );
  for (var i = 0; i < 6; i++) {
    final t = i / 5;
    final x = -128 + 84 * t;
    final y = 8 + a * (1 - 0.55 * t);
    c.drawPath(
      Path()
        ..moveTo(x - 4, y)
        ..lineTo(x - 1, y - 11 - (i == 0 ? 5 : 0))
        ..lineTo(x + 4, y)
        ..close(),
      Paint()..color = const Color(0xFFFFF2D8),
    );
  }
  // Üst çene, burun, kaş.
  final bas = Path()
    ..moveTo(12, -46)
    ..cubicTo(-6, -64, -40, -62, -54, -48)
    ..cubicTo(-72, -44, -94, -40, -112, -42)
    ..cubicTo(-132, -48, -154, -36, -154, -20)
    ..cubicTo(-152, -6, -142, 2, -128, 2)
    ..cubicTo(-90, 4, -50, 4, -22, 14)
    ..quadraticBezierTo(0, 20, 14, 16)
    ..close();
  el._deri(bas, ust, kontur: 1.5);
  c.save();
  c.clipPath(bas);
  for (var j = 0; j < 6; j++) {
    for (var i = 0; i < 9; i++) {
      final x = -44.0 + i * 11 - (j.isOdd ? 5 : 0), y = -58.0 + j * 12;
      if (x < -36 && y > -44) continue;
      c.drawArc(
        Rect.fromLTWH(x, y, 12, 12),
        0.2,
        math.pi - 0.4,
        false,
        _stroke(Paint()..color = _Deri._isik.withValues(alpha: 0.42), 1),
      );
    }
  }
  for (var i = 0; i < 5; i++) {
    c.drawArc(
      Rect.fromLTWH(-134.0 + i * 15, -42, 14, 26),
      -0.6,
      1.6,
      false,
      _stroke(Paint()..color = _Deri._kontur.withValues(alpha: 0.6), 1.2),
    );
  }
  c.restore();
  for (var i = 0; i < 6; i++) {
    final x = -138.0 + i * 17;
    c.drawPath(
      Path()
        ..moveTo(x - 4.4, 1)
        ..lineTo(x, 13 + (i == 0 ? 7 : 0))
        ..lineTo(x + 4.4, 2)
        ..close(),
      Paint()..color = const Color(0xFFFFF2D8),
    );
  }
  c.drawOval(
    const Rect.fromLTWH(-146, -32, 13, 8),
    Paint()..color = _Deri._kontur,
  );
  // Bıyıklar.
  for (final y in const [0.0, 1.0]) {
    final f = math.sin(time * 1.6 + y * 2);
    c.drawPath(
      Path()
        ..moveTo(-140, -20 + y * 6)
        ..cubicTo(
          -166,
          -34 + 8 * f,
          -170,
          10 + y * 20,
          -196,
          4 + y * 24 + 9 * f,
        ),
      _stroke(Paint()..color = karin, 2.6 - y),
    );
  }
  // Göz.
  const g = Offset(-48, -32);
  if (goz > 0.03) {
    c.drawCircle(
      g,
      34,
      Paint()
        ..shader = ui.Gradient.radial(g, 34, [
          const Color(0xFFFFC850).withValues(alpha: 0.8 * goz),
          const Color(0x00FFC850),
        ]),
    );
  }
  final gz = Path()
    ..moveTo(g.dx - 14, g.dy + 3)
    ..quadraticBezierTo(
      g.dx - 1,
      g.dy - 13 * math.max(goz, 0.06),
      g.dx + 14,
      g.dy - 1,
    )
    ..quadraticBezierTo(
      g.dx,
      g.dy + 9 * math.max(goz, 0.3),
      g.dx - 14,
      g.dy + 3,
    )
    ..close();
  c.drawPath(
    gz,
    Paint()
      ..color = goz > 0.05
          ? const Color(0xFFFFE070)
          : Color.lerp(_Deri._b(ust), _Deri._kontur, 0.3)!,
  );
  if (goz > 0.05) {
    c.save();
    c.clipPath(gz);
    c.drawOval(
      Rect.fromCenter(center: g.translate(-1, 0), width: 4.6, height: 20),
      Paint()..color = const Color(0xFF1A0A06),
    );
    c.restore();
  }
  c.drawPath(gz, _stroke(Paint()..color = _Deri._kontur, 1.8));
  c.drawPath(
    Path()
      ..moveTo(g.dx - 20, g.dy - 3)
      ..quadraticBezierTo(g.dx - 2, g.dy - 21, g.dx + 19, g.dy - 11),
    _stroke(Paint()..color = _Deri._kontur, 3.4),
  );
  if (kar > 0) {
    // Burnuna, kaşına, ensesine konmuş kar.
    c.save();
    c.clipPath(
      Path.combine(
        PathOperation.union,
        bas,
        Path()..addRect(const Rect.fromLTRB(-160, -90, 40, -20)),
      ),
    );
    c.drawPath(
      Path()
        ..moveTo(26, -50 - 10 * kar)
        ..cubicTo(-8, -70 - 10 * kar, -40, -68 - 8 * kar, -56, -52 - 6 * kar)
        ..cubicTo(-74, -48 - 8 * kar, -96, -44 - 7 * kar, -112, -46 - 6 * kar)
        ..cubicTo(-130, -52 - 6 * kar, -150, -42 - 4 * kar, -155, -24)
        ..quadraticBezierTo(-140, -38, -122, -33)
        ..quadraticBezierTo(-108, -28, -96, -34)
        ..quadraticBezierTo(-82, -28, -68, -38)
        ..quadraticBezierTo(-50, -52, -34, -46)
        ..quadraticBezierTo(-14, -42, -4, -36)
        ..quadraticBezierTo(8, -38, 26, -30)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -76),
          const Offset(0, -26),
          [
            const Color(0xFFE4AE6C).withValues(alpha: kar),
            const Color(0xFF9A6434).withValues(alpha: kar),
          ],
        ),
    );
    c.restore();
  }
}

/// Uçan ya da kıvrılan ejder: [om] omurga noktaları (kuyruktan enseye),
/// [kal] en kalın yarıçap.
void _yEjder(
  Canvas c,
  List<Offset> om,
  double kal,
  (Color, Color, Color) r,
  double time, {
  double bas = 0.5,
  double goz = 1,
  double ag = 0,
  double kar = 0,
  double kanat = 0,
  double cirpis = 0,
}) {
  final (ust, karin, yele) = r;
  final n = om.length;
  final el = _Deri(c, 1, 0.08);
  Offset teg(int i) {
    final d = om[math.min(n - 1, i + 1)] - om[math.max(0, i - 1)];
    return d / math.max(0.01, d.distance);
  }

  // Gövde hep sırtı yukarıda: normal, yöne göre yukarı seçilir.
  final sag = om.last.dx > om.first.dx;
  Offset nor(int i) {
    final t = teg(i);
    return sag ? Offset(t.dy, -t.dx) : Offset(-t.dy, t.dx);
  }

  double en(int i) {
    final t = i / (n - 1);
    return kal *
        (0.10 +
            0.90 *
                math.pow(math.sin(math.pi * 0.5 * math.min(1, t * 1.7)), 1.1)) *
        (1 - 0.30 * _gEase((t - 0.72) / 0.28));
  }

  void kanatCiz(double g, int i, double ac) {
    final p = om[i] + nor(i) * en(i) * 0.6;
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(sag ? 1 : -1, 1);
    c.rotate(-0.25 - 0.55 * math.sin(cirpis + g) * kanat - 0.2 * g);
    final k = kal * 5.6 * ac;
    final uc = [
      for (final (x, y) in const [
        (-0.15, -1.0),
        (-0.62, -0.86),
        (-0.98, -0.52),
        (-1.14, -0.10),
      ])
        Offset(x, y) * k,
    ];
    final zar = Path()
      ..moveTo(kal * 0.5, 0)
      ..quadraticBezierTo(k * 0.12, -k * 0.6, uc[0].dx, uc[0].dy);
    for (var j = 1; j < 4; j++) {
      final m = (uc[j - 1] + uc[j]) / 2 * 0.76;
      zar.quadraticBezierTo(m.dx, m.dy, uc[j].dx, uc[j].dy);
    }
    zar
      ..quadraticBezierTo(-k * 0.5, k * 0.02, -kal * 0.7, kal * 0.2)
      ..close();
    el._deri(zar, Color.lerp(yele, const Color(0xFF1A0E0A), g * 0.55)!);
    for (final u in uc) {
      c.drawLine(
        Offset.zero,
        u,
        _stroke(Paint()..color = _Deri._kontur, kal * 0.17),
      );
      c.drawLine(
        Offset.zero,
        u,
        _stroke(Paint()..color = _Deri._b(ust), kal * 0.09),
      );
    }
    c.restore();
  }

  final ki = (n * 0.62).round();
  if (kanat > 0) kanatCiz(0.8, ki, kanat);
  // Sırt dikenleri.
  for (var i = 2; i < n - 1; i += math.max(1, n ~/ 26)) {
    final p = om[i] + nor(i) * en(i) * 0.9, t = teg(i) * en(i) * 0.42;
    final u = p + nor(i) * en(i) * 0.62 - teg(i) * en(i) * 0.35;
    c.drawPath(
      Path()
        ..moveTo((p - t).dx, (p - t).dy)
        ..lineTo(u.dx, u.dy)
        ..lineTo((p + t).dx, (p + t).dy)
        ..close(),
      Paint()..color = _Deri._b(yele),
    );
  }
  final g = Path(), a = Path();
  for (var i = 0; i < n; i++) {
    final p = om[i] + nor(i) * en(i);
    i == 0 ? g.moveTo(p.dx, p.dy) : g.lineTo(p.dx, p.dy);
  }
  for (var i = n - 1; i >= 0; i--) {
    final p = om[i] - nor(i) * en(i);
    g.lineTo(p.dx, p.dy);
  }
  g.close();
  for (var i = 0; i < n; i++) {
    final p = om[i] - nor(i) * en(i) * 0.38;
    i == 0 ? a.moveTo(p.dx, p.dy) : a.lineTo(p.dx, p.dy);
  }
  for (var i = n - 1; i >= 0; i--) {
    final p = om[i] - nor(i) * en(i);
    a.lineTo(p.dx, p.dy);
  }
  a.close();
  el._deri(g, ust, kontur: 1.4);
  c.drawPath(a, Paint()..color = _Deri._b(karin).withValues(alpha: 0.95));
  for (var i = 1; i < n - 1; i++) {
    if (n > 40 && i.isOdd) continue;
    c.drawLine(
      om[i] - nor(i) * en(i) * 0.38,
      om[i] - nor(i) * en(i),
      _stroke(Paint()..color = _Deri._kontur.withValues(alpha: 0.6), 1),
    );
    for (final k in const [0.62, 0.16]) {
      final p = om[i] + nor(i) * en(i) * k;
      c.drawArc(
        Rect.fromCircle(center: p, radius: en(i) * 0.24),
        math.atan2(teg(i).dy, teg(i).dx) + (sag ? 1.9 : -1.2) + math.pi * 0.0,
        2.4,
        false,
        _stroke(Paint()..color = _Deri._isik.withValues(alpha: 0.40), 0.9),
      );
    }
  }
  c.drawPath(g, _stroke(Paint()..color = _Deri._kontur, 1.4));
  if (kanat > 0) kanatCiz(0, ki, kanat);
  if (kar > 0) {
    final k = Path();
    for (var i = 0; i < n; i++) {
      final p = om[i] + nor(i) * en(i) * (1 + 0.5 * kar);
      i == 0 ? k.moveTo(p.dx, p.dy) : k.lineTo(p.dx, p.dy);
    }
    for (var i = n - 1; i >= 0; i--) {
      final p =
          om[i] +
          nor(i) * en(i) * (0.62 - 0.5 * kar + 0.16 * math.sin(i * 1.9));
      k.lineTo(p.dx, p.dy);
    }
    c.drawPath(
      k..close(),
      Paint()..color = const Color(0xFFDCA260).withValues(alpha: 0.96 * kar),
    );
  }
  // Baş.
  final d = teg(n - 1);
  c.save();
  c.translate(om.last.dx, om.last.dy);
  if (sag) c.scale(-1, 1);
  c.rotate(math.atan2(d.dy, sag ? -d.dx : d.dx) - math.pi);
  c.scale(bas);
  _yEjderBas(c, r, time, goz: goz, ag: ag, kar: kar);
  c.restore();
}
