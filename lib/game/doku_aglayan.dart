// Yerebatan'ın Ağlayan Sütunu: gövdesi budanmış dalları andıran, içlerine
// damla (tavus gözü) oyulmuş sütun. Hep ıslaktır; damlaları suya düşer.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'baski.dart';
import 'golge_game.dart';
import 'level.dart';

class AglayanSutun extends PositionComponent with HasGameReference<GolgeGame> {
  AglayanSutun(int col, int row)
    : super(
        position: Vector2((col + 0.5) * kTile, (row + 1) * kTile.toDouble()),
        priority: 1,
      );

  static const double boy = 372, yari = 30;
  static final _govde = Baski(
    const Rect.fromLTRB(-62, -boy - 40, 62, 6),
    _ciz,
  );
  double _t = 0, _yakin = 0;

  @override
  void update(double dt) {
    _t += dt;
    final p = game.player;
    final yakin = p != null && (p.center.x - position.x).abs() < 170;
    _yakin = (_yakin + (yakin ? dt : -dt) * 0.8).clamp(0.0, 1.0);
    if (yakin && (_t % 2.6) < dt) {
      GameAudio.instance.play('drip', volume: 0.35, minGapMs: 1500);
    }
  }

  static void _ciz(Canvas c) {
    const kut = Rect.fromLTRB(-yari, -boy + 26, yari, -20);
    c.drawRect(
      kut,
      Paint()
        ..shader = Gradient.linear(kut.centerLeft, kut.centerRight, const [
          Color(0xFF2A150C),
          Color(0xFF8A5230),
          Color(0xFF5A321E),
          Color(0xFF1C0D08),
        ], const [0, 0.34, 0.68, 1]),
    );
    c.save();
    c.clipRect(kut);
    // Aşağıdan yukarı kıvrılan budaklar; her birinde bir damla göz.
    final koyu = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xFF1A0C07);
    final isik = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x88F0B070);
    for (var r = 0; r < 12; r++) {
      for (var k = -2; k <= 2; k++) {
        final y = -34.0 - r * 28 - (k.isOdd ? 14 : 0);
        final u = k * 15.0 + (r.isEven ? 0 : 3);
        final x = yari * math.sin(u / yari * 1.05);
        final en = 7.4 * math.cos(u / yari * 0.95).clamp(0.3, 1.0);
        final damla = Path()
          ..moveTo(x, y - 13)
          ..cubicTo(x + en * 0.7, y - 5, x + en, y, x + en, y + 4)
          ..cubicTo(x + en, y + 12, x - en, y + 12, x - en, y + 4)
          ..cubicTo(x - en, y, x - en * 0.7, y - 5, x, y - 13)
          ..close();
        c
          ..drawPath(damla, Paint()..color = const Color(0x40200E07))
          ..drawPath(damla.shift(const Offset(-0.8, -0.8)), isik)
          ..drawPath(damla, koyu)
          ..drawOval(
            Rect.fromCenter(center: Offset(x, y + 4), width: en, height: 6.4),
            koyu,
          )
          ..drawCircle(
            Offset(x, y + 4),
            1.5,
            Paint()..color = const Color(0xFF1A0C07),
          );
      }
    }
    c.restore();
    // Başlık ve kaide: sade kesik koni.
    for (final (y0, y1, a, b) in const [
      (-boy + 28, -boy, yari + 1, yari + 20),
      (-boy, -boy - 12, yari + 24, yari + 24),
      (-22.0, -10.0, yari + 5, yari + 9),
      (-10.0, 2.0, yari + 14, yari + 14),
    ]) {
      final p = Path()
        ..moveTo(-a, y0)
        ..lineTo(-b, y1)
        ..lineTo(b, y1)
        ..lineTo(a, y0)
        ..close();
      c
        ..drawPath(
          p,
          Paint()
            ..shader = Gradient.linear(Offset(-b, 0), Offset(b, 0), const [
              Color(0xFF3A1E12),
              Color(0xFFA0623A),
              Color(0xFF24110A),
            ], const [0, 0.36, 1]),
        )
        ..drawPath(p, koyu);
    }
  }

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    if ((position.x - v.center.dx).abs() > v.width) return;
    _govde.draw(canvas);
    // Islaklık: gözlerden sızan ince ışık, yaklaşınca belirginleşir.
    for (var i = 0; i < 9; i++) {
      final x = -22.0 + (i * 17 % 45);
      final u = (_t * (0.11 + i % 3 * 0.03) + i * 0.37) % 1.0;
      final y = -boy + 50 + (boy - 72) * u * u;
      canvas.drawLine(
        Offset(x, y - 16),
        Offset(x, y),
        Paint()
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFBFE4E0)
              .withValues(alpha: (0.22 + 0.4 * _yakin) * (1 - u * 0.5)),
      );
    }
    // Dibindeki ıslak taş.
    canvas.drawOval(
      const Rect.fromLTRB(-56, -3, 56, 5),
      Paint()
        ..color = const Color(0xFF9AD0C8).withValues(alpha: 0.1 + 0.14 * _yakin),
    );
  }
}
