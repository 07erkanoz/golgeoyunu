# Tanıtım filmi

76 saniyelik filmin Three.js kaynağı. Bitmiş video:
[Tanıtım filmi sürümü](https://github.com/07erkanoz/golgeoyunu/releases/tag/tanitim-filmi).

Kareler (yaklaşık 2 GB) depoda durmaz, aşağıdaki adımlarla yeniden üretilir.

1. `cikar/` içindeki testleri `test/` klasörüne `.txt` uzantısı olmadan
   kopyala. `kukla_film.patch` yalnız filme özeldir (halesiz Sâye, daha
   belirgin ayak kalkışı); oyuna işlenmez.
   - `EK=1 CIKTI=<film>/doku flutter test test/zz_kare_test.dart`: Sâye'nin pozları
   - `CIKTI=<film>/doku flutter test test/zz_kare_test.dart`: Kandilci
     (Sâye pozlarından önce çalıştırılır, aynı adları kullanır)
   - `CIKTI=<film>/doku flutter test test/zz_yur2_test.dart`: yürüyüş, en son
   - `CIKTI=<film>/oyun flutter test --timeout 40m test/zz_oyna_test.dart`:
     yolculuk sahneleri. Eski Sâye çizilirse durur.
2. `assets/images/karagoz/` resimlerini ve `assets/fonts/Rakkas-Regular.ttf`
   dosyasını `doku/` içine koy.
3. `npm i`, sonra `python3 ses.py <depo>/assets` (müzik, seslendirme, efekt).
4. `node cek.mjs "film=0-1823" film_kare` kareleri çeker (Chrome gerekir).
5. ffmpeg ile `film_kare/f%05d.jpg` (24 kare/sn) ve `ses.wav` birleştirilir.

Canlı izlemek için `bash hafiflet.sh`, sonra klasörü bir yerel sunucuyla aç.
Çekim listesi ve zamanlama `film.js` içindeki `CEK`.
