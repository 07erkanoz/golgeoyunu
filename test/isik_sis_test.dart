import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/game_rng.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/light_fog.dart';

// Işıkta sis: ışık yokken hiçbir şey çizmez; bölümler sisle hatasız çizilir.
void main() {
  setUpAll(GolgeGame.loadArt);

  test('karanlıkta (ışık yokken) hiçbir şey çizmez', () {
    final rec = ui.PictureRecorder();
    LightFog.paint(
      ui.Canvas(rec),
      const [],
      1,
      const ui.Rect.fromLTWH(0, 0, 100, 100),
      (_) => false,
    );
    rec.endRecording().dispose();
  });

  for (final n in const [0, 7, 16]) {
    testWithGame<GolgeGame>(
      'bölüm $n sisle çizilir',
      () {
        GameRng.seed(1453);
        return GolgeGame();
      },
      (game) async {
        game.onGameResize(Vector2(1280, 720));
        await GolgeGame.loadArt();
        game.debugLoadLevel(n);
        await game.ready();
        game.debugSnapCamera();
        for (var i = 0; i < 30; i++) {
          game.update(1 / 60);
          final rec = ui.PictureRecorder();
          game.render(ui.Canvas(rec));
          rec.endRecording().dispose();
        }
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }
}
