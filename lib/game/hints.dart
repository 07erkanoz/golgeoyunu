import 'package:flutter/foundation.dart';

import '../settings.dart';
import 'strings.dart';

/// Düzeneklerin nasıl kullanıldığını ilk karşılaşmada bir kez söyleyen
/// ipuçları. Her ipucu tam cümledir: önce ne yapılacağı ya da neyle
/// karşılaşıldığı, sonra nasıl, gerekirse neden. Kontroller cihaza göre yazılır: klavye, dokunmatik düğmeler ya
/// da dokunmatik hareket.
class Hints {
  Hints._();

  /// Dokunmatik cihaz mı (kontroller düğme ya da hareketle yazılır).
  static bool get touch => _touch;

  /// Tek bir kontrolün bu cihazdaki adı ('jump' → 'Boşluk' ya da düğme).
  static String control(String key) => sides(_controls[key] ?? key);

  static bool get _touch =>
      const bool.fromEnvironment('TOUCH') ||
      (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS));

  static Map<String, String> get _controls {
    if (!_touch) {
      return S.en
          ? const {
              'down': '↓',
              'up': '↑',
              'jump': 'Space',
              'glide': 'hold Space',
              'sneak': 'Shift',
              'firefly': 'F',
              'shadow': 'G',
              'move': '← →',
              'left': '←',
              'right': '→',
              'swim': 'the arrow keys',
            }
          : const {
              'down': '↓',
              'up': '↑',
              'jump': 'Boşluk',
              'glide': 'Boşluğu basılı tut',
              'sneak': 'Shift',
              'firefly': 'F',
              'shadow': 'G',
              'move': '← →',
              'left': '←',
              'right': '→',
              'swim': 'oklarla',
            };
    }
    if (Settings.touchGestures) {
      return S.en
          ? const {
              'down': 'drag down',
              'up': 'drag up',
              'jump': 'tap the right side',
              'glide': 'hold the right side',
              'sneak': 'tiptoe button',
              'firefly': 'tap ✨',
              'shadow': 'tap the shadow icon',
              'move': 'drag left or right',
              'left': 'drag left',
              'right': 'drag right',
              'swim': 'drag toward where you want to go',
            }
          : const {
              'down': 'aşağı sürükle',
              'up': 'yukarı sürükle',
              'jump': 'sağ yarıya dokun',
              'glide': 'sağ yarıya basılı tut',
              'sneak': 'parmak ucu düğmesi',
              'firefly': '✨ simgesine dokun',
              'shadow': 'gölge simgesine dokun',
              'move': 'sola ya da sağa sürükle',
              'left': 'sola sürükle',
              'right': 'sağa sürükle',
              'swim': 'parmağını gideceğin yöne sürükle',
            };
    }
    return S.en
        ? const {
            'down': 'crouch button',
            'up': 'climb button',
            'jump': 'jump button',
            'glide': 'hold jump',
            'sneak': 'tiptoe button',
            'firefly': 'firefly button',
            'shadow': 'shadow button',
            'move': '◀ ▶',
            'left': '◀',
            'right': '▶',
            'swim': '◀ ▶ and the climb and crouch buttons',
          }
        : const {
            'down': 'çömel düğmesi',
            'up': 'tırman düğmesi',
            'jump': 'zıpla düğmesi',
            'glide': 'zıplaya basılı tut',
            'sneak': 'parmak ucu düğmesi',
            'firefly': 'ateşböceği düğmesi',
            'shadow': 'gölge düğmesi',
            'move': '◀ ▶',
            'left': '◀',
            'right': '▶',
            'swim': '◀ ▶, tırman ve çömel düğmeleriyle',
          };
  }

  /// Hareketi anlatan tam cümleler: metinde `{Yukari}` gibi büyük harfli yer
  /// tutucular bu cihazın cümlesiyle dolar ("↑ tuşuna bas." / "Sol yarıda
  /// parmağını yukarı sürükle."). Cümle ortasında kullanılmaz.
  static Map<String, String> get _tarif => switch ((_touch, S.en)) {
    (false, false) => const {
      'Yukari': '↑ tuşuna bas.',
      'YukariTut': '↑ tuşunu basılı tut.',
      'AsagiTut': '↓ tuşunu basılı tut.',
      'SagTut': 'Sağ ok tuşunu basılı tut.',
      'Yuvarlan': 'Koşarken ↓ tuşuna bas.',
      'Yon': 'Sağ ve sol ok tuşlarını kullan.',
      'Zipla': 'Boşluk tuşuna bas.',
      'Suzul': 'Havadayken Boşluk tuşunu basılı tut.',
      'Usulca': 'Shift tuşunu basılı tut.',
      'UsulcaBirak': 'Shift tuşunu bırakabilirsin.',
      'Bocek': 'F tuşuna bas.',
      'Golge': 'G tuşuna bas.',
      'Ipucu': 'H tuşuna bas.',
      'Yuz': 'Ok tuşlarıyla yüz.',
    },
    (false, true) => const {
      'Yukari': 'Press ↑.',
      'YukariTut': 'Hold ↑.',
      'AsagiTut': 'Hold ↓.',
      'SagTut': 'Hold the right arrow key.',
      'Yuvarlan': 'While running, press ↓.',
      'Yon': 'Use the left and right arrow keys.',
      'Zipla': 'Press Space.',
      'Suzul': 'Hold Space while in the air.',
      'Usulca': 'Hold Shift.',
      'UsulcaBirak': 'You can let go of Shift.',
      'Bocek': 'Press F.',
      'Golge': 'Press G.',
      'Ipucu': 'Press H.',
      'Yuz': 'Swim with the arrow keys.',
    },
    _ when Settings.touchGestures => S.en ? _tarifHareketEn : _tarifHareketTr,
    _ => S.en ? _tarifDugmeEn : _tarifDugmeTr,
  };

  static const _tarifHareketTr = {
    'Yukari': 'Sol yarıda parmağını yukarı sürükle.',
    'YukariTut': 'Sol yarıda parmağını yukarı sürükle, çekme.',
    'AsagiTut': 'Sol yarıda parmağını aşağı sürükle, çekme.',
    'SagTut': 'Sol yarıda parmağını sağa sürükle, çekme.',
    'Yuvarlan': 'Koşarken parmağını kaldırmadan aşağı çek.',
    'Yon': 'Sol yarıda parmağını sağa ya da sola sürükle.',
    'Zipla': 'Ekranın sağ yarısına dokun.',
    'Suzul': 'Havadayken ekranın sağ yarısına basılı tut.',
    'Usulca': 'Ayak simgesine dokun.',
    'UsulcaBirak': 'Hızlı yürümek için ayak simgesine yeniden dokun.',
    'Bocek': 'Yıldız simgesine dokun.',
    'Golge': 'İnsan simgesine dokun.',
    'Ipucu': 'Ampule dokun.',
    'Yuz': 'Sol yarıda parmağını gideceğin yöne sürükle.',
  };

  static const _tarifHareketEn = {
    'Yukari': 'Drag up on the left half.',
    'YukariTut': 'Drag up on the left half and hold.',
    'AsagiTut': 'Drag down on the left half and hold.',
    'SagTut': 'Drag right on the left half and hold.',
    'Yuvarlan': 'While running, pull the same finger down.',
    'Yon': 'Drag left or right on the left half.',
    'Zipla': 'Tap the right half of the screen.',
    'Suzul': 'Hold the right half of the screen while in the air.',
    'Usulca': 'Tap the foot icon.',
    'UsulcaBirak': 'To walk fast, tap the foot icon again.',
    'Bocek': 'Tap the star icon.',
    'Golge': 'Tap the figure icon.',
    'Ipucu': 'Tap the bulb.',
    'Yuz': 'On the left half, drag where you want to go.',
  };

  static const _tarifDugmeTr = {
    'Yukari': 'Tırman düğmesine bas.',
    'YukariTut': 'Tırman düğmesini basılı tut.',
    'AsagiTut': 'Çömel düğmesini basılı tut.',
    'SagTut': 'Sağ ok düğmesini basılı tut.',
    'Yuvarlan': 'Koşarken çömel düğmesine bas.',
    'Yon': 'Sağ ve sol ok düğmelerini kullan.',
    'Zipla': 'Zıpla düğmesine bas.',
    'Suzul': 'Havadayken zıpla düğmesini basılı tut.',
    'Usulca': 'Parmak ucu düğmesine bas.',
    'UsulcaBirak': 'Hızlı yürümek için parmak ucu düğmesine yeniden bas.',
    'Bocek': 'Ateşböceği düğmesine bas.',
    'Golge': 'Gölge düğmesine bas.',
    'Ipucu': 'Ampule dokun.',
    'Yuz': 'Ok, tırman ve çömel düğmeleriyle yüz.',
  };

  static const _tarifDugmeEn = {
    'Yukari': 'Press the climb button.',
    'YukariTut': 'Hold the climb button.',
    'AsagiTut': 'Hold the crouch button.',
    'SagTut': 'Hold the right arrow button.',
    'Yuvarlan': 'While running, press the crouch button.',
    'Yon': 'Use the left and right arrow buttons.',
    'Zipla': 'Press the jump button.',
    'Suzul': 'Hold the jump button while in the air.',
    'Usulca': 'Press the tiptoe button.',
    'UsulcaBirak': 'To walk fast, press the tiptoe button again.',
    'Bocek': 'Press the firefly button.',
    'Golge': 'Press the shadow button.',
    'Ipucu': 'Tap the bulb.',
    'Yuz': 'Swim with the arrow, climb and crouch buttons.',
  };

  /// İpucunun seçili dilde, bu cihazın kontrolleriyle yazılmış metni.
  static String text(String key) =>
      fill((S.en ? _en : _tr)[key] ?? _tr[key] ?? key);

  /// Metindeki tuş yer tutucularını bu cihazın kontrolleriyle doldurur.
  static String fill(String s) {
    if (s.contains('{')) {
      for (final e in _tarif.entries) {
        s = s.replaceAll('{${e.key}}', e.value);
      }
    }
    for (final e in _controls.entries) {
      s = s.replaceAll('{${e.key}}', e.value);
    }
    return sides(s);
  }

  /// Sol elle oynamada dokunmatik metinlerdeki sağ ve sol yer değiştirir.
  static String sides(String s) {
    if (!Settings.leftHanded) return s;
    const pairs = [
      ('Sol yarı', 'Sağ yarı'),
      ('sol yarı', 'sağ yarı'),
      ('Left half', 'Right half'),
      ('left half', 'right half'),
      ('left side', 'right side'),
    ];
    for (final (a, b) in pairs) {
      s = s.replaceAll(a, '\u0000').replaceAll(b, a).replaceAll('\u0000', b);
    }
    return s;
  }

  static bool has(String key) => _tr.containsKey(key);

  /// Bütün ipuçlarının anahtarları (testler için).
  static Iterable<String> get keys => _tr.keys;

  static const _tr = {
    'starWheel': 'Yıldız, kazığının çevresinde döner. Üstüne zıpla, seni taşısın; istediğin yere gelince atla. {Zipla}',
    'karakci': 'Bunlar Yedi Karakçı, kara yıldızlarına değme. Dönüşlerini izle ve aralarından geç.',
    'yel': 'Yel Ana üfleyecek. Çizgiler sıklaşınca çömel, yoksa seni geri savurur. Rüzgâr arkandan esince süzül. {Suzul}',
    'lodos': 'Lodos hep arkandan eser. Atla ve süzül, rüzgâr seni karşıya taşır. {Suzul}',
    'yada': 'Bu yada taşı rüzgârı döndürür. Önünde dur. {Yukari} Yel Ana öbür yöne esmeye başlar.',
    'lightning': 'Kızaran yere yıldırım düşer, oradan çekil. Işığı bir an bulut basamaklarını gösterir; yerlerini aklında tut.',
    'glade': 'Yerdeki ışık lekelerinden ayrılma, gölgede Karabasan bekliyor. Işık yoksa bir ateşböceği sal. {Bocek}',
    'rootDrum': 'Davul her vurduğunda bir sıra kök yükselir, öbürü suya iner. Altındaki kök titreyince ötekine atla.',
    'deer': 'Ak Geyik ışığın peşinden gider ama karanlığa girmez. Yolu aydınlatmak için önüne ateşböceği sal. {Bocek}',
    'deerPlate': 'Bu kökü ancak Ak Geyik uyandırabilir, sen hafifsin. Geyiği köke kadar getir, kapı açılsın.',
    'karabasan': 'Karabasan arkanda, durma, koş! Ateşböceği salarsan bir an geri çekilir. {Bocek}',
    'fireflyPickup': 'Ateşböceklerinin üstünden yürü, kavanozuna girerler. Kandilcileri oyalamak için işine yararlar.',
    'hide': 'Kapalı göz işaretinin altında, sütunun, çalının ya da kovuğun önünde dur ve kıpırdama. Gölgede kaldığın sürece kimse seni göremez.',
    'guard': 'Kandilci\'nin fener ışığına girme. Saklan, önünden geçip uzaklaşınca yürü. Ya da bir ateşböceği sal: o ışığa bakarken yanından geç. {Bocek}',
    'kanmaz': 'Bu Kandilci artık ateşböceklerine kanmıyor. Saklan ve arkasını dönmesini bekle. Bir süre sonra yine kanar.',
    'isikNobeti': 'Bu Kandilci sırtında tutsak bir ışık taşıyor. Yavaş yürür, ayak sesini duymaz. Saklan, sırtını dönünce arkasından koşup ona yetiş. Işık kurtulunca herkesin gözü kamaşır: yanlarından geç, açılan kapıya koş.',
    'climb': 'Buraya tırmanabilirsin. Önünde dur. {YukariTut} Ayrılmak için bir yöne giderken zıpla.',
    'lightPlank': 'Bu tahtalar yalnız ışıkta görünür. Ayakta yürü; çömelirsen kavanozun örtülür, tahta kaybolur.',
    'shadePlank': 'Bu tahtalar ışıkta erir. Çömel, ışığını ört ve çömelmiş hâlde geç. {AsagiTut}',
    'crate': 'Sandığa doğru yürürsen onu itersin. Yetişemediğin yerin altına götür ve üstüne çık.',
    'lever': 'Bu kol bir kapıyı açar. Önünde dur. {Yukari}',
    'umay': 'Umay ağacına dokun. Düşersen ya da yakalanırsan buradan başlarsın. Ağacın dibindeyken Kandilciler seni göremez.',
    'treeTale':
        'Umay ağacının yanında biraz bekle, sana bu yerin rivayetini anlatır.',
    'drum': 'Davul her vurduğunda bulutların yarısı belirir, yarısı kaybolur. Vuruşu bekle, sonra beliren buluta atla.',
    'scorch': 'Güneşin ışığı burada yakar. Hüma\'nın gölgesinden çıkma, o uçtukça altında yürü.',
    'tulpar': 'Bu Tulpar, kanatlı at. Yanına git ve sırtına bin. Havadayken her zıplayışında kanat çırpar. {Zipla}',
    'forge': 'Ocak sönmüş. Yeniden yakmak için ona doğru bir ateşböceği sal. {Bocek}',
    'bellows': 'Körüklere üstlerindeki çentik sayısına göre sırayla bas. Sıradakinin üstünde ok var. {Yukari} Yanlış körük ateşi söndürür.',
    'bellowsBeat': 'Üstünde ok olan körüğün önünde bekle, çekiç örse inince bas. {Yukari} Her doğru vuruşta ok öbür körüğe geçer. Altı vuruş gerek.',
    'fuel': 'Ocakta kömür yok. Kömür sandıklarını ocağın önündeki çukura it. Birini basamak yapmak için sakla.',
    'goalFuel':
        'Kömür sandıklarını ocağın önündeki ışıklı çukura it ({n}/{need})',
    'goalLight': 'Ocağa doğru bir ateşböceği sal. {Bocek}',
    'goalBeat': 'Oklu körüğün halkası kapanınca bas. {Yukari} Vuruş {n}/{need}',
    'goalOrder': 'Oklu körüğe bas. {Yukari} Sıradaki: {next}',
    'goalForge': 'Ocak',
    'nevruz': 'Örsün önünde dur ve kızgın demire üç kez vur. {Yukari}',
    'molten':
        'Akan demir yakar, dokunma. Soğuyup kararınca üstünden geçebilirsin.',
    'kormos': 'Körmösler ışığını görünce sana gelir. Çömelip kavanozunu ört ya da onları uzağa çekmek için ateşböceği sal. {Bocek}',
    'kut': 'Kafesin önünde dur ve aç. {Yukari} İçindeki kut kavanozuna girer, bir kapı açılır. Işığın arttıkça Körmösler seni daha uzaktan görür.',
    'lightCage': 'Kafesin önünde dur ve aç. {Yukari} İçindeki ışık kavanozuna girer, bir kapı açılır.',
    'dawn': 'Güneşte dur. Kandilciler gölgeden çıkamaz, güneşin altındayken seni göremez. Güneş yükseldikçe gölgeler kısalır.',
    'mirrorLake': 'Yol havada görünmez ama suda yansıması var. Suya bakıp basamakların yerini bul. Rüzgâr esince dur, bekle.',
    'leak': 'Fışkıran su seni geri iter. Bir sandığın arkasında kal ve sandığı deliğe kadar it. {SagTut}',
    'barrel': 'Gemi sallandıkça fıçılar yuvarlanır. Yığının üstünde bekle, fıçı geçince koş ya da üstünden atla.',
    'starStream':
        'Işık ırmağının içine gir, seni taşır. Sonunda ileri fırlatır.',
    'swim': '{Yuz} Kulaç atmak için zıpla, basılı tutarsan hızlı yüzersin.',
    'dolphin': 'Yunusların yanında yüzersen hızlanırsın. Hızla yüzeye çıkarsan suyun dışına sıçrarsın.',
    'clam': 'Midye açıkken içindeki inciye dokun, nefesin dolar.',
    'chest': 'Batık geminin sandığından ateşböcekleri çıkıyor. Kabarcıkların arasından topla.',
    'shoal': 'Balıklar peşine takıldı. Durursan çevrende dönerler.',
    'breath': 'Nefesin azalıyor, çevrendeki halka onu gösterir. Yüzeye, hava cebine ya da kabarcıklara yetiş.',
    'airPocket': 'Burası hava cebi. Yüzeye çık, nefesin dolar. Kıyıya çıkmak için zıpla. {Zipla}',
    'kelpHide':
        'Öndeki yosunların arkasına gir. Fenerbalığı seni orada göremez.',
    'angler': 'Fenerbalığının ışığına girme. Yosunların arkasına saklan ya da onu uzağa çekmek için ateşböceği sal. {Bocek}',
    'jellyfish': 'Denizanaları sokar ve nefesini azaltır. İnip çıkışlarını izle, aralarından geç.',
    'octopus': 'Ahtapota dokun. Mürekkep bırakır, içinde kimse seni göremez.',
    'current': 'Akıntı seni taşıyor. Çıkmak için yana dön ve kulaç at. {Zipla}',
    'bubbles':
        'Kabarcıkların içinde nefes alabilirsin. Seni yukarı da taşırlar.',
    'turtle': 'Bu kaplumbağa sana yardım eder. Sırtına çık, seni akıntının sonuna götürsün.',
    'boat': 'Yukarıda bir Kandilci sandalı var, feneri suyun içini aydınlatıyor. Derinden geç, ışığına girme.',
    'kormosSea': 'Körmösler ışığını görünce sana gelir. Yosunların arkasına saklan ya da ateşböceği sal. {Bocek}',
    'kite': 'Uçurtmaların üstüne basabilirsin. Rüzgârda sallanırlar; sana yaklaşınca atla. Gerekirse süzül. {Suzul}',
    'ulker':
        'Ülker\'in yedi yıldızına da dokun. Hepsi yanınca bir köprü belirir.',
    'birdBridge': 'Kuşların sırtına basarak ilerle. Gözcü\'nün ışığı değerse kuşlar kaçar. Işığı başka yere çekmek için ateşböceği sal. {Bocek}',
    'finale': 'Aynaların önünde dur ve çevir. {Yukari} Ay ışığını Kandilci Başı\'nın üstüne düşür. Feneri sana dönünce bir sütunun gölgesinde bekle.',
    'horse': 'Bu Çalkuyruk. Yanına git ve sırtına bin. At üstünde çok daha yükseğe zıplarsın.',
    'gokboruTrail': 'Gökbörü\'nün izleri karanlıkta parlar. Görmek için çömelip kavanozunu ört. {AsagiTut}',
    'valve': 'Bu vana suyu boşaltır ya da doldurur. Önünde dur. {Yukari}',
    'scale': 'İki eşi terazinin iki kefesine koy, ağırlıkları eşit olsun. Yanlış koyduysan kolu çek, kefeler boşalır. {Yukari}',
    'cord': 'İpin önünde dur ve çek. {Yukari} Perdenin ardındaki kandil kayar, gölgenin yeri ve boyu değişir.',
    'golgehane': 'Raftaki tasvirlere dokun, perdede canlansınlar. {Yukari} Kandili itersen gölgen büyür ya da küçülür.',
    'shadowStone': 'Bu taş gölgeni senden ayırır. Önünde dur. {Yukari} Gölgeni Kandilci\'nin görebileceği bir yere götür ve bırak. O gölgeye bakarken sen geç.',
    'shadowSteer': 'Şimdi gölgeni yürütüyorsun, Sâye yerinde bekliyor. Kandilci\'ye değerse onun gölgesine girer. Gölgeyi olduğu yerde bırakmak için: {Yukari}',
    'shadowCharge': 'Bir gölge hakkı kazandın. Gölgeni artık taş olmadan da gönderebilirsin. {Golge}',
    'shadowCrack': 'Bu yarıktan yalnız gölgen sığar. Taşın önünde gölgeni gönder, yarıktan geçir ve kola değdir. {Yukari}',
    'shadowLever': 'Kapının kolu parmaklığın ardında. Taşın önünde dur ve gölgeni gönder. {Yukari} Sonra onu kola kadar yürüt.',
    'shadowPlate': 'Bu eşik yalnız gölgeyle açılır. Gölgeni gönder ve eşiğin üstünde bırak. Kapı kapanmadan koşup geç.',
    'shadowBridge': 'Gölgen boşlukta yürüyebilir, geçtiği yerde köprü kalır. Taşın önünde gölgeni gönder ve karşıya kadar yürüt. {Yukari}',
    'coldBridge': 'Bu yol yalnız Kandilcilerin feneriyle görünür. Bir ateşböceği sal; Kandilci ona bakarken fenerinin aydınlattığı yerden geç. {Bocek}',
    'eyeStone': 'Kapı iki göz birden yanınca açılır. Gölgenin başı perdedeki göze değmeli, sen de kavanozunla taştaki gözün yakınında durmalısın. Olmuyorsa ipi çekip kandilin yerini değiştir.',
    'lift': 'İki kefe birbirine bağlı, biri inince öbürü yükselir. Bir kefeye sandık koy, yükselen kefeyi basamak yap.',
    'rotten': 'Çürük tahta seni taşır ama Kandilci\'yi taşımaz. Onu ateşböceğiyle tahtanın üstüne çekebilirsin. {Bocek}',
    'bats': 'Tavanda yarasalar uyuyor. Koşarsan uyanırlar ve Kandilci duyar. Parmak ucunda yürü. {Usulca}',
    'crow': 'Karga seni duyarsa bağırır ve Kandilcileri çağırır. Parmak ucunda yürü. {Usulca}',
    'watcher': 'Gözcü\'nün ışığı sağa sola döner. Işık senden uzaklaşınca geç. Ateşböceği salarsan ışığını ona çevirir. {Bocek}',
    'mirror': 'Aynanın önünde dur ve çevir. {Yukari} Yansıyan ışığı kilidin üstüne düşür.',
    'medusa': 'Medusa\'nın gözleri kapalıyken yürü. Gözleri açılınca olduğun yerde dur; kıpırdarsan taşa dönersin.',
    'shield': 'Kalkanın arkasında kal ve onu Medusa\'ya doğru it. Kendini kalkanda görünce taşa döner.',
    'raft': 'Salın üstüne çık ve gideceğin yöne yürü, Sâye salı sırıkla iter. Karşı kıyıya yaklaşınca zıpla. {Zipla}',
    'vent': 'Bacadan alev fışkırıyor. Alev sönünce geç ya da ağzını bir sandıkla kapat.',
    'balloon':
        'Fener balonunun ışığına girme. Işığı başka yöne dönünce ilerle.',
    'wings': 'Artık kanatların var, havada süzülebilirsin. {Suzul}',
    'glide': 'Yavaş inmek ve uzağa gitmek için kanatlarını aç. {Suzul}',
    'wind': 'Burada rüzgâr yukarı esiyor. İçine gir ve kanatlarını aç, seni yükseltsin. {Suzul}',
    'feather': 'Bu Simurg\'un tüyü. Bütün tüyleri topla ve sunağa götür.',
    'crumble': 'Çatlak kayalar ağırlığını uzun süre taşımaz. Üstlerinde durma, hemen ilerle.',
    'rope': 'İpe doğru zıplarsan tutunursun. Sağa sola sallanıp hızlan, en uçta bırak. {Zipla}',
    'bell': 'Koşarsan çan çalar ve Kandilciler gelir. Sessizce geçmek için parmak ucunda yürü. {Usulca} Onları buraya çekmek istersen çanı kendin çal.',
    'icicle':
        'Tependeki buz çatırdarsa altına girme. Düşmesini bekle, sonra geç.',
    'animal': 'Heykeli it ve perdede bekleyen eşinin gölgesine kavuştur.',
    'bouncer':
        'Bunun üstüne zıpla, seni yükseğe fırlatır. Yukarıdaki ışıkları topla.',
    'star': 'Yıldız taşının önünde dur ve çevir. {Yukari} Taşları kabartmadaki aslanın yıldızlarıyla aynı sıraya getir.',
    'boulder': 'Tependeki kayalar gevşek. Altlarında durma, hızlı geç.',
    'giant': 'Dev taş atacağı yeri işaretler, oradan çekil. Taşı attıktan sonra ya da soluklanırken kulağı parlar; o an ateşböceği sal. {Bocek} Üç kez vurman gerek.',
    'wolf': 'Kurt kokunu alır, saklanmak işe yaramaz. Yüksek bir yere çık ya da onu ateşböceğiyle korkut. {Bocek}',
    'ice': 'Bu buz ince, üstünde durursan kırılır. Hiç durmadan geç.',
    'fenerIpi':
        'Önünde fenerli bir ip var. Çömel ve altından süzül. {AsagiTut}',
    'dagSolugu': 'Dağ sana doğru soluyor. Çömelirsen rüzgâr seni yavaşlatamaz. {AsagiTut}',
    'kervan': 'Kandilci kervanı karşı yamaçta. Çömelerek hızlan ve onlara yetiş. {AsagiTut}',
    'kervanGecti': 'Kervanı geçtin. Ustanın kandili bir an sana doğru parladı.',
    'atilanFener': 'Kandilciler önüne fener atıyor. Yerde parlayan noktanın üstünden atla. {Zipla}',
    'ski': 'Kayakla iniyorsun. Hızlanmak için: {SagTut} Yavaşlamak için ters yöne bas. Engellerin üstünden zıpla.',
    'ring': 'Peri halkasının üstüne bas, seni göğe fırlatır.',
    'millstone': 'Yuvarlak taşı it ve basamak olarak kullan.',
    'binisYakin': 'Üstüne çık, seni düz yolda hızla götürür.',
    'binis': 'Çukurların üstünden atla. {Zipla} Hızlanmak için sağa, yavaşlamak için sola git.',
    'atesNasil': 'İşaret ateşinin önünde dur ve yak. {YukariTut} Tipide tutuşmaz, dinmesini bekle.',
    'ates1': 'İlk ateş yandı, rüzgâr zayıfladı. İki ateş kaldı.',
    'ates2': 'İkinci ateş de yandı. Bir ateş kaldı.',
    'ates3': 'Üç ateş de yandı, Ağrı\'nın fırtınası dindi.',
    'deveNasil': 'Deve karın altında kalmış. Yanında dur ve üstündeki karı süpür. {YukariTut}',
    'deve1': 'Deve kalktı, artık seninle geliyor. Yanındayken rüzgâr seni daha az iter. Üç deve kaldı.',
    'deve2': 'İkinci deve de geldi. İki deve kaldı.',
    'deve3': 'Üç deve oldu. Biri hâlâ karın altında.',
    'deve4': 'Dört deveyi de buldun. Şimdi onları Ejder\'in eteğine götür.',
    'basNasil': 'Düşmüş başın yanında dur ve onu güneşin doğacağı yana çevir. {YukariTut}',
    'bas1': 'İlk baş doğuya döndü, gök ağarmaya başladı. İki baş kaldı.',
    'bas2': 'İkinci baş da doğuya döndü. Bir baş kaldı.',
    'bas3': 'Üç baş da doğuya bakıyor. Nemrut\'ta gün doğuyor.',
    'sazNasil': 'Sazın önünde dur ve onu çal. {YukariTut}',
    'saz1': 'İlk saz çalmaya başladı. İki saz kaldı.',
    'saz2': 'İkinci saz da katıldı. Bir saz kaldı.',
    'saz3': 'Üç saz birlikte çalıyor. Semâhanede yukarı esen bir rüzgâr çıktı, seni taşır.',
    'yelkovanNasil': 'Yelkovanın yanında dur ve onu lodosa çevir. {YukariTut}',
    'yelkovan1':
        'İlk yelkovan döndü, kulede rüzgâr kıpırdadı. İki yelkovan kaldı.',
    'yelkovan2': 'İkinci yelkovan da döndü. Bir yelkovan kaldı.',
    'yelkovan3':
        'Lodos uyandı. Tepedeki bacanın içine gir, rüzgâr seni yukarı taşısın.',
    'yelkovanEksik': 'Bacada henüz rüzgâr yok. Kulede çevirmediğin bir yelkovan kaldı, onu bul.',
    'balonNasil': 'Balonun ipinin yanında dur ve ipi çöz. {YukariTut}',
    'balon1': 'İlk ışık göğe döndü. İki balon kaldı.',
    'balon2': 'İkinci ışık da döndü. Bir balon kaldı.',
    'balon3': 'Üç ışık da göğe döndü. Güneş hâlâ kırık ama çatlağı artık altın gibi parlıyor.',
    'davulNasil': 'Kamın davulunun önünde dur ve onu çal. {YukariTut}',
    'davul1': 'Yıldız ırmağı akmaya başladı. İçine atla, seni taşısın. Üç davul kaldı.',
    'davul2': 'Bir ırmak daha akıyor. İki davul kaldı.',
    'davul3': 'Üçüncü ırmak da akıyor. Bir davul kaldı.',
    'davul4': 'Dört davul da çaldı. Son ırmak seni güneşin eşiğine götürecek.',
    'aynaNasil': 'Kam aynasının yanında dur ve onu güneşe çevir. {YukariTut}',
    'ayna1':
        'İlk ışık Altın Kapı\'ya ulaştı, şimşekler azaldı. İki ayna kaldı.',
    'ayna2': 'İkinci ayna da parladı. Bir ayna kaldı.',
    'ayna3': 'Altın Kapı aralandı. Ülgen seni bekliyor.',
    'koyCani': 'Çanın ipine doğru zıpla ve köyü uyandır. {Zipla}',
    'koyCani1': 'İlk köy uyandı. İki köy kaldı.',
    'koyCani2': 'İkinci köy de uyandı. Bir köy kaldı.',
    'koyCani3': 'Üç köy de uyandı, herkes sığınağa koşuyor.',
    'toprakNasil':
        'Bu, Kişi\'nin ağzından dökülen ilk toprak. Dokun ve yanına al.',
    'toprak1': 'İlk parçayı aldın, deniz biraz aydınlandı. İki parça kaldı.',
    'toprak2': 'İkinci parçayı da aldın. Sonuncusu en derinde.',
    'toprak3': 'Toprağın üç parçası da sende. Ak Ana\'ya götür.',
    'guvercinAmac': 'Kandilciler güvercinliklerin ağzını tahtayla kapatmış. Üçünü de açarsan kuşlar seni Uçhisar\'a taşır.',
    'guvercinKapak': 'Güvercinliğin önünde dur ve tahtaları sök. {YukariTut}',
    'guvercin1': 'İlk güvercinler uçtu. İki güvercinlik kaldı.',
    'guvercin2': 'İkinci sürü de uçtu. Bir güvercinlik kaldı.',
    'guvercin3':
        'Bütün kuşlar Uçhisar\'a uçtu. Kalenin dibinde seni bekliyorlar.',
    'nefesAmac': 'Kandilciler şehrin hava bacalarını kapatmış. Üç kapağı da aç, şehir nefes alsın.',
    'nefesKapak': 'Hava kapağının önünde dur ve taşı çevir. {YukariTut}',
    'nefes1': 'İlk kapak açıldı. İki kapak kaldı.',
    'nefes2':
        'İkinci kapak da açıldı, kuyudan serin hava geliyor. Bir kapak kaldı.',
    'nefes3': 'Şehir nefes aldı ama Karabasan da uyandı. Koş ve taş kapıyı arkandan kapat!',
    'rollingDoor': 'Yuvarlak taşın yanında dur ve onu yuvarla. {Yukari} Aynı şekilde geri kapatabilirsin. Kapalıyken Kandilciler geçemez.',
    'rollingDoorOutside': 'Bu yuvarlak taş yalnız içeriden açılır. İçeri girmek için başka bir yol ara.',
    'hairBridge': 'Kıl köprü koşarsan sallanır. Parmak ucunda yürü. {Usulca} Sallanmaya başlarsa dur ve durulmasını bekle.',
    'chimney': 'Bacadan çıkan sıcak duman seni yükseltir. İçine gir ve kanatlarını aç. {Suzul} Ayrılmak için fırtınanın dinmesini bekle.',
    'albasti': 'Albastı ışığa gelir ama demirden korkar. Demir nalın yanında dur ya da çömelip ışığını ört. {AsagiTut}',
    'frozenCat':
        'Evliya Çelebi doğru söylemiş: damdan dama atlayan kedi havada donmuş!',
    'semazen': 'Önden geçen semâzenin eteğinin arkasında yürü, seni saklar. Hızını ona uydur. {Usulca}',
    'chandelier':
        'Avizenin mum tablalarına zıpla. Avize dönerken seni karşıya taşır.',
    'lamp': 'Büyük fenerin ışığı damları tarıyor. Bir gölgede bekle, ışık geçince koş.',
    'flood': 'Tırman!',
    'storm': 'Fırtına arkandan geliyor. Durma, Tulpar\'la ileri uç.',
    'mist': 'Sis çukurları gizliyor. Çömelip kavanozunu örtersen Gökbörü\'nün izleri güvenli yolu gösterir. {AsagiTut}',
    'avalanche': 'Arkandan çığ geliyor, yavaşlama! {SagTut}',
    'magnet':
        'Burası Manyetik Tepe. Kar yokuş yukarı akar, bırak seni taşısın.',
    'flip': 'Havadayken zıplamayı basılı tutarsan takla atar, hızlanırsın. Geniş uçurumları ancak bu hızla aşabilirsin. {Suzul}',
  };

  static const _en = {
    'starWheel': 'The star circles its stake. Jump on and let it carry you, then leap off where you like. {Zipla}',
    'karakci': 'These are the Seven Thieves; do not touch their black stars. Watch them turn and pass between them.',
    'yel': 'The Wind Mother is about to blow. When the lines thicken, crouch or she will throw you back. When the wind is behind you, glide. {Suzul}',
    'lodos': 'The south wind always blows from behind you. Jump and glide; it will carry you across. {Suzul}',
    'yada': 'This yada stone turns the wind. Stand in front of it. {Yukari} The Wind Mother will blow the other way.',
    'lightning': 'Lightning strikes where the ground glows red, so step away. Its flash shows the cloud steps for a moment; remember where they are.',
    'glade': 'Stay in the patches of light; the Karabasan waits in the shadow. If there is no light, release a firefly. {Bocek}',
    'rootDrum': 'With each drumbeat one row of roots rises and the other sinks. When the root under you trembles, jump to the next.',
    'deer': 'The White Deer follows the light but will not enter the dark. Release a firefly ahead of it to light the way. {Bocek}',
    'deerPlate': 'Only the White Deer can wake this root; you are too light. Lead the deer to it and the gate will open.',
    'karabasan': 'The Karabasan is behind you. Do not stop, run! A firefly pushes it back for a moment. {Bocek}',
    'fireflyPickup': 'Walk over the fireflies and they fly into your jar. You can use them to distract the Lamplighters.',
    'hide': 'Stop under the closed eye, in front of the column, the bushes or the niche, and stay still. While you are in the shadow, no one can see you.',
    'guard': 'Keep out of the Lamplighter\'s lantern light. Hide, let him walk past you, then go. Or release a firefly and slip by while he stares at its light. {Bocek}',
    'kanmaz': 'This Lamplighter no longer falls for fireflies. Hide and wait for him to turn his back. After a while he will fall for them again.',
    'isikNobeti': 'This Lamplighter carries a captive light on his back. He is slow and cannot hear your steps. Hide, and when he turns away, run up behind him. Once the light is free, everyone is dazzled: run past them to the open gate.',
    'climb': 'You can climb here. Stand in front of it. {YukariTut} To let go, jump while moving to one side.',
    'lightPlank': 'These planks exist only in light. Walk upright; if you crouch, your jar is covered and the planks vanish.',
    'shadePlank': 'These planks melt in light. Crouch to cover your light and cross while crouching. {AsagiTut}',
    'crate': 'Walk into the crate to push it. Take it below a place you cannot reach and climb on top.',
    'lever': 'This lever opens a gate. Stand in front of it. {Yukari}',
    'umay': 'Touch the Umay tree. If you fall or get caught, you start again from here. Under it, the Lamplighters cannot see you.',
    'treeTale': 'Wait a while beside the Umay tree and it will tell you the legend of this place.',
    'drum': 'With each drumbeat half of the clouds appear and half vanish. Wait for the beat, then jump to a new cloud.',
    'scorch': 'The sunlight burns here. Stay in the Huma\'s shadow and walk beneath it as it flies.',
    'tulpar': 'This is Tulpar, the winged horse. Walk up and mount him. Each jump in the air is a beat of his wings. {Zipla}',
    'forge': 'The forge has gone out. Release a firefly toward it to light it again. {Bocek}',
    'bellows': 'Pump the bellows in the order of the notches on them. The next one has an arrow above it. {Yukari} The wrong one puts the fire out.',
    'bellowsBeat': 'Wait at the bellows with the arrow and pump as the hammer strikes. {Yukari} After each true beat the arrow moves to the other one. You need six beats.',
    'fuel': 'The forge has no coal. Push the coal crates into the pit in front of it. Keep one to use as a step.',
    'goalFuel': 'Push the coal crates into the glowing pit in front of the forge ({n}/{need})',
    'goalLight': 'Release a firefly toward the forge. {Bocek}',
    'goalBeat': 'Pump the bellows with the arrow when its ring closes. {Yukari} Beat {n}/{need}',
    'goalOrder': 'Pump the bellows with the arrow. {Yukari} Next: {next}',
    'goalForge': 'Forge',
    'nevruz':
        'Stand at the anvil and strike the hot iron three times. {Yukari}',
    'molten': 'Flowing iron burns, so do not touch it. You can cross once it cools and turns dark.',
    'kormos': 'The Körmös come when they see your light. Crouch to cover your jar, or release a firefly to draw them away. {Bocek}',
    'kut': 'Stand at the cage and open it. {Yukari} The kut enters your jar and a gate opens. The brighter you shine, the farther away the Körmös see you.',
    'lightCage': 'Stand at the cage and open it. {Yukari} The light enters your jar and a gate opens.',
    'dawn': 'Stay in the sun. The Lamplighters cannot leave the shadow and cannot see you in sunlight. The shadows shorten as the sun rises.',
    'mirrorLake': 'The path is invisible, but the water reflects it. Look at the water to find the steps. When the wind blows, stop and wait.',
    'leak': 'The spraying water pushes you back. Stay behind a crate and push it all the way to the hole. {SagTut}',
    'barrel': 'The barrels roll as the ark sways. Wait on top of a stack, then run once a barrel has passed, or jump over it.',
    'starStream': 'Step into the river of light and it will carry you. At the end it throws you forward.',
    'swim': '{Yuz} Jump to take a stroke; hold it to swim fast.',
    'dolphin': 'Swim beside the dolphins to go faster. Rush to the surface and you will leap out of the water.',
    'clam': 'Touch the pearl while the clam is open and your breath fills up.',
    'chest': 'Fireflies rise from the wreck\'s chest. Gather them among the bubbles.',
    'shoal': 'The fish are following you. If you stop, they circle around you.',
    'breath': 'Your breath is running out; the ring around you shows how much is left. Reach the surface, an air pocket or the bubbles.',
    'airPocket': 'This is an air pocket. Come to the surface and your breath fills up. Jump to climb out. {Zipla}',
    'kelpHide':
        'Swim behind the kelp in front. The anglerfish cannot see you there.',
    'angler': 'Keep out of the anglerfish\'s light. Hide behind the kelp, or release a firefly to draw it away. {Bocek}',
    'jellyfish': 'Jellyfish sting and take your breath. Watch them rise and sink, then pass between them.',
    'octopus':
        'Touch the octopus. It leaves a cloud of ink where no one can see you.',
    'current': 'The current is carrying you. To leave it, turn sideways and take a stroke. {Zipla}',
    'bubbles': 'You can breathe inside the bubbles. They also carry you up.',
    'turtle': 'This turtle will help you. Climb on its back and it will take you to the end of the current.',
    'boat': 'A Lamplighter\'s boat is above, and its lantern lights the water. Pass deep below, out of its light.',
    'kormosSea': 'The Körmös come when they see your light. Hide behind the kelp or release a firefly. {Bocek}',
    'kite': 'You can stand on the kites. They sway in the wind, so jump when one swings near. Glide if you need to. {Suzul}',
    'ulker': 'Touch all seven stars of Ülker. When they all shine, a bridge appears.',
    'birdBridge': 'Cross on the backs of the birds. If the Watcher\'s light touches them, they fly away. Release a firefly to draw the light elsewhere. {Bocek}',
    'finale': 'Stand at the mirrors and turn them. {Yukari} Bring the moonlight onto the Chief Lamplighter. When his lantern turns to you, wait in a column\'s shadow.',
    'horse': 'This is Çalkuyruk. Walk up and mount him. On horseback you jump much higher.',
    'gokboruTrail': 'Gökbörü\'s tracks glow in the dark. To see them, crouch and cover your jar. {AsagiTut}',
    'valve':
        'This valve drains or fills the water. Stand in front of it. {Yukari}',
    'scale': 'Put the two mates on the two pans so the weights match. If you get it wrong, pull the lever to empty the pans. {Yukari}',
    'cord': 'Stand at the cord and pull it. {Yukari} The lamp behind the screen slides, and your shadow changes place and size.',
    'golgehane': 'Touch the figures on the shelf and they come alive on the screen. {Yukari} Push the lamp to make your shadow grow or shrink.',
    'shadowStone': 'This stone parts you from your shadow. Stand in front of it. {Yukari} Walk your shadow to where the Lamplighter can see it and leave it there. Slip past while he stares.',
    'shadowSteer': 'Now you are moving your shadow while Saye waits. If it touches a Lamplighter, it enters his shadow. To leave the shadow where it is: {Yukari}',
    'shadowCharge': 'You have earned a shadow. You can now send your shadow without a stone. {Golge}',
    'shadowCrack': 'Only your shadow fits through this crack. Send it from the stone, walk it through and touch the lever. {Yukari}',
    'shadowLever': 'The lever is behind the bars. Stand at the stone and send your shadow. {Yukari} Then walk it to the lever.',
    'shadowPlate': 'This threshold opens only for a shadow. Send yours and leave it there. Run through before the gate closes.',
    'shadowBridge': 'Your shadow can walk on empty air and leaves a bridge behind. Send it from the stone and walk it all the way across. {Yukari}',
    'coldBridge': 'This path shows only in the Lamplighters\' lantern light. Release a firefly; while he stares at it, cross where his lantern shines. {Bocek}',
    'eyeStone': 'The gate opens when both eyes glow. Your shadow\'s head must touch the eye in the screen while you stand with your jar near the eye in the stone. If it will not work, pull the cord to move the lamp.',
    'lift': 'The two pans are linked: when one sinks, the other rises. Put a crate on one and use the raised pan as a step.',
    'rotten': 'Rotten planks hold you but not a Lamplighter. You can lure him onto them with a firefly. {Bocek}',
    'bats': 'Bats are sleeping on the ceiling. If you run they wake, and the Lamplighter hears. Walk on tiptoe. {Usulca}',
    'crow': 'If the crow hears you, it cries out and calls the Lamplighters. Walk on tiptoe. {Usulca}',
    'watcher': 'The Watcher\'s light swings from side to side. Pass when it moves away. If you release a firefly, it turns its light to it. {Bocek}',
    'mirror': 'Stand at the mirror and turn it. {Yukari} Bring the reflected light onto the lock.',
    'medusa': 'Walk while Medusa\'s eyes are closed. When they open, stop where you are; if you move, you turn to stone.',
    'shield': 'Stay behind the shield and push it toward Medusa. When she sees herself in it, she turns to stone.',
    'raft': 'Step onto the raft and walk the way you want to go; Saye poles it along. Near the far bank, jump off. {Zipla}',
    'vent': 'Flames burst from the vent. Pass when they die down, or block it with a crate.',
    'balloon': 'Keep out of the lantern balloon\'s light. Move on when the light turns away.',
    'wings': 'Now you have wings and can glide through the air. {Suzul}',
    'glide': 'Open your wings to fall slowly and travel far. {Suzul}',
    'wind': 'The wind blows upward here. Step in and open your wings; it will lift you. {Suzul}',
    'feather': 'This is the Simurgh\'s feather. Gather them all and take them to the altar.',
    'crumble': 'Cracked rocks cannot hold you for long. Do not stop on them; keep moving.',
    'rope': 'Jump toward the rope to grab it. Swing left and right to gain speed and let go at the far end. {Zipla}',
    'bell': 'If you run, the bell rings and the Lamplighters come. To pass quietly, walk on tiptoe. {Usulca} To draw them here, ring it yourself.',
    'icicle': 'If the ice above you creaks, do not walk under it. Wait for it to fall, then pass.',
    'animal': 'Push the statue until it meets the shadow of its mate waiting on the screen.',
    'bouncer': 'Jump on this and it throws you high. Gather the lights above.',
    'star': 'Stand at the star stone and turn it. {Yukari} Set the stones in the same order as the stars on the carved lion.',
    'boulder':
        'The rocks above you are loose. Do not stop under them; pass quickly.',
    'giant': 'The giant marks where its stone will fall, so step away. After the throw, or while it rests, its ear glows; release a firefly then. {Bocek} You must hit it three times.',
    'wolf': 'Wolves smell you, so hiding does not help. Climb somewhere high or scare them with a firefly. {Bocek}',
    'ice': 'This ice is thin and breaks if you stand on it. Cross without stopping.',
    'fenerIpi': 'There is a rope of lanterns ahead. Crouch and slide beneath it. {AsagiTut}',
    'dagSolugu': 'The mountain is breathing at you. Crouch and the wind cannot slow you down. {AsagiTut}',
    'kervan': 'The Lamplighters\' caravan is on the far slope. Crouch to speed up and catch them. {AsagiTut}',
    'kervanGecti': 'You passed the caravan. For a moment your master\'s lamp shone toward you.',
    'atilanFener': 'The Lamplighters are throwing lanterns in your path. Jump over the glowing spot on the ground. {Zipla}',
    'ski': 'You are skiing. To speed up: {SagTut} To slow down, press the other way. Jump over obstacles.',
    'ring': 'Step onto the fairy ring and it throws you into the sky.',
    'millstone': 'Push the round stone and use it as a step.',
    'binisYakin': 'Climb on and it will carry you quickly along the flat road.',
    'binis':
        'Jump over the pits. {Zipla} Go right to speed up, left to slow down.',
    'atesNasil': 'Stand at the signal fire and light it. {YukariTut} It will not catch in the blizzard, so wait for a lull.',
    'ates1': 'The first fire is lit and the wind is weaker. Two fires left.',
    'ates2': 'The second fire is lit. One fire left.',
    'ates3': 'All three fires are lit. Ararat\'s storm has passed.',
    'deveNasil': 'A camel is buried in the snow. Stand beside it and sweep the snow off. {YukariTut}',
    'deve1': 'The camel is up and comes with you. With it, the wind pushes you less. Three camels left.',
    'deve2': 'The second camel has joined you. Two camels left.',
    'deve3': 'You have three camels. One is still under the snow.',
    'deve4': 'You have found all four camels. Now lead them to the Foot of the Dragon.',
    'basNasil': 'Stand beside the fallen head and turn it to where the sun will rise. {YukariTut}',
    'bas1':
        'The first head faces east and the sky begins to pale. Two heads left.',
    'bas2': 'The second head faces east. One head left.',
    'bas3': 'All three heads face east. Day is breaking on Nemrut.',
    'sazNasil': 'Stand at the instrument and play it. {YukariTut}',
    'saz1': 'The first instrument is playing. Two left.',
    'saz2': 'The second instrument has joined in. One left.',
    'saz3': 'All three play together. A rising wind now blows in the sema hall and will carry you.',
    'yelkovanNasil': 'Stand beside the weathervane and turn it to the south wind. {YukariTut}',
    'yelkovan1':
        'The first vane has turned and the wind stirs in the tower. Two left.',
    'yelkovan2': 'The second vane has turned. One left.',
    'yelkovan3': 'The south wind is awake. Step into the shaft at the top and let it lift you.',
    'yelkovanEksik': 'There is no wind in the shaft yet. You missed a weathervane in the tower; go and find it.',
    'balonNasil': 'Stand beside the balloon\'s rope and untie it. {YukariTut}',
    'balon1': 'The first light has returned to the sky. Two balloons left.',
    'balon2': 'The second light has returned. One balloon left.',
    'balon3': 'All three lights are back. The sun is still broken, but its crack now shines like gold.',
    'davulNasil': 'Stand at the shaman\'s drum and beat it. {YukariTut}',
    'davul1': 'The river of stars is flowing. Jump in and let it carry you. Three drums left.',
    'davul2': 'Another river is flowing. Two drums left.',
    'davul3': 'The third river is flowing. One drum left.',
    'davul4': 'All four drums have sounded. The last river will take you to the threshold of the sun.',
    'aynaNasil':
        'Stand beside the shaman\'s mirror and turn it to the sun. {YukariTut}',
    'ayna1': 'The first light has reached the Golden Gate and the lightning has eased. Two mirrors left.',
    'ayna2': 'The second mirror shines. One mirror left.',
    'ayna3': 'The Golden Gate stands ajar. Ülgen is waiting for you.',
    'koyCani': 'Jump for the bell rope and wake the village. {Zipla}',
    'koyCani1': 'The first village is awake. Two left.',
    'koyCani2': 'The second village is awake. One left.',
    'koyCani3':
        'All three villages are awake and everyone is running for shelter.',
    'toprakNasil': 'This is the first earth, fallen from Kişi\'s mouth. Touch it to take it with you.',
    'toprak1':
        'You have the first piece and the sea is a little brighter. Two left.',
    'toprak2': 'You have the second piece. The last one lies deepest of all.',
    'toprak3': 'You have all three pieces of earth. Take them to Ak Ana.',
    'guvercinAmac': 'The Lamplighters have boarded up the dovecotes. Open all three and the birds will carry you up Uçhisar.',
    'guvercinKapak':
        'Stand at the dovecote and pull off the boards. {YukariTut}',
    'guvercin1': 'The first doves have flown. Two dovecotes left.',
    'guvercin2': 'The second flock has flown. One dovecote left.',
    'guvercin3': 'All the doves have flown to Uçhisar. They are waiting for you at its foot.',
    'nefesAmac': 'The Lamplighters have shut the city\'s air shafts. Open all three lids so it can breathe.',
    'nefesKapak': 'Stand at the air lid and turn the stone. {YukariTut}',
    'nefes1': 'The first lid is open. Two left.',
    'nefes2':
        'The second lid is open and cool air rises from the well. One left.',
    'nefes3': 'The city breathes again, but the Karabasan has woken too. Run, and shut the stone door behind you!',
    'rollingDoor': 'Stand beside the round stone and roll it. {Yukari} You can close it the same way. While it is shut, no Lamplighter can pass.',
    'rollingDoorOutside':
        'This round stone opens only from inside. Look for another way in.',
    'hairBridge': 'The hair bridge sways if you run. Walk on tiptoe. {Usulca} If it starts to sway, stop and let it settle.',
    'chimney': 'The warm smoke from the chimney lifts you. Step in and open your wings. {Suzul} Wait for the storm to drop before you leave.',
    'albasti': 'The Albastı comes to light but fears iron. Stand beside the iron horseshoe, or crouch to hide your light. {AsagiTut}',
    'frozenCat': 'Evliya Çelebi was right: the cat leaping from roof to roof froze in mid-air!',
    'semazen': 'Walk behind the skirt of the dervish passing in front and it will hide you. Match his pace. {Usulca}',
    'chandelier': 'Jump onto the chandelier\'s candle trays. As it turns, it carries you across.',
    'lamp': 'The great lantern\'s beam sweeps the roofs. Wait in a shadow and run when the beam has passed.',
    'flood': 'Climb!',
    'storm':
        'The storm is coming from behind. Do not stop; fly on with Tulpar.',
    'mist': 'The mist hides the pits. Crouch and cover your jar, and Gökbörü\'s tracks will show the safe path. {AsagiTut}',
    'avalanche': 'An avalanche is behind you, do not slow down! {SagTut}',
    'magnet': 'This is the Magnetic Hill. The snow flows uphill, so let it carry you.',
    'flip': 'Hold jump in the air to flip and gain speed. Only with that speed can you clear wide chasms. {Suzul}',
  };

  /// İkinci basamak: aynı düzenekte ikinci kez ölünce söylenen ilişki
  /// ("ne neye bağlı"). Üçüncü basamak: istenince açılan somut çözüm ("Az
  /// önce" panelinde katlı durur).
  static String relation(String key) =>
      (S.en ? _relationEn : _relationTr)[key] ?? '';
  static String solution(String key) =>
      (S.en ? _solutionEn : _solutionTr)[key] ?? '';

  static const _relationTr = {
    'starWheel': 'Yıldız çark gibi döner: altta alçalır, tepede yükselir; en yüksek yerde bırakan en yükseğe varır.',
    'karakci': 'Yedi Karakçı yavaş ama durmadan döner; geçtiği yer bir süre boş kalır.',
    'yel': 'Yel Ana önce çizgiyle uyarır, sonra eser; çömelen yerinden kımıldamaz, süzülen en çok sürüklenir.',
    'lightning': 'Yıldırım hep aynı yerlere düşer; her düşüşte göğü aydınlatıp gizli basamakları gösterir.',
    'glade': 'Karabasan ışığa giremez; huzme kayınca ya da sönünce gölge de yer değiştirir.',
    'rootDrum': 'Kökler davulun vuruşuna bağlı: biri kalkarken komşusu iner; inmeden önce titrer.',
    'deer': 'Ak Geyik en yakın ateşböceğine yürür ama karanlığa adım atmaz.',
    'karabasan':
        'Karabasan hızlanır ama ateşböceğinin ışığında bir an geri çekilir.',
    'guard':
        'Kandilci önce sese ve ışığa döner; arkasındaki boşluk o zaman açılır.',
    'watcher':
        'Gözcü\'nün ışığı gidip gelir; yakınını ve uzağını aynı anda görmez.',
    'bell': 'Çanın sesi yakındaki Kandilcileri oraya çeker; sesin geldiği yere bakarlar.',
    'medusa': 'Medusa\'nın bakışı yalnız kıpırdayanı taşa çevirir.',
    'giant':
        'Dev taşı kaldırınca kulağını örter; attıktan sonra bir an toparlanır.',
    'kormos': 'Körmös yalnız açık ışığı görür; ışığı kaybedince son gördüğü yere süzülür.',
    'wolf': 'Kurt atılmadan önce çömelip hazırlanır; atıldıktan sonra yön değiştiremez.',
    'lamp': 'Büyük fenerin huzmesi damları sırayla tarar; gölgede kalan yer güvenlidir.',
    'bellowsBeat': 'Körük ancak çekiç örse indiği anda ocağı ısıtır; altı denk vuruşta demir erir.',
  };

  static const _relationEn = {
    'starWheel': 'The star turns like a wheel: low at the bottom, high at the top; leap off at the top to reach the highest ledge.',
    'karakci': 'The Seven Thieves turn slowly but never stop; where they have passed stays empty for a while.',
    'yel': 'The Wind Mother warns with lines, then blows; whoever crouches stays put, whoever glides is carried furthest.',
    'lightning': 'Lightning always strikes the same places; each strike lights the sky and shows the hidden steps.',
    'glade': 'The Karabasan cannot enter the light; when a beam shifts or fades, the shadow moves with it.',
    'rootDrum': 'The roots follow the drum: as one rises its neighbour sinks; it trembles before it sinks.',
    'deer': 'The White Deer walks to the nearest firefly, but it will not step into darkness.',
    'karabasan': 'The Karabasan gathers speed, but a firefly\'s light drives it back for a moment.',
    'guard': 'A Lamplighter turns first toward sound and light; that is when the way behind him opens.',
    'watcher': 'The Watcher\'s light sweeps back and forth; it cannot see near and far at once.',
    'bell': 'The bell draws nearby Lamplighters; they look where the sound came from.',
    'medusa': 'Medusa\'s gaze turns to stone only what moves.',
    'giant': 'Lifting a stone, the giant covers its ear; after the throw it recovers for a moment.',
    'kormos': 'A Körmös sees only open light; when it loses the light it drifts to where it last saw it.',
    'wolf': 'A wolf crouches before it lunges; once it lunges, it cannot turn.',
    'lamp': 'The great lamp\'s beam sweeps the roofs in turn; whatever lies in shadow is safe.',
    'bellowsBeat': 'A bellows heats the forge only when pumped as the hammer strikes; six true beats melt the iron.',
  };

  static const _solutionTr = {
    'starWheel': 'Yıldız sana en yakın geçtiğinde üstüne zıpla. Tepeye çıkınca hedefe doğru bak ve atla; gerekirse süzül.',
    'karakci': 'Kara yıldızlar uzaklaşıp kepçe dönünce atlara geç; atın üstünde kazığın öbür yanına dön, Karakçılar yine uzaktayken atla.',
    'yel': 'Önden eserken çizgiler sıklaşır sıklaşmaz çömel, soluk dinince koş. Geniş boşlukta soluk arkadan eserken atla ve süzül.',
    'lightning': 'Kızaran yerden çekil, yıldırımı bekle. Çaktığı an basamakları gör, ışık sönmeden ilk iki basamağa geç; sonrakini bir sonraki yıldırımla gör.',
    'glade': 'Bir huzmenin içinde dur ve izle. Rüzgârlı yerde yapraklar hışırdayınca huzme kayar: onunla birlikte yürü. Sönen huzmeler sırayla söner; titreyeni bırak, yanan komşusuna geç. Gölgede kalırsan ateşböceği sal: ışığı seni korur.',
    'rootDrum': 'Davulu dinle. Ayağının altındaki kök titreyince bir sonrakine atla; kalkacak kökün uçlarını suyun yüzünde önceden görürsün.',
    'deer': 'Geyiği yukarıdan yönetiyorsan ateşböceğini kökün hizasına sal. Karanlık yolda ateşböceklerini sırayla sal: biri sönmeden öbürünü ileri at; geyik ışıktan ışığa yürür.',
    'karabasan': 'Duraksama. Kökün kalkmasını beklerken ateşböceği sal; Karabasan geri çekilir. İplerde en uçta bırak, ileri fırla.',
    'guard': 'Ateşböceğini Kandilci\'nin ardına sal ya da yakındaki çanı çal. Başını çevirince sütunun ardından geç. Görüldüysen aynı sütunda bekleme; bir sonrakine geç.',
    'watcher': 'Işığın uçtan uca gidişini bir kez izle. Işık senden uzağa döndüğü anda koş, sıradaki siperde dur. Ateşböceği salarsan Gözcü ışığını ona çevirir.',
    'bell': 'Çana ateşböceği sal ya da altından koşarak geç. Kandilci sese yürürken sütunun ardında çömel; o geçince öbür yana ilerle.',
    'medusa': 'Gözleri kapanınca bir sonraki sütuna yürü; aralanınca dur, kıpırdama. Kalkan varsa önüne it, ardında yürü.',
    'giant': 'Dev yürürken kulağını korur. İşaret belirince yerinden çekil; taş düşer düşmez, dev toparlanırken ya da yolun sonunda soluklanırken kulağı parlar: o an rafa çık, ateşböceği sal. Üç kez. Ateşböceğin bitince devden uzaklaş: yenileri başka yerde çıkar.',
    'kormos': 'Kavanozunu ört ve hemen yer değiştir: Körmös eski yerinde ararken karanlıktan geç. Ateşböceği salarsan onu uzağa çeker.',
    'wolf': 'Kurt çömelince yana ya da yukarı çekil. İnce buzun kenarında beklersen atılışı onu buza düşürür. Ateşböceği kurdu bir süre korkutur.',
    'lamp': 'Revakın ya da bacanın gölgesinde dur. Huzme üstünden geçip uzaklaşınca bir sonraki gölgeye koş; huzmede bir an bile kalma.',
    'bellowsBeat': 'Örsü dinle: üstünde ok olan körüğün halkası daralır, çekiç inince kapanıp parlar; o anda bas. Her denk vuruştan sonra ok öbür körüğe geçer; oraya koş, sıradaki vuruşu bekle. Altı vuruş yeter.',
  };

  static const _solutionEn = {
    'starWheel': 'Jump on when the star passes closest to you. At the top, face your goal and leap; glide if you must.',
    'karakci': 'When the black stars are far and the dipper has turned away, step onto a horse; ride to the far side of the stake and leap while the Thieves are still away.',
    'yel': 'Against the wind, crouch as soon as the lines thicken and run when the breath dies. Over a wide gap, jump and glide while it blows at your back.',
    'lightning': 'Step off the glowing spot and wait for the bolt. The moment it strikes, see the steps and cross the first two before the light fades; see the next with the next bolt.',
    'glade': 'Stand inside a beam and watch. Where the wind blows, the leaves rustle before the beam shifts: walk along with it. Fading beams go out in turn; leave the trembling one for its lit neighbour. Caught in shadow? Release a firefly: its light protects you.',
    'rootDrum': 'Listen to the drum. When the root beneath you trembles, jump to the next; you can see the tips of the rising roots on the water beforehand.',
    'deer': 'Guiding the deer from above? Release the firefly right over the root. On the dark path release fireflies one after another: throw the next before the last fades, and the deer walks from light to light.',
    'karabasan': 'Do not hesitate. While waiting for a root to rise, release a firefly; the Karabasan draws back. On the vines let go at the far end and fly forward.',
    'guard': 'Release a firefly behind the Lamplighter or ring a nearby bell. When he turns his head, slip past behind the column. If you were seen, do not wait at the same column; move to the next.',
    'watcher': 'Watch the light sweep end to end once. Run the moment it turns away from you and stop at the next cover. A firefly makes the Watcher turn its light to it.',
    'bell': 'Release a firefly at the bell or run beneath it. While the Lamplighter walks to the sound, crouch behind a column; once he has passed, go the other way.',
    'medusa': 'Walk to the next column when her eyes close; stop and stay still as they open. If there is a shield, push it ahead and walk behind it.',
    'giant': 'Walking, the giant guards its ear. Step away when the mark appears; as the stone lands, while it recovers or rests at the end of its path, its ear glows: climb to the shelf and release a firefly. Three times. Out of fireflies? Get away from the giant: new ones appear elsewhere.',
    'kormos': 'Cover your jar and move at once: while the Körmös searches the old spot, pass through the dark. A firefly draws it away.',
    'wolf': 'When the wolf crouches, step aside or climb. Wait at the edge of thin ice and its lunge will drop it in. A firefly scares the wolf for a while.',
    'lamp': 'Stand in the shadow of a porch or chimney. When the beam has passed over and away, run to the next shadow; never stay in the beam even for a moment.',
    'bellowsBeat': 'Listen to the anvil: the ring over the bellows with the arrow narrows and flashes as the hammer falls; pump then. After each true beat the arrow moves to another bellows; run there and wait for the next strike. Six beats are enough.',
  };

  /// Hikâyeye karışan şiirsel bilmeceler (alttaki fısıltıyla anlatılır).
  static String poem(String key) => (S.en ? _poemEn : _poemTr)[key] ?? '';

  static const _poemTr = {
    'giant':
        'Taş dev taşı kaldırınca kulağını örter.\n'
        'Taşın düşeceği yer önceden bellidir: orada durma.\n'
        'Atan kol ağırdır; toparlanırken kulak açıktır.',
    'umay':
        'Taşın çatlağında bir kayın.\n'
        'Umay her çocuğun yanındadır: düşersen buradan kalkarsın.',
    'medusa':
        'Taş yüzlü kadın uyur, sonra uyanır.\n'
        'Gözü kapalıyken yürü; gözü aralanınca dur.\n'
        'Bakışında kıpırdayan taşa döner,\n'
        'kıpırdamayanı görmez bile.',
    'shield':
        'Perseus ona hiç doğrudan bakmadı.\n'
        'Cilalı kalkanın ardında yürü: önündeki göz seni görmez.\n'
        'Kalkanı yüzüne tut, kendi bakışıyla taşa dönsün.\n'
        'Ama arkandaki göz açılınca sen de taş kesil: kıpırdama.',
  };

  static const _poemEn = {
    'giant':
        'Lifting a stone, the giant covers its ear.\n'
        'Where the stone will fall is known before: do not stand there.\n'
        'The throwing arm is heavy; recovering, the ear is open.',
    'umay':
        'A birch in the crack of the stone.\n'
        'Umay stands by every child: if you fall, you rise here.',
    'medusa':
        'The stone-faced woman sleeps, then wakes.\n'
        'Walk while her eyes are shut; stop as they open.\n'
        'Whatever moves in her gaze turns to stone;\n'
        'whatever is still, she does not even see.',
    'shield':
        'Perseus never looked at her directly.\n'
        'Walk behind the polished shield: the eye before you cannot see you.\n'
        'Hold the shield to her face and let her own gaze turn her to stone.\n'
        'But when the eye behind you opens, be stone yourself: stand still.',
  };
}
