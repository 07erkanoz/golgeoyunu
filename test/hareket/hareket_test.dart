// Hareket ölçümü: Sâye'nin kuklası senaryolarda kare kare ölçülür.
//
// Eşikler (60 Hz): yerdeki ayak karede en çok 0,5 px kayar; bir eklem
// gövdeye göre tek karede en çok 5 px sıçrar; gövde (kenara yapışma,
// sarmaşığa geçiş) tek karede en çok 8 px sıçrar. Normal koşuda kayma
// 0,03 px, eklem ikinci farkı ~2,9 px; iniş sarsıntısı ~4,9 px.
//
// Bilinen hatalar (docs/TEKNIK_DEGERLENDIRME_2026-12-20.md) [_bilinen]
// tablosunda bugünkü değerleriyle durur: eşiği aşmaları testi kırmaz ama
// kötüleşmeleri kırar. Bir hata düzelince test bunu yazar; o satır
// tablodan silinir ve eşik artık zorunludur.
//
//   flutter test test/hareket                  → 60 Hz (CI)
//   flutter test test/hareket --dart-define=HZ=144
//
// Ayrıntılı tablo: build/hareket/rapor_<Hz>.md
import 'dart:io';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/game_rng.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/kukla.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/perde.dart';
import 'package:golge/game/player.dart';

import 'olcum.dart';

const _hz = int.fromEnvironment('HZ', defaultValue: 60);

const _duz = [
  '############################################################',
  '#..........................................................#',
  '#..........................................................#',
  '#..........................................................#',
  '#..........................................................#',
  '#..........................................................#',
  '#P.........................................................#',
  '############################################################',
  '############################################################',
];

const _sarmasik = [
  '####################',
  '#..................#',
  '#......|...........#',
  '#......|...........#',
  '#......|...........#',
  '#......|...........#',
  '#P.....|...........#',
  '####################',
  '####################',
];

final _sonuclar = <Olcum>[];

/// 60 Hz eşikleri.
const _kaymaSiniri = 0.5, _pozSiniri = 5.0, _govdeSiniri = 8.0;

/// Bilinen hatalar: kare hızı → senaryo → ölçü → bugünkü değer. CI'ın
/// koştuğu 60, 120 ve 144 Hz için ayrı (bazı hatalar yalnız yüksek kare
/// hızında görünür). Kimlikler docs/TEKNIK_DEGERLENDIRME_2026-12-20.md'de.
const _bilinen = <int, Map<String, Map<String, double>>>{
  60: {
    // F1: ayak dünyaya çapalı değil, hızlanırken basan ayak kayar.
    'kalkış': {'kayma': 1.03},
    // F3: durunca iki ayak adım atmadan süzülerek birleşir.
    'ani duruş': {'kayma': 0.53},
    // F4: dönüşte tek kare ayna ve geri yürüme.
    'dönüş': {'kayma': 1.23},
    // F1/F2: hız değişince adım boyu ve yer/hava ayrımı kayar.
    'parmak ucundan koşuya': {'kayma': 0.52},
    // F9: kalkışta kollar havadaki poza tek karede geçer.
    'koşarken zıplayıp iniş': {'poz': 10.20},
    // T6: sarmaşığa girişte gövde sütun ortasına ışınlanır.
    'sarmaşığa tutunup tırmanma': {'kayma': 1.40, 'poz': 13.33, 'govde': 16.35},
    // T4: kenara tutunurken gövde ışınlanır; çıkışta poz sıçrar.
    'kenara tutunup çıkma': {'kayma': 2.15, 'poz': 13.07, 'govde': 19.11},
    // T1: kulaç evresi süreksiz.
    'denizde yüzme ve kulaç': {'poz': 11.27},
  },
  120: {
    'kalkış': {'kayma': 0.94},
    'ani duruş': {'kayma': 0.28},
    'dönüş': {'kayma': 1.05},
    'parmak ucundan koşuya': {'kayma': 0.35},
    // F9 + yüksek kare hızında inişte ayak tek karede kayar (60 Hz'te yok).
    'koşarken zıplayıp iniş': {'kayma': 2.59, 'poz': 8.08},
    'sarmaşığa tutunup tırmanma': {'kayma': 0.85, 'poz': 11.56, 'govde': 16.61},
    'kenara tutunup çıkma': {'kayma': 1.07, 'poz': 12.31, 'govde': 18.43},
    'denizde yüzme ve kulaç': {'poz': 11.68},
  },
  144: {
    'kalkış': {'kayma': 0.76},
    'ani duruş': {'kayma': 0.23},
    'dönüş': {'kayma': 0.84},
    'parmak ucundan koşuya': {'kayma': 0.30},
    'koşarken zıplayıp iniş': {'kayma': 2.28, 'poz': 7.58},
    'sarmaşığa tutunup tırmanma': {'kayma': 0.89, 'poz': 11.37, 'govde': 17.10},
    'kenara tutunup çıkma': {'kayma': 0.92, 'poz': 12.17, 'govde': 18.50},
    'denizde yüzme ve kulaç': {'poz': 11.64},
  },
};

/// Ölçüleri eşiklerle karşılaştırır. Kayma eşiği kare başınadır (yüksek
/// kare hızında küçülür); eklem ve gövde ikinci farkı düşük kare hızında
/// doğal olarak büyür, eşik 60 Hz altında oranla gevşer.
void _degerlendir(Olcum o) {
  // ignore: avoid_print
  print(o);
  final gevsek = math.max(1.0, 60 / o.hz);
  final olculer = {
    'kayma': (o.kaymaMaks, _kaymaSiniri * 60 / o.hz),
    'poz': (o.pozSicrama, _pozSiniri * gevsek),
    'govde': (o.isinlanma, _govdeSiniri * gevsek),
  };
  final tablo = _bilinen[o.hz];
  if (tablo == null) {
    // ignore: avoid_print
    print('${o.hz} Hz için bilinen hata tablosu yok: yalnız ölçüldü.');
    return;
  }
  final bilinen = tablo[o.ad] ?? const {};
  for (final MapEntry(key: ad, value: (deger, sinir)) in olculer.entries) {
    final eski = bilinen[ad];
    if (eski == null) {
      expect(deger, lessThanOrEqualTo(sinir), reason: '$ad: $o');
      continue;
    }
    if (deger <= sinir) {
      // ignore: avoid_print
      print(
        'DÜZELDİ: "${o.ad}" @${o.hz} Hz $ad ${deger.toStringAsFixed(2)} ≤ '
        '${sinir.toStringAsFixed(2)}; _bilinen tablosundan silin.',
      );
      continue;
    }
    // Bilinen hata: kötüleşmesin.
    expect(
      deger,
      lessThanOrEqualTo(eski * 1.1 + 0.05),
      reason: 'bilinen hata kötüleşti ($ad, önce $eski): $o',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await SayeKukla.load();
    Player.debugTrackJoints = true;
  });
  tearDown(() => GolgeGame.debugLevels = null);
  tearDownAll(() {
    final dir = Directory('build/hareket')..createSync(recursive: true);
    File('${dir.path}/rapor_$_hz.md').writeAsStringSync(
      [
        '| senaryo | Hz | kayma maks | kayma p95 | poz sıçrama | gövde | örnek |',
        '|---|---|---|---|---|---|---|',
        for (final o in _sonuclar) o.satir(),
        '',
        for (final o in _sonuclar) '- $o',
      ].join('\n'),
    );
  });

  _senaryo('sabit koşu', _duz, (iz, k) {
    k.right = true;
    iz.bekle(0.8);
    iz.olc(2);
  });
  _senaryo('kalkış', _duz, (iz, k) {
    iz.bekle(0.5);
    k.right = true;
    iz.olc(1);
  });
  _senaryo('ani duruş', _duz, (iz, k) {
    k.right = true;
    iz.bekle(1);
    k.right = false;
    iz.olc(1.2);
  });
  _senaryo('dönüş', _duz, (iz, k) {
    k.right = true;
    iz.bekle(1);
    k
      ..right = false
      ..left = true;
    iz.olc(1);
  });
  _senaryo('parmak ucundan koşuya', _duz, (iz, k) {
    k
      ..right = true
      ..sneak = true;
    iz.bekle(1);
    k.sneak = false;
    iz.olc(1);
  });
  _senaryo('koşarken zıplayıp iniş', _duz, (iz, k) {
    k.right = true;
    iz.bekle(0.8);
    iz.olc(1.5, her: (i) => k.jump = i < iz.olcum.hz * 0.1);
  });
  _senaryo('sarmaşığa tutunup tırmanma', _sarmasik, (iz, k) {
    k.right = true;
    iz.olc(2.5, her: (i) => k.up = i > iz.olcum.hz * 0.4);
  });

  _perdeZamani();

  testWithGame<GolgeGame>('kenara tutunup çıkma', _yeniOyun, (game) async {
    final o = Olcum('kenara tutunup çıkma', _hz);
    _sonuclar.add(o);
    game.onGameResize(Vector2(1280, 720));
    game.debugLoadLevel(0);
    await game.ready();
    game.cinematic = false;
    game.player!.position.setFrom(
      Level.standOn(Vector2(172.0 * kTile, 13.0 * kTile), Player.w, Player.h),
    );
    final k = game.controls.keyboard;
    final iz = Izleyici(game, o)..bekle(0.2);
    k.right = true;
    iz.olc(0.4);
    k.jump = true;
    iz.olc(1.2, her: (i) => k.up = i > _hz * 0.6);
    expect(game.player!.state, PlayerState.normal, reason: 'kenara çıkamadı');
    _degerlendir(o);
  });

  testWithGame<GolgeGame>('denizde yüzme ve kulaç', _yeniOyun, (game) async {
    final o = Olcum('denizde yüzme ve kulaç', _hz);
    _sonuclar.add(o);
    final p = await _deniz(game);
    _koy(p, 270, 22);
    final k = game.controls.keyboard;
    final iz = Izleyici(game, o)..bekle(0.3);
    k.right = true;
    iz.olc(4, her: (i) => k.jump = (i % (_hz * 0.7).round()) < _hz * 0.05);
    expect(p.swimming, isTrue);
    _degerlendir(o);
  });
}

/// Perde zamanı: ses geç başlayıp satırı uzatsa da sahne geri sarılmaz.
void _perdeZamani() {
  testWithGame<GolgeGame>(
    'perde zamanı geri gitmez (ses geç başlasa da)',
    _yeniOyun,
    (game) async {
      game.onGameResize(Vector2(1280, 720));
      game.debugLoadLevel(0);
      await game.ready();
      final n = game.narration;
      n.playCinematic(
        const ['Bir.', 'İki.', 'Üç.'],
        () {},
        scene: PerdeScene.values.first,
      );
      var once = n.sceneProgress, geri = 0.0;
      for (var i = 0; i < 60 * 20 && n.inCinematic; i++) {
        // Satırın sesi 0,8 sn gecikmeyle başlar, 6 sn sürer.
        if (i == 48) n.debugVoiceStarted(6);
        game.update(1 / 60);
        if (!n.inCinematic) break;
        final p = n.sceneProgress;
        if (once - p > geri) geri = once - p;
        once = p;
      }
      // ignore: avoid_print
      print('perde zamanı en çok ${geri.toStringAsFixed(3)} geri gitti');
      // P1 (bilinen): ses geç başlayınca satır uzar, oran küçülür; sahne
      // ~0,06 satır geri sarılır (60 Hz). Düzelince 0 olmalı.
      const bilinen = 0.075;
      if (geri <= 1e-9) {
        // ignore: avoid_print
        print('DÜZELDİ: perde zamanı geri gitmiyor; bilinen sınırı kaldırın.');
      }
      expect(geri, lessThanOrEqualTo(bilinen));
    },
  );
}

GolgeGame _yeniOyun() {
  GameRng.seed(7);
  return GolgeGame();
}

void _senaryo(
  String ad,
  List<String> harita,
  void Function(Izleyici iz, dynamic keys) adim,
) {
  testWithGame<GolgeGame>(ad, _yeniOyun, (game) async {
    final o = Olcum(ad, _hz);
    _sonuclar.add(o);
    GolgeGame.debugLevels = [
      LevelDef(
        title: 'ÖLÇÜM',
        subtitle: '',
        theme: LevelTheme.cistern,
        map: harita,
      ),
    ];
    game.onGameResize(Vector2(1280, 720));
    game.debugLoadLevel(0);
    await game.ready();
    game.cinematic = false;
    adim(Izleyici(game, o), game.controls.keyboard);
    expect(game.player!.kuklaOn, isTrue);
    _degerlendir(o);
  });
}

const _denizBolumu = 20;

Future<Player> _deniz(GolgeGame game) async {
  game.onGameResize(Vector2(1280, 720));
  game.debugLoadLevel(_denizBolumu);
  await game.ready();
  game.cinematic = false;
  return game.player!;
}

void _koy(Player p, double c, double r) {
  p.position.setValues(
    (c + 0.5) * kTile - Player.w / 2,
    (r + 0.5) * kTile - Player.h / 2,
  );
  p.velocity.setZero();
}
