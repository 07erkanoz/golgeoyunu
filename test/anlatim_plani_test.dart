// Anlatımın yeni düzeni: oynanış sırasında az söz; rivayetler Umay ağacında
// (Sâye durup dinlerse), fazlası Defter'de.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/anlatim_plani.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/strings.dart';

void main() {
  test('her bölümün her fısıltısının bir yeri var; az söz', () {
    S.lang = Lang.tr;
    for (final l in levelOrder) {
      final n = levels[l].whisperTexts.length;
      final places = [for (var i = 0; i < n; i++) whisperPlace(l, i).$1];
      expect(whisperPlan[l]?.length, n, reason: 'bölüm $l');
      expect(
        places.where((p) => p == WhisperPlace.yazi).length,
        inInclusiveRange(2, 4),
        reason: 'bölüm $l: oynanış sırasında iki ile dört söz',
      );
      expect(
        places.where((p) => p == WhisperPlace.tehlike).length,
        lessThanOrEqualTo(2),
        reason: 'bölüm $l: en çok iki tehlike sözü',
      );
    }
  });

  testWithGame<GolgeGame>(
    'Umay ağacında durunca rivayet anlatılır, bir kez',
    GolgeGame.new,
    (game) async {
      // Yerebatan: ağaçta anlatılacak ilk rivayet.
      const lv = 0;
      final tale = whisperPlan[lv]!.entries.firstWhere(
        (e) => e.value.$1 == WhisperPlace.agac,
      );
      final col = tale.value.$2!;
      game.debugLoadLevel(lv);
      await game.ready();
      game.narration.resetScene();
      final tree = game.level.checkpointCells.firstWhere(
        (c) => (c.x / kTile).round() == col,
      );
      final p = game.player!;
      p.position.setFrom(Level.standOn(tree, Player.w, Player.h));
      final text = levels[lv].whisperTexts[tale.key];
      var heard = false;
      for (var i = 0; i < 60 * 16 && !heard; i++) {
        game.update(1 / 60);
        heard = game.narration.debugWhispers.contains(text);
      }
      expect(heard, isTrue, reason: 'ağacın yanında durunca anlatılır');
      // Uzaklaşıp geri gelince aynı rivayet yeniden anlatılmaz.
      game.narration.resetScene();
      for (var i = 0; i < 60 * 4; i++) {
        game.update(1 / 60);
      }
      expect(game.narration.debugWhispers.contains(text), isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'ağaca ya da Defter\'e taşınan fısıltı haritadaki yerinde söylenmez',
    GolgeGame.new,
    (game) async {
      const lv = 0;
      game.debugLoadLevel(lv);
      await game.ready();
      final moved = [
        for (final (i, cell) in game.level.triggers)
          if (whisperPlace(lv, i).$1 == WhisperPlace.agac) (i, cell),
      ];
      expect(moved, isNotEmpty);
      final (i, cell) = moved.first;
      game.narration.resetScene();
      final p = game.player!;
      p.position.setFrom(Level.standOn(cell, Player.w, Player.h));
      for (var k = 0; k < 30; k++) {
        game.update(1 / 60);
      }
      expect(
        game.narration.debugWhispers.contains(levels[lv].whisperTexts[i]),
        isFalse,
      );
    },
  );

  /// Bölümü başından yürür gibi ışınlayarak geçer; [text] ilk ne zaman
  /// söylendi (sütun ya da satır).
  Future<Vector2?> firstSaid(
    GolgeGame game,
    int lv,
    String text,
    List<Vector2> path,
  ) async {
    game.debugLoadLevel(lv);
    await game.ready();
    game.cinematic = false;
    game.narration.resetScene();
    final p = game.player!;
    for (final c in path) {
      p.position.setFrom(Level.standOn(c, Player.w, Player.h));
      p.velocity.setZero();
      game.update(1 / 60);
      game.update(1 / 60);
      if (game.narration.recent.any((l) => l.text == text) ||
          game.narration.debugWhispers.contains(text)) {
        return c;
      }
      if (p.isDead) return null;
    }
    return null;
  }

  testWithGame<GolgeGame>(
    'Gökyolu: sağanak, yağmura girmeden önce söylenir',
    GolgeGame.new,
    (game) async {
      S.lang = Lang.tr;
      final at = await firstSaid(game, 2, S.of('rainWings'), [
        for (var c = 185; c < 206; c++) Vector2(c * kTile, 9 * kTile),
      ]);
      expect(at, isNotNull);
      expect(at!.x, lessThan(game.level.rainZones.first.left));
    },
  );

  testWithGame<GolgeGame>(
    'Kule: kopan taşlar ilk taşa varmadan önce söylenir',
    GolgeGame.new,
    (game) async {
      S.lang = Lang.tr;
      final at = await firstSaid(game, 1, levels[1].whisperTexts[1], [
        for (var r = 200; r > 175; r--) Vector2(9 * kTile, r * kTile),
      ]);
      expect(at, isNotNull);
      expect(at!.y, greaterThan(184 * kTile));
    },
  );

  testWithGame<GolgeGame>(
    'başka söz varken gelen önemli söz kaybolmaz, ardından söylenir',
    GolgeGame.new,
    (game) async {
      S.lang = Lang.tr;
      game.debugLoadLevel(0);
      await game.ready();
      game.cinematic = false;
      game.narration.resetScene();
      const busy = 'Hatıra · Kandilin ışığı duvara düşerdi.';
      game.narration.whisper(busy);
      // Fener dersi: "Fener neye değerse onu alır."
      final text = levels[0].whisperTexts[1];
      final cell = game.level.triggers.firstWhere((t) => t.$1 == 1).$2;
      final p = game.player!;
      p.position.setFrom(Level.standOn(cell, Player.w, Player.h));
      p.velocity.setZero();
      var together = false, heard = false;
      for (var i = 0; i < 60 * 12 && !heard; i++) {
        game.update(1 / 60);
        final on = game.narration.debugWhispers;
        together = together || on.length > 1;
        heard = on.contains(text);
      }
      expect(heard, isTrue);
      expect(together, isFalse, reason: 'tek seferde tek söz');
    },
  );
}
