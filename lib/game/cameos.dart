import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'audio.dart';
import 'gokboru.dart' show standRow;
import 'golge_game.dart';
import 'level.dart';
import 'myth_figures.dart';
import 'nemrut.dart';
import 'puzzles.dart';
import 'strings.dart';
import 'su_iyesi.dart';
import 'perde.dart' show Tasvir;

/// Mevcut bölümlere serpiştirilen kısa, bir kezlik görünüşler
/// (docs/MITOLOJI.md §4). Hiçbiri oynanışı zorlaştırmaz; ilk görülünce
/// Defter > Efsaneler'de kartı açılır.
///
/// Türler ve (sütun, satır) anlamı:
/// - `suIyesi`: su haznesinin başında kıpırdamadan bekleyene Su İyesi
///   sudan yükselir, vanayı gösterir (konum kullanılmaz: en yakın hazne).
/// - `tulpar`: Sâye bu sütunu geçince gökte kanatlı bir at geçer.
/// - `ayazAta`: hücrenin yakınına gelince tipide bir an belirir.
/// - `akAna`: tufan başlayınca bu sütunda sudan yükselir, yolu aydınlatır.
/// - `basat`: taş dev yıkılınca ozan dizesi (konum kullanılmaz).
/// - `albasti`: bu hücreden başlayan mağarada uzun kıpırdamayanın ardında
///   kızıl bir gölge belirir, ışığını çeker; hücrenin solundaki demir nalın
///   yanına yaklaşamaz.
/// - `erlik`: hücrenin yakınında yerin dibinden boğuk bir ses.
/// - `erTostuk`: hücrenin duvarında Er Töştük'ün atlı gölgesi belirir.
/// - `demirci`: ocağın başında örsünü döven Demirci.
/// - `asena`: mağaranın ağzında yatan ak boz dişi kurt (sığınak).
class CameoWarden extends Component with HasGameReference<GolgeGame> {
  CameoWarden(this.cameos);

  final List<(String, int, int)> cameos;

  double _still = 0;
  Vector2? _stillAt;

  String _key(String kind) => 'cameo:${game.levelIndex}:$kind';

  void _say(String key) {
    game.once('cameo:$key', S.of('cameo_$key'));
  }

  @override
  void update(double dt) {
    super.update(dt);
    final p = game.player;
    if (p == null || p.isDead || game.cinematic) return;
    // Kıpırdamadan bekleme süresi (Su İyesi, Albastı).
    final at = _stillAt;
    if (at == null || (p.center - at).length > 6 || !p.onGround) {
      _stillAt = p.center.clone();
      _still = 0;
    } else {
      _still += dt;
    }
    for (final (kind, c, r) in cameos) {
      if (game.eventSeen(_key(kind))) continue;
      final cell = Vector2((c + 0.5) * kTile, (r + 0.5) * kTile);
      final d = p.center - cell;
      switch (kind) {
        case 'suIyesi':
          final basin = _nearestBasin(p.center);
          if (basin == null || _still < 2.5) break;
          final zone = basin.area.inflate(5 * kTile);
          if (!zone.contains(Offset(p.center.x, p.center.y))) break;
          // Boş haznenin dibinden ya da ekranın dışından yükselmez: su
          // olmalı ve su yüzü görünmeli (yoksa yalnızca yazı çıkıyordu).
          if (basin.surface > basin.area.bottom - 2 * kTile) break;
          final face = Offset(basin.area.center.dx, basin.surface - 30);
          if (!game.camera.visibleWorldRect.deflate(kTile).contains(face)) {
            break;
          }
          game.markEvent(_key(kind));
          game.world.add(WaterFace(basin));
          _say(kind);
          game.meetMyth(kind);
        case 'tulpar':
          if (p.center.x < cell.x) break;
          game.markEvent(_key(kind));
          game.world.add(TulparFlight());
          _say(kind);
          game.meetMyth(kind);
        case 'ayazAta':
          if (d.x.abs() > 10 * kTile || d.y.abs() > 5 * kTile) break;
          game.markEvent(_key(kind));
          final row = standRow(game.level, c, r) ?? r;
          game.world.add(
            Apparition(
              Vector2((c + 0.5) * kTile, (row + 1) * kTile.toDouble()),
              draw: MythFigures.ayazAta,
              drawScale: 0.55,
              facing: p.center.x < cell.x ? -1 : 1,
              glow: const Color(0xFFBFE0F4),
              hold: 3.5,
            ),
          );
          GameAudio.instance.play('gust', volume: 0.6, minGapMs: 2000);
          _say(kind);
          game.meetMyth(kind);
        case 'akAna':
          WaterBasin? flood;
          for (final b in game.world.children.whereType<WaterBasin>()) {
            if (b.flooding) flood = b;
          }
          if (flood == null) break;
          game.markEvent(_key(kind));
          game.world.add(AkAnaRise(flood, cell.x));
          _say(kind);
          game.meetMyth(kind);
        case 'basat':
          final fell = game.world.children.whereType<StoneGiant>().any(
            (g) => g.fallen,
          );
          if (!fell) break;
          game.markEvent(_key(kind));
          _say(kind);
          game.meetMyth(kind);
        case 'albasti':
          final shoe = Vector2((c - 5 + 0.5) * kTile, (r - 1.5) * kTile);
          final inCave =
              p.center.x > (c - 6) * kTile &&
              p.center.x < (c + 27) * kTile &&
              (p.center.y - cell.y).abs() < 3 * kTile;
          if (!inCave) break;
          if (game.world.children.whereType<Horseshoe>().isEmpty) {
            game.world.add(Horseshoe(shoe));
          }
          // Demir nalın yanına yaklaşamaz.
          if ((p.center - shoe).length < 5 * kTile) break;
          if (_still < 4) break;
          game.markEvent(_key(kind));
          game.world.add(AlbastiShade());
          _say(kind);
          game.meetMyth(kind);
        case 'kam' || 'ulgen':
          if (d.x.abs() > 9 * kTile || d.y.abs() > 5 * kTile) break;
          game.markEvent(_key(kind));
          final row = standRow(game.level, c, r) ?? r;
          game.world.add(
            Apparition(
              Vector2((c + 0.5) * kTile, (row + 1) * kTile.toDouble()),
              draw: kind == 'kam' ? Tasvir.kam : MythFigures.ulgenLight,
              drawScale: kind == 'kam' ? 0.36 : 1,
              facing: p.center.x < cell.x ? -1 : 1,
              glow: kind == 'kam'
                  ? const Color(0xFFFF9A3A)
                  : const Color(0xFFFFF4D0),
              hold: kind == 'kam' ? 600 : 12,
              // Kam'ın tokmağı davula t·1.1'in tam sayıya döndüğü anda iner.
              beatSound: kind == 'kam' ? 'drum' : null,
              beatRate: 1.1,
            ),
          );
          _say(kind);
          game.meetMyth(kind);
        case 'gokKat':
          if (d.x.abs() > 6 * kTile || d.y.abs() > 6 * kTile) break;
          game.markEvent(_key(kind));
          _say(kind);
          game.meetMyth('ayAtaGunAna');
        case 'demirci' || 'asena':
          if (d.x.abs() > 9 * kTile || d.y.abs() > 4 * kTile) break;
          game.markEvent(_key(kind));
          final row = standRow(game.level, c, r) ?? r;
          game.world.add(
            Apparition(
              Vector2((c + 0.5) * kTile, (row + 1) * kTile.toDouble()),
              draw: kind == 'asena' ? MythFigures.asena : Tasvir.demirci,
              drawScale: kind == 'asena' ? 0.42 : 0.36,
              facing: p.center.x < cell.x ? -1 : 1,
              glow: kind == 'asena'
                  ? const Color(0xFFF0E0B8)
                  : const Color(0xFFFF8A3A),
              hold: kind == 'asena' ? 600 : 14,
            ),
          );
          _say(kind);
          game.meetMyth(kind);
        case 'erTostuk':
          if (d.x.abs() > 8 * kTile || d.y.abs() > 4 * kTile) break;
          game.markEvent(_key(kind));
          game.world.add(
            Apparition(
              Vector2(cell.x, cell.y + kTile / 2),
              draw: MythFigures.erTostukShadow,
              drawScale: 0.9,
              facing: p.center.x < cell.x ? -1 : 1,
              glow: const Color(0xFFFFE0A0),
              hold: 5,
              fadeIn: 2,
              fadeOut: 2.5,
            ),
          );
          _say(kind);
          game.meetMyth('erTostuk');
        case 'erlik':
          if (d.x.abs() > 3 * kTile || d.y.abs() > 3 * kTile) break;
          game.markEvent(_key(kind));
          GameAudio.instance.play('growl', volume: 0.35);
          GameAudio.instance.play('murmur', volume: 0.5);
          _say(kind);
          game.meetMyth(kind);
      }
    }
  }

  WaterBasin? _nearestBasin(Vector2 at) {
    WaterBasin? best;
    var bestD = double.infinity;
    for (final b in game.world.children.whereType<WaterBasin>()) {
      final d = (b.area.center.dx - at.x).abs();
      if (d < bestD) {
        bestD = d;
        best = b;
      }
    }
    return best;
  }
}

/// Bir efsane varlığının kısa görünüşü: belirir, bekler, söner.
class Apparition extends PositionComponent with HasGameReference<GolgeGame> {
  Apparition(
    Vector2 feet, {
    required this.draw,
    required this.drawScale,
    required this.glow,
    this.facing = 1,
    this.fadeIn = 1.4,
    this.hold = 3,
    this.fadeOut = 2,
    this.beatSound,
    this.beatRate = 1,
  }) : super(position: feet, anchor: Anchor.bottomCenter, priority: 16);

  final void Function(Canvas, double) draw;
  final double drawScale;
  final Color glow;
  final int facing;
  final double fadeIn;
  final double hold;
  final double fadeOut;

  /// Çizimdeki vuruşla aynı anda çalınan ses (Kam'ın davulu): `_t·beatRate`
  /// her tam sayıya döndüğünde, oyuncu yakınsa.
  final String? beatSound;
  final double beatRate;

  double _t = 0;
  double alpha = 0;

  Offset get glowCenter => Offset(position.x, position.y - 45 * drawScale);
  double get glowRadius => 110 * drawScale + 40;

  @override
  void update(double dt) {
    super.update(dt);
    final before = (_t * beatRate).floor();
    _t += dt;
    final p = game.player;
    if (beatSound != null && p != null && (_t * beatRate).floor() != before) {
      final near = (1 - (p.center.x - position.x).abs() / (14 * kTile)).clamp(
        0.0,
        1.0,
      );
      final v = 0.45 * near * alpha;
      if (v > 0.02) {
        GameAudio.instance.play(beatSound!, volume: v, minGapMs: 300);
      }
    }
    if (_t < fadeIn) {
      alpha = _t / fadeIn;
    } else if (_t < fadeIn + hold) {
      alpha = 1;
    } else {
      alpha = math.max(0, 1 - (_t - fadeIn - hold) / fadeOut);
      if (alpha <= 0) removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (alpha <= 0) return;
    // Saydamlık tek katmanda: varlığın kendi çizimi değişmeden söner.
    canvas.saveLayer(
      Rect.fromCenter(center: Offset.zero, width: 400, height: 400),
      Paint()..color = Color.fromRGBO(0, 0, 0, alpha * 0.85),
    );
    canvas.scale(facing * drawScale, drawScale);
    draw(canvas, _t);
    canvas.restore();
  }
}

/// Su İyesi: haznenin ortasında sudan beline kadar yükselen anaç bir kadın
/// (Hakas, Altay ve Tatar anlatılarındaki gibi). Başında kanat biçimli
/// boynuzlar, omuzlarında şal ve uzun örgüler; belden aşağısı suyun içinde
/// seçilen bir balık kuyruğudur (bkz. [SuIyesi]). Çevresinde ışıldayan mavi
/// balıklar yüzer. Bir eli göğsünde, öbürüyle vanayı gösterir; balıklardan
/// biri vanaya yüzer, vana ışır; sonra yeniden suya çekilir.
class WaterFace extends Component with HasGameReference<GolgeGame> {
  WaterFace(this.basin) : super(priority: 27);

  final WaterBasin basin;
  double _t = 0;
  double? _target;

  static const double rise = 1.6;
  static const double stay = 7.5;
  static const double sink = 1.8;
  static const double drawScale = 0.98;

  /// Sudan çıkış (0: suyun altında, 1: belden yukarısı dışarıda).
  double get _up {
    if (_t < rise) {
      final u = _t / rise;
      return u * u * (3 - 2 * u);
    }
    if (_t < rise + stay) return 1;
    final u = ((_t - rise - stay) / sink).clamp(0.0, 1.0);
    return 1 - u * u * (3 - 2 * u);
  }

  double get alpha => _up;

  static const _wet = ColorFilter.matrix([
    0.78, 0.08, 0.02, 0, 8, //
    0.08, 0.84, 0.08, 0, 14, //
    0.06, 0.16, 0.80, 0, 16, //
    0, 0, 0, 1, 0,
  ]);

  /// Vanaya doğru eğilme (-1 sola, 1 sağa), sudan çıktıkça.
  double get _lean {
    final v = _valve;
    if (v == null) return 0;
    return (v.position.x < _at.dx ? -1.0 : 1.0) * _up;
  }

  Offset get _at => Offset(basin.area.center.dx, basin.surface);

  /// Gösterdiği vana: sıradaki adım. Hazne doluyken suyu boşaltan vana
  /// (dibe inilsin); su çekilirken ya da çekilmişken kuyunun dibindeki
  /// dolduran vana (yüzen tahta yükselsin). Su çekilirken o da suyla iner.
  Valve? get _valve {
    final draining = (basin.target - basin.low).abs() < 2;
    Valve? best;
    var bestD = double.infinity;
    for (final v in game.world.children.whereType<Valve>()) {
      final wrong = v.fill != draining;
      final d = (v.position.x - _at.dx).abs() + (wrong ? 2000 : 0);
      if (d < bestD) {
        bestD = d;
        best = v;
      }
    }
    return best;
  }

  static double _ss(double a, double b, double v) {
    final u = ((v - a) / (b - a)).clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }

  /// Parmağın vanaya uzandığı an: ışıklı balık o an elden ayrılır.
  static const double _pointed = 3.3;

  /// O anki duruş. Sudan çıkınca gözlerini açıp Sâye'ye bakar; başını
  /// vanaya çevirir, kolu başının ardından kalkar; "orası" der gibi iki kez
  /// uzatır, arada dönüp Sâye'ye gülümser. Çekilirken önce kolunu indirir.
  SuIyesiPose _pose(Offset target, double flip) {
    const end = rise + stay;
    final p = game.player;
    final toPlayer = p == null
        ? 0.0
        : ((p.center.x - _at.dx) * flip / 90).clamp(-1.0, 1.0);
    // 0: Sâye'ye, 1: vanaya bakıyor.
    final look =
        _ss(2.0, 2.55, _t) -
        _ss(4.5, 5.0, _t) +
        _ss(6.0, 6.5, _t) -
        _ss(7.7, 8.2, _t);
    final lift = _ss(2.3, _pointed, _t) * (1 - _ss(end - 0.2, end + 0.7, _t));
    double bump(double at) {
      final u = (_t - at) / 0.55;
      return u <= 0 || u >= 1 ? 0 : math.sin(u * math.pi);
    }

    // Göz kırpma: kısa, aralıkları eşit değil.
    var eyes = _ss(1.2, 1.8, _t) * (1 - _ss(end + 0.3, end + 1, _t));
    for (final b in const [2.05, 4.6, 7.0, 8.3]) {
      final u = (_t - b).abs() / 0.09;
      if (u < 1) eyes *= u;
    }
    return SuIyesiPose(
      t: _t,
      lift: lift,
      target: target,
      gaze: toPlayer + (1 - toPlayer) * look,
      headTilt:
          -0.11 + 0.18 * look + 0.02 * math.sin(_t * 0.9) - 0.03 * toPlayer,
      eyes: eyes,
      breath: math.sin(_t * 1.8),
      jab: bump(3.5) + bump(4.05) + bump(6.6),
    );
  }

  /// Işıldayan mavi balık; [ang] yüzdüğü yön.
  static void _fish(Canvas c, Offset p, double ang, double size, double a) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(ang);
    c.scale(size / 10);
    c.drawOval(
      Rect.fromCenter(center: const Offset(-1, 0), width: 18, height: 9),
      Paint()
        ..color = const Color(0xFF7FD8FF).withValues(alpha: 0.35 * a)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    c.drawPath(
      Path()
        ..moveTo(6, 0)
        ..quadraticBezierTo(2, -3.4, -4, -1.2)
        ..lineTo(-8, -4)
        ..quadraticBezierTo(-6.5, 0, -8, 4)
        ..lineTo(-4, 1.2)
        ..quadraticBezierTo(2, 3.4, 6, 0)
        ..close(),
      Paint()..color = const Color(0xFFA8E8FF).withValues(alpha: 0.92 * a),
    );
    c.drawCircle(
      const Offset(3.4, -0.6),
      0.6,
      Paint()..color = const Color(0xFF1A3A4A).withValues(alpha: a),
    );
    c.restore();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    // Vana açılınca (haznenin hedefi değişince) görevi biter: suya çekilir.
    // Eskiden su inip kalkarken suyun üstünde bekliyordu; oyuncu onu
    // kaybolmayan bir şey sanıyordu.
    _target ??= basin.target;
    if (basin.target != _target && _t < rise + stay) {
      _t = math.max(_t, rise + stay);
    }
    if (_t > rise + stay + sink) removeFromParent();
  }

  /// Testler için: şu an gösterdiği vana.
  Valve? get pointsAt => _valve;

  @override
  void render(Canvas canvas) {
    final up = _up;
    if (up <= 0) return;
    final s = basin.surface;
    final x = _at.dx;
    const sc = drawScale;
    // Kuşağı suyun içinde kalır (suyun üstünde durmaz, suda durur);
    // çıkarken aşağıdan yükselir, dalgayla hafifçe inip kalkar.
    final originY =
        s + 7 * sc + 1.2 * math.sin(_t * 1.3) + (1 - up) * 58 * sc;
    const water = Color(0xFF9EE8DC);
    // Çevresine saçtığı ışık.
    canvas.drawCircle(
      Offset(x, s - 14),
      80,
      Paint()
        ..shader = ui.Gradient.radial(Offset(x, s - 14), 80, [
          water.withValues(alpha: 0.4 * up),
          water.withValues(alpha: 0),
        ]),
    );
    final v = _valve;
    final flip = v != null && v.position.x < x ? -1.0 : 1.0;
    final theta = _lean * 0.08;
    var target = SuIyesi.shoulder + const Offset(30, -14);
    if (v != null) {
      var d = Offset(v.position.x, v.position.y - 8) - Offset(x, originY);
      d =
          Offset(
            d.dx * math.cos(-theta) - d.dy * math.sin(-theta),
            d.dx * math.sin(-theta) + d.dy * math.cos(-theta),
          ) /
          sc;
      target = Offset(d.dx * flip, d.dy);
    }
    final pose = _pose(target, flip);
    var tip = SuIyesi.shoulder;
    void body(Rect clip, double a) {
      canvas.save();
      canvas.clipRect(clip);
      // Saydamlık tek katmanda: üst üste binen kumaş ve saç birbirinin
      // içinden görünmez.
      // Renkleri suyun ışığına çekilir: parlak boya değil, ıslak ve soğuk.
      canvas.saveLayer(
        clip,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, a)
          ..colorFilter = _wet,
      );
      canvas.save();
      canvas.translate(x, originY);
      canvas.rotate(theta);
      canvas.scale(sc * flip, sc);
      final yon = target - SuIyesi.shoulder;
      tip = Tasvir.suIyesi(
        canvas,
        _t,
        aci: math.atan2(yon.dy, yon.dx),
        kalk: pose.lift,
        goz: pose.eyes,
        bak: pose.gaze,
        bas: pose.headTilt,
      );
      canvas.restore();
      // Aşağıdan vuran su ışığı bedenin suya yakın yerini boyar.
      canvas.drawRect(
        clip,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.linear(
            Offset(0, s - 34),
            Offset(0, s + 4),
            const [Color(0x001E5A54), Color(0x961E5A54)],
          ),
      );
      canvas.restore();
      canvas.restore();
    }

    // Suyun içinde soluk (kuyruk), üstünde parlak.
    body(Rect.fromLTRB(x - 90, s + 0.5, x + 90, s + 70), 0.38 * up);
    body(Rect.fromLTRB(x - 90, s - 120, x + 90, s + 0.5), up);
    // Suyu yardığı yer: bedenin önünde kabaran ince dudak.
    for (final (w, h, a) in const [(46.0, 7.0, 0.5), (34.0, 4.5, 0.75)]) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, s), width: w, height: h),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.3
          ..color = const Color(0xFFD8F6EE).withValues(alpha: a * up),
      );
    }
    // Saçından süzülen damlalar.
    for (var i = 0; i < 7; i++) {
      final u = (_t * (0.5 + 0.07 * i) + i * 0.37) % 1.0;
      canvas.drawCircle(
        Offset(x + (i - 3) * 6.5 + 2 * math.sin(i * 2.4), s - 34 * (1 - u * u)),
        0.9,
        Paint()
          ..color = const Color(0xFFCFF4F0)
              .withValues(alpha: 0.7 * up * math.sin(math.pi * u)),
      );
    }
    // Halkalar.
    for (var i = 0; i < 3; i++) {
      final u = (_t * 0.35 + i / 3) % 1;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, s),
          width: 24 + u * 110,
          height: 3 + u * 6,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0xFFCFF4F0)
              .withValues(alpha: 0.6 * up * (1 - u)),
      );
    }
    // Çevresinde yüzen ışıldayan balıklar; suyun içindekiler soluk.
    for (var i = 0; i < 6; i++) {
      final dirn = i.isEven ? 1.0 : -1.0;
      final a = _t * (0.55 + 0.08 * i) * dirn + i * 1.05;
      final rx = 34.0 + (i % 3) * 7;
      final ry = 9.0 + (i % 2) * 4;
      final p = Offset(
        x + math.cos(a) * rx,
        s - 6 - (i % 3) * 5 + math.sin(a) * ry,
      );
      final vel = Offset(-math.sin(a) * rx, math.cos(a) * ry) * dirn;
      final under = p.dy > s;
      _fish(
        canvas,
        p,
        math.atan2(vel.dy, vel.dx) + math.sin(_t * 9 + i) * 0.12,
        5.0 + (i % 3),
        up * (under ? 0.45 : 1),
      );
    }
    // Gösteren elin ucundan bir balık vanaya yüzer, çevresinde döner; vana
    // ışır.
    if (v == null) return;
    final go = ((_t - _pointed) / 2.4).clamp(0.0, 1.0);
    if (_t < _pointed) return;
    final tl = Offset(tip.dx * sc * flip, tip.dy * sc);
    final from = Offset(
      x + tl.dx * math.cos(theta) - tl.dy * math.sin(theta),
      originY + tl.dx * math.sin(theta) + tl.dy * math.cos(theta),
    );
    final to = Offset(v.position.x, v.position.y - 8);
    final mid = Offset((from.dx + to.dx) / 2, math.min(from.dy, to.dy) - 40);
    Offset at(double u) =>
        Offset.lerp(Offset.lerp(from, mid, u)!, Offset.lerp(mid, to, u)!, u)!;
    final e = go * go * (3 - 2 * go);
    final spark = Paint();
    for (var j = 1; j <= 8; j++) {
      final u = e - j * 0.025;
      if (u <= 0) break;
      spark.color = const Color(0xFFCFF4FF)
          .withValues(alpha: 0.6 * up * (1 - j / 9));
      canvas.drawCircle(at(u), 1.1, spark);
    }
    if (go < 1) {
      final d = at(math.min(1, e + 0.01)) - at(e);
      _fish(canvas, at(e), math.atan2(d.dy, d.dx), 7, up);
    } else {
      final k = _t * 3;
      final p = to + Offset(math.cos(k) * 12, math.sin(k) * 6);
      _fish(canvas, p, k + math.pi / 2, 7, up);
      final pulse = 0.6 + 0.4 * math.sin(_t * 4);
      canvas.drawCircle(
        to,
        18,
        Paint()
          ..shader = ui.Gradient.radial(to, 18, [
            const Color(0xFFCFF4FF).withValues(alpha: 0.5 * up * pulse),
            const Color(0x00CFF4FF),
          ]),
      );
    }
  }
}

/// Tulpar: fırtınalı göğün yüksek bir yerinden dörtnala, kanat çırparak
/// geçen kanatlı at (önsezi). Kameraya göre konumlanır.
class TulparFlight extends Component with HasGameReference<GolgeGame> {
  TulparFlight() : super(priority: 1);

  static const double duration = 5;
  double _t = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (_t > duration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect;
    final u = _t / duration;
    final x = view.right + 70 - (view.width + 140) * u;
    final y = view.top + view.height * 0.24 + math.sin(u * math.pi * 3) * 10;
    final a = math.min(1.0, math.min(u * 4, (1 - u) * 4)) * 0.8;
    canvas.saveLayer(
      Rect.fromCenter(center: Offset(x, y), width: 200, height: 160),
      Paint()..color = Color.fromRGBO(0, 0, 0, a),
    );
    canvas.translate(x, y + 30);
    canvas.scale(-0.5, 0.5);
    Tasvir.tulpar(canvas, _t, adim: _t * 1.55, guc: 1, cirpis: 1);
    canvas.restore();
  }
}

/// Ak Ana: tufan suyu yükselirken suyun içinden yükselen ak ışık; yükselen
/// suyla birlikte çıkar, çevresini aydınlatır.
class AkAnaRise extends PositionComponent with HasGameReference<GolgeGame> {
  AkAnaRise(this.basin, double x)
    : super(position: Vector2(x, basin.surface), priority: 27);

  final WaterBasin basin;
  static const double drawScale = 0.5;
  double _t = 0;
  double alpha = 0;

  Offset get glowCenter => Offset(position.x, position.y - 40 * drawScale);

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    alpha = _t < 2 ? _t / 2 : (_t < 10 ? 1 : math.max(0, 1 - (_t - 10) / 2));
    if (_t > 12) removeFromParent();
    // Su çizgisi Ak Ana'nın belinde (çizimde -30): yükselen suyla gelir;
    // ilk iki saniyede sudan çıkar.
    final rise = (1 - math.min(1, _t / 2)) * 40;
    position.y = basin.surface + 30 * drawScale + rise;
  }

  @override
  void render(Canvas canvas) {
    if (alpha <= 0) return;
    canvas.saveLayer(
      Rect.fromCenter(center: Offset.zero, width: 200, height: 200),
      Paint()..color = Color.fromRGBO(0, 0, 0, alpha),
    );
    canvas.scale(drawScale);
    Tasvir.akAna(canvas, _t);
    canvas.restore();
  }
}

/// Albastı: uzun süre kıpırdamayan Sâye'nin ardında beliren kızıl gölge;
/// kavanozun ışığını çeker. Sâye birkaç adım uzaklaşınca dağılır.
class AlbastiShade extends PositionComponent with HasGameReference<GolgeGame> {
  AlbastiShade() : super(anchor: Anchor.bottomCenter, priority: 19);

  static const double drawScale = 0.42;
  Vector2? _anchor;
  double _t = 0;
  double alpha = 0;
  bool _leaving = false;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final p = game.player;
    if (p == null) return;
    _anchor ??= p.center.clone();
    if (!_leaving) {
      position.setValues(p.center.x - p.facing * 24, p.position.y + p.size.y);
      if ((p.center - _anchor!).length > 2.5 * kTile || p.isDead || _t > 14) {
        _leaving = true;
        GameAudio.instance.play('fizzle', volume: 0.5);
      }
    }
    alpha = _leaving
        ? math.max(0, alpha - dt * 1.6)
        : math.min(0.8, alpha + dt * 0.45);
    // Işığı çeker.
    game.jarSteal = alpha / 0.8;
    if (_leaving && alpha <= 0) {
      game.jarSteal = 0;
      removeFromParent();
    }
  }

  @override
  void onRemove() {
    game.jarSteal = 0;
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    if (alpha <= 0) return;
    canvas.saveLayer(
      Rect.fromLTWH(-40, -60, 80 + size.x, 80),
      Paint()..color = Color.fromRGBO(0, 0, 0, alpha),
    );
    final f = (game.player?.facing ?? 1).toDouble();
    canvas.translate(0, math.sin(_t * 1.3) * 1.2);
    canvas.scale(f * drawScale, drawScale);
    // Kıpırdamadan durdukça eğilip elini ışığa uzatır.
    final u = ((_t - 1.2) / 9).clamp(0.0, 1.0);
    Tasvir.albasti(canvas, _t, uzan: u * u * (3 - 2 * u));
    canvas.restore();
  }
}

/// Mağara girişinde duvara çakılmış demir nal: Albastı yanına yaklaşamaz.
class Horseshoe extends PositionComponent {
  Horseshoe(Vector2 at) : super(position: at, priority: 6);

  @override
  void render(Canvas canvas) {
    final iron = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF5A5A5E);
    canvas.drawArc(
      const Rect.fromLTRB(-7, -6, 7, 9),
      math.pi * 0.1,
      -math.pi * 1.2,
      false,
      iron,
    );
    canvas.drawArc(
      const Rect.fromLTRB(-7, -6, 7, 9),
      math.pi * 0.1,
      -math.pi * 1.2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFB8B8C0).withValues(alpha: 0.6),
    );
    final nail = Paint()..color = const Color(0xFF2A2A2E);
    for (final a in [-0.6, -1.6, -2.6, -3.6]) {
      canvas.drawCircle(
        Offset(math.cos(a + 0.4) * 7, 1.5 + math.sin(a + 0.4) * 7.5),
        0.7,
        nail,
      );
    }
    // Asıldığı çivi.
    canvas.drawCircle(const Offset(0, -9), 1.1, nail);
  }
}
