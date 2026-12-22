// Derinkuyu'nun amacı: üç hava kapağı açılınca şehir nefes alır, Karabasan
// uyanır; sürgü taşı onu dışarıda bırakır, kuyunun rüzgârı Sâye'yi taşır.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/creatures.dart';
import 'package:golge/game/derinkuyu.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/shadow_decoy.dart';

void run(GolgeGame g, double s) {
  for (var i = 0; i < (s * 60).round(); i++) {
    g.update(1 / 60);
    g.cinematic = false;
  }
}

Future<Player> load(GolgeGame game) async {
  game.onGameResize(Vector2(1280, 720));
  game.debugLoadLevel(12);
  await game.ready();
  game.cinematic = false;
  for (final g in game.world.children.whereType<Guard>().toList()) {
    g.removeFromParent();
  }
  await game.ready();
  return game.player!;
}

void stand(Player p, double col, int row) {
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  p.velocity.setZero();
}

Gate gate(GolgeGame g, int col) => g.world.children
    .whereType<Gate>()
    .firstWhere((k) => k is! RollingDoor && k.position.x ~/ kTile == col);

List<NefesKapagi> lids(GolgeGame g) =>
    g.world.children.whereType<NefesKapagi>().toList()
      ..sort((a, b) => a.position.x.compareTo(b.position.x));

void main() {
  testWithGame<GolgeGame>(
    'kapak ↑ basılı tutulunca açılır, yolunu açar',
    GolgeGame.new,
    (game) async {
      final p = await load(game);
      for (final (col, row, kapi) in [(74, 15, 85), (226, 23, 246)]) {
        stand(p, col.toDouble(), row);
        run(game, 0.3);
        game.controls.touch.up = true;
        run(game, 0.8);
        expect(gate(game, kapi).opening, isFalse, reason: 'yarıda bırakılmaz');
        run(game, 1.3);
        game.controls.touch.up = false;
        expect(gate(game, kapi).opening, isTrue, reason: '$kapi. sütun');
        run(game, 1);
      }
      expect(lids(game).where((k) => k.open).length, 2);
      expect(game.level.breathOpen, isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'üçüncü kapağı gölge açar; Karabasan uyanır, taş kapı onu durdurur',
    GolgeGame.new,
    (game) async {
      final p = await load(game);
      for (final k in lids(game).take(2)) {
        k.open = true;
      }
      // Kapaklar kapalıyken kuyuda rüzgâr yoktur.
      expect(game.level.windAt(325.5 * kTile, 30 * kTile), isFalse);
      stand(p, 262, 43);
      run(game, 0.4);
      final stone = game.world.children.whereType<ShadowStone>().firstWhere(
        (s) => s.position.x ~/ kTile == 262,
      );
      expect(stone.canUse(p.center), isTrue);
      stone.use();
      game.controls.touch.left = true;
      for (var i = 0; i < 60 * 8; i++) {
        if (lids(game).last.open) break;
        final son = lids(game).last;
        game.controls.touch.left = p.shadowFeet.x > 254.6 * kTile;
        run(game, 1 / 60);
        if (son.open) break;
      }
      game.controls.touch.release();
      for (var i = 0; i < 60 * 4 && !game.level.breathOpen; i++) {
        run(game, 1 / 60);
      }
      expect(game.level.breathOpen, isTrue, reason: 'gölge kapağı açtı');
      expect(gate(game, 270).opening, isTrue);
      expect(game.level.windAt(325.5 * kTile, 30 * kTile), isTrue);
      run(game, 3);
      // Kaçış: Karabasan peşte; kapının içine geçen taşı kapatır.
      stand(p, 279, 43);
      run(game, 0.2);
      final k = game.world.children.whereType<Karabasan>().first;
      expect(k.awake, isTrue);
      stand(p, 321.4, 43);
      run(game, 0.1);
      final door = game.world.children.whereType<RollingDoor>().firstWhere(
        (d) => d.col == 320,
      );
      expect(door.solid, isFalse);
      expect(k.awake, isTrue, reason: 'taş kapanmadan peşini bırakmaz');
      expect(door.canUse(p.center), isTrue);
      door.use();
      run(game, 1.2);
      expect(door.solid, isTrue);
      expect(k.awake, isFalse);
      expect(p.isDead, isFalse);
      // Şehrin nefesi Sâye'yi kuyunun ağzına taşır.
      stand(p, 325, 43);
      final t = game.controls.touch..jump = true;
      for (var i = 0; i < 60 * 15; i++) {
        t.right = p.center.y < 6.6 * kTile;
        run(game, 1 / 60);
        if (p.onGround && p.center.x > 332 * kTile) break;
      }
      t.release();
      expect(p.center.y, lessThan(8 * kTile));
      expect(p.center.x, greaterThan(331 * kTile));
    },
  );
}
