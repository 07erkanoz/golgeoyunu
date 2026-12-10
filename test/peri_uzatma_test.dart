// Peri Bacaları uzatması (tools/peri_uzatma.py): Güvercin Tünekleri,
// Albastı'nın Bağı, Zelve Yarığı.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/albasti.dart';
import 'package:golge/game/creatures.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 392;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapPeri));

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

void _run(GolgeGame g, double s) {
  for (var t = 0.0; t < s; t += _dt) {
    g.update(_dt);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Güvercin Tünekleri: tahtada parmak ucunda yürüyeni güvercin duymaz, koşanı duyar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 20.0, 14);
      for (final g in game.world.children.whereType<Guard>().toList()) {
        g.removeFromParent();
      }
      game.update(_dt);
      int birds() => game.world.children
          .whereType<Crow>()
          .where((c) => c.position.x > (_at + 20) * kTile)
          .length;
      final k = game.controls.keyboard
        ..right = true
        ..sneak = true;
      for (var i = 0; i < 60 * 30 && p.center.x < (_at + 34) * kTile; i++) {
        game.update(_dt);
      }
      _run(game, 1);
      expect(birds(), 3, reason: 'parmak ucunda güvercin uçmaz ${_where(p)}');
      k.sneak = false;
      for (var i = 0; i < 60 * 10 && p.center.x < (_at + 50) * kTile; i++) {
        game.update(_dt);
      }
      k.release();
      _run(game, 5);
      expect(birds(), lessThan(3), reason: 'koşan güvercini uçurur');
    },
  );

  testWithGame<GolgeGame>(
    'Albastı\'nın Bağı: ışığı açık bekleyeni Albastı bulur',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 117.0, 25);
      var died = false;
      for (var i = 0; i < 60 * 20 && !died; i++) {
        game.update(_dt);
        died = p.isDead;
      }
      expect(died, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Albastı\'nın Bağı: demir nalın yanında bekleyene Albastı giremez',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 121.0, 25);
      expect(
        game.world.children.whereType<AlbastiHunter>().length,
        greaterThanOrEqualTo(4),
      );
      for (var i = 0; i < 60 * 20; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      expect(p.isDead, isFalse, reason: _where(p));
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
    'Zelve Yarığı: üç yarık iplerle geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 166.0, 25);
      game.update(_dt);
      for (final (from, goal) in [
        (167.6, 179.0),
        (182.6, 195.0),
        (198.6, 213.0),
      ]) {
        swingAcross(
          game,
          p,
          jumpFrom: _at + from,
          release: 0.8,
          goal: _at + goal,
        );
        expect(p.isDead, isFalse, reason: 'yarık $from ${_where(p)}');
      }
      expect(p.position.x, greaterThan((_at + 212) * kTile));
    },
  );
}
