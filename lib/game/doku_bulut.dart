// Göğün katlarında basılan yer: kara toprak parçası değil, sıkışmış bulut.
// Üstü yumuşak tepecikler, altı pamuk gibi sarkar; ot ve kök yoktur.
import 'dart:math' as math;
import 'dart:ui';

import 'level.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

void paintBulutTile(Canvas c, Level lv, int col, int row, double x, double y) {
  const t = kTile;
  final ust = row > 0 && !lv.solid(col, row - 1);
  final alt = !lv.solid(col, row + 1);
  var derin = 0;
  while (derin < 4 && row - derin - 1 >= 0 && lv.solid(col, row - derin - 1)) {
    derin++;
  }
  // Gövde: üstte açık, içe doğru lacivert gölge.
  c.drawRect(
    Rect.fromLTWH(x - 0.5, y - 0.5, t + 1, t + 1),
    Paint()
      ..color = Color.lerp(
        const Color(0xFF4C587C),
        const Color(0xFF1B2138),
        (derin / 3).clamp(0.0, 1.0),
      )!,
  );
  final i = col * 31 + row * 7;
  // İçerideki kıvrımlar.
  c.drawArc(
    Rect.fromCenter(
      center: Offset(x + t * (0.3 + 0.4 * _hash(i, 1)), y + t * 0.6),
      width: 20,
      height: 13,
    ),
    math.pi * 1.05,
    math.pi * 0.8,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFF8E9CC4).withValues(alpha: 0.24),
  );
  if (alt) {
    // Sarkan pamuk: alt kenar.
    for (var k = 0; k < 3; k++) {
      final r = 8 + 7 * _hash(i + k, 2);
      c.drawCircle(
        Offset(x + 5 + k * 11, y + t - 3 + 3 * _hash(i + k, 3)),
        r,
        Paint()..color = const Color(0xFF2A3250),
      );
    }
    for (var k = 0; k < 2; k++) {
      c.drawArc(
        Rect.fromCircle(center: Offset(x + 9 + k * 15, y + t - 1), radius: 9),
        0.3,
        2.3,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = const Color(0xFF8E9CC4).withValues(alpha: 0.3),
      );
    }
  }
  if (ust) {
    // Basılan üst: yumuşak tepecikler (basılan çizgi y'dedir).
    for (var k = 0; k < 4; k++) {
      final r = 7 + 4.5 * _hash(i + k, 4);
      final o = Offset(x + 3 + k * 9, y + r - 2.6);
      c.drawCircle(o, r, Paint()..color = const Color(0xFF7E8CB4));
      c.drawCircle(
        o + const Offset(-1.2, -1.4),
        r * 0.72,
        Paint()..color = const Color(0xFFA6B2D2).withValues(alpha: 0.55),
      );
    }
    c.drawRect(
      Rect.fromLTWH(x - 0.5, y + 9, t + 1, 9),
      Paint()
        ..shader = Gradient.linear(Offset(0, y + 9), Offset(0, y + 18), const [
          Color(0x887E8CB4),
          Color(0x007E8CB4),
        ]),
    );
  }
}
