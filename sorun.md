# Linux build'i: çökme ve Yerebatan'da yavaşlık

Tarih: 24 Aralık 2026 · İncelenen commit: `1a467f9` (main)

| Sorun | Durum |
| --- | --- |
| Oyun açılıştan kısa süre sonra çöküyor (Skia) | Nedeni bulundu; düzeltme yerelde denendi, **koda henüz gönderilmedi** (aşağıda) |
| Yerebatan'da oyun çok yavaş | **Araştırılıyor**, nedeni kanıtlanmadı |

## Ortam

- Arch Linux, KDE Plasma (Wayland), 8 iş parçacıklı işlemci
- AMD Radeon RX 590, Mesa 26.2.7 (radeonsi), 1920x1080, 165 Hz
- Flutter 3.50.1 (sistemdeki) ve 3.47.7 (CI'daki sürüm)
- Oyun ayarları: tam ekran, yüksek yenileme hızı açık, düşük grafik kapalı

## Build

```bash
flutter build linux --release --dart-define=CARTOON=true
```

- İki Flutter sürümüyle de derleniyor.
- `CARTOON` kodda zaten varsayılan olarak `true` (`lib/game/palette.dart`); bayrak CI ile aynı olsun diye veriliyor.
- 3.50.1 ile `flutter pub get`, `pubspec.lock` dosyasını değiştiriyor; 3.47.7 değiştirmiyor. Build için 3.47.7 kullanılmalı.

## 1. Çökme (SIGILL / SIGSEGV)

**Belirti:** Varsayılan çizici Skia ile oyun birkaç saniye içinde (denemelerde 1-22 sn) kendiliğinden kapanıyor. Çökme Flutter motorunun içinde, bazen arayüz, bazen çizim iş parçacığında.

**Neden:** `lib/game/su.dart` içindeki su yansıması (`cc2b0e6` ile geldi). Çökme kayıtlarındaki Dart zinciri dört kayıtta aynı:
`WaterComponent.render → Su.yansima → Su._serit → Canvas.drawVertices`.
`toImageSync` ile alınan ertelenmiş resim `ImageShader` olarak kullanılınca Skia yolunda motor çöküyor. Motorun içindeki asıl hata incelenmedi.

**Elenenler** (tek tek denendi):

| Deneme | Sonuç |
| --- | --- |
| Flutter 3.50.1 yerine 3.47.7 | Çöküyor |
| Farklı sistem yazı tipleri | Çöküyor |
| `su`, `deniz`, `kostik` gölgelendiricileri olmadan | Çöküyor |
| `Vertices.dispose()` çağrılmadan | Çöküyor |
| Köşe renkleri olmadan | Çöküyor |
| Ağ yerine `drawRect` + aynı `ImageShader` | Çöküyor |
| `ImageShader` önbelleğe alınarak | Çöküyor |
| Ağ, resim yerine düz geçişle | Çökmüyor (18 sn) |
| Yansıma ağı hiç çizilmeden | Çökmüyor (18 sn) |
| Resim `toImage()` ile hazırlanınca | Çökmüyor (20 sn) |

**Düzeltme (yerelde):** Skia'da resim `toImage()` ile hazırlanıyor, gelene kadar o parça çizilmiyor. Impeller'de ve testlerde eski anlık yol korunuyor. Düzeltilmiş paket iki kez 40 sn çökmeden açık kaldı.

```diff
diff --git a/lib/game/su.dart b/lib/game/su.dart
index f87957f..19edc34 100644
--- a/lib/game/su.dart
+++ b/lib/game/su.dart
@@ -1,9 +1,12 @@
 import 'dart:collection';
+import 'dart:io' show Platform;
 import 'dart:math' as math;
 import 'dart:typed_data';
 import 'dart:ui';
 import 'dart:ui' as ui;
 
+import 'package:flutter/foundation.dart' show kIsWeb;
+
 import 'levels.dart';
 
 /// Bir suyun renkleri: yüzeydeki ve dipteki ton (saydamlığı yansımayı ne
@@ -208,7 +211,9 @@ abstract final class Su {
   // ------------------------------------------------------------ yansıma
 
   static const double _en = 512;
-  static final _dosemeler = <(Object, int, int), ui.Image>{};
+
+  /// Değer null iken resim hazırlanıyordur (yalnız Skia'da).
+  static final _dosemeler = <(Object, int, int), ui.Image?>{};
   static final _sira = Queue<(Object, int, int)>();
 
   /// Durgun dünyanın (arazi, sütunlar) sudaki aksi. Her 512 birimlik
@@ -229,7 +234,7 @@ abstract final class Su {
     c.clipRect(Rect.fromLTRB(alan.left, alan.top, alan.right, alan.top + boy));
     for (var k = (alan.left / _en).floor(); k * _en < alan.right; k++) {
       final ad = (anahtar, yKod, k);
-      final resim = _dosemeler.putIfAbsent(ad, () {
+      if (!_dosemeler.containsKey(ad)) {
         _sira.addLast(ad);
         while (_sira.length > 14) {
           _dosemeler.remove(_sira.removeFirst())?.dispose();
@@ -248,16 +253,44 @@ abstract final class Su {
         );
         cc.clipRect(gor);
         ciz(cc, gor);
-        final p = rec.endRecording();
-        final im = p.toImageSync((_en + 32).round(), derin.round());
-        p.dispose();
-        return im;
-      });
+        _dosemeler[ad] = null;
+        _resmeAl(ad, rec.endRecording());
+      }
+      final resim = _dosemeler[ad];
+      if (resim == null) continue; // Skia: resim birkaç kare içinde gelir.
       _serit(c, resim, k * _en, alan.top, t, calkanti);
     }
     c.restore();
   }
 
+  /// Testler tek kare çizer, resmi bekleyemez; orada da hemen alınır.
+  static final bool _hemen =
+      ui.ImageFilter.isShaderFilterSupported ||
+      (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST'));
+
+  /// Skia'da (Linux, Windows) toImageSync'in ertelenmiş resmi ImageShader
+  /// olarak kullanılınca motor çöküyor (SIGILL); orada resim toImage ile
+  /// gerçekten hazırlanır. Impeller'de hemen alınır.
+  static void _resmeAl((Object, int, int) ad, Picture p) {
+    final en = (_en + 32).round(), boy = derin.round();
+    if (_hemen) {
+      _dosemeler[ad] = p.toImageSync(en, boy);
+      p.dispose();
+      return;
+    }
+    p
+        .toImage(en, boy)
+        .then((im) {
+          // Bu arada sıradan düştüyse (ya da yeniden istendiyse) tutulmaz.
+          if (_dosemeler.containsKey(ad) && _dosemeler[ad] == null) {
+            _dosemeler[ad] = im;
+          } else {
+            im.dispose();
+          }
+        })
+        .whenComplete(p.dispose);
+  }
+
   static const _satir = 26, _sutun = 17;
   static final _konum = Float32List(_satir * _sutun * 2);
   static final _doku = Float32List(_satir * _sutun * 2);
```

**Eksik kalanlar:**
- Düzeltmenin son hâliyle testler **tamamlanmadı**, yarıda durduruldu. İlk hâlinde görsel testlerden 3'ü kalmıştı (`bölüm 0-baslangic`, `mod 0-gercekcisiz`, `mod 0-karikatursuz`): test tek kare çizdiği için sonradan gelen yansımayı yakalayamıyordu. Testte anlık yol bunun için korundu; işe yaradığı doğrulanmadı. Düzeltmesiz kodda 140 görsel testin hepsi geçiyor.
- Yansıma suya ilk yaklaşınca birkaç kare geç belirebilir; gözle bakılmadı.
- Windows da Skia kullanıyor, aynı çökme orada da olabilir; denenmedi.

## 2. Yerebatan'da yavaşlık

**Belirti:** Oyun ekran kartı yokmuş gibi yavaş; oynarken Yerebatan'da fark edildi.

**Bilinenler:**
- Ekran kartı kullanılıyor: süreçte amdgpu etkin, yaklaşık 428 MB ekran belleği dolu.
- Testler durdurulduktan sonra açık oyunda çizim iş parçacığı bir çekirdeği %97 dolduruyordu. Kart yükü altı örneğin dördünde %3-12, ikisinde %51-56 idi. Tıkanma işlemci tarafında görünüyor.
- İlk denemede arka planda testler koşuyordu (yük 27); bu oyunu ayrıca yavaşlattı, ama tek neden değil.
- Impeller'le de yavaş: 20 saniyelik ölçümde 57 → 47 → 37 → 29 kare/sn. Skia ölçümlerinde 8-36 kare/sn görüldü. Bu ölçümler oyunun kendi açılış ekranında yapıldı ve makinede başka yük vardı (yük ortalaması 9-15); sayılar kaba kabul edilmeli.

**Geçersiz ölçüm:** Katmanları (arka plan, sütunlar, suda sütun aksi, su yansıması) tek tek kapatan karşılaştırmada ölçüm sürümü derlenemedi, eski sürüm çalıştı ve anahtarların etkisi olmadı. Oradaki farklar neden göstermek için kullanılamaz.

**Şüpheliler (kanıtlanmadı):**
1. `lib/game/doku_yerebatan.dart`: sütun, kemer ve tuğla sıraları (`_sira`) her karede vektör olarak yeniden çiziliyor; `paintSarnicYansima` aynı sıraları suda bir kez daha çiziyor.
2. `Su.yansima` / `Su._serit` ve yukarıdaki düzeltmenin kendisi.
3. Yüksek yenileme hızı ayarı (165 Hz) yükü artırıyor.

**Sıradaki adımlar:**
1. Ölçüm sürümünü düzeltip Yerebatan'ı doğrudan açarak, boş makinede, tek kopyayla katmanları tek tek kapatıp ölçmek.
2. Sütun sıraları çıkarsa onları bir kez resme alıp her karede resmi basmak (Skia'da `toImageSync` + `ImageShader` birleşiminden kaçınarak).
3. Çökme düzeltmesiyle bütün testleri sonuna kadar koşturmak.
