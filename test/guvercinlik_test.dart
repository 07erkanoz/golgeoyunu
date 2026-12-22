// Peri Bacaları: üç güvercinlik açılınca kuşlar Sâye'yi Uçhisar'ın tepesine
// taşır; açılmadan orada rüzgâr yoktur (kalenin içinden çıkılır).
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/albasti.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/guvercinlik.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/player.dart';

void main() {
  testWithGame<GolgeGame>('güvercinlikler ve kuş sütunu', GolgeGame.new, (
    game,
  ) async {
    game.onGameResize(Vector2(1280, 720));
    game.debugLoadLevel(11);
    await game.ready();
    for (final c in game.world.children.toList()) {
      if (c is Guard || c is AlbastiHunter) c.removeFromParent();
    }
    await game.ready();
    final p = game.player!;
    void run(double s) {
      for (var i = 0; i < (s * 60).round(); i++) {
        game.cinematic = false;
        game.update(1 / 60);
      }
    }

    void stand(double col, int row) {
      p.position.setFrom(
        Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
      );
      p.velocity.setZero();
    }

    expect(game.world.children.whereType<Guvercinlik>(), hasLength(3));
    expect(game.level.windAt(639.5 * kTile, 12 * kTile), isFalse);
    for (final (c, r) in [(90, 6), (449, 14), (524, 21)]) {
      stand(c.toDouble(), r);
      run(0.4);
      expect(p.onGround, isTrue, reason: '$c. sütunda zemin var');
      game.controls.touch.up = true;
      run(1.7);
      game.controls.touch.up = false;
      run(0.3);
    }
    expect(game.level.breathOpen, isTrue);
    stand(640, 25);
    run(0.2);
    final t = game.controls.touch..jump = true;
    for (var i = 0; i < 60 * 15; i++) {
      t.right = p.center.y < 1.9 * kTile;
      run(1 / 60);
      if (p.onGround && p.center.x > 642 * kTile) break;
    }
    t.release();
    expect(p.isDead, isFalse);
    expect(p.center.y, lessThan(3 * kTile));
  });
}
