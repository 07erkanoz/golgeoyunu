// Göğün Katları uzatması (tools/gok_uzatma.py): Davul Katı, Çolpan Katı
// (çarklar test/gok_katlari_bot_test.dart'ta), Yel Ana'nın Soluğu.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/gorevler_gok.dart';
import 'package:golge/game/heavens.dart';
import 'package:golge/game/kus_yolu.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 385;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapGok));

Future<Player> _place(GolgeGame game, double col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  for (final d in game.world.children.whereType<KamDavulu>()) {
    d
      ..open = true
      ..turn = 1;
  }
  game.cinematic = false;
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  return p;
}

String _where(Player p) =>
    '${(p.center.x / kTile).toStringAsFixed(1)},${((p.position.y + Player.h) / kTile).toStringAsFixed(1)} ${p.isDead ? 'öldü ${p.deathCause}' : p.state.name}';

/// Ayağın altındaki zeminin sağ ucu (dünya x): bulutsa bulutun, kayaysa
/// kayanın ucu.
double _supportEnd(GolgeGame g, Player p) {
  final r = p.riding;
  if (r is DrumCloud) return r.position.x + r.size.x;
  final row = ((p.position.y + Player.h) / kTile + 0.2).floor();
  var c = (p.center.x / kTile).floor();
  while (g.level.solid(c + 1, row)) {
    c++;
  }
  return (c + 1) * kTile.toDouble();
}

/// Davul bulutlarında sağa seker: zeminin ucuna yürür; bulutun üstündeyse
/// vuruştan hemen önce, sabit zemindeyse karşı bulut yanıkken zıplar.
/// [goalCol]..: hedef zemine (satır [goalRow]) varınca true.
bool _drumHop(
  GolgeGame g,
  Player p, {
  required double goalCol,
  required int goalRow,
  double seconds = 40,
}) {
  final k = g.controls.keyboard;
  final drum = g.world.children.whereType<KamDrum>().first;
  DrumCloud? target;
  for (var i = 0; i < seconds * 60; i++) {
    final feet = (p.position.y + Player.h) / kTile;
    if (p.onGround &&
        p.riding is! DrumCloud &&
        p.center.x >= goalCol * kTile &&
        (feet - goalRow - 1).abs() < 0.6) {
      k.release();
      return true;
    }
    if (p.onGround) {
      k
        ..left = false
        ..jump = false;
      target = null;
      DrumCloud? next;
      for (final c in g.world.children.whereType<DrumCloud>()) {
        final dx = c.position.x - p.center.x;
        if (dx > 8 &&
            dx < 7 * kTile &&
            c.position.y > p.position.y - 3 * kTile &&
            (next == null || c.position.x < next.position.x)) {
          next = c;
        }
      }
      if (next == null) {
        // Bulut kalmadı: hedefe yürü (gerekirse kenardan düş).
        k.right = p.center.x < (goalCol + 0.5) * kTile;
      } else {
        final end = _supportEnd(g, p);
        final spot = [
          next.position.x - 1.5 * kTile,
          end - 0.45 * kTile,
        ].reduce((a, b) => a < b ? a : b);
        if (p.center.x < spot - 4) {
          k.right = true;
        } else {
          k.right = false;
          final onCloud = p.riding is DrumCloud;
          final go = onCloud
              ? drum.phase > 0.6 && drum.phase < 0.7
              : next.on && drum.phase < 0.3;
          if (go) {
            k
              ..jump = true
              ..right = true;
            target = next;
          }
        }
      }
    } else {
      // Havada: hedef bulutun ortasına süzül.
      final aimX = target != null
          ? target.position.x + target.size.x / 2
          : (goalCol + 1) * kTile;
      k
        ..right = p.center.x < aimX - 6
        ..left = p.center.x > aimX + 10
        // Hedef bulut yoksa (adaya iniş) süzülür.
        ..jump = p.velocity.y < 0 || target == null;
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
    'Davul Katı: vuruşla buluttan buluta sekilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 5.0, 23);
      game.update(_dt);
      final ok = _drumHop(game, p, goalCol: _at + 36.0, goalRow: 23);
      expect(ok, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Davul Katı: davulu dinlemeden koşan buluttan düşer',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 5.0, 23);
      game.update(_dt);
      final k = game.controls.keyboard..right = true;
      var fell = false;
      for (var i = 0; i < 60 * 8 && !fell; i++) {
        k.jump = p.onGround && i % 25 == 0;
        game.update(_dt);
        fell = p.isDead || p.position.y > 27 * kTile;
      }
      expect(fell, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Davul Katı: ışık nehri yukarı taşır, tepedeki taşa konulur',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 39.0, 23);
      game.update(_dt);
      final k = game.controls.keyboard..right = true;
      var carried = false;
      var landed = false;
      for (var i = 0; i < 60 * 12 && !landed && !p.isDead; i++) {
        game.update(_dt);
        if (game.world.children.whereType<StarStream>().any(
          (s) => s.carrying,
        )) {
          carried = true;
        }
        landed =
            p.onGround &&
            p.center.x > (_at + 66) * kTile &&
            (p.position.y + Player.h) / kTile < 11.6;
      }
      k.release();
      expect(carried, isTrue);
      expect(landed, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Davul Katı: tepedeki bulutlardan Çolpan Katı\'nın adasına inilir',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 67.0, 10);
      game.update(_dt);
      final ok = _drumHop(game, p, goalCol: _at + 87.0, goalRow: 22);
      expect(ok, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Çolpan Katı: aşağı akan nehirle Yel Ana\'nın adasına kayılır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 138.0, 21);
      game.update(_dt);
      final k = game.controls.keyboard..right = true;
      var landed = false;
      for (var i = 0; i < 60 * 10 && !landed && !p.isDead; i++) {
        game.update(_dt);
        landed =
            p.onGround &&
            p.center.x > (_at + 164) * kTile &&
            (p.position.y + Player.h) / kTile < 21.6;
        if (p.center.x > (_at + 167) * kTile) k.right = false;
      }
      k.release();
      expect(landed, isTrue, reason: _where(p));
    },
  );

  testWithGame<GolgeGame>(
    'Yel Ana\'nın Soluğu: akımla yükselip soluğa kapılarak adaya süzülür',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 169.0, 20);
      game.update(_dt);
      final k = game.controls.keyboard;
      var landed = false;
      game.fireflies = 0;
      var fireflies = 0;
      for (var i = 0; i < 60 * 15 && !landed && !p.isDead; i++) {
        final x = p.center.x / kTile - _at;
        final high = p.position.y < 8.5 * kTile;
        k
          // Akıma gir; yükselince sağa süzül, adanın üstünde bırak.
          ..right = (x < 173.2 || high || x > 175.5) && x < 203
          ..left = x > 205
          ..jump = !p.onGround || i < 5;
        game.update(_dt);
        landed =
            p.onGround &&
            x > 194 &&
            x < 221 &&
            (p.position.y + Player.h) / kTile < 13.6;
        fireflies = game.fireflies;
      }
      k.release();
      expect(landed, isTrue, reason: _where(p));
      expect(fireflies, greaterThan(0));
    },
  );

  testWithGame<GolgeGame>(
    'Yel Ana\'nın Soluğu: önden esen soluğun altından bulutlarla çıkışa',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 218.0, 12);
      game.update(_dt);
      final ok = _drumHop(game, p, goalCol: _at + 232.0, goalRow: 23);
      expect(ok, isTrue, reason: _where(p));
    },
  );
}
