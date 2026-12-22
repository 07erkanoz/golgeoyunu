// Gölge köprüsü (Peri Bacaları): çıkış zincirinin önünde uçurum. Gölge
// boşlukta da yürür, ardında mürekkep tahtalar kalır; Sâye peşinden geçer.
// Gölge dönünce tahtalar az sonra dağılır.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/shadow_decoy.dart';

Future<(ShadowStone, List<InkPlank>)> _setup(GolgeGame game) async {
  game.onGameResize(Vector2(1280, 720));
  final li = levels.indexWhere((d) => d.shadowBridges.isNotEmpty);
  expect(li, greaterThanOrEqualTo(0));
  game.debugLoadLevel(li);
  await game.ready();
  game.cinematic = false;
  game.update(1 / 60);
  final planks = game.world.children.whereType<InkPlank>().toList()
    ..sort((a, b) => a.position.x.compareTo(b.position.x));
  final stone = game.world.children.whereType<ShadowStone>().reduce(
    (a, b) =>
        (a.position.x - planks.first.position.x).abs() <
            (b.position.x - planks.first.position.x).abs()
        ? a
        : b,
  );
  final p = game.player!;
  p.position.setValues(
    stone.position.x - Player.w / 2,
    stone.position.y - Player.h,
  );
  p.velocity.setZero();
  for (var i = 0; i < 20; i++) {
    game.update(1 / 60);
  }
  expect(p.onGround, isTrue);
  return (stone, planks);
}

void main() {
  testWithGame<GolgeGame>('gölgesiz uçuruma yürüyen düşer', GolgeGame.new, (
    game,
  ) async {
    final (_, planks) = await _setup(game);
    final p = game.player!;
    game.controls.keyboard.right = true;
    var died = false;
    for (var i = 0; i < 60 * 5 && !died; i++) {
      game.update(1 / 60);
      game.cinematic = false;
      if (p.isDead) died = true;
    }
    expect(died, isTrue);
    expect(planks.every((k) => !k.laid), isTrue);
  });

  testWithGame<GolgeGame>(
    'gölge boşlukta yürür, köprü kurulur, Sâye geçer; köprü sonra dağılır',
    GolgeGame.new,
    (game) async {
      final (stone, planks) = await _setup(game);
      final p = game.player!;
      game.controls.keyboard.right = true;
      game.update(1 / 60);
      game.controls.keyboard.right = false;
      p.position.x = stone.position.x - Player.w / 2;
      stone.use();
      // Gölgeyi uçurumun üstünden yürüt: ardında mürekkep köprü kalır.
      game.controls.keyboard.right = true;
      for (var i = 0; i < 60 * 8 && !planks.last.laid; i++) {
        game.update(1 / 60);
      }
      game.controls.keyboard.right = false;
      expect(planks.every((k) => k.laid), isTrue, reason: 'köprü tamam');
      // Gölgeyi bırak, Sâye köprüden geçsin.
      game.controls.queueShadow();
      game.update(1 / 60);
      game.controls.keyboard.right = true;
      for (var i = 0; i < 60 * 3; i++) {
        game.update(1 / 60);
        game.cinematic = false;
      }
      game.controls.keyboard.right = false;
      expect(p.isDead, isFalse);
      expect(
        p.center.x,
        greaterThan(planks.last.position.x + kTile),
        reason: 'uçurumu geçti',
      );
      for (var i = 0; i < 60 * 16 && p.shadowSent; i++) {
        game.update(1 / 60);
      }
      expect(p.shadowSent, isFalse);
      for (var i = 0; i < 60 * 3; i++) {
        game.update(1 / 60);
      }
      expect(planks.every((k) => !k.laid), isTrue, reason: 'köprü dağıldı');
    },
  );

  testWithGame<GolgeGame>(
    'taşa ilk yaklaşınca gölge kendisi gösterir, söz söylenir',
    GolgeGame.new,
    (game) async {
      final (_, planks) = await _setup(game);
      final p = game.player!;
      var guided = p.shadowGuiding;
      var most = 0;
      for (var i = 0; i < 60 * 6; i++) {
        game.update(1 / 60);
        game.cinematic = false;
        guided |= p.shadowGuiding;
        final n = planks.where((k) => k.laid).length;
        if (n > most) most = n;
      }
      expect(guided, isTrue);
      expect(game.debugOnceSeen('intro:shadowBridge'), isTrue);
      expect(most, inInclusiveRange(3, planks.length - 1));
      expect(p.isDead, isFalse);
      for (var i = 0; i < 60 * 4; i++) {
        game.update(1 / 60);
      }
      expect(planks.any((k) => k.laid), isFalse, reason: 'iz silinir');
    },
  );

  // Telefonda oyuncunun yaptığı: ↑, sonra çubuğu sağa basılı tutmak (parmak
  // biraz yukarı kayar). Başka hiçbir şey bilmesi gerekmez.
  testWithGame<GolgeGame>(
    'dokunmatikte ↑ sonra yalnız sağa itmek köprüyü geçirir',
    GolgeGame.new,
    (game) async {
      final (stone, planks) = await _setup(game);
      final p = game.player!;
      for (var i = 0; i < 60 * 8; i++) {
        game.update(1 / 60);
        game.cinematic = false;
      }
      final t = game.controls.touch;
      t
        ..up = true
        ..stick = const Offset(0, -0.8);
      for (var i = 0; i < 8; i++) {
        game.update(1 / 60);
      }
      expect(p.steeringShadow, isTrue, reason: 'çubuk yukarı: gölge gider');
      t.release();
      for (var i = 0; i < 5; i++) {
        game.update(1 / 60);
      }
      final far = planks.last.position.x + 2 * kTile;
      for (var i = 0; i < 60 * 12 && !p.isDead && p.center.x < far; i++) {
        t
          ..right = true
          ..up = i % 90 > 40
          ..stick = Offset(0.8, i % 90 > 40 ? -0.5 : 0);
        game.update(1 / 60);
        game.cinematic = false;
      }
      t.release();
      expect(stone.isMounted, isTrue);
      expect(p.isDead, isFalse);
      expect(p.center.x, greaterThanOrEqualTo(far));
    },
  );
}
