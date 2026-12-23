// Konya'nın iç mekânları: Semâhane ve türbe. İçeride kar yağmaz; duvar
// salonun bütün açıklığını örter, dışarısı görünmez.
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/doku_ic_mekan.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';

void main() {
  test('iç mekân haritanın içinde, çevresi taş', () {
    var n = 0;
    for (final d in levels) {
      if (d.icMekan.isEmpty) continue;
      final lv = Level(d);
      for (final (_, c0, r0, c1, r1) in d.icMekan) {
        n++;
        expect(c1, lessThan(lv.width));
        expect(r1, lessThan(lv.height));
        // Tavan boydan boya kapalı: gök görünmez.
        for (var c = c0; c <= c1; c++) {
          expect(lv.solid(c, r0 - 1), isTrue, reason: '${d.title} tavan $c');
        }
      }
    }
    expect(n, 4);
  });

  test('Semâhane ve türbe içeride, ova ve avlu dışarıda', () {
    final konya = Level(levels[13]), kubbe = Level(levels[19]);
    bool ic(Level l, int c, int r) =>
        l.icMekanda((c + 0.5) * kTile, (r + 0.5) * kTile);
    expect(ic(konya, 395, 43), isTrue);
    expect(ic(konya, 350, 33), isTrue);
    expect(ic(konya, 203, 27), isTrue, reason: 'Karatay');
    expect(ic(konya, 30, 33), isFalse);
    expect(ic(konya, 440, 21), isFalse);
    expect(ic(kubbe, 120, 51), isTrue);
    expect(ic(kubbe, 20, 51), isFalse);
    expect(IcMekanlar.kutu(levels[19].icMekan.first).height, 12 * kTile);
  });
}
