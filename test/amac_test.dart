// Her bölümün bir amacı vardır; işler yapılınca sayılır ve dünya değişir.
// Biniş: üstüne çıkan yalnız atlayarak sona varır.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/amac.dart';
import 'package:golge/game/derinkuyu.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/gorevler.dart';
import 'package:golge/game/gorevler_gok.dart';
import 'package:golge/game/kizak.dart';
import 'package:golge/game/kus_yolu.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/player.dart';

void run(GolgeGame g, double s) {
  for (var i = 0; i < (s * 60).round(); i++) {
    g.cinematic = false;
    g.update(1 / 60);
  }
}

Future<Player> load(GolgeGame game, int lv) async {
  game.onGameResize(Vector2(1280, 720));
  game.debugLoadLevel(lv);
  await game.ready();
  for (final g in game.world.children.whereType<Guard>().toList()) {
    g.removeFromParent();
  }
  await game.ready();
  return game.player!;
}

void stand(Player p, double col, int row) {
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  p.velocity.setZero();
}

void main() {
  test('her bölümün amacı vardır, iki dilde', () {
    for (var i = 0; i < levels.length; i++) {
      final a = amaclar[i];
      expect(a, isNotNull, reason: 'bölüm $i ${levels[i].title}');
      expect(a!.$1, isNotEmpty);
      expect(a.$2, isNotEmpty);
    }
  });

  for (var lv = 0; lv < levels.length; lv++) {
    final d = levels[lv];
    if (d.breathLids.isEmpty || d.gorev == Gorev.kapak) continue;
    testWithGame<GolgeGame>(
      '${d.title}: işler yapılır, sayılır',
      GolgeGame.new,
      (game) async {
        final p = await load(game, lv);
        final once = game.ruzgarPayi;
        for (final (c, r, _, _) in d.breathLids) {
          stand(p, c.toDouble(), r);
          run(game, 0.3);
          expect(p.onGround, isTrue, reason: '$c. sütunda durulur');
          game.controls.touch.up = true;
          // Tipide ateş tutuşmaz: dinmesi beklenir.
          for (var i = 0; i < 60 * 14; i++) {
            run(game, 1 / 60);
            if (NefesKapagi.all(game)
                .any((k) => k.open && k.position.x ~/ kTile == c)) {
              break;
            }
          }
          game.controls.touch.up = false;
          run(game, 0.6);
          expect(p.isDead, isFalse, reason: '$c');
        }
        expect(amacSayisi(game), (d.breathLids.length, d.breathLids.length));
        expect(game.level.breathOpen, isTrue);
        if (d.gorev == Gorev.ates || d.gorev == Gorev.deve) {
          expect(game.ruzgarPayi, lessThan(once));
        }
      },
    );
  }

  for (var lv = 0; lv < levels.length; lv++) {
    for (final (c0, c1, r, _) in levels[lv].rides) {
      testWithGame<GolgeGame>(
        '${levels[lv].title}: biniş atlayarak biter',
        GolgeGame.new,
        (game) async {
          final p = await load(game, lv);
          stand(p, c0 - 2, r);
          run(game, 0.3);
          final k = game.controls.keyboard..right = true;
          var bindi = false;
          for (var i = 0; i < 60 * 20 && p.center.x < (c1 + 2) * kTile; i++) {
            bindi |= p.binek != null;
            final x = p.center.x + 20 + p.velocity.x * 0.05;
            k.jump =
                p.onGround && !game.level.solid((x / kTile).floor(), r + 1) ||
                (!p.onGround && p.velocity.y < 0);
            run(game, 1 / 60);
            if (p.isDead) break;
          }
          expect(bindi, isTrue);
          expect(p.isDead, isFalse, reason: '${p.center.x / kTile}. sütun');
          expect(p.center.x, greaterThan((c1 + 1) * kTile));
          expect(p.binek, isNull);
          expect(game.world.children.whereType<Kizak>(), isNotEmpty);
        },
      );
    }
  }

  testWithGame<GolgeGame>(
    'yıldız ırmağı davulu çalınana dek uyur',
    GolgeGame.new,
    (game) async {
      final p = await load(game, 16);
      bool tasir() =>
          game.world.children.whereType<StarStream>().any((s) => s.carrying);
      for (final acik in const [false, true]) {
        for (final d in game.world.children.whereType<KamDavulu>()) {
          d
            ..open = acik
            ..turn = acik ? 1 : 0;
        }
        p.position.setValues(300 * kTile.toDouble(), 20 * kTile.toDouble());
        p.velocity.setZero();
        run(game, 0.1);
        expect(tasir(), acik);
      }
    },
  );

  testWithGame<GolgeGame>(
    'kulenin bacasında rüzgâr üç yelkovan dönünce eser',
    GolgeGame.new,
    (game) async {
      await load(game, 1);
      const x = 15.5 * kTile, y = 30.5 * kTile;
      expect(game.level.windAt(x, y), isFalse);
      for (final k in NefesKapagi.all(game)) {
        k.open = true;
      }
      game.level.breathOpen = NefesKapagi.all(game).every((k) => k.open);
      expect(game.level.windAt(x, y), isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Çığ: ipe atlayan çanı çalar, altından geçen çalmaz',
    GolgeGame.new,
    (game) async {
      final p = await load(game, 10);
      final canlar = game.world.children.whereType<KoyCani>().toList();
      expect(canlar, hasLength(3));
      final c = canlar.first;
      p.position.setValues(c.position.x, c.position.y - Player.h);
      c.update(1 / 60);
      expect(c.caldi, isFalse);
      p.position.y -= 80;
      c.update(1 / 60);
      expect(c.caldi, isTrue);
      expect(amacSayisi(game), (1, 3));
    },
  );

  testWithGame<GolgeGame>(
    'Ak Ana: üç avuç toprak dokununca alınır',
    GolgeGame.new,
    (game) async {
      final p = await load(game, 20);
      for (final (i, t)
          in game.world.children.whereType<IlkToprak>().toList().indexed) {
        final hucre = t.position / kTile.toDouble();
        expect(
          game.level.solid(hucre.x.floor(), hucre.y.floor()),
          isFalse,
          reason: '$hucre',
        );
        p.position.setValues(
          t.position.x - Player.w / 2,
          t.position.y - Player.h / 2,
        );
        t.update(1 / 60);
        expect(t.alindi, isTrue);
        expect(amacSayisi(game), (i + 1, 3));
      }
    },
  );
}
