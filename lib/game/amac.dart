import 'golge_game.dart';
import 'gorevler_gok.dart';
import 'legends.dart';
import 'derinkuyu.dart';
import 'entities.dart';
import 'ergenekon.dart';
import 'erlik.dart';
import 'nemrut.dart';
import 'otuken.dart';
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

(int, int) _kafes(GolgeGame g) => _say<KutCage>(g, (k) => k.freed);

final amaclar = <int, Amac>{
  0: (
    'Sarnıcın kapılarını açan kolları bul, Gölge Kapısı\'na ulaş',
    'Find the levers that open the cistern\'s gates and reach the Shadow Gate',
    _kol,
  ),
  1: (
    'Üç yelkovanı lodosa çevir; rüzgâr seni Hezarfen\'in kanatlarına çıkarsın',
    'Turn the three weathervanes to the south wind; it will lift you to Hezarfen\'s wings',
    _kapak,
  ),
  2: (
    'Bağlı üç balonu çöz, taşıdıkları ışık kırık güneşe dönsün; sonra Güneşin Kapısı\'na uç',
    'Untie the three captive balloons and send their light back to the broken sun; then fly to its Gate',
    _kapak,
  ),
  3: (
    'Simurg\'un tüylerini topla, sunağa götür; ayna salonu açılsın',
    'Gather the Simurgh\'s feathers for the altar, and open the hall of mirrors',
    _tuy,
  ),
  4: (
    'Ağrı\'nın üç işaret ateşini yak; her ateşte fırtına biraz daha dinsin',
    'Light Ararat\'s three signal fires; with each, the storm grows calmer',
    _kapak,
  ),
  5: (
    'Gemide eşini bekleyen hayvanları gölgelerine kavuştur',
    'Bring the ark\'s waiting animals back to their shadows',
    null,
  ),
  6: (
    'Antiokhos\'un yıldızlarını doğru diz; göğün kapısı açılsın',
    'Set the stars of Antiochus in order, and open the gate of the sky',
    (g) => _say<StarStone>(g, (k) => k.correct),
  ),
  7: (
    'Düşmüş üç başı güneşe çevir; her başta gök biraz daha ağarsın',
    'Turn the three fallen heads to the sun; with each, the sky grows lighter',
    _kapak,
  ),
  8: (
    'Karda kalan kervan develerini bul, hepsini Erzurum\'a götür',
    'Find the caravan camels lost in the snow and lead them all to Erzurum',
    _kapak,
  ),
  9: (
    'Kandilci kervanına yetiş, Erzurum\'a ondan önce in',
    'Catch the Lamplighters\' caravan and reach Erzurum before it',
    (g) => _say<KervanYarisi>(g, (k) => k.gecti),
  ),
  10: (
    'Çığ geliyor: köylerin çanını çal, herkes uyansın; sığınağa kadar durma',
    'The avalanche is coming: ring the village bells to wake everyone, and do not stop until the shelter',
    (g) => _say<KoyCani>(g, (k) => k.caldi),
  ),
  11: (
    'Kapatılmış üç güvercinliği aç; kuşlar seni Uçhisar\'a taşısın',
    'Open the three boarded dovecotes; the doves will lift you up Uçhisar',
    _kapak,
  ),
  12: (
    'Üç hava kapağını aç; Derinkuyu yeniden nefes alsın',
    'Open the three air lids, and let Derinkuyu breathe again',
    _kapak,
  ),
  13: (
    'Neyi, kudümü ve rebabı uyandır; Şeb-i Arûs başlasın',
    'Wake the ney, the kudüm and the rebab, and let Sheb-i Arus begin',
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
    'Kamın dört davulunu çal; yıldız ırmakları akıp seni güneşin eşiğine taşısın',
    'Beat the shaman\'s four drums; rivers of stars will flow and carry you to the threshold of the sun',
    _kapak,
  ),
  17: (
    'Ak Geyik\'e yol aç; Hayat Ağacı\'nın kilidini güneşe kavuştur',
    'Clear the way for the White Deer and bring the sun to the Tree of Life',
    (g) => _say<DeerPlate>(g, (k) => k.woke),
  ),
  18: (
    'Üç kam aynasını güneşe çevir, Ülgen\'in Altın Kapısı yansın; sonra Tulpar\'a bin',
    'Turn three shaman\'s mirrors to the sun to light Ülgen\'s Golden Gate; then ride Tulpar',
    _kapak,
  ),
  19: (
    'Kafeslerdeki ışıkları sal, ustanın kandiline ulaş',
    'Free the caged lights and reach your master\'s lamp',
    _kafes,
  ),
  20: (
    'Dünyanın ilk suyuna dal, Kişi\'nin sakladığı üç avuç toprağı Ak Ana\'ya götür',
    'Dive into the world\'s first water and bring Ak Ana the three handfuls of earth that Kişi hid',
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
