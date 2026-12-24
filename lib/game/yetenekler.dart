import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'entities.dart';
import 'feedback.dart';
import 'golge_game.dart';
import 'level.dart';
import 'palette.dart';

// Sâye'nin iki yeteneğinin dünyadaki karşılıkları.
//
// Yuvarlanmak (player.dart): koşarken ↓. Alçak geçitten geçer, inen kapının
// altından ve Kandilci'nin yanından sıyrılır.
//
// Gölgesine girmek (player.dart, entities.dart): gönderilen gölge Kandilci'ye
// arkadan ya da o gölgeye bakarken değince onun gölgesine girer; oyuncu kısa
// bir süre Kandilci'yi Karagöz tasviri gibi yürütür. Ağır kolu yalnız onun
// ağırlığı indirir.

/// Alçak geçit: altında ancak yuvarlanan geçer. (ilk sütun, genişlik, zemin
/// satırı); üstündeki hücreler haritada kayadır.
class AlcakGecit extends PositionComponent with HasGameReference<GolgeGame> {
  AlcakGecit(int col, int en, int zemin)
    : super(
        position: Vector2(col * kTile, (zemin - 1) * kTile),
        size: Vector2(en * kTile, kTile - aralik),
        priority: 16,
      );

  /// Zeminle taşın arasındaki boşluk.
  static const double aralik = 17;

  double _t = 0;

  @override
  void update(double dt) => _t += dt;

  late final _tas = () {
    final p = Path()..moveTo(0, -2);
    p.lineTo(0, size.y - 3);
    final r = math.Random(position.x.round());
    for (var x = 5.0; x < size.x - 2; x += 7) {
      p.lineTo(x, size.y - r.nextDouble() * 5);
    }
    p
      ..lineTo(size.x, size.y - 3)
      ..lineTo(size.x, -2)
      ..close();
    return p;
  }();

  @override
  void render(Canvas canvas) {
    // Altından sızan ılık ışık: geçilebildiği uzaktan belli olsun.
    final k = 0.8 + 0.2 * math.sin(_t * 1.8);
    canvas.drawRect(
      Rect.fromLTWH(0, size.y - 4, size.x, aralik + 4),
      Paint()..color = const Color(0xFFFFB45A).withValues(alpha: 0.20 * k),
    );
    canvas
      ..drawPath(_tas, Paint()..color = const Color(0xFF1E1410))
      ..drawPath(
        _tas,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFFB07A44).withValues(alpha: 0.75 * k),
      );
  }
}

/// Ağır kola bağlı kapı. Süreliyse kalktıktan sonra ağır ağır iner; Sâye
/// altından geçince açık kalır.
class AgirKapi extends Gate {
  AgirKapi(super.col, super.top, super.bottom, {this.sureli = false}) {
    tied = sureli;
  }

  final bool sureli;

  /// Kolun ardındaki Kandilci (bölüm kurulurken bağlanır).
  AgirKol? kol;

  /// Kapının altındaki boşluk (piksel).
  double get araligi => position.y - toRect().top;

  /// Süreli kapının tam açık beklediği süre; sonra iner.
  static const double bekleme = 2.6;
  double _kalan = 0;
  double _yokla = 1;

  @override
  bool get ozel => true;

  @override
  double get kalkis => 150;

  @override
  double get inis => 38;

  @override
  String get persistKind => 'agirkapi';

  void ac(Vector2 from) {
    if (opening) return;
    GameAudio.instance.play('gate', volume: 0.7);
    game.world.add(LinkPulse(from, position + size / 2));
    if (sureli) {
      _kalan = bekleme;
    } else {
      opening = true;
      game.kaliciYap(this);
    }
  }

  @override
  void update(double dt) {
    final acikti = opening;
    held = _kalan > 0;
    if (_kalan > 0) _kalan -= dt;
    super.update(dt);
    if (sureli && opening && !acikti) {
      GameAudio.instance.play('solve', volume: 0.7);
      game.kaliciYap(this);
    }
    if (opening) return;
    // Kolu indirecek Kandilci kalmadıysa kapı kilitli kalmaz.
    _yokla -= dt;
    if (_yokla > 0) return;
    _yokla = 1;
    final k = kol;
    final var_ = game.world.children.any(
      (g) =>
          g is Guard &&
          !g.falling &&
          k != null &&
          (g.center.x - k.position.x).abs() < 26 * kTile &&
          (g.center.y - k.position.y).abs() < 3 * kTile,
    );
    if (!var_) sessizAc();
  }
}

/// Ağır kol: ne Sâye'nin ne gölgesinin gücü yeter; tasvir gibi yürütülen
/// Kandilci üstüne gelince iner.
class AgirKol extends PositionComponent with HasGameReference<GolgeGame> {
  AgirKol(int col, int zemin, this.kapi)
    : super(
        position: Vector2((col + 0.5) * kTile, zemin * kTile),
        priority: 14,
      ) {
    kapi.kol = this;
  }

  final AgirKapi kapi;
  double _in = 0;
  double _t = 0;
  bool _basildi = false;

  Offset get glowCenter => Offset(position.x, position.y - 30);

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final basan = game.world.children.whereType<Guard>().where(
      (g) =>
          g.tutuldu &&
          (g.center.x - position.x).abs() < 16 &&
          (g.position.y + Guard.gh - position.y).abs() < 10,
    );
    if (basan.isNotEmpty && !_basildi) {
      _basildi = true;
      GameAudio.instance.play('lever');
      kapi.ac(position + Vector2(0, -30));
      game.player?.tasvirIsiBitti();
    } else if (basan.isEmpty) {
      _basildi = false;
    }
    final asagi = _basildi || kapi.opening || kapi.held;
    _in += ((asagi ? 1.0 : 0.0) - _in) * math.min(1, dt * 6);
  }

  @override
  void render(Canvas canvas) {
    final demir = Paint()..color = const Color(0xFF2A211C);
    final kenar = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFFB98A55);
    // Kaide.
    final kaide = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-15, -12, 30, 12),
      const Radius.circular(2),
    );
    canvas
      ..drawRRect(kaide, demir)
      ..drawRRect(kaide, kenar);
    // Kalın kol ve ucundaki taş ağırlık.
    canvas
      ..save()
      ..translate(0, -10)
      ..rotate(-0.75 + 1.5 * _in);
    canvas.drawLine(
      Offset.zero,
      const Offset(0, -34),
      Paint()
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF4A3828),
    );
    final tas = Rect.fromCenter(
      center: const Offset(0, -40),
      width: 22,
      height: 19,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(tas, const Radius.circular(4)),
        Paint()..color = const Color(0xFF6B5743),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(tas, const Radius.circular(4)),
        kenar,
      );
    // Taştaki ayak oyması: buraya ağır biri basmalı.
    final iz = Paint()..color = const Color(0xFF1C130D);
    canvas
      ..drawOval(const Rect.fromLTWH(-6, -45, 5, 9), iz)
      ..drawOval(const Rect.fromLTWH(1, -43, 5, 9), iz)
      ..restore();
    if (!kapi.opening) {
      glowDot(
        canvas,
        const Offset(0, -34),
        26,
        const Color(0xFFFFB45A),
        0.16 + 0.08 * math.sin(_t * 2.6),
      );
    }
  }
}

/// Kandilci gölgesinden tutulmuşken: omzuna ve eline inen iki Karagöz
/// çubuğu, başının üstünde kalan süre.
class TasvirIpi extends Component with HasGameReference<GolgeGame> {
  TasvirIpi(this.g) : super(priority: 27);

  final Guard g;
  double _a = 0;
  double _t = 0;

  @override
  void update(double dt) {
    _t += dt;
    _a = (_a + (g.tutuldu ? dt * 5 : -dt * 4)).clamp(0.0, 1.0);
    if (!g.isMounted || (!g.tutuldu && _a <= 0)) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final o = Offset(g.center.x, g.position.y);
    final sal = math.sin(_t * 5) * 3;
    final cubuk = Paint()
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..shader = Gradient.linear(o.translate(0, -120), o, [
        const Color(0x00FFD9A0),
        const Color(0xFFFFD9A0).withValues(alpha: 0.9 * _a),
      ]);
    canvas
      ..drawLine(o.translate(-26 + sal, -124), o.translate(-3, 15), cubuk)
      ..drawLine(
        o.translate(30 + sal, -124),
        o.translate(g.facing * 11.0, 24),
        cubuk,
      );
    for (final u in [o.translate(-3, 15), o.translate(g.facing * 11.0, 24)]) {
      glowDot(canvas, u, 9, const Color(0xFFFFC98A), 0.8 * _a);
    }
    final kalan = game.player?.tasvirKalan ?? 0;
    canvas.drawArc(
      Rect.fromCircle(center: o.translate(0, -16), radius: 9),
      -math.pi / 2,
      2 * math.pi * kalan,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFD592).withValues(alpha: 0.95 * _a),
    );
  }
}
