# Gölge — Teknik Değerlendirme Raporu (20 Aralık 2026)

Kapsam: karakter iskeleti ve animasyonu, zemin teması, yüzme/tırmanma/yürüme geçişleri, hikâye perdeleri, atmosfer–ışık–sis–su, görsel regresyon testleri ve MengTo becerilerindeki Three.js/WebGL tekniklerinin Dart + Flame'e uyarlanması.

**Kaynak koda dokunulmadı.** Satır numaraları `main` @ `159d5d5` içindir. Bulguların bir kısmı elle yeniden doğrulandı (✔ işaretli olanlar).

---

## 0. Yönetici özeti

| Alan | Durum | En büyük sorun | Çaba |
|---|---|---|---|
| İskelet / rig | **İyi.** Deri giydirmeli poligon kukla, analitik 2 kemikli IK, Verlet saç/atkı | Açı lerp'i wrap etmiyor; canvas dönüşleri blend edilmiyor | Düşük |
| Ayak teması | **Sabit hızda doğru**, geçişlerde kırık | Ayak dünyaya çapalı değil → ivmede/frende/durmada kayma | Orta |
| Yüzme / tırmanma | Çalışıyor, ama sıçramalı | Kulaç fazı süreksiz ✔, `_swimPitch` sıfırlanmıyor ✔, tutunmada ışınlanma | Düşük–Orta |
| Hikâye perdeleri | Zengin çizim, zayıf zaman modeli | Seslendirme geç başlayınca animasyon **geri sarıyor** ✔; perde sesleri yok | Orta |
| Atmosfer / ışık | Akıllı önbellekleme var | Işık renksiz ve titremesiz; su kırılması/yansıması yok; her karede tahsis | Orta–Yüksek |
| Görsel test | **Altyapı %70 hazır** (129 PNG önizleme betiği) | Golden yok, 16 seed'siz `Random` ✔, yazı tipi sisteme bağlı | Orta |
| Shader | Hiç yok (`FragmentProgram` / `shaders:` yok) ✔ | — | Fırsat |

Önerilen sıra: **(1) belirlenimcilik + golden testler → (2) animasyon geçiş hataları → (3) perde zaman modeli + sesler → (4) ışık/su/sis için shader zinciri.** Önce test ağı kurulmazsa sonraki görsel değişiklikler ölçülemez. `aaa-realism-persistence` ve `pixel-game-shaders` becerilerinin ortak dersi de bu.

---

## 1. Beceri envanteri: ne uyar, ne uymaz

Becerilerin çoğu **3B Three.js/Blender** için yazılmış. Gölge ise **2B Canvas** kullanıyor. Kodu değil, **ilkeleri ve sayıları** taşımak gerekiyor.

| Beceri | Hedef | Gölge'ye taşınacak öz | Uymayan |
|---|---|---|---|
| `character-rig` | 3B GLB rig, ayak kilidi | **Tek poz hattı**, ayak kilidi (destek-yerel çapa, giriş/çıkış eşikleri), analitik 2 kemik IK (zaten var), `distanceMoved / distancePerCycle` faz ilerletme, 30/60/120 Hz + uzun kare testi, uzuv başına p95 kayma raporu | Skin weight transfer, Tripo3D, retarget |
| `animate-ashwyrm-moves` | Blender'da 25 hareketli kütüphane | Ortak saatte örnekleme, döngü dikişini koruma, kuaterniyon/açı süreklilik (antipod çevirme ≈ açı wrap), "örneklenen temas ≠ her kare kusursuz" uyarısı, kare başı adım bayrağı (`check_moves.py` mantığı) | Blender, GLB dışa aktarma |
| `animate-human-and-robot-hands` | Birinci şahıs el | **Her vuruşta her elin bir görevi var**; önce nesne, sonra temas noktası; ikinci teması bileği döndürerek düzelt (bütün eli kaydırma); sahiplik değişiminde dünya dönüşümünü koru | Parmak falanksları (kuklada parmak yok) |
| `aaa-realism-persistence` | Uzun cila döngüsü | **Önce kabul ölçütü, sonra değişiklik**; tek neden → tek değişiklik → çürütücü gözlem; kontrol çekimi; 0–10 not tablosu; p95 kare süresi; kontrol noktası kaydı | — (tamamen uyar) |
| `animated-pixel-backgrounds` | 2B canlı arka plan | **"Canlılık tablosu"** (her bölge neye bağlı, ne hareket eder), plaka koordinatında çapa, 3 derinlik, nefes alan kamera, maske ile arkadan çizim, üç derinlikli yağmur, kırık yansıma çubukları, sadece ışıkta görünen toz, sis tabakaları | Piksel ızgarası (Gölge piksel sanatı değil) |
| `pixel-game-shaders` | WebGL2 son işlem zinciri | **Işık haritası × sahne** (renkli ışık), olay → sönen sayı (`ab`, `flash`, `rings`), parlak geçiş + emisif katman bloom, ısı dalgası, ıslak zemin, ışıkla çarpılan sis, `__step(n)` + belirlenimci yakalama | WebGL2 → Flutter `FragmentProgram` ile yeniden yazılmalı |

Projeye ayrıca uyan diğer kurulu beceriler:
- `test-playable-web-games`: belirlenimci fikstür, gerçek giriş kanıtı.
- `iterate-until-verified` ve `workflow-score-to-target`: ölçülebilir hedefe kadar döngü.
- `beautiful-shadows`: yarı gölge ve temas gölgesi ilkeleri.
- `design-motion-for-shot-transitions`: perde geçişlerinde eşleşen kesme.
- `direct-procedural-short-films`: perdelerde niyet, motif ve sahne sırası.
- `author-game-foley` ve `build-game-audio-feedback`: perde olay sesleri, adım sesi.
- `simulate-character-cloth`: atkı ve etek.

---

## 2. Karakter iskeleti ve animasyon sistemi

### 2.1 Mimari (güçlü yanlar)
- **Rig:** `assets/kukla/saye_a1.json` poligon halkaları; köşe başına kemik ağırlığı; `Af` 2B afin kemikler (`kukla.dart:19-100`). Gövde → üst gövde/boyun/baş, etek (yaylı), iki kol (omuz `_sF`, dirsek `_eF`), iki bacak; uzak kol/bacak aynı geometrinin kaydırılmış kopyası (`kukla.dart:396-408, 1594-1692`).
- **İkincil hareket:** 5 kemik saç örgüsü + 3 kemik atkı Verlet zinciri (`kukla.dart:104-155`). Kavanoz, elin dünya ivmesine bağlı sarkaç (`kukla.dart:1699-1719`).
- **IK:** bacak analitik iki kemik, diz önde (`kukla.dart:1473-1492`); kol `_armTo` (`1011-1025`); kalça, basan ayağa yetişecek kadar alçalıyor (`795-805`). Bu, `character-rig`'deki "pelvis aralığını iki bacakla seç" ilkesinin karşılığı.
- **Pozlar prosedürel:** `_Pose` alanları + sinüs/smoothstep (`kukla.dart:334-372`).
- **Durum makineleri:**
  - Fizik tarafı: `PlayerState {normal, hang, climbUp, vine, swing, dead}` (`player.dart:28`).
  - Kukla tarafı: `KuklaMode {ground, air, hang, climbUp, vine, swim, swing, glide}` (`kukla.dart:332`).
  - Eşleme: `player.dart:2501-2511`.
- **Geçiş:** mod değişince `_shown` → hedef smoothstep, 0,05–0,25 sn (`kukla.dart:1518-1538`); mod içi `_approach` üstel filtreler (`694-701`).

### 2.2 Mimari zayıflıklar
1. **İki ayrı poz hattı.** Ana kukla bir yol, yedek `_renderJar` başka bir yol (`player.dart:3320-4095`). Yedeğin kendi `_gait` döngüsü ve blend'i var. `character-rig`'in "oyunda ve denetçide aynı hattı değerlendir" kuralına aykırı. Yedek yol testte de kullanılmıyorsa bakım yükü yaratıyor.
2. **Açı enterpolasyonu tutarsız.** `_Pose.lerp` düz lerp (`kukla.dart:357-369`), `_ledgeArms` ise `_angleMix` (`1030, 1046`). ±π sınırında kol ters taraftan dönebilir. Ashwyrm'deki "antipod kuaterniyonu çevir" kuralının 2B karşılığı: **her açı lerp'i en kısa yay üzerinden.**
3. **Canvas dönüşleri blend dışında.** Yüzme eğimi, takla, süzülme, ip açısı (`player.dart:2763-2781`) poz blend'ine girmiyor. Mod değişiminde tek karede sıçrıyor.
4. **Çift güncelleme.** Perde yolundaki `_climbUp`, `_ground`'u aynı karede iki kez çağırıyor (`kukla.dart:1189-1202`). Filtreler iki kez ilerliyor. Oyunda `ledgeContact=true` olduğu için şu an ölü yol; yine de tuzak.

---

## 3. Ayak kayması ve zemin teması

### 3.1 Bugünkü model
- Evre `_q += cad·dt`. `cad` ve `stance` hızdan türetiliyor (`kukla.dart:715-731` ✔). Bu sayede **sabit hızda** basan ayağın yerel hızı tam `v` ve kayma yok. `test/motion_test.dart:41-101` bunu doğruluyor.
- Topuk → parmak yuvarlanması sürekli (`kukla.dart:649-688`). İyi.
- Zemin tile tabanlı AABB (`player.dart:849-950`). Eğim, basamak çıkma ve terrain yükseklik sorgusu yok. Kuklanın ayakları yerelde hep y=0.

### 3.2 Hatalar (önem sırasıyla)

| # | Hata | Neden | Dosya:satır |
|---|---|---|---|
| F1 | **İvmelenme/frende basan ayak kayıyor** | Ayak konumu her karede `base + g/2 − g·u` ile yeniden hesaplanıyor; `g` hızla değişince ayak `(0,5−u)·dg/dt` kadar kayıyor. Dünya çapası yok | `kukla.dart:720, 663` |
| F2 | **Hız değişince yer/hava yeniden sınıflanıyor** | `stance` 0,62→0,30 arası değişince `u = ph/stance` sınıfı değişiyor; basan ayak bir karede "havada" sayılabiliyor | `kukla.dart:717-728, 661-671` |
| F3 | **Durunca iki ayak süzülerek birleşiyor** | `v≤1` → `cad=0`, `_q` donuyor; `g→0` ile ayaklar adım atmadan ortaya kayıyor. Kalkışta eski fazdan devam | `kukla.dart:694, 720, 725` |
| F4 | **Dönüşte tek kare ayna + geri yürüme** | `facing` anında çevriliyor; hız hâlâ eski yönde → `forward<0` → `_q` ~0,1 sn ters akıyor | `player.dart:434, 2736`; `kukla.dart:730` ✔ |
| F5 | **Adım sesi / kar izi ayak temasıyla senkron değil** | Player'ın kendi `_gait` sayacı (koşuda 42 px) ile kukla döngüsü (~51 px) farklı; iz `center.x + facing*3`'e bırakılıyor | `player.dart:439, 574-595` |
| F6 | **Kenarda ayak boşlukta** | 14 px kutunun 1 px'i yere değse yeterli; ayaklar merkezde çiziliyor; dengelenme pozu yok | `player.dart:888-889` |
| F7 | **Temas/kalkışta ~0,6 px düşey sıçrama** | `lift` u=0 ve u=1'de sıfır değil (`0,68·e` sabit terim) | `kukla.dart:676-679` ✔ |
| F8 | **Rüzgârda kayma** | Rüzgâr yer değiştirmeye ekleniyor ama kuklanın `forward` değerine eklenmiyor | `player.dart:525, 2512-2516` |
| F9 | **Havada faz donuyor** | İnişte bacaklar rastgele fazdan başlıyor; 0,07 sn blend | `kukla.dart:1530` |

### 3.3 Önerilen çözüm (`character-rig` / motion.md'den 2B'ye)
1. **Faz = katedilen yol.** `_q += gerçekYerDeğiştirme / adımUzunluğu`. Çarpışmadan sonraki gerçek `Δx` kullanılmalı; rüzgâr ve sürtünme kayması da buna dahil (F1, F8).
2. **Ayak kilidi (foot lock).** Duruş başlangıcında ayağın dünya x'i kaydedilir; duruş boyunca bu çapa kullanılır, kalça IK ile uzlaştırılır. Giriş/çıkış eşikleri ayrı tutulmalı (ölçek: 36 birim boyda ≈ 0,4 / 1,0 birim). Çapa yalnızca kalkış, destek kaybı ve ışınlanmada bırakılır, bırakma bir yay üzerinden sönümlenir. **"Çapayı her karede animasyona doğru kaydırma"** (F1, F2).
3. **Durma adımı.** `v→0` olunca arkada kalan ayak için tek bir toparlanma adımı tetiklenmeli, ardından nötr duruşa geçilmeli (F3).
4. **Dönüş pozu.** 0,12–0,18 sn'lik dönüş: önce gövde, sonra ayna, sonra adım (F4).
5. **Temas olayları kukladan.** `previous < marker ≤ now` (sarılmamış faz) ile ayak teması olayı yayınlanmalı. Ses, kar izi ve toz bu olaydan beslenmeli ve ayağın **gerçek** dünya noktasını kullanmalı (F5).
6. **Destek sorgusu.** Ayak başına zemin sorgusu (topuk ve parmak örneği). Kenarda boşta kalan ayak için "denge" pozu çizilmeli; kalça ayağın kenarı arasına kaydırılmalı (F6).
7. `lift` için `arc·(…)` çarpanı u=0 ve u=1'de sıfıra inmeli (F7).
8. Havada `_q`, iniş anındaki tahmini temas ayağına göre hizalanmalı (F9).

**Ölçüt:** 36 birim boyunda 2 cm/1,86 m oranı ≈ 0,4 birim; ekranda `_kuklaVisScale=0.88` ile 1280 px genişlikte yaklaşık 1 px. Bütçe **p95 < 0,5 px, maks < 1 px**, uzuv başına ayrı ayrı; yük, salınım, geçiş ve toparlanma için ayrı raporlanmalı.

---

## 4. Yüzme, tırmanma, yürüme geçişleri

| # | Geçiş | Sorun | Dosya:satır | Öneri |
|---|---|---|---|---|
| T1 | Kulaç | **Faz süreksiz**: `_stroke<1 ? _stroke : (_kick*0.18)%1`; kulaç bitince ve başlayınca kol/bacak pozu sıçrıyor | `player.dart:2534-2536` ✔ | Tek sürekli kulaç evresi; kulaç tetiklenince evre mevcut değerden ilerlesin |
| T2 | Suya giriş/çıkış | `_swimPitch` hiç sıfırlanmıyor ✔; çıkışta dönüş tek karede düşüyor (~0,8 rad) | `player.dart:175, 753, 2770` | Girişte giriş açısından başlat; dönüşü `_shown` blend'ine dahil et |
| T3 | Su durumu | İkili `inWater(center)`; `_updateSea` alt adımlardan sonra → 1 kare gecikme | `golge_game.dart:2196-2198, 2801, 2921` | Su testini alt adım içine al; vücut merkezine göre 0–1 "batma oranı" ile geçişi sürdür |
| T4 | Kenara tutunma | Konum `r*kTile+3`'e ışınlanıyor (−8…+16 px); poz blend'i yerel uzayda, dünya sıçramasını örtmüyor | `player.dart:1042-1047` | 0,06–0,1 sn'lik dünya konumu "mıknatıs" geçişi; el önce köşeye, gövde sonra |
| T5 | Takla | Yere/suya değince `_flip=0` | `player.dart:342-344` | Kalan açıyı en kısa yaydan 0,1 sn'de kapat |
| T6 | Sarmaşık | Girişte x ışınlanıyor; **tepeden çıkış yok** (`position.y = prevY`) | `player.dart:1128, 1150-1151` | Tepede `climbUp` benzeri çıkış |
| T7 | İp | Ip düz doğruya ışınlanıyor, ama açısal hız korunuyor (iyi). İp bezier'i tam elden geçmiyor | `player.dart:1553-1557`; `puzzles.dart:2007-2048` | Bezier'in kontrol noktası, ipin elden geçmesini garantileyecek şekilde |
| T8 | Duvardan zıplama | Hız ve yön anında | `player.dart:1069-1075` | 2–3 karelik itme pozu |

**Eller** (`animate-human-and-robot-hands`):
- Kenarda (`_ledgeArms`, grip her karede dünya köşesinden: `player.dart:2578-2584`) ve zincirde (`_climbed`, tutan el sabit, öteki uzanıyor: `kukla.dart:1278-1307, 1499-1506`) doğru tasarım.
- İtmede iki el de sandık yüzüne IK yapıyor. İyi.
- Eksikler:
  - Yüzmede el dünya temasının olmaması (kabul edilebilir).
  - İpte sabit `_ropeGrip`. "İkinci teması bileği döndürerek düzelt" ilkesine göre ikinci el ipe kendi noktasından tutturulmalı.
  - Tırmanmaya geçerken önce el temas etmeli, sonra gövde gelmeli (T4).

---

## 5. Hikâye perdelerinin sinematik kalitesi

### 5.1 Yapı
- Sahneler `PerdeScene` enum'u (`perde.dart:25-117`) ve büyük bir `switch` (`perde.dart:397-440`) ile seçiliyor. Her sahne elle yazılmış bir fonksiyon.
- Zaman ekseni: `progress = _lineIndex + _lineT/(_lineIn + _hold + _lineOut)` (`narration.dart:847` ✔).
- Açılış perdesi buna ek olarak mutlak saniye yaması kullanıyor: `_secs`/`_starts` (`perde_acilis.dart:41-66`).

### 5.2 Bulgular

| # | Tür | Bulgu | Dosya:satır |
|---|---|---|---|
| P1 | **Hata** | **Animasyon geri sarıyor.** Ses geç başlayınca `onStart` → `_lineVoice = _lineT + d` → `_hold` büyüyor → payda büyüyor → satır içi oran **düşüyor**, sahne geri gidiyor | `narration.dart:31-57, 847` ✔ |
| P2 | Mimari | Sihirli sayılar (`_span(u, 4.45, 4.6)`) satır süresiyle ölçekleniyor. Uzun seslendirmede giriş animasyonu da uzuyor, tempo öngörülemez | `perde_tasvir.dart:64-65` |
| P3 | Ses | Perdelerde **hiç efekt sesi yok**; yalnızca ney fonu ve anlatım (deprem, örs, zincir, kanat sessiz) | `audio.dart:278-282` |
| P4 | Kurgu | Satırlar arasında figür 0,82–1,0'da kayboluyor, sonraki 0,02–0,30'da geliyor; perde bir an boş. Çapraz geçiş ya da kandil kısılması yok | `perde_tasvir.dart:414` |
| P5 | Hareket | Tek easing eğrisi smoothstep; hazırlık, aşma ve yay yok | `perde.dart:622-632` |
| P6 | Kukla | `_puppet` salınımı sabit sinüs; hıza ve adıma bağlı değil, atalet yok; çubuk figürle dönmüyor | `perde.dart:641-667` |
| P7 | Işık | Kandil titremesi iki sinüs (periyodik, göz fark eder); kısılma yalnızca açılış ve sonda | `perde.dart:341-343, 481-485` |
| P8 | Fizik | Genel derinlik modeli yok. Göstermelikte uzaklık → ölçek + blur doğru (`perde.dart:201-221`); Kandilcilerde blur yok. **Yorum yanlış**: "kandile yaklaştıkça küçülür" (fizikte lambaya yaklaşan gölge **büyür**; görsel davranış *perdeye* yaklaşmayı gösteriyor) | `perde_acilis.dart:649` ✔ |
| P9 | Atlama | `skip()` animasyonu hızlandırmadan koparıyor | `narration.dart:175-194` |
| P10 | Performans | Göstermelik her karede yeni `TextPainter` (dispose yok) + satır başı `saveLayer`; bez dokusu her karede `h/3` `drawLine`; açılışta 10–18 sigma blur ekran ölçeğiyle büyüyor | `perde.dart:173-193, 292, 380-385`; `perde_acilis.dart:305, 388, 475` |

Güçlü yan: perdeden oyuna "dalış" geçişi (`narration.dart:728-780`) tek gerçek kamera hareketi ve iyi bir eşleşen kesme. `design-motion-for-shot-transitions` dilinde, bu motif bölüm geçişlerine de genellenebilir.

### 5.3 Öneriler
1. **Mutlak zaman ekseni.** Sahne animasyonu satır başlangıç saniyesine + satır içi saniyeye bağlanmalı (açılıştaki `_secs` genelleşir). `_hold` yalnızca **ileri** esnemeli; ses geç başlarsa bekleme sonuna eklenmeli, oran geri gitmemeli (P1, P2).
2. **İz (track) verisi.** Sahne başına `Track(başlangıç sn, süre, eğri, özellik)` listesi. Zaman kaydırıcılı bir önizleme ekranı kurulabilir; golden testler de bu saniyelerde kare alır.
3. **Perde efekt sesleri.** İz verisinde `cue` olayları; `previous < t ≤ now` kontrolüyle tetiklenir (P3). En ucuz, en yüksek etkili kazanım.
4. **Derinlik parametresi.** `_puppet(depth)`: ölçek `1 + d·k`, blur `σ ∝ d` (ekran ölçeğinden bağımsız, ekran pikseline göre), alfa `1 − d·c`, ılık kenar halesi (P8).
5. **Ataletli kukla.** Hıza bağlı sönümlü yay; adım vuruşunda yalpa; çubuk açısı figürle birlikte (P6).
6. **Kandil.** 1B değer gürültüsü; titremeye bağlı gölge mikro kayması; her sahnede dramatik kısılma eğrisi (P7).
7. **Geçiş dili.** Satır arasında kandil kısılması veya çapraz geçiş; bölüm sonlarında göstermelik ya da perde kapanma motifi (P4).

---

## 6. Atmosfer, ışık, gölge, sis ve su

### 6.1 Render hattı
Katman öncelikleri:

| Katman | Öncelik | Uzay |
|---|---|---|
| Backdrop | — | ekran |
| NearLayer | 34 | dünya |
| LightingLayer | 40 | dünya |
| RealismLayer | 42 | dünya |
| ScreenEffects | 10 | ekran |
| Narration | 20 | ekran |

Her şey Canvas + `ui.Gradient` + `MaskFilter.blur` + `BlendMode` ile yapılıyor; `FragmentProgram` yok ✔.

**İyi örnekler:**
- NearLayer şekilleri bir kez blurlu resme pişiriliyor (`realism.dart:339-443`).
- Dağlar için 40 resimlik LRU (`backdrops_east.dart:2680-2708`).
- Zemin `Picture` önbelleği (`terrain.dart:160`).
- Kostik bir kez üretiliyor (`deniz.dart:275-318`).
- Kar rüzgâr kayması biriktiriliyor (`atmosphere.dart:926-995`).

### 6.2 Değerlendirme

| Alan | Bugün | Eksik / risk |
|---|---|---|
| **Işık** | Karanlık örtüden `dstOut` radyal silme (`lighting.dart:72-100, 182-382`); kayada kesilen görünürlük çokgeni, yumuşak kenar için 7 tarama (`106-160`); renk yalnızca RealismLayer'da 3 karakter için (`realism.dart:107-291`) | Işıklar **renk katmıyor**, oyun içinde **titreme yok**; ışık başına 7 yol çizimi |
| **Gölge** | Gölge oyunu doğası gereği siluet; temas gölgesi ve yarı gölge sistemi yok | Karakter–zemin temas gölgesi (`beautiful-shadows`) siluetin "basmasını" güçlendirir |
| **Sis** | 5 yassı `glowDot` (`atmosphere.dart:1306-1343`) | Yükseklik/derinlik sisi yok; ışıkla etkileşmiyor |
| **Parallax** | 0,15–0,55 + yakın ×1,45 (`atmosphere.dart:109-194`, `realism.dart:345`) | İyi. Kamera "nefes" sürüklenmesi yok (`animated-pixel-backgrounds`) |
| **Parçacık** | Durumsuz formüller; 3 derinlikli kar, tipi | Toz/motlar ışıkta görünmüyor; yağmur sadece `RainZone` |
| **Su** | Derinlik gradyanı, 2 sinüs yüzey, Voronoi kostik, `SeaShafts` (`deniz.dart`) | **Kırılma yok, gerçek yansıma yok**; aynalı gölde Sâye yansımıyor (`kaf_vadi.dart:79-128`); kostik yalnızca kayıyor |
| **Gün/gece** | Yok; tan sahneye özel (`dawn.dart`) | — |

### 6.3 Performans riskleri
1. **Her karede tam ekran doluluk.** Vinyet, film titremesi, solma, gerilim, tipi ve korku katmanları 3–8 tam ekran karışım ediyor (`atmosphere.dart:1092-1478`). Üstüne Lighting'in tam alan `saveLayer`'ı biniyor (`lighting.dart:191`).
2. **Her karede tahsis.**
   - `glowDot` her çağrıda yeni `Paint` ve `Gradient` (`palette.dart:78-96`).
   - `_light` ışık başına shader (`lighting.dart:82`).
   - `edge()` ışık başına 4 `Paint` (`realism.dart:221-247`).
   - Kostik bant başına `Float64List` ve `ImageShader` (`deniz.dart:355-389`).
3. **Her karede tam liste taraması.** `world.children` hem Lighting hem Realism'de taranıyor; `whereType<…>` (`narration.dart:1103`, `kaf_vadi.dart:111`).

Bu kalemler shader'dan bağımsız, düşük riskli ve hemen ölçülebilir. `tools/bench/kare_suresi_test.dart` ile önce/sonra p50, p95 ve maks alınmalı.

---

## 7. Otomatik görsel regresyon testleri

### 7.1 Mevcut zemin
- 79 test dosyası, yaklaşık 400 test. Döngü elle sürülüyor: `place/run/keys` (`test/physics_test.dart:27-48`), HZ=60/120/144 matrisi CI'da koşuyor.
- **`tools/preview/` altında 129 betik** `PictureRecorder → toImage(1280,720) → PNG` ile görüntü alıyor. Şablon: `tools/preview/bolum_goruntu_test.dart:24-65`.
- Golden yok; önizlemeler CI'da koşmuyor.
- Kancalar hazır: `debugLoadLevel`, `startChapter`, `debugSnapCamera`, `cinematic`, `Cartoon.on`, `Realism.on`, `Settings.lowGraphics`.

### 7.2 Engeller

| Engel | Yer | Çözüm |
|---|---|---|
| 16 seed'siz `Random()` ✔ (en kritiği sarsıntı) | `golge_game.dart:235`, `erlik.dart:42,184`, `entities.dart:917,1154,1216`, `atmosphere.dart:52,920`, `creatures.dart:27,202`, `joy.dart:779`… | Tek enjekte edilebilir `GameRng` (testte sabit seed). Faz ofsetleri bileşen kimliğinden türetilmeli: `hash(id) → [0,1)` |
| Asenkron varlıklar | `golge_game.dart:365-370` (`NemrutImages`, `GiantPuppet`, `ShadowArt`…) | Test için `await game.assetsReady()` |
| Yazı tipi `/usr/share/fonts/noto` | `tools/preview/yazi_tipi.dart:7-16` | Noto'yu `test/fonts/` altına al, `FontLoader` ile yükle |
| Ses saati | `audio.dart:434` `_voiceClock` | Testte sabit süreli sahte ses |
| saveLayer / blur Skia–Impeller farkı | 42 yer | Golden'ı tek platformda üret (Linux CI); toleranslı karşılaştırıcı |

### 7.3 Tasarım
**Katman 1: golden kareler (`test/golden/`).**
- `goldenFileComparator`'a toleranslı bir alt sınıf: piksel başına ΔE eşiği + değişen piksel oranı (ör. %0,3).
- Diff PNG'si `build/golden_fail/` altına yazılsın.
- Kare listesi veri olarak tanımlanmalı:
  - Her bölüm (21): başlangıç, her `placeCells` hücresi, son checkpoint, çıkış. `debugSnapCamera()` + 1,5 sn sabit adım.
  - Her perde: iz verisindeki anahtar saniyeler (P1 çözüldükten sonra mutlak zaman).
  - Gece, karikatür, gerçekçi ve düşük grafik modlarının her biri için 3'er kontrol karesi.
- Çözünürlük 1280×720. Sonuç yaklaşık 150–200 golden; `flutter test --update-goldens` ile güncellenir.

**Katman 2: hareket metrikleri (sayısal, görüntüsüz).** `character-rig`'deki tablo baz alınır:
- Ayak kayması p95 ve maks; uzuv başına; yük, salınım, geçiş ve toparlanma ayrı.
- Senaryolar: kalkış, ani durma, dönüş, rüzgâr, kenar, iniş, suya giriş/çıkış, kulaç, tutunma, tırmanma, ip.
- Her senaryo HZ=30/60/120/144 + bir uzun kare (dt=0,1) ile koşar.
- Poz sürekliliği: kare başı açı adımı > eşik (ör. 0,35 rad/kare @60 Hz) bayrak (`check_moves.py`'deki "çok büyük dönme adımı" mantığı).
- Konum sürekliliği: kuklanın dünya kemik noktası kare başı > 6 px sıçrarsa bayrak (T4, T6 ışınlanmalarını yakalar).
- Perde zaman monotonluğu: `progress(t)` hiçbir karede azalmamalı (P1).

**Katman 3: kayan şerit (filmstrip) incelemesi.**
- Kritik geçişlerin 12 karelik PNG şeritleri.
- `tools/preview/perde_denetim_sayfa.py` deseniyle tek HTML inceleme sayfası; CI artefaktı olarak yüklenir.
- Hareketi, durağan karelerin göstermediği yerde göstermek için (`aaa-realism-persistence` → "in motion").

**Katman 4: performans duman testi.** `tools/bench/kare_suresi_test.dart` ile rota başına p50, p95, maks ve bütçe aşan kare oranı. Eşik aşılırsa uyarı.

**CI:** `build.yml`'e `golden` işi eklenir: Linux, Flutter 3.47.7, yazı tipleri depodan. Başarısızlıkta diff ve şeritler artefakt olarak yüklenir. Mevcut "testler kırılsa da sürüm yayımlanır" politikası korunur, ama PR'larda zorunlu kontrol önerilir.

---

## 8. Three.js / WebGL tekniklerini Dart + Flame'e uyarlama planı

### 8.1 Teknoloji eşlemesi

| Web (beceriler) | Flutter / Flame karşılığı |
|---|---|
| WebGL2 fragment shader | `pubspec.yaml` → `flutter: shaders: [shaders/*.frag]`; `FragmentProgram.fromAsset`, `FragmentShader.setFloat/setImageSampler` |
| Çok katmanlı canvas | Ayrı `PictureRecorder` katmanları → `toImageSync` (düşük çözünürlüklü ışık/glow için W/4) |
| `'lighter'` / `'multiply'` | `BlendMode.plus` / `BlendMode.multiply` (zaten kullanılıyor) |
| `__step(n)` + seeded RNG | `game.update(1/60)` döngüsü + `GameRng` (§7.2) |
| Playwright yakalama | `flutter test` + `PictureRecorder` (mevcut `tools/preview` deseni) |
| Kuaterniyon süreklilik | Açı wrap: `a + ((b - a + π) % 2π - π)·t` |
| İki kemik IK | Zaten var (`kukla.dart:1473`) |

**Kısıt:** Flutter'da örnekleyici sayısı sınırlı. Aşamalı yol: önce ekran görüntüsü + ışık haritası (2 örnekleyici), sonra glow. Yalnızca `#include <flutter/runtime_effect.glsl>` ve `FlutterFragCoord()` kullanılmalı. Impeller ve Skia'da her ikisinde de test edilmeli. Masaüstü Linux'ta Impeller durumu kontrol edilmeli; shader yolu bayrakla kapatılabilir olmalı (`LOWGFX` gibi) ve **mevcut Canvas yolu yedek olarak kalmalı.**

### 8.2 Aşamalar

**Aşama A: shadersız, düşük riskli kazanımlar (1–2 hafta)**
- §6.3 tahsis ve tarama temizliği; ışık kayıt listesi.
- Kandil ve oyun ışığına 1B gürültü titremesi; ışığa renk katmanı (`plus` ile ılık hale).
- Kamera "nefesi" (`sin(t·0,045)·k`), lit-only toz motları, aynalı gölde Sâye yansıması (`scale(1,-1)` + dikey şerit bozulma).
- Hepsi mevcut Canvas yolunda yapılır; golden ile korunur.

**Aşama B: son işlem zinciri (`pixel-game-shaders` uyarlaması)**
Tek bir `PostPass` bileşeni dünya katmanlarını bir `Image`'a toplar, tek shader ile ekrana basar. HUD ve Narration post dışında kalır.
1. **Işık haritası × sahne.** `LightingLayer`'ın `dstOut` örtüsü yerine W/4 renkli ışık haritası. 128 gri = boyandığı gibi; ortam rengi temaya göre (Erlik soğuk mor, Konya ılık). Bu hem renkli ışığı hem titremeyi bedavaya getirir ve 7'li yol taramasının yerini alabilir.
2. **Bloom.** Parlak geçiş (eşik 0,9) + kasıtlı emisif katman (kut ışıkları, kavanoz, ateşböcekleri). W/4 ve W/8 iki yarıçap.
3. **Isı dalgası.** Ocak ve demirci (Ergenekon) için turuncu glow'dan anahtarlanır, ~2 px.
4. **Islak zemin / su kırılması.** `floorY` altında x kayması; denizde yüzey çizgisi altında UV bükme + kostik animasyonu.
5. **Işıkla çarpılan sis.** İki fbm tabakası, `light²·0,3 + bloom·0,9` ile; sis yalnız ışıkta görünür ve huzmeler hacimli olur.
6. **Olay sürücüleri.** `shake`, `flash`, `ab` (kromatik), `rings` (şok dalgası: dev adımı, deprem, Tulpar inişi); sabit adımda `exp(-k·dt)` ile söner. Mevcut `_shake` ve `ScreenEffects.fade` bu sisteme taşınır.
7. Oyuncu ayarlarına bloom, kromatik ve film greni ile flaş sürgüleri; ışığa duyarlı oyuncular için.

**Aşama C: perde shader'ı**
Tek geçişte bez dokusu + kandil ışık düşüşü + **derinliğe bağlı yarı gölge blur'u** (figür başına `depth` uniform'u ya da derinlik maskesi). Göstermelikteki blurlu `saveLayer` zincirinin yerini alır.

**Aşama D: animasyon çekirdeği (§3.3, §4)**
Shader'dan bağımsız; Aşama A ile paralel yürüyebilir. Hareket metrikleri testi (§7.3 Katman 2) önce yazılır, sonra düzeltme yapılır.

### 8.3 Kabul ölçütleri (`aaa-realism-persistence` biçiminde)

| Ölçüt | Hedef | Ölçüm |
|---|---|---|
| Ayak kayması | p95 < 0,5 px, maks < 1 px (tüm senaryolar, 30–144 Hz) | Katman 2 |
| Poz sürekliliği | Kare başı açı adımı < 0,35 rad (bilinçli kesmeler hariç) | Katman 2 |
| Perde zamanı | `progress` monoton | Katman 2 |
| Görsel regresyon | Golden fark < %0,3 piksel (bilinçli değişiklik dışında) | Katman 1 |
| Performans | Orta Android'de p95 ≤ 16,7 ms; post zinciri ≤ +1,5 ms | Katman 4 |
| Mekanik koruma | Mevcut ~400 test + `audit.py` yeşil | CI |

---

## 9. Önceliklendirilmiş yol haritası

| Sıra | İş | Risk | Etki |
|---|---|---|---|
| 1 | `GameRng`, asset await, yazı tipi depoda → golden işi (Katman 1) | Düşük | Sonraki her işi ölçülebilir kılar |
| 2 | Hareket metrikleri testi (Katman 2), önce **kırmızı** | Düşük | Hataları sayıyla kanıtlar |
| 3 | T1 kulaç, T2 swimPitch, T5 takla, açı wrap, canvas dönüşlerini blend'e alma | Düşük | Hemen görünen sıçramalar biter |
| 4 | P1 perde geri sarma + mutlak zaman | Orta | Hata düzeltmesi |
| 5 | Ayak kilidi + faz = katedilen yol + durma/dönüş adımı + temas olayları (F1–F5) | Orta | "Ağırlık" hissi |
| 6 | Perde efekt sesleri + kandil gürültüsü + derinlik parametresi | Düşük | Sinematik kazanç |
| 7 | §6.3 performans temizliği | Düşük | Shader için bütçe açar |
| 8 | Aşama B post zinciri (ışık haritası → bloom → sis → su) | Yüksek | En büyük görsel sıçrama |
| 9 | Aşama C perde shader'ı | Orta | Perde kalitesi |

Her adım `aaa-realism-persistence` döngüsüyle yürütülür: hipotez → tek değişiklik → aynı karede önce/sonra + kontrol çekimi → tut veya geri al. Her kabul edilen değişiklikte bir kontrol noktası kaydı tutulur.

---

## Ek: doğrulama notları
- ✔ işaretli bulgular kaynak satırları okunarak doğrulandı.
  - `player.dart:2534-2536` (kulaç)
  - `_swimPitch` atamaları (175, 753)
  - `kukla.dart:676-679, 715-731`
  - `narration.dart:31-57, 847`
  - `perde_acilis.dart:649`
  - `golge_game.dart:235, 3378-3386`
  - seed'siz `Random()` listesi
  - `pubspec.yaml`'da `shaders:` yok
- Diğer bulgular kod okumasına dayanıyor ama **çalıştırılarak gözlenmedi**: oyun bu değerlendirmede açılmadı, kare yakalanmadı. Bu yüzden §3 ve §4'teki piksel büyüklükleri tahmindir; Katman 2 testleri yazıldığında gerçek değerlerle değiştirilmelidir.

---

## Ek B: ölçülen hareket değerleri (test/hareket)

§3 ve §4'teki tahminler `test/hareket/hareket_test.dart` ile ölçüldü. Değerler piksel cinsinden ve kare başına.
- **Kayma:** yerdeki ayak ucunun bir karede yatayda kayması.
- **Poz:** bir eklemin gövdeye göre tek karede sıçraması (ikinci fark).
- **Gövde:** gövdenin kendisinin tek karede sıçraması.

Eşikler 60 Hz için: kayma 0,5 px, poz 5 px, gövde 10 px. Eşiği aşan değerler **kalın**. "Önce" sütunu ilk ölçüm, "Şimdi" sütunu `duzeltme/hareket-gecisleri` ve `duzeltme/hareket-kalanlar` dallarındaki düzeltmelerden sonrası.

| Senaryo | 60 Hz önce (kayma / poz / gövde) | 60 Hz şimdi | 144 Hz şimdi | Rapor kimliği |
|---|---|---|---|---|
| Sabit koşu (kontrol) | 0,03 / 2,87 / 0,00 | 0,08 / 2,96 / 0,00 | 0,06 / 1,61 / 0,00 | — |
| Kalkış | **1,03** / 3,03 / 0,25 | 0,30 / 3,07 / 0,25 | **0,43** / 1,58 / 0,04 | F1 ✓ (60 Hz) |
| Ani duruş | **0,53** / 1,96 / 0,36 | 0,25 / 1,96 / 0,36 | 0,10 / 1,02 / 0,06 | F3 ✓ |
| Dönüş | **1,23** / 2,81 / 0,47 | 0,06 / 3,05 / 0,47 | 0,15 / 1,37 / 0,08 | F4 ✓ |
| Parmak ucundan koşuya | **0,52** / 2,82 / 0,25 | 0,08 / 2,92 / 0,25 | **0,28** / 1,41 / 0,04 | F1/F2 ✓ (60 Hz) |
| Koşarken zıplayıp iniş | 0,05 / **10,20** / 4,89 | 0,09 / 4,75 / 4,89 | 0,06 / 2,47 / 1,70 | F9 ✓, yüksek Hz iniş ✓ |
| Sarmaşığa tutunup tırmanma | **1,40** / **13,33** / **16,35** | **1,40** / **5,88** / 1,71 | **0,61** / 3,71 / 0,92 | T6 ✓ |
| Kenara tutunup çıkma | **2,15** / **13,07** / **19,11** | **1,98** / **8,15** / 9,14 | **0,92** / **7,63** / 3,87 | T4 ✓ (poz azaldı) |
| Denizde yüzme ve kulaç | — / **11,27** / 0,63 | — / 2,46 / 0,63 | — / 0,57 / 0,11 | T1 ✓ |
| Sudan hava cebine çıkış | (yeni senaryo) | **0,58** / 4,32 / 8,32 | **1,05** / 2,76 / 3,70 | T3/F3 |
| Perde zamanı (geri sarma) | 0,062 satır | 0,062 satır | 0,062 satır | P1 |

**Düzeltmeler (`duzeltme/hareket-gecisleri`):**
- **T1 kulaç:** Kulaçlar arasında evre boştayken de ilerliyor. Evre tek karede atlarsa poz kısa bir karışımla yetişiyor. Yüzüş hızı yumuşatıldı. Yüzeyden fırlama karesinde yüzüş pozu tutulmuyor.
- **T2/T5 eğim ve takla:** Yüzme eğimi ve yarım kalan takla tek karede sıfırlanmıyor, kısa sürede sönüyor.
- **F3 ani duruş:** Yavaşlarken adım boyu hızı gecikmeyle izliyor.
- **F9 zıplama:** Havadaki kol pozu dikey hızı 70 ms gecikmeyle izliyor.
- **T4/T6 tutunma:** Fizik konumu tek karede oturuyor (oynanış aynı); çizim 60 ms'de yetişiyor (`_snapOff`). Ölçüm gövdenin görünen merkezini kullanıyor.
- **T4 kenardan çıkış kolları:** Tutunma karesinde karışım; dirsek dönüşü iki tam IK çözümü arasında geometrik geçiş; avuç omzun içinden geçmiyor (`_reachable`).

**Düzeltmeler (`duzeltme/hareket-kalanlar`):**
- **Ayak kilidi (F1, F3, F4):** Yürüyüşün bastığını söylediği ayağın temas noktası (önce topuk, sonra parmak ucu) son çizilen yerinden gövdenin ilerlediği kadar geri gidiyor. Analitik yerle fark ayak havadayken 80 ms'de kapanıyor. Dururken kalan fark 0,3 s'de dinlenme yerine dönüyor.
- **Yüksek Hz iniş kayması:** Havadan (ya da başka bir moddan) yere karışım sürerken tabanı yere değen ayak da kilitleniyor.
- **T6 sarmaşık kolları:** Tutamağa uzanan el omzun önünden dolanıyor; hedef omza en az erişilebilir mesafede kalıyor.
- **Poz karışımı:** Kol açıları en kısa yoldan karışıyor; IK açıları ±π'de farklı sarıldığında kol artık uzun yoldan dönmüyor.

**Kalanlar:**
- Kenardan çıkışta omzun tutunma noktasının yanından hızla geçmesi (poz 8,2) ve çıkıştan sonra ayakların toplanırken kayması.
- Sarmaşığa geçişin ilk karesindeki ayak kayması; 60 Hz'te tırmanırken dizin hızlı kalkması (poz 5,9).
- Kıyıda koşarken tek karelik ayak kayması (120 Hz'te 1,3).
- Yüksek Hz'te kalkışın ilk karesi (ayak kilidi bir önceki kareye ihtiyaç duyuyor).

Bilinen hatalar testte `_bilinen` tablosunda bugünkü değerleriyle duruyor:
- Bir değer bugünküne göre %10'dan fazla kötüleşirse test kırılır.
- Bir hata düzelirse test "DÜZELDİ" yazar; o satır tablodan silinir.

CI bu testleri 60 Hz'te (`tum`), 120 Hz'te ve 144 Hz'te koşar.
