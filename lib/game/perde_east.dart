part of 'perde.dart';

// Doğu yolculuğunun perde sahneleri: tufan, taş tanrılar, kervan, periler,
// semâ ve son. Hepsi 780×400'lük sanal sahnede, zemin y=350.

typedef _P = PerdePainter;

Paint _ink(double a) => _P._inkPaint(a);
Paint _hole(double a) => _P._holePaint(a);
double _span(double u, double a, double b) => _P._span(u, a, b);
double _shown(double u, double a, double b, [double fade = 0.25]) =>
    _P._shown(u, a, b, fade);

// ----------------------------------------------------------------- tufan

// ------------------------------------------------------- Nemrut tanrıları

// ===================================================== Kaf → Ağrı → Nemrut
// İkinci perde (Ağrı, Tufan, Nemrut, gün doğumu) ve köprüleri: her satır
// kendi resmiyle. Aynı yerde geçen satırlar bir zemini paylaşır; yer
// değişince resimler satır sınırında birbirine geçer.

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
  if (smile > 0 && !ownArm) {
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

// ---------------------------------------------------- Perde 4: ayna, Ağrı

// ---------------------------------------------------------------- kervan

// Kar ve periler perdeleri (Kar Yolu, Palandöken, Çığ, Peri Bacaları,
// Derinkuyu): her satır kendi tasviriyle. Satırlar birbirine yumuşakça
// geçer ([_krL]); aynı kişi satırlar boyunca perdede kalır.

// ------------------------------------------------------ Kar Yolu (perde 8)

// ------------------------------------------------- Palandöken (perde 9)

// ------------------------------------------------------ Çığ (perde 10)

// ---------------------------------------------------------------- periler

// ------------------------------------------------------------------ semâ

// ------------------------------------------------------------------- son

/// Finalde kandilin sönüşü: perdenin ışığı (satır ilerleyişine göre).
double _endingLamp(double u) {
  if (u < 8.0) return 1;
  if (u < 8.6) return 1 - 0.88 * _P._ease((u - 8.0) / 0.6);
  if (u < 9.8) return 0.12;
  return 0.12 + 0.88 * _P._ease((u - 9.8) / 0.9);
}
