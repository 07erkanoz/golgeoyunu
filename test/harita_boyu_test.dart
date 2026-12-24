// Haritaların satırları aynı uzunlukta: bir satıra eksik ya da fazla hücre
// girerse o satır kayar ve tools/audit.py çöker.
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/levels.dart';

void main() {
  test('her haritanın satırları eşit uzunlukta', () {
    for (final d in levels) {
      if (d.skiSurface != null || d.map.isEmpty) continue;
      expect({for (final r in d.map) r.length}, hasLength(1), reason: d.title);
    }
  });
}
