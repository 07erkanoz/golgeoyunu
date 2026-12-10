// Ağrı uzatması (tools/agri_uzatma.py): Buz Gölü, Kurtların Ovası,
// Ayaz Ata'nın Sarayı.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/winter.dart';
import 'package:golge/game/puzzles.dart';

const _dt = 1 / 60;
const _at = 320;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapAgri));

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Buz Gölü: çatırtıyı duyunca sağlam buzda durup sarkıt düşünce koşan geçer',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 8.0, 16);
      game.update(_dt);
      final k = game.controls.keyboard;
      for (var i = 0; i < 60 * 20 && p.center.x < (_at + 63) * kTile; i++) {
        final creaking = game.world.children.whereType<FallingIcicle>().any(
          (c) => c.debugShaking && !c.debugFallen,
        );
        k.right = !creaking;
        game.update(_dt);
        if (p.isDead) break;
      }
      k.release();
      expect(p.isDead, isFalse, reason: _where(p));
      expect(p.center.x, greaterThan((_at + 62) * kTile));
    },
  );

  testWithGame<GolgeGame>('Buz Gölü: ince buzda duran düşer', GolgeGame.new, (
    game,
  ) async {
    final p = await _place(game, _at + 15.0, 16);
    var fell = false;
    for (var i = 0; i < 60 * 8 && !fell; i++) {
      game.update(_dt);
      fell = p.isDead || p.position.y > 18 * kTile;
    }
    expect(fell, isTrue, reason: _where(p));
  });

  testWithGame<GolgeGame>(
    'Kurtların Ovası: karşı yakadaki kurt sana gelirken ince buzu kırıp düşer',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 103.0, 16);
      game.update(_dt);
      final wolf = game.world.children.whereType<Wolf>().reduce(
        (a, b) =>
            (a.position.x - (_at + 111) * kTile).abs() <
                (b.position.x - (_at + 111) * kTile).abs()
            ? a
            : b,
      );
      var fell = false;
      for (var i = 0; i < 60 * 20 && !fell; i++) {
        game.update(_dt);
        fell = wolf.falling || !wolf.isMounted;
      }
      expect(fell, isTrue, reason: 'kurt ${wolf.position.x / kTile - _at}');
      expect(p.isDead, isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'Kurtların Ovası: kurt yüksek kayaya tırmanamaz',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 129.0, 13);
      for (var i = 0; i < 60 * 10; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      expect(p.isDead, isFalse, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Ayaz Ata\'nın Sarayı: kaygan buzda yürünür, sarkıt duranı vurmaz',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 168.0, 16);
      for (final g in game.world.children.whereType<Guard>().toList()) {
        g.removeFromParent();
      }
      game.update(_dt);
      final k = game.controls.keyboard;
      for (var i = 0; i < 60 * 60 && p.center.x < (_at + 233) * kTile; i++) {
        final creaking = game.world.children.whereType<FallingIcicle>().any(
          (c) => c.debugShaking && !c.debugFallen,
        );
        k
          ..right = !creaking
          ..sneak = true;
        game.update(_dt);
        if (p.isDead) break;
      }
      k.release();
      expect(p.isDead, isFalse, reason: _where(p));
      expect(p.center.x, greaterThan((_at + 232) * kTile));
    },
  );
}
