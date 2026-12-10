# Bölüm süreleri ve uzatma sırası (25 Ekim 2026)

Telefon geri bildirimi: "bölümler gerçekten çok kısa sürüyor". Hedef (Uzatma
planı): her bölüm 10-15 dakika.

## Ölçü

`python3 tools/sure_olcu.py`: harita denetleyicisinin grafında başlangıçtan
çıkışa en kısa yol (koşu hızı, adım başına küçük pay). Düşünme, bekleme,
ölüm sayılmaz: usta oyuncunun alt sınırıdır. Çocuk oyuncular oyunu 35
dakikada bitirmişti (bölüm başına ~2 dk): bu ölçü onlarınkine yakın.

| Bölüm | Genişlik | En kısa yol | Düzenek/canlı |
|---|---|---|---|
| I · Yerebatan | 290 | 1,3 dk | 21 |
| II · Kule | 30×170 | 1,2 dk | 6 |
| III · Gökyolu | 336 | 1,2 dk | 5 |
| IV · Kaf | 247 | 0,9 dk | 20 |
| V · Ağrı | 314 | 1,4 dk | 9 |
| VI · Nuh'un Gemisi | 300 | 1,1 dk | 33 |
| VII · Nemrut | 330 | 1,3 dk | 16 |
| VIII · Gün Doğumu | 212 | 0,8 dk | 19 |
| IX · Kar Yolu | 320 | 1,2 dk | 10 |
| X-XI · Palandöken, Çığ | kayak | – | – |
| XII · Peri Bacaları | 388 | 1,4 dk | 4 |
| XIII · Derinkuyu | 362 | 1,6 dk | 5 |
| XIV · Ötüken | 674 | 3,0 dk | 26 |
| XV · Erlik | 300 | 1,3 dk | 18 |
| XVI · Ergenekon | 332 | 1,7 dk | 7 |
| XVII · Göğün Katları | 304 | 1,1 dk | (davul, çark) |
| XVIII · Ülgen'in Kapısı | 281 | uçuş | – |
| XIX · Şeb-i Arûs | 468 | 1,9 dk | 25 |
| XX · Yeşil Kubbe | 312 | 1,3 dk | 34 |

## Yol

Ötüken'in uzatması işe yaradı (446 → 674 kare; çocuk oyuncu artık kısa
bulmadı). Her bölüm aynı yolla, kendi düzenekleriyle uzar: boş yürüyüş
değil, düşündüren ve akan kesitler. Bölüm başına iki-üç yeni kesit (her
biri 3-4 dakika), her kesitin başında Umay ağacı; her yeni düzeneğe ipucu;
harita denetimi, kural testi, önizleme.

## Sıra (en kısalardan)

1. VIII · Gün Doğumu (0,8 dk)
2. IV · Kaf (0,9 dk)
3. VI · Nuh'un Gemisi, XVII · Göğün Katları, III · Gökyolu, II · Kule
4. Kalanlar.

## Yapılan (25 Ekim 2026)

| Bölüm | Yeni kesitler | Genişlik | En kısa yol |
|---|---|---|---|
| VIII · Gün Doğumu | Şafağın Gölgeleri, Düşmüş Başlar | 212 → 350 | 0,8 → 1,3 dk |
| IV · Kaf | Hayret Vadisi (aynalı göl), Otuz Kuş | 247 → 381 | 0,9 → 1,4 dk |
| VI · Nuh'un Gemisi | Delikli Ambar, Yalpalayan Ambar | 300 → 424 | 1,1 → 1,6 dk |
| XVII · Göğün Katları | Kuş Yolu Katı (ışık nehri, Ülker) | 304 → 404 | 1,1 → 1,5 dk |
| III · Gökyolu | Lodos ile Poyraz, Uçurtmalar | 336 → 470 | 1,2 → 1,7 dk |
| II · Kule | Kulenin Zindanı | 170 → 212 satır | 1,2 → 1,5 dk |
| XX · Yeşil Kubbe | yeni final bölümü | 312 | 1,3 dk |
| XV · Ak Ana'nın Denizi | yeni su altı bölümü (Ötüken ile Erlik arası) | 420×78 | yüzüş (denetim: tools/audit_deniz.py) |

En kısa yol yalnız koşup zıplamayı sayar; yeni kesitlerin çoğu düşünme ve
bekleme ister (yansımayı okumak, fıçıyı beklemek, yıldızları bulmak), asıl
oyun süresi bunun birkaç katıdır. Hedefe (10-15 dk) varmak için her bölüme
bir-iki kesit daha gerekir; sıradakiler: Ağrı, Nemrut, Kar Yolu, Peri
Bacaları, Derinkuyu, Erlik, Ergenekon, Ülgen'in Kapısı, Yerebatan.

## Yapılan (10 Aralık 2026)

Ölçü yenilendi (python3 tools/sure_olcu.py): çoğu bölüm 1,3-1,9 dk, Ötüken
3,0 dk. Hedef: her bölüm Ötüken düzeyine (~3 dk en kısa yol).

| Bölüm | Yeni kesitler | Genişlik | En kısa yol |
|---|---|---|---|
| VIII · Gün Doğumu | Güneş Aynaları, Gözcülerin Yolu, Sarsılan Yamaç (tools/gun_dogumu_uzatma.py, test/gun_dogumu_uzatma_test.dart, önizleme docs/gun_dogumu_uzatma.png) | 350 → 600 | 1,3 → 2,2 dk |

| IV · Kaf | Talep, Marifet ve İstiğna vadileri (Attar; tools/kaf_uzatma.py, test/kaf_uzatma_test.dart, önizleme docs/kaf_uzatma.png) | 381 → 621 | 1,4 → 2,3 dk |
| VII · Nemrut | Vasiyet Duvarı, Aslanlar Yolu, Fırtına Sırtı (tools/nemrut_uzatma.py, test/nemrut_uzatma_test.dart, önizleme docs/nemrut_uzatma.png) | 390 → 630 | 1,5 → 2,4 dk |
| XVI · Erlik'in Katı | Ağu Irmağı, Kara Zindan, Ölüler Köprüsü (tools/erlik_uzatma.py, test/erlik_uzatma_test.dart, önizleme docs/erlik_uzatma.png) | 350 → 590 | 1,5 → 2,4 dk |
| XVIII · Göğün Katları | Davul Katı, Çolpan Katı, Yel Ana'nın Soluğu (tools/gok_uzatma.py, test/gok_uzatma_test.dart ve gok_katlari_bot_test.dart, önizleme docs/gok_uzatma.png) | 404 → 644 | 1,5 → 2,3 dk |
| II · Kule | Kulenin Kuyusu, Taş Asansörler, Nöbet Rafı (haritanın altına eklendi, eski satırlar kaymadı; tools/kule_uzatma.py, test/kule_uzatma_test.dart, önizleme docs/kule_uzatma.png) | 212 → 272 satır | 1,5 → 2,0 dk |
| V · Ağrı | Buz Gölü, Kurtların Ovası, Ayaz Ata'nın Sarayı (tools/agri_uzatma.py, test/agri_uzatma_test.dart, önizleme docs/agri_uzatma.png) | 374 → 614 | 1,6 → 2,6 dk |
| VI · Nuh'un Gemisi | Fıçı Güvertesi, Kuzgunun Nöbeti, Güvercinin Dalı (tools/gemi_uzatma.py, test/gemi_uzatma_test.dart, önizleme docs/gemi_uzatma.png) | 424 → 624 | 1,6 → 2,3 dk |
| IX · Kar Yolu | Donmuş Çağlayan, Kervan Köprüsü, Kale Kapısı (tools/kar_yolu_uzatma.py, test/kar_yolu_uzatma_test.dart, önizleme docs/kar_yolu_uzatma.png) | 400 → 620 | 1,6 → 2,5 dk |
| XIII · Derinkuyu | Karanlık Galeri, Rüzgâr Bacası, Yeraltı Pazarı (tools/derinkuyu_uzatma.py, test/derinkuyu_uzatma_test.dart, önizleme docs/derinkuyu_uzatma.png) | 362 → 582 | 1,6 → 2,5 dk |
| III · Gökyolu | Sağanak Adaları, Fener Balonları, Yükselen Akımlar (tools/gokyolu_uzatma.py, test/gokyolu_uzatma_test.dart, önizleme docs/gokyolu_uzatma.png) | 470 → 710 | 1,7 → 2,6 dk |
| XII · Peri Bacaları | Güvercin Tünekleri, Albastı'nın Bağı, Zelve Yarığı (tools/peri_uzatma.py, test/peri_uzatma_test.dart, önizleme docs/peri_uzatma.png) | 458 → 688 | 1,7 → 2,6 dk |
| XVII · Ergenekon | Kızgın Merdiven, Kurt İzi, Demir Dağın Yamacı (tools/ergenekon_uzatma.py, test/ergenekon_uzatma_test.dart, önizleme docs/ergenekon_uzatma.png) | 332 → 532 | 1,7 → 2,6 dk |
