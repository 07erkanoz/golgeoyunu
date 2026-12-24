import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;

/// Kıpırdamayan, çok parçalı dekorun resimleri. Her karede vektör olarak
/// çizmek (binlerce yol parçası) ekran kartını değil işlemciyi doldurur;
/// parça bir kez ekranın çözünürlüğünde resme alınır, her karede resmi
/// basılır. Dolunca en uzun süredir çizilmeyen atılır.
class ResimDeposu {
  ResimDeposu(this.sinir);

  /// `toImageSync` resmi gölgelendiricide (ImageShader, atlas) güvenle
  /// kullanılabilir mi. Skia'da (Linux, Windows) motor çöküyor (SIGILL);
  /// orada resim `toImage` ile hazırlanır. Testler tek kare çizer, resmi
  /// bekleyemez; orada da hemen alınır.
  static final bool anlik =
      ImageFilter.isShaderFilterSupported ||
      (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST'));

  /// En çok kaç resim tutulur: bir karede görünenlerden az olmamalı.
  final int sinir;
  final _resimler = <Object, Image>{};
  static final _boya = Paint()..filterQuality = FilterQuality.low;

  /// Tuvalin bir birimi ekranda kaç piksel; [adim] katlarına yukarı
  /// yuvarlanır ki yakınlaşırken resim sürekli yeniden alınmasın.
  static double olcek(Canvas c, {required double adim, required double tavan}) {
    final m = c.getTransform();
    final e = math.sqrt(m[0] * m[0] + m[1] * m[1]);
    final v = PlatformDispatcher.instance.views;
    final d = v.isEmpty ? 1.0 : v.first.devicePixelRatio;
    return math.max(adim, math.min((e * d / adim - 0.01).ceil() * adim, tavan));
  }

  /// [ad] parçasını [o] kadar kaydırıp basar. [yer] parçanın kendi
  /// koordinatındaki alanı; resim yoksa [ciz] ile alınır.
  void bas(
    Canvas c,
    Object ad,
    Rect yer,
    double olcek,
    Offset o,
    void Function(Canvas c) ciz,
  ) {
    final anahtar = (ad, olcek);
    final im = _resimler.remove(anahtar) ?? _al(yer, olcek, ciz);
    _resimler[anahtar] = im;
    while (_resimler.length > sinir) {
      _resimler.remove(_resimler.keys.first)!.dispose();
    }
    final w = im.width.toDouble(), h = im.height.toDouble();
    c.drawImageRect(
      im,
      Rect.fromLTWH(0, 0, w, h),
      Rect.fromLTWH(yer.left + o.dx, yer.top + o.dy, w / olcek, h / olcek),
      _boya,
    );
  }

  static Image _al(Rect yer, double olcek, void Function(Canvas c) ciz) {
    final rec = PictureRecorder();
    final c = Canvas(rec)
      ..scale(olcek)
      ..translate(-yer.left, -yer.top);
    ciz(c);
    final p = rec.endRecording();
    final im = p.toImageSync(
      (yer.width * olcek).ceil(),
      (yer.height * olcek).ceil(),
    );
    p.dispose();
    return im;
  }
}
