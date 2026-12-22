// Derinkuyu'nun son salonu: sandık sete itilir, kol çıkışın kapısını açar.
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
const _at = 195;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapDerinkuyu));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
  for (final g in game.world.children.whereType<Guard>().toList()) {
    g.removeFromParent();
  }
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  return p;
}

String _where(Player p) =>
    '${(p.center.x / kTile - _at).toStringAsFixed(1)},${((p.position.y + Player.h) / kTile).toStringAsFixed(1)} ${p.isDead ? 'öldü ${p.deathCause}' : p.state.name}';

void _run(GolgeGame g, double s) {
  for (var t = 0.0; t < s; t += _dt) {
    g.update(_dt);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Son salon: sandık tezgâha itilir, kol kapıyı açar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 191.0, 7);
      game.update(_dt);
      final crate = game.world.children.whereType<Crate>().reduce(
        (a, b) =>
            (a.position.x - (_at + 193) * kTile).abs() <
                (b.position.x - (_at + 193) * kTile).abs()
            ? a
            : b,
      );
      final k = game.controls.keyboard..right = true;
      for (
        var i = 0;
        i < 600 && crate.position.x < (_at + 195) * kTile - 1;
        i++
      ) {
        game.update(_dt);
      }
      k.right = false;
      expect(crate.position.x, greaterThan((_at + 194.9) * kTile));
      _run(game, 0.2);
      k
        ..jump = true
        ..right = true;
      for (
        var i = 0;
        i < 60 && !(p.onGround && p.position.y < 6.5 * kTile);
        i++
      ) {
        game.update(_dt);
        if (p.position.x > crate.position.x + 4) k.right = false;
      }
      k
        ..jump = false
        ..right = false;
      _run(game, 0.2);
      // Tezgâha tutunup çık.
      k
        ..jump = true
        ..right = true;
      var up = false;
      for (var i = 0; i < 180 && !up; i++) {
        k.up = p.state == PlayerState.hang;
        game.update(_dt);
        if (p.onGround && p.position.y + Player.h <= 4 * kTile + 1) up = true;
        if (p.onGround && i > 20) k.jump = false;
      }
      k.release();
      expect(up, isTrue, reason: 'tezgâh ${_where(p)}');
      for (var i = 0; i < 240 && p.center.x < (_at + 198.3) * kTile; i++) {
        k.right = true;
        game.update(_dt);
      }
      k.right = false;
      _run(game, 0.3);
      for (var i = 0; i < 120 && p.center.x > (_at + 198.9) * kTile; i++) {
        k.left = true;
        game.update(_dt);
      }
      k
        ..left = false
        ..up = true;
      _run(game, 0.2);
      k.up = false;
      _run(game, 3);
      final gate = game.world.children.whereType<Gate>().reduce(
        (a, b) =>
            (a.position.x - (_at + 206) * kTile).abs() <
                (b.position.x - (_at + 206) * kTile).abs()
            ? a
            : b,
      );
      expect(gate.opening, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Son salon: tezgâha yerden çıkılmaz',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 194.0, 7);
      game.world.children.whereType<Crate>().forEach((c) {
        if ((c.position.x / kTile - _at - 193).abs() < 2) c.removeFromParent();
      });
      await game.ready();
      final k = game.controls.keyboard
        ..jump = true
        ..right = true;
      var up = false;
      for (var i = 0; i < 180 && !up; i++) {
        k.up = p.state == PlayerState.hang;
        game.update(_dt);
        if (p.onGround && p.position.y + Player.h <= 4 * kTile + 1) up = true;
        if (p.onGround && i > 20) k.jump = false;
      }
      expect(up, isFalse);
    },
  );
}
