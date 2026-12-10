// Kule uzatması (tools/kule_uzatma.py): Kulenin Kuyusu, Taş Asansörler,
// Nöbet Rafı. Yeni kesitler haritanın altında (satır 212-271).
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/legends.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/mechanics.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _b = 212; // eklenen satırların ilki

int get _lv => levels.indexWhere((d) => identical(d.map, kMapKule));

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
    '${(p.center.x / kTile).toStringAsFixed(1)},${((p.position.y + Player.h) / kTile).toStringAsFixed(1)} ${p.isDead ? 'öldü ${p.deathCause}' : p.state.name}';

bool _standsOn(Player p, int row, double c0, double c1) =>
    p.onGround &&
    ((p.position.y + Player.h) / kTile - row).abs() < 0.3 &&
    p.center.x > c0 * kTile &&
    p.center.x < c1 * kTile;

/// [dir] yönünde yürür; [jumpAt] sütununu geçince zıplar; [row] satırındaki
/// zemine ([c0]..[c1]) konunca true.
bool _hop(
  GolgeGame g,
  Player p, {
  required int dir,
  required double jumpAt,
  required int row,
  required double c0,
  required double c1,
  bool Function()? wait,
}) {
  final k = g.controls.keyboard;
  var jumped = false;
  for (var i = 0; i < 60 * 15; i++) {
    if (jumped && _standsOn(p, row, c0, c1)) {
      k.release();
      return true;
    }
    final x = p.center.x / kTile;
    final at = dir > 0 ? x >= jumpAt : x <= jumpAt;
    if (!jumped && p.onGround && wait != null && wait()) {
      k
        ..left = false
        ..right = false;
    } else {
      k
        ..right = dir > 0
        ..left = dir < 0;
      if (!jumped && p.onGround && at) {
        k.jump = true;
        jumped = true;
      } else if (p.velocity.y >= 0) {
        k.jump = false;
      }
      // Hedefin üstüne gelince dur.
      if (jumped && !p.onGround && x > c0 + 0.6 && x < c1 - 0.6) {
        k
          ..right = false
          ..left = false;
      }
    }
    g.update(_dt);
    if (p.isDead) break;
  }
  k.release();
  return false;
}

/// Zincire yürüyüp tepesine tırmanır, tepede zıplayıp [dir] yönündeki
/// zemine geçer.
bool _chain(
  GolgeGame g,
  Player p, {
  required int dir,
  required int row,
  required double c0,
  required double c1,
}) {
  final k = g.controls.keyboard;
  var still = 0;
  var lastY = p.position.y;
  for (var i = 0; i < 60 * 20; i++) {
    if (_standsOn(p, row, c0, c1)) {
      k.release();
      return true;
    }
    still = (p.state == PlayerState.vine && p.position.y == lastY)
        ? still + 1
        : 0;
    lastY = p.position.y;
    final onVine = p.state == PlayerState.vine;
    k
      ..up = true
      ..right = onVine ? (still > 5 && dir > 0) : dir < 0
      ..left = onVine ? (still > 5 && dir < 0) : dir > 0
      ..jump = still > 5;
    if (!onVine && !p.onGround) {
      // Zincirden atlayınca hedefe süzül.
      k
        ..right = dir > 0
        ..left = dir < 0
        ..up = false;
    }
    g.update(_dt);
    if (p.isDead) break;
  }
  k.release();
  return false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>('bölüm kulenin kuyusunda başlar', GolgeGame.new, (
    game,
  ) async {
    game.debugLoadLevel(_lv);
    await game.ready();
    expect(game.player!.position.y / kTile, greaterThan(_b + 50));
  });

  testWithGame<GolgeGame>(
    'Kulenin Kuyusu: baca sönükken basamaklardan geçilir, zincirle rafa çıkılır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, 5.0, _b + 57);
      game.update(_dt);
      final vent = game.world.children.whereType<FireVent>().reduce(
        (a, b) =>
            (a.position - Vector2(19.5 * kTile, (_b + 54) * kTile)).length <
                (b.position - Vector2(19.5 * kTile, (_b + 54) * kTile)).length
            ? a
            : b,
      );
      expect(
        _hop(game, p, dir: 1, jumpAt: 6.5, row: _b + 56, c0: 8, c1: 14),
        isTrue,
        reason: '1. basamak ${_where(p)}',
      );
      // Bacalı basamak: baca sönükken (yanmaya hazırlanmıyorken) atla.
      expect(
        _hop(
          game,
          p,
          dir: 1,
          jumpAt: 13.2,
          row: _b + 54,
          c0: 18.2,
          c1: 21,
          wait: () => vent.heat > 0 || vent.burning,
        ),
        isTrue,
        reason: 'bacalı basamak ${_where(p)}',
      );
      expect(
        _hop(game, p, dir: 1, jumpAt: 20.2, row: _b + 52, c0: 22, c1: 27),
        isTrue,
        reason: '3. basamak ${_where(p)}',
      );
      expect(
        _chain(game, p, dir: -1, row: _b + 43, c0: 18, c1: 27),
        isTrue,
        reason: 'zincir ${_where(p)}',
      );
      expect(p.isDead, isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'Kulenin Kuyusu: yanan bacanın alevi öldürür',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, 19.0, _b + 53);
      var died = false;
      for (var i = 0; i < 60 * 6 && !died; i++) {
        game.update(_dt);
        died = p.isDead;
      }
      expect(died, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Taş Asansörler: üç kaya kat kat yukarı taşır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, 8.0, _b + 38);
      game.update(_dt);
      final rocks =
          game.world.children
              .whereType<MovingRock>()
              .where((r) => r.position.y > (_b + 20) * kTile)
              .toList()
            ..sort((a, b) => a.position.x.compareTo(b.position.x));
      expect(rocks.length, 3);
      final k = game.controls.keyboard;
      // Kayaların haritadaki satırı (en alçak yeri), sütun sırasıyla.
      final origin = {
        rocks[0]: (_b + 38) * kTile.toDouble(),
        rocks[1]: (_b + 29) * kTile.toDouble(),
        rocks[2]: (_b + 34) * kTile.toDouble(),
      };
      // Kayaya bin, tepede rafa atla.
      bool ride(MovingRock rock, int dir, int row, double c0, double c1) {
        final startY = origin[rock]!;
        for (var i = 0; i < 60 * 20; i++) {
          if (_standsOn(p, row, c0, c1)) {
            k.release();
            return true;
          }
          final onRock = p.riding == rock;
          final rx = rock.position.x + rock.size.x / 2;
          // Kaya aşağıdayken üstüne geç; yukarı varınca rafa atla.
          final top = rock.position.y <= startY - 3.9 * kTile;
          if (!onRock && p.onGround) {
            final low = rock.position.y >= startY - 0.2 * kTile;
            final near = (p.center.x - rx).abs() < 2.4 * kTile;
            k
              ..right = !near && rx > p.center.x
              ..left = !near && rx < p.center.x
              ..jump = near && low;
            if (near && low) {
              k
                ..right = rx > p.center.x
                ..left = rx < p.center.x;
            }
          } else if (onRock) {
            k
              ..right = top && dir > 0
              ..left = top && dir < 0
              ..jump = top;
            if (!top) {
              k
                ..right = p.center.x < rx - 6
                ..left = p.center.x > rx + 6;
            }
          } else {
            k.jump = p.velocity.y < 0;
          }
          game.update(_dt);
          if (p.isDead) break;
        }
        k.release();
        return false;
      }

      expect(
        ride(rocks[0], 1, _b + 35, 13, 19),
        isTrue,
        reason: '1. kaya ${_where(p)}',
      );
      expect(
        ride(rocks[2], 1, _b + 31, 22, 27),
        isTrue,
        reason: '2. kaya ${_where(p)}',
      );
      expect(
        ride(rocks[1], -1, _b + 26, 9, 16),
        isTrue,
        reason: '3. kaya ${_where(p)}',
      );
    },
  );

  testWithGame<GolgeGame>(
    'Nöbet Rafı: zincir zindanın tabanından eski başlangıç odasına çıkar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, 24.0, _b + 13);
      game.update(_dt);
      expect(
        _chain(game, p, dir: -1, row: 210, c0: 2, c1: 26),
        isTrue,
        reason: _where(p),
      );
    },
  );
}
