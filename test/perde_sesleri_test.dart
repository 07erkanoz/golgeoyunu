// Perde efekt sesleri: sahnenin olaylarına bağlı sesler bir kez, doğru
// sırada çalar; satır atlanınca o satırın sesleri susar.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/audio.dart';
import 'package:golge/game/game_rng.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/perde.dart';
import 'package:golge/game/perde_sesleri.dart';

GolgeGame _yeniOyun() {
  GameRng.seed(7);
  return GolgeGame();
}

void main() {
  test('her perde sesi yüklenen bir efekt', () {
    for (final e in perdeCues.entries) {
      for (final c in e.value) {
        expect(
          GameAudio.isEffect(c.sound),
          isTrue,
          reason: '${e.key.name}: ${c.sound}',
        );
        expect(c.volume, inInclusiveRange(0.0, 1.0));
        if (c.every > 0) expect(c.until, greaterThan(c.u));
      }
    }
  });

  test('tek seferlik ses eşiği geçen karede bir kez çalar', () {
    List<String> at(double a, double b) => [
      for (final c in perdeCuesBetween(PerdeScene.gods, a, b, 0, 0)) c.sound,
    ];
    expect(at(2.50, 2.55), contains('thunder'));
    expect(at(2.55, 2.56), isNot(contains('thunder')));
    expect(at(2.40, 2.50), isNot(contains('thunder')));
  });

  test('yinelenen ses yalnız aralığında, her vuruşta bir kez', () {
    var n = 0;
    const dt = 1 / 60;
    // Ergenekon, satır 3: çekiç time·0,9'da iner; 0,8 satır ≈ 5 sn.
    for (var i = 0; i < 600; i++) {
      final t0 = i * dt, t1 = t0 + dt;
      final u0 = 3.0 + t0 / 6, u1 = 3.0 + t1 / 6;
      n += perdeCuesBetween(
        PerdeScene.ergenekon,
        u0,
        u1,
        t0,
        t1,
      ).where((c) => c.sound == 'bell').length;
    }
    // u 3,02 → 3,82 arası ≈ 4,8 sn: 4–5 vuruş.
    expect(n, inInclusiveRange(4, 5));
  });

  testWithGame<GolgeGame>(
    'perde oynarken deprem sesi bir kez çalar',
    _yeniOyun,
    (game) async {
      game.onGameResize(Vector2(1280, 720));
      game.debugLoadLevel(0);
      await game.ready();
      final n = game.narration;
      final sesler = <String>[];
      n.debugOnCue = sesler.add;
      n.playCinematic(
        const ['Bir.', 'İki.', 'Üç.', 'Dört.', 'Beş.'],
        () {},
        scene: PerdeScene.gods,
      );
      for (var i = 0; i < 60 * 60 && n.inCinematic; i++) {
        game.update(1 / 60);
      }
      expect(sesler.where((s) => s == 'thunder').length, 1);
      expect(
        sesler,
        containsAllInOrder(['grind', 'thunder', 'crumble', 'land']),
      );
    },
  );

  testWithGame<GolgeGame>('atlanan satırın sesleri çalmaz', _yeniOyun, (
    game,
  ) async {
    game.onGameResize(Vector2(1280, 720));
    game.debugLoadLevel(0);
    await game.ready();
    final n = game.narration;
    final sesler = <String>[];
    n.debugOnCue = sesler.add;
    n.playCinematic(
      const ['Bir.', 'İki.', 'Üç.', 'Dört.', 'Beş.'],
      () {},
      scene: PerdeScene.gods,
    );
    // Satır 2'nin başına dek oynat, sonra atla: deprem (2,55) duyulmaz.
    while (n.sceneProgress < 2.05) {
      game.update(1 / 60);
    }
    n.skip();
    while (n.inCinematic && n.sceneProgress < 3.0) {
      game.update(1 / 60);
    }
    expect(sesler, isNot(contains('thunder')));
  });
}
