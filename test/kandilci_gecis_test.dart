// Kandilci geçilebilir olmalı: ışığa dalmışken yanından yürüyerek, koşarak
// geçilir; kovalamıyorsa üstünden atlanır. Kandilci yerinde durur, oyuncu
// gerçek tuşlarla oynar.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/player.dart';

const _hz = int.fromEnvironment('HZ', defaultValue: 60);
const _dt = 1 / _hz;

/// Düz, engelsiz bir oda: solda Sâye, sağda bir Kandilci.
final _oda = [
  '#' * 70,
  for (var r = 0; r < 9; r++) '#${'.' * 68}#',
  '#.P${'.' * 37}G${'.' * 26}E.#',
  '#' * 70,
];

/// Sâye'yi Kandilci'nin [ara] kadar soluna koyar.
Future<(Player, Guard)> _kur(GolgeGame g, double ara, {int yon = -1}) async {
  GolgeGame.debugLevels = [
    LevelDef(title: 'ODA', subtitle: '', theme: levels.first.theme, map: _oda),
  ];
  g.onGameResize(Vector2(901, 1000));
  g.debugLoadLevel(0);
  await g.ready();
  g.cinematic = false;
  final k = g.world.children.whereType<Guard>().single;
  final p = g.player!;
  p.position.setValues(
    k.center.x - ara - Player.w / 2,
    k.position.y + Guard.gh - Player.h,
  );
  p.velocity.setZero();
  k.facing = yon;
  g.fireflies = 5;
  return (p, k);
}

void main() {
  tearDown(() => GolgeGame.debugLevels = null);

  for (final usul in [false, true]) {
    for (final ara in [120.0, 200.0, 280.0]) {
      for (final kez in [1, 2, 3]) {
        testWithGame<GolgeGame>(
          'ışığa dalan Kandilci\'nin yanından geçilir '
          '(${usul ? 'usulca' : 'koşarak'}, $ara, $kez. böcek)',
          GolgeGame.new,
          (g) async {
            final (p, k) = await _kur(g, ara);
            final tus = g.controls.keyboard;
            final ev = k.position.x;
            // Sâye önceki böcekler sönene dek uzakta, bölümün başında bekler.
            if (kez > 1) {
              p.position.setFrom(
                Level.standOn(
                  Vector2(3.0 * kTile, 10.0 * kTile),
                  Player.w,
                  Player.h,
                ),
              );
            }
            // Önceki böcekler: Kandilci onlara da kanmış olsun.
            for (var i = 1; i < kez; i++) {
              g.releaseFirefly(k.lanternWorld.clone(), k.facing);
              for (var j = 0; j < 7 * _hz; j++) {
                g.update(_dt);
              }
            }
            k
              ..facing = -1
              ..position.x = ev;
            p.position.setValues(
              k.center.x - ara - Player.w / 2,
              k.position.y + Guard.gh - Player.h,
            );
            g.releaseFirefly(p.center.clone(), 1);
            for (var j = 0; j < _hz ~/ 2; j++) {
              g.update(_dt);
            }
            tus
              ..right = true
              ..sneak = usul;
            for (
              var j = 0;
              j < 9 * _hz && p.position.x < k.center.x + 90;
              j++
            ) {
              g.update(_dt);
              expect(p.isDead, isFalse, reason: 'geçerken yakalandı, $j. kare');
            }
            expect(p.position.x, greaterThan(k.center.x + 60));
          },
        );
      }
    }
  }

  testWithGame<GolgeGame>(
    'ışık tam yanından geçerken sönse de yakalamaz',
    GolgeGame.new,
    (g) async {
      final (p, k) = await _kur(g, 200);
      g.releaseFirefly(p.center.clone(), 1);
      for (var j = 0; j < 9 * _hz; j++) {
        g.update(_dt);
        if (k.distracted) {
          p.position.x = k.center.x - Player.w / 2;
        } else if (j > _hz) {
          break;
        }
      }
      expect(k.distracted, isFalse, reason: 'ışık söndü');
      g.controls.keyboard.right = true;
      for (var j = 0; j < 2 * _hz; j++) {
        g.update(_dt);
      }
      expect(p.isDead, isFalse);
    },
  );

  for (final (yon, ara) in [(-1, 170.0), (-1, 300.0), (1, 170.0)]) {
    testWithGame<GolgeGame>(
      'kovalamayan Kandilci\'nin üstünden koşup atlanır '
      '(${yon < 0 ? 'önden' : 'arkadan'}, $ara)',
      GolgeGame.new,
      (g) async {
        // Atlayış payı: farklı uzaklıktan zıplayışların kaçı geçer.
        var gecen = 0;
        for (final pay in [40, 50, 60, 70, 80, 90]) {
          final (p, k) = await _kur(g, ara, yon: yon);
          final tus = g.controls.keyboard..right = true;
          for (var j = 0; j < 3 * _hz && !p.isDead; j++) {
            if (k.center.x - p.center.x < pay) tus.jump = true;
            g.update(_dt);
            if (p.position.x > k.center.x + 50) {
              gecen++;
              break;
            }
          }
          tus
            ..right = false
            ..jump = false;
        }
        // ignore: avoid_print
        print('geçen atlayış: $gecen/6');
        expect(gecen, greaterThanOrEqualTo(3));
      },
    );
  }
}
