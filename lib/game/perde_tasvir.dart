part of 'perde.dart';

// Büyük, renkli tasvirler: Karagöz perdesindeki gibi arkadan ışık alan, yarı
// saydam boyalı deri; mürekkep kontur, deriye zımbalanmış ışık delikleri,
// eklem çivileri. Bölümün efsane kahramanı kendi satırında perdeyi doldurur;
// her perdenin sonunda ana iplik: Sâye ile Hüdhüd önde, Kandilci ustanın
// ışığını perdeden dışarı taşır.

/// Tasvir derisi: perdenin gölge dili (tek renk mürekkep). [c] yalnız
/// parçanın adını taşır; renk kullanılmaz.
Paint _hide(Color c, double a) => _ink(a);

/// Parçaların arası: deriye kesilmiş ince ışık çizgisi (Karagöz'deki
/// gibi ayrıntı ışıkla seçilir).
Paint _rim(double a) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.6
  ..strokeJoin = StrokeJoin.round
  ..color = PerdePainter._hole.withValues(alpha: 0.55 * a);

/// Deriye zımbalanmış süs: bir sıra ışık deliği.
void _punchRow(Canvas c, Offset a, Offset b, int n, double r, double alpha) {
  final p = _hole(0.75 * alpha);
  for (var i = 0; i < n; i++) {
    c.drawCircle(Offset.lerp(a, b, (i + 0.5) / n)!, r, p);
  }
}

/// Gül biçimli zımba süsü.
void _rosette(Canvas c, Offset at, double r, double alpha) {
  final p = _hole(0.8 * alpha);
  c.drawCircle(at, r * 0.35, p);
  for (var i = 0; i < 6; i++) {
    final ang = i * math.pi / 3;
    c.drawCircle(
      at + Offset(math.cos(ang), math.sin(ang)) * r * 0.75,
      r * 0.22,
      p,
    );
  }
}

/// Eklem çivisi.
void _rivet(Canvas c, Offset at, double alpha) {
  c.drawCircle(at, 3, _ink(alpha));
  c.drawCircle(at, 1.2, _hole(0.6 * alpha));
}

void _fillRim(Canvas c, Path p, Color col, double a) {
  c.drawPath(p, _hide(col, a));
  c.drawPath(p, _rim(a));
}

/// Kahraman sahnesinde manzara geri çekilir: perdenin bezi önüne ışık iner.
void _veil(Canvas canvas, double a) {
  if (a <= 0) return;
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, PerdePainter._vw, PerdePainter._vh),
    Paint()..color = const Color(0xFFE6A15A).withValues(alpha: 0.62 * a),
  );
}

/// Tasvir giriş/çıkışı: satırda yandan kayarak girer, satır biterken çıkar.
double _enter(double u, double k) => _span(u, k + 0.02, k + 0.3);
double _leave(double u, double k) => _span(u, k + 0.82, k + 1.0);

// ------------------------------------------------------------- Demirci

/// Demirci: keçe külahlı, sakallı, deri önlüklü; sağ eli çekici kaldırıp
/// örse indirir, örsün üstünde akkor demir, vuruşta kıvılcım. Ayaklar
/// [feet]'te, sağa bakar; boyu ~250 birim × [s].
void _tasvirDemirci(Canvas c, Offset feet, double s, double time, double a) {
  if (a <= 0) return;
  c.save();
  c.translate(feet.dx, feet.dy + math.sin(time * 1.6) * 1.5);
  c.scale(s);
  const indigo = Color(0xFF2E3E7A);
  const madder = Color(0xFF9A2E1E);
  const leather = Color(0xFF5A3A22);
  const skin = Color(0xFFE0B080);
  const green = Color(0xFF3A6A3A);
  // Örs ve akkor demir (önde, sağda).
  // Çekiç: iner, geri seker, ağır ağır kalkar, tepede bir an durur, hızla
  // vurur (eskiden vurduğu karede tepeye geri atlıyordu).
  final beat = (time * 0.9) % 1;
  double rise(double x) {
    final k = x.clamp(0.0, 1.0);
    return k * k * (3 - 2 * k);
  }

  final strike = beat < 0.1
      ? 1 - 0.14 * math.sin(beat / 0.1 * math.pi / 2)
      : beat < 0.68
      ? 0.86 * (1 - rise((beat - 0.1) / 0.58))
      : beat < 0.8
      ? 0.0
      : math.pow((beat - 0.8) / 0.2, 2.4).toDouble();
  final sparkT = beat / 0.2;
  _fillRim(
    c,
    Path()
      ..moveTo(70, -62)
      ..lineTo(150, -62)
      ..lineTo(140, -48)
      ..lineTo(122, -44)
      ..lineTo(124, 0)
      ..lineTo(96, 0)
      ..lineTo(98, -44)
      ..lineTo(80, -48)
      ..close(),
    const Color(0xFF2A2630),
    a,
  );
  c.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(96, -72, 40, 9),
      const Radius.circular(4),
    ),
    _hole(a),
  );
  if (sparkT < 1) {
    final sp = _hole(a * (1 - sparkT));
    for (var i = 0; i < 9; i++) {
      final ang = -math.pi / 2 + (i - 4) * 0.33;
      c.drawCircle(
        const Offset(116, -74) +
            Offset(math.cos(ang), math.sin(ang)) * (8 + 26 * sparkT),
        2.2,
        sp,
      );
    }
  }
  // Bacaklar: bol şalvar (çivit) ve sivri kızıl çarık.
  _fillRim(
    c,
    Path()
      ..moveTo(-34, -112)
      ..cubicTo(-46, -70, -40, -30, -30, -10)
      ..lineTo(-6, -10)
      ..lineTo(-2, -60)
      ..lineTo(4, -10)
      ..lineTo(28, -10)
      ..cubicTo(38, -40, 42, -80, 34, -112)
      ..close(),
    indigo,
    a,
  );
  for (final x in [-18.0, 16.0]) {
    _fillRim(
      c,
      Path()
        ..moveTo(x - 14, -10)
        ..lineTo(x + 12, -10)
        ..quadraticBezierTo(x + 26, -6, x + 24, 0)
        ..lineTo(x - 14, 0)
        ..close(),
      madder,
      a,
    );
  }
  // Gövde: kızıl kaftan, yeşil kuşak, deri önlük.
  final torso = Path()
    ..moveTo(-30, -196)
    ..cubicTo(-46, -180, -44, -140, -40, -108)
    ..lineTo(40, -108)
    ..cubicTo(44, -140, 46, -180, 30, -196)
    ..close();
  _fillRim(c, torso, madder, a);
  _fillRim(
    c,
    Path()..addRect(const Rect.fromLTRB(-41, -126, 41, -112)),
    green,
    a,
  );
  _fillRim(
    c,
    Path()
      ..moveTo(-6, -170)
      ..lineTo(26, -170)
      ..lineTo(36, -48)
      ..lineTo(-4, -48)
      ..close(),
    leather,
    a,
  );
  _punchRow(c, const Offset(-38, -112), const Offset(38, -112), 9, 1.8, a);
  _rosette(c, const Offset(-20, -160), 9, a);
  _punchRow(c, const Offset(2, -60), const Offset(32, -60), 5, 1.6, a);
  // Sol kol: maşayla demiri tutar.
  _fillRim(
    c,
    Path()
      ..moveTo(-28, -188)
      ..quadraticBezierTo(-50, -150, -10, -128)
      ..lineTo(40, -98)
      ..lineTo(44, -106)
      ..lineTo(-2, -138)
      ..quadraticBezierTo(-30, -156, -16, -184)
      ..close(),
    madder,
    a,
  );
  c.drawLine(
    const Offset(42, -102),
    const Offset(104, -70),
    _ink(a)..strokeWidth = 4,
  );
  // Baş: keçe külah, gür sakal, ışık deliği göz.
  _fillRim(
    c,
    Path()..addOval(
      Rect.fromCenter(center: const Offset(4, -222), width: 40, height: 46),
    ),
    skin,
    a,
  );
  _fillRim(
    c,
    Path()
      ..moveTo(-20, -214)
      ..quadraticBezierTo(-22, -176, 4, -168)
      ..quadraticBezierTo(30, -176, 28, -212)
      ..quadraticBezierTo(14, -200, 4, -202)
      ..quadraticBezierTo(-8, -200, -20, -214)
      ..close(),
    const Color(0xFF2A1A12),
    a,
  );
  _fillRim(
    c,
    Path()
      ..moveTo(-20, -232)
      ..quadraticBezierTo(-16, -276, 10, -280)
      ..quadraticBezierTo(30, -270, 26, -232)
      ..close(),
    madder,
    a,
  );
  _punchRow(c, const Offset(-18, -236), const Offset(24, -236), 6, 1.6, a);
  c.drawCircle(const Offset(14, -224), 2.6, _hole(a));
  _fillRim(
    c,
    Path()
      ..moveTo(22, -220)
      ..lineTo(32, -212)
      ..lineTo(22, -208)
      ..close(),
    skin,
    a,
  );
  // Sağ kol: omuz çivisinden çekici kaldırıp indirir.
  const sh = Offset(20, -186);
  final ang = -2.6 + strike * 1.9;
  c.save();
  c.translate(sh.dx, sh.dy);
  c.rotate(ang + math.pi / 2);
  _fillRim(
    c,
    Path()
      ..moveTo(-9, 0)
      ..lineTo(9, 0)
      ..lineTo(7, 62)
      ..lineTo(-7, 62)
      ..close(),
    madder,
    a,
  );
  c.drawLine(
    const Offset(0, 60),
    const Offset(0, 104),
    _ink(a)..strokeWidth = 5,
  );
  _fillRim(
    c,
    Path()
      ..addRect(Rect.fromCenter(center: Offset(0, 106), width: 30, height: 18)),
    const Color(0xFF2A2630),
    a,
  );
  c.restore();
  _rivet(c, sh, a);
  _rivet(c, const Offset(-22, -186), a);
  c.restore();
}

// ------------------------------------------------------------- Bozkurt

/// Bozkurt: gerçek bir kurt silueti (yürüyüş), yelesi ve sırtı zımba
/// süslü, gözü ışık deliği; yolu gösterir.
void _tasvirBozkurt(
  Canvas c,
  Offset feet,
  double height,
  double time,
  double a,
) {
  if (a <= 0) return;
  c.save();
  c.translate(feet.dx, feet.dy + math.sin(time * 1.4) * 1.2);
  c.scale(height / 100);
  c.drawPath(MythShapes.wolfWalk, _ink(a));
  // Sırt ve yele boyunca ince kesik süs, gövdede gül, gözde ışık.
  _punchRow(c, const Offset(-24, -74), const Offset(22, -78), 8, 0.9, a);
  _rosette(c, const Offset(-8, -58), 5, a);
  c.drawCircle(const Offset(50.5, -80), 1.8, _hole(a));
  c.restore();
}

// ------------------------------------------------------- Ana iplik

/// Büyük Sâye: o bir gölgedir, kara kalır; elindeki kavanoz ışır.
void _tasvirSaye(Canvas canvas, Offset feet, double s, double time, double a) {
  if (a <= 0) return;
  _P._c = canvas;
  _P._puppet(
    canvas,
    feet,
    time,
    0.3,
    a,
    (ink, hole) {
      _P._saye(ink, hole, time);
    },
    scale: s,
    rod: false,
  );
}

/// Renkli Hüdhüd: safran tepelik, pembe-kızıl gövde, alaca kanat.
void _tasvirHudhud(Canvas c, Offset at, double s, double time, double a) {
  if (a <= 0) return;
  c.save();
  c.translate(at.dx, at.dy + math.sin(time * 2.2) * 3);
  c.scale(s);
  const body = Color(0xFFC8784A);
  const crest = Color(0xFFE0A030);
  // Kanatlar: geniş, yuvarlak uçlu, kara-ak alaca (Hüdhüd'ün kanadı).
  // Uzaktaki kanat gövdenin ardında, yakındaki önünde; ikisi birlikte
  // çırpar (uzaktaki biraz gecikmeli).
  final flap = math.sin(time * 9);
  // Uzun, yuvarlak uçlu kanat: omuzdan geriye ve yukarı.
  Path wingPath() => Path()
    ..moveTo(2, -4)
    ..cubicTo(-14, -22, -38, -40, -60, -40)
    ..cubicTo(-68, -40, -68, -32, -60, -28)
    ..cubicTo(-40, -18, -20, -4, -2, 4)
    ..close();
  void wing(double angle, double tone) {
    c.save();
    c.rotate(angle);
    final path = wingPath();
    _fillRim(
      c,
      path,
      Color.lerp(const Color(0xFF2A2420), const Color(0xFF14100E), tone)!,
      a,
    );
    // Ak bantlar: kanadı enine kesen ince alaca çizgiler.
    c.save();
    c.clipPath(path);
    final band = _hole(0.6 * a)..strokeWidth = 1.8;
    for (var i = 0; i < 4; i++) {
      final x = -22.0 - i * 10;
      c.drawLine(Offset(x + 10, -46), Offset(x - 2, 0), band);
    }
    c.restore();
    c.restore();
  }

  // Uzaktaki kanat: gövdenin ardında, biraz gecikmeli.
  wing(0.15 + math.sin(time * 9 - 0.7) * 0.4, 1);
  _fillRim(
    c,
    Path()
      ..addOval(Rect.fromCenter(center: Offset.zero, width: 40, height: 22)),
    body,
    a,
  );
  // Kuyruk.
  _fillRim(
    c,
    Path()
      ..moveTo(-18, -2)
      ..lineTo(-40, 4)
      ..lineTo(-38, 10)
      ..lineTo(-16, 4)
      ..close(),
    const Color(0xFF2A2420),
    a,
  );
  // Yakındaki kanat: gövdenin önünde, yukarı çırpar.
  wing(0.05 + flap * 0.45, 0);
  // Baş, uzun ince gaga, yelpaze tepelik.
  _fillRim(
    c,
    Path()..addOval(
      Rect.fromCenter(center: const Offset(20, -8), width: 16, height: 14),
    ),
    body,
    a,
  );
  c.drawLine(
    const Offset(27, -8),
    const Offset(48, -2),
    _ink(a)..strokeWidth = 2,
  );
  // Yelpaze tepelik: safran tüyler, uçları kara.
  final fan = Path()..moveTo(17, -13);
  for (var i = 0; i <= 6; i++) {
    final ang = -2.5 + i * 0.32;
    fan.lineTo(17 + math.cos(ang) * 20, -13 + math.sin(ang) * 20);
  }
  fan.close();
  _fillRim(c, fan, crest, a);
  for (var i = 0; i <= 6; i++) {
    final ang = -2.5 + i * 0.32;
    c.drawCircle(
      Offset(17 + math.cos(ang) * 19, -13 + math.sin(ang) * 19),
      2.6,
      _ink(a),
    );
  }
  c.drawCircle(const Offset(23, -10), 1.6, _hole(a));
  c.restore();
}

// ------------------------------------------------------------ yardımcılar

/// Kahraman satırının görünürlüğü.
double _heroA(double u, double k) => _enter(u, k) * (1 - _leave(u, k));

/// Gerçek bir siluetten tasvir: mürekkep deri, isteğe bağlı göz deliği ve
/// göğüste zımba süsü. [h] piksel boy, ayaklar [feet]'te.
void _cut(
  Canvas c,
  Path shape,
  Offset feet,
  double h,
  double a, {
  bool flip = false,
  double rot = 0,
  Offset? eye,
  bool deco = true,
}) {
  if (a <= 0) return;
  final s = h / 100;
  c.save();
  c.translate(feet.dx, feet.dy);
  c.rotate(rot);
  c.scale(flip ? -s : s, s);
  c.drawPath(shape, _ink(a));
  if (eye != null) c.drawCircle(eye, 2.6 / s, _hole(a));
  if (deco) {
    _rosette(c, const Offset(1, -58), 6 / s, a);
    _punchRow(c, const Offset(-8, -46), const Offset(9, -46), 5, 1.4 / s, a);
  }
  c.restore();
}

/// Kanat çifti (Hezarfen, peri, melek): omuz noktasından açılır.
void _wings(Canvas c, Offset at, double size, double spread, double a) {
  for (final side in [-1.0, 1.0]) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(side * size / 60, size / 60);
    c.rotate(-0.2 - spread);
    c.drawPath(MythFigures.wingSilhouette, _ink(a));
    c.restore();
  }
}

/// Ejder: dağ gibi kıvrılan, sırtı dikenli, boynuzlu gövde; uyurken gözü
/// kapalı çizgi, uyanınca ışık deliği ve ağzından kar soluğu.
void _ejder(
  Canvas c,
  Offset head,
  double s,
  double time,
  double a, {
  bool awake = false,
  int dir = 1,
}) {
  if (a <= 0) return;
  c.save();
  c.translate(head.dx, head.dy);
  c.scale(dir * s, s);
  final ink = _ink(a);
  // Gövde: başın ardından dalga dalga geriye kıvrılır.
  final body = <Offset>[];
  for (var i = 0; i <= 24; i++) {
    final t = i / 24;
    body.add(
      Offset(
        -30 - t * 260,
        10 + math.sin(t * math.pi * 2.4 + time * 0.8) * 24 + t * 30,
      ),
    );
  }
  for (var i = 0; i < body.length; i++) {
    final r = 22 - i * 0.7;
    c.drawCircle(body[i], math.max(5, r), ink);
    if (i.isEven && i > 1) {
      // Sırt dikeni.
      c.drawPath(
        Path()
          ..moveTo(body[i].dx - 6, body[i].dy - r + 2)
          ..lineTo(body[i].dx, body[i].dy - r - 14)
          ..lineTo(body[i].dx + 6, body[i].dy - r + 2)
          ..close(),
        ink,
      );
    }
  }
  // Baş: uzun çene, boynuzlar.
  final jaw = awake ? 0.35 + 0.1 * math.sin(time * 4) : 0.05;
  c.drawPath(
    Path()
      ..moveTo(-34, -14)
      ..quadraticBezierTo(0, -30, 46, -10)
      ..lineTo(40, 0)
      ..lineTo(-30, 8)
      ..close(),
    ink,
  );
  c.save();
  c.translate(-20, 4);
  c.rotate(jaw);
  c.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(60, 2)
      ..lineTo(54, 12)
      ..lineTo(0, 14)
      ..close(),
    ink,
  );
  c.restore();
  for (final (bx, tx, ty) in [(-22.0, -50.0, -54.0), (-12.0, -30.0, -58.0)]) {
    c.drawPath(
      Path()
        ..moveTo(bx - 5, -18)
        ..quadraticBezierTo(bx - 4, -40, tx, ty)
        ..quadraticBezierTo(bx + 4, -34, bx + 6, -18)
        ..close(),
      ink,
    );
  }
  if (awake) {
    c.drawCircle(const Offset(10, -14), 4, _hole(a));
    // Soluk: karla dolu ışık zerreleri.
    final p = _hole(0.7 * a);
    for (var i = 0; i < 14; i++) {
      final k = ((time * 0.8 + i / 14) % 1);
      c.drawCircle(
        Offset(60 + k * 160, 6 + math.sin(i * 2.1) * k * 40),
        2 + k * 3,
        p,
      );
    }
  } else {
    c.drawLine(
      const Offset(4, -14),
      const Offset(16, -12),
      _hole(0.7 * a)..strokeWidth = 2,
    );
  }
  c.restore();
}

/// Kavuklu, uzun cüppeli bir insan tasviri (derviş, Mevlânâ): siluetin
/// üstüne uzun sikke.
void _dervish(Canvas c, Offset feet, double h, double a, {bool flip = false}) =>
    _person(c, feet, h, a, _dervishLook, flip: flip);

// ---------------------------------------------------------- kahramanlar

/// Bölüm perdelerinin kahraman satırları ve ana iplik.
void _heroOverlay(Canvas canvas, PerdeScene scene, double time, double u) {
  _P._c = canvas;
  switch (scene) {
    // Erlik'in katı ve Ak Ana'nın Denizi kahramanlarını kendi sahnelerinde
    // çizer (perde_yeralti.dart).
    case PerdeScene.erlik || PerdeScene.akAna:
      break;
    case PerdeScene.galata || PerdeScene.skyroad || PerdeScene.kaf:
      // Satır tasvirleri sahnenin kendisinde (PerdePainter._galata, _kaf).
      break;
    case PerdeScene.mirror:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.flood:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.gods:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.dawn:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.caravan:
      // Kar Yolu satır satır kendi sahnesinde (perde_east.dart: _krCaravan).
      break;
    case PerdeScene.dragons:
      // Palandöken satır satır kendi sahnesinde (perde_east.dart).
      break;
    case PerdeScene.avalanche:
      // Çığ satır satır kendi sahnesinde (perde_east.dart: _krAvalanche).
      break;
    case PerdeScene.fairies || PerdeScene.underground:
      // Peri Bacaları ve Derinkuyu satır satır kendi sahnelerinde
      // (perde_east.dart: _fairiesScene).
      break;
    case PerdeScene.sema:
      _semaLines(canvas, time, u);
    case PerdeScene.ulgen:
      _ulgenLines(canvas, time, u);
    case PerdeScene.yesilKubbe:
      _kubbeLines(canvas, time, u);
    case PerdeScene.gok:
      _gokLines(canvas, time, u);
    case PerdeScene.prologue ||
        PerdeScene.ergenekon ||
        PerdeScene.otuken ||
        PerdeScene.epilogue:
      // Önsöz ve son kendi tasvirleriyle; Ergenekon ve Ötüken sahnenin
      // içinde.
      break;
  }
}

// ------------------------------------------------------------- Yerebatan

/// Güvercin: yuvarlak gövde, küçük baş, yelpaze kuyruk, kalkık kanatlar.
void _dove(
  Canvas c,
  Offset at,
  double s,
  double time,
  double a, {
  bool flip = false,
}) {
  if (a <= 0) return;
  final ink = _ink(a);
  c.save();
  c.translate(at.dx, at.dy);
  c.scale(flip ? -s : s, s);
  c.drawOval(Rect.fromCenter(center: Offset.zero, width: 34, height: 18), ink);
  c.drawCircle(const Offset(16, -7), 7, ink);
  c.drawPath(
    Path()
      ..moveTo(22, -7)
      ..lineTo(29, -5)
      ..lineTo(22, -3)
      ..close(),
    ink,
  );
  c.drawPath(
    Path()
      ..moveTo(-14, -2)
      ..lineTo(-30, -9)
      ..lineTo(-32, 4)
      ..lineTo(-14, 4)
      ..close(),
    ink,
  );
  final flap = math.sin(time * 10) * 0.5;
  c.save();
  c.rotate(-0.3 + flap);
  c.drawPath(
    Path()
      ..moveTo(-6, -4)
      ..quadraticBezierTo(-10, -34, 8, -40)
      ..quadraticBezierTo(4, -20, 6, -4)
      ..close(),
    ink,
  );
  c.restore();
  c.drawCircle(const Offset(18, -8), 1.4, _hole(a));
  c.restore();
}

/// Kavuklu sultan: siluetin üstüne iri, yuvarlak kavuk.
void _sultan(Canvas c, Offset feet, double h, double a, {bool flip = false}) =>
    _person(c, feet, h, a, _sultanLook, flip: flip);

/// Yelkenli: sürgün gemisi.
void _ship(Canvas c, Offset at, double s, double a) {
  final ink = _ink(a);
  c.save();
  c.translate(at.dx, at.dy);
  c.scale(s);
  c.drawPath(
    Path()
      ..moveTo(-50, 0)
      ..lineTo(50, 0)
      ..lineTo(36, 16)
      ..lineTo(-38, 16)
      ..close(),
    ink,
  );
  c.drawLine(const Offset(0, 0), const Offset(0, -70), ink..strokeWidth = 3);
  c.drawPath(
    Path()
      ..moveTo(4, -66)
      ..quadraticBezierTo(40, -40, 4, -8)
      ..close(),
    ink,
  );
  _punchRow(c, const Offset(-40, 8), const Offset(30, 8), 6, 2, a);
  c.restore();
}

/// Boş kalan satırlar: her satır kendi tasviriyle; son perde baştan sona.
void _heroExtra(Canvas canvas, PerdeScene scene, double time, double u) {
  _P._c = canvas;
  switch (scene) {
    case PerdeScene.mirror:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.flood:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.gods:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.dawn:
      // Satır satır resimleri sahnenin içinde (perde_east.dart).
      break;
    case PerdeScene.epilogue:
      _epilogueStage(canvas, time, u);
    default:
      break;
  }
}

/// Son perde: her satır kendi sahnesiyle. Yakın tasvirler (1-7, 10, 12, 14)
/// kubbenin tepesinde geçer; ardındaki geniş manzara örtülür.
void _epilogueStage(Canvas c, double time, double u) {
  const g = PerdePainter._ground;
  void stage(
    double k,
    void Function(double a) draw, {
    double veil = 0.8,
    int cover = 1,
  }) {
    final a = _heroA(u, k);
    if (a <= 0) return;
    for (var i = 0; i < cover; i++) {
      _veil(c, a * veil);
    }
    _P._c = c;
    draw(a);
  }

  // Kandilcilerin halkası: fenerlerini ustanın kandiline tutarlar.
  void ring(double a) {
    _kandilciFig(c, const Offset(122, g + 12), 0.95, time, a, lift: -14);
    _kandilciFig(
      c,
      const Offset(232, g + 12),
      1.0,
      time,
      a,
      lift: -24,
      seed: 0.5,
    );
    _kandilciFig(
      c,
      const Offset(548, g + 12),
      1.0,
      time,
      a,
      flip: true,
      lift: -24,
      seed: 1,
    );
    _kandilciFig(
      c,
      const Offset(658, g + 12),
      0.95,
      time,
      a,
      flip: true,
      lift: -14,
      seed: 1.5,
    );
  }

  double flick() => 0.12 * math.sin(time * 9) * math.sin(time * 5.3);
  const mFeet = Offset(390, g + 12);
  const ms = 0.72;

  // 0: Yeşil Kubbe'nin tepesinde, karın altında küçük bir kandil; Sâye son
  // basamağı çıkar.
  stage(0, (a) {
    _snowfall(c, time, a);
    _greenDome(c, 390, a, scale: 1.05);
    _lampGlow(c, const Offset(380, 66), 3.5, a, flick: 2 * flick());
    final t = _span(u, 0.08, 0.75);
    final p = Offset.lerp(const Offset(436, 178), const Offset(404, 96), t)!;
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(-0.32 * (1 - _span(u, 0.7, 0.8)));
    c.scale(-1, 1);
    _tasvirSaye(c, Offset.zero, 0.42, time, a);
    c.restore();
  }, veil: 1);
  // 1: Usta yaşlanmış, küçülmüş, omzunda kar; Kandilciler halka olmuş.
  stage(
    1,
    (a) {
      _endTop(c, time, a);
      ring(a);
      _masterFig(c, mFeet, ms, time, a, lamp: true, snow: 0.85);
      _lampGlow(c, _masterHand(mFeet, ms), 4.5, a, flick: flick());
    },
    veil: 1,
    cover: 3,
  );
  // 2: Usta başını kaldırır: "Geldin."
  stage(
    2,
    (a) {
      _endTop(c, time, a);
      ring(a);
      _masterFig(c, mFeet, ms, time, a, flip: true, lamp: true, snow: 0.85);
      _lampGlow(c, _masterHand(mFeet, ms, flip: true), 4.5, a, flick: flick());
      _tasvirSaye(c, const Offset(62, g + 12), 1.25, time, a);
    },
    veil: 1,
    cover: 3,
  );
  // 3: Sâye halkayı yarar, ustasının dizlerinin dibine çöker; Kandilcilerin
  // karda gölgesi yok.
  stage(
    3,
    (a) {
      _endTop(c, time, a);
      ring(a);
      _masterFig(c, mFeet, ms, time, a, flip: true, lamp: true, snow: 0.85);
      _lampGlow(c, _masterHand(mFeet, ms, flip: true), 4.5, a, flick: flick());
      final run = _span(u, 3.05, 3.55);
      final x = 62 + run * (338 - 62);
      _sayeKneel(c, Offset(x, g + 12), 1.2, time, a, kneel: _span(u, 3.5, 3.7));
    },
    veil: 1,
    cover: 3,
  );
  // Usta ile Sâye yakından (4-7): halka geride soluk.
  const near = Offset(460, g + 12);
  const ns = 0.85;
  const sFeet = Offset(350, g + 12);
  const ss = 1.5;
  void closeSet(double a) {
    _snowfall(c, time, a);
    // Alem ustanın ardında kalır (aralarında direk durmasın).
    _domeTip(c, const Offset(460, g + 12), a, w: 300, finial: 232);
    _kandilciFig(c, const Offset(100, g + 12), 0.9, time, 0.4 * a);
    _kandilciFig(c, const Offset(700, g + 12), 0.9, time, 0.4 * a, flip: true);
  }

  // 4: "Güneşi yalnız kendilerine istediler; güneş kırıldı."
  stage(
    4,
    (a) {
      closeSet(a);
      c.drawCircle(const Offset(640, 72), 28, _hole(0.6 * a));
      for (final (p, q) in [
        (const Offset(624, 46), const Offset(644, 74)),
        (const Offset(644, 74), const Offset(632, 100)),
        (const Offset(644, 74), const Offset(670, 82)),
      ]) {
        c.drawLine(p, q, _stroke(_ink(0.8 * a), 2.5));
      }
      _masterFig(c, near, ns, time, a, flip: true, lamp: true, snow: 0.85);
      _lampGlow(c, _masterHand(near, ns, flip: true), 5, a, flick: flick());
      _sayeKneel(c, sFeet, ss, time, a);
    },
    veil: 1,
    cover: 3,
  );
  // 5: "Bu gece ışık ölmez. Yalnızca kavuşur." Sâye doğrulur.
  stage(
    5,
    (a) {
      closeSet(a);
      _masterFig(c, near, ns, time, a, flip: true, lamp: true, snow: 0.85);
      _lampGlow(
        c,
        _masterHand(near, ns, flip: true),
        5 + 2 * _span(u, 5.1, 5.6),
        a,
        flick: flick(),
      );
      _sayeKneel(c, sFeet, ss, time, a, kneel: 1 - _span(u, 5.25, 5.7));
    },
    veil: 1,
    cover: 3,
  );
  // 6: Ney sesi; usta eğilir, kandili Sâye'nin avuçlarına bırakır.
  stage(
    6,
    (a) {
      closeSet(a);
      for (var i = 0; i < 3; i++) {
        final k = (time * 0.3 + i / 3) % 1;
        final y = 380 - k * 220;
        c.drawPath(
          Path()
            ..moveTo(30 + i * 30.0, y)
            ..quadraticBezierTo(60 + i * 30.0, y - 20, 50 + i * 30.0, y - 44),
          _stroke(_hole(0.45 * a * (1 - k)), 2),
        );
      }
      final bend = 0.22 * _span(u, 6.05, 6.45);
      _masterFig(
        c,
        near,
        ns,
        time,
        a,
        flip: true,
        bend: bend,
        lamp: true,
        snow: 0.85,
      );
      final from = _masterHand(near, ns, flip: true, bend: bend);
      final to = _sayeHand(sFeet, ss);
      final k = _span(u, 6.35, 6.8);
      _tasvirSaye(c, sFeet, ss, time, a);
      _lampGlow(c, Offset.lerp(from, to, k)!, 6, a, flick: flick());
    },
    veil: 1,
    cover: 3,
  );
  // 7: Usta alnını Sâye'nin alnına dayar: "Sen benim duamdın."
  stage(
    7,
    (a) {
      closeSet(a);
      final k = _span(u, 7.05, 7.45);
      final feet = Offset.lerp(near, const Offset(443, g + 28), k)!;
      final bend = 0.22 + 0.23 * k;
      c.save();
      c.clipRect(const Rect.fromLTWH(0, 0, 780, g + 14));
      _masterFig(c, feet, ns, time, a, flip: true, bend: bend, snow: 0.85);
      c.restore();
      _tasvirSaye(c, sFeet, ss, time, a);
      _lampGlow(c, _sayeHand(sFeet, ss), 6, a, flick: flick());
    },
    veil: 1,
    cover: 3,
  );
  // 10: Sâye'nin avuçlarında, kendi içinden bir ışık doğar.
  stage(
    10,
    (a) {
      _endTop(c, time, a);
      const feet = Offset(300, g + 12);
      _tasvirSaye(c, feet, 2.2, time, a);
      final grow = _span(u, 10.1, 10.9);
      final at = _sayeHand(feet, 2.2);
      _lampGlow(c, at, 5 + 18 * grow, a);
      for (var i = 0; i < 12; i++) {
        final ang = i / 12 * math.pi * 2 + time * 0.3;
        c.drawLine(
          at + Offset(math.cos(ang), math.sin(ang)) * (30 + 40 * grow),
          at + Offset(math.cos(ang), math.sin(ang)) * (44 + 70 * grow),
          _stroke(_hole(0.5 * a * grow), 2),
        );
      }
    },
    veil: 1,
    cover: 3,
  );
  // 11: Işık göğe yükselir; Kandilciler gölgelerine bakıp ağlar.
  stage(11, (a) {
    final rise = _span(u, 11.05, 11.9);
    c.drawCircle(Offset(390, g - 120 - rise * 200), 40, _hole(0.8 * a));
    for (var i = 0; i < 4; i++) {
      _person(c, Offset(150 + i * 160.0, g + 12), 150, a, _kandilci, rot: 0.35);
      c.drawRect(Rect.fromLTWH(150 + i * 160.0, g + 10, 80, 6), _ink(a * 0.5));
    }
  });
  // 12: Hüdhüd sözünü tutar, Sâye'nin omzuna konar.
  stage(
    12,
    (a) {
      _endTop(c, time, a);
      const feet = Offset(330, g + 12);
      _tasvirSaye(c, feet, 2.0, time, a);
      final k = _span(u, 12.05, 12.45);
      // Omzuna konar: başının ardında, atkısının üstünde.
      final perch = feet + const Offset(-30, -112);
      final p =
          Offset.lerp(const Offset(730, 70), perch, k)! -
          Offset(0, math.sin(k * math.pi) * 40);
      _tasvirHudhud(c, p, 0.6, time, a);
    },
    veil: 1,
    cover: 3,
  );
  // 13: Önünde bir yol uzanır.
  stage(13, (a) {
    _endRoad(c, a);
    _tasvirSaye(c, const Offset(300, g + 12), 2.2, time, a);
  }, veil: 0.5);
  // 14: "Yürü, Sâye." Omzunda Hüdhüd, yolu yürür.
  stage(14, (a) {
    _endRoad(c, a);
    final t = 0.25 + 0.6 * _span(u, 14.05, 14.95);
    final p = _endRoadAt(t);
    final s = 2.2 * (1 - 0.62 * t);
    _tasvirSaye(c, p, s, time, a);
    _tasvirHudhud(c, p + Offset(-15 * s, -56 * s), 0.3 * s, time, a);
  }, veil: 0.4);
}
