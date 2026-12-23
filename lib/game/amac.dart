import 'golge_game.dart';
import 'gorevler_gok.dart';
import 'legends.dart';
import 'derinkuyu.dart';
import 'entities.dart';
import 'ergenekon.dart';
import 'erlik.dart';
import 'nemrut.dart';
import 'otuken.dart';
import 'puzzles.dart';
import 'ski_kervan.dart';
import 'strings.dart';

// Bölümün amacı: başta söylenir, işi sayılabiliyorsa sol üstte küçük
// işaretlerle ilerler. Her bölümün bir amacı vardır; yeni bölüm eklenince
// buraya da yazılır (test/amac_test.dart denetler).

/// (Türkçe, İngilizce, yapılan/toplam işi sayan ya da null).
typedef Amac = (String, String, (int, int) Function(GolgeGame)?);

(int, int) _say<T>(GolgeGame g, bool Function(T) oldu) {
  final hepsi = g.world.children.whereType<T>().toList();
  return (hepsi.where(oldu).length, hepsi.length);
}

(int, int) _kapak(GolgeGame g) => _say<NefesKapagi>(g, (k) => k.open);
(int, int) _kol(GolgeGame g) => _say<Lever>(g, (k) => k.pulled);
/// Alınan tüyler dünyadan kalkar: kalanlardan sayılır.
(int, int) _tuy(GolgeGame g) {
  final hepsi = g.level.featherCells.length;
  return (hepsi - _say<SimurgFeather>(g, (t) => !t.taken).$1, hepsi);
}

/// Kavuşan eşler: duvarda bekleyen gölgeler ve terazideki çift.
(int, int) _es(GolgeGame g) {
  final (a, b) = _say<Pedestal>(g, (p) => p.matched);
  final (c, d) = _say<ArkScale>(g, (t) => t.solved);
  return (a + c, b + d);
}

(int, int) _kafes(GolgeGame g) => _say<KutCage>(g, (k) => k.freed);

final amaclar = <int, Amac>{
  0: (
    'Sarnıcın kapılarını açan kolları bul, Gölge Kapısı\'na ulaş',
    'Find the levers that open the cistern\'s gates and reach the Shadow Gate',
    _kol,
  ),
  1: (
    'Kandilciler yelkovanları bağlamış, lodos uyumuş. Üçünü çevir; rüzgâr seni Hezarfen\'in kanatlarına çıkarsın',
    'The Lamplighters tied the weathervanes, and the south wind sleeps. Turn all three; it will lift you to Hezarfen\'s wings',
    _kapak,
  ),
  2: (
    'Kandilciler kırık güneşin ışığını üç balona bağlamış. İplerini çöz, ışık göğe dönsün; sonra Güneşin Kapısı\'na uç',
    'The Lamplighters tied the broken sun\'s light to three balloons. Untie them, let it return to the sky; then fly to the Sun\'s Gate',
    _kapak,
  ),
  3: (
    'Simurg\'un tüylerini topla, sunağa götür; ayna salonu açılsın',
    'Gather the Simurgh\'s feathers for the altar, and open the hall of mirrors',
    _tuy,
  ),
  4: (
    'Ayaz Ata ışıkla çıkılmaz der. Sönmüş üç işaret ateşini yak; ışığının herkes için yandığını görsün, fırtına dinsin',
    'Ayaz Ata says no light may climb here. Light the three dead signal fires; let him see your light burns for all, and the storm will calm',
    _kapak,
  ),
  5: (
    'Kandilciler hayvanların gölgelerini eşlerinden koparmış. Herkesi eşine kavuştur, gemi yeniden ısınsın',
    'The Lamplighters tore the animals\' shadows from their mates. Reunite them all, and warm the ark again',
    _es,
  ),
  6: (
    'Antiokhos\'un yıldızlarını doğru diz; göğün kapısı açılsın',
    'Set the stars of Antiochus in order, and open the gate of the sky',
    (g) => _say<StarStone>(g, (k) => k.correct),
  ),
  7: (
    'Kandilciler güneşten korkar. Düşmüş üç başı doğuya çevir; her başta gök biraz daha ağarsın',
    'The Lamplighters fear the sun. Turn the three fallen heads to the east; with each, the sky grows lighter',
    _kapak,
  ),
  8: (
    'Ustanı götüren kervan develerini karda bırakmış. Hepsini bul, Ejder\'in eteğine ulaştır',
    'The caravan that took your master left its camels in the snow. Find them all and lead them to the Foot of the Dragon',
    _kapak,
  ),
  9: (
    'Ustan karşı yamaçtaki kervanda. Kandilcilere yetiş, Erzurum\'a onlardan önce in',
    'Your master is in the caravan across the slope. Catch the Lamplighters and reach Erzurum before them',
    (g) => _say<KervanYarisi>(g, (k) => k.gecti),
  ),
  10: (
    'Kandilciler ejderi uyandırdı. Köylerin çanını çal, herkes uyansın; sığınağa kadar durma',
    'The Lamplighters woke the dragon. Ring the village bells to wake everyone, and do not stop until the shelter',
    (g) => _say<KoyCani>(g, (k) => k.caldi),
  ),
  11: (
    'Kandilciler güvercinlikleri kapatmış. Üçünü de aç; kuşlar seni Uçhisar\'a taşısın',
    'The Lamplighters boarded up the dovecotes. Open all three; the doves will lift you up Uçhisar',
    _kapak,
  ),
  12: (
    'Kandilciler şehrin nefesini kesmiş. Üç hava kapağını aç; Derinkuyu yeniden nefes alsın',
    'The Lamplighters choked the city\'s breath. Open the three air lids, and let Derinkuyu breathe again',
    _kapak,
  ),
  13: (
    'Kandilciler gelince sazlar susmuş. Neyi, kudümü ve rebabı uyandır; düğün gecesi başlasın',
    'When the Lamplighters came, the music fell silent. Wake the ney, the kudüm and the rebab, and let the wedding night begin',
    _kapak,
  ),
  14: (
    'Erlik\'in kafeslediği kutları kurtar',
    'Free the kut lights that Erlik has caged',
    _kafes,
  ),
  15: (
    'Körükleri çalıştır, demir dağı erit; Ergenekon\'dan çık',
    'Work the bellows, melt the iron mountain, and leave Ergenekon',
    (g) => _say<IronVein>(g, (k) => k.opening),
  ),
  16: (
    'Kamın davulları susmuş, yıldız ırmakları uyuyor. Dördünü de çal; seni güneşin eşiğine taşısınlar',
    'The shaman\'s drums are silent and the rivers of stars asleep. Beat all four; they will carry you to the threshold of the sun',
    _kapak,
  ),
  17: (
    'Ak Geyik\'e yol aç; Hayat Ağacı\'nın kilidini güneşe kavuştur',
    'Clear the way for the White Deer and bring the sun to the Tree of Life',
    (g) => _say<DeerPlate>(g, (k) => k.woke),
  ),
  18: (
    'Erlik\'in bulutları Altın Kapı\'yı karartmış. Üç kam aynasını güneşe çevir, kapı yansın; sonra Tulpar\'a bin',
    'Erlik\'s clouds have darkened the Golden Gate. Turn three shaman\'s mirrors to the sun to light it; then ride Tulpar',
    _kapak,
  ),
  19: (
    'Kafeslerdeki ışıkları sal, ustanın kandiline ulaş',
    'Free the caged lights and reach your master\'s lamp',
    _kafes,
  ),
  20: (
    'Kişi\'nin ağzından suya dökülen ilk toprağın üç parçasını bul, Ak Ana\'ya götür',
    'Find the three pieces of the first earth that fell from Kişi\'s mouth, and bring them to Ak Ana',
    (g) => _say<IlkToprak>(g, (k) => k.alindi),
  ),
};

String amacMetni(int bolum) {
  final a = amaclar[bolum];
  return a == null ? '' : (S.en ? a.$2 : a.$1);
}

/// Yapılan ve toplam iş; sayılmıyorsa null.
(int, int)? amacSayisi(GolgeGame g) {
  final f = amaclar[g.levelIndex]?.$3;
  if (f == null) return null;
  final (n, t) = f(g);
  return t < 1 ? null : (n, t);
}
