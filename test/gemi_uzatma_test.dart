// Nuh'un Gemisi uzatması (tools/gemi_uzatma.py): Fıçı Güvertesi,
// Kuzgunun Nöbeti, Güvercinin Dalı.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/creatures.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/gemi_ambar.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 404;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapGemi));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  return p;
}

String _where(Player p) =>
    '${(p.center.x / kTile - _at).toStringAsFixed(1)},${((p.position.y + Player.h) / kTile).toStringAsFixed(1)} ${p.isDead ? 'öldü ${p.deathCause}' : p.state.name}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Fıçı Güvertesi: üç bölmede fıçı yuvarlanır, bölmede duranı ezer',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 7.0, 7);
      final barrels = game.world.children
          .whereType<RollingBarrel>()
          .where((b) => b.c0 >= _at)
          .toList();
      expect(barrels.length, 3);
      final b = barrels.first;
      p.position.setFrom(
        Level.standOn(
          Vector2((b.c0 + b.c1) / 2 * kTile, 7 * kTile.toDouble()),
          Player.w,
          Player.h,
        ),
      );
      var died = false;
      for (var i = 0; i < 60 * (RollingBarrel.period + 1) && !died; i++) {
        game.update(_dt);
        died = p.isDead;
      }
      expect(died, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Fıçı Güvertesi: fıçının üstünden zıplayıp kulelerden geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 7.0, 7);
      game.update(_dt);
      final k = game.controls.keyboard;
      final barrels = game.world.children
          .whereType<RollingBarrel>()
          .where((b) => b.c0 >= _at)
          .toList();
      for (var i = 0; i < 60 * 60 && p.center.x < (_at + 60) * kTile; i++) {
        // Önde yakın bir fıçı ya da kule varsa zıpla.
        final barrelAhead = barrels.any((b) {
          final dx = b.position.x - p.center.x;
          return dx > -4 && dx < 2.4 * kTile;
        });
        final wall = game.level.solid(
          ((p.center.x + 12) / kTile).floor(),
          ((p.position.y + Player.h) / kTile - 0.5).floor(),
        );
        k
          ..right = true
          ..up = p.state == PlayerState.hang
          ..jump = p.onGround ? (barrelAhead || wall) : p.velocity.y < 0;
        game.update(_dt);
        if (p.isDead) break;
      }
      k.release();
      expect(p.isDead, isFalse, reason: _where(p));
      expect(p.center.x, greaterThan((_at + 59) * kTile));
    },
  );

  testWithGame<GolgeGame>(
    'Kuzgunun Nöbeti: parmak ucunda geçeni kuzgun duymaz, koşanı duyar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 80.0, 7);
      for (final g in game.world.children.whereType<Guard>().toList()) {
        g.removeFromParent();
      }
      game.update(_dt);
      int crows() => game.world.children
          .whereType<Crow>()
          .where((c) => c.position.x > (_at + 80) * kTile)
          .length;
      final k = game.controls.keyboard
        ..right = true
        ..sneak = true;
      for (var i = 0; i < 60 * 30 && p.center.x < (_at + 92) * kTile; i++) {
        game.update(_dt);
      }
      _runFor(game, 2);
      expect(crows(), 3, reason: 'parmak ucunda kuzgun uçmaz');
      k.sneak = false;
      for (var i = 0; i < 60 * 10 && p.center.x < (_at + 110) * kTile; i++) {
        game.update(_dt);
      }
      k.release();
      _runFor(game, 5);
      expect(crows(), lessThan(3), reason: 'koşan kuzgunu uçurur');
    },
  );

  testWithGame<GolgeGame>(
    'Güvercinin Dalı: direğe çıkılır, serendeki kol güvertenin kapısını açar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 146.0, 7);
      game.update(_dt);
      final k = game.controls.keyboard;
      var still = 0;
      var lastY = p.position.y;
      var top = false;
      for (var i = 0; i < 60 * 15 && !top; i++) {
        still = (p.state == PlayerState.vine && p.position.y == lastY)
            ? still + 1
            : 0;
        lastY = p.position.y;
        k
          ..right = true
          ..up = true
          ..jump = still > 5;
        game.update(_dt);
        top = p.onGround && p.position.y + Player.h <= 2 * kTile + 1;
      }
      k.release();
      expect(top, isTrue, reason: 'seren ${_where(p)}');
      // Çöken tahtadan durmadan geç, kola var.
      k.right = true;
      for (var i = 0; i < 60 * 6 && p.center.x < (_at + 165.3) * kTile; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      k.right = false;
      _runFor(game, 0.3);
      for (var i = 0; i < 60 && p.center.x > (_at + 165.8) * kTile; i++) {
        k.left = true;
        game.update(_dt);
      }
      k
        ..left = false
        ..up = true;
      _runFor(game, 0.2);
      k.up = false;
      _runFor(game, 3);
      expect(p.isDead, isFalse, reason: _where(p));
      final gate = game.world.children.whereType<Gate>().reduce(
        (a, b) =>
            (a.position.x - (_at + 180) * kTile).abs() <
                (b.position.x - (_at + 180) * kTile).abs()
            ? a
            : b,
      );
      expect(gate.opening, isTrue);
    },
  );
}

void _runFor(GolgeGame g, double s) {
  for (var t = 0.0; t < s; t += _dt) {
    g.update(_dt);
  }
}
