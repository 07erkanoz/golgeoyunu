part of 'perde.dart';

// Ötüken, Ak Ana'nın Denizi, Erlik'in Katı ve Ergenekon perdelerinin
// tasvirleri: oturan kişi, davullu kam, Karabasan, kara kaz, ak kanatlı
// Umay, başını kaldıran at, kafes, yeraltının soğuk bezi, ihtiyar demirci.

/// Karabasan: uyuyanın göğsüne çöken kara ağırlık. Dalgalanan bir kütle,
/// [dir] yönüne uzanan kolları, açılıp kapanan ışık gözleri. [scatter]
/// 0-1 ışıkta parçalanıp dağılır.
void _karabasan(
  Canvas c,
  Offset center,
  double r,
  double a,
  double time, {
  double dir = 1,
  double reach = 1,
  double scatter = 0,
}) {
  if (a <= 0) return;
  final k = r / 62;
  if (scatter > 0) {
    final n = 16;
    for (var i = 0; i < n; i++) {
      final ang = i / n * math.pi * 2 + i * 0.3;
      final d = (20 + scatter * 170) * k;
      c.drawCircle(
        center + Offset(math.cos(ang) * d, math.sin(ang) * d * 0.6),
        (18 - 12 * scatter) * k,
        _ink(a * (1 - scatter)),
      );
    }
    if (scatter >= 1) return;
  }
  final body = a * (1 - scatter);
  final blob = Path();
  for (var i = 0; i <= 20; i++) {
    final t = i / 20 * math.pi * 2;
    final rr = (62 + 12 * math.sin(time * 3 + i * 1.7)) * k * (1 - scatter);
    final p = center + Offset(math.cos(t) * rr * 1.2, math.sin(t) * rr * 0.75);
    i == 0 ? blob.moveTo(p.dx, p.dy) : blob.lineTo(p.dx, p.dy);
  }
  c.drawPath(blob..close(), _ink(body));
  final arm = _stroke(_ink(body), 7 * k);
  for (var i = 0; i < 4; i++) {
    arm.strokeWidth = (7.0 - i) * k;
    final rch = (70 + 20 * math.sin(time * 2.4 + i)) * k * reach;
    final o = center + Offset(dir * 50 * k, (-30 + i * 18) * k);
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy)
        ..quadraticBezierTo(
          o.dx + dir * rch * 0.5,
          o.dy - 20 * k + i * 2 * k,
          o.dx + dir * rch,
          o.dy + (10 - i * 4) * k,
        ),
      arm,
    );
  }
  // Göz kırpma: kapanıp açılır.
  final bt = (time % 4) / 0.28;
  final blink = bt < 1 ? 1 - 0.85 * math.sin(math.pi * bt) : 1.0;
  for (final dx in [-14.0, 14.0]) {
    c.drawOval(
      Rect.fromCenter(
        center: center + Offset((dx + 20 * dir) * k, -16 * k),
        width: 14 * k,
        height: 6 * blink * k,
      ),
      _hole(body),
    );
  }
}

// ---------------------------------------------------------------- Ötüken

// ---------------------------------------------------- Ak Ana'nın Denizi

// ---------------------------------------------------------- Erlik'in Katı

// --------------------------------------------------------------- Ergenekon
