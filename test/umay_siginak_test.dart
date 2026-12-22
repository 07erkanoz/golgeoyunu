import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/player.dart';

import 'physics_test.dart' show run;

/// Düz bir oda: solda Umay ağacı, hemen yanında Kandilci.
const _room = [
  '########################################',
  '#......................................#',
  '#......................................#',
  '#......................................#',
  '#......................................#',
  '#P....K..G.............................#',
  '########################################',
  '########################################',
];

Future<Guard> _load(GolgeGame game) async {
  GolgeGame.debugLevels = [
    const LevelDef(
      title: 'SIĞINAK',
      subtitle: '',
      theme: LevelTheme.cistern,
      map: _room,
    ),
  ];
  game.debugLoadLevel(0);
  await game.ready();
  game.cinematic = false;
  return game.world.children.whereType<Guard>().single;
}

void _standAt(GolgeGame game, double col) {
  game.player!.position.setFrom(
    Level.standOn(Vector2(col * kTile, 5 * kTile), Player.w, Player.h),
  );
}

void main() {
  tearDown(() => GolgeGame.debugLevels = null);

  testWithGame<GolgeGame>(
    'uyanık ağacın dibinde Kandilci görmez, yakalamaz',
    GolgeGame.new,
    (game) async {
      final g = await _load(game);
      _standAt(game, 6);
      run(game, 0.3);
      expect(game.player!.sheltered, isTrue);
      g.facing = -1;
      run(game, 20);
      expect(game.player!.isDead, isFalse);
      expect(g.suspicion, 0);
      // Kovalarken bile ağacın dibindekine dokunamaz.
      g.position.x = game.player!.position.x - 4;
      g.state = GuardState.chase;
      run(game, 1);
      expect(game.player!.isDead, isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'devriye ağaca yaklaşmaz, ağaca sırtı dönük başlar',
    GolgeGame.new,
    (game) async {
      final g = await _load(game);
      expect(g.facing, 1);
      _standAt(game, 1);
      game.player!.position.x = 40;
      var least = double.infinity;
      for (var i = 0; i < 90 * 60; i++) {
        game.cinematic = true; // yalnız devriye: oyuncuyu aramasın
        game.update(1 / 60);
        final d = g.center.x - (6 * kTile + kTile / 2);
        if (d < least) least = d;
      }
      expect(least, greaterThan(2 * kTile));
    },
  );
}
