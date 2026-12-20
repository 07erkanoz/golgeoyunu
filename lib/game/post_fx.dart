// Son işlem: dünyanın çizimi bir kez resme dökülür, parlak yerleri
// süzülüp bulanıklaştırılır ve sahnenin üstüne eklenir (ışıma). Dar bir
// hale ışığın taşmasını, geniş bir hale sisli havada ışığın asılı kalmasını
// verir. Yalnız dünya işlenir: arka plan, ekran efektleri, anlatım ve
// HUD işlenmez (yazılar parlamasın).
//
// Shader kullanılmaz: ColorFilter + ImageFilter.blur Skia'da ve Impeller'da
// aynı çalışır, testte de çizilir. İş çeyrek çözünürlükte yapılır.
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/post_process.dart';

import '../settings.dart';

class PostFx extends PostProcess {
  PostFx() : super(pixelRatio: 1);

  /// Işıma açık mı (ayar; düşük grafikte kapalı).
  static bool get active => Settings.glow && !Settings.lowGraphics;

  /// Sahne resminin en yüksek piksel yoğunluğu. Görsel testler ve ölçüm
  /// 1'e sabitler (sonuç ekranın yoğunluğuna bağlı olmasın).
  static double maxRatio = 3;

  /// Çözünürlük bölümü: ışıma çeyrek boyutta hesaplanır.
  static const double _down = 4;

  /// Parlaklık süzgeci: renk olduğu gibi kalır, saydamlık parlaklığa göre
  /// (eşik 0,5'in üstü 3 kat). Alevin rengi bozulmaz, yalnız parlak yer
  /// geçer.
  static const _bright = ColorFilter.matrix([
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0.3 * 3, 0.59 * 3, 0.11 * 3, 0, -0.5 * 3 * 255, //
  ]);

  final _small = Paint()..filterQuality = FilterQuality.low;
  final _plain = Paint()..filterQuality = FilterQuality.none;
  final _brightPaint = Paint()
    ..filterQuality = FilterQuality.low
    ..colorFilter = _bright;
  final _add = Paint()
    ..blendMode = BlendMode.plus
    ..filterQuality = FilterQuality.low;

  @override
  void postProcess(Vector2 size, Canvas canvas) {
    if (!active || size.x < 8 || size.y < 8) {
      renderSubtree(canvas);
      return;
    }
    // Sahne bir kez resme dökülür: ekrana o basılır, küçültme de ondan
    // yapılır (sahneyi ikinci kez çizmek pahalıydı).
    // Ekran yoğunluğunda: telefonda bulanık görünmesin.
    final dpr = PlatformDispatcher.instance.views.first.devicePixelRatio.clamp(
      1.0,
      maxRatio,
    );
    final rec = PictureRecorder();
    final rc = Canvas(rec)..scale(dpr);
    renderSubtree(rc);
    final scenePic = rec.endRecording();
    final sceneImg = scenePic.toImageSync(
      (size.x * dpr).ceil(),
      (size.y * dpr).ceil(),
    );
    scenePic.dispose();
    final full = Rect.fromLTWH(
      0,
      0,
      sceneImg.width.toDouble(),
      sceneImg.height.toDouble(),
    );
    final dst = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawImageRect(sceneImg, full, dst, _plain);

    final w = (size.x / _down).ceil();
    final h = (size.y / _down).ceil();
    final small = Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());
    // Sahne çeyrek boyutta, yalnız parlak yerleri.
    final r1 = PictureRecorder();
    Canvas(r1, small).drawImageRect(sceneImg, full, small, _brightPaint);
    final brightPic = r1.endRecording();
    final bright = brightPic.toImageSync(w, h);
    brightPic.dispose();
    sceneImg.dispose();

    // Dar hale (ışığın taşması) ve geniş hale (sisli havada asılı ışık)
    // küçük boyutta tek resimde toplanır: tam ekranda tek karıştırma.
    final r = PictureRecorder();
    final c = Canvas(r, small);
    for (final (sigma, strength) in const [(1.6, 0.7), (5.5, 0.45)]) {
      c.drawImage(
        bright,
        Offset.zero,
        _small
          ..blendMode = BlendMode.plus
          ..color = Color.fromRGBO(0, 0, 0, strength)
          ..imageFilter = ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.decal,
          ),
      );
    }
    final pic = r.endRecording();
    final glow = pic.toImageSync(w, h);
    pic.dispose();
    canvas.drawImageRect(glow, small, dst, _add);
    glow.dispose();
    bright.dispose();
  }
}
