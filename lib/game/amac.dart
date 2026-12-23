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
    'Kandilciler ustanı götürdü. Peşlerinden gitmek için üç kolu bul, kapıları aç ve sarnıçtan çık',
    'The Lamplighters took your master. To follow them, find three levers, open the gates and leave the cistern',
    _kol,
  ),
  1: (
    'Kulede bağlı duran üç yelkovanı çevir. Rüzgâr uyanınca seni Hezarfen\'in kanatlarına çıkaracak',
    'Turn the three tied weathervanes in the tower. The wind will wake and lift you to Hezarfen\'s wings',
    _kapak,
  ),
  2: (
    'Kandilcilerin üç balona bağladığı ışıkları serbest bırak, sonra Güneşin Kapısı\'na uç',
    'Free the lights the Lamplighters tied to three balloons, then fly to the Sun\'s Gate',
    _kapak,
  ),
  3: (
    'Simurg\'un tüylerini topla ve sunağa götür. Ayna salonu ancak öyle açılır',
    'Gather the Simurgh\'s feathers and take them to the altar. Only then will the hall of mirrors open',
    _tuy,
  ),
  4: (
    'Dağdaki üç işaret ateşini yak. Ayaz Ata ışığının herkes için yandığını görürse fırtınayı dindirecek',
    'Light the three signal fires on the mountain. If Ayaz Ata sees that your light burns for everyone, he will calm the storm',
    _kapak,
  ),
  5: (
    'Kandilciler hayvanları gölgelerinden ayırmış. Her hayvanı eşine kavuştur, gemi yeniden ısınsın',
    'The Lamplighters parted the animals from their shadows. Bring each one back to its mate and warm the ark again',
    _es,
  ),
  6: (
    'Yıldız taşlarını kabartmadaki aslanın yıldızlarına göre diz. Göğün kapısı öyle açılacak',
    'Set the star stones to match the stars on the carved lion. That will open the gate of the sky',
    (g) => _say<StarStone>(g, (k) => k.correct),
  ),
  7: (
    'Yere düşmüş üç başı doğuya çevir. Her başta güneş biraz daha yükselir, Kandilciler güneşten kaçar',
    'Turn the three fallen heads to the east. With each one the sun climbs higher, and the Lamplighters flee from it',
    _kapak,
  ),
  8: (
    'Kandilcilerin karda bıraktığı dört deveyi bul ve Ejder\'in eteğine götür',
    'Find the four camels the Lamplighters left in the snow and lead them to the Foot of the Dragon',
    _kapak,
  ),
  9: (
    'Ustanı taşıyan kervan karşı yamaçta. Ona yetiş ve Erzurum\'a önce sen in',
    'The caravan carrying your master is on the far slope. Catch it and reach Erzurum first',
    (g) => _say<KervanYarisi>(g, (k) => k.gecti),
  ),
  10: (
    'Çığ geliyor. Üç köyün çanını çalıp herkesi uyandır, sığınağa kadar durma',
    'An avalanche is coming. Ring the bells of three villages to wake everyone, and do not stop until the shelter',
    (g) => _say<KoyCani>(g, (k) => k.caldi),
  ),
  11: (
    'Kandilcilerin kapattığı üç güvercinliği aç. Kuşlar seni Uçhisar\'a taşıyacak',
    'Open the three dovecotes the Lamplighters boarded up. The birds will carry you up Uçhisar',
    _kapak,
  ),
  12: (
    'Kandilcilerin kapattığı üç hava kapağını aç, yeraltı şehri yeniden nefes alsın',
    'Open the three air lids the Lamplighters shut, so the underground city can breathe again',
    _kapak,
  ),
  13: (
    'Susturulmuş neyi, kudümü ve rebabı yeniden çaldır. Düğün gecesi öyle başlayacak',
    'Make the silenced ney, kudüm and rebab play again. Then the wedding night can begin',
    _kapak,
  ),
  14: (
    'Erlik\'in kafeslere kapattığı kutları kurtar. Her kut bir kapı açar',
    'Free the kut lights Erlik has locked in cages. Each one opens a gate',
    _kafes,
  ),
  15: (
    'Ocakları yak, körüklere bas ve demir dağı erit. Ergenekon\'dan başka çıkış yok',
    'Light the forges, pump the bellows and melt the iron mountain. There is no other way out of Ergenekon',
    (g) => _say<IronVein>(g, (k) => k.opening),
  ),
  16: (
    'Kamın dört davulunu çal. Her davul seni yukarı taşıyacak bir yıldız ırmağı uyandırır',
    'Beat the shaman\'s four drums. Each one wakes a river of stars that will carry you up',
    _kapak,
  ),
  17: (
    'Ak Geyik\'i ışıkla köklerin üstüne getir ve yolu aç. Sonra Hayat Ağacı\'nın kilidine güneşi düşür',
    'Lead the White Deer onto the roots with light to open the way. Then bring the sun to the lock of the Tree of Life',
    (g) => _say<DeerPlate>(g, (k) => k.woke),
  ),
  18: (
    'Üç kam aynasını güneşe çevir, Altın Kapı aydınlansın. Sonra Tulpar\'a bin',
    'Turn three shaman\'s mirrors to the sun to light the Golden Gate. Then ride Tulpar',
    _kapak,
  ),
  19: (
    'Kafeslerdeki ışıkları serbest bırak ve Yeşil Kubbe\'ye, ustana ulaş',
    'Free the caged lights and reach your master at the Green Dome',
    _kafes,
  ),
  20: (
    'Denize dökülen ilk toprağın üç parçasını bul ve Ak Ana\'ya götür',
    'Find the three pieces of the first earth that fell into the sea and bring them to Ak Ana',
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
