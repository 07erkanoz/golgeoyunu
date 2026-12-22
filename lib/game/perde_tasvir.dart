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

void _fillRim(Canvas c, Path p, Color col, double a) {
  c.drawPath(p, _hide(col, a));
  c.drawPath(p, _rim(a));
}

/// Tasvir giriş/çıkışı: satırda yandan kayarak girer, satır biterken çıkar.
double _enter(double u, double k) => _span(u, k + 0.02, k + 0.3);
double _leave(double u, double k) => _span(u, k + 0.82, k + 1.0);

// ------------------------------------------------------------- Demirci

// ------------------------------------------------------------- Bozkurt

// ------------------------------------------------------- Ana iplik

/// Büyük Sâye: o bir gölgedir, kara kalır; elindeki kavanoz ışır.
void _tasvirSaye(
  Canvas canvas,
  Offset feet,
  double s,
  double time,
  double a, {
  double kneel = 0,
}) {
  if (a <= 0.01) return;
  _P._c = canvas;
  canvas.save();
  // Öteki tasvirler gibi çubukla sekip yatmaz: ayakları yere basar.
  canvas.translate(feet.dx, feet.dy);
  canvas.scale(s);
  _P._saye(_ink(a), _hole(a), time, kneel: kneel);
  canvas.restore();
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
      // Satır tasvirleri sahnenin kendisinde (_galataPerdesi, PerdePainter._kaf).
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
      // Kendi sahnesinde (perde_dugun.dart).
      break;
    case PerdeScene.ulgen || PerdeScene.gok:
      // Kendi sahnelerinde (perde_gokler.dart).
      break;
    case PerdeScene.yesilKubbe:
      // Kendi sahnesinde (perde_dugun.dart).
      break;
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
      // Kendi sahnesinde (perde_dugun.dart).
      break;
    default:
      break;
  }
}
