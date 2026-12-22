part of 'perde.dart';

// Türk motifleri: kilim, çini ve bozkır damgaları. Deriye oyulur, içinden
// kandilin ışığı geçer. Perde ile oyun aynı takımı kullanır.

/// - [koc]: koçboynuzu; yiğitlik, bereket (demirci, at, dev).
/// - [eli]: elibelinde; analık (Umay, hatunlar).
/// - [goz]: göz; nazara karşı (Albastı'dan korunma, köylüler).
/// - [yildiz]: Selçuklu yıldızı (taş işleri, bilgeler).
/// - [cinte]: çintemani; üç benek, iki dalga (padişah, güç).
/// - [cengel]: çengel; kötülüğü savar.
/// - [agac]: hayat ağacı (kam, Ötüken).
/// - [lale], [rumi]: saray ve tezhip (peri, usta).
/// - [su]: su yolu (Ak Ana, deniz).
/// - [kurt]: kurt izi (Gökbörü).
/// - [burgu]: bozkırın hayvan üslubu; omuz ve sağrı kıvrımı.
enum _Mo {
  koc,
  eli,
  goz,
  yildiz,
  cinte,
  cengel,
  agac,
  lale,
  rumi,
  su,
  kurt,
  burgu,
}

final _mYollar = <_Mo, (Path, Path)>{};

/// Motifin dolu ve çizgi yolları (20'lik kutuda); bir kez kurulur.
(Path, Path) _mYol(_Mo m) => _mYollar.putIfAbsent(m, () {
  final d = Path(), k = Path();
  void yol(List<(double, double)> l, {bool kapa = false, Path? b}) {
    final p = Path()..moveTo(l.first.$1, l.first.$2);
    for (final e in l.skip(1)) {
      p.lineTo(e.$1, e.$2);
    }
    if (kapa) p.close();
    (b ?? k).addPath(p, Offset.zero);
  }

  void baklava(double x, double y, double w, double h) =>
      yol([(x, y - h), (x + w, y), (x, y + h), (x - w, y)], kapa: true, b: d);

  switch (m) {
    case _Mo.koc:
      baklava(0, 0, 2.6, 2.6);
      for (final y in const [-1.0, 1.0]) {
        for (final x in const [-1.0, 1.0]) {
          yol([
            (x * 1.4, y * 3.2),
            (x * 1.4, y * 8.6),
            (x * 8.4, y * 8.6),
            (x * 8.4, y * 3.2),
            (x * 4.9, y * 3.2),
            (x * 4.9, y * 5.6),
          ]);
        }
      }
    case _Mo.eli:
      baklava(0, -7.8, 2.4, 2.4);
      yol(
        [
          (0, -4.6),
          (2.6, -1.6),
          (1.4, 1),
          (7.4, 9),
          (-7.4, 9),
          (-1.4, 1),
          (-2.6, -1.6),
        ],
        kapa: true,
        b: d,
      );
      for (final x in const [-1.0, 1.0]) {
        yol([(x * 2.4, -3), (x * 8, -3), (x * 8, 2.6), (x * 4.4, 2.6)]);
      }
    case _Mo.goz:
      yol([(0, -9), (9, 0), (0, 9), (-9, 0)], kapa: true);
      yol([(0, -5), (5, 0), (0, 5), (-5, 0)], kapa: true);
      baklava(0, 0, 2, 2);
    case _Mo.yildiz:
      yol([(-6.4, -6.4), (6.4, -6.4), (6.4, 6.4), (-6.4, 6.4)], kapa: true);
      yol([(0, -9), (9, 0), (0, 9), (-9, 0)], kapa: true);
      baklava(0, 0, 2.4, 2.4);
    case _Mo.cinte:
      for (final (x, y) in const [(0.0, -5.6), (-4.8, 1.6), (4.8, 1.6)]) {
        d.addPath(
          Path.combine(
            PathOperation.difference,
            Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: 3.5)),
            Path()..addOval(
              Rect.fromCircle(center: Offset(x + 0.9, y - 0.8), radius: 1.9),
            ),
          ),
          Offset.zero,
        );
      }
      k.addPath(
        Path()
          ..moveTo(-9, 8)
          ..quadraticBezierTo(-4.6, 4.8, 0, 7.6)
          ..quadraticBezierTo(4.6, 10.2, 9, 7),
        Offset.zero,
      );
    case _Mo.cengel:
      for (final x in const [-1.0, 1.0]) {
        yol([
          (0, 0),
          (x * 0.0, x * 8),
          (x * 7.6, x * 8),
          (x * 7.6, x * 2),
          (x * 4, x * 2),
        ]);
      }
    case _Mo.agac:
      yol([(0, 9.4), (0, -9)]);
      for (final (y, w) in const [(5.4, 7.6), (0.6, 6.0), (-4.2, 4.2)]) {
        yol([(-w, y - w * 0.7), (0, y), (w, y - w * 0.7)]);
      }
      baklava(0, -8.6, 1.9, 1.9);
    case _Mo.lale:
      d.addPath(
        Path()
          ..moveTo(0, 9)
          ..cubicTo(-8.6, 5, -7.4, -4, -6, -9)
          ..quadraticBezierTo(-3, -4, 0, -9.6)
          ..quadraticBezierTo(3, -4, 6, -9)
          ..cubicTo(7.4, -4, 8.6, 5, 0, 9)
          ..close(),
        Offset.zero,
      );
    case _Mo.rumi:
      d.addPath(
        Path()
          ..moveTo(-9, 7)
          ..cubicTo(-9, -6, 2, -11, 7, -6)
          ..cubicTo(10, -2, 6, 3, 2.4, 1)
          ..cubicTo(5, -1.4, 4, -4.4, 0.8, -3.8)
          ..cubicTo(-3, -3, -4, 3, 2, 5)
          ..cubicTo(-3, 6.6, -6, 5, -9, 7)
          ..close(),
        Offset.zero,
      );
    case _Mo.su:
      yol([(-10, 6), (-5, 6), (-5, -6), (3.4, -6), (3.4, 1.6), (-0.8, 1.6)]);
      yol([(3.4, 6), (10, 6)]);
    case _Mo.kurt:
      for (final x in const [-1.0, 1.0]) {
        yol([(x * 2, 9), (x * 2, 3), (x * 8, 3), (x * 8, -3)]);
        yol([(x * 2, -9), (x * 2, -3)]);
      }
      baklava(0, 0, 2.4, 2.4);
    case _Mo.burgu:
      // Hayvan üslubu: kalından inceye dönen kıvrım ve damla.
      final u = <Offset>[], v = <Offset>[];
      for (var i = 0; i <= 22; i++) {
        final t = i / 22;
        final q = -2.5 + 5.6 * t;
        final rr = 8.6 * (1 - t * 0.80);
        final w = 0.5 + 1.7 * math.sin(math.pi * (0.12 + 0.80 * (1 - t)));
        final n = Offset(math.cos(q), math.sin(q));
        u.add(n * (rr + w * 0.7));
        v.add(n * (rr - w * 0.7));
      }
      d.addPath(Path()..addPolygon([...u, ...v.reversed], true), Offset.zero);
      d.addPath(
        Path()
          ..moveTo(-6, -7)
          ..quadraticBezierTo(-12, -9, -14, -4)
          ..quadraticBezierTo(-10, -5, -7.6, -3)
          ..close(),
        Offset.zero,
      );
  }
  return (d, k);
});

/// Motif, [o] merkezli, yarı boyu [s]. [a] ışığı; [r] verilirse o renkle
/// (oyma yerine boya). [sil] gölge katmanında delik açar.
void _mCiz(
  Canvas c,
  _Mo m,
  Offset o,
  double s, {
  double a = 0.9,
  Color? r,
  double rot = 0,
  bool ters = false,
  bool sil = false,
}) {
  if (a <= 0.01) return;
  final (dolu, cizgi) = _mYol(m);
  final boya = Paint()..color = (r ?? _zIsik).withValues(alpha: a);
  if (sil) boya.blendMode = BlendMode.dstOut;
  c.save();
  c.translate(o.dx, o.dy);
  if (rot != 0) c.rotate(rot);
  c.scale(ters ? -s / 10 : s / 10, s / 10);
  c.drawPath(dolu, boya);
  c.drawPath(
    cizgi,
    boya
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.square,
  );
  c.restore();
}

/// Kilim kuşağı: [p]'den [q]'ya, [h] kalın; iki ince su, arasında motifler.
void _mKusak(
  Canvas c,
  Offset p,
  Offset q,
  double h,
  List<_Mo> dizi, {
  double a = 0.8,
  double ara = 1.25,
  bool sil = false,
  bool ray = true,
}) {
  final d = q - p;
  final b = d.distance;
  if (b < h) return;
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(math.atan2(d.dy, d.dx));
  if (ray) {
    final k = Paint()
      ..color = _zIsik.withValues(alpha: a * 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, h * 0.07);
    if (sil) k.blendMode = BlendMode.dstOut;
    for (final y in [-h / 2, h / 2]) {
      c.drawLine(Offset(0, y), Offset(b, y), k);
    }
  }
  final n = math.max(1, (b / (h * ara)).floor());
  for (var i = 0; i < n; i++) {
    _mCiz(
      c,
      dizi[i % dizi.length],
      Offset((i + 0.5) * b / n, 0),
      h * (ray ? 0.34 : 0.46),
      a: a,
      sil: sil,
    );
  }
  c.restore();
}

/// Zemine oyulan kuşak: toprağın sırtını [y] izler, [dy] aşağıda.
void _mZemin(
  Canvas c,
  double Function(double) y,
  List<_Mo> dizi, {
  double dy = 25,
  double h = 15,
  double a = 0.24,
  double x0 = -20,
  double x1 = 800,
}) {
  final k = _aOyma(a * 0.9, 1);
  for (final yy in [dy - h * 0.62, dy + h * 0.62]) {
    final p = Path()..moveTo(x0, y(x0) + yy);
    for (var x = x0; x <= x1; x += 12) {
      p.lineTo(x, y(x) + yy);
    }
    c.drawPath(p, k);
  }
  final ad = h * 1.55;
  var i = 0;
  for (var x = x0 + ad / 2; x < x1; x += ad, i++) {
    _mCiz(
      c,
      dizi[i % dizi.length],
      Offset(x, y(x) + dy),
      h * 0.42,
      a: a,
      rot: (y(x + 4) - y(x - 4)) / 8,
    );
    c.drawCircle(
      Offset(x + ad / 2, y(x + ad / 2) + dy),
      h * 0.07,
      Paint()..color = _zIsik.withValues(alpha: a),
    );
  }
}

/// O an çizilen perdenin zemin motifleri.
List<_Mo> _mTakim = const [_Mo.koc, _Mo.goz];
