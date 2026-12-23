import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'feedback.dart';
import 'golge_game.dart';
import 'joy.dart';
import 'level.dart';
import 'player.dart';

// Biniş: uzun düz yolun yerine hızlı, atlamalı bir kayış. Sâye üstüne çıkınca
// kendiliğinden gider; sağa basınca hızlanır, sola basınca yavaşlar, çukurları
// atlar. Her bölümde kendi kılığında: karda kızak, güvertede fıçı, Erlik'in
// katında kemik kızak.

enum BinisKilik { kizak, fici, kemik }

/// Bir biniş: başladığı ve bittiği sütun, ayak satırı.
class Kizak extends PositionComponent with HasGameReference<GolgeGame> {
  Kizak(this.c0, this.c1, this.satir, this.kilik)
    : super(
        position: Vector2((c0 + 0.5) * kTile, (satir + 1) * kTile.toDouble()),
        priority: 19,
      );

  final int c0, c1, satir;
  final BinisKilik kilik;

  /// Yol hızı ve oyuncunun ayarı (piksel/sn).
  static const double yol = 285, hizli = 345, yavas = 215;

  bool biniyor = false;
  bool _bitti = false;
  double _t = 0;
  double _don = 0;
  double _sars = 0;
  bool _havada = false;

  double get _son => (c1 + 0.5) * kTile;

  @override
  void update(double dt) {
    _t += dt;
    _sars = math.max(0, _sars - dt * 3);
    final p = game.player;
    if (p == null) return;
    if (!biniyor) {
      if (_bitti || p.isDead || game.cinematic) return;
      final dx = p.center.x - position.x;
      if (dx.abs() < 30 &&
          dx > -30 &&
          p.onGround &&
          (p.position.y + Player.h - position.y).abs() < 12) {
        biniyor = true;
        p.binek = this;
        game.introduceOnce('binis');
        GameAudio.instance.play('gust', volume: 0.5);
      } else if (dx > -9 * kTile && dx < 0) {
        game.introduceOnce('binisYakin');
      }
      return;
    }
    if (p.isDead) return;
    final once = position.x;
    position.setValues(p.center.x, p.position.y + Player.h);
    _don += (position.x - once) / 13;
    if (_havada && p.onGround) {
      _sars = 1;
      GameAudio.instance.play('land', volume: 0.5);
      game.dust(position.clone(), count: 7);
    }
    _havada = !p.onGround;
    if (p.onGround && p.velocity.x > 200 && (_t * 9).floor() % 2 == 0) {
      game.dust(position - Vector2(14, 0), count: 1);
    }
    if (position.x > _son && p.onGround) {
      biniyor = false;
      _bitti = true;
      p.binek = null;
      GameAudio.instance.play('creak', volume: 0.5);
    }
  }

  @override
  void render(Canvas canvas) {
    final egim = biniyor && game.player != null
        ? (game.player!.velocity.y / 900).clamp(-0.35, 0.35)
        : 0.0;
    canvas.save();
    canvas.translate(0, 2 * math.sin(_sars * 14) * _sars);
    canvas.rotate(egim);
    switch (kilik) {
      case BinisKilik.kizak:
        _kizak(canvas);
      case BinisKilik.fici:
        _fici(canvas);
      case BinisKilik.kemik:
        _kemik(canvas);
    }
    canvas.restore();
    if (!biniyor && !_bitti) {
      // Binilecek yer: üstünde yumuşak bir işaret.
      final a = 0.45 + 0.35 * math.sin(_t * 3);
      final y = -46 + math.sin(_t * 2.4) * 3;
      canvas.drawPath(
        Path()
          ..moveTo(-6, y - 5)
          ..lineTo(6, y)
          ..lineTo(-6, y + 5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFD9A0).withValues(alpha: a),
      );
    }
  }

  static final _tahta = Paint()
    ..shader = Gradient.linear(const Offset(0, -12), Offset.zero, const [
      Color(0xFF8A5A36),
      Color(0xFF3A2114),
    ]);
  static final _koyu = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3
    ..color = const Color(0xFF24140C);

  /// Anadolu'nun kış kızağı: kıvrık burunlu iki ayak, üstünde kilim.
  void _kizak(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(-30, -1)
        ..lineTo(24, -1)
        ..quadraticBezierTo(38, -2, 37, -16),
      _koyu..strokeWidth = 3.4,
    );
    for (final x in const [-22.0, 0.0, 20.0]) {
      c.drawLine(Offset(x, -2), Offset(x, -9), _koyu..strokeWidth = 2.6);
    }
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-31, -13, 29, -8),
        const Radius.circular(2),
      ),
      _tahta,
    );
    // Kilim: kırmızı zemin, açık baklavalar.
    c.drawRect(
      const Rect.fromLTRB(-24, -15, 20, -12),
      Paint()..color = const Color(0xFF8A2E22),
    );
    for (var x = -20.0; x < 18; x += 8) {
      c.drawRect(
        Rect.fromLTWH(x, -14.6, 3.4, 2.2),
        Paint()..color = const Color(0xFFD8B070),
      );
    }
  }

  /// Yatık fıçı: Sâye üstünde koşar, fıçı döner.
  void _fici(Canvas c) {
    c.save();
    c.translate(0, -9);
    c.drawCircle(Offset.zero, 13, _tahta);
    c.drawCircle(Offset.zero, 13, _koyu..strokeWidth = 2.6);
    c.rotate(_don);
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a)) * 11;
      c.drawLine(-d, d, _koyu..strokeWidth = 1.3);
    }
    c.drawCircle(Offset.zero, 3, Paint()..color = const Color(0xFF24140C));
    c.restore();
  }

  /// Erlik'in katında kaburgadan kızak, burnunda soluk mor bir göz.
  void _kemik(Canvas c) {
    final kemik = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.4
      ..color = const Color(0xFF9A8EA8);
    c.drawPath(
      Path()
        ..moveTo(-30, -2)
        ..quadraticBezierTo(8, 2, 28, -4)
        ..quadraticBezierTo(38, -9, 32, -19),
      kemik,
    );
    for (var i = 0; i < 6; i++) {
      final x = -24.0 + i * 9;
      c.drawPath(
        Path()
          ..moveTo(x, -2)
          ..quadraticBezierTo(x - 6, -8, x - 1, -14),
        kemik..strokeWidth = 2.2,
      );
    }
    c.drawLine(
      const Offset(-28, -13),
      const Offset(24, -13),
      kemik..strokeWidth = 3,
    );
    c.drawCircle(
      const Offset(31, -19),
      7,
      Paint()..color = const Color(0x55B89AF0),
    );
    c.drawCircle(
      const Offset(31, -19),
      2.2,
      Paint()..color = const Color(0xFFE6DAFF),
    );
  }
}

/// Çukurların üstüne sıçrayış yayı boyunca ışıklar: hepsi toplanırsa
/// seyirci alkışlar (neşe parkuru gibi).
List<Component> binisIsiklari(Level lv, int c0, int c1, int satir) {
  final out = <Vector2>[];
  var c = c0;
  while (c <= c1) {
    if (lv.solid(c, satir + 1)) {
      c++;
      continue;
    }
    var e = c;
    while (e + 1 <= c1 && !lv.solid(e + 1, satir + 1)) {
      e++;
    }
    final orta = (c + e + 1) / 2 * kTile;
    for (final (dx, y) in const [(-66.0, 62.0), (0.0, 84.0), (66.0, 62.0)]) {
      out.add(Vector2(orta + dx, (satir + 1) * kTile - Player.h / 2 - y));
    }
    c = e + 1;
  }
  return out.isEmpty ? const [] : [JoyLights(40 + satir, out, sure: 16)];
}
