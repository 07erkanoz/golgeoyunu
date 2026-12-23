import 'package:flame/components.dart';

import 'golge_game.dart';
import 'level.dart';
import 'strings.dart';

// Yer bilgisi: Sâye önemli bir yerde durup beklerse altta oranın adı ve kısa
// bilgisi yazılır; yürüyünce silinir. Gerçek yerler için gerçek bilgi,
// söylence için kaynağı: kesin olmayan "rivayet" diye söylenir.
// Kaynaklar docs/YER_BILGILERI.md'de.

/// Bölüm → bölge sırası (levels.dart areas) → (Türkçe, İngilizce).
const _bolgeler = <int, Map<int, (String, String)>>{
  0: {
    0: (
      'Yerebatan Sarnıcı 6. yüzyılda İmparator Justinianus döneminde yapıldı. Tavanını 336 sütun taşır.',
      'The Basilica Cistern was built in the 6th century, in the reign of Justinian. Its vaults rest on 336 columns.',
    ),
    3: (
      'Sarnıçta iki Medusa başı sütun altlığı olarak kullanılmıştır. Biri yan, biri baş aşağı durur; nedeni kesin bilinmiyor.',
      'Two Medusa heads serve as column bases here. One lies sideways, one upside down; no one knows for certain why.',
    ),
    10: (
      'Suyu kilometrelerce öteden su kemerleri getirirdi. Sütunların boyu yaklaşık dokuz metredir.',
      'Aqueducts brought the water from many kilometres away. The columns stand about nine metres tall.',
    ),
    11: (
      'Yunan söylencesinde Medusa\'nın gözüne bakan taş kesilir. Yapılara başı, kötülüğü uzak tutsun diye konurdu.',
      'In Greek myth, whoever meets Medusa\'s eyes turns to stone. Her head was set on buildings to keep evil away.',
    ),
  },
  1: {
    0: (
      'Galata Kulesi\'ni 14. yüzyılda Cenevizliler yaptı. Kule, kolonilerini çeviren surların baş kulesiydi.',
      'The Genoese built the Galata Tower in the 14th century. It was the chief tower of the walls around their colony.',
    ),
    10: (
      'Evliya Çelebi, Hezarfen Ahmed Çelebi\'nin bu kuleden Üsküdar\'a uçtuğunu yazar. Uçuşu anlatan başka çağdaş kaynak bilinmiyor.',
      'Evliya Çelebi writes that Hezarfen Ahmed Çelebi flew from this tower to Üsküdar. No other source of the time is known to tell of it.',
    ),
  },
  2: {
    5: (
      'Evliya Çelebi, Lagari Hasan Çelebi\'nin IV. Murad zamanında barutlu bir fişekle göğe çıktığını anlatır.',
      'Evliya Çelebi tells how Lagari Hasan Çelebi rose into the sky on a gunpowder rocket in the days of Murad IV.',
    ),
    9: (
      'İstanbul\'un iki rüzgârı: güneybatıdan esen ılık lodos, kuzeydoğudan esen serin poyraz.',
      'Istanbul\'s two winds: the warm lodos from the southwest and the cool poyraz from the northeast.',
    ),
  },
  3: {
    4: (
      'Kuşların yolculuğunu Feridüddin Attâr, Mantıku\'t-Tayr\'da anlatır. Simurg\'a varmak için yedi vadi aşılır; Hayret bunlardan biridir.',
      'Farid ud-Din Attar tells of the birds\' journey in The Conference of the Birds. Seven valleys lead to the Simurgh; Bewilderment is one.',
    ),
    9: (
      'Farsçada "si murg" otuz kuş demektir. Yolun sonunda otuz kuş, aradıkları Simurg\'un kendileri olduğunu görür.',
      'In Persian "si murgh" means thirty birds. At the end of the road, thirty birds find that the Simurgh they sought is themselves.',
    ),
  },
  4: {
    0: (
      'Ağrı Dağı 5.137 metreyle Türkiye\'nin en yüksek dağıdır. Bir yanardağdır; doruğu hep buzludur.',
      'Mount Ağrı, or Ararat, is Türkiye\'s highest mountain at 5,137 metres. It is a volcano, and its summit is always ice.',
    ),
    5: (
      'Akori, dağın eteğinde bir köydü. Bir söylenceye göre Nuh ilk asmayı burada dikti. Köy 1840 depreminde kayaların altında kaldı.',
      'Akori was a village on the mountain\'s flank. One legend says Noah planted the first vine here. The 1840 earthquake buried it.',
    ),
    6: (
      'Aziz Hakob Manastırı Akori\'nin üstündeydi. O da 1840 depreminde yok oldu.',
      'The monastery of St. Hakob stood above Akori. It too was lost in the earthquake of 1840.',
    ),
  },
  5: {
    0: (
      'Nuh\'un tufanı Tevrat\'ta da Kur\'an\'da da anlatılır. Benzer, daha eski bir tufan öyküsü Gılgamış Destanı\'ndadır.',
      'Noah\'s flood is told in both the Torah and the Qur\'an. An older flood story much like it is in the Epic of Gilgamesh.',
    ),
    9: (
      'Tevrat\'ta güvercin zeytin yaprağıyla döner: sular çekilmiştir. Bu yüzden güvercin ve zeytin dalı barışın simgesidir.',
      'In the Torah the dove returns with an olive leaf: the waters have gone down. So the dove and the olive branch came to mean peace.',
    ),
  },
  6: {
    1: (
      'Kommagene Kralı I. Antiokhos, MÖ 1. yüzyılda bu dağa kendi heykelini tanrıların yanına diktirdi.',
      'In the 1st century BC King Antiochus I of Commagene set his own statue here beside the gods.',
    ),
    4: (
      'Heykellerin arkasına kralın vasiyeti Yunanca kazınmıştır: törenlerin nasıl yapılacağını anlatır.',
      'The king\'s testament is carved in Greek behind the statues: it tells how the rites are to be kept.',
    ),
    5: (
      'Aslan kabartmasının üstünde yıldızlar, ay ve üç gezegen vardır. Bilinen en eski yıldız haritalarından sayılır.',
      'Stars, a moon and three planets are carved on the lion relief. It is counted among the oldest known horoscopes.',
    ),
    7: (
      'Tepe, kırma taştan yığılmış yaklaşık 50 metrelik bir tümülüstür. Kralın mezarı içinde arandı, bulunamadı.',
      'The summit is a mound of crushed stone about 50 metres high. The king\'s tomb has been sought inside it, but never found.',
    ),
  },
  7: {
    2: (
      'Doğu Terası gün doğumuna bakar. Oturan heykellerin boyu sekiz ile on metre arasındadır.',
      'The East Terrace faces the sunrise. The seated statues stood eight to ten metres tall.',
    ),
    4: (
      'Başlar depremlerle gövdelerinden düştü. Tanrıların iki adı vardı, biri Yunan, biri Pers: Zeus-Oromasdes gibi.',
      'Earthquakes shook the heads from their bodies. The gods bore two names, one Greek and one Persian, as in Zeus-Oromasdes.',
    ),
  },
  8: {
    3: (
      'Erzurum yöresinin eski evlerinde tandır odasını kırlangıç örtü kapatır: iç içe döndürülen kirişler tepede bir ışık deliği bırakır.',
      'The hearth room of an old Erzurum house has a swallow-dome roof: beams turned one upon another, leaving an opening for light.',
    ),
  },
  9: {
    5: (
      'Erzurum Kalesi\'nin 5. yüzyılda, Bizans döneminde kurulduğu düşünülür. Şehrin o zamanki adı Theodosiopolis\'ti.',
      'Erzurum Castle is thought to date from the 5th century, in Byzantine times. The city was then called Theodosiopolis.',
    ),
  },
  11: {
    0: (
      'Nevşehir\'in eski adı Muşkara\'ydı. 18. yüzyılda burada doğan Damat İbrahim Paşa köyü şehre çevirdi; adı Nevşehir, "yeni şehir" oldu.',
      'Nevşehir was once called Muşkara. In the 18th century Damat İbrahim Pasha, born here, made the village a city: Nevşehir, "new town".',
    ),
    1: (
      'Peri bacaları yanardağ külünden oluşan yumuşak tüftür. Üstteki sert taş şapka, altını yağmurdan korur.',
      'Fairy chimneys are soft tuff, made of volcanic ash. The hard stone cap on top shelters what is below from the rain.',
    ),
    2: (
      'Güvercinler gübresi için beslenir, gübre bağlara serilirdi. Kuşlar görsün diye ağızların çevresi badanalanırdı.',
      'Pigeons were kept for their droppings, which fed the vineyards. The openings were whitewashed so the birds would see them.',
    ),
    4: (
      'Kapadokya\'nın kiliseleri örülmedi, kayaya oyuldu: kemeri de sütunu da aynı kayadandır.',
      'Cappadocia\'s churches were not built but carved: arch and column alike are the same living rock.',
    ),
    7: (
      'Halk inancında Albastı lohusaları basan kızıl bir ruhtur. Demirden korktuğuna inanılır; eve demir asılırdı.',
      'In folk belief Albastı is a red spirit that preys on new mothers. She is said to fear iron, so iron was hung in the house.',
    ),
    8: (
      'Zelve\'de insanlar kayaya oyulmuş evlerde 1952\'ye kadar yaşadı. Kaya düşmeleri yüzünden köy taşındı.',
      'People lived in Zelve\'s rock-cut homes until 1952. Falling rock forced the village to move.',
    ),
    9: (
      'Uçhisar Kalesi örülmüş değil, içi oyulmuş dev bir kayadır: odalar, basamaklar, tünellerle dolu.',
      'Uçhisar Castle was not built: it is one huge hollowed rock, full of rooms, steps and tunnels.',
    ),
  },
  12: {
    0: (
      'Derinkuyu yaklaşık 85 metre derine iner. 1963\'te bir evin onarımı sırasında yeniden bulundu.',
      'Derinkuyu reaches about 85 metres down. It was found again in 1963, while a house was being repaired.',
    ),
    1: (
      'Hayvanlar girişe yakın üst katlarda tutulurdu. Ahırlar bu yüzden yukarıdadır.',
      'Animals were kept on the upper floors, near the entrance. That is why the stables are up here.',
    ),
    2: (
      'Üzüm burada ezilirdi. Duvara ve tabana oyulmuş delikler, oluklar hâlâ durur.',
      'Grapes were pressed here. The holes and channels cut into wall and floor can still be seen.',
    ),
    3: (
      'Şehri elliden çok havalandırma bacası nefeslendirirdi. En büyüğü yaklaşık 55 metredir, kuyu olarak da kullanılırdı.',
      'More than fifty shafts let the city breathe. The largest, about 55 metres deep, seems to have served as a well too.',
    ),
    5: (
      'Beşik tonozlu bu salona okul denir. Ama bu yalnız bir yorumdur; ne için yapıldığı kesin bilinmiyor.',
      'This barrel-vaulted hall is called the school. That is only a guess; no one is certain what it was for.',
    ),
    6: (
      'En alt katta kayaya oyulmuş, haç planlı bir kilise vardır.',
      'On the lowest floor is a church carved from the rock in the shape of a cross.',
    ),
    7: (
      'Katları birbirinden ayıran yuvarlak taşlar yalnız içeriden kapatılırdı.',
      'The round stones that sealed each floor could be closed only from within.',
    ),
  },
  13: {
    1: (
      'Konya ovasındaki Çatalhöyük yaklaşık 9 bin yıllıktır. Evlere damdan, merdivenle girilirdi; ölüler evin tabanına gömülürdü.',
      'Çatalhöyük, on the Konya plain, is about 9,000 years old. Houses were entered by ladder from the roof; the dead lay under the floors.',
    ),
    3: (
      'Alâeddin Camii bu tepededir. Selçuklu sultanlarının türbeleri caminin avlusunda durur.',
      'The Alâeddin Mosque crowns this hill. The tombs of Seljuk sultans stand in its courtyard.',
    ),
    4: (
      'Karatay Medresesi 1251\'de yapıldı. Kubbesinin çinileri yıldızlı göğü anlatır; bugün çini müzesidir.',
      'The Karatay Madrasa was built in 1251. The tiles of its dome show the starry sky; today it is a museum of tiles.',
    ),
    5: (
      'İnce Minareli Medrese 13. yüzyıldandır. Minaresinin büyük bölümü 1901\'de düşen yıldırımla yıkıldı.',
      'The Madrasa of the Slender Minaret is from the 13th century. Lightning brought down most of its minaret in 1901.',
    ),
    8: (
      'Şeb-i Arûs "düğün gecesi" demektir: Mevlânâ\'nın 17 Aralık 1273\'teki vefatı bir kavuşma sayılır.',
      'Sheb-i Arus means "wedding night": Mevlana\'s death on 17 December 1273 is held to be a reunion.',
    ),
  },
  14: {
    0: (
      'Altay Türklerinin inancında Erlik, yeraltı dünyasının efendisidir.',
      'In the belief of the Altai Turks, Erlik is lord of the world below.',
    ),
  },
  15: {
    1: (
      'Destana göre atalarımız dağların arasında kalır, demir dağı eritip çıkar. Reşîdüddin 14. yüzyılda bunu yetmiş körükle anlatır.',
      'In the legend the ancestors, shut in by mountains, melt the iron mountain and come out. Rashid al-Din, in the 14th century, tells of seventy bellows.',
    ),
    7: (
      'Çin kaynakları Göktürklerin dişi bir kurttan türediği söylencesini yazar. Kağan soyunun adı Aşina\'dır.',
      'Chinese sources record the legend that the Göktürks descend from a she-wolf. Their royal clan was called Ashina.',
    ),
  },
  16: {
    5: (
      'Kamın davulu yalnız çalgı değildir: göğe çıkarken bindiği at sayılır.',
      'A kam\'s drum is more than an instrument: it is held to be the horse that carries the kam to the sky.',
    ),
    6: (
      'Çolpan, Venüs\'ün eski Türkçe adıdır. Halk ona Çoban Yıldızı da der.',
      'Çolpan is the old Turkic name of Venus. People also call it the Shepherd\'s Star.',
    ),
  },
  17: {
    0: (
      'Ötüken, Göktürklerin kutlu yurduydu. Bugün Moğolistan\'daki Hangay Dağları\'nda olduğu düşünülür.',
      'Ötüken was the sacred homeland of the Göktürks. It is thought to lie in the Khangai Mountains of Mongolia.',
    ),
  },
  18: {
    2: (
      'Altay inancında Ülgen iyiliğin tanrısıdır; göğün en üst katında oturur.',
      'In Altai belief Ülgen is the god of good; he dwells in the highest layer of the sky.',
    ),
  },
  19: {
    0: (
      'Mevlânâ\'nın türbesinin üstündeki Kubbe-i Hadrâ, yani Yeşil Kubbe, turkuaz çinileriyle Konya\'nın simgesidir.',
      'The Kubbe-i Hadra, the Green Dome above Mevlana\'s tomb, is the emblem of Konya with its turquoise tiles.',
    ),
  },
  20: {
    0: (
      'Altay yaratılış anlatısında başlangıçta yalnız su vardır. Ak Ana sudan çıkar, "Yarat" der, yine suya döner.',
      'In the Altai creation story there is only water at first. Ak Ana rises from it, says "Create", and returns to the water.',
    ),
  },
};

/// Bölge adından ayrı, tek tek duran anıtlar: bölüm → (sütun, satır, ad,
/// metin; Türkçe ve İngilizce).
final _anitlar = <int, List<(int, int, String, String, String, String)>>{
  0: [
    (
      396,
      13,
      'Ağlayan Sütun',
      'Gövdesindeki oymalar gözyaşına, tavus gözüne ya da ağaç dalına benzetilir; sütun hep ıslaktır. Söylenceye göre yapımda ölen kölelere ağlar.',
      'The Weeping Column',
      'Its carvings are likened to tears, peacock eyes or branches, and the stone is always wet. Legend says it weeps for the slaves who died building it.',
    ),
  ],
  16: [
    for (final (c, r) in [(288, 23), (360, 11), (421, 23), (521, 21)])
      (
        c,
        r,
        'Kamın Kayını',
        'Altay töreninde kam, gövdesine çentikler açılmış bir kayına çıkar; her çentik göğün bir katıdır. Katların sayısı anlatıdan anlatıya değişir.',
        'The Shaman\'s Birch',
        'In the Altai rite the shaman climbs a birch cut with notches, each one a layer of the sky. The number of layers varies from telling to telling.',
      ),
  ],
  17: [
    for (final c in [24, 74, 100, 145, 482])
      (
        c,
        39,
        'Geyik Taşı',
        'Geyik taşları yaklaşık 3 bin yıllıktır; beşte dördünden çoğu Moğolistan\'dadır. Üstlerinde uçar gibi dizilmiş geyikler, halkalar, kemerler vardır.',
        'Deer Stone',
        'Deer stones are about 3,000 years old, and more than four in five stand in Mongolia. They bear flying deer, rings and belts.',
      ),
    for (final c in [48, 472])
      (
        c,
        39,
        'Balballar',
        'Göktürk mezarlarının çevresine dikilen taşlara balbal denir. Elinde kadeh tutan taş kişinin ölen kişiyi anlattığı düşünülür.',
        'Balbals',
        'The stones set around Göktürk graves are called balbals. The stone figure with a cup is thought to stand for the dead.',
      ),
    for (final c in [205, 617])
      (
        c,
        39,
        'Bilge Kağan Yazıtı',
        'Yazıt 735\'te dikildi. Türkçenin bilinen en eski uzun metinlerindendir; harflerini 1893\'te Vilhelm Thomsen çözdü.',
        'The Bilge Khagan Inscription',
        'Raised in 735, it is among the oldest long texts in Turkic. Vilhelm Thomsen deciphered its letters in 1893.',
      ),
  ],
};

/// Sâye durup bekleyince yakındaki yerin bilgisini anlatıcıya verir.
class YerBilgisi extends Component with HasGameReference<GolgeGame> {
  /// Beklenecek süre (saniye).
  static const double bekle = 1.6;
  double _dur = 0;

  /// Bu yerdeki bilgi: (ad, metin); yoksa null.
  (String, String)? bul() {
    final p = game.player;
    if (p == null) return null;
    final lv = game.levelIndex;
    (String, String)? en;
    var yakin = double.infinity;
    void bak(Vector2 at, double yari, String ad, String metin) {
      final dx = (p.center.x - at.x).abs(), dy = (p.center.y - at.y).abs();
      if (dx > yari * kTile || dy > 5 * kTile || dx >= yakin) return;
      yakin = dx;
      en = (ad, metin);
    }

    for (final (c, r, ad, metin, adEn, metinEn)
        in _anitlar[lv] ??
            const <(int, int, String, String, String, String)>[]) {
      bak(
        Vector2((c + 0.5) * kTile, (r + 0.5) * kTile),
        5,
        S.en ? adEn : ad,
        S.en ? metinEn : metin,
      );
    }
    if (en != null) return en;
    final adlar = game.level.def.areaTexts;
    for (final MapEntry(key: i, value: v)
        in (_bolgeler[lv] ?? const <int, (String, String)>{}).entries) {
      if (i >= game.level.placeCells.length || i >= adlar.length) continue;
      bak(
        game.level.placeCells[i] + Vector2.all(kTile / 2),
        11,
        adlar[i],
        S.en ? v.$2 : v.$1,
      );
    }
    return en;
  }

  @override
  void update(double dt) {
    final p = game.player;
    final duruyor =
        p != null &&
        !p.isDead &&
        !game.cinematic &&
        (p.onGround || p.swimming) &&
        !p.shadowSent &&
        p.velocity.length < 10;
    _dur = duruyor ? _dur + dt : 0;
    final goster = _dur > bekle && game.threat < 0.15 && !game.narration.busy;
    game.narration.yerBilgisi(goster ? bul() : null);
  }
}

/// Testler için: bilgisi olan bölge ve anıtlar.
Map<int, Iterable<int>> get yerBilgisiBolgeleri => {
  for (final e in _bolgeler.entries) e.key: e.value.keys,
};
