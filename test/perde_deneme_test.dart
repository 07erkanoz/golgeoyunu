// Deneme perde hareketi (ataletli kukla, yarı gölge): açıkken sahneler
// hatasız çizilir ve tek kare çizimi belirlenimlidir (görsel testler için).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/perde.dart';

Future<Uint8List> _kare(PerdeScene scene, double time, double u) async {
  final rec = ui.PictureRecorder();
  PerdePainter.paint(
    ui.Canvas(rec),
    const ui.Size(320, 180),
    scene,
    time,
    u,
    1,
  );
  final img = await rec.endRecording().toImage(320, 180);
  final b = await img.toByteData();
  img.dispose();
  return b!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(GolgeGame.loadArt);
  tearDown(() => PerdePainter.trial = false);

  test('deneme açıkken her sahne hatasız oynar', () async {
    PerdePainter.trial = true;
    for (final scene in PerdeScene.values) {
      for (var i = 0; i < 90; i += 6) {
        final t = i / 60;
        await _kare(scene, t, 1 + t / 2);
      }
    }
  });

  test('tek kare çizimi önceki karelere bağlı değil', () async {
    PerdePainter.trial = true;
    final once = await _kare(PerdeScene.galata, 50, 2.3);
    // Arada başka kareler (kukla hareket eder, yay kurulur).
    for (var i = 1; i <= 30; i++) {
      await _kare(PerdeScene.galata, 60 + i / 60, 2.0 + i / 60);
    }
    final sonra = await _kare(PerdeScene.galata, 50, 2.3);
    expect(sonra, once);
  });
}
