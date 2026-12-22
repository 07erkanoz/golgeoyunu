// Perdede Sâye'nin adımı: basan ayak yerde kaymaz, durunca ayaklar
// toplanır, kamera yaklaşınca yerinde yürümez.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/kukla.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(GolgeGame.loadArt);
  tearDown(() {
    PerdeSaye.probe = null;
    PerdeSaye.stage = null;
  });

  void draw(double t, double x, {double zoom = 1}) {
    final rec = ui.PictureRecorder();
    final c = ui.Canvas(rec)..scale(zoom);
    PerdeSaye.stage = c.getTransform();
    PerdeSaye.draw(
      c,
      ui.Offset(x, 300),
      2,
      t,
      naturalMotion: true,
      driven: true,
    );
    rec.endRecording().dispose();
  }

  for (final speed in [12.0, 30.0, 50.0]) {
    test('yürürken basan ayak kaymaz ($speed birim/sn)', () {
      List<ui.Offset>? last;
      var worst = 0.0, near = 9.0, far = 9.0, lifts = 0;
      PerdeSaye.probe = (x, y, unit, facing, k, i, t) {
        final now = [for (final s in k.soles) ui.Offset(x / unit + s.dx, s.dy)];
        final was = last;
        last = now;
        near = k.soles[1].dx;
        far = k.soles[3].dx;
        if (was == null) return;
        var slip = double.infinity;
        for (var j = 0; j < 4; j++) {
          if (now[j].dy > -0.4) {
            slip = math.min(slip, (now[j].dx - was[j].dx).abs());
          } else {
            lifts++;
          }
        }
        if (slip.isFinite) worst = math.max(worst, slip);
      };
      for (var n = 0; n < 60 * 5; n++) {
        final t = n / 60;
        draw(t, 100 + 2 * speed * (t - 0.5).clamp(0.0, 3.0));
      }
      expect(lifts, greaterThan(100), reason: 'adım atmalı');
      // Hızlıda topuktan tabana geçerken bir karelik küçük pay.
      expect(worst, lessThan(speed > 40 ? 0.5 : 0.12));
      // Durdu: iki ayak yan yana.
      expect((near - far).abs(), lessThan(2.5));
    });
  }

  test('kamera yaklaşırken yerinde yürümez', () {
    var fastest = 0.0;
    PerdeSaye.probe = (x, y, unit, facing, k, i, t) =>
        fastest = math.max(fastest, i.forward.abs());
    for (var n = 0; n < 120; n++) {
      draw(10 + n / 60, 200, zoom: 1 + n / 400);
    }
    expect(fastest, lessThan(0.01));
  });
}
