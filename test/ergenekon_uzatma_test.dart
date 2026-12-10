// Ergenekon uzatması (tools/ergenekon_uzatma.py): Kızgın Merdiven, Kurt
// İzi, Demir Dağın Yamacı.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/ergenekon.dart';

const _dt = 1 / 60;
const _at = 143;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapErgenekon));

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

/// Genel tırmanıcı: sağa gider; önde duvar ya da boşluk varsa zıplar,
/// zincire tırmanır, zincirin tepesinde sağa atlar. [wait] true iken
/// yerde bekler.
bool _climb(
  GolgeGame g,
  Player p, {
  required double goal,
  required int goalRow,
  bool Function()? wait,
  double seconds = 60,
}) {
  final k = g.controls.keyboard;
  final lv = g.level;
  var still = 0;
  var lastY = p.position.y;
  for (var i = 0; i < seconds * 60; i++) {
    final feet = (p.position.y + Player.h) / kTile;
    if (p.onGround &&
        p.center.x > goal * kTile &&
        (feet - goalRow - 1).abs() < 0.3) {
      k.release();
      return true;
    }
    still = (p.state == PlayerState.vine && p.position.y == lastY)
        ? still + 1
        : 0;
    lastY = p.position.y;
    final onVine = p.state == PlayerState.vine;
    final leaping = !onVine && !p.onGround;
    if (p.onGround && wait != null && wait()) {
      k
        ..right = false
        ..jump = false
        ..up = false;
    } else {
      final ahead = ((p.center.x + 14) / kTile).floor();
      final row = (feet - 0.5).floor();
      final wall = lv.solid(ahead, row);
      final gap = !lv.solid(ahead, row + 1) && lv.cell(ahead, row + 1) != '|';
      k
        ..right = true
        ..up = !leaping
        ..jump =
            still > 5 ||
            (p.onGround && (wall || gap)) ||
            (leaping && p.velocity.y < 0);
    }
    g.update(_dt);
    if (p.isDead) break;
  }
  k.release();
  return false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Kızgın Merdiven: kanal soğuyunca basamak basamak çıkılır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 7.0, 34);
      game.update(_dt);
      final chans = game.world.children
          .whereType<MoltenChannel>()
          .where(
            (c) =>
                c.position.x > _at * kTile && c.position.x < (_at + 52) * kTile,
          )
          .toList();
      expect(chans.length, 5);
      final coolFor = {for (final c in chans) c: c.molten ? -1.0 : 99.0};
      // Önündeki kanal yeni soğumadıysa bekle.
      bool wait() {
        for (final c in chans) {
          final dx = c.position.x - p.center.x;
          if (dx > 0 && dx < 2.2 * kTile) {
            final t = coolFor[c]!;
            return t < 0 || t > 1.4;
          }
        }
        return false;
      }

      var ok = false;
      for (var i = 0; i < 60 * 60 && !ok && !p.isDead; i++) {
        for (final c in chans) {
          coolFor[c] = c.molten
              ? -1.0
              : (coolFor[c]! < 0 ? 0.0 : coolFor[c]! + _dt);
        }
        ok = _climb(
          game,
          p,
          goal: _at + 53.5,
          goalRow: 34,
          wait: wait,
          seconds: _dt,
        );
      }
      expect(ok, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Kurt İzi: çukurların üstünden atlayarak sisli tarla geçilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 78.0, 34);
      game.update(_dt);
      expect(
        _climb(game, p, goal: _at + 135.0, goalRow: 34),
        isTrue,
        reason: _where(p),
      );
    },
  );

  testWithGame<GolgeGame>(
    'Demir Dağın Yamacı: zincirler ve çöken taşlarla yamaç aşılır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 146.0, 34);
      game.update(_dt);
      expect(
        _climb(game, p, goal: _at + 185.5, goalRow: 34),
        isTrue,
        reason: _where(p),
      );
    },
  );
}
