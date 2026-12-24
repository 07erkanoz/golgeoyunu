import 'dart:collection';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'levels.dart';

/// Bir suyun renkleri: yüzeydeki ve dipteki ton (saydamlığı yansımayı ne
/// kadar örttüğü), dalga sırtının ışığı ve yansımanın ardındaki gök.
class SuRengi {
  const SuRengi(this.ust, this.alt, this.isik, this.gok, {this.calkanti = 0.5});

  final Color ust, alt, isik, gok;

  /// 0 ayna gibi durgun, 1 dalgalı.
  final double calkanti;

  static SuRengi of(LevelTheme t) => switch (t) {
    // Yerebatan: yeşile çalan durgun ayna.
    LevelTheme.cistern => const SuRengi(
      Color(0x3D1E4A3E),
      Color(0xF2050F0E),
      Color(0xFFFFCB8E),
      Color(0xFF8A4A26),
      calkanti: 0.22,
    ),
    // Ötüken bataklığı: yosunlu, ağır su.
    LevelTheme.forest => const SuRengi(
      Color(0x802C4426),
      Color(0xF8060D07),
      Color(0xFFD8E8A8),
      Color(0xFF4A6240),
      calkanti: 0.2,
    ),
    // Kaf'ın aynalı gölü.
    LevelTheme.kaf => const SuRengi(
      Color(0x4D1E6A5C),
      Color(0xF2041A18),
      Color(0xFFDFFFF4),
      Color(0xFF3E8A7C),
      calkanti: 0.15,
    ),
    // Buz gibi kış suyu.
    LevelTheme.snow || LevelTheme.nemrut => const SuRengi(
      Color(0x66284A66),
      Color(0xF806101C),
      Color(0xFFDCEBFA),
      Color(0xFF5A7898),
      calkanti: 0.35,
    ),
    LevelTheme.konya || LevelTheme.heavens => const SuRengi(
      Color(0x59223C5C),
      Color(0xF2060C1A),
      Color(0xFFE8E4F4),
      Color(0xFF4A6288),
      calkanti: 0.18,
    ),
    // Tufan: kabaran koyu deniz.
    LevelTheme.ark => const SuRengi(
      Color(0x73243E48),
      Color(0xF805090C),
      Color(0xFFF0D8B0),
      Color(0xFF5E6A66),
      calkanti: 1,
    ),
    // Erlik'in katı: mor karanlıkta kara su.
    LevelTheme.underworld => const SuRengi(
      Color(0x731E1838),
      Color(0xFA04030A),
      Color(0xFFB8A4F0),
      Color(0xFF3A2C62),
      calkanti: 0.4,
    ),
    _ => const SuRengi(
      Color(0x66284650),
      Color(0xF8060C10),
      Color(0xFFFFD2A0),
      Color(0xFF7A5A48),
      calkanti: 0.5,
    ),
  };
}

/// Suda parlayan ışık: kavanoz ya da fener.
class SuIsigi {
  const SuIsigi(this.x, this.guc, this.renk);

  final double x, guc;
  final Color renk;
  static const yok = SuIsigi(0, 0, Color(0xFF000000));
}

/// Bütün suların ortak çizimi: gövde, yansımalar, üstünde dalgalı yüz.
abstract final class Su {
  /// Yansımanın ve dalganın göründüğü derinlik.
  static const double derin = 170;

  /// Yansıma eğik bakıştan kısalır.
  static const double kisalma = 0.72;

  static ui.FragmentProgram? _program;
  static ui.FragmentShader? _yuz;

  static Future<void> load() async {
    if (_program != null) return;
    try {
      _program = await ui.FragmentProgram.fromAsset('shaders/su.frag');
      _yuz = _program!.fragmentShader();
      _deniz = (await ui.FragmentProgram.fromAsset('shaders/deniz.frag'))
          .fragmentShader();
      _kostik = (await ui.FragmentProgram.fromAsset('shaders/kostik.frag'))
          .fragmentShader();
    } catch (_) {
      // Gölgelendirici açılamazsa düz geçişli su çizilir.
    }
  }

  static ui.FragmentShader? _deniz, _kostik;

  /// Denizin içi (dünya koordinatında): yüzü [yuzey]'de, görünen alanın
  /// solu [sol]'da. Gölgelendirici yoksa null.
  static ui.Shader? deniz(double yuzey, double sol, double t) => _deniz
    ?..setFloat(0, yuzey)
    ..setFloat(1, sol)
    ..setFloat(2, sol % 4096)
    ..setFloat(3, t % 4096);

  /// Kayanın üst yüzünde gezinen ışık.
  static ui.Shader? kostik(Rect yer, double t, double guc) => _kostik
    ?..setFloat(0, yer.left)
    ..setFloat(1, yer.top)
    ..setFloat(2, yer.left % 2048)
    ..setFloat(3, yer.height)
    ..setFloat(4, t % 4096)
    ..setFloat(5, guc);

  /// Suyun gövdesi: yansımanın altında kalan, gökten dibe inen renk.
  static void govde(Canvas c, Rect alan, SuRengi r) {
    c.drawRect(
      alan,
      Paint()
        ..shader = ui.Gradient.linear(
          alan.topLeft,
          alan.topLeft + const Offset(0, derin),
          [r.gok, Color.lerp(r.gok, r.alt, 0.72)!, r.alt.withValues(alpha: 1)],
          const [0, 0.5, 1],
        ),
    );
  }

  /// Dalgalı yüz: yansımaların üstüne gelir. [calkanti] verilmezse rengin
  /// kendi çalkantısı.
  static void yuz(
    Canvas c,
    Rect alan,
    SuRengi r,
    double t, {
    double? calkanti,
    SuIsigi a = SuIsigi.yok,
    SuIsigi b = SuIsigi.yok,
  }) {
    final alt = math.min(alan.bottom, alan.top + derin);
    final yer = Rect.fromLTRB(alan.left, alan.top - 4, alan.right, alt);
    final s = _yuz;
    if (s == null) {
      c.drawRect(
        Rect.fromLTRB(alan.left, alan.top, alan.right, alt),
        Paint()
          ..shader = ui.Gradient.linear(
            alan.topLeft,
            alan.topLeft + const Offset(0, derin),
            [r.ust, r.alt],
          ),
      );
      c.drawRect(
        Rect.fromLTWH(alan.left, alan.top, alan.width, 1.4),
        Paint()..color = r.isik.withValues(alpha: 0.5),
      );
      return;
    }
    var i = 0;
    void f(double v) => s.setFloat(i++, v);
    void renk(Color k, {bool saydam = false}) {
      f(k.r);
      f(k.g);
      f(k.b);
      if (saydam) f(k.a);
    }

    f(alan.left);
    f(alan.top);
    f(derin);
    f(alan.left % 2048);
    f(t % 4096);
    f(calkanti ?? r.calkanti);
    renk(r.ust, saydam: true);
    renk(r.alt, saydam: true);
    renk(r.isik);
    for (final l in [a, b]) {
      f(l.x - alan.left);
      f(l.guc);
      renk(l.renk);
    }
    c.drawRect(yer, Paint()..shader = s);
  }

  // ------------------------------------------------------------ yansıma

  static const double _en = 512;

  /// Değer null iken resim hazırlanıyordur (yalnız Skia'da).
  static final _dosemeler = <(Object, int, int), ui.Image?>{};
  static final _sira = Queue<(Object, int, int)>();

  /// Durgun dünyanın (arazi, sütunlar) sudaki aksi. Her 512 birimlik
  /// parça bir kez ters çevrilip resme alınır; her karede yalnız ince
  /// şeritleri dalgayla kaydırılarak basılır. [anahtar] değişince (bölüm,
  /// renk) resimler yeniden alınır.
  static void yansima(
    Canvas c,
    Rect alan,
    Object anahtar,
    double t,
    double calkanti,
    void Function(Canvas c, Rect gorunen) ciz,
  ) {
    final boy = math.min(derin, alan.height);
    final yKod = alan.top.round();
    c.save();
    c.clipRect(Rect.fromLTRB(alan.left, alan.top, alan.right, alan.top + boy));
    for (var k = (alan.left / _en).floor(); k * _en < alan.right; k++) {
      final ad = (anahtar, yKod, k);
      if (!_dosemeler.containsKey(ad)) {
        _sira.addLast(ad);
        while (_sira.length > 14) {
          _dosemeler.remove(_sira.removeFirst())?.dispose();
        }
        // Şerit kenarda kaydığında boşluk kalmasın: iki yanda 16 pay.
        final rec = PictureRecorder();
        final cc = Canvas(rec);
        cc.translate(16 - k * _en, 0);
        cc.scale(1, -kisalma);
        cc.translate(0, -alan.top);
        final gor = Rect.fromLTRB(
          k * _en - 16,
          alan.top - derin / kisalma,
          (k + 1) * _en + 16,
          alan.top,
        );
        cc.clipRect(gor);
        ciz(cc, gor);
        _dosemeler[ad] = null;
        _resmeAl(ad, rec.endRecording());
      }
      final resim = _dosemeler[ad];
      if (resim == null) continue; // Skia: resim birkaç kare içinde gelir.
      _serit(c, resim, k * _en, alan.top, t, calkanti);
    }
    c.restore();
  }

  /// Testler tek kare çizer, resmi bekleyemez; orada da hemen alınır.
  static final bool _hemen =
      ui.ImageFilter.isShaderFilterSupported ||
      (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST'));

  /// Skia'da (Linux, Windows) toImageSync'in ertelenmiş resmi ImageShader
  /// olarak kullanılınca motor çöküyor (SIGILL); orada resim toImage ile
  /// gerçekten hazırlanır. Impeller'de hemen alınır.
  static void _resmeAl((Object, int, int) ad, Picture p) {
    final en = (_en + 32).round(), boy = derin.round();
    if (_hemen) {
      _dosemeler[ad] = p.toImageSync(en, boy);
      p.dispose();
      return;
    }
    p
        .toImage(en, boy)
        .then((im) {
          // Bu arada sıradan düştüyse (ya da yeniden istendiyse) tutulmaz.
          if (_dosemeler.containsKey(ad) && _dosemeler[ad] == null) {
            _dosemeler[ad] = im;
          } else {
            im.dispose();
          }
        })
        .whenComplete(p.dispose);
  }

  static const _satir = 26, _sutun = 17;
  static final _konum = Float32List(_satir * _sutun * 2);
  static final _doku = Float32List(_satir * _sutun * 2);
  static final _renk = Int32List(_satir * _sutun);
  static final Uint16List _uc = () {
    final o = Uint16List((_satir - 1) * (_sutun - 1) * 6);
    var i = 0;
    for (var r = 0; r < _satir - 1; r++) {
      for (var s = 0; s < _sutun - 1; s++) {
        final a = r * _sutun + s;
        for (final v in [
          a,
          a + 1,
          a + _sutun,
          a + 1,
          a + _sutun + 1,
          a + _sutun,
        ]) {
          o[i++] = v;
        }
      }
    }
    return o;
  }();

  static final Float64List _birim = Float64List.fromList(const [
    1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, //
  ]);

  /// Yansıma ağı: aşağı indikçe daha çok salınır ve söner.
  static void _serit(
    Canvas c,
    ui.Image im,
    double x0,
    double top,
    double t,
    double calkanti,
  ) {
    var i = 0;
    for (var r = 0; r < _satir; r++) {
      final u = r / (_satir - 1);
      final y = derin * u * (0.45 + 0.55 * u);
      final d = y / derin;
      final genlik = (0.6 + 9 * d) * (0.45 + calkanti);
      final sol = (255 * (1 - d) * (1 - 0.25 * d)).round().clamp(0, 255);
      for (var s = 0; s < _sutun; s++) {
        final x = s * _en / (_sutun - 1);
        final w = x0 + x;
        final kay =
            genlik *
            (0.6 * math.sin(r * 1.9 + t * 1.7 + w * 0.021) +
                0.4 * math.sin(r * 3.1 - t * 2.3 + w * 0.047));
        _konum[i * 2] = x0 + x;
        _konum[i * 2 + 1] = top + y;
        _doku[i * 2] = (16 + x + kay).clamp(0.5, _en + 31.5);
        _doku[i * 2 + 1] = y.clamp(0.5, derin - 0.5);
        _renk[i] = (sol << 24) | 0xFFFFFF;
        i++;
      }
    }
    final v = Vertices.raw(
      VertexMode.triangles,
      _konum,
      textureCoordinates: _doku,
      colors: _renk,
      indices: _uc,
    );
    c.drawVertices(
      v,
      BlendMode.modulate,
      Paint()
        ..shader = ImageShader(
          im,
          TileMode.clamp,
          TileMode.clamp,
          _birim,
          filterQuality: FilterQuality.low,
        ),
    );
    v.dispose();
  }

  /// Kımıldayan bir şeyin (Sâye, sal) aksi: dalga iki kaymış kuşak
  /// takımıyla kırılır. [ciz] dünya koordinatında çizer.
  static void canli(
    Canvas c,
    Rect alan,
    double t,
    void Function(Canvas c) ciz,
  ) {
    final boy = math.min(derin, alan.height);
    for (var k = 0; k < 2; k++) {
      final kusak = Path();
      var y = 0.0;
      for (var i = 0; y < boy; i++) {
        final h = 2.2 + y * 0.05;
        if (i % 2 == k) {
          kusak.addRect(
            Rect.fromLTWH(alan.left, alan.top + y, alan.width, h + 0.2),
          );
        }
        y += h;
      }
      c.save();
      c.clipPath(kusak, doAntiAlias: false);
      c.translate(math.sin(t * 1.8 + k * 2.4) * 1.8, alan.top);
      c.scale(1, -kisalma);
      c.translate(0, -alan.top);
      ciz(c);
      c.restore();
    }
  }
}
