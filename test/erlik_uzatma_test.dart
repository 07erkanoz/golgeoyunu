// Erlik uzatması (tools/erlik_uzatma.py): Ağu Irmağı, Kara Zindan,
// Ölüler Köprüsü.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/erlik.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 297;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapErlik));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
  for (final k in game.world.children.whereType<Kormos>().toList()) {
    k.removeFromParent();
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

T _near<T extends PositionComponent>(GolgeGame g, double x) {
  final all = g.world.children.whereType<T>().toList()
    ..sort(
      (a, b) => (a.position.x - x).abs().compareTo((b.position.x - x).abs()),
    );
  return all.first;
}

/// Sağa yürür; ayağının altı gölge tahtasıysa çömelip kavanozu örter,
/// ışık tahtasıysa açar.
bool _crossPlanks(GolgeGame g, Player p, double goalCol) {
  final k = g.controls.keyboard..right = true;
  final map = g.level.def.map;
  for (var i = 0; i < 60 * 30 && p.center.x < goalCol * kTile; i++) {
    // Bir adım önündeki tahtaya göre.
    final ahead = ((p.center.x + 12) / kTile).floor();
    k.down = map[31][ahead] == 'n';
    g.update(_dt);
    if (const bool.fromEnvironment('IZ') && i % 6 == 0) {
      // ignore: avoid_print
      print(
        'x=${(p.center.x / kTile - _at).toStringAsFixed(2)} y=${(p.position.y / kTile).toStringAsFixed(2)} cr=${p.crouching} zemin=${p.onGround} alt=${map[31][(p.center.x / kTile).floor()]}',
      );
    }
    if (p.isDead) break;
  }
  k
    ..right = false
    ..down = false;
  return !p.isDead && p.center.x >= goalCol * kTile;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Ağu Irmağı: kavanozu açıp örterek tahtalardan geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 9.0, 30);
      _run(game, 0.3);
      expect(_crossPlanks(game, p, _at + 36.5), isTrue, reason: 'ilk yarı');
      expect(_crossPlanks(game, p, _at + 60.0), isTrue, reason: 'ikinci yarı');
    },
  );

  testWithGame<GolgeGame>(
    'Ağu Irmağı: kavanozu hep açık yürüyen ırmağa düşer',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 9.0, 30);
      _run(game, 0.3);
      game.controls.keyboard.right = true;
      for (var i = 0; i < 60 * 8 && !p.isDead; i++) {
        game.update(_dt);
      }
      expect(p.isDead, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Kara Zindan: ışık basamaklarıyla birinci kafese, zincirle ikinciye; kapılar açılır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 86.0, 30);
      _run(game, 0.3);
      final k = game.controls.keyboard;
      // Basamaklar: her birinde bir sıçrayış.
      var onShelf = false;
      for (var i = 0; i < 60 * 8 && !onShelf; i++) {
        // Her basamağın önünde bir sıçrayış (yerde, ilgili aralıkta).
        final x = p.center.x / kTile - _at;
        final at =
            (x > 88.6 && x < 89.6) ||
            (x > 91.0 && x < 91.9) ||
            (x > 95.0 && x < 95.9);
        k
          ..right = p.center.x < (_at + 101.4) * kTile
          ..jump = (p.onGround && at) || (!p.onGround && p.velocity.y < 0);
        game.update(_dt);
        onShelf =
            p.onGround &&
            p.position.y + Player.h <= 25 * kTile + 1 &&
            p.center.x > (_at + 99) * kTile;
      }
      k
        ..right = false
        ..jump = false;
      expect(
        onShelf,
        isTrue,
        reason: 'raf: ${p.center.x / kTile} ${p.position.y / kTile}',
      );
      for (
        var i = 0;
        i < 120 && (p.center.x - (_at + 101.5) * kTile).abs() > 8;
        i++
      ) {
        k
          ..right = p.center.x < (_at + 101.5) * kTile
          ..left = p.center.x > (_at + 101.5) * kTile;
        game.update(_dt);
      }
      k
        ..right = false
        ..left = false
        ..up = true;
      _run(game, 0.2);
      k.up = false;
      _run(game, 3);
      expect(
        _near<Gate>(game, (_at + 118) * kTile.toDouble()).opening,
        isTrue,
        reason: 'birinci kapı',
      );
      // İkinci kafes: zincir.
      var top = false;
      var still = 0;
      var lastY = p.position.y;
      for (var i = 0; i < 60 * 15 && !top; i++) {
        still = (p.state == PlayerState.vine && p.position.y == lastY)
            ? still + 1
            : 0;
        lastY = p.position.y;
        k
          ..right = true
          ..up = p.center.x > (_at + 136) * kTile
          ..jump = still > 5;
        game.update(_dt);
        top =
            p.onGround &&
            p.position.y + Player.h <= 25 * kTile + 1 &&
            p.center.x > (_at + 138) * kTile;
      }
      k
        ..right = false
        ..up = false
        ..jump = false;
      expect(top, isTrue, reason: 'ikinci raf');
      for (
        var i = 0;
        i < 120 && (p.center.x - (_at + 141.5) * kTile).abs() > 8;
        i++
      ) {
        k
          ..right = p.center.x < (_at + 141.5) * kTile
          ..left = p.center.x > (_at + 141.5) * kTile;
        game.update(_dt);
      }
      k
        ..right = false
        ..left = false
        ..up = true;
      _run(game, 0.2);
      k.up = false;
      _run(game, 3);
      expect(
        _near<Gate>(game, (_at + 150) * kTile.toDouble()).opening,
        isTrue,
        reason: 'ikinci kapı',
      );
    },
  );

  testWithGame<GolgeGame>(
    'Ölüler Köprüsü: parmak ucunda üç kıl köprü geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 164.0, 30);
      _run(game, 0.3);
      final k = game.controls.keyboard
        ..sneak = true
        ..right = true;
      for (var i = 0; i < 60 * 60 && p.center.x < (_at + 220) * kTile; i++) {
        game.update(_dt);
        if (p.isDead) break;
      }
      k
        ..sneak = false
        ..right = false;
      expect(p.isDead, isFalse);
      expect(p.center.x, greaterThan((_at + 219) * kTile));
    },
  );
}
