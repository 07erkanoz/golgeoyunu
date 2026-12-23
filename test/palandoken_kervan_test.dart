// Palandöken'in üç cevabı: zıpla, çömel, hızlan. Uçurumda ve kayada
// zıplayan, fenerli ipte çömelen oyuncu dağı ölmeden iner.
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/game_rng.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/ski.dart';
import 'package:golge/game/ski_kervan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(int, bool, double, List<String>)> in_({required bool comel}) async {
    GameRng.seed(9);
    final g = GolgeGame()..onGameResize(Vector2(901, 1000));
    g.onLoad();
    g.mount();
    g.debugLoadLevel(9);
    await g.ready();
    var olum = 0, oldu = false, enAz = 1.0, gecti = false;
    final atilan = <AtilanFener>{};
    final yer = <String>[];
    final k = g.controls.keyboard;
    var t = 0;
    for (; t < 60 * 240 && g.levelIndex == 9; t++) {
      g.cinematic = false;
      g.update(1 / 60);
      final p = g.player;
      if (p == null) continue;
      if (p.isDead) {
        if (!oldu) {
          olum++;
          yer.add('${(p.center.x / kTile).round()} ${p.deathCause}');
        }
        oldu = true;
        if (olum > 25) break;
        continue;
      }
      oldu = false;
      final x = p.center.x, v = p.skiSpeed;
      if (x > 1890 * kTile) break;
      final s = g.skiSurface!;
      var zip = false, ip = false, ipUzak = false;
      for (var d = 10.0; d < 40 + v * 0.1; d += 10) {
        if (s.at(x + d) == null) zip = true;
      }
      for (final c in g.world.children) {
        if (c is SkiRock || c is AtilanFener) {
          final d = (c as PositionComponent).position.x - x;
          if (d > 10 && d < 40 + v * 0.12) zip = true;
        }
        if (c is AtilanFener) atilan.add(c);
        if (c is FenerIpi) {
          final d = c.position.x - x;
          if (d > -30 && d < 60 + v * 0.35) ip = true;
          if (d > 0 && d < 380) ipUzak = true;
        }
        if (c is KervanYarisi) {
          enAz = c.ara < enAz ? c.ara : enAz;
          gecti |= c.gecti;
        }
      }
      k
        ..right = true
        ..jump = zip && !ip && p.onGround
        ..down = comel && (ip || (!ipUzak && !zip));
    }
    // ignore: avoid_print
    print('atılan fener ${atilan.length}');
    if (comel) expect(atilan.length, greaterThan(3));
    return (olum, gecti, t / 60, yer);
  }

  test('zıplayıp çömelen dağı iner, kervana yaklaşır', () async {
    final (olum, gecti, sure, yer) = await in_(comel: true);
    // ignore: avoid_print
    print('ölüm $olum $yer, kervan geçildi $gecti, $sure sn');
    expect(olum, lessThanOrEqualTo(2), reason: '$yer');
  }, timeout: const Timeout(Duration(minutes: 6)));

  test('hiç çömelmeyen fenerli ipe takılır', () async {
    final (olum, _, _, _) = await in_(comel: false);
    expect(olum, greaterThan(3));
  }, timeout: const Timeout(Duration(minutes: 6)));
}
