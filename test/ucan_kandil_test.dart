import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/legends.dart';
import 'package:golge/game/level.dart';
import 'package:golge/settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'uçan kandil: tehlike görünen ışıkla aynı',
    GolgeGame.new,
    (game) async {
      game.debugLoadLevel(7);
      await game.ready();
      final b = game.world.children.whereType<LanternBalloon>().firstWhere(
        (b) => b.position.x > 500 * kTile,
      );
      final o = b.lanternAt;
      expect(b.inBeam(o + Vector2(0, 60)), isTrue);
      expect(b.inBeam(o + Vector2(20, 60)), isTrue);
      expect(b.inBeam(o + Vector2(32, 60)), isFalse, reason: 'ışığın yanı');
      expect(b.inBeam(b.position), isFalse, reason: 'balonun kendisi');
      expect(b.inBeam(o + Vector2(0, 200)), isFalse, reason: 'ışık söndü');
    },
  );

  testWithGame<GolgeGame>(
    'uçan kandil yolu boyunca kayaya girmez, çizimi iki grafikte de çalışır',
    GolgeGame.new,
    (game) async {
      await GolgeGame.loadArt();
      for (final lv in const [2, 7, 14]) {
        game.debugLoadLevel(lv);
        await game.ready();
        final all = game.world.children.whereType<LanternBalloon>().toList();
        expect(all, isNotEmpty);
        for (final b in all) {
          final low = Settings.lowGraphics;
          for (final sade in const [false, true]) {
            Settings.lowGraphics = sade;
            final rec = ui.PictureRecorder();
            b.render(ui.Canvas(rec));
            rec.endRecording().dispose();
          }
          Settings.lowGraphics = low;
        }
        for (final c in game.level.balloonCells) {
          final x0 = c.x + kTile / 2, y0 = c.y + kTile / 2;
          for (var x = -LanternBalloon.span; x <= LanternBalloon.span; x += 8) {
            // Gövde tepesinden fenerin altına kadar.
            for (var y = -100.0; y <= 54; y += 8) {
              final w = y < 0 ? 38.0 : 8.0;
              for (final dx in [-w, 0.0, w]) {
                expect(
                  game.level.solid(
                    ((x0 + x + dx) / kTile).floor(),
                    ((y0 + y) / kTile).floor(),
                  ),
                  isFalse,
                  reason: 'bölüm $lv, hücre ${c / kTile}, x $x y $y',
                );
              }
            }
          }
        }
      }
    },
  );
}
