part of 'perde.dart';

// Büyük, renkli tasvirler: Karagöz perdesindeki gibi arkadan ışık alan, yarı
// saydam boyalı deri; mürekkep kontur, deriye zımbalanmış ışık delikleri,
// eklem çivileri. Bölümün efsane kahramanı kendi satırında perdeyi doldurur;
// her perdenin sonunda ana iplik: Sâye ile Hüdhüd önde, Kandilci ustanın
// ışığını perdeden dışarı taşır.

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

// ------------------------------------------------------------ yardımcılar

/// Kahraman satırının görünürlüğü.
double _heroA(double u, double k) => _enter(u, k) * (1 - _leave(u, k));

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
