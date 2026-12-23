// Görsel regresyon: her bölümün anahtar yerleri ve hikâye perdelerinin
// anahtar anları sabit tohumla çizilip test/golden/goldens altındaki
// kayıtlı karelerle karşılaştırılır.
//
//   flutter test test/golden                     → karşılaştır
//   flutter test test/golden --update-goldens    → kayıtları yenile
//
// Başarısız karelerin farkı test/golden/failures altına yazılır.
// Kayıtlar Linux'ta üretilir; başka işletim sisteminde yazı ve kenar
// yumuşatma farkı çıkabilir; bu yüzden `golden` etiketlidir ve genel
// `flutter test --exclude-tags golden` koşusuna girmez (CI'da ayrı iş).
@Tags(['golden'])
library;

import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/atmosphere.dart';
import 'package:golge/game/game_rng.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/palette.dart';
import 'package:golge/game/perde.dart';
import 'package:golge/game/player.dart';
import 'package:golge/settings.dart';

const _w = 1280.0, _h = 720.0;

/// Kayıtlar yarı boyutta saklanır: depo şişmesin. Yerleşim, renk ve ışık
/// değişikliklerini yine yakalar; piksel düzeyindeki hareket ölçümü ayrı
/// testlerin işi.
const _shotScale = 0.5;

/// Kareyi kayıtla karşılaştırır (`--update-goldens` ile kaydı yeniler).
///
/// `matchesGoldenFile` burada kullanılmaz: `testWidgets` dışında
/// karşılaştırıcının hatasını yutar, fark olsa da test geçer.
Future<void> _expectGolden(ui.Image img, String path) async {
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  final bytes = png!.buffer.asUint8List();
  final uri = goldenFileComparator.getTestUri(Uri.parse(path), null);
  if (autoUpdateGoldenFiles) {
    await goldenFileComparator.update(uri, bytes);
    return;
  }
  // Fark eşiği aşarsa karşılaştırıcı fırlatır (fark görüntüleriyle).
  expect(await goldenFileComparator.compare(bytes, uri), isTrue);
}

/// Kaydı yarı boyutta çizer.
Future<ui.Image> _shot(void Function(ui.Canvas canvas) draw) {
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec)..scale(_shotScale);
  draw(canvas);
  return rec.endRecording().toImage(
    (_w * _shotScale).round(),
    (_h * _shotScale).round(),
  );
}

/// Bölüm başına en çok bu kadar yer adı karesi (başlangıç hariç).
const _placesPerLevel = 2;

void main() {
  setUpAll(GolgeGame.loadArt);

  group('bölüm', () {
    for (final n in levelOrder) {
      _levelShot('$n-baslangic', n);
      for (var p = 0; p < _placesPerLevel; p++) {
        _levelShot('$n-yer$p', n, place: p);
      }
    }
    // Yer adı karelerinin görmediği özel mekânlar.
    _levelShot('13-karatay', 13, cell: (203, 26));
    _levelShot('19-kubbe', 19, cell: (238, 21));
  });

  // Görüntü ayarları: aynı bölüm başka modda (karikatürsüz, düşük grafik,
  // gerçekçilik kapalı).
  group('mod', () {
    for (final n in const [0, 7, 16]) {
      _levelShot('$n-karikatursuz', n, cartoon: false);
      _levelShot('$n-dusuk', n, lowGraphics: true);
      _levelShot('$n-gercekcisiz', n, realism: false);
    }
  });

  group('perde', () {
    // Her perde sahnesinin üç anı (satır sırası + satır içi oran).
    for (final scene in PerdeScene.values) {
      for (final progress in const [0.5, 1.5, 2.5]) {
        test('${scene.name} @$progress', () async {
          // Satır başına 5 saniye: anlatımın varsayılan süresi.
          final img = await _shot(
            (c) => PerdePainter.paint(
              c,
              const ui.Size(_w, _h),
              scene,
              progress * 5,
              progress,
              1,
            ),
          );
          await _expectGolden(img, 'goldens/perde/${scene.name}-$progress.png');
        });
      }
    }
  });
}

void _levelShot(
  String name,
  int level, {
  int? place,
  (int, int)? cell,
  bool cartoon = true,
  bool realism = true,
  bool lowGraphics = false,
}) {
  testWithGame<GolgeGame>(
    name,
    () {
      GameRng.seed(1453);
      return GolgeGame();
    },
    (game) async {
      Cartoon.on = cartoon;
      Cartoon.tone = 0.35;
      Realism.on = realism;
      Settings.lowGraphics = lowGraphics;
      addTearDown(() {
        Cartoon.on = true;
        Realism.on = true;
        Settings.lowGraphics = false;
      });
      game.onGameResize(Vector2(_w, _h));
      await GolgeGame.loadArt();
      // Bölüm kurulurken çekilen rastgelelik, öncesinde ne kadar
      // çekildiğinden bağımsız olsun.
      GameRng.seed(level);
      game.debugLoadLevel(level);
      await game.ready();
      game.cinematic = false;
      if (place != null) {
        final cells = game.level.placeCells;
        if (place >= cells.length) {
          markTestSkipped('bölüm $level: yer $place yok');
          return;
        }
        game.player!.position.setFrom(
          Level.standOn(cells[place], Player.w, Player.h),
        );
      }
      if (cell case (final c, final r)) {
        game.player!.position.setFrom(
          Level.standOn(
            Vector2(c * kTile.toDouble(), r * kTile.toDouble()),
            Player.w,
            Player.h,
          ),
        );
      }
      game.debugSnapCamera();
      for (var i = 0; i < 120; i++) {
        game.update(1 / 60);
      }
      game.narration.resetScene();
      for (final e in game.descendants().whereType<ScreenEffects>()) {
        e.fade = 0;
      }
      game.update(1 / 60);
      final img = await _shot(game.render);
      await _expectGolden(img, 'goldens/bolum/$name.png');
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
