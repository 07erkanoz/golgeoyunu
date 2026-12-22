/// Anlatımın yeri: her bölüm fısıltısı oyunda nerede söylenir. Hepsi
/// seslendirilince oyun "sürekli anlatılan bir sese" dönüşüyordu; şimdi
/// oynanış sırasında az ve yerinde söz, rivayetler Umay ağacında (oyuncu
/// durup dinlerse), fazlası Defter'de.
///
/// İlk hâlini tools/anlatim_plani.py üretti; artık elle düzenlenir.
library;

enum WhisperPlace {
  /// Oynanış sırasında söz (başka söz varken hiç söylenmez).
  yazi,

  /// Tehlike anında kısa, sesli uyarı.
  tehlike,

  /// Umay ağacında, oyuncu durup dinlerse anlatılır (sesli).
  agac,

  /// Oyunda çıkmaz; Defter'de okunur.
  defter,
}

/// Bölüm → fısıltı sırası → (yer, anlatılacağı ağacın sütunu).
const whisperPlan = <int, Map<int, (WhisperPlace, int?)>>{
  0: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.agac, 19),
    3: (WhisperPlace.agac, 160),
    4: (WhisperPlace.tehlike, null),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.agac, 218),
    7: (WhisperPlace.tehlike, null),
    8: (WhisperPlace.defter, null),
    9: (WhisperPlace.agac, 284),
    10: (WhisperPlace.agac, 284),
    11: (WhisperPlace.agac, 335),
  },
  1: {
    0: (WhisperPlace.agac, 3),
    1: (WhisperPlace.tehlike, null),
    2: (WhisperPlace.tehlike, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.agac, 12),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.defter, null),
    7: (WhisperPlace.defter, null),
    // Uzatma (elle eklendi): zindanın ağacı.
    8: (WhisperPlace.agac, 24),
    // Uzatma (elle eklendi): kuyu, asansörler, nöbet rafı.
    9: (WhisperPlace.agac, 16),
    10: (WhisperPlace.agac, 5),
    11: (WhisperPlace.agac, 14),
  },
  2: {
    0: (WhisperPlace.agac, 132),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.tehlike, null),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.defter, null),
    7: (WhisperPlace.agac, 410),
    // Uzatma (elle eklendi): Lodos ile Poyraz, Uçurtmalar.
    8: (WhisperPlace.agac, 275),
    9: (WhisperPlace.agac, 345),
    10: (WhisperPlace.defter, null),
    11: (WhisperPlace.agac, 542),
    12: (WhisperPlace.agac, 628),
  },
  3: {
    0: (WhisperPlace.agac, 17),
    1: (WhisperPlace.agac, 29),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.defter, null),
    7: (WhisperPlace.agac, 193),
    // Uzatma (elle eklendi): Hayret Vadisi ve Otuz Kuş'un ağaçları.
    8: (WhisperPlace.agac, 125),
    9: (WhisperPlace.agac, 509),
    10: (WhisperPlace.agac, 268),
    11: (WhisperPlace.agac, 340),
    12: (WhisperPlace.agac, 416),
  },
  4: {
    0: (WhisperPlace.agac, 32),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.agac, 101),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.agac, 137),
    6: (WhisperPlace.defter, null),
    7: (WhisperPlace.agac, 321),
    8: (WhisperPlace.agac, 400),
    9: (WhisperPlace.agac, 484),
  },
  5: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.agac, 60),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.tehlike, null),
    5: (WhisperPlace.agac, 356),
    6: (WhisperPlace.defter, null),
    // Uzatma (elle eklendi): Delikli ve Yalpalayan Ambar'ın ağaçları.
    7: (WhisperPlace.agac, 178),
    8: (WhisperPlace.agac, 255),
    9: (WhisperPlace.agac, 400),
    10: (WhisperPlace.agac, 476),
    11: (WhisperPlace.agac, 546),
  },
  6: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.agac, 22),
    2: (WhisperPlace.agac, 42),
    3: (WhisperPlace.agac, 128),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.agac, 195),
    6: (WhisperPlace.tehlike, null),
    7: (WhisperPlace.defter, null),
    8: (WhisperPlace.agac, 195),
    9: (WhisperPlace.agac, 265),
    10: (WhisperPlace.agac, 353),
  },
  7: {
    0: (WhisperPlace.agac, 48),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.tehlike, null),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.defter, null),
    // Uzatma (elle eklendi): yeni kesitlerin ağaçları.
    6: (WhisperPlace.agac, 128),
    7: (WhisperPlace.agac, 194),
    8: (WhisperPlace.agac, 263),
    9: (WhisperPlace.agac, 353),
    10: (WhisperPlace.agac, 433),
  },
  8: {
    0: (WhisperPlace.agac, 52),
    1: (WhisperPlace.agac, 52),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.tehlike, null),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.agac, 338),
    7: (WhisperPlace.defter, null),
    8: (WhisperPlace.agac, 338),
    9: (WhisperPlace.agac, 413),
    10: (WhisperPlace.agac, 491),
  },
  9: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.agac, 218),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.agac, 861),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.defter, null),
    7: (WhisperPlace.tehlike, null),
  },
  10: {
    0: (WhisperPlace.agac, 86),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.agac, 86),
    3: (WhisperPlace.tehlike, null),
    4: (WhisperPlace.tehlike, null),
    5: (WhisperPlace.defter, null),
  },
  11: {
    0: (WhisperPlace.agac, 32),
    1: (WhisperPlace.agac, 32),
    2: (WhisperPlace.agac, 105),
    3: (WhisperPlace.agac, 105),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.agac, 153),
    6: (WhisperPlace.agac, 273),
    7: (WhisperPlace.defter, null),
    8: (WhisperPlace.defter, null),
    9: (WhisperPlace.agac, 393),
    10: (WhisperPlace.agac, 474),
    11: (WhisperPlace.agac, 554),
  },
  12: {
    0: (WhisperPlace.agac, 40),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.agac, 99),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.agac, 264),
    7: (WhisperPlace.agac, 322),
    8: (WhisperPlace.agac, 340),
    9: (WhisperPlace.agac, 422),
    10: (WhisperPlace.agac, 495),
  },
  13: {
    0: (WhisperPlace.agac, 35),
    1: (WhisperPlace.agac, 35),
    2: (WhisperPlace.agac, 88),
    3: (WhisperPlace.agac, 88),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.agac, 125),
    6: (WhisperPlace.agac, 125),
    7: (WhisperPlace.agac, 177),
    8: (WhisperPlace.agac, 177),
    9: (WhisperPlace.defter, null),
    10: (WhisperPlace.agac, 306),
    11: (WhisperPlace.agac, 306),
    12: (WhisperPlace.defter, null),
    13: (WhisperPlace.defter, null),
  },
  14: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.tehlike, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.tehlike, null),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.agac, 220),
    7: (WhisperPlace.agac, 548),
    8: (WhisperPlace.agac, 548),
    9: (WhisperPlace.agac, 293),
    10: (WhisperPlace.agac, 373),
    11: (WhisperPlace.agac, 457),
  },
  15: {
    0: (WhisperPlace.agac, 32),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.agac, 346),
    5: (WhisperPlace.defter, null),
    6: (WhisperPlace.tehlike, null),
    7: (WhisperPlace.agac, 496),
    8: (WhisperPlace.agac, 144),
    9: (WhisperPlace.agac, 215),
    10: (WhisperPlace.agac, 285),
  },
  16: {
    0: (WhisperPlace.agac, 42),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.agac, 110),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.agac, 160),
    6: (WhisperPlace.defter, null),
    7: (WhisperPlace.agac, 245),
    8: (WhisperPlace.agac, 284),
    // Uzatma (elle eklendi): Kuş Yolu Katı'nın ağaçları.
    9: (WhisperPlace.agac, 292),
    10: (WhisperPlace.agac, 358),
    11: (WhisperPlace.agac, 388),
    12: (WhisperPlace.agac, 473),
    13: (WhisperPlace.agac, 551),
  },
  17: {
    0: (WhisperPlace.agac, 102),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.defter, null),
    3: (WhisperPlace.agac, 102),
    4: (WhisperPlace.agac, 202),
    5: (WhisperPlace.agac, 202),
    6: (WhisperPlace.tehlike, null),
    7: (WhisperPlace.agac, 264),
    8: (WhisperPlace.agac, 264),
    9: (WhisperPlace.defter, null),
    10: (WhisperPlace.tehlike, null),
    11: (WhisperPlace.agac, 627),
    12: (WhisperPlace.agac, 627),
    13: (WhisperPlace.defter, null),
    14: (WhisperPlace.agac, 377),
  },
  18: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.agac, 92),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.agac, 126),
    5: (WhisperPlace.tehlike, null),
    6: (WhisperPlace.defter, null),
  },
  // Yeşil Kubbe (final; elle eklendi).
  19: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.defter, null),
    2: (WhisperPlace.agac, 78),
    3: (WhisperPlace.defter, null),
    4: (WhisperPlace.agac, 139),
    5: (WhisperPlace.agac, 139),
    6: (WhisperPlace.agac, 207),
    7: (WhisperPlace.tehlike, null),
    8: (WhisperPlace.defter, null),
  },
  // Ak Ana'nın Denizi (elle eklendi): ilk rivayet kıyıdaki Umay ağacında
  // (Yunus Koyu araya girince ilk hava cebi uzaklaştı), sonrakiler hava
  // ceplerinin ve Kişi'nin taşının Umay köklerinde.
  20: {
    0: (WhisperPlace.defter, null),
    1: (WhisperPlace.agac, 9),
    2: (WhisperPlace.tehlike, null),
    3: (WhisperPlace.agac, 400),
    4: (WhisperPlace.defter, null),
    5: (WhisperPlace.agac, 496),
    6: (WhisperPlace.tehlike, null),
    7: (WhisperPlace.defter, null),
  },
};

/// Fısıltının yeri (planda yoksa oynanış sırasında yazı).
(WhisperPlace, int?) whisperPlace(int level, int index) =>
    whisperPlan[level]?[index] ?? (WhisperPlace.defter, null);

/// Tehlike uyarısı haritadaki sabit yerinde değil, tehlikenin kendisine ilk
/// yaklaşırken söylenir: bölüm → harita işareti (level.dart) → fısıltı
/// sırası. Buradaki fısıltılar yerlerinde söylenmez.
const dangerWhispers = <int, Map<String, int>>{
  0: {'b': 4, 'u': 7},
  1: {'O': 1, 'k': 2},
  2: {'N': 4},
  8: {'/': 4},
};

/// Sâye bu kadar kare yaklaşınca uyarı söylenir (yatay, düşey).
const dangerReach = (12, 9);
