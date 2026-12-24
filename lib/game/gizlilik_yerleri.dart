import 'gizlilik.dart';

// Bölümlerin gizlilik düzeni: saklanma yerleri, ışık taşıyan Kandilciler.
// Sütun ve satırlar maps.dart'taki haritaya göredir; yalnız
// boş hücreye yazılır (test/gizlilik_test.dart denetler).

/// Yerebatan.
const gizliYerebatan = Gizlilik(
  kovuklar: [(301, 14), (306, 14), (420, 14), (432, 14)],
  gecitler: [
    (408, 2, 14),
    (415, 3, 14),
    (437, 2, 14),
    (467, 2, 14),
    (501, 2, 14),
  ],
  agirKollar: [(464, 14, 451, 8, 13, false), (498, 14, 485, 8, 13, true)],
);

/// Kaf.
const gizliKaf = Gizlilik(calilar: [(53, 10), (424, 18), (448, 18), (476, 18)]);

/// Ağrı.
const gizliAgri = Gizlilik(
  calilar: [
    (271, 11),
    (280, 11),
    (289, 11),
    (93, 17),
    (266, 17),
    (275, 17),
    (284, 17),
  ],
);

/// Nuh'un Gemisi.
const gizliGemi = Gizlilik(
  kovuklar: [
    (520, 8),
    (538, 8),
    (550, 8),
    (16, 26),
    (34, 26),
    (46, 26),
    (114, 26),
    (125, 26),
  ],
  nobetler: [(534, 7, 543, 4, 7)],
);

/// Nemrut.
const gizliNemrut = Gizlilik(
  calilar: [
    (566, 8),
    (604, 8),
    (623, 8),
    (138, 20),
    (275, 20),
    (292, 20),
    (304, 20),
    (318, 20),
  ],
  nobetler: [(303, 19, 313, 14, 19)],
);

/// Gün Doğumu.
const gizliGunDogumu = Gizlilik(
  calilar: [
    (566, 14),
    (581, 14),
    (28, 20),
    (122, 20),
    (133, 20),
    (148, 20),
    (168, 20),
  ],
  nobetler: [(554, 13, 570, 8, 13)],
);

/// Kar Yolu.
const gizliKarYolu = Gizlilik(
  calilar: [(287, 20), (519, 20), (533, 20), (543, 20)],
  nobetler: [(308, 19, 312, 14, 19)],
);

/// Peri Bacaları.
const gizliPeri = Gizlilik(
  calilar: [
    (645, 16),
    (657, 22),
    (270, 26),
    (296, 26),
    (320, 26),
    (418, 26),
    (435, 26),
  ],
  nobetler: [(308, 25, 318, 20, 25)],
);

/// Derinkuyu.
const gizliDerinkuyu = Gizlilik(
  kovuklar: [
    (378, 8),
    (74, 16),
    (111, 20),
    (120, 20),
    (205, 24),
    (218, 24),
    (230, 24),
    (238, 24),
  ],
  nobetler: [(375, 7, 381, 3, 7)],
);

/// Şeb-i Arûs.
const gizliKonya = Gizlilik(
  kovuklar: [
    (120, 28),
    (336, 34),
    (349, 34),
    (358, 34),
    (385, 44),
    (394, 44),
    (400, 44),
    (409, 44),
  ],
  nobetler: [(145, 27, 153, 23, 27)],
);

/// Yeşil Kubbe.
const gizliYesilKubbe = Gizlilik(
  kovuklar: [(90, 52), (107, 52), (120, 52), (142, 52), (179, 52), (188, 52)],
  nobetler: [(124, 51, 129, 46, 51)],
);
