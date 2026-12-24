// Gizlilik odaları: saklanma yerleri, ışık taşıyan Kandilci, ateşböceğinin
// sınırı (gizlilik.dart, gizlilik_yerleri.dart).
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/gizlilik.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;

void _koy(GolgeGame g, num col, int zemin) {
  g.player!.position.setFrom(
    Level.standOn(
      Vector2(col * kTile.toDouble(), (zemin - 1) * kTile.toDouble()),
      Player.w,
      Player.h,
    ),
  );
  g.player!.velocity.setZero();
}

void _tuslar(GolgeGame g, {int yon = 0, bool usul = false}) {
  final k = g.controls.keyboard;
  k.left = yon < 0;
  k.right = yon > 0;
  k.sneak = usul;
}

Future<void> _ac(GolgeGame g, int bolum) async {
  g.onGameResize(Vector2(901, 1000));
  g.debugLoadLevel(bolum);
  await g.ready();
  g.cinematic = false;
}

/// Kapı bir adım ötede ve açık: beklenmez, koşulur.
bool _kapiDibi(IsikKapisi kapi, Player p) =>
    !kapi.solid && kapi.position.x - p.center.x < 3 * kTile;

void main() {
  final odalar = [
    for (var i = 0; i < levels.length; i++)
      for (final n in levels[i].gizlilik.nobetler) (i, n),
  ];
  test('eklenen hücreler haritada boştu, kapıların üstü kapalı', () {
    for (final d in levels) {
      final z = d.gizlilik;
      for (final (c, r, ch) in z.hucreler) {
        if (ch == '#') continue;
        expect(d.map[r][c], '.', reason: '${d.title} ($c, $r)');
        expect(
          '#=-'.contains(d.map[r + 1][c]),
          isTrue,
          reason: '${d.title} ($c, $r) havada',
        );
      }
      final lv = Level(d);
      for (final (c, ust, alt) in [
        for (final n in z.nobetler) (n.$3, n.$4, n.$5),
      ]) {
        for (var r = 0; r < ust; r++) {
          expect(lv.solid(c, r), isTrue, reason: '${d.title} üstünden aşılır');
        }
        for (var r = ust; r <= alt; r++) {
          expect(lv.cell(c, r), '.', reason: '${d.title} kapı yeri ($c, $r)');
        }
        expect(lv.solid(c, alt + 1), isTrue, reason: '${d.title} kapı eşiği');
      }
      for (final n in z.nobetler) {
        expect(d.map[n.$2][n.$1], 'G', reason: '${d.title} nöbetçi');
      }
    }
  });

  test('her Kandilci\'nin yolunda sık aralıkla saklanacak yer var', () {
    for (var i = 0; i < levels.length; i++) {
      final lv = Level(levels[i]);
      for (final g in lv.guardCells) {
        final c = (g.x / kTile).round();
        // Tasvir odası: Kandilci parmaklığın ardında, gölgeyle yürütülür.
        if (levels[i].gizlilik.agirKollar.any((k) => (k.$1 - c).abs() < 14)) {
          continue;
        }
        var fr = (g.y / kTile).round();
        while (!lv.solid(c, fr) && lv.cell(c, fr) != '=') {
          fr++;
        }
        bool yer(int x) =>
            '#='.contains(lv.cell(x, fr)) &&
            !lv.solid(x, fr - 1) &&
            !lv.solid(x, fr - 2);
        var a = c, b = c;
        while (a > c - 14 && yer(a - 1)) {
          a--;
        }
        while (b < c + 14 && yer(b + 1)) {
          b++;
        }
        // Kısa sahanlıkta (tek atlayışlık) saklanma yeri aranmaz.
        if (b - a < 12) continue;
        var son = a, bosluk = 0;
        for (var x = a; x <= b; x++) {
          if (saklar(lv.cell(x, fr - 1)) || saklar(lv.cell(x, fr - 2))) {
            son = x;
          }
          if (x - son > bosluk) bosluk = x - son;
        }
        expect(
          bosluk,
          lessThanOrEqualTo(14),
          reason: '${levels[i].title} Kandilci ($c, $fr) $a-$b',
        );
      }
    }
  });

  for (final (i, n) in odalar) {
    testWithGame<GolgeGame>(
      '${levels[i].title}: ışık arkadan alınır, kapıdan geçilir',
      GolgeGame.new,
      (game) async {
        await _ac(game, i);
        game.fireflies = 0;
        final g = game.world.children.whereType<Guard>().firstWhere(
          (g) => g.kapi != null,
        );
        final kapi = g.kapi!;
        final zemin = ((g.position.y + Guard.gh) / kTile).round();
        // Odaya girişte, nöbetçinin solundaki en yakın saklanma yerleri.
        final yerler = [
          for (var c = n.$1 - 20; c < kapi.position.x / kTile - 1; c++)
            if (saklar(game.level.cell(c, zemin - 1))) c,
        ];
        expect(yerler, isNotEmpty);
        // Oyuncunun yaptığı: bir saklanma yerinde bekle, nöbetçi sırtını
        // dönüp uzaklaşırken peşinden parmak ucunda yürü.
        final basla = yerler.where((c) => c <= n.$1 - 2);
        _koy(game, basla.isEmpty ? yerler.first : basla.last, zemin);
        final p = game.player!;
        var t = 0.0;
        while (g.tutsakVar && !p.isDead && t < 60) {
          final d = g.center.x - p.center.x;
          final sirti = d * g.facing > 0;
          if (sirti &&
              g.suspicion < 0.2 &&
              d.abs() > 40 &&
              d.abs() < 9 * kTile) {
            // Acemi oyuncu: parmak ucu bilmez, arkasından düpedüz koşar.
            _tuslar(game, yon: d > 0 ? 1 : -1);
          } else if (!p.hidden) {
            final c = yerler.reduce(
              (a, b) =>
                  ((a + .5) * kTile - p.center.x).abs() <
                      ((b + .5) * kTile - p.center.x).abs()
                  ? a
                  : b,
            );
            final h = (c + .5) * kTile - p.center.x;
            _tuslar(game, yon: h.abs() < 5 ? 0 : (h > 0 ? 1 : -1));
          } else {
            _tuslar(game);
          }
          game.update(_dt);
          t += _dt;
        }
        expect(
          p.isDead,
          isFalse,
          reason: 'yakalandı (${t.toStringAsFixed(1)} sn)',
        );
        expect(g.tutsakVar, isFalse, reason: 'ışık alınamadı');
        expect(kapi.opening, isTrue);
        // Şaşkın nöbetçinin yanından geçilir, kapıya koşulur. Odadaki öteki
        // Kandilciler yerindedir: biri bakıyorsa en yakın yerde saklanılır.
        t = 0;
        while (p.center.x < kapi.position.x + 30 && !p.isDead && t < 60) {
          final onde = game.world.children.whereType<Guard>().where((k) {
            final d = k.center.x - p.center.x;
            return !k.saskin &&
                (k.center.y - p.center.y).abs() < 60 &&
                d > -40 &&
                d < 11 * kTile &&
                (k.facing < 0 || d < 3 * kTile);
          });
          if (onde.isEmpty || _kapiDibi(kapi, p)) {
            _tuslar(game, yon: 1);
          } else if (p.hidden) {
            _tuslar(game);
          } else {
            final c = yerler.reduce(
              (a, b) =>
                  ((a + .5) * kTile - p.center.x).abs() <
                      ((b + .5) * kTile - p.center.x).abs()
                  ? a
                  : b,
            );
            final h = (c + .5) * kTile - p.center.x;
            _tuslar(game, yon: h.abs() < 5 ? 0 : (h > 0 ? 1 : -1));
          }
          game.update(_dt);
          t += _dt;
        }
        expect(p.isDead, isFalse, reason: 'kapıya giderken yakalandı');
      },
    );
  }

  testWithGame<GolgeGame>(
    'art arda atılan ateşböceğine kanmaz, bir süre sonra yine kanar',
    GolgeGame.new,
    (game) async {
      await _ac(game, 6);
      final g = game.world.children.whereType<Guard>().firstWhere(
        (g) => g.kapi != null,
      );
      _koy(game, 25, 20);
      double dal() {
        game.fireflies = 5;
        game.releaseFirefly(g.lanternWorld.clone(), g.facing);
        var sure = 0.0;
        for (var i = 0; i < 360; i++) {
          game.update(_dt);
          if (g.distracted) sure += _dt;
        }
        return sure;
      }

      final ilk = dal(), ikinci = dal(), ucuncu = dal();
      expect(ilk, greaterThan(4));
      expect(ikinci, inInclusiveRange(1.5, 3));
      expect(ucuncu, 0);
      for (var i = 0; i < 60 * Guard.kanmaSuresi; i++) {
        game.update(_dt);
      }
      expect(dal(), greaterThan(4));
    },
  );

  testWithGame<GolgeGame>(
    'alınan ışık yakalanınca geri dönmez',
    GolgeGame.new,
    (game) async {
      await _ac(game, 6);
      Guard nobetci() => game.world.children.whereType<Guard>().reduce(
        (a, b) => a.kapi != null ? a : b,
      );
      nobetci().isigiBirak();
      game.update(_dt);
      game.player!.die();
      for (var i = 0; i < 300; i++) {
        game.update(_dt);
      }
      await game.ready();
      expect(game.player!.isDead, isFalse);
      game.update(_dt);
      expect(nobetci().tutsakVar, isFalse);
      expect(nobetci().kapi!.opening, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'ışığı taşıyan yoksa kapı kendiliğinden açılır',
    GolgeGame.new,
    (game) async {
      await _ac(game, 6);
      final g = game.world.children.whereType<Guard>().firstWhere(
        (g) => g.kapi != null,
      );
      final kapi = g.kapi!;
      for (var i = 0; i < 90; i++) {
        game.update(_dt);
      }
      expect(kapi.opening, isFalse);
      g.removeFromParent();
      for (var i = 0; i < 90; i++) {
        game.update(_dt);
      }
      expect(kapi.opening, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'aynı ağaçtan art arda yakalanana Kandilciler daha geç uyanır',
    GolgeGame.new,
    (game) async {
      await _ac(game, 6);
      game.debugCheckpoint();
      expect(game.fenerHosgorusu, 1);
      for (var i = 0; i < 3; i++) {
        game.fenereYakalandi();
      }
      expect(game.fenerHosgorusu, lessThan(1));
      game.debugCheckpoint();
      expect(game.fenerHosgorusu, lessThan(1), reason: 'aynı ağaç');
      game.player!.position.x += 10 * kTile;
      game.debugCheckpoint();
      expect(game.fenerHosgorusu, 1, reason: 'yeni ağaç');
    },
  );

  testWithGame<GolgeGame>(
    'Bölümler\'den açılan Yerebatan\'ın dersleri baştan başlar',
    GolgeGame.new,
    (game) async {
      await _ac(game, 0);
      game.markEvent('ders:0:yuru');
      game.menuMode.value = true;
      game.startChapter(0);
      expect(game.eventSeen('ders:0:yuru'), isFalse);
    },
  );
}
