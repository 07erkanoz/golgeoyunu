// Önemli bir yerde durup bekleyince altta yer bilgisi yazılır (iki dilde),
// yürüyünce silinir.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/strings.dart';
import 'package:golge/game/yer_bilgi.dart';

void main() {
  tearDown(() => S.lang = Lang.tr);

  test('bilgisi olan her bölge bölümde vardır', () {
    for (final e in yerBilgisiBolgeleri.entries) {
      for (final i in e.value) {
        expect(
          i,
          lessThan(levels[e.key].areas.length),
          reason: 'bölüm ${e.key}',
        );
      }
    }
  });

  for (final dil in Lang.values) {
    testWithGame<GolgeGame>(
      'bekleyince yazılır, yürüyünce silinir ($dil)',
      GolgeGame.new,
      (game) async {
        S.lang = dil;
        game.onGameResize(Vector2(1280, 720));
        game.debugLoadLevel(17);
        await game.ready();
        for (final g in game.world.children.whereType<Guard>().toList()) {
          g.removeFromParent();
        }
        await game.ready();
        final p = game.player!;
        p.position.setFrom(
          Level.standOn(Vector2(205 * kTile, 39 * kTile), Player.w, Player.h),
        );
        (String, String)? yer;
        for (var i = 0; i < 60 * 60 && yer == null; i++) {
          game.cinematic = false;
          game.update(1 / 60);
          yer = game.narration.debugYer;
        }
        expect(yer, isNotNull);
        expect(yer!.$2, contains('735'));
        expect(
          yer.$1,
          dil == Lang.tr
              ? 'Bilge Kağan Yazıtı'
              : 'The Bilge Khagan Inscription',
        );
        game.controls.keyboard.right = true;
        for (var i = 0; i < 40; i++) {
          game.cinematic = false;
          game.update(1 / 60);
        }
        expect(game.narration.debugYer, isNull);
      },
    );
  }
}
