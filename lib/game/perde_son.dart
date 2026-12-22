part of 'perde.dart';

// Yolun son durakları: Göğün katları (16), Ülgen'in kapısı (18), Konya'da
// Şeb-i Arûs (13), Yeşil Kubbe (19), köprüleri ve son perdenin yakın
// tasvirleri. Her satır kendi tasviriyle: konuşan perdede görünür, satırda
// anılmayan kimse yoktur. Sanal sahne 780×400, zemin y=350.

const _sg = PerdePainter._ground;

// ---------------------------------------------------------- yardımcılar

/// Dört (ya da [points]) köşeli yıldız.
void _starShape(
  Canvas c,
  Offset at,
  double r,
  Paint p, {
  int points = 4,
  double spin = 0,
}) {
  final path = Path();
  for (var i = 0; i < points * 2; i++) {
    final rr = i.isEven ? r : r * 0.38;
    final ang = i * math.pi / points - math.pi / 2 + spin;
    final q = at + Offset(math.cos(ang), math.sin(ang)) * rr;
    i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
  }
  c.drawPath(path..close(), p);
}

/// Kandil ışığı: sıcak hale ve aydınlık öz. [flick] titreşim (0: durgun).
void _lampGlow(Canvas c, Offset at, double r, double a, {double flick = 0}) {
  if (a <= 0) return;
  final rr = r * (1 + flick);
  c.drawCircle(
    at,
    rr * 3,
    Paint()
      ..shader = ui.Gradient.radial(at, rr * 3, [
        const Color(0xFFFFE0A0).withValues(alpha: 0.65 * a),
        const Color(0x00FFE0A0),
      ]),
  );
  c.drawCircle(at, rr, _hole(a));
}

/// Ülgen'in ışığı: biçimsiz bir aydınlık, dönen ışınlar.
void _ulgenGlow(Canvas c, Offset at, double r, double time, double a) {
  if (a <= 0) return;
  c.drawCircle(
    at,
    r * 2.2,
    Paint()
      ..shader = ui.Gradient.radial(at, r * 2.2, [
        const Color(0xFFFFFBEA).withValues(alpha: 0.85 * a),
        const Color(0x00FFE8B0),
      ]),
  );
  final ray = _stroke(_hole(0.55 * a), 2.4);
  for (var i = 0; i < 16; i++) {
    final ang = i / 16 * math.pi * 2 + time * 0.15;
    final len = r * (1.1 + 0.35 * math.sin(time * 1.3 + i * 1.7));
    c.drawLine(
      at + Offset(math.cos(ang), math.sin(ang)) * r * 0.45,
      at + Offset(math.cos(ang), math.sin(ang)) * len,
      ray,
    );
  }
  c.drawCircle(at, r * 0.28 + 2 * math.sin(time * 2), _hole(a));
}

/// Şimşek: kırık çizgi, kandilin ışığından; [a] çakışın gücü.
void _bolt(Canvas c, Offset from, Offset to, double seed, double a) {
  if (a <= 0.02) return;
  final path = Path()..moveTo(from.dx, from.dy);
  const n = 7;
  final d = to - from;
  final nrm = Offset(-d.dy, d.dx) / d.distance;
  for (var i = 1; i < n; i++) {
    final j = math.sin(seed * 12.9898 + i * 78.233) * 43758.5453;
    final off = (j - j.floorToDouble() - 0.5) * 46;
    final q = from + d * (i / n) + nrm * off;
    path.lineTo(q.dx, q.dy);
  }
  path.lineTo(to.dx, to.dy);
  c.drawPath(path, _stroke(_hole(a), 5)..strokeJoin = StrokeJoin.round);
  c.drawPath(
    path,
    _stroke(Paint()..color = const Color(0xFFFFFBEA).withValues(alpha: a), 2)
      ..strokeJoin = StrokeJoin.round,
  );
}

/// Çakış: kısa bir parlama, sonra karanlık ([seed] her şimşeğe ayrı an).
double _flash(double time, double seed, {double rate = 0.8}) {
  final f = (time * rate + seed) % 1;
  return f < 0.16 ? 1 - f / 0.16 : 0;
}

/// Bulut katı: dalgalı ince şerit.
void _cloudBand(
  Canvas c,
  double y,
  double time,
  Paint p, {
  double x0 = 0,
  double x1 = 780,
  double depth = 16,
}) {
  final path = Path()..moveTo(x0, y + depth);
  for (var x = x0; x <= x1 + 0.1; x += 20) {
    path.lineTo(x, y + math.sin(x / 38 + time * 0.4) * 5);
  }
  path
    ..lineTo(x1, y + depth)
    ..close();
  c.drawPath(path, p);
}

/// Bulut tabanı: üstünde durulan kabarık bulutlar (zemin y=350).
void _cloudFloor(Canvas c, double a) {
  for (var i = 0; i < 8; i++) {
    _P._cloud(c, 20 + i * 110.0, _sg + 6, 0.8 + (i % 3) * 0.12, a);
  }
  c.drawRect(Rect.fromLTWH(0, _sg, 780, 60), _ink(a));
}

/// Hilal: soğuk, yumuşak ay.
void _crescent(Canvas c, Offset at, double r, Paint p) {
  c.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: at, radius: r)),
      Path()..addOval(
        Rect.fromCircle(
          center: at + Offset(r * 0.42, -r * 0.22),
          radius: r * 0.86,
        ),
      ),
    ),
    p,
  );
}

// ------------------------------------------------------------ kişiler

/// Kam: tüylü başlık, saçaklı cübbe; bir elinde resimli davul, ötekinde
/// tokmak. Vurdukça davuldan ses halkaları açılır. [h] gövde boyu (tüyler
/// bunun %16 üstüne çıkar).
void _kamFig(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a, {
  bool flip = false,
  double rate = 1.1,
  double force = 1,
}) {
  if (a <= 0) return;
  final s = h / 100;
  final beat = (time * rate) % 1;
  final hit = math.pow(1 - beat, 4).toDouble();
  c.save();
  c.translate(feet.dx, feet.dy);
  c.scale(flip ? -s : s, s);
  final ink = _ink(a);
  c.drawPath(MythFigures.kamSilhouette, ink);
  // Etek saçakları ve cübbedeki çıngıraklar: ışık kesikleri.
  final cut = _stroke(_hole(0.55 * a), 0.9);
  for (var i = 0; i < 9; i++) {
    final x = -18 + i * 4.5;
    final sw = math.sin(time * 3 + i * 0.7) * 1.2 + hit * 1.5;
    c.drawLine(Offset(x, -36), Offset(x + sw, -31), cut);
  }
  for (var i = 0; i < 5; i++) {
    c.drawCircle(
      Offset(-8 + i * 4.0, -62 + (i.isOdd ? 3 : 0)),
      1.1,
      _hole((0.45 + 0.45 * hit) * a),
    );
  }
  // Davul: kasnak, gergin deri, üstünde Gün, Ay ve hayat ağacı.
  const drum = Offset(-31, -56);
  c.drawOval(Rect.fromCenter(center: drum, width: 22, height: 32), ink);
  c.drawOval(
    Rect.fromCenter(center: drum, width: 16, height: 25),
    _hole((0.18 + 0.45 * hit) * a),
  );
  final pic = _stroke(_ink(a), 1.1);
  c.drawLine(drum + const Offset(0, 9), drum + const Offset(0, -6), pic);
  for (final sd in [-1.0, 1.0]) {
    c.drawLine(drum + const Offset(0, -1), drum + Offset(sd * 4, -5), pic);
    c.drawLine(drum + const Offset(0, 4), drum + Offset(sd * 4.5, 1), pic);
  }
  c.drawCircle(drum + const Offset(-3.5, -8.5), 1.6, _ink(a));
  // Tokmak: vuruşta davula savrulur.
  const hand = Offset(-14, -50);
  final ang = math.pi + 0.9 - hit * 0.9;
  final tip = hand + Offset(math.cos(ang), math.sin(ang)) * 15;
  c.drawLine(hand, tip, _stroke(_ink(a), 2.4));
  c.drawCircle(tip, 2.6, ink);
  // Ses halkaları: davulun ardından açılır.
  for (var i = 0; i < 3; i++) {
    final k = (beat + i / 3) % 1;
    c.drawArc(
      Rect.fromCircle(center: drum, radius: 16 + k * 34),
      1.9,
      2.5,
      false,
      _stroke(_hole(0.55 * force * (1 - k) * a), 1.6),
    );
  }
  c.restore();
}

/// Hüma kuşu: geniş kanatlı, süzülen; gövdesi ortada ([at] karnının altı).
void _humaFig(Canvas c, Offset at, double s, double time, double a) {
  if (a <= 0) return;
  c.save();
  c.translate(at.dx, at.dy + math.sin(time * 1.4) * 4);
  c.scale(s, s * (1 + math.sin(time * 1.2) * 0.05));
  c.drawPath(MythShapes.birdGlide, _ink(a));
  c.drawCircle(const Offset(30, -24), 1.4, _hole(a));
  _punchRow(c, const Offset(-34, -22), const Offset(34, -22), 9, 0.9, a);
  c.restore();
}

/// Tulpar: kanatlı ak at. [bow] başını eğişi (ön ayakları çevresinde).
void _tulparFig(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a, {
  bool flip = false,
  double spread = 0.4,
  double bow = 0,
  bool flap = true,
}) {
  if (a <= 0) return;
  final k = h / 170;
  final dir = flip ? -1.0 : 1.0;
  c.save();
  c.translate(feet.dx, feet.dy);
  c.rotate(dir * bow);
  _cut(
    c,
    MythShapes.horse,
    Offset.zero,
    h,
    a,
    flip: flip,
    eye: const Offset(48, -82),
    deco: false,
  );
  // Ak at: gövdesinde zımba yıldızlar.
  for (var i = 0; i < 6; i++) {
    c.drawCircle(
      Offset(dir * (-28 + i * 9.0) * k, (-70 + (i % 2) * 8.0) * k),
      1.6 * k + 0.6,
      _hole(0.7 * a),
    );
  }
  _wings(
    c,
    Offset(dir * 6 * k, -128 * k),
    100 * k,
    spread + (flap ? math.sin(time * 3) * 0.18 : 0),
    a,
  );
  c.restore();
}

/// Kandilci: fenerli, kukuletalı (yönü çevrilebilir). [lit] false iken
/// feneri kapalıdır, içinden ışık geçmez.
void _kandilciFig(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  bool flip = false,
  bool lit = true,
  double lift = 0,
  double seed = 0,
}) {
  if (a <= 0) return;
  if (lit) {
    final lantern = feet + Offset((flip ? -88.0 : 88.0) * s, (-188 - lift) * s);
    c.drawCircle(
      lantern,
      48 * s,
      Paint()
        ..shader = ui.Gradient.radial(lantern, 48 * s, [
          const Color(0xFFFFE0A0).withValues(alpha: 0.7 * a),
          const Color(0x00FFE0A0),
        ]),
    );
  }
  _P._c = c;
  _P._puppet(
    c,
    feet,
    time,
    1.7 + seed,
    a,
    (ink, hole) => _P._lamplighter(ink, lit ? hole : ink, lanternLift: lift),
    scale: s,
    flip: flip,
    rod: false,
  );
}

/// Kandilci Başı: Kandilcilerin en yaşlısı; daha uzun, sivri kukuletası
/// geriye düşmüş, uzun sakallı. Feneri kapalı. [laugh] gülerken sarsılır.
void _kandilciBasi(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  bool flip = false,
  bool lit = false,
  double laugh = 0,
}) {
  if (a <= 0) return;
  final dir = flip ? -1.0 : 1.0;
  c.save();
  c.translate(feet.dx, feet.dy - (math.sin(time * 21) * 2.5 * laugh).abs());
  c.rotate(-dir * laugh * 0.07);
  c.save();
  c.scale(dir * s, s);
  final ink = _ink(a);
  // Uzun, geriye kıvrılan kukulete ucu.
  c.drawPath(
    Path()
      ..moveTo(-9, -166)
      ..quadraticBezierTo(-16, -196, -30, -214)
      ..quadraticBezierTo(-4, -200, 5, -160)
      ..close(),
    ink,
  );
  // Uzun sakal: kukuletanın altından göğsüne iner.
  c.drawPath(
    Path()
      ..moveTo(6, -146)
      ..quadraticBezierTo(22, -140, 19, -116)
      ..quadraticBezierTo(15, -96, 7, -80)
      ..quadraticBezierTo(5, -110, 0, -138)
      ..close(),
    ink,
  );
  final strand = _stroke(_hole(0.45 * a), 0.9);
  for (var i = 0; i < 3; i++) {
    c.drawLine(
      Offset(8 + i * 3.0, -132),
      Offset(9 + i * 2.0, -100 + i * 4.0),
      strand,
    );
  }
  // Cübbenin eteğinde eski bir hayalînin zımba süsü.
  _punchRow(c, const Offset(-26, -14), const Offset(26, -14), 8, 1.6, a);
  c.restore();
  _kandilciFig(c, Offset.zero, s, time, a, flip: flip, lit: lit, seed: 0.6);
  c.restore();
}

/// Sâye'nin kavanozunu tutan eli (avuçları) — [_tasvirSaye] ölçeğinde.
Offset _sayeHand(Offset feet, double s) => feet + Offset(26 * s, -27 * s);

// ------------------------------------------------------------- mekânlar

/// Kubbenin tepesi yakından: karlı düz dam, iki yana inen dilimli kubbe,
/// ortada alem. [base] damın ortası (ayaklar burada), [w] damın yarı eni,
/// [finial] alemin boyu.
void _domeTip(
  Canvas c,
  Offset base,
  double a, {
  double w = 70,
  double finial = 150,
  bool snowTop = true,
}) {
  if (a <= 0) return;
  final ink = _ink(a);
  final y0 = base.dy;
  final spread = (400 - y0) * 1.1;
  // Alem: direk, top ve hilal (kubbenin ardında, ayaklar önünde).
  if (finial > 0) {
    c.drawLine(base, base - Offset(0, finial), _stroke(_ink(a), 5));
    c.drawCircle(base - Offset(0, finial * 0.45), 8, ink);
    c.drawCircle(base - Offset(0, finial * 0.7), 6, ink);
    final moon = base - Offset(0, finial + 6);
    c.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: moon, radius: 14)),
        Path()..addOval(
          Rect.fromCircle(center: moon - const Offset(0, 6), radius: 12),
        ),
      ),
      ink,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(base.dx - w, y0)
      ..lineTo(base.dx + w, y0)
      ..lineTo(base.dx + w + spread, 400)
      ..lineTo(base.dx - w - spread, 400)
      ..close(),
    ink,
  );
  // Yeşil dilimler: damdan aşağı açılan kaburgalar.
  final rib = _stroke(_hole(0.35 * a), 1.6);
  for (var i = -6; i <= 6; i++) {
    c.drawLine(
      Offset(base.dx + i * w / 6, y0 + 6),
      Offset(base.dx + i * (w + spread) / 6, 400),
      rib,
    );
  }
  // Damın kenarı: halka ve üstünde kar.
  c.drawRect(Rect.fromLTWH(base.dx - w - 6, y0, 2 * w + 12, 7), ink);
  if (snowTop) {
    c.drawLine(
      Offset(base.dx - w - 4, y0 + 1),
      Offset(base.dx + w + 4, y0 + 1),
      _stroke(_hole(0.75 * a), 2.2),
    );
  }
}

/// Ayna: ayaklı çerçeve, yüzü ışık tutar.
void _mirrorStand(
  Canvas c,
  Offset foot,
  double h,
  double tilt,
  double a, {
  double shine = 0.5,
}) {
  if (a <= 0) return;
  final ink = _ink(a);
  c.drawLine(foot, foot - Offset(0, h), _stroke(_ink(a), 4));
  c.drawLine(
    foot - const Offset(14, 0),
    foot + const Offset(14, 0),
    _stroke(_ink(a), 4),
  );
  c.save();
  c.translate(foot.dx, foot.dy - h - 16);
  c.rotate(tilt);
  final r = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-14, -22, 28, 44),
    const Radius.circular(12),
  );
  c.drawRRect(r, ink);
  c.drawRRect(r.deflate(4), _hole((0.25 + 0.7 * shine) * a));
  c.restore();
}

// -------------------------------------------------- perde 16: göğün katları

// ------------------------------------------------- perde 18: Ülgen'in kapısı

/// Ülgen'in kapısı: uzakta, içi aydınlık kemer; çevresine ışınlar.
void _ulgenGate(Canvas c, Offset base, double s, double time, double a) {
  if (a <= 0) return;
  final top = base - Offset(0, 220 * s);
  c.drawCircle(
    top + Offset(0, 80 * s),
    150 * s,
    Paint()
      ..shader = ui.Gradient.radial(top + Offset(0, 80 * s), 150 * s, [
        const Color(0xFFFFF6DC).withValues(alpha: 0.75 * a),
        const Color(0x00FFE0A0),
      ]),
  );
  final arch = Path()
    ..moveTo(base.dx - 60 * s, base.dy)
    ..lineTo(base.dx - 60 * s, top.dy + 60 * s)
    ..quadraticBezierTo(base.dx - 60 * s, top.dy, base.dx, top.dy - 10 * s)
    ..quadraticBezierTo(
      base.dx + 60 * s,
      top.dy,
      base.dx + 60 * s,
      top.dy + 60 * s,
    )
    ..lineTo(base.dx + 60 * s, base.dy);
  c.drawPath(arch, _stroke(_ink(a), 14 * s));
  c.drawPath(arch, _stroke(_hole(0.5 * a), 2));
  for (var i = 0; i < 7; i++) {
    c.drawCircle(
      Offset(
        base.dx + (i - 3) * 16 * s,
        top.dy - 30 * s - (3 - (i - 3).abs()) * 6 * s,
      ),
      3 * s,
      _hole(0.8 * a),
    );
  }
}

/// Kırık güneşin parçası: küçük bir güneş gibi yanar.
void _sunShard(Canvas c, Offset at, double r, double time, double a) {
  if (a <= 0) return;
  c.drawCircle(
    at,
    r * 3,
    Paint()
      ..shader = ui.Gradient.radial(at, r * 3, [
        const Color(0xFFFFF0C8).withValues(alpha: 0.85 * a),
        const Color(0x00FFD08A),
      ]),
  );
  final ray = _stroke(_hole(0.6 * a), 2.4);
  for (var i = 0; i < 10; i++) {
    final ang = i / 10 * math.pi * 2 + time * 0.4;
    c.drawLine(
      at + Offset(math.cos(ang), math.sin(ang)) * r * 1.3,
      at +
          Offset(math.cos(ang), math.sin(ang)) *
              r *
              (1.9 + 0.3 * math.sin(time * 3 + i)),
      ray,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(at.dx - r, at.dy - r * 0.6)
      ..lineTo(at.dx + r * 0.9, at.dy - r)
      ..lineTo(at.dx + r * 0.3, at.dy - r * 0.1)
      ..lineTo(at.dx + r * 0.8, at.dy + r * 0.9)
      ..lineTo(at.dx - r * 0.7, at.dy + r * 0.5)
      ..close(),
    _hole(a),
  );
}

// ----------------------------------------------------- perde 13: Şeb-i Arûs

// ------------------------------------------------------ perde 19: Yeşil Kubbe

// ------------------------------------------------------------- köprüler

/// Köprü 16: davulun vuruşlarıyla katlar aşılır; Demir Kazık'ın atları,
/// Yedi Karakçı, yada taşı.
void _bSkyLayers(Canvas c, double time, double u, double n) {
  final a0 = _heroA(u, 0);
  final a1 = _heroA(u, 1);
  final r = _span(u, 0.1, 0.92);
  // Davul vuruşlarıyla basamak basamak.
  final beat = math.pow(math.max(0, math.sin(time * 5)), 8).toDouble();
  c.save();
  c.translate(0, r * 260);
  // Bulut kapısı: iki bulut kümesinin arası.
  _P._cloud(c, 230, 214, 1.4, 0.75);
  _P._cloud(c, 560, 214, 1.4, 0.75);
  _cloudBand(c, 222, time, _ink(0.5), x0: 0, x1: 300, depth: 10);
  _cloudBand(c, 222, time, _ink(0.5), x0: 480, x1: 780, depth: 10);
  // Ay katı.
  _crescent(c, const Offset(130, 110), 28, _hole(0.6));
  _cloudBand(c, 40, time, _ink(0.35));
  // Yıldız katı.
  for (var i = 0; i < 14; i++) {
    _starShape(
      c,
      Offset(40 + (i * 131.0) % 700, -220 + (i * 53.0) % 150),
      3 + (i % 3).toDouble(),
      _hole(0.7),
    );
  }
  c.restore();
  // Kam aşağıda kalır; davulun sesi yükselir.
  final ka = a0 * (1 - _span(u, 0.25, 0.6));
  _cloudFloor(c, 0.9 * (1 - r));
  _kamFig(c, const Offset(110, _sg + 10), 160, time, ka);
  for (var i = 0; i < 3; i++) {
    final k = ((time * 1.2 + i / 3) % 1);
    c.drawArc(
      Rect.fromCircle(center: const Offset(390, 420), radius: 60 + k * 200),
      -2.4,
      1.7,
      false,
      _stroke(_hole(0.35 * a0 * (1 - k)), 2),
    );
  }
  // Demir Kazık, bağlı iki at, Yedi Karakçı.
  if (a1 > 0) {
    const pole = Offset(420, 48);
    _starShape(c, pole, 16, _hole(a1));
    c.drawLine(
      pole + const Offset(0, 16),
      const Offset(420, 218),
      _stroke(_ink(a1), 5),
    );
    _P._cloud(c, 420, 228, 2.1, 0.7 * a1);
    for (final (x, flip) in [(330.0, true), (520.0, false)]) {
      _cut(
        c,
        MythShapes.horse,
        Offset(x, 220),
        76,
        a1,
        flip: flip,
        eye: const Offset(48, -82),
        deco: false,
      );
      c.drawLine(
        Offset(x + (flip ? -26 : 26), 160),
        const Offset(420, 170),
        _stroke(_ink(0.8 * a1), 1.6),
      );
    }
    final adv = _span(u, 1.05, 1.5) * (1 - _span(u, 1.55, 1.9));
    const dipper = [
      Offset(0, 0),
      Offset(30, 8),
      Offset(58, 4),
      Offset(84, 14),
      Offset(92, 44),
      Offset(126, 52),
      Offset(130, 22),
    ];
    final at = Offset(40 + adv * 130, 60 + adv * 40);
    for (var i = 0; i < dipper.length; i++) {
      final p = at + dipper[i];
      if (i > 0) {
        c.drawLine(at + dipper[i - 1], p, _stroke(_ink(0.4 * a1), 1.2));
      }
      _starShape(c, p, 13, _ink(a1));
      c.drawCircle(p, 2.4, _hole(a1));
    }
    // Yada taşı: rüzgâr çağırır, Yel Ana'nın esişi döner.
    final wind = _span(u, 1.55, 1.9);
    for (var i = 0; i < 4; i++) {
      final y = 120 + i * 26.0;
      c.drawPath(
        Path()
          ..moveTo(560, y)
          ..cubicTo(
            620,
            y - 20,
            680,
            y + 20,
            760,
            y - 4 + math.sin(time * 3 + i) * 8,
          ),
        _stroke(_hole(0.55 * a1 * wind), 2),
      );
    }
  }
  // Sâye: basamak basamak yükselir, sonra atın sırtına tutunur.
  final start = Offset(300 + r * 90, _sg + 10 - r * 216 - beat * 6 * a0);
  final onHorse = _span(u, 1.05, 1.35);
  final p = Offset.lerp(start, const Offset(512, 178), onHorse)!;
  _sayeAt(c, p, time, s: 1.0);
  final stone = _span(u, 1.55, 1.75) * a1;
  if (stone > 0) {
    _lampGlow(c, p + const Offset(26, -46), 4, stone);
  }
}

/// Köprü 18: Hüma'nın gölgesi Sâye'ye düşer; şimşeklerin arasından koşar,
/// kırık güneşin parçası Ülgen'e karışır; Tulpar kapıda bekler.
void _bUlgen(Canvas c, double time, double u, double n) {
  final a0 = _heroA(u, 0);
  final a1 = _heroA(u, 1);
  _ulgenGlow(c, const Offset(700, 64), 40, time, 1);
  _ulgenGate(c, const Offset(722, _sg + 2), 0.7, time, 1);
  for (var i = 0; i < 8; i++) {
    _P._cloud(c, 20 + i * 110.0, _sg + 6, 0.85, 0.95);
  }
  _floor(c, 0.95);
  // Şimşekler.
  _bolt(
    c,
    const Offset(250, 30),
    const Offset(220, 300),
    4,
    a0 * _flash(time, 0.1),
  );
  _bolt(
    c,
    const Offset(420, 20),
    const Offset(470, 290),
    5,
    a0 * _flash(time, 0.55),
  );
  // Hüma geçer, gölgesi Sâye'nin başına düşer.
  final hk = _span(u, 0.04, 0.5);
  final hx = 40 + hk * 420;
  _humaFig(c, Offset(hx, 92), 1.6, time, a0);
  final run = _span(u, 0.35, 0.78);
  final sx = 160 + run * 270 - _span(u, 1.05, 1.4) * 20;
  final head = Offset(sx, _sg + 8 - 84 * 1.4 - 8);
  final over = (1 - (hx - sx).abs() / 70).clamp(0.0, 1.0) * a0;
  c.drawOval(
    Rect.fromCenter(center: head, width: 70, height: 10),
    _ink(0.6 * over),
  );
  // Kut: gölge düştükten sonra Sâye'nin çevresinde ışık.
  final kut = _span(u, 0.25, 0.4) * (1 - _span(u, 1.2, 1.6));
  if (kut > 0) {
    c.drawCircle(
      Offset(sx, _sg - 50),
      80,
      Paint()
        ..shader = ui.Gradient.radial(Offset(sx, _sg - 50), 80, [
          const Color(0xFFFFF0C8).withValues(alpha: 0.5 * kut),
          const Color(0x00FFE0A0),
        ]),
    );
  }
  // Kırık güneşin parçası: dokununca göğe, Ülgen'in ışığına yükselir.
  final rise = _span(u, 0.8, 0.98);
  _sunShard(
    c,
    Offset.lerp(const Offset(480, 300), const Offset(700, 64), rise)!,
    16 * (1 - 0.5 * rise),
    time,
    a0 * (1 - rise * 0.9),
  );
  // Tulpar kapının önünde: kanatlarını açar, başını eğer.
  _tulparFig(
    c,
    const Offset(568, _sg + 10),
    160,
    time,
    a1,
    flip: true,
    spread: 0.1 + 0.6 * _span(u, 1.1, 1.5),
    bow: 0.13 * _span(u, 1.45, 1.75),
    flap: false,
  );
  _sayeAt(c, Offset(sx, _sg + 8), time, s: 1.4);
}

/// Köprü 19: şadırvanın ayı, aynalar, gümüş kapı; kandiller koridorunda
/// kafesler; kubbenin kaburgaları; tepede üç ayna.
void _bKubbe(Canvas c, double time, double u, double n) {
  final a = [for (var k = 0; k < 4; k++) _heroA(u, k.toDouble())];
  c.drawCircle(const Offset(80, 50), 20, _hole(0.75));
  _snowfall(c, time, 1.4);
  // 0: şadırvan, aynalar, gümüş kapı.
  if (a[0] > 0) {
    final k = a[0];
    _floor(c, k);
    final ink = _ink(k);
    // Şadırvan: havuz, direkler, kubbecik.
    c.drawPath(
      Path()
        ..moveTo(100, _sg)
        ..lineTo(112, 316)
        ..lineTo(268, 316)
        ..lineTo(280, _sg)
        ..close(),
      ink,
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(190, 316), width: 156, height: 14),
      _hole(0.55 * k),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(206, 316), width: 22, height: 6),
      _hole(k),
    );
    for (final x in [118.0, 262.0]) {
      c.drawRect(Rect.fromLTWH(x - 4, 214, 8, 102), ink);
    }
    c.drawPath(
      Path()
        ..moveTo(96, 220)
        ..quadraticBezierTo(190, 130, 284, 220)
        ..close(),
      ink,
    );
    c.drawLine(
      const Offset(190, 176),
      const Offset(190, 148),
      _stroke(_ink(k), 3),
    );
    // Gümüş kapı.
    final door = _span(u, 0.75, 0.95);
    c.drawPath(
      Path()
        ..moveTo(620, _sg)
        ..lineTo(620, 230)
        ..quadraticBezierTo(670, 170, 720, 230)
        ..lineTo(720, _sg)
        ..close(),
      ink,
    );
    c.drawPath(
      Path()
        ..moveTo(634, _sg)
        ..lineTo(634, 236)
        ..quadraticBezierTo(670, 192, 706, 236)
        ..lineTo(706, _sg)
        ..close(),
      _hole((0.15 + 0.7 * door) * k),
    );
    for (var i = 0; i < 4; i++) {
      for (var j = 0; j < 2; j++) {
        _starShape(
          c,
          Offset(652 + j * 36.0, 256 + i * 24.0),
          6,
          _ink(0.8 * k),
          points: 8,
        );
      }
    }
    // Aynalar ve ay ışığının yolu.
    final beam = _span(u, 0.15, 0.8);
    const pts = [
      Offset(206, 314),
      Offset(392, 236),
      Offset(520, 196),
      Offset(670, 270),
    ];
    _mirrorStand(
      c,
      const Offset(392, _sg),
      98,
      -0.5,
      k,
      shine: beam > 0.3 ? 1 : 0.2,
    );
    _mirrorStand(
      c,
      const Offset(520, _sg),
      138,
      0.6,
      k,
      shine: beam > 0.6 ? 1 : 0.2,
    );
    final total = beam * 3;
    for (var i = 0; i < 3; i++) {
      final f = (total - i).clamp(0.0, 1.0);
      if (f <= 0) break;
      c.drawLine(
        pts[i],
        Offset.lerp(pts[i], pts[i + 1], f)!,
        _stroke(_hole(0.85 * k), 3),
      );
    }
    _sayeAt(c, const Offset(350, _sg + 8), time, s: 1.3, a: k);
  }
  // 1: Kandiller koridoru: kafesler açılır, ışıklar kavanoza dolar.
  if (a[1] > 0) {
    final k = a[1];
    _floor(c, k);
    for (var i = 0; i < 6; i++) {
      final x = 40 + i * 140.0;
      c.drawRect(Rect.fromLTWH(x - 8, 120, 16, _sg - 120), _ink(k));
      if (i < 5) {
        c.drawArc(
          Rect.fromLTWH(x, 70, 140, 100),
          math.pi,
          math.pi,
          false,
          _stroke(_ink(k), 10),
        );
        final lx = x + 70;
        c.drawLine(Offset(lx, 70), Offset(lx, 112), _stroke(_ink(k), 1.5));
        c.drawRect(
          Rect.fromCenter(center: Offset(lx, 120), width: 14, height: 16),
          _ink(k),
        );
        _lampGlow(c, Offset(lx, 120), 3, 0.6 * k);
      }
    }
    final sx = 150 + _span(u, 1.05, 1.9) * 60;
    final jar = _sayeHand(Offset(sx, _sg + 8), 1.4);
    for (var i = 0; i < 3; i++) {
      final cx = 360 + i * 140.0;
      const cy = 300.0;
      final open = _span(u, 1.15 + i * 0.18, 1.32 + i * 0.18);
      final fly = _span(u, 1.3 + i * 0.18, 1.6 + i * 0.18);
      c.drawRect(Rect.fromLTWH(cx - 30, cy, 60, _sg - cy), _ink(k));
      final bars = _stroke(_ink(k), 2);
      for (var j = -2; j <= 2; j++) {
        c.drawLine(
          Offset(cx + j * 11.0, cy),
          Offset(cx + j * 7.0, cy - 50),
          bars,
        );
      }
      c.drawArc(
        Rect.fromLTWH(cx - 26, cy - 72, 52, 44),
        math.pi,
        math.pi,
        false,
        bars,
      );
      c.drawLine(Offset(cx - 26, cy - 1), Offset(cx + 26, cy - 1), bars);
      // Kapı: yana açılır.
      c.drawLine(
        Offset(cx + 24, cy),
        Offset(cx + 24 + 30 * open, cy - 44 + 10 * open),
        _stroke(_ink(k), 3),
      );
      // Işık: kime ait olduğunu hatırlar, kavanoza uçar.
      if (fly < 1) {
        final from = Offset(cx, cy - 26);
        final p =
            Offset.lerp(from, jar, fly)! -
            Offset(0, math.sin(fly * math.pi) * 80);
        _lampGlow(c, p, 5, k * (1 - fly * 0.7));
      }
    }
    _lampGlow(c, jar, 4, k * _span(u, 1.5, 1.9));
    _sayeAt(c, Offset(sx, _sg + 8), time, s: 1.4, a: k);
  }
  // 2: Kubbenin yeşil kaburgalarına tutunarak tırmanır; ışık dalga dalga
  // yükselir.
  if (a[2] > 0) {
    final k = a[2];
    const apex = Offset(400, 36);
    final cone = Path()
      ..moveTo(110, 400)
      ..quadraticBezierTo(230, 140, apex.dx, apex.dy)
      ..quadraticBezierTo(570, 140, 690, 400)
      ..close();
    c.drawPath(cone, _ink(k));
    c.save();
    c.clipPath(cone);
    for (var j = 0; j < 4; j++) {
      final y = 400 - ((time * 32 + j * 48) % 190);
      final f = 1 - (400 - y) / 190;
      c.drawLine(Offset(0, y), Offset(780, y), _stroke(_hole(0.6 * k * f), 5));
    }
    c.restore();
    for (var i = 0; i <= 10; i++) {
      c.drawLine(
        apex,
        Offset(110 + i * 58.0, 400),
        _stroke(_hole(0.35 * k), 2),
      );
    }
    const rib0 = Offset(284, 400);
    final t = 0.12 + 0.58 * _span(u, 2.05, 2.92);
    final p = Offset.lerp(rib0, apex, t)!;
    _sayeAt(c, p, time, s: 1.2, a: k, rot: 0.3);
  }
  // 3: Tepede üç ayna; Kandilci Başı yüzyıllar sonra ilk kez kendi
  // gölgesini görür.
  if (a[3] > 0) {
    final k = a[3];
    const base = Offset(390, 330);
    _domeTip(c, base, k, w: 330, finial: 0, snowTop: false);
    c.drawRect(Rect.fromLTWH(0, base.dy, 780, 20), _ink(0.3 * k));
    c.drawLine(
      Offset(0, base.dy),
      Offset(780, base.dy),
      _stroke(_hole(0.7 * k), 2),
    );
    final turn = _span(u, 3.05, 3.4);
    final lit = _span(u, 3.35, 3.6);
    const mirrors = [
      (130.0, 70.0, -0.4),
      (300.0, 92.0, 0.3),
      (640.0, 70.0, -0.3),
    ];
    const target = Offset(470, 220);
    for (final (x, h, tilt) in mirrors) {
      _mirrorStand(
        c,
        Offset(x, base.dy),
        h,
        tilt * (x == 300 ? turn : 1),
        k,
        shine: lit,
      );
      c.drawLine(
        Offset(x, base.dy - h - 16),
        Offset.lerp(Offset(x, base.dy - h - 16), target, lit)!,
        _stroke(_hole(0.7 * k), 2.5),
      );
    }
    // Gölgesi: ilk kez karın üstüne düşer.
    final shade = _span(u, 3.5, 3.9);
    if (shade > 0) {
      c.save();
      c.translate(470, base.dy + 2);
      c.scale(1, -0.24);
      c.skew(-1.3, 0);
      c.scale(0.9);
      _P._c = c;
      _P._lamplighter(_ink(0.6 * k * shade), _ink(0.6 * k * shade));
      c.restore();
    }
    _kandilciBasi(c, Offset(470, base.dy + 4), 0.9, time, k, flip: true);
    _sayeAt(c, Offset(262, base.dy + 6), time, s: 1.15, a: k);
  }
}

// ------------------------------------------------------------- son perde
