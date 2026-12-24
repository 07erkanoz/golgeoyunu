// Yerebatan'ın öğretmeni (lesson.dart): her durakta tek iş istenir, oyuncu
// yapınca onaylanır ve sıradakine geçilir.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/hints.dart';
import 'package:golge/game/lesson.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/strings.dart';
import 'package:golge/settings.dart';

Future<Player> _basla(GolgeGame game) async {
  game.onGameResize(Vector2(1280, 720));
  game.debugLoadLevel(0);
  await game.ready();
  game.cinematic = false;
  return game.player!;
}

void _koy(GolgeGame game, num c, num r) {
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(
      Vector2(c * kTile.toDouble(), r * kTile.toDouble()),
      Player.w,
      Player.h,
    ),
  );
  p.velocity.setZero();
}

void _sur(GolgeGame game, double s) {
  for (var k = 0; k < s * 60; k++) {
    game.update(1 / 60);
  }
}

LessonSigns _ogretmen(GolgeGame game) =>
    game.world.children.whereType<LessonSigns>().single;

void main() {
  // Durak: (kart, sütun, satır, gösterilen hareket).
  const duraklar = [
    ('yuru', 3, 13, 'sag'),
    ('bocek', 6, 13, null),
    ('zipla', 12, 13, 'zipla'),
    ('tirman', 16, 13, 'yukari'),
    ('sandik', 26, 13, 'sag'),
    ('sandikArkasi', 32, 13, null),
    ('kol', 48, 13, 'yukari'),
    ('kandilci', 63, 13, null),
    ('yuksekKol', 158, 13, null),
    ('yuksekKolda', 164, 9, 'yukari'),
    ('yarasa', 175, 13, 'usulca'),
    ('terazi', 207, 9, 'sag'),
    ('perde', 223, 9, 'yukari'),
    ('isikKopru', 237, 9, 'sag'),
    ('golgeKopru', 244, 9, 'comel'),
    ('curuk', 254, 9, 'bocek'),
    ('vana', 268, 9, 'yukari'),
    ('sal_bin', 336, 13, null),
    ('golge', 378, 13, 'yukari'),
  ];
  for (final (kart, c, r, el) in duraklar) {
    testWithGame<GolgeGame>('durak: $kart', GolgeGame.new, (game) async {
      await _basla(game);
      game.fireflies = 2;
      _koy(game, c, r);
      _sur(game, 1.2);
      // Efsane adı aynı yerdeyse kart onun geçmesini bekler.
      for (var k = 0; k < 30 && game.narration.debugMyth != null; k++) {
        _sur(game, 0.5);
      }
      _sur(game, 0.5);
      expect(_ogretmen(game).activeKey, kart);
      expect(game.controls.ogret.value, el);
      expect(game.ogretiliyor, isTrue);
    });
  }

  testWithGame<GolgeGame>(
    'oyuncu yaptıkça ilerler: yürü, topla, atla',
    GolgeGame.new,
    (game) async {
      final p = await _basla(game);
      final o = _ogretmen(game);
      final k = game.controls.keyboard;
      final gorulen = <String>[];
      void adim() {
        game.update(1 / 60);
        final a = o.activeKey;
        if (a != null && (gorulen.isEmpty || gorulen.last != a)) {
          gorulen.add(a);
        }
      }

      for (var i = 0; i < 40; i++) {
        adim();
      }
      final bocek = game.fireflies;
      k.right = true;
      for (var i = 0; i < 60 * 14 && p.center.x < 16.6 * kTile; i++) {
        // Kartı okumak için arada durur.
        k.right = !o.approving;
        k.jump = p.onGround && p.position.x > 12.9 * kTile || !p.onGround;
        adim();
      }
      k
        ..right = false
        ..jump = false;
      for (var i = 0; i < 90; i++) {
        adim();
      }
      expect(p.isDead, isFalse);
      expect(game.fireflies, greaterThan(bocek));
      expect(
        gorulen,
        containsAllInOrder(['yuru', 'yuru!', 'bocek', 'bocek!', 'zipla']),
      );
      expect(game.eventSeen('ders:0:zipla'), isTrue);
      expect(o.activeKey, 'tirman');
    },
  );

  testWithGame<GolgeGame>(
    'kol çekilince onaylar, bir daha istemez',
    GolgeGame.new,
    (game) async {
      await _basla(game);
      _koy(game, 50, 13);
      _sur(game, 1.5);
      final o = _ogretmen(game);
      expect(o.activeKey, 'kol');
      final kol = game.world.children.whereType<Lever>().reduce(
        (a, b) =>
            (a.position.x - 50 * kTile).abs() <
                (b.position.x - 50 * kTile).abs()
            ? a
            : b,
      )..pull();
      expect(kol.pulled, isTrue);
      _sur(game, 0.3);
      expect(o.approving, isTrue);
      expect(o.activeKey, 'kol!');
      expect(game.controls.ogret.value, isNull);
      _sur(game, 14);
      expect(o.activeKey, isNull);
    },
  );

  testWithGame<GolgeGame>('gölgede durunca kart değişir', GolgeGame.new, (
    game,
  ) async {
    await _basla(game);
    for (final g in game.world.children.whereType<Guard>().toList()) {
      g.removeFromParent();
    }
    _koy(game, 76.5, 13);
    _sur(game, 1.5);
    final o = _ogretmen(game);
    expect(o.activeKey, 'saklan');
    expect(o.target, isNotNull);
    _koy(game, 79, 13);
    _sur(game, 1.5);
    expect(game.player!.hidden, isTrue);
    expect(o.activeKey, 'saklandin');
  });

  testWithGame<GolgeGame>('ipuçları kapalıysa öğretmen susar', GolgeGame.new, (
    game,
  ) async {
    Settings.hints = false;
    addTearDown(() => Settings.hints = true);
    await _basla(game);
    _sur(game, 1);
    expect(_ogretmen(game).activeKey, isNull);
    expect(game.controls.ogret.value, isNull);
    expect(game.ogretiliyor, isFalse);
  });

  test('her ders ve ipucu iki dilde, her kontrolle tam yazılır', () {
    final eskiTr = S.lang;
    addTearDown(() {
      S.lang = eskiTr;
      Settings.touchGestures = true;
      debugDefaultTargetPlatformOverride = null;
    });
    final kartlar = dersAnahtarlari.toSet();
    for (final d in dersler.values.expand((d) => d)) {
      expect(kartlar, contains(d.key));
    }
    for (final dil in Lang.values) {
      S.lang = dil;
      for (final (cihaz, hareket) in const [
        (TargetPlatform.linux, false),
        (TargetPlatform.android, false),
        (TargetPlatform.android, true),
      ]) {
        debugDefaultTargetPlatformOverride = cihaz;
        Settings.touchGestures = hareket;
        for (final k in kartlar) {
          final y = dersYazisi(k);
          expect(y, isNotEmpty, reason: k);
          expect(y, isNot(contains('{')), reason: '$k: $y');
          expect(y, isNot(contains(' · ')), reason: k);
        }
        for (final k in Hints.keys) {
          final y = Hints.text(k).replaceAll(RegExp(r'\{(n|need|next)\}'), '1');
          expect(y, isNot(contains('{')), reason: '$k: $y');
          expect(y, isNot(contains(' · ')), reason: '$k: $y');
          expect(y, isNot(contains('..')), reason: '$k: $y');
        }
      }
    }
  });
}
