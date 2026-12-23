// Nuh'un Gemisi'nin görevi: kavuşan her eş sayılır; oyma hayvanlar zemine
// basar ve gölgeleriyle aynı biçimdedir.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/amac.dart';
import 'package:golge/game/ark_animals.dart';
import 'package:golge/game/doku_gemi.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/puzzles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'üç gölge ve terazi: her kavuşan eş sayacı bir artırır',
    GolgeGame.new,
    (game) async {
      game.onGameResize(Vector2(901, 1000));
      game.debugLoadLevel(5);
      await game.ready();
      expect(amacSayisi(game), (0, 4));
      final p = game.world.children.whereType<Pedestal>().toList();
      p.first.matched = true;
      expect(amacSayisi(game), (1, 4));
      for (final e in p) {
        e.matched = true;
      }
      game.world.children.whereType<ArkScale>().first.solved = true;
      expect(amacSayisi(game), (4, 4));
    },
  );

  test('hayvanların ayağı zeminde, başı sağda', () {
    for (final k in ArkAnimal.kinds) {
      final a = ArkAnimal.of(k);
      final b = a.silhouette.getBounds();
      expect(b.bottom, closeTo(0, 1), reason: k);
      expect(a.eye.dx, greaterThan(b.center.dx), reason: k);
      expect(a.silhouette.contains(a.eye), isTrue, reason: '$k gözü');
    }
  });

  test('fırtına güverte boyunca diner', () {
    expect(gemiDinis(360 * kTile.toDouble()), 0);
    expect(gemiDinis(650 * kTile.toDouble()), 1);
    expect(GemiMekan.guvertede(400 * kTile.toDouble(), 200), isTrue);
    expect(GemiMekan.guvertede(200 * kTile.toDouble(), 800), isFalse);
  });
}
