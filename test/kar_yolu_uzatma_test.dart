// Kar Yolu uzatması (tools/kar_yolu_uzatma.py): Donmuş Çağlayan, Kervan
// Köprüsü, Derbent Kapısı.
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
const _at = 341;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapKarYolu));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
  game.blizzard = 0;
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  return p;
}

String _where(Player p) =>
    '${(p.center.x / kTile - _at).toStringAsFixed(1)},${((p.position.y + Player.h) / kTile).toStringAsFixed(1)} ${p.isDead ? 'öldü ${p.deathCause}' : p.state.name}';

Guard _guardNear(GolgeGame g, double col) =>
    g.world.children.whereType<Guard>().reduce(
      (a, b) =>
          (a.position.x - col * kTile).abs() <
              (b.position.x - col * kTile).abs()
          ? a
          : b,
    );

void _run(GolgeGame g, double s) {
  for (var t = 0.0; t < s; t += _dt) {
    g.update(_dt);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Donmuş Çağlayan: buz basamaklar ve zincirle tepeye, ince buz köprüden koşarak',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 7.0, 19);
      game.update(_dt);
      final k = game.controls.keyboard;
      var still = 0;
      var lastY = p.position.y;
      for (var i = 0; i < 60 * 25 && p.center.x < (_at + 54) * kTile; i++) {
        still = (p.state == PlayerState.vine && p.position.y == lastY)
            ? still + 1
            : 0;
        lastY = p.position.y;
        final x = p.center.x / kTile - _at;
        final onVine = p.state == PlayerState.vine;
        // Basamakların ucunda zıpla; zincire tırman, tepede sağa atla.
        final edge =
            p.onGround &&
            ((x > 12.6 && x < 13.6) ||
                (x > 17.6 && x < 18.6) ||
                (x > 22.4 && x < 23.6));
        k
          ..right = !onVine || still > 5
          ..up = x > 24 && x < 26.5
          ..jump = edge || still > 5 || (!p.onGround && p.velocity.y < 0);
        game.update(_dt);
        if (p.isDead) break;
      }
      k.release();
      expect(p.isDead, isFalse, reason: _where(p));
      expect(p.center.x, greaterThan((_at + 53) * kTile), reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Kervan Köprüsü: çürük tahtalar Sâye\'yi taşır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 79.0, 19);
      _guardNear(game, _at + 132).removeFromParent();
      game.update(_dt);
      final k = game.controls.keyboard..right = true;
      for (var i = 0; i < 60 * 20 && p.center.x < (_at + 130) * kTile; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      k.release();
      expect(p.isDead, isFalse, reason: _where(p));
      expect(p.center.x, greaterThan((_at + 129) * kTile));
    },
  );

  testWithGame<GolgeGame>(
    'Kervan Köprüsü: ateşböceğine yönelen Kandilci çürük tahtadan düşer',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 79.0, 19);
      game.update(_dt);
      final guard = _guardNear(game, _at + 132);
      // Ateşböceği köprünün ucuna, Kandilcinin önüne.
      game.world.add(
        FireflyLure(Vector2((_at + 126) * kTile, 18 * kTile.toDouble()), -1),
      );
      await game.ready();
      var fell = false;
      for (var i = 0; i < 60 * 15 && !fell; i++) {
        game.update(_dt);
        fell = guard.falling || !guard.isMounted;
      }
      expect(fell, isTrue, reason: 'Kandilci ${guard.position / kTile}');
      expect(p.isDead, isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'Derbent Kapısı: Kandilci ateşböceğine dalınca kol çekilir, kapı açılır',
    GolgeGame.new,
    (game) async {
      // Gölgede çömel, ateşböceğini geriye sal: Kandilci ışığa gelirken
      // saklanan Sâye'nin yanından geçer, uzaklaşır.
      final p = await _place(game, _at + 182.5, 19);
      game.update(_dt);
      final guard = _guardNear(game, _at + 190);
      game.controls.keyboard.down = true;
      _run(game, 0.5);
      game.world.add(
        FireflyLure(Vector2((_at + 176) * kTile, 18 * kTile.toDouble()), -1),
      );
      await game.ready();
      for (
        var i = 0;
        i < 60 * 12 && guard.position.x > (_at + 178.5) * kTile;
        i++
      ) {
        game.update(_dt);
      }
      game.controls.keyboard.down = false;
      final k = game.controls.keyboard..right = true;
      for (var i = 0; i < 60 * 10 && p.center.x < (_at + 186.3) * kTile; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      k
        ..right = false
        ..up = true;
      _run(game, 0.2);
      k.up = false;
      _run(game, 2);
      expect(p.isDead, isFalse, reason: '${_where(p)} ${guard.state}');
      final gate = game.world.children.whereType<Gate>().reduce(
        (a, b) =>
            (a.position.x - (_at + 194) * kTile).abs() <
                (b.position.x - (_at + 194) * kTile).abs()
            ? a
            : b,
      );
      expect(gate.opening, isTrue);
    },
  );
}
