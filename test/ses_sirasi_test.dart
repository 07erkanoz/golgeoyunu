// Konuşan söz yarıda kesilmez: tehlike uyarısı yazıyla görünür, alınan anı
// sırasını bekler ve kaybolmaz. Anılar öteki sözlerin dibinde durmaz.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/anlatim_plani.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';

void _gec(GolgeGame g, double sn) {
  for (var i = 0; i < sn * 60; i++) {
    g.narration.update(1 / 60);
  }
}

Future<void> _ac(GolgeGame g) async {
  g.onGameResize(Vector2(901, 1000));
  g.debugLoadLevel(0);
  await g.ready();
  g.cinematic = false;
  g.narration.resetScene();
}

void main() {
  testWithGame<GolgeGame>(
    'anı konuşurken gelen tehlike uyarısı onu kesmez, yazıyla görünür',
    GolgeGame.new,
    (g) async {
      await _ac(g);
      final n = g.narration;
      n.whisper('Kısa anı.', ani: true);
      _gec(g, 0.2);
      expect(n.debugWhispers, contains('Kısa anı.'));
      n.debugFisiltiSesi(8);
      n.whisper('Tehlike var.', urgent: true);
      expect(n.debugUyari, 'Tehlike var.');
      _gec(g, 7);
      expect(n.debugWhispers, contains('Kısa anı.'), reason: 'söz sürüyor');
      _gec(g, 2);
      expect(n.debugUyari, isNull, reason: 'uyarı söner');
    },
  );

  testWithGame<GolgeGame>(
    'uzun söz sürerken alınan anı atılmaz, sırası gelince söylenir',
    GolgeGame.new,
    (g) async {
      await _ac(g);
      final n = g.narration;
      n.whisper('Uzun rivayet.');
      _gec(g, 0.2);
      n.debugFisiltiSesi(30);
      n
        ..whisper('Yeri geçilen söz.')
        ..whisper('Alınan anı.', ani: true);
      _gec(g, 29);
      expect(n.debugWhispers, contains('Uzun rivayet.'));
      var soylendi = false, eski = false;
      for (var i = 0; i < 20; i++) {
        _gec(g, 0.5);
        soylendi |= n.debugWhispers.first == 'Alınan anı.';
        eski |= n.debugWhispers.contains('Yeri geçilen söz.');
        if (soylendi) break;
      }
      expect(soylendi, isTrue, reason: 'anı söylenir');
      expect(eski, isFalse, reason: 'yeri geçilen söz panelde kalır');
    },
  );

  test('anılar başka sözün söylendiği yerin dibinde durmaz', () {
    for (var i = 0; i < levels.length; i++) {
      final d = levels[i], lv = Level(d);
      final tehlike = dangerWhispers[i] ?? const <String, int>{};
      final sesler = <Vector2>[
        for (final (n, c) in lv.triggers)
          if (n < d.whisperTexts.length && !tehlike.containsValue(n))
            if (whisperPlace(i, n).$1
                case WhisperPlace.yazi || WhisperPlace.tehlike)
              c,
        for (final ch in tehlike.keys) ...?lv.dangerCells[ch],
      ];
      for (final m in lv.memoryCells) {
        for (final s in sesler) {
          final dx = (m.x - s.x).abs() / kTile, dy = (m.y - s.y).abs() / kTile;
          expect(
            dx < 5 && dy < 7,
            isFalse,
            reason: '${d.title}: anı ${m / kTile} sözün dibinde (${s / kTile})',
          );
        }
      }
    }
  });
}
