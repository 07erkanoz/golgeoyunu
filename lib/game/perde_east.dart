part of 'perde.dart';

// Doğu yolculuğunun perde sahneleri: tufan, taş tanrılar, kervan, periler,
// semâ ve son. Hepsi 780×400'lük sanal sahnede, zemin y=350.

typedef _P = PerdePainter;

Paint _ink(double a) => _P._inkPaint(a);
Paint _hole(double a) => _P._holePaint(a);
double _span(double u, double a, double b) => _P._span(u, a, b);
double _shown(double u, double a, double b, [double fade = 0.25]) =>
    _P._shown(u, a, b, fade);

/// Yağan kar ya da yağmur çizgileri.
void _fallLines(
  Canvas canvas,
  double time,
  double a, {
  bool snow = false,
  int count = 70,
}) {
  if (a <= 0) return;
  final p = _ink(a * 0.5)..strokeWidth = snow ? 2.6 : 1.2;
  for (var i = 0; i < count; i++) {
    final x0 = (i * 97.0) % 800;
    final speed = snow ? 30.0 + (i % 5) * 6 : 260.0;
    final y = (i * 53.0 + time * speed) % 420 - 10;
    final x = x0 + (snow ? math.sin(time + i) * 8 : -y * 0.15);
    if (snow) {
      _P._c.drawCircle(Offset(x, y), 1.6, p);
    } else {
      _P._c.drawLine(Offset(x, y), Offset(x - 3, y + 14), p);
    }
  }
}

// ----------------------------------------------------------------- tufan

void _arkShape(Paint ink, Paint hole, double light) {
  final c = _P._c;
  c.drawPath(
    Path()
      ..moveTo(-120, -20)
      ..quadraticBezierTo(-110, 10, -70, 14)
      ..lineTo(70, 14)
      ..quadraticBezierTo(112, 10, 124, -26)
      ..lineTo(100, -18)
      ..lineTo(-100, -18)
      ..close(),
    ink,
  );
  // Üstündeki ev.
  c.drawRect(const Rect.fromLTWH(-70, -52, 130, 36), ink);
  c.drawPath(
    Path()
      ..moveTo(-80, -52)
      ..lineTo(-5, -78)
      ..lineTo(70, -52)
      ..close(),
    ink,
  );
  // Tahta dikiş delikleri.
  for (var x = -90.0; x <= 90; x += 22) {
    c.drawCircle(Offset(x, -2), 2, hole);
  }
  // Hiç sönmeyen ışık: pencerede.
  if (light > 0) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -44, 18, 18),
        const Radius.circular(9),
      ),
      _hole(light),
    );
  }
}

/// Ak Ana: ak saçlı, ak giysili; bedeni ışıktan, her yanından ışık
/// süzülür. Ayakları [feet]'te, boyu [h].
void _agAkAna(Canvas c, Offset feet, double h, double time, double a) {
  if (a <= 0.01) return;
  final s = h / 100;
  final mid = feet.translate(0, -h * 0.6);
  c.drawCircle(
    mid,
    h * 0.9,
    Paint()
      ..shader = ui.Gradient.radial(mid, h * 0.9, [
        const Color(0xFFFFFBEA).withValues(alpha: 0.75 * a),
        const Color(0x00FFFBEA),
      ]),
  );
  // Işık hüzmeleri.
  final ray = Paint()
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xFFFFF8E0).withValues(alpha: 0.5 * a);
  for (var i = 0; i < 10; i++) {
    final ang =
        -math.pi / 2 + (i - 4.5) * 0.3 + math.sin(time * 0.8 + i) * 0.04;
    c.drawLine(
      mid + Offset(math.cos(ang), math.sin(ang)) * h * 0.45,
      mid + Offset(math.cos(ang), math.sin(ang)) * h * 0.8,
      ray,
    );
  }
  c.save();
  c.translate(feet.dx, feet.dy + math.sin(time * 1.2) * 1.5);
  c.scale(s);
  final body = MythFigures.akAnaSilhouette;
  c.drawPath(
    body,
    Paint()..color = const Color(0xFFFFFCF2).withValues(alpha: a),
  );
  c.drawPath(
    body,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 / s
      ..color = PerdePainter._ink.withValues(alpha: 0.75 * a),
  );
  c.restore();
}

/// Tasvir hayvanı ve gölgesi: [shadow] eşinden kopmuş soluk gölge.
void _agBeast(
  Canvas c,
  Path shape,
  Offset feet,
  double h,
  double a, {
  bool flip = false,
  bool shadow = false,
}) {
  if (a <= 0.01) return;
  final s = h / 100;
  c.save();
  c.translate(feet.dx, feet.dy);
  c.scale(flip ? -s : s, s);
  c.drawPath(shape, shadow ? _ink(0.38 * a) : _ink(a));
  if (shadow) {
    c.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 / s
        ..color = PerdePainter._hole.withValues(alpha: 0.6 * a),
    );
  }
  c.restore();
}

/// Gemi ambarının içi: kaburgalar, tavan kirişi, döşeme.
void _agHold(Canvas c, double a) {
  for (var i = 0; i < 7; i++) {
    c.drawArc(
      Rect.fromLTWH(-40 + i * 130.0, -80, 160, 520),
      math.pi * 0.5,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = PerdePainter._ink.withValues(alpha: 0.35 * a),
    );
  }
  c.drawRect(const Rect.fromLTWH(0, 0, 780, 46), _ink(a));
  c.drawRect(const Rect.fromLTWH(0, PerdePainter._ground, 780, 60), _ink(a));
  _punchRow(c, const Offset(20, 32), const Offset(760, 32), 24, 1.6, a);
}

// ------------------------------------------------------- Nemrut tanrıları

/// Nemrut'un taş başı: profilden, kırık boyunlu; [kind] 0 Antiochos'un
/// sivri ucu öne kıvrık külahı, 1 Apollon'un yuvarlak başlığı, 2 Zeus'un
/// basamaklı tacı. Boynun kırığı [at]'ta (yere yatınca yere değer), boyu
/// [size]. [eyes] 0 kapalı, 1 açık; [tear] gözden süzülen damla (0..1).
void _agStoneHead(
  Canvas c,
  Offset at,
  double size,
  double a, {
  double rot = 0,
  bool flip = false,
  int kind = 0,
  double eyes = 0,
  double tear = 0,
  double light = 0,
  double alpha = 1,
}) {
  if (a <= 0.01) return;
  final s = size / 100;
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(rot);
  c.scale(flip ? -s : s, s);
  final ink = _ink(a * alpha);
  // Yüz: ense, alın, burun, dudaklar, çene; kırık boyun.
  final face = Path()
    ..moveTo(-28, 0)
    ..lineTo(-24, -6)
    ..lineTo(-30, -12)
    ..quadraticBezierTo(-38, -34, -32, -54)
    ..lineTo(27, -54)
    ..quadraticBezierTo(29, -46, 29, -40)
    ..lineTo(40, -26)
    ..lineTo(31, -23)
    ..lineTo(33, -19)
    ..lineTo(29, -16)
    ..lineTo(32, -12)
    ..quadraticBezierTo(30, -4, 22, -2)
    ..lineTo(14, 0)
    ..lineTo(6, -4)
    ..lineTo(-4, 1)
    ..lineTo(-14, -4)
    ..close();
  c.drawPath(face, ink);
  // Başlık.
  final hat = Path();
  switch (kind) {
    case 0:
      hat
        ..moveTo(-36, -50)
        ..lineTo(30, -50)
        ..lineTo(26, -60)
        ..quadraticBezierTo(22, -92, 4, -100)
        ..quadraticBezierTo(18, -102, 26, -94)
        ..quadraticBezierTo(12, -110, -10, -100)
        ..quadraticBezierTo(-30, -88, -36, -50)
        ..close();
    case 1:
      hat
        ..moveTo(-38, -50)
        ..lineTo(30, -50)
        ..quadraticBezierTo(28, -92, -4, -90)
        ..quadraticBezierTo(-36, -88, -38, -50)
        ..close();
    default:
      hat
        ..moveTo(-36, -50)
        ..lineTo(30, -50)
        ..lineTo(26, -70)
        ..lineTo(18, -70)
        ..lineTo(16, -86)
        ..lineTo(-18, -86)
        ..lineTo(-22, -70)
        ..lineTo(-32, -70)
        ..close();
  }
  c.drawPath(hat, ink);
  final cut = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4 / s
    ..strokeCap = StrokeCap.round
    ..color = PerdePainter._hole.withValues(alpha: 0.55 * a * alpha);
  // Başlığın bandı, zımba süsü; yüzde taş çatlakları; kulak.
  c.drawLine(const Offset(-34, -53), const Offset(28, -53), cut);
  _punchRow(
    c,
    const Offset(-28, -62),
    const Offset(18, -62),
    6,
    1.6,
    a * alpha,
  );
  c.drawLine(const Offset(-8, -28), const Offset(-2, -14), cut);
  c.drawArc(
    Rect.fromCenter(center: const Offset(-10, -32), width: 10, height: 14),
    -1.4,
    3.0,
    false,
    cut,
  );
  c.drawLine(const Offset(18, -12), const Offset(26, -13), cut);
  // Göz: kapalıyken çizgi, açıkken ışık.
  // Kapak ağır ağır aralanır.
  c.drawLine(const Offset(18, -35), const Offset(26, -34), cut);
  if (eyes > 0) {
    final lid = math.min(1.0, eyes * 3);
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(22, -35),
        width: 6 + 4 * lid,
        height: 7 * eyes,
      ),
      Paint()
        ..color = const Color(0xFFFFF4D6).withValues(alpha: a * alpha * lid),
    );
    c.drawCircle(const Offset(24, -35), 1.6 * eyes.clamp(0.0, 1.0), ink);
  }
  if (tear > 0) {
    final ty = -31 + 26 * tear;
    final tp = Offset(26 + 4 * tear, ty);
    c.drawPath(
      Path()
        ..moveTo(tp.dx, tp.dy - 5)
        ..quadraticBezierTo(tp.dx + 3.5, tp.dy, tp.dx, tp.dy + 3)
        ..quadraticBezierTo(tp.dx - 3.5, tp.dy, tp.dx, tp.dy - 5)
        ..close(),
      Paint()
        ..color = const Color(0xFFFFF8E8).withValues(
          // Gözde birikir, düşerken söner.
          alpha: a * alpha * math.min(1, math.min(tear, 1 - tear) * 6),
        ),
    );
    c.drawLine(const Offset(25, -31), tp, cut);
  }
  if (light > 0) {
    // Güneşin ilk ışığı yüzüne vurur: alnı, burnu, çenesi aydınlanır.
    final lit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 / s
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFFFF4D0).withValues(alpha: a * light);
    c.drawPath(
      Path()
        ..moveTo(27, -54)
        ..quadraticBezierTo(29, -46, 29, -40)
        ..lineTo(40, -26)
        ..lineTo(31, -23)
        ..lineTo(33, -19)
        ..lineTo(29, -16)
        ..lineTo(32, -12)
        ..quadraticBezierTo(30, -4, 22, -2),
      lit,
    );
  }
  c.restore();
}

/// Oturan taş tanrı: taht ve gövde; başı boynunda ya da [fall] ile
/// yuvarlanıp yere düşer ([headless] ise başı yok).
void _agStatue(
  Canvas c,
  double x,
  double size,
  double a, {
  int kind = 1,
  double fall = 0,
  bool headless = false,
  double alpha = 1,
  double y = PerdePainter._ground,
}) {
  final k = size / 100;
  final ink = _ink(a * alpha);
  c.drawRect(Rect.fromLTWH(x - 34 * k, y - 50 * k, 68 * k, 50 * k), ink);
  c.drawRect(Rect.fromLTWH(x - 20 * k, y - 104 * k, 40 * k, 56 * k), ink);
  c.drawRect(Rect.fromLTWH(x - 24 * k, y - 62 * k, 52 * k, 14 * k), ink);
  c.drawLine(
    Offset(x - 26 * k, y - 26 * k),
    Offset(x + 26 * k, y - 26 * k),
    _hole(0.45 * a * alpha)..strokeWidth = 2,
  );
  c.drawCircle(Offset(x, y - 84 * k), 2.4, _hole(0.6 * a * alpha));
  if (headless) {
    // Kırık boyun.
    c.drawPath(
      Path()
        ..moveTo(x - 9 * k, y - 104 * k)
        ..lineTo(x - 4 * k, y - 112 * k)
        ..lineTo(x + 2 * k, y - 107 * k)
        ..lineTo(x + 8 * k, y - 113 * k)
        ..lineTo(x + 10 * k, y - 104 * k)
        ..close(),
      ink,
    );
    return;
  }
  final neck = Offset(x, y - 102 * k);
  final ground = Offset(x + 64 * k, y);
  final f = fall.clamp(0.0, 1.0);
  final p = Offset(
    _agLerp(neck.dx, ground.dx, f),
    _agLerp(neck.dy, ground.dy, f * f) - math.sin(f * math.pi) * 18 * k,
  );
  _agStoneHead(c, p, 52 * k, a, rot: f * 1.75, kind: kind, alpha: alpha);
}

/// Taştan dev: Nemrud gibi sivri taçlı, iri; gövdesi taş bloklardan.
const _agStoneGiantLook = _Look(
  hat: _Hat.crownSpikes,
  garb: _Garb.tunic,
  beard: _Beard.pointed,
  broad: 1.6,
  belt: false,
);

/// Taş dev tasviri: [h] (_person boyu), taş derzleri ışık kesiği.
void _agStoneGiant(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a, {
  bool flip = true,
  double arm = 0,
  double alpha = 1,
  double rot = 0,
}) {
  if (a <= 0.01) return;
  _person(
    c,
    feet,
    h,
    a * alpha,
    _agStoneGiantLook,
    flip: flip,
    arm: arm,
    rot: rot,
  );
  final s = h / 100 * 1.3;
  final seam = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.3
    ..color = PerdePainter._hole.withValues(alpha: 0.4 * a * alpha);
  c.save();
  c.translate(feet.dx, feet.dy);
  c.rotate(rot);
  for (var i = 0; i < 4; i++) {
    final y = -(30 + i * 13.0) * s;
    c.drawLine(Offset(-12 * s, y), Offset(12 * s, y + 2), seam);
  }
  c.drawLine(Offset(-2 * s, -78 * s), Offset(-4 * s, -40 * s), seam);
  c.restore();
}

/// Köprü 7, satır 0: taştan dev yürür, her adımda dağ sarsılır; Sâye bir
/// sivrisinek gibi gölgelerinin arasından vızıldar.
void _agGiantWalk(Canvas c, double time, double u, double a) {
  const g = PerdePainter._ground;
  final step = (time * 1.1) % 1;
  final shake = math.pow(1 - step, 6).toDouble() * 6;
  c.save();
  c.translate(0, shake);
  final hz = const Offset(700, 345);
  c.drawCircle(
    hz,
    200,
    Paint()
      ..shader = ui.Gradient.radial(hz, 200, [
        const Color(0xFFFFF0C8).withValues(alpha: 0.8 * a),
        const Color(0x00FFF0C8),
      ]),
  );
  c.drawRect(Rect.fromLTWH(-10, g, 800, 70), _ink(a));
  final gx = _agLerp(560, 420, _span(u, 0.0, 0.95));
  final bob = math.sin(step * math.pi) * 6;
  // Devin gölgeleri: fenerlerin vurduğu iki soluk kopya.
  for (final d in [-120.0, 130.0]) {
    _agStoneGiant(
      c,
      Offset(gx + d, g + 6 - bob),
      210,
      time,
      a,
      alpha: 0.28,
      arm: -0.3,
    );
  }
  _agStoneGiant(
    c,
    Offset(gx, g + 6 - bob),
    210,
    time,
    a,
    arm: -0.3 - 0.3 * math.sin(time * 2),
  );
  // Adım tozu.
  final dust = _ink(0.5 * a * (1 - step));
  for (var i = 0; i < 6; i++) {
    c.drawCircle(
      Offset(gx - 30 + i * 12.0, g - step * 20 - (i % 2) * 6),
      3 + step * 4,
      dust,
    );
  }
  c.restore();
  // Sâye: gölgelerin arasında zikzak.
  final t = _span(u, 0.05, 0.95);
  final x = _agLerp(80, 720, t);
  final hop = (math.sin(t * math.pi * 6)).abs() * 70;
  final prev = <Offset>[];
  for (var i = 1; i < 8; i++) {
    final tt = (t - i * 0.012).clamp(0.0, 1.0);
    prev.add(
      Offset(
        _agLerp(80, 720, tt) + 8,
        g - 40 - (math.sin(tt * math.pi * 6)).abs() * 70,
      ),
    );
  }
  final trail = _ink(0.4 * a);
  for (final p in prev) {
    c.drawCircle(p, 1.6, trail);
  }
  _agSaye(c, Offset(x, g + 6 - hop), 1.0, time, a, rot: 0.25, seed: 12);
}

/// Köprü 7, satır 1: güneşin ilk ışığı taş yüzlere vurur; Sâye
/// Kandilcilerin yakmak üzere olduğu ışığa uzanır.
void _agFirstLight(Canvas c, double time, double u, double a) {
  const g = PerdePainter._ground;
  final rise = _span(u, 1.0, 1.6);
  final sun = Offset(400, g + 20 - 60 * rise);
  c.drawCircle(
    sun,
    230,
    Paint()
      ..shader = ui.Gradient.radial(sun, 230, [
        const Color(0xFFFFF6DA).withValues(alpha: 0.9 * a),
        const Color(0x00FFF6DA),
      ]),
  );
  c.drawCircle(
    sun,
    46,
    Paint()..color = const Color(0xFFFFF8E4).withValues(alpha: a),
  );
  final rays = Paint()
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xFFFFF4D6).withValues(alpha: 0.6 * a * rise);
  for (var i = 0; i < 7; i++) {
    final ang = math.pi + 0.25 + i * 0.4;
    c.drawLine(
      sun + Offset(math.cos(ang), math.sin(ang)) * 60,
      sun + Offset(math.cos(ang), math.sin(ang)) * (120 + 30 * rise),
      rays,
    );
  }
  c.drawRect(Rect.fromLTWH(0, g, 780, 60), _ink(a));
  // Taş yüzler ilk ışığı alır.
  final lit = _span(u, 1.2, 1.5);
  for (final (x, sz, kind) in [
    (70.0, 104.0, 1),
    (190.0, 118.0, 0),
    (300.0, 96.0, 2),
  ]) {
    _agStoneHead(c, Offset(x, g + 2), sz, a, kind: kind, light: lit);
  }
  // Sunak ve çalınan ışık.
  c.drawRect(const Rect.fromLTWH(570, 290, 70, 60), _ink(a));
  c.drawRect(const Rect.fromLTWH(560, 280, 90, 12), _ink(a));
  final orb = const Offset(605, 250);
  c.drawCircle(
    orb,
    52,
    Paint()
      ..shader = ui.Gradient.radial(orb, 52, [
        const Color(0xFFFFF4D0).withValues(alpha: 0.9 * a),
        const Color(0x00FFF4D0),
      ]),
  );
  c.drawCircle(orb, 16 + math.sin(time * 6) * 1.5, _hole(a));
  _agKandilci(c, const Offset(735, g + 4), 0.8, time, a, flip: true, seed: 4);
  // Sâye uzanıp dokunur.
  final reach = _span(u, 1.35, 1.7);
  final sx = _agLerp(470, 545, _span(u, 1.05, 1.35));
  _agSaye(c, Offset(sx, g + 6), 1.8, time, a, raise: 0.5 * reach, seed: 13);
  if (reach > 0.9) {
    c.drawCircle(orb, 24 + 10 * math.sin(time * 9).abs(), _stroke(_hole(a), 2));
  }
}

// ===================================================== Kaf → Ağrı → Nemrut
// İkinci perde (Ağrı, Tufan, Nemrut, gün doğumu) ve köprüleri: her satır
// kendi resmiyle. Aynı yerde geçen satırlar bir zemini paylaşır; yer
// değişince resimler satır sınırında birbirine geçer.

/// Satır penceresi: [a] satırının başında belirir, [b] satırının başında
/// söner; sınırda komşu resimle çapraz geçer. İlk satır baştan görünür;
/// [b] ≥ [last] ise sönmez.
double _agWin(double u, double a, double b, [double last = 99]) {
  const f = 0.12;
  final i = a <= 0 ? 1.0 : _span(u, a - f, a + f);
  final o = b >= last ? 0.0 : _span(u, b - f, b + f);
  return math.min(i, 1 - o);
}

double _agLerp(double a, double b, double t) => a + (b - a) * t;

/// Sâye tasviri: ayakları [feet]'te, [flip] ise sola bakar. [raise] boştaki
/// kolu yukarı kaldırır, [fist] öne yumruk yapar; [smile] yüzüne gülümseme
/// keser; [jar] kavanozun ışığı.
void _agSaye(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  bool flip = false,
  double jar = 1,
  double raise = 0,
  double fist = 0,
  double smile = 0,
  double rot = 0,
  double seed = 0,
  double kneel = 0,
}) {
  if (a <= 0.01) return;
  _P._c = c;
  final ink = _ink(a);
  final hole = _hole(a);
  c.save();
  c.translate(feet.dx, feet.dy);
  c.rotate(rot);
  c.scale(flip ? -s : s, s);
  // Yeni kuklada el kaldırma kuklanın kendi koluyla: öne uzanır (ayrı
  // çizilmiş çubuk kol ve yuvarlak el gövdeye yapışık, çirkin duruyordu).
  final ownArm = PerdeSaye.ready;
  if ((raise > 0 && !ownArm) || fist > 0) {
    // Arkadaki kol: omuzdan kalkar (açık el) ya da öne yumruk olur.
    c.save();
    c.translate(-1, -50);
    c.rotate(-0.25 - (ownArm ? 0 : 2.2 * raise) - 1.35 * fist);
    final arm = Path()
      ..moveTo(-3, 0)
      ..lineTo(3, 0)
      ..lineTo(2, 22)
      ..lineTo(-2, 22)
      ..close();
    c.drawPath(arm, ink);
    c.drawCircle(const Offset(0, 24), fist > 0 ? 4.2 : 3.4, ink);
    if (raise > 0.5 && !ownArm) {
      // Açık el: parmaklar.
      for (var i = 0; i < 4; i++) {
        c.drawLine(
          Offset(-2.4 + i * 1.6, 25),
          Offset(-3.6 + i * 2.4, 30),
          ink..strokeWidth = 1.3,
        );
      }
    }
    c.restore();
  }
  _P._saye(ink, hole, time, jar: jar, reach: ownArm ? raise : 0, kneel: kneel);
  if (smile > 0) {
    // Baş kımıldadıkça gülüşü de onunla gider.
    if (ownArm) {
      final d = PerdeSaye.headShift;
      c.translate(d.dx * 62 / 36, d.dy * 62 / 36);
    }
    final cut = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = PerdePainter._hole.withValues(alpha: 0.95 * a * smile);
    // Gülen ağız ve kısılmış göz.
    c.drawArc(
      Rect.fromCenter(center: const Offset(5, -63), width: 9, height: 7),
      0.35,
      2.2,
      false,
      cut,
    );
    c.drawArc(
      Rect.fromCenter(center: const Offset(5, -69.5), width: 6, height: 5),
      math.pi + 0.4,
      math.pi - 0.8,
      false,
      cut,
    );
  }
  c.restore();
}

/// Kandilci: fenerinin ışığı çevresine düşer; [flip] ise sola bakar.
void _agKandilci(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  bool flip = false,
  double seed = 0,
  double lift = 0,
}) {
  if (a <= 0.01) return;
  _P._c = c;
  final lantern = feet + Offset((flip ? -88 : 88) * s, (-188 - lift) * s);
  c.drawCircle(
    lantern,
    60 * s,
    Paint()
      ..shader = ui.Gradient.radial(lantern, 60 * s, [
        const Color(0xFFFFE0A0).withValues(alpha: 0.7 * a),
        const Color(0x00FFE0A0),
      ]),
  );
  _P._puppet(
    c,
    feet,
    time,
    seed,
    a,
    (ink, hole) => _P._lamplighter(ink, hole, lanternLift: lift),
    scale: s,
    flip: flip,
    rod: false,
  );
}

// ---------------------------------------------------- Perde 4: ayna, Ağrı

/// Ayaz Ata: kışın sahibi. Uzun kürk kalpaklı, bastonlu ihtiyar; sakalı
/// ak (ışıktan kesik), gözleri buz; çevresinde kar döner. [hand] öbür elini
/// "dur" der gibi kaldırır. [flip] ise sola bakar.
void _agAyazAta(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a, {
  bool flip = false,
  double hand = 0,
}) {
  if (a <= 0.01) return;
  final s = h / 112;
  final ink = _ink(a);
  // Ayaz: çevresinde soğuk bir hale.
  final halo = feet.translate(0, -h * 0.55);
  c.drawCircle(
    halo,
    h * 0.65,
    Paint()
      ..shader = ui.Gradient.radial(halo, h * 0.65, [
        const Color(0xFFF4FBFF).withValues(alpha: 0.4 * a),
        const Color(0x00F4FBFF),
      ]),
  );
  c.save();
  c.translate(feet.dx, feet.dy + math.sin(time * 1.3) * 1.0);
  c.scale(flip ? -s : s, s);
  c.drawPath(MythFigures.ayazAtaSilhouette, ink);
  // Uzun kürk kalpak.
  c.drawPath(
    Path()
      ..moveTo(-5, -94)
      ..cubicTo(-7, -110, -4, -124, 6, -127)
      ..cubicTo(15, -126, 21, -114, 20, -93)
      ..close(),
    ink,
  );
  final fur = _hole(0.85 * a);
  for (var i = 0; i < 7; i++) {
    c.drawCircle(Offset(-4 + i * 3.9, -94 + (i.isEven ? 0 : 1.2)), 1.5, fur);
  }
  // Ak sakal: göğsüne iner, uçları buz saçağı.
  final white = Paint()
    ..color = const Color(0xFFFFF8EC).withValues(alpha: 0.95 * a);
  c.drawPath(
    Path()
      ..moveTo(8, -88)
      ..cubicTo(6, -76, 8, -62, 12, -50)
      ..lineTo(14, -56)
      ..lineTo(15.5, -49)
      ..cubicTo(18, -62, 20, -76, 18.5, -87)
      ..cubicTo(15, -85, 11, -85, 8, -88)
      ..close(),
    white,
  );
  c.drawLine(
    const Offset(11, -84),
    const Offset(13, -60),
    ink..strokeWidth = 0.6,
  );
  // Buz göz.
  c.drawCircle(
    const Offset(14.5, -91.5),
    1.8,
    Paint()..color = const Color(0xFFE6F6FF).withValues(alpha: a),
  );
  // Cübbede kar çiçekleri.
  for (final p in [const Offset(-2, -64), const Offset(0, -36)]) {
    _rosette(c, p, 4.5, a);
  }
  if (hand > 0) {
    // "Dur": açık el öne kalkar.
    // Cübbenin içinden çıkar.
    final armInk = _ink(a * math.min(1, hand * 5));
    c.save();
    c.translate(4, -76);
    c.rotate(-0.4 - 1.5 * hand);
    c.drawPath(
      Path()
        ..moveTo(-3.5, 0)
        ..lineTo(3.5, 0)
        ..lineTo(2.5, 26)
        ..lineTo(-2.5, 26)
        ..close(),
      armInk,
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 30), width: 7, height: 10),
      armInk,
    );
    for (var i = 0; i < 4; i++) {
      c.drawLine(
        Offset(-2.4 + i * 1.6, 33),
        Offset(-3.2 + i * 2.1, 38),
        armInk..strokeWidth = 1.4,
      );
    }
    c.restore();
  }
  c.restore();
  // Dönen kar.
  final flake = Paint()
    ..color = const Color(0xFFF8FCFF).withValues(alpha: 0.85 * a);
  for (var i = 0; i < 16; i++) {
    final t = time * 0.9 + i * 0.39;
    final r = h * (0.28 + 0.12 * math.sin(i * 1.7));
    c.drawCircle(
      halo + Offset(math.cos(t) * r * 1.1, math.sin(t) * r * 0.9),
      1.4 + (i % 3) * 0.6,
      flake,
    );
  }
}

// ---------------------------------------------------------------- kervan

// Kar ve periler perdeleri (Kar Yolu, Palandöken, Çığ, Peri Bacaları,
// Derinkuyu): her satır kendi tasviriyle. Satırlar birbirine yumuşakça
// geçer ([_krL]); aynı kişi satırlar boyunca perdede kalır.

/// Işıktan olanlar (kar, çığ, peri, ay): bezin sıcak renginden ayrılsın
/// diye ak.
Paint _krLight(double a) =>
    Paint()
      ..color = const Color(0xFFFFF6E4)
          .withValues(alpha: 0.95 * a.clamp(0.0, 1.0));

/// [k]. satırdan başlayıp [n] satır süren görünürlük; satır sınırında bir
/// öncekiyle kesişerek geçer.
double _krL(double u, double k, [double n = 1]) =>
    _shown(u, k - 0.1, k + n + 0.1, 0.2);

Paint _krLine(Paint p, double w) => p
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Yumuşak ışık halesi (kandil, peri, görüntü).
void _krGlow(Canvas c, Offset at, double r, double a, {double core = 0.8}) {
  if (a <= 0) return;
  c.drawCircle(
    at,
    r,
    Paint()
      ..shader = ui.Gradient.radial(
        at,
        r,
        [
          const Color(0xFFFFF4DA).withValues(alpha: core * a),
          const Color(0xFFFFE2B0).withValues(alpha: 0.35 * a),
          const Color(0x00FFE2B0),
        ],
        const [0, 0.45, 1],
      ),
  );
}

/// Yağan kar: ak zerreler; [wind] yana sürükler.
void _krSnow(
  Canvas c,
  double time,
  double a, {
  double wind = 18,
  int n = 70,
  double size = 1,
  Rect area = const Rect.fromLTWH(0, 0, 780, 400),
}) {
  if (a <= 0) return;
  final p = _krLight(0.8 * a);
  for (var i = 0; i < n; i++) {
    final sp = 20.0 + (i % 7) * 5;
    final y = (i * 61.0 + time * sp) % (area.height + 20) - 10;
    final x =
        (i * 97.0 + time * wind + y * wind / sp * 0.6) % (area.width + 20) -
        10 +
        math.sin(time * 0.9 + i) * 6;
    c.drawCircle(
      Offset(area.left + x, area.top + y),
      (1.2 + (i % 3) * 0.7) * size,
      p,
    );
  }
}

/// Karlı zemin (dalgalı üst kenar, kar kesiği).
void _krGround(Canvas c, double a, {double y = 350}) {
  if (a <= 0) return;
  final p = Path()..moveTo(0, 400);
  for (var x = 0.0; x <= 780; x += 26) {
    p.lineTo(x, y + 2.5 * math.sin(x / 41) + 1.5 * math.sin(x / 13));
  }
  p
    ..lineTo(780, 400)
    ..close();
  c.drawPath(p, _ink(a));
  final cut = _krLine(_hole(0.35 * a), 1.2);
  for (var x = 14.0; x < 780; x += 52) {
    c.drawLine(Offset(x, y + 9), Offset(x + 22, y + 10), cut);
  }
}

/// Karlı bir doruk: mürekkep gövde, ak kar örtüsü (eteği dişli). [ridge]
/// sırtında ejder dikenleri.
void _krPeak(
  Canvas c,
  double x,
  double top,
  double half,
  double a, {
  double base = 352,
  double ink = 0.42,
  double snow = 1,
  double ridge = 0,
}) {
  if (a <= 0) return;
  final h = base - top;
  c.drawPath(
    Path()
      ..moveTo(x - half, base)
      ..quadraticBezierTo(x - half * 0.45, top + h * 0.35, x - 8, top + 4)
      ..quadraticBezierTo(x, top - 3, x + 8, top + 4)
      ..quadraticBezierTo(x + half * 0.5, top + h * 0.4, x + half, base)
      ..close(),
    _ink(ink * a),
  );
  if (snow > 0) {
    // Kar örtüsü: doruktan aşağı, dişli etek.
    final d = h * 0.32 * snow;
    final cap = Path()..moveTo(x - 8, top + 4);
    cap.quadraticBezierTo(x, top - 3, x + 8, top + 4);
    final l = x - 8 - d * 0.62, r = x + 8 + d * 0.66;
    cap.lineTo(r, top + d);
    const teeth = 6;
    for (var i = 1; i <= teeth; i++) {
      final t = i / teeth;
      cap.lineTo(
        r + (l - r) * t,
        top + d + (i.isOdd ? -d * 0.28 : d * 0.06) * (1 - 0.4 * t),
      );
    }
    cap.close();
    c.drawPath(cap, _krLight(0.55 * a * snow));
  }
  if (ridge > 0) {
    for (var i = 0; i < 7; i++) {
      final t = 0.12 + i * 0.1;
      final px = x + half * 0.5 * t * 1.6;
      final py = top + h * 0.4 * t * 1.25;
      c.drawPath(
        Path()
          ..moveTo(px - 5, py + 2)
          ..lineTo(px + 2, py - 12 * (1 - t * 0.5))
          ..lineTo(px + 6, py + 4)
          ..close(),
        _ink(ink * a * ridge),
      );
    }
  }
}

/// Palandöken'in iki ejder doruğu: Küçük Ejder solda, Büyük Ejder sağda.
void _krTwinPeaks(Canvas c, double a, {double ridge = 0}) {
  _krPeak(c, 240, 130, 230, a, ridge: ridge);
  _krPeak(c, 540, 66, 290, a, ridge: ridge);
}

/// Sâye: [flip] sola bakar, [rot] eğilir, [shake] elleri titrer.
void _krSaye(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  bool flip = false,
  double rot = 0,
  double jar = 1,
  double shake = 0,
}) {
  if (a <= 0) return;
  _P._c = c;
  c.save();
  c.translate(feet.dx, feet.dy);
  final still = c.getTransform();
  c.translate(
    shake * math.sin(time * 53) * 1.4,
    shake * math.sin(time * 41) * 0.8,
  );
  final m = c.getTransform();
  c.rotate(rot);
  c.scale(flip ? -s : s, s);
  PerdeSaye.shaken(
    Offset(m[12] - still[12], m[13] - still[13]),
    () => _P._saye(
      _ink(a),
      _hole(a),
      time,
      jar: jar * (shake > 0 ? 0.7 + 0.3 * math.sin(time * 31) : 1),
    ),
  );
  c.restore();
}

/// Koşan Sâye: sekerek öne eğilir.
void _krSayeRun(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  bool flip = false,
}) {
  // Yeni kukla koşuyu kendi canlandırır: üstüne sekme ve eğilme eklenince
  // kukla dikey kıpırtıyı zıplama sanıp her karede zıplama pozuyla koşma
  // pozu arasında gidip geliyordu (deli gibi titriyordu).
  if (PerdeSaye.ready) {
    _krSaye(c, feet, s, time, a, flip: flip);
    return;
  }
  final hop = math.sin(time * 9).abs();
  _krSaye(
    c,
    feet + Offset(0, -hop * 5 * s),
    s,
    time,
    a,
    flip: flip,
    rot: (flip ? -1 : 1) * (0.14 + 0.04 * hop),
  );
}

/// Gökbörü: [shape] duruşu; [run] koşarken sıçrar; [flip] sola bakar.
void _krWolf(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a, {
  bool flip = false,
  Path? shape,
  double run = 0,
}) {
  if (a <= 0) return;
  final stride = math.sin(time * 9);
  c.save();
  c.translate(
    feet.dx,
    feet.dy - stride.abs() * 7 * run * h / 100 + math.sin(time * 1.4) * 1.2,
  );
  c.rotate((flip ? 1 : -1) * stride * 0.06 * run);
  c.scale((flip ? -1 : 1) * h / 100, h / 100);
  final walk = shape == null;
  c.drawPath(shape ?? MythShapes.wolfWalk, _ink(a));
  if (walk) {
    // Gök yele: boyunda ince ışık kesikleri; sırtta zımba, gözde ışık.
    final mane = _krLine(_hole(0.7 * a), 0.9);
    for (var i = 0; i < 5; i++) {
      c.drawLine(
        Offset(24 + i * 4.0, -84 + i * 2.0),
        Offset(18 + i * 4.0, -70 + i * 2.0),
        mane,
      );
    }
    _punchRow(c, const Offset(-24, -74), const Offset(14, -78), 7, 0.9, a);
    _rosette(c, const Offset(-8, -58), 5, a);
    c.drawCircle(const Offset(50.5, -80), 1.8, _hole(a));
  }
  c.restore();
}

/// Yaşlı kervancı: börklü, uzun sakallı, beli bükük.
const _krKervanciEl = _Look(
  hat: _Hat.bork,
  garb: _Garb.kaftan,
  beard: _Beard.long,
  bent: 0.3,
);

// ------------------------------------------------------ Kar Yolu (perde 8)

/// Erzurum uzakta: kale, Çifte Minareli'nin iki minaresi, külahlı
/// kümbetler; kapısı kışa açılır.
void _krErzurum(Canvas c, double a) {
  final p = _ink(0.6 * a);
  const g = 352.0;
  c.drawRect(const Rect.fromLTWH(560, g - 70, 210, 70), p);
  for (var x = 560.0; x < 770; x += 18) {
    c.drawRect(Rect.fromLTWH(x, g - 80, 10, 12), p);
  }
  // Kapı: kemer, içi ışık.
  c.drawPath(
    Path()
      ..moveTo(640, g)
      ..lineTo(640, g - 34)
      ..quadraticBezierTo(656, g - 56, 672, g - 34)
      ..lineTo(672, g)
      ..close(),
    _hole(0.7 * a),
  );
  // Çifte Minare.
  for (final x in [700.0, 736.0]) {
    c.drawRect(Rect.fromLTWH(x - 6, g - 170, 12, 100), p);
    c.drawRect(Rect.fromLTWH(x - 9, g - 140, 18, 5), p);
    c.drawPath(
      Path()
        ..moveTo(x - 7, g - 170)
        ..lineTo(x, g - 196)
        ..lineTo(x + 7, g - 170)
        ..close(),
      p,
    );
  }
  c.drawRect(const Rect.fromLTWH(694, g - 100, 48, 30), p);
  // Kümbetler: külahlı türbeler.
  for (final (x, h) in [(590.0, 40.0), (616.0, 30.0)]) {
    c.drawRect(Rect.fromLTWH(x - 9, g - 70 - h, 18, h), p);
    c.drawPath(
      Path()
        ..moveTo(x - 11, g - 70 - h)
        ..lineTo(x, g - 96 - h)
        ..lineTo(x + 11, g - 70 - h)
        ..close(),
      p,
    );
  }
}

Offset _krRot(Offset v, double ang) => Offset(
  v.dx * math.cos(ang) - v.dy * math.sin(ang),
  v.dx * math.sin(ang) + v.dy * math.cos(ang),
);

// ------------------------------------------------- Palandöken (perde 9)

/// Kişinin elinin yeri ([_person]'un tek kolu, [armA] gerçek açı).
Offset _krHand(
  Offset feet,
  double h,
  double armA, {
  double bent = 0,
  bool flip = false,
}) {
  final b = bent * 0.6;
  final v = const Offset(3, -76) + _krRot(const Offset(0, 28), armA);
  final q = _krRot(v - const Offset(0, -4), b) + const Offset(0, -4);
  return feet + Offset((flip ? -q.dx : q.dx) * h / 100, q.dy * h / 100);
}

/// Ejder, [rot] kadar eğik (iner, süzülür).
void _krDragon(
  Canvas c,
  Offset head,
  double s,
  double rot,
  double time,
  double a, {
  int dir = 1,
  bool awake = false,
}) {
  if (a <= 0) return;
  c.save();
  c.translate(head.dx, head.dy);
  c.rotate(rot);
  _ejder(c, Offset.zero, s, time, a, dir: dir, awake: awake);
  c.restore();
}

// ------------------------------------------------------ Çığ (perde 10)

/// Çığ: yoldaki ([route]) ak kütle; [front] ucun ilerleyişi (birim).
void _krAvalancheMass(
  Canvas c,
  List<Offset> route,
  double front,
  double time,
  double a, {
  double grow = 0.14,
  double maxR = 80,
}) {
  if (a <= 0 || front <= 0) return;
  final pts = <Offset>[];
  final ds = <double>[];
  var dist = 0.0;
  for (var i = 0; i < route.length - 1; i++) {
    final seg = route[i + 1] - route[i];
    final len = seg.distance;
    for (var t = 0.0; t < len; t += 10) {
      if (dist + t > front) break;
      pts.add(route[i] + seg * (t / len));
      ds.add(dist + t);
    }
    dist += len;
    if (dist > front) break;
  }
  final light = _krLight(a);
  for (var i = 0; i < pts.length; i++) {
    final behind = front - ds[i];
    final r =
        math.min(maxR, 10 + ds[i] * grow) *
        // Öndeki küme sıfırdan kabarır (iri topaklar pat diye çıkmasın).
        (0.55 * _span(behind, 0, 40) + 0.45 * _span(behind, 0, 90)) *
        (1 + 0.1 * math.sin(time * 6 + i * 1.7));
    c.drawCircle(pts[i] + Offset(0, -r * 0.55), r, light);
  }
  // Kütlenin içinde yuvarlanan kaya ve buz parçaları; ucunda serpinti.
  final chunk = _ink(0.75 * a);
  for (var i = 0; i < pts.length; i += 3) {
    final r = math.min(maxR, 10 + ds[i] * grow) * 0.6;
    if (front - ds[i] < 24) continue;
    final ang = time * 5 + i;
    c.drawCircle(
      pts[i] +
          Offset(math.cos(ang) * r * 0.6, -r * 0.5 + math.sin(ang) * r * 0.4),
      2 + (i % 3),
      chunk,
    );
  }
  if (pts.isNotEmpty) {
    // Uç, kümeler eklendikçe değil sürekli ilerler.
    var tip = pts.last;
    if (pts.length > 1) {
      final step = pts.last - pts[pts.length - 2];
      if (step.distance > 0) {
        tip += step / step.distance * (front - ds.last).clamp(0.0, 10.0);
      }
    }
    for (var i = 0; i < 12; i++) {
      final k = (time * 1.4 + i / 12) % 1;
      c.drawCircle(
        tip + Offset(-20 + math.sin(i * 2.3) * 40 - k * 30, -20 - k * 60),
        1.5 + (i % 3),
        _krLight(a * (1 - k)),
      );
    }
  }
}

// ---------------------------------------------------------------- periler

/// Peri bacası: külden oyulmuş konik gövde, üstünde kara bazalt başlık.
/// [face] başlığın altında iki göz (başlıklı dev gibi), [holes] güvercinlik.
void _krChimney(
  Canvas c,
  double x,
  double h,
  double w,
  Paint p, {
  double base = 352,
  double face = 0,
  double holes = 0,
  double tilt = 0,
}) {
  final top = base - h;
  c.drawPath(
    Path()
      ..moveTo(x - w, base)
      ..quadraticBezierTo(x - w * 0.55, base - h * 0.45, x - w * 0.3, top + 6)
      ..lineTo(x + w * 0.3, top + 6)
      ..quadraticBezierTo(x + w * 0.55, base - h * 0.45, x + w, base)
      ..close(),
    p,
  );
  c.save();
  c.translate(x, top + 4);
  c.rotate(tilt);
  c.drawPath(
    Path()
      ..moveTo(-w * 0.62, 4)
      ..quadraticBezierTo(-w * 0.7, -w * 0.38, -w * 0.1, -w * 0.48)
      ..quadraticBezierTo(w * 0.62, -w * 0.5, w * 0.66, 2)
      ..quadraticBezierTo(0, 10, -w * 0.62, 4)
      ..close(),
    p,
  );
  c.restore();
  if (face > 0) {
    for (final dx in [-w * 0.13, w * 0.13]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x + dx, top + 22), width: 4, height: 6),
        _hole(0.8 * face),
      );
    }
  }
  if (holes > 0) {
    for (var i = 0; i < 6; i++) {
      c.drawRect(
        Rect.fromLTWH(
          x - w * 0.3 + (i % 3) * w * 0.24,
          top + 40 + (i ~/ 3) * 16,
          4,
          6,
        ),
        _hole(0.75 * holes),
      );
    }
  }
}

/// Ay: ak teker, üstünde soluk lekeler.
void _krMoon(Canvas c, Offset at, double r, double a) {
  if (a <= 0) return;
  _krGlow(c, at, r * 2.6, 0.5 * a, core: 0.6);
  c.drawCircle(at, r, _krLight(0.95 * a));
  c.drawCircle(at + Offset(-r * 0.3, -r * 0.2), r * 0.22, _ink(0.12 * a));
  c.drawCircle(at + Offset(r * 0.25, r * 0.3), r * 0.15, _ink(0.1 * a));
}

/// Işıktan peri: ak deri, ince mürekkep kenar, arkasında hale. [wings]
/// kanatların açılışı, [body] gövdenin görünürlüğü. Ayakları (eteği)
/// [feet]'te, sağa bakar; boyu [h].
void _krFairy(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a, {
  bool flip = false,
  double wings = 1,
  double body = 1,
}) {
  if (a <= 0) return;
  final k = h / 100;
  _krGlow(c, feet + Offset(0, -55 * k), 85 * k, a, core: 0.85);
  c.save();
  c.translate(feet.dx, feet.dy + math.sin(time * 2.3) * 3 * k);
  c.scale(flip ? -k : k, k);
  final edge = _krLine(_ink(0.75 * a), 1.6 / math.max(k, 0.4));
  final flap = math.sin(time * 8);
  if (wings > 0) {
    for (final (ang, len) in [(-2.0, 66.0), (-2.55, 50.0)]) {
      c.save();
      c.translate(-4, -62);
      c.rotate(ang + flap * 0.16);
      c.scale(wings);
      final w = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.4, -len * 0.36, len, -3)
        ..quadraticBezierTo(len * 0.55, len * 0.2, 0, 0)
        ..close();
      c.drawPath(w, _krLight(0.8 * a));
      c.drawPath(w, edge);
      c.drawLine(
        const Offset(4, -1),
        Offset(len * 0.8, -4),
        _krLine(_ink(0.35 * a), 1),
      );
      c.restore();
    }
  }
  if (body > 0) {
    final b = Path()
      ..addOval(Rect.fromCircle(center: const Offset(3, -76), radius: 8.5))
      // Saç: arkaya dökülür.
      ..moveTo(-3, -84)
      ..quadraticBezierTo(-20, -78, -16 + math.sin(time * 2) * 2, -42)
      ..quadraticBezierTo(-8, -60, -2, -70)
      ..close()
      // Elbise: çan etek.
      ..moveTo(-5, -67)
      ..lineTo(8, -67)
      ..quadraticBezierTo(14, -36, 20, 0)
      ..quadraticBezierTo(0, 6, -20, 0)
      ..quadraticBezierTo(-12, -36, -5, -67)
      ..close()
      // Öne uzanan kol.
      ..moveTo(5, -62)
      ..lineTo(26, -50)
      ..lineTo(24, -46)
      ..lineTo(3, -56)
      ..close();
    c.drawPath(b, _krLight(a * body));
    c.drawPath(b, _krLine(_ink(0.75 * a * body), 1.6 / math.max(k, 0.4)));
    c.drawCircle(const Offset(7, -78), 1.3, _ink(a * body));
    c.drawCircle(const Offset(28, -48), 3, _krLight(a * body));
  }
  c.restore();
}

/// Demir kapı: parmaklıklar, sivri uçlar, perçinler.
void _krIronGate(Canvas c, double x0, double x1, double top, double a) {
  if (a <= 0) return;
  final bar = _krLine(_ink(a), 4);
  for (var x = x0; x <= x1 + 0.1; x += (x1 - x0) / 5) {
    c.drawLine(Offset(x, 352), Offset(x, top), bar);
    c.drawPath(
      Path()
        ..moveTo(x - 5, top + 2)
        ..lineTo(x, top - 12)
        ..lineTo(x + 5, top + 2)
        ..close(),
      _ink(a),
    );
  }
  for (final y in [top + 14, top + (352 - top) * 0.55]) {
    c.drawLine(Offset(x0 - 6, y), Offset(x1 + 6, y), _krLine(_ink(a), 5));
    for (var x = x0; x <= x1 + 0.1; x += (x1 - x0) / 5) {
      c.drawCircle(Offset(x, y), 1.3, _hole(0.6 * a));
    }
  }
}

/// Albastı: uzun saçlı, ışığa aç; [step] yürüyüş evresi.
void _krAlbasti(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a, {
  bool flip = true,
}) {
  if (a <= 0) return;
  final bob = math.sin(time * 4).abs() * 4;
  c.save();
  c.translate(feet.dx, feet.dy - bob);
  c.rotate((flip ? -1 : 1) * 0.04 * math.sin(time * 4));
  _cut(
    c,
    MythFigures.albastiSilhouette,
    Offset.zero,
    h,
    a,
    flip: flip,
    eye: const Offset(6, -88),
    deco: false,
  );
  c.restore();
}

/// Toprak ve içine oyulmuş odalar: oyuklardan bezin ışığı görünür.
void _krEarth(
  Canvas c,
  Rect earth,
  List<Rect> rooms,
  double a, {
  double ink = 0.88,
}) {
  if (a <= 0) return;
  final holes = Path();
  for (final r in rooms) {
    holes.addRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)));
  }
  c.drawPath(
    Path.combine(PathOperation.difference, Path()..addRect(earth), holes),
    _ink(ink * a),
  );
}

/// Değirmen taşı gibi yuvarlak kapı: ortası delik, kenarı zımbalı.
void _krMillDoor(Canvas c, Offset at, double r, double rot, double a) {
  if (a <= 0) return;
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(rot);
  c.drawCircle(Offset.zero, r, _ink(a));
  c.drawCircle(Offset.zero, r * 0.16, _hole(0.8 * a));
  for (var i = 0; i < 10; i++) {
    final ang = i * math.pi / 5;
    c.drawCircle(
      Offset(math.cos(ang), math.sin(ang)) * r * 0.78,
      1.8,
      _hole(0.6 * a),
    );
  }
  c.drawLine(
    Offset(-r * 0.5, 0),
    Offset(-r * 0.2, 0),
    _krLine(_hole(0.5 * a), 1.5),
  );
  c.restore();
}

// ------------------------------------------------------------------ semâ

void _semazenPuppet(Canvas canvas, Offset feet, double spin, double a) {
  final ink = _ink(a);
  final hole = _hole(a * 0.8);
  canvas.save();
  canvas.translate(feet.dx, feet.dy);
  final flare = 38 + 4 * math.sin(spin * 2);
  canvas.drawPath(
    Path()
      ..moveTo(-9, -56)
      ..lineTo(9, -56)
      ..quadraticBezierTo(24, -26, flare, -2)
      ..quadraticBezierTo(0, 6, -flare, -2)
      ..quadraticBezierTo(-24, -26, -9, -56)
      ..close(),
    ink,
  );
  // Tennurenin dönen oyma delikleri.
  for (var i = 0; i < 5; i++) {
    final k = math.sin(spin + i * 1.256);
    canvas.drawCircle(Offset(k * flare * 0.7, -12), 2.2, hole);
  }
  canvas.drawRect(const Rect.fromLTWH(-8, -84, 16, 30), ink);
  canvas.drawCircle(const Offset(3, -90), 7, ink);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-2, -120, 12, 26),
      const Radius.circular(3),
    ),
    ink,
  );
  final arm = _ink(a)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(const Offset(6, -80), const Offset(30, -100), arm);
  canvas.drawLine(const Offset(-6, -80), const Offset(-30, -72), arm);
  canvas.restore();
}

void _greenDome(Canvas canvas, double x, double a, {double scale = 1}) {
  canvas.save();
  canvas.translate(x, PerdePainter._ground);
  canvas.scale(scale);
  final ink = _ink(a);
  canvas.drawRect(const Rect.fromLTWH(-40, -120, 80, 120), ink);
  canvas.drawPath(
    Path()
      ..moveTo(-36, -120)
      ..lineTo(-32, -180)
      ..lineTo(0, -262)
      ..lineTo(32, -180)
      ..lineTo(36, -120)
      ..close(),
    ink,
  );
  for (var i = -2; i <= 2; i++) {
    canvas.drawLine(
      Offset(i * 12.0, -124),
      Offset(i * 2.0, -246),
      _hole(a * 0.35)..strokeWidth = 1.5,
    );
  }
  canvas.drawLine(
    const Offset(0, -262),
    const Offset(0, -282),
    ink..strokeWidth = 2,
  );
  for (final wx in [-20.0, 0.0, 20.0]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(wx - 4, -86, 8, 16),
        const Radius.circular(4),
      ),
      _hole(a * 0.8),
    );
  }
  canvas.restore();
}

void _semaScene(Canvas canvas, double time, double u) {
  _P._c = canvas;
  _fallLines(canvas, time, 0.6, snow: true, count: 40);
  // Önce ve sonra kar ovası (uzakta şehir); ortada Konya'nın içi.
  final city = _shown(u, 2.0, 3.97, 0.3);
  _snowPlain(canvas, time, 1 - city);
  _farCity(canvas, 690, 296, 0.55, 1 - city, glow: 0.5);
  if (city <= 0) return;
  _P._city(canvas, city);
  _greenDome(canvas, 540, city, scale: 0.9);
  // Semâzenler, düğün gecesi döner.
  final sa = _span(u, 1.6, 2.3) * city;
  for (var i = 0; i < 5; i++) {
    final orbit = time * 0.35 + i * 2 * math.pi / 5;
    final x = 300 + math.cos(orbit) * 150;
    final depth = (math.sin(orbit) + 1) / 2;
    _semazenPuppet(
      canvas,
      Offset(x, 350 + depth * 6),
      time * 5 + i,
      sa * (0.5 + 0.5 * depth),
    );
  }
  // Neyzen: başı eğik, neyi yana tutar.
  final na = _span(u, 2.2, 2.8) * city;
  if (na > 0) {
    final ink = _ink(na);
    canvas.drawPath(
      Path()
        ..moveTo(70, 350)
        ..lineTo(80, 290)
        ..quadraticBezierTo(96, 276, 112, 290)
        ..lineTo(122, 350)
        ..close(),
      ink,
    );
    canvas.drawCircle(const Offset(100, 278), 9, ink);
    canvas.drawRect(const Rect.fromLTWH(94, 248, 12, 24), ink);
    canvas.drawLine(
      const Offset(104, 282),
      const Offset(150, 316),
      ink..strokeWidth = 3,
    );
  }
}

// ------------------------------------------------------------------- son

/// Finalde kandilin sönüşü: perdenin ışığı (satır ilerleyişine göre).
double _endingLamp(double u) {
  if (u < 8.0) return 1;
  if (u < 8.6) return 1 - 0.88 * _P._ease((u - 8.0) / 0.6);
  if (u < 9.8) return 0.12;
  return 0.12 + 0.88 * _P._ease((u - 9.8) / 0.9);
}

void _endingScene(Canvas canvas, double time, double u) {
  _P._c = canvas;
  // Gökte kırık güneş: Sâye ışığa karışınca bir parçası yerine oturur.
  final shard = _span(u, 11.0, 12.0);
  const sun = Offset(640, 96);
  canvas.drawCircle(
    sun,
    40,
    Paint()
      ..shader = ui.Gradient.radial(sun, 40, [
        const Color(0xFFFFF4D8).withValues(alpha: 0.35 + 0.5 * shard),
        const Color(0xFFFFC870).withValues(alpha: 0),
      ]),
  );
  for (final (a, b) in [
    (const Offset(-18, -32), const Offset(4, 0)),
    (const Offset(4, 0), const Offset(-6, 34)),
    (const Offset(4, 0), const Offset(36, 10)),
  ]) {
    canvas.drawLine(
      sun + a,
      sun + b,
      _ink(0.8 - 0.5 * shard)..strokeWidth = 2.5,
    );
  }

  // Şehir, kubbe ve kar.
  _fallLines(canvas, time, 0.5, snow: true, count: 40);
  _P._city(canvas, 1);
  // Yakın tasvirlerde (1-7, 10, 12) kubbe ardında hayalet gibi kalmasın.
  final close = math.max(
    _shown(u, 0.9, 7.95, 0.3),
    math.max(_shown(u, 10.0, 11.0), _shown(u, 12.0, 13.0)),
  );
  _greenDome(canvas, 390, 1 - close, scale: 1.05);
  const top = Offset(390, 350 - 262 * 1.05);

  // Kandilciler halka olmuş; fenerlerinin ışığı sonunda göğe uçar.
  final freed = _span(u, 10.8, 11.8);
  // Halka, usta ve Sâye geniş manzarada kandilin sönüşünden az önce
  // görünür; öncesini yakın tasvirler anlatır.
  final ring = _shown(u, 7.85, 12.8);
  for (var i = 0; i < 4; i++) {
    final x = 120.0 + i * 180 + (i > 1 ? 40 : 0);
    _P._puppet(
      canvas,
      Offset(x, 350),
      time,
      i * 0.9,
      ring,
      (ink, hole) {
        _P._lamplighter(
          ink,
          hole..color = _hole(ring * (1 - freed)).color,
          lanternLift: 6,
        );
      },
      scale: 0.42,
      flip: i > 1,
    );
    // Işık göğe uçar; Kandilciler yıllardır ilk kez gölge düşürür.
    if (freed > 0 && freed < 1) {
      final from = Offset(x + (i > 1 ? -38 : 38), 350 - 80);
      canvas.drawCircle(
        Offset.lerp(from, sun, freed)!,
        5 * (1 - freed) + 2,
        _hole(1 - freed * 0.5),
      );
    }
    if (freed > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + (i > 1 ? 40 : -40), 352),
          width: 70 * freed,
          height: 8,
        ),
        _ink(0.5 * freed),
      );
    }
  }

  // Usta kubbenin tepesinde, kandili elinde. Kandil Sâye'ye geçer, söner.
  final ma = _shown(u, 7.85, 8.9, 0.4);
  _P._puppet(
    canvas,
    top.translate(-26, 0),
    time,
    0.4,
    ma,
    (ink, hole) {
      _P._master(ink, hole);
    },
    scale: 0.42,
    rod: false,
  );
  final handed = _span(u, 6.0, 6.8);
  final lampAt = Offset.lerp(
    top.translate(-10, -60),
    top.translate(30, -24),
    handed,
  )!;
  final flame = u < 8.0 ? 0.6 + 0.4 * math.sin(time * 7).abs() : 0.0;
  if (u < 8.3) {
    canvas.drawCircle(
      lampAt,
      5 + flame * 2,
      _hole(0.95 * _span(u, 7.8, 8.0) * (1 - _span(u, 7.9, 8.2))),
    );
  }

  // Sâye: önce gölge, sonra ışık.
  final sa = _span(u, 7.85, 8.1);
  final glow = _span(u, 9.9, 10.8);
  canvas.save();
  canvas.translate(top.dx + 26, top.dy);
  canvas.scale(0.42);
  _P._c = canvas;
  if (glow < 1) {
    _P._saye(_ink(sa * (1 - glow)), _hole(sa * (1 - glow)), time, jar: 0);
  }
  if (glow > 0) {
    // Gölge ışığa karışmış: aynı biçim, ama ışıktan.
    _P._saye(_hole(glow), _hole(glow), time, jar: 0);
  }
  canvas.restore();
  if (glow > 0) {
    canvas.drawCircle(
      top.translate(26, -36),
      90 * glow,
      Paint()
        ..shader = ui.Gradient.radial(top.translate(26, -36), 90 * glow, [
          const Color(0xFFFFF6DC).withValues(alpha: 0.7 * glow),
          const Color(0xFFFFD08A).withValues(alpha: 0),
        ]),
    );
  }

  // Hüdhüd omzuna konar.
  // (Konuşu 12. satırın yakın tasvirinde; burada omzunda oturur.)
  final land = _span(u, 12.8, 13.0);
  if (land > 0) {
    canvas.save();
    final p = top.translate(36, -40);
    canvas.translate(p.dx, p.dy);
    canvas.scale(0.7);
    _P._c = canvas;
    _P._hoopoe(_ink(land), time);
    canvas.restore();
  }

  // Yol: ufka uzanan karlı bir iz.
  final road = _span(u, 12.8, 13.6);
  if (road > 0) {
    canvas.drawPath(
      Path()
        ..moveTo(390, 400)
        ..quadraticBezierTo(560, 372, 780 * road + 390 * (1 - road), 356),
      _hole(0.6 * road)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }
}

/// Bir silueti perdede çizer: ayakların ortası [at], boyu [height] birim.
void _shape(
  Canvas canvas,
  Path shape,
  Offset at,
  double height,
  Paint p, {
  bool flip = false,
  double rotate = 0,
}) {
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(rotate);
  canvas.scale((flip ? -1 : 1) * height / 100, height / 100);
  canvas.drawPath(shape, p);
  canvas.restore();
}

/// Satır [k] okunurken (u: k..k+1) beliren, sonunda sönen görünürlük.
double _line(double u, double k) =>
    _span(u, k + 0.05, k + 0.35) * (1 - _span(u, k + 0.85, k + 1.0));

void _gokScene(Canvas canvas, double time, double u) {
  _P._c = canvas;
  const g = PerdePainter._ground;
  // Üst üste bulut katları.
  for (var k = 0; k < 3; k++) {
    final y = 300.0 - k * 95;
    final band = Path()..moveTo(0, y + 30);
    for (var x = 0.0; x <= 780; x += 20) {
      band.lineTo(x, y + math.sin(x / 40 + k + time * 0.3) * 6);
    }
    band
      ..lineTo(780, y + 30)
      ..close();
    canvas.drawPath(band, _ink(0.25 + k * 0.08));
  }
  canvas.drawRect(Rect.fromLTWH(0, g, 780, 50), _ink(1));
  // Kam, katlar, Hüma ve Sâye'nin yükselişi satır satır tasvirde
  // (perde_son.dart).
}
