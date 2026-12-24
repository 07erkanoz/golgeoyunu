# Devam notu (24 Aralık 2026)

Oyunun bugünkü durumu, yapılacaklar ve bir sonraki çalışmada bilinmesi
gerekenler. İş bittikçe buradan silinir ya da "yapıldı"ya taşınır.

## 1. Şu an nerede

Son büyük iş [#40](https://github.com/07erkanoz/golgeoyunu/pull/40) (yetenekler
ve gizlilik), ardından [#41](https://github.com/07erkanoz/golgeoyunu/pull/41)
(144 Hz'de ampulle ders kartının çakışması). Bu notu getiren PR,
Yerebatan haritasının uzunluk hatasını da düzeltir.

Çıkış noktası şu eleştiriydi: Kandilcilerden saklanacak yer yok, ateşböceği
atarak her yer geçiliyor, oyun yalnız atlayıp zıplamaktan ibaret. Oyun amaçlı,
denenerek geçilen ve keyifli olmalı; zorluğu oyuncuyu bıraktırmamalı.

### Yapıldı

| Konu | Nasıl çalışıyor | Kod |
|---|---|---|
| Yuvarlanma | Koşarken ↓ (dokunmatikte parmağı kaldırmadan aşağı). Alçak geçitten, inen kapının altından, Kandilci'nin yanından geçilir. Uçurum, tahta ve rüzgârda çömelir. | `player.dart` (`_yuvarlanmaBak`), `kukla.dart` (`_takla`) |
| Kandilci'nin gölgesine girme | Gönderilen gölge ona değince oyuncu onu en çok 9 sn yürütür. Ağır kolu yalnız o indirir. Bırakılınca 8 sn şaşkındır. | `player.dart` (`_golgesineGir`), `entities.dart` (`tut`, `oynat`, `birak`), `yetenekler.dart` |
| Yerebatan'da öğretme alanı | Alçak Geçitler ve Tasvir Odaları (sütun 398-505): tehlikesiz öğren, tek engelde dene, Kandilci'yle kullan, ikisini birleştir (inen kapı). | `lesson.dart`, `gizlilik_yerleri.dart` |
| Saklanma yerleri | 11 bölüme çalı ve kovuk. Kandilci yakınken üstlerinde kapalı göz; içindeyken yanar. | `gizlilik.dart`, `gizlilik_yerleri.dart` |
| Işık taşıyan Kandilci | 8 bölümde: ağır yürür, ayak sesi duymaz. Arkasından ışığı alınınca kapı açılır, odadaki Kandilciler 8 sn görmez. | `gizlilik.dart`, `entities.dart` |
| Kandilci'yi geçme | Ateşböceğine dalan Kandilci ayak sesi duymaz, değse de yakalamaz; ışık sönünce 2,5 sn daha ayılamaz. Kovalamıyorsa üstünden atlanır. | `entities.dart` (`ayilma`, `hear`), `test/kandilci_gecis_test.dart` |
| Hoşgörü | Aynı ağaçtan 3. ve 5. yakalanmadan sonra Kandilciler daha geç uyanır. | `golge_game.dart` (`fenerHosgorusu`) |
| Gölge hakkı | Hakkı biten çocuğa Umay ağacı bir tane verir (Kandilci olan bölümlerde). | `golge_game.dart` (`_reachCheckpoint`) |

"Gölge sırası" (perdedeki gölgeleri sırayla uyandırma) yapıldı ve
**kaldırıldı**: beceri istemiyor, boşuna uğraş sayıldı. Geri getirilmesin.

## 2. Yapılacaklar (öncelik sırasıyla)

### 2.1 Telefonda deneme (önce bu)

Hiçbiri telefonda denenmedi. Yerebatan Bölümler'den açılınca dersler baştan
başlar; yeni alan Gölge Kapısı'ndan sonradır. Bakılacaklar:

- [ ] Parmağı aşağı çekip yuvarlanmak rahat mı, yanlışlıkla oluyor mu?
- [ ] Koşarken çömelmek isteyen oyuncu istemeden yuvarlanıyor mu?
- [ ] Gölgeyi Kandilci'ye değdirmek ve onu yürütmek anlaşılıyor mu?
- [ ] Yürütülen Kandilci ve ağır kol ekranda rahat görünüyor mu?
- [ ] İnen kapıya yetişiliyor mu (2,6 sn açık kalır, sonra yavaş iner)?
- [ ] Ders kartları okunuyor mu, parmak gösterimi oyunun önünü kapatıyor mu?
- [ ] Kapalı göz işareti saklanma yerini belli ediyor mu?
- [ ] Yeni takla ve çömelme telefonda (Impeller) düzgün mü?

Süreler tek yerden değişir: `Player.yuvarSure`, `yuvarHiz`, `tasvirSure`;
`Guard.saskinlik`, `yukluHiz`, `tasvirHizi`, `kanmaSuresi`;
`AgirKapi.bekleme`, `inis`.

### 2.2 Yetenekleri öteki bölümlere yaymak (en büyük iş)

Yeteneklere özel yer yalnız Yerebatan'da var. Her bölümde yetenek o yerin
kendi havasıyla kullanılmalı; aynı oda kopyalanmamalı. Aşağıdakiler öneridir,
yapılmadan önce görüntüyle onaylanır:

| Bölüm | Bugün | Öneri |
|---|---|---|
| II Kule | Kandilci ve sık saklanma yeri var, yeni iş yok | Katlar arası alçak kirişlerden yuvarlanma; bekçiye çarkı çevirtme |
| III Gökyolu | Yeni iş yok | Kandilci'yi soğuk köprünün başına yürütüp fenerine yolu yaktırma |
| IV Kaf | Yalnız çalılar | Aynalı salonda alçak geçit; bekçinin feneriyle aynayı aydınlatma |
| V Ağrı | Yalnız çalılar | Buz sarkıtlarının altından yuvarlanma; bekçiyi ince buza yürütme |
| VI Gemi | Işık taşıyan Kandilci | Yuvarlanan fıçıların altından geçme; ağır ambar kolu |
| VII Nemrut, VIII Gün Doğumu | Işık taşıyan Kandilci | Devrilen taşın altından yuvarlanma; Kandilci'yi gün ışığından geçirme |
| IX Kar Yolu | Işık taşıyan Kandilci | Çürük köprüye Kandilci yürütme |
| X Palandöken, XI Çığ | Kayak; Kandilci yok | Bu yetenekler uymaz; kayağa özgü iş düşünülmeli |
| XII Peri, XIII Derinkuyu | Işık taşıyan Kandilci | Derinkuyu'nun alçak tünelleri yuvarlanma için çok uygun |
| XIV Ötüken, XVII Ergenekon, XVIII Gök, XIX Ülgen | Kandilci yok, yeni iş yok | Yuvarlanma (kök altı, körük arası, bulut aralığı) |
| XV Deniz | Yüzüş; yeni iş yok | Kendi hareketleri var, uygun değilse dokunulmaz |
| XVI Erlik | Körmös var, Kandilci yok | Gölgeyle Körmös'ü yönlendirme düşünülebilir |
| XX Şeb-i Arûs, XXI Yeşil Kubbe | Işık taşıyan Kandilci | Finalde iki yeteneği birlikte isteyen oda |

Sıra önerisi: önce Kule (Yerebatan'ın hemen ardından pekiştirsin), sonra
Derinkuyu ve Gemi, sonra ötekiler.

### 2.3 Taş atma ve ıslık

Onaylanan dört yetenekten ikisi yapılmadı:

- [ ] **Taş atma:** parmakla nişan. Fener söndürür, çan çalar, sarkıt düşürür.
- [ ] **Islık:** Kandilci'yi istenen yere çağırır, hayvanları peşe takar.
      `Guard.hear` ve `makeNoise` buna hazır.

İkisi de kendi öğretme alanıyla gelmeli. Dokunmatikte yeni düğme gerekebilir;
ekran kalabalıklaşmasın.

### 2.4 Perde sesleri

- [ ] Seslendirilen perdeler yeni görevlerden ve yeteneklerden söz etmiyor.
      Metin değişince ses dosyası eşleşmez (dosya adı cümlenin özeti), o cümle
      susar; yani metin ve ses birlikte yenilenmeli (`tools/seslendir.py`).
      Gemini anahtarı `~/.config/golge-oyunu/gemini.key` dosyasında durur;
      depoya ve sohbete yazılmaz.

### 2.5 Küçük işler

- [ ] Otomatik ders kartları yalnız Yerebatan'da; öteki bölümlerde ampul var.
- [ ] `tools/audit.py` haritayı `maps.dart`tan okur; `gizlilik_yerleri.dart`
      ile eklenen kapı, duvar ve geçitleri bilmez. Onları
      `test/gizlilik_test.dart` ve `test/yetenekler_test.dart` sınar.
- [ ] `python3 tools/audit.py` yerelde testlerle birlikte 25 dakikayı bulabiliyor.

## 3. Yeni bir yetenek odası nasıl eklenir

1. Harita `lib/game/maps.dart`, bütün satırlar eşit uzunlukta olmalı
   (`test/harita_boyu_test.dart`). Metinde `\$` iki yazılır, bir hücredir.
2. Odanın parçaları `lib/game/gizlilik_yerleri.dart`:
   - `kovuklar`, `calilar`: (sol sütun, zemin satırı)
   - `gecitler`: (sütun, genişlik, zemin satırı); üstü haritada kaya olmalı
   - `agirKollar`: (kol sütunu, zemin, kapı sütunu, üst, alt, süreli mi)
   - `nobetler`: (Kandilci sütunu, satırı, kapı sütunu, üst, alt)
3. Kandilci (`G`) haritada; gölge taşı `levels.dart` içinde `shadowStones`.
4. Işık taşıyan ya da ağır kolu indirecek Kandilci kalmazsa kapı kendiliğinden
   açılır; oyuncu kilitli kalmaz.
5. Odayı baştan sona geçen bir test ekle. **Kandilciler testte yerinde
   kalsın**; kaldırılırsa geçilemeyen oda geçilir görünür.

## 4. Göndermeden önce

Birleştirmeden önce CI'ın yaptığı her şey yerelde geçmeli:

```bash
flutter test
flutter test test/physics_test.dart test/hareket --dart-define=HZ=120
flutter test test/physics_test.dart test/hareket --dart-define=HZ=144
python3 tools/audit.py
```

- Fizik testindeki "avizeden avizeye" uzun sürer (yerelde bütün dosya 9 dk);
  donmuş sanılmasın.
- Görüntü testleri bilerek değiştiyse farklara bakıp
  `flutter test test/golden --update-goldens`.
- CI yalnız `main`e gönderilince çalışır; PR'da kontrol yoktur. APK, `tum` işi
  kalsa bile yayımlanır: sürümün çıkması testlerin geçtiği anlamına gelmez.

## 5. Tasarım kararları

- Görsel değişiklik önce numaralı ekran görüntüsüyle gösterilir (telefon
  ekranı neredeyse kare, 1802x2000); onaydan sonra `main`e gider.
- Bölümün kendi renkleri, loşluğu ve gizemi korunur. Dil gölge oyunu ve Türk
  mitolojisidir; Batılı kalıplardan kaçınılır. Gerçek yerler fotoğrafına benzer.
- Zorluk adil olmalı: Kandilci'nin yanından geçmenin her zaman açık bir yolu
  bulunur; hata oyuncuyu çok geriye atmaz.
- Beceri isteyen iş tercih edilir; ezber ve bekleme bulmacası istenmez.
- Kandilciler kesilerek değil kandırılarak ve oynatılarak aşılır.

## Linux: çökme ve yavaşlık (24 Aralık 2026)

- **Çökme:** Skia'da `toImageSync` resmi `ImageShader` ile ağa basılınca motor
  çöküyordu. `Su.yansima` orada resmi `toImage` ile hazırlar.
- **Yerebatan yavaşlığı:** Tuğlalı kemerler her karede (bir de suda) vektör
  olarak çiziliyordu. Göz bir kez resme alınır (`ResimDeposu`). Intel Iris Xe'de
  kare çizimi Skia'da 49 → 10 ms, Impeller'de 69 → 13 ms.
- **Ak Ana'nın Denizi yavaşlığı:** Arkadaki resifler de her karede vektördü;
  resme alındı (en ağır yerde 38 → 19 ms). Kalanın çoğu canlı salınan yosun
  ormanı (`_orman`, 7-8 ms). Önceki notta yanlışlıkla Yeşil Kubbe yazıyordu;
  orası 6-9 ms.
- Ölçüm: `--dart-define=DEV=true --dart-define=FPSLOG=true
  --dart-define=START_LEVEL=N`; ortalama ve en uzun süreleri yazar.

## Kandilci yanında yavaşlama, kesilen sesler (24 Aralık 2026)

- **Işık sisi** (`light_fog.dart`): her tül ayrı degradeydi, ışık çoğalınca
  (Kandilci yanı) kareyi uzatıyordu; tek dokudan tek çağrıyla basılır.
- **Sudaki Sâye:** aks için baştan çizilmez, `Player.kareResmi` basılır.
- **Ses kuralı** (`narration.dart`): konuşan söz hiç kesilmez. Tehlike uyarısı
  o sırada yazıyla görünür; alınan anı (`ani: true`) sırası gelene dek bekler.
- **Anıların yeri:** 22 anı ağaç, uyarı ve söz diplerinden taşındı.
  `test/ses_sirasi_test.dart` yeni eklenenleri de denetler.

## APK'dan önce açılış denemesi (25 Aralık 2026)

- **Olay:** 1.0.0 (180) açılışta çöküyordu. Yayın derleyicisi, su çizimindeki
  Sâye okumasını null denetiminin önüne almıştı; menüde Sâye yokken SIGSEGV.
  818 testin hepsi geçmişti: testler yayın derlemesi değildir.
- **Kural:** yayınlamadan önce `tools/acilis_dene.sh`. Yayın derlemesini iki
  çiziciyle açar, çökerse hata verir.
