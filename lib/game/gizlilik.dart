import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'creatures.dart' show Watcher;
import 'entities.dart';
import 'feedback.dart';
import 'golge_game.dart';
import 'level.dart';
import 'levels.dart';
import 'palette.dart';

// Gizlilik odaları: her Kandilci'nin yolunda saklanacak yer vardır (kovuk,
// çalı, sütun); bazıları sırtında tutsak bir ışık taşır, ışık arkasından
// alınınca kapı açılır. Yerleri bölümün [LevelDef.gizlilik] alanında.

/// Işık taşıyan Kandilci (hücresi) ve açtığı kapı (sütun, üst, alt satır).
typedef IsikNobeti = (int, int, int, int, int);

/// Bir bölümün gizlilik düzeni.
class Gizlilik {
  const Gizlilik({
    this.kovuklar = const [],
    this.calilar = const [],
    this.nobetler = const [],
    this.gecitler = const [],
    this.agirKollar = const [],
  });

  /// İki kare genişliğinde duvar kovukları: (sol sütun, zemin satırı).
  final List<(int, int)> kovuklar;

  /// İki kare genişliğinde çalılar: (sol sütun, zemin satırı).
  final List<(int, int)> calilar;

  final List<IsikNobeti> nobetler;

  /// Alçak geçitler (ilk sütun, genişlik, zemin satırı): yuvarlanılır.
  final List<(int, int, int)> gecitler;

  /// Ağır kollar (sütun, zemin satırı) ve kapıları (sütun, üst, alt satır);
  /// süreli kapı yeniden iner (yetenekler.dart).
  final List<(int, int, int, int, int, bool)> agirKollar;

  /// Haritaya eklenen hücreler: saklanılan yerler ve kapıların üstünü
  /// kapatan taş örgü. Yalnız boş hücreye yazılır.
  Iterable<(int, int, String)> get hucreler sync* {
    for (final (c, r) in kovuklar) {
      yield (c, r - 1, kKovuk);
      yield (c + 1, r - 1, kKovuk);
    }
    for (final (c, r) in calilar) {
      yield (c, r - 1, '~');
      yield (c + 1, r - 1, '~');
    }
    for (final (_, _, c, ust, _) in nobetler) {
      for (var r = 0; r < ust; r++) {
        yield (c, r, '#');
      }
    }
  }
}

/// Duvar kovuğunun haritadaki işareti: `I` ve `~` gibi saklar.
const kKovuk = 'ö';

/// Bu hücre durunca saklar mı.
bool saklar(String ch) => ch == '~' || ch == 'I' || ch == kKovuk;

/// Işıkla açılan kapı: kolla değil, tutsak ışıkla açılır. Öteki düzeneklerin "en yakın kapı" aramasına girmez.
class IsikKapisi extends Gate {
  IsikKapisi(super.col, super.top, super.bottom);

  @override
  bool get ozel => true;

  @override
  double get kalkis => 150;

  @override
  String get persistKind => 'isikkapisi';

  double _yokla = 1;

  /// Kapı hiçbir hâlde kilitli kalmaz: ışığını taşıyan Kandilci artık yoksa
  /// (suya düşmüş, taş kesilmiş, eski kayıtta kalkmış) açılır.
  @override
  void update(double dt) {
    super.update(dt);
    if (opening) return;
    _yokla -= dt;
    if (_yokla > 0) return;
    _yokla = 1;
    final bekler = game.world.children.any(
      (g) => g is Guard && g.tutsakVar && identical(g.kapi, this),
    );
    if (!bekler) {
      sessizAc();
      game.kaliciYap(this);
    }
  }

  /// Açılır; ışık [from] noktasından kapıya akar.
  void ac(Vector2 from) {
    if (opening) return;
    opening = true;
    GameAudio.instance.play('gate', volume: 0.7);
    game.world.add(LinkPulse(from, position + size / 2));
    game.kaliciYap(this);
  }
}

/// Duvardaki kovuk: içinde duran Sâye karanlığa karışır.
class Kovuk extends PositionComponent with HasGameReference<GolgeGame> {
  Kovuk(int col, int zemin)
    : super(
        position: Vector2(col * kTile, zemin * kTile),
        size: Vector2(2 * kTile, 0),
        priority: 9,
      );

  static const _w = 2 * kTile;
  static const _h = 66.0;

  static Path _kemer(double pay) => Path()
    ..moveTo(2 - pay, 0)
    ..lineTo(2 - pay, -_h * 0.55)
    ..quadraticBezierTo(4 - pay, -_h * 0.86 - pay, _w / 2, -_h - pay)
    ..quadraticBezierTo(
      _w - 4 + pay,
      -_h * 0.86 - pay,
      _w - 2 + pay,
      -_h * 0.55,
    )
    ..lineTo(_w - 2 + pay, 0)
    ..close();

  static final _dis = _kemer(7);
  static final _ic = _kemer(0);

  static Color _tas(LevelTheme t) => switch (t) {
    LevelTheme.ark => const Color(0xFF4A2E1C),
    LevelTheme.konya => const Color(0xFF39404E),
    LevelTheme.cave || LevelTheme.peri => const Color(0xFF5A4230),
    _ => const Color(0xFF4A3524),
  };

  @override
  void render(Canvas canvas) {
    if (!game.camera.visibleWorldRect.overlaps(
      Rect.fromLTWH(position.x - 10, position.y - 80, _w + 20, 80),
    )) {
      return;
    }
    final tas = _tas(game.level.def.theme);
    canvas.drawPath(_dis, Paint()..color = tas);
    // Kemer taşlarının araları.
    final derz = Paint()
      ..color = kInk.withValues(alpha: 0.65)
      ..strokeWidth = 1.2;
    for (var i = -3; i <= 3; i++) {
      final a = -math.pi / 2 + i * 0.36;
      const o = Offset(_w / 2, -_h * 0.5);
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(o + d * 31, o + d * 41, derz);
    }
    for (final y in const [-12.0, -24.0]) {
      canvas.drawLine(Offset(-5, y), Offset(2, y), derz);
      canvas.drawLine(Offset(_w - 2, y), Offset(_w + 5, y), derz);
    }
    canvas.drawPath(
      _ic,
      Paint()
        ..shader = Gradient.linear(const Offset(0, -_h), Offset.zero, const [
          Color(0xFF080506),
          Color(0xFF140D0C),
        ]),
    );
    canvas.drawPath(
      _ic,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Color.lerp(tas, const Color(0xFFFFD9A0), 0.35)!,
    );
  }
}

/// Saklanma işareti: Kandilci yakındayken en yakın saklanma yerlerinin
/// üstünde kapalı bir göz belirir; Sâye içindeyken göz yanar.
class SaklanmaIsareti extends Component with HasGameReference<GolgeGame> {
  SaklanmaIsareti(Level level) : super(priority: 27) {
    for (var r = 0; r < level.height; r++) {
      for (var c = 0; c < level.width; c++) {
        final ch = level.cell(c, r);
        if (!saklar(ch)) continue;
        // Üst üste hücrelerde tek işaret, yan yana hücrelerde ortada.
        if (saklar(level.cell(c, r + 1))) continue;
        if (c > 0 && level.cell(c - 1, r) == ch) continue;
        var n = 1;
        while (c + n < level.width && level.cell(c + n, r) == ch) {
          n++;
        }
        yerler.add(
          Offset((c + n / 2) * kTile, (r + 1) * kTile - (ch == 'I' ? 78 : 80)),
        );
      }
    }
  }

  final yerler = <Offset>[];
  final _alpha = <int, double>{};
  double _t = 0;
  double _tara = 0;
  Set<int> _acik = const {};

  /// Şu an gösterilen işaretlerin sırası (testler için).
  Set<int> get acik => _acik;

  @override
  void update(double dt) {
    _t += dt;
    _tara -= dt;
    final p = game.player;
    if (_tara <= 0) {
      _tara = 0.2;
      _acik = const {};
      if (p != null && !p.isDead && !game.cinematic) {
        final at = p.center.toOffset();
        final tehlike = game.world.children.any(
          (g) =>
              (g is Guard &&
                  !g.falling &&
                  (g.center.x - at.dx).abs() < 15 * kTile &&
                  (g.center.y - at.dy).abs() < 4 * kTile) ||
              (g is Watcher && (g.position - p.center).length < 14 * kTile),
        );
        if (tehlike) {
          final yakin =
              [
                for (var i = 0; i < yerler.length; i++)
                  if ((yerler[i].dx - at.dx).abs() < 9 * kTile &&
                      (yerler[i].dy - at.dy).abs() < 3 * kTile)
                    i,
              ]..sort(
                (a, b) => (yerler[a].dx - at.dx).abs().compareTo(
                  (yerler[b].dx - at.dx).abs(),
                ),
              );
          _acik = yakin.take(2).toSet();
        }
      }
    }
    for (final i in {..._alpha.keys, ..._acik}) {
      final a = _alpha[i] ?? 0;
      final n = (a + (_acik.contains(i) ? dt * 4 : -dt * 3)).clamp(0.0, 1.0);
      if (n <= 0 && !_acik.contains(i)) {
        _alpha[i] = 0;
      } else {
        _alpha[i] = n;
      }
    }
    _alpha.removeWhere((_, a) => a <= 0);
  }

  /// Tutsak ışık karanlık katmanının üstünde de parlar: hangi Kandilci'nin
  /// ışık taşıdığı uzaktan seçilsin.
  void _tutsakIsiklar(Canvas canvas) {
    for (final g in game.world.children.whereType<Guard>()) {
      if (!g.tutsakVar || g.falling) continue;
      final at = g.sirtIsigi.toOffset();
      final k = 0.85 + 0.15 * math.sin(_t * 5);
      glowDot(canvas, at, 30, const Color(0xFFFFB24E), 0.42 * k);
      glowDot(canvas, at, 9, const Color(0xFFFFE9B8), 0.9 * k);
    }
  }

  @override
  void render(Canvas canvas) {
    _tutsakIsiklar(canvas);
    final p = game.player;
    for (final MapEntry(key: i, value: a) in _alpha.entries) {
      final at = yerler[i].translate(0, math.sin(_t * 2 + i) * 1.5);
      final icinde =
          p != null && p.hidden && (p.center.x - at.dx).abs() < 1.3 * kTile;
      final renk = icinde ? const Color(0xFFFFD592) : const Color(0xFFC9D6E8);
      final g = a * (icinde ? 1.0 : 0.72);
      canvas.drawCircle(
        at,
        13,
        Paint()..color = const Color(0xFF0C0809).withValues(alpha: 0.55 * a),
      );
      final kalem = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = renk.withValues(alpha: g);
      // Kapalı göz: aşağı bakan yay ve üç kirpik.
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - 7, at.dy - 2)
          ..quadraticBezierTo(at.dx, at.dy + 5, at.dx + 7, at.dy - 2),
        kalem,
      );
      for (final (x, y, dx) in const [
        (-4.5, 0.8, -1.6),
        (0.0, 1.8, 0.0),
        (4.5, 0.8, 1.6),
      ]) {
        canvas.drawLine(at + Offset(x, y), at + Offset(x + dx, y + 3.4), kalem);
      }
    }
  }
}

/// Kandilci'nin sırtındaki tutsak ışık Sâye'nin kavanozuna, oradan kapıya
/// uçar.
class KurtulanIsik extends Component with HasGameReference<GolgeGame> {
  KurtulanIsik(Vector2 from) : _from = from.toOffset(), super(priority: 25);

  final Offset _from;
  double _t = 0;

  @override
  void update(double dt) {
    _t += dt * 1.6;
    if (_t >= 1) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (p == null) return;
    final k = _t.clamp(0.0, 1.0);
    final to = p.lightVisual.toOffset();
    final at = Offset.lerp(
      _from,
      to,
      k * k,
    )!.translate(0, -26 * math.sin(math.pi * k));
    glowDot(canvas, at, 14, const Color(0xFFFFE2A8), 0.95 * (1 - k * 0.4));
    canvas.drawCircle(at, 2.4, Paint()..color = const Color(0xFFFFF6D8));
  }
}
