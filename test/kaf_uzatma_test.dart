// Kaf uzatması (tools/kaf_uzatma.py): Talep, Marifet ve İstiğna vadileri.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 266;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapKaf));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
  for (final g in game.world.children.whereType<Guard>().toList()) {
    if (g.position.x > (_at + 160) * kTile) continue;
    g.removeFromParent();
  }
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  return p;
}

void _run(GolgeGame g, double s) {
  for (var t = 0.0; t < s; t += _dt) {
    g.update(_dt);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Talep Vadisi: gölge köprüsünden çömelerek geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 8.0, 17);
      _run(game, 0.3);
      final k = game.controls.keyboard
        ..down = true
        ..right = true;
      for (var i = 0; i < 60 * 12 && p.position.x < (_at + 22) * kTile; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      k
        ..down = false
        ..right = false;
      expect(p.isDead, isFalse);
      expect(p.position.x, greaterThan((_at + 21) * kTile));
    },
  );

  testWithGame<GolgeGame>(
    'Talep Vadisi: kavanozu açık yürüyeni gölge köprüsü tutmaz',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 8.0, 17);
      _run(game, 0.3);
      final k = game.controls.keyboard..right = true;
      var fell = false;
      for (var i = 0; i < 60 * 8 && !fell && !p.isDead; i++) {
        game.update(_dt);
        fell = p.position.y > 19 * kTile;
      }
      k.right = false;
      expect(fell || p.isDead, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Talep Vadisi: rüzgâr süzüleni duvarın tepesine taşır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 23.0, 17);
      _run(game, 0.3);
      final k = game.controls.keyboard
        ..right = true
        ..jump = true;
      var top = false;
      for (var i = 0; i < 60 * 8 && !top; i++) {
        // Akımın içinde yükselirken dur, tepeye varınca sağa süzül.
        k.right =
            !(p.center.x > (_at + 26.2) * kTile && p.position.y > 4.2 * kTile);
        game.update(_dt);
        top = p.onGround && p.position.y + Player.h <= 6 * kTile + 1;
      }
      k
        ..right = false
        ..jump = false;
      expect(
        top,
        isTrue,
        reason: 'sütun ${p.center.x / kTile}, satır ${p.position.y / kTile}',
      );
    },
  );

  testWithGame<GolgeGame>(
    'Marifet Vadisi: kayalar gider gelir',
    GolgeGame.new,
    (game) async {
      await _place(game, _at + 78.0, 17);
      final rocks = game.world.children.whereType<PositionComponent>().where(
        (c) =>
            c.runtimeType.toString().contains('Rock') &&
            c.position.x > (_at + 83) * kTile &&
            c.position.x < (_at + 115) * kTile,
      );
      expect(rocks.length, greaterThanOrEqualTo(3));
      final start = {for (final r in rocks) r: r.position.clone()};
      final far = {for (final r in rocks) r: 0.0};
      for (var i = 0; i < 60 * 6; i++) {
        game.update(_dt);
        for (final r in rocks) {
          final d = (r.position - start[r]!).length;
          if (d > far[r]!) far[r] = d;
        }
      }
      final moved = far.values.where((d) => d > 2 * kTile).length;
      expect(moved, rocks.length);
    },
  );

  testWithGame<GolgeGame>(
    'İstiğna Vadisi: rüzgârla çıkılır, çürük tahtalardan Kandilcilerin üstünden geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 157.0, 17);
      _run(game, 0.3);
      final k = game.controls.keyboard
        ..right = true
        ..jump = true;
      var up = false;
      for (var i = 0; i < 60 * 8 && !up; i++) {
        k.right =
            !(p.center.x > (_at + 160.2) * kTile && p.position.y > 5.5 * kTile);
        game.update(_dt);
        up = p.onGround && p.position.y + Player.h <= 8 * kTile + 1;
      }
      expect(up, isTrue, reason: 'tahtalara çıkamadı');
      k
        ..jump = false
        ..right = true;
      for (var i = 0; i < 60 * 15 && p.center.x < (_at + 214) * kTile; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      k.right = false;
      expect(p.isDead, isFalse);
      expect(p.center.x, greaterThan((_at + 213) * kTile));
      expect(
        p.position.y + Player.h,
        lessThanOrEqualTo(8 * kTile + 1),
        reason: 'durmadan koşan çürük tahtadan düşmemeli',
      );
    },
  );
}
