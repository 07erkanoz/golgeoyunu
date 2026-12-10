// Gökyolu uzatması (tools/gokyolu_uzatma.py): Sağanak Adaları, Fener
// Balonları, Yükselen Akımlar.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/mechanics.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 464;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapGokyolu));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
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
    'Sağanak Adaları: yağmur alanı adaları kaplar; adalar gidip gelir',
    GolgeGame.new,
    (game) async {
      await _place(game, _at + 3.0, 7);
      final lv = game.level;
      for (final c in [12, 26, 34, 47]) {
        expect(
          lv.inRain(Vector2((_at + c) * kTile, 6 * kTile.toDouble())),
          isTrue,
          reason: 'sütun $c',
        );
      }
      final rocks = game.world.children
          .whereType<MovingRock>()
          .where((r) => r.position.x > _at * kTile)
          .toList();
      expect(rocks.length, 4);
      final start = {for (final r in rocks) r: r.position.clone()};
      final far = {for (final r in rocks) r: 0.0};
      for (var i = 0; i < 60 * 7; i++) {
        game.update(_dt);
        for (final r in rocks) {
          final d = (r.position - start[r]!).length;
          if (d > far[r]!) far[r] = d;
        }
      }
      expect(far.values.every((d) => d > 2 * kTile), isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Sağanak Adaları: ıslak kanatla boşluk süzülerek geçilmez',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 5.0, 7);
      game.update(_dt);
      final k = game.controls.keyboard..right = true;
      var fell = false;
      for (var i = 0; i < 60 * 6 && !fell; i++) {
        k.jump = true;
        game.update(_dt);
        fell = p.isDead || p.position.y > 14 * kTile;
      }
      expect(fell, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Fener Balonları: saçağın altında bekleyeni fener görmez',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 104.0, 7);
      for (var i = 0; i < 60 * 15; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      expect(p.isDead, isFalse, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Fener Balonları: açıkta bekleyeni fener yakalatır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 101.0, 7);
      var died = false;
      for (var i = 0; i < 60 * 15 && !died; i++) {
        game.update(_dt);
        died = p.isDead;
      }
      expect(died, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Yükselen Akımlar: akımlarla adadan adaya, çöken bulutlardan çıkışa',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 168.0, 7);
      game.update(_dt);
      final k = game.controls.keyboard;
      var ok = false;
      for (var i = 0; i < 60 * 40 && !ok; i++) {
        final x = p.center.x / kTile - _at;
        final y = (p.position.y + Player.h) / kTile;
        // Akımın içinde yükselirken dur, tepeye çıkınca sağa süzül.
        final inR1 = x > 175.2 && x < 176.8 && y > 3.6;
        final inR2 = x > 199.2 && x < 200.8 && y > 6.2;
        k
          ..right = !(inR1 || inR2)
          ..jump = !p.onGround || (p.onGround && (x > 171.5 && x < 173));
        game.update(_dt);
        ok = p.onGround && x > 227 && (y - 8).abs() < 0.3;
        if (p.isDead) break;
      }
      k.release();
      expect(ok, isTrue, reason: _where(p));
    },
  );
}
