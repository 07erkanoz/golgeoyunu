// Nemrut uzatması (tools/nemrut_uzatma.py): Vasiyet Duvarı, Aslanlar Yolu,
// Fırtına Sırtı.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/creatures.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 199;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapNemrut));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
  for (final g in game.world.children.whereType<Guard>().toList()) {
    g.removeFromParent();
  }
  for (final w in game.world.children.whereType<Watcher>().toList()) {
    w.removeFromParent();
  }
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  return p;
}

void _run(GolgeGame g, double s) {
  for (var t = 0.0; t < s; t += _dt) {
    g.update(_dt);
  }
}

T _near<T extends PositionComponent>(GolgeGame g, double x) {
  final all = g.world.children.whereType<T>().toList()
    ..sort(
      (a, b) => (a.position.x - x).abs().compareTo((b.position.x - x).abs()),
    );
  return all.first;
}

/// Sağdaki zincire yürüyüp tırmanır; [topY] hizasında bir zemine çıkınca
/// true.
bool _chainUp(GolgeGame g, Player p, double topY) {
  final k = g.controls.keyboard;
  var up = false;
  var still = 0;
  var lastY = p.position.y;
  for (var i = 0; i < 60 * 10 && !up; i++) {
    // Zincirin tepesine varınca zıplayıp taşa geçer.
    still = (p.state == PlayerState.vine && p.position.y == lastY)
        ? still + 1
        : 0;
    lastY = p.position.y;
    k
      ..right = true
      ..up = true
      ..jump = still > 5;
    g.update(_dt);
    up = p.onGround && p.position.y + Player.h <= topY + 1;
  }
  k
    ..right = false
    ..up = false
    ..jump = false;
  return up;
}

/// Yüksek taşa zıplayıp tutunmayı dener.
bool _climb(GolgeGame g, Player p, double topY) {
  final k = g.controls.keyboard
    ..jump = true
    ..right = true;
  var up = false;
  for (var i = 0; i < 180 && !up; i++) {
    k.up = p.state == PlayerState.hang;
    g.update(_dt);
    if (p.onGround && p.position.y + Player.h <= topY + 1) up = true;
    if (p.onGround && i > 20) k.jump = false;
  }
  k
    ..jump = false
    ..right = false
    ..up = false;
  return up;
}

void _pull(GolgeGame g) {
  final k = g.controls.keyboard..up = true;
  _run(g, 0.15);
  k.up = false;
  _run(g, 0.2);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Vasiyet Duvarı: zincirlerle iki kat çıkılır, kol kapıyı açar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 10.0, 19);
      _run(game, 0.3);
      expect(
        _chainUp(game, p, 13 * kTile.toDouble()),
        isTrue,
        reason: 'alt kata çıkamadı',
      );
      expect(
        _chainUp(game, p, 7 * kTile.toDouble()),
        isTrue,
        reason: 'üst kata çıkamadı',
      );
      final k = game.controls.keyboard..right = true;
      for (var i = 0; i < 300 && p.center.x < (_at + 34.4) * kTile; i++) {
        game.update(_dt);
      }
      k.right = false;
      _run(game, 0.4);
      _pull(game);
      _run(game, 3);
      expect(_near<Gate>(game, (_at + 46) * kTile.toDouble()).opening, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Aslanlar Yolu: kolun taşına yerden çıkılmaz',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 124.0, 19);
      _run(game, 0.3);
      expect(_climb(game, p, 16 * kTile.toDouble()), isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'Aslanlar Yolu: sandık basamak olur, kol kapıyı açar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 116.0, 19);
      _run(game, 0.3);
      final crate = _near<Crate>(game, (_at + 118) * kTile.toDouble());
      final k = game.controls.keyboard..right = true;
      for (
        var i = 0;
        i < 600 && crate.position.x < (_at + 125) * kTile - 1;
        i++
      ) {
        game.update(_dt);
      }
      k.right = false;
      expect(crate.position.x, greaterThan((_at + 124.9) * kTile));
      _run(game, 0.2);
      k
        ..jump = true
        ..right = true;
      for (
        var i = 0;
        i < 60 && !(p.onGround && p.position.y < 18.5 * kTile);
        i++
      ) {
        game.update(_dt);
        if (p.position.x > crate.position.x + 4) k.right = false;
      }
      k
        ..jump = false
        ..right = false;
      _run(game, 0.2);
      expect(
        _climb(game, p, 16 * kTile.toDouble()),
        isTrue,
        reason: 'sandıktan taşa çıkılmalı',
      );
      for (var i = 0; i < 240 && p.center.x < (_at + 130.3) * kTile; i++) {
        k.right = true;
        game.update(_dt);
      }
      k.right = false;
      _run(game, 0.3);
      for (var i = 0; i < 120 && p.center.x > (_at + 130.9) * kTile; i++) {
        k.left = true;
        game.update(_dt);
      }
      k.left = false;
      _run(game, 0.3);
      _pull(game);
      _run(game, 3);
      expect(_near<Gate>(game, (_at + 140) * kTile.toDouble()).opening, isTrue);
    },
  );

  void swingAcross(
    GolgeGame game,
    Player p, {
    required double jumpFrom,
    required double release,
    required double goal,
  }) {
    final k = game.controls.keyboard;
    for (var i = 0; i < 60 * 25; i++) {
      final inSwing = p.state == PlayerState.swing;
      if (!inSwing &&
          p.onGround &&
          p.position.x > jumpFrom * kTile &&
          p.position.x < (jumpFrom + 2) * kTile) {
        k.jump = true;
      }
      if (inSwing) {
        k
          ..right = p.ropeOmega >= 0
          ..left = p.ropeOmega < 0
          ..jump = p.ropeAngle > release && p.ropeOmega > 0;
      } else {
        k
          ..right = true
          ..left = false;
      }
      game.update(_dt);
      if (p.isDead || (p.onGround && p.position.x > goal * kTile)) break;
    }
    k
      ..right = false
      ..jump = false;
  }

  testWithGame<GolgeGame>(
    'Fırtına Sırtı: dört yarık iplerle geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 160.0, 19);
      _run(game, 0.3);
      for (final (from, goal) in [
        (163.6, 175.0),
        (178.6, 191.0),
        (194.6, 209.0),
        (212.6, 225.0),
      ]) {
        swingAcross(
          game,
          p,
          jumpFrom: _at + from,
          release: 0.8,
          goal: _at + goal,
        );
        expect(p.isDead, isFalse, reason: 'yarık $from');
      }
      expect(p.position.x, greaterThan((_at + 224) * kTile));
    },
  );

  testWithGame<GolgeGame>(
    'Fırtına Sırtı: karşı rüzgârda kanatla yarık geçilmez',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 160.0, 19);
      _run(game, 0.3);
      final k = game.controls.keyboard..right = true;
      for (var i = 0; i < 60 * 6 && !p.isDead; i++) {
        // İpe değmeden süzülmeye çalışır.
        k.jump = p.state != PlayerState.swing;
        game.update(_dt);
        if (p.state == PlayerState.swing) break;
      }
      k
        ..right = false
        ..jump = false;
      // Ya düşer ya ipe tutunur: karşıya süzülemez.
      expect(
        p.isDead ||
            p.state == PlayerState.swing ||
            p.position.x < (_at + 174) * kTile,
        isTrue,
      );
    },
  );
}
