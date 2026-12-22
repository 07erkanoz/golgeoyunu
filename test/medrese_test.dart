// Palandöken'in sonu: Erzurum ufukta belirir; çıkışta medresenin önündeki
// sahne oynar, sonra sıradaki perde açılır. Sahne geçilebilir.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/erzurum_sehir.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';

void main() {
  final palandoken = levels.indexWhere((l) => l.erzurum > 0);

  Future<void> load(GolgeGame game, int level) async {
    game.onGameResize(Vector2(901, 1000));
    game.debugLoadLevel(level);
    await game.ready();
    game.cinematic = false;
  }

  MedreseSahnesi? sahne(GolgeGame game) =>
      game.camera.viewport.children.whereType<MedreseSahnesi>().firstOrNull;

  /// Koşul sağlanana dek oynatır; [sn] içinde sağlanmazsa false.
  bool until(GolgeGame game, double sn, bool Function() ok) {
    for (var t = 0.0; t < sn; t += 1 / 60) {
      if (ok()) return true;
      game.update(1 / 60);
    }
    return ok();
  }

  test('yalnız Palandöken Erzurum\'da biter', () {
    expect(levels.where((l) => l.erzurum > 0), hasLength(1));
    expect(levels[palandoken].skiSurface, isNotNull);
  });

  testWithGame<GolgeGame>('şehir inişte belirir', GolgeGame.new, (game) async {
    await load(game, palandoken);
    final ufuk = game.world.children.whereType<SehirUfku>().single;
    expect(ufuk.ilk, lessThan(ufuk.son));
    expect(ufuk.son, game.level.exitCell.x ~/ kTile);
  });

  testWithGame<GolgeGame>(
    'sahne sonuna dek oynar, ardından sıradaki perde açılır',
    GolgeGame.new,
    (game) async {
      await load(game, palandoken);
      game.onExitReached();
      expect(until(game, 3, () => sahne(game) != null), isTrue);
      expect(game.narration.perdeOn.value, isTrue, reason: 'Atla görünür');
      expect(
        until(game, MedreseSahnesi.sure + 6, () => game.narration.inCinematic),
        isTrue,
        reason: 'karanlıkta takılmaz',
      );
      expect(sahne(game), isNull);
      expect(game.narration.inScene, isFalse);
    },
  );

  testWithGame<GolgeGame>('Atla sahneyi kısa sürede geçer', GolgeGame.new, (
    game,
  ) async {
    await load(game, palandoken);
    game.onExitReached();
    expect(until(game, 3, () => sahne(game) != null), isTrue);
    until(game, 1, () => false);
    game.narration.skipAll();
    expect(until(game, 3, () => game.narration.inCinematic), isTrue);
  });

  testWithGame<GolgeGame>('öteki bölümler sahnesiz biter', GolgeGame.new, (
    game,
  ) async {
    await load(game, 0);
    game.onExitReached();
    expect(until(game, 5, () => game.narration.inCinematic), isTrue);
    expect(sahne(game), isNull);
  });
}
