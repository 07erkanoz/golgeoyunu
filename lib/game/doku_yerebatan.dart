import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'level.dart';

// Yerebatan'ın dekoru, gerçek sarnıca bakılarak: yuvarlak ve sade mermer
// sütunlar, yapraklı başlıklar, aralarında tuğla tonozlar. Işık dipten
// vurur; tonozlar kızıl parlar, sıralar derinliğe gider ve durgun su
// hepsini ayna gibi yansıtır. Oyma yalnız Ağlayan Sütun'da vardır.

const _kara = Color(0xFF120805);

Paint _cizgi(Color r, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..color = r;

/// Işığın rengi ile gölgesi: 0 kapkara, 1 tam ışık.
Color _ton(Color r, double k) => Color.lerp(_kara, r, k.clamp(0.0, 1.0))!;

// --------------------------------------------------------------- sütun

/// Yuvarlak mermer gövde: yanları gölgeli, dibi ışıklı, yüzü yıpranmış.
/// [guc] genel parlaklık, [dipIsik] dipten vuran lambanın gücü.
void _govde(
  Canvas c,
  Rect g,
  double guc, {
  double dipIsik = 1,
  int tohum = 1,
  bool lekeli = true,
}) {
  c.drawRect(
    g,
    Paint()
      ..shader = ui.Gradient.linear(
        g.centerLeft,
        g.centerRight,
        [
          _ton(const Color(0xFF8A5C3C), guc * 0.34),
          _ton(const Color(0xFFC09468), guc * 0.86),
          _ton(const Color(0xFFD8B084), guc),
          _ton(const Color(0xFF9A6C48), guc * 0.66),
          _ton(const Color(0xFF5A3420), guc * 0.24),
        ],
        const [0, 0.22, 0.40, 0.70, 1],
      ),
  );
  if (lekeli) {
    // Damarlar ve lekeler: mermer düz boya gibi durmasın.
    final rnd = math.Random(tohum);
    final koyu = Paint()
      ..color = const Color(0xFF2A140A).withValues(alpha: 0.20);
    final acik = Paint()
      ..color = const Color(0xFFFFE2B8).withValues(alpha: 0.10 * guc);
    final n = (g.height * g.width / 210).round().clamp(4, 90);
    for (var i = 0; i < n; i++) {
      final w = g.width * (0.10 + rnd.nextDouble() * 0.26);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(
            g.left + w / 2 + rnd.nextDouble() * (g.width - w),
            g.top + rnd.nextDouble() * g.height,
          ),
          width: w,
          height: w * (0.5 + rnd.nextDouble() * 1.7),
        ),
        i.isEven ? koyu : acik,
      );
    }
  }
  // Yukarı çıktıkça ışık söner.
  c.drawRect(
    g,
    Paint()
      ..shader = ui.Gradient.linear(
        g.topCenter,
        g.bottomCenter,
        [
          const Color(0xFF1A0B06).withValues(alpha: 0.46),
          const Color(0xFF1A0B06).withValues(alpha: 0.24),
          const Color(0x001A0B06),
        ],
        const [0, 0.5, 1],
      ),
  );
  // Dipteki lamba.
  final boy = math.min(g.height, g.width * 6);
  c.drawRect(
    Rect.fromLTRB(g.left, g.bottom - boy, g.right, g.bottom),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(g.center.dx, g.bottom - boy),
        g.bottomCenter,
        [
          const Color(0x00FFC878),
          const Color(0xFFFFC878).withValues(alpha: 0.46 * dipIsik * guc),
        ],
      ),
  );
}

/// Başlık: çan gövdesinde iki sıra yaprak, üstünde düz taş. Altı [y]'de
/// biten [b] boyunda; [g] sütunun yarı eni.
void _baslik(Canvas c, double cx, double ust, double g, double b, double guc) {
  final tas = b * 0.24;
  final can = Path()
    ..moveTo(cx - g * 1.55, ust + tas)
    ..quadraticBezierTo(cx - g * 1.02, ust + b * 0.52, cx - g * 0.98, ust + b)
    ..lineTo(cx + g * 0.98, ust + b)
    ..quadraticBezierTo(cx + g * 1.02, ust + b * 0.52, cx + g * 1.55, ust + tas)
    ..close();
  final en = Rect.fromLTRB(cx - g * 1.7, ust, cx + g * 1.7, ust + b);
  c.drawPath(
    can,
    Paint()
      ..shader = ui.Gradient.linear(
        en.centerLeft,
        en.centerRight,
        [
          _ton(const Color(0xFF8A5A3A), guc * 0.36),
          _ton(const Color(0xFFC8986A), guc * 0.72),
          _ton(const Color(0xFF6A4028), guc * 0.30),
        ],
        const [0, 0.42, 1],
      ),
  );
  // Yapraklar: dolgun, kıvrık uçlu; alttan ışık alır.
  void yaprak(double x, double dip, double w, double h, double k) {
    final p = Path()
      ..moveTo(x - w * 0.42, dip)
      ..cubicTo(x - w * 0.62, dip - h * 0.5, x - w * 0.5, dip - h, x, dip - h)
      ..cubicTo(
        x + w * 0.5,
        dip - h,
        x + w * 0.62,
        dip - h * 0.5,
        x + w * 0.42,
        dip,
      )
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(Offset(x, dip - h), Offset(x, dip), [
          _ton(const Color(0xFFD8AA78), guc * k),
          _ton(const Color(0xFF7A4C30), guc * k * 0.6),
        ]),
    );
    c.drawPath(
      p,
      _cizgi(_kara.withValues(alpha: 0.42), math.max(0.5, g * 0.05)),
    );
  }

  final h = b - tas;
  for (final (d, k) in const [
    (-1.02, 0.44),
    (-0.34, 0.74),
    (0.36, 0.64),
    (1.0, 0.32),
  ]) {
    yaprak(cx + g * d, ust + b * 0.76, g * 0.66, h * 0.62, k);
  }
  for (final (d, k) in const [(-0.68, 0.58), (0.0, 0.86), (0.68, 0.46)]) {
    yaprak(cx + g * d, ust + b, g * 0.66, h * 0.52, k);
  }
  // Üst taş.
  final t = Rect.fromLTRB(cx - g * 1.66, ust, cx + g * 1.66, ust + tas);
  c.drawRect(
    t,
    Paint()
      ..shader = ui.Gradient.linear(
        t.centerLeft,
        t.centerRight,
        [
          _ton(const Color(0xFF9A6A46), guc * 0.42),
          _ton(const Color(0xFFC8986A), guc * 0.66),
          _ton(const Color(0xFF5A3420), guc * 0.28),
        ],
        const [0, 0.4, 1],
      ),
  );
  c.drawLine(
    t.bottomLeft,
    t.bottomRight,
    _cizgi(_ton(const Color(0xFFF0C08A), guc * 0.7), math.max(0.6, g * 0.07)),
  );
}

/// Kaide: yuvarlak yastık ile kare taş.
void _kaide(Canvas c, double cx, double dip, double g, double b, double guc) {
  final t = Rect.fromLTRB(cx - g * 1.55, dip - b * 0.5, cx + g * 1.55, dip);
  final boya = Paint()
    ..shader = ui.Gradient.linear(
      t.centerLeft,
      t.centerRight,
      [
        _ton(const Color(0xFF9A6A46), guc * 0.5),
        _ton(const Color(0xFFE8BC88), guc),
        _ton(const Color(0xFF5A3420), guc * 0.32),
      ],
      const [0, 0.38, 1],
    );
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - g * 1.24, dip - b, cx + g * 1.24, dip - b * 0.42),
      Radius.circular(b * 0.28),
    ),
    boya,
  );
  c.drawRect(t, boya);
  c.drawLine(t.topLeft, t.topRight, _cizgi(_kara.withValues(alpha: 0.4), 0.8));
}

/// Demir çember: çatlayan sütunları tutar.
void _cember(Canvas c, double cx, double y, double g, double guc) {
  c.drawRect(
    Rect.fromLTRB(cx - g - 0.8, y - 2, cx + g + 0.8, y + 2),
    Paint()..color = _ton(const Color(0xFF4A2A1A), 0.7),
  );
  c.drawLine(
    Offset(cx - g * 0.7, y - 1.2),
    Offset(cx + g * 0.3, y - 1.2),
    _cizgi(_ton(const Color(0xFFD89A60), guc * 0.7), 0.8),
  );
}

// ---------------------------------------------------------------- tonoz

/// Tuğla örgüsü: [alan] içinde, sıraları kemer eğrisine paralel gider.
void _tugla(
  Canvas c,
  Path alan,
  Offset m,
  double r0,
  double r1,
  double adim,
  Color renk,
) {
  c.save();
  c.clipPath(alan);
  final p = _cizgi(renk, 0.8);
  for (var r = r0; r < r1; r += adim) {
    c.drawArc(
      Rect.fromCircle(center: m, radius: r),
      math.pi,
      math.pi,
      false,
      p,
    );
  }
  c.restore();
}

// ------------------------------------------------------------------ bez

/// Sütun sıraları: üç derinlik, en uzağı en parlak. Ekran koordinatında;
/// [camX] sıraların kayması.
void paintSarnicPerdesi(
  Canvas c,
  Rect rect,
  double w,
  double h,
  double camX,
  double t, {
  bool sade = false,
}) {
  c.drawRect(rect, Paint()..color = const Color(0xFF1C0C07));
  // En uzaktaki parıltı.
  final ufuk = h * 0.70;
  c.drawRect(
    Rect.fromLTRB(rect.left, h * 0.20, rect.right, rect.bottom),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, h * 0.20),
        Offset(0, h),
        const [
          Color(0xFF4A1C0E),
          Color(0xFFB4562A),
          Color(0xFFE09A52),
          Color(0xFF8A4426),
          Color(0xFF1C0D09),
        ],
        const [0, 0.38, 0.62, 0.74, 1],
      ),
  );
  for (var kat = 0; kat < 3; kat++) {
    final (yay, dip) = _sira(c, kat, w, h, camX);
    // Sıraların arasına çöken ılık pus.
    if (kat < 2) {
      c.drawRect(
        Rect.fromLTRB(rect.left, yay, rect.right, h),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, yay),
            Offset(0, h),
            [
              const Color(0x00D07838),
              const Color(0xFFD88440).withValues(alpha: 0.20 - kat * 0.05),
              const Color(0x00401C10),
            ],
            [0, (dip - yay) / (h - yay), 1],
          ),
      );
    }
  }
  // Su: durgun ayna; üstünde yeşile çalan ışık ve ince kırıklar.
  c.drawRect(
    Rect.fromLTRB(rect.left, ufuk, rect.right, rect.bottom),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, ufuk),
        Offset(0, h),
        const [Color(0x332E6A54), Color(0x662A5E4C), Color(0xB3102A24)],
        const [0, 0.35, 1],
      ),
  );
  _los(c, rect, w, h, ufuk, camX, t, sade: sade);
  if (sade) return;
  final kirik = _cizgi(const Color(0x33FFCB90), 1.1);
  for (var i = 0; i < 18; i++) {
    final x =
        (i * 173.0 - camX * 0.3 + 6 * math.sin(t * 0.5 + i)) % (w + 120) - 60;
    final y = ufuk + 8 + (i * 41 % 70) / 70 * (h - ufuk);
    c.drawLine(Offset(x, y), Offset(x + 14 + i % 5 * 8, y), kirik);
  }
}

/// Sarnıcın loşluğu: tonozlar karanlıkta kaybolur, ışık yalnız arada bir
/// yanan kandillerin çevresinde birikir, suyun üstünde soğuk bir pus gezer.
void _los(
  Canvas c,
  Rect rect,
  double w,
  double h,
  double ufuk,
  double camX,
  double t, {
  required bool sade,
}) {
  // Kandiller arası: ışık öbeklerinin ortası [kx], araları karanlık.
  const ara = 560.0;
  final off = camX * 0.17;
  final x0 = -(off % ara);
  c.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(x0, 0),
        Offset(x0 + ara, 0),
        const [
          Color(0xA6070A0C),
          Color(0x78080A0B),
          Color(0x0A0A0807),
          Color(0x0A0A0807),
          Color(0x78080A0B),
          Color(0xA6070A0C),
        ],
        const [0, 0.22, 0.43, 0.57, 0.78, 1],
        TileMode.repeated,
      ),
  );
  // Yukarısı: kemerlerin üstü görünmez olur.
  c.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, h * 0.02),
        Offset(0, h),
        const [
          Color(0xDC050607),
          Color(0x8C070809),
          Color(0x20080808),
          Color(0x18060A0A),
          Color(0x80040A0A),
        ],
        const [0, 0.26, 0.52, 0.70, 1],
      ),
  );
  // Kandiller: suyun kıyısında küçük alev, suda uzayan aksi.
  for (var i = -1; x0 + i * ara < w + ara; i++) {
    final x = x0 + (i + 0.5) * ara;
    final no = ((off / ara).floor() + i).toDouble();
    final f =
        0.86 +
        0.10 * math.sin(t * 7.3 + no * 2.1) +
        0.06 * math.sin(t * 12.7 + no);
    final m = Offset(x, ufuk - h * 0.10);
    final r = h * 0.24;
    c.drawCircle(
      m,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          m,
          r,
          [
            const Color(0xFFFFB45C).withValues(alpha: 0.62 * f),
            const Color(0xFFE07A34).withValues(alpha: 0.24 * f),
            const Color(0x00C05A20),
          ],
          const [0, 0.38, 1],
        ),
    );
    c.drawOval(
      Rect.fromCenter(center: m, width: 4.6, height: 11 * f),
      Paint()..color = const Color(0xFFFFE9B8),
    );
    final su = Rect.fromLTRB(x - 9, ufuk + 3, x + 9, ufuk + h * 0.15);
    c.drawOval(
      su,
      Paint()
        ..shader = ui.Gradient.linear(su.topCenter, su.bottomCenter, [
          const Color(0xFFFFC070).withValues(alpha: 0.34 * f),
          const Color(0x00FFC070),
        ]),
    );
  }
  if (sade) return;
  // Pus: suyun üstünde ağır ağır sürünen soğuk şeritler.
  for (var i = 0; i < 5; i++) {
    final gen = w * (0.42 + 0.10 * (i % 3));
    final x =
        (i * 397.0 + t * (5 + i % 3 * 3) - camX * (0.12 + 0.05 * (i % 3))) %
            (w + gen * 2) -
        gen;
    final y = ufuk - h * (0.015 + 0.035 * (i % 3)) + 5 * math.sin(t * 0.3 + i);
    c.save();
    c.translate(x, y);
    c.scale(1, 0.13);
    c.drawCircle(
      Offset.zero,
      gen,
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, gen, [
          const Color(0xFF7FA89C).withValues(alpha: 0.22),
          const Color(0x007FA89C),
        ]),
    );
    c.restore();
  }
}

/// Tuvalin bir birimi ekranda kaç piksel (yirmide bire yuvarlanmış).
double _ekranOlcegi(Canvas c) {
  final m = c.getTransform();
  final e = math.sqrt(m[0] * m[0] + m[1] * m[1]);
  final v = PlatformDispatcher.instance.views;
  final d = v.isEmpty ? 1.0 : v.first.devicePixelRatio;
  return ((e * d).clamp(0.5, 3.0) * 20).round() / 20;
}

final _gozler = <(int, int, int, int, int), ui.Image>{};

/// Bir gözün resmi. Pencere boyu değişince eskiler atılır.
ui.Image _gozResmi(
  (int, int, int, int, int) ad,
  Rect yer,
  double olcek,
  void Function(Canvas c) ciz,
) {
  final eski = _gozler.remove(ad);
  if (eski != null) return _gozler[ad] = eski;
  while (_gozler.length >= 6) {
    _gozler.remove(_gozler.keys.first)!.dispose();
  }
  final rec = PictureRecorder();
  final c = Canvas(rec);
  c.scale(olcek);
  c.translate(-yer.left, -yer.top);
  ciz(c);
  final p = rec.endRecording();
  final im = p.toImageSync(
    (yer.width * olcek).ceil(),
    (yer.height * olcek).ceil(),
  );
  p.dispose();
  return _gozler[ad] = im;
}

/// [kat]. sütun sırasını çizer; kemerin oturduğu ve suya değdiği yer.
(double, double) _sira(Canvas c, int kat, double w, double h, double camX) {
  final ara = const [74.0, 134.0, 236.0][kat];
  final yay = h * const [0.50, 0.40, 0.265][kat];
  final dip = h * 0.70 + h * const [0.0, 0.026, 0.075][kat];
  final off = camX * const [0.08, 0.17, 0.30][kat];
  // Tuğlalı kemer çok parçalıdır; her karede yeniden çizilince (bir de suda)
  // Skia'da kare 40 ms uzuyordu. Göz bir kez resme alınır, resmi basılır.
  final ust = math.max(-300.0, math.min(0.0, dip - 600));
  final pay = ara * 0.3;
  final yer = Rect.fromLTRB(-pay, ust, ara + pay, h + 2);
  final olcek = _ekranOlcegi(c);
  final resim = _gozResmi(
    (kat, yay.round(), dip.round(), h.round(), (olcek * 20).round()),
    yer,
    olcek,
    (c) => _goz(c, kat, ara, yay, dip, h),
  );
  final kaynak = Rect.fromLTWH(
    0,
    0,
    resim.width.toDouble(),
    resim.height.toDouble(),
  );
  // Resmin tam piksele yuvarlanmış boyu.
  final boy = Size(resim.width / olcek, resim.height / olcek);
  final boya = Paint()..filterQuality = FilterQuality.low;
  final ilk = (off / ara).floor() - 1;
  for (var i = ilk; i * ara - off < w + ara; i++) {
    c.drawImageRect(
      resim,
      kaynak,
      Offset(i * ara - off + yer.left, yer.top) & boy,
      boya,
    );
  }
  return (yay, dip);
}

/// Sütun sıralarının oyundaki suya düşen aksi. [alan] suyun, [gorunen]
/// ekranın dünyadaki yeri; [w], [h] ekranın boyu.
void paintSarnicYansima(
  Canvas c,
  Rect alan,
  Rect gorunen,
  double w,
  double h,
  double camX,
) {
  const kisa = 0.42;
  final z = gorunen.width / w;
  c.save();
  c.clipRect(alan);
  for (var kat = 0; kat < 3; kat++) {
    final dip = h * (0.70 + const [0.0, 0.026, 0.075][kat]);
    c.save();
    c.translate(gorunen.left, alan.top);
    c.scale(z, -z * kisa);
    c.translate(0, -dip);
    _sira(c, kat, w, h, camX);
    c.restore();
  }
  c.restore();
}

/// Bir göz: solunda sütun, üstünde tuğla kemer; altında kendi yansıması.
void _goz(Canvas c, int kat, double ara, double yay, double dip, double h) {
  void ust(Canvas c) {
    final g = ara * const [0.085, 0.085, 0.083][kat];
    final guc = const [1.0, 0.95, 0.80][kat];
    final r = ara / 2 - g * 0.9;
    final m = Offset(ara / 2, yay);
    // Kemerin üstündeki duvar: tuğla, alttan kızıl ışık alır.
    final duvar = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTRB(-0.4, -300, ara + 0.4, yay))
      ..addArc(Rect.fromCircle(center: m, radius: r), math.pi, math.pi);
    c.drawPath(
      duvar,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, yay),
          Offset(0, yay - ara * 1.25),
          [
            _ton(const Color(0xFFF07838), const [0.96, 0.84, 0.62][kat]),
            _ton(const Color(0xFFC84E26), const [0.72, 0.58, 0.40][kat]),
            _ton(const Color(0xFF8A301A), const [0.50, 0.36, 0.22][kat]),
          ],
          const [0, 0.42, 1],
        ),
    );
    if (kat > 0) {
      _tugla(
        c,
        duvar,
        m,
        r + ara * 0.09,
        ara * 1.3,
        const [6.0, 5.0, 7.0][kat],
        _kara.withValues(alpha: const [0.0, 0.16, 0.20][kat]),
      );
    }
    // Kemerin kalınlığı: iç yüzü parlak, dış sırası tuğla dişli.
    final kal = ara * 0.055;
    c.drawArc(
      Rect.fromCircle(center: m, radius: r + kal / 2),
      math.pi,
      math.pi,
      false,
      _cizgi(_ton(const Color(0xFFE88A4C), const [1.0, 0.88, 0.66][kat]), kal),
    );
    if (kat > 0) {
      final n = const [0, 14, 20][kat];
      final d = _cizgi(_kara.withValues(alpha: 0.34), 0.9);
      for (var i = 1; i < n; i++) {
        final a = math.pi + math.pi * i / n;
        final u = Offset(math.cos(a), math.sin(a));
        c.drawLine(m + u * r, m + u * (r + kal), d);
      }
    }
    c.drawArc(
      Rect.fromCircle(center: m, radius: r),
      math.pi,
      math.pi,
      false,
      _cizgi(
        _ton(const Color(0xFFFFC080), const [1.0, 0.95, 0.80][kat]),
        const [0.8, 1.1, 1.6][kat],
      ),
    );
    // Demir gergi.
    if (kat > 0) {
      c.drawLine(
        Offset(0, yay + 1),
        Offset(ara, yay + 1),
        _cizgi(_kara.withValues(alpha: 0.62), const [0.0, 1.0, 1.4][kat]),
      );
    }
    // Sütun: yarısı bu gözde, yarısı öncekinde kalır.
    final b = g * 2.5, kb = g * 1.1;
    _govde(
      c,
      Rect.fromLTRB(-g, yay + b - 1, g, dip - kb + 1),
      guc,

      tohum: 11 + kat,
      lekeli: kat > 1,
    );
    if (kat > 1) _cember(c, 0, yay + (dip - yay) * 0.56, g, guc);
    _baslik(c, 0, yay - g * 0.2, g, b, guc * 0.92);
    _kaide(c, 0, dip, g, kb, guc);
  }

  ust(c);
  // Yansıma: aynı resim ters, suyun dibine doğru kararır.
  final su = Rect.fromLTRB(-ara * 0.5, dip, ara * 1.5, h + 60);
  c.save();
  c.clipRect(su);
  c.translate(0, dip * 2);
  c.scale(1, -0.96);
  c.translate(0, dip * 0.0417);
  ust(c);
  c.restore();
}

// ------------------------------------------------------------------ taş

/// Taş karo: iri, sade kesme taş; üst kenarı ışık alır.
void paintSarnicTas(Canvas c, Level lv, int cc, int r, double x, double y) {
  final ust = r > 0 && !lv.solid(cc, r - 1);
  final alt = r + 1 < lv.height && !lv.solid(cc, r + 1);
  var derin = 0;
  while (derin < 6 && r - derin - 1 >= 0 && lv.solid(cc, r - derin - 1)) {
    derin++;
  }
  final k = 1 - (derin / 5).clamp(0.0, 1.0);
  c.drawRect(
    Rect.fromLTWH(x - 0.5, y - 0.5, kTile + 1, kTile + 1),
    Paint()
      ..color = Color.lerp(
        const Color(0xFF0E0705),
        const Color(0xFF3A2015),
        k * 0.9,
      )!,
  );
  if (derin < 5) {
    // Bloklar iki kare enli, bir kare boylu; her sıra kaymış.
    final kay = r.isEven ? 0 : 1;
    final ilk = (cc + kay).isEven;
    final rnd = math.Random(((cc + kay) ~/ 2) * 97 + r * 31);
    c.drawRect(
      Rect.fromLTWH(x - 0.5, y, kTile + 1, kTile),
      Paint()
        ..color = (rnd.nextBool() ? const Color(0xFFB87848) : _kara).withValues(
          alpha: (0.03 + rnd.nextDouble() * 0.09) * k,
        ),
    );
    final derz = _cizgi(_kara.withValues(alpha: 0.62), 1.6);
    final isik = _cizgi(const Color(0xFFE09A5C).withValues(alpha: 0.13 * k), 1);
    if (!ust) {
      c.drawLine(Offset(x, y), Offset(x + kTile, y), derz);
      c.drawLine(Offset(x, y + 1.5), Offset(x + kTile, y + 1.5), isik);
    }
    if (ilk) {
      c.drawLine(Offset(x, y), Offset(x, y + kTile), derz);
      c.drawLine(Offset(x + 1.5, y + 1), Offset(x + 1.5, y + kTile - 1), isik);
    }
  }
  for (final s in const [-1, 1]) {
    if (lv.solid(cc + s, r)) continue;
    final ex = s < 0 ? x + 0.7 : x + kTile - 0.7;
    c.drawLine(
      Offset(ex, y + (ust ? 4 : 0)),
      Offset(ex, y + kTile),
      _cizgi(const Color(0xFFD08A50).withValues(alpha: 0.16 + 0.24 * k), 1.4),
    );
  }
  if (alt) {
    c.drawLine(
      Offset(x, y + kTile - 0.7),
      Offset(x + kTile, y + kTile - 0.7),
      _cizgi(const Color(0xFFE08A4C).withValues(alpha: 0.42), 1.5),
    );
  }
  if (!ust) return;
  _dudak(
    c,
    Rect.fromLTRB(
      x - (lv.solid(cc - 1, r) ? 0.5 : 2),
      y - 0.8,
      x + kTile + (lv.solid(cc + 1, r) ? 0.5 : 2),
      y + 7,
    ),
  );
}

/// Basılan taşın ışık alan üstü.
void _dudak(Canvas c, Rect d) {
  c.drawRect(
    d,
    Paint()
      ..shader = ui.Gradient.linear(
        d.topLeft,
        d.bottomLeft,
        const [Color(0xFFD89A62), Color(0xFF8A5432), Color(0xFF4A2818)],
        const [0, 0.4, 1],
      ),
  );
  c.drawRect(
    Rect.fromLTRB(d.left, d.top, d.right, d.top + 1.8),
    Paint()..color = const Color(0xFFFFCF94).withValues(alpha: 0.85),
  );
  c.drawLine(
    Offset(d.left, d.bottom + 0.6),
    Offset(d.right, d.bottom + 0.6),
    _cizgi(_kara.withValues(alpha: 0.8), 1.4),
  );
}

// ------------------------------------------------------- oyunun sütunları

/// Tavandan zemine sütun. Arkadakiler kemerleri taşır; öndekilerin
/// arkasına Sâye saklanır: daha kalın, kenarları ışıklıdır.
void paintSarnicSutun(
  Canvas c,
  double cx,
  double ust,
  double dip, {
  bool arka = false,
  bool aglayan = false,
}) {
  final g = arka ? 11.0 : 15.0;
  final guc = arka ? 0.44 : 0.58;
  final b = arka ? 26.0 : 36.0, kb = arka ? 12.0 : 15.0;
  _govde(
    c,
    Rect.fromLTRB(cx - g, ust + b - 1, cx + g, dip - kb + 1),
    guc,
    tohum: cx.round(),
  );
  if (aglayan) {
    _gozyasi(c, cx, ust + b + 4, dip - kb - 4, g);
  } else if (arka) {
    _cember(c, cx, ust + (dip - ust) * 0.48, g, guc);
  } else {
    for (var y = ust + b + 40; y < dip - kb - 20; y += 118) {
      c.drawRect(
        Rect.fromLTRB(cx - g, y - 1, cx + g, y + 1),
        Paint()..color = _kara.withValues(alpha: 0.55),
      );
      c.drawLine(
        Offset(cx - g * 0.9, y + 1.8),
        Offset(cx + g * 0.5, y + 1.8),
        _cizgi(const Color(0xFFFFD09A).withValues(alpha: 0.36), 1.2),
      );
    }
    c.drawLine(
      Offset(cx - g + 0.8, ust + b),
      Offset(cx - g + 0.8, dip - kb),
      _cizgi(const Color(0xFFFFC488).withValues(alpha: 0.46), 1.5),
    );
  }
  _baslik(c, cx, ust, g, b, guc);
  _kaide(c, cx, dip, g, kb, guc);
}

/// Ağlayan Sütun'un kabartması: üst üste binen, ortası gözlü damlalar.
void _gozyasi(Canvas c, double cx, double ust, double dip, double g) {
  c.save();
  c.clipRect(Rect.fromLTRB(cx - g, ust, cx + g, dip));
  var sira = 0;
  for (var y = ust; y < dip + 20; y += 19, sira++) {
    for (var i = -1; i <= 1; i++) {
      final dx = (i + (sira.isEven ? 0.0 : 0.5)) * g * 1.02;
      // Yuvarlak gövdede kenara giden damla daralır ve kararır.
      final u = (dx / g).clamp(-1.0, 1.0);
      final en = g * 0.44 * math.sqrt(math.max(0.08, 1 - u * u * 0.8));
      final m = Offset(cx + dx * 0.94, y);
      final k = (0.62 - (u + 0.2).abs() * 0.34).clamp(0.12, 0.62);
      final damla = Path()
        ..moveTo(m.dx, m.dy - 13)
        ..cubicTo(
          m.dx + en * 1.5,
          m.dy - 2,
          m.dx + en,
          m.dy + 9,
          m.dx,
          m.dy + 9,
        )
        ..cubicTo(
          m.dx - en,
          m.dy + 9,
          m.dx - en * 1.5,
          m.dy - 2,
          m.dx,
          m.dy - 13,
        )
        ..close();
      c.drawPath(damla, _cizgi(_kara.withValues(alpha: 0.5 * k + 0.12), 2));
      c.drawPath(
        damla.shift(const Offset(-0.7, -0.7)),
        _cizgi(const Color(0xFFFFD09A).withValues(alpha: 0.5 * k), 0.9),
      );
      c.drawOval(
        Rect.fromCenter(center: m.translate(0, 3), width: en * 0.8, height: 5),
        Paint()..color = _kara.withValues(alpha: 0.6 * k + 0.1),
      );
    }
  }
  c.restore();
}

/// Tavan kemeri: tuğla sıralı, iç yüzü dipten gelen ışıkla kızıl.
void paintSarnicKemer(Canvas c, double x, double ara, double tavan) {
  final alt = Path()
    ..moveTo(x, tavan + 64)
    ..quadraticBezierTo(x + ara / 2, tavan - 24, x + ara, tavan + 64);
  c.drawPath(
    Path.from(alt)
      ..lineTo(x + ara, tavan - 1)
      ..lineTo(x, tavan - 1)
      ..close(),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, tavan),
        Offset(0, tavan + 64),
        const [Color(0xFF120806), Color(0xFF43200F)],
      ),
  );
  Offset nokta(double t, double d) {
    final ax = x + ara * t;
    final ay =
        (1 - t) * (1 - t) * (tavan + 64) +
        2 * (1 - t) * t * (tavan - 24) +
        t * t * (tavan + 64);
    final e = Offset(ara, 176 * (2 * t - 1));
    final n = Offset(e.dy, -e.dx) / e.distance;
    return Offset(ax, ay) + n * d;
  }

  final bant = Path()..moveTo(nokta(0, 6).dx, nokta(0, 6).dy);
  for (var i = 1; i <= 24; i++) {
    final p = nokta(i / 24, 6);
    bant.lineTo(p.dx, p.dy);
  }
  c.save();
  c.clipRect(Rect.fromLTRB(x, tavan - 1, x + ara, tavan + 70));
  c.drawPath(bant, _cizgi(const Color(0xFF6E3A20), 12));
  final derz = _cizgi(_kara.withValues(alpha: 0.55), 1.1);
  for (var i = 0; i <= 26; i++) {
    c.drawLine(nokta(i / 26, 0), nokta(i / 26, 12), derz);
  }
  c.drawPath(alt, _cizgi(const Color(0xFFE09A5C).withValues(alpha: 0.5), 1.6));
  c.restore();
}

// ---------------------------------------------------------------- köprü

/// Taş köprünün döşemesi: sade plaka, iki karede bir derz.
void paintSarnicDoseme(Canvas c, Rect r, int sutun) {
  c.drawRect(
    r,
    Paint()
      ..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [
        Color(0xFF5A3420),
        Color(0xFF28140C),
      ]),
  );
  _dudak(c, Rect.fromLTRB(r.left, r.top - 0.8, r.right, r.top + 5.5));
  if (sutun.isEven) {
    c.drawLine(
      Offset(r.left + 0.5, r.top + 1),
      Offset(r.left + 0.5, r.bottom),
      _cizgi(_kara.withValues(alpha: 0.7), 1.4),
    );
  }
  c.drawLine(
    r.bottomLeft,
    r.bottomRight,
    _cizgi(_kara.withValues(alpha: 0.6), 1.2),
  );
}

/// Köprü ayağı: suya inen sade kesme taş.
void paintSarnicAyak(Canvas c, double x, double ust, double dip) {
  final r = Rect.fromLTRB(x - 7, ust, x + 7, dip);
  _govde(c, r, 0.40, tohum: x.round());
  final derz = _cizgi(_kara.withValues(alpha: 0.5), 1.1);
  for (var y = ust + 22; y < dip - 6; y += 22) {
    c.drawLine(Offset(x - 7, y), Offset(x + 7, y), derz);
  }
}

/// Kameranın önünden geçen iri sütun: karanlıkta, yalnız kenarı ışıklı.
/// Ekranın dibi y=0'da.
void paintSarnicOnSutun(Canvas c, double w, double boy, int tur) {
  final g = Rect.fromLTRB(-w / 2, -boy, w / 2, 0);
  c.drawRect(
    g,
    Paint()
      ..shader = ui.Gradient.linear(
        g.centerLeft,
        g.centerRight,
        const [
          Color(0xFF3E2114),
          Color(0xFF24110A),
          Color(0xFF100704),
          Color(0xFF0A0403),
        ],
        const [0, 0.22, 0.6, 1],
      ),
  );
  final cy = -boy * (0.42 + tur * 0.09);
  c.drawRect(
    Rect.fromLTRB(-w / 2 - 2, cy - 5, w / 2 + 2, cy + 5),
    Paint()..color = const Color(0xFF140A06),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(-w / 2 - 10, -46, w / 2 + 10, -20),
      const Radius.circular(12),
    ),
    Paint()..color = const Color(0xFF1C0E08),
  );
  c.drawRect(
    Rect.fromLTRB(-w / 2 - 18, -24, w / 2 + 18, 4),
    Paint()..color = const Color(0xFF160A06),
  );
}

// --------------------------------------------------------------- Medusa

/// Sütun altındaki Medusa başı (harita 'D'): iri taş blok, yan ya da ters
/// durur; yılan saçları kabartma, yeşil ışık alttan vurur.
void paintSarnicMedusa(Canvas c, Offset o, double rot) {
  c.save();
  c.translate(o.dx, o.dy);
  c.drawCircle(
    Offset.zero,
    64,
    Paint()
      ..shader = ui.Gradient.radial(Offset.zero, 64, const [
        Color(0x5940C090),
        Color(0x0040C090),
      ]),
  );
  c.rotate(rot);
  c.scale(1.22);
  const acik = Color(0xFFB8BC94),
      orta = Color(0xFF6E7A5C),
      koyu = Color(0xFF26301F);
  // Saç kütlesi: başın çevresinde kıvrım kıvrım.
  final kutle = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-33, -31, 33, 27),
        const Radius.circular(17),
      ),
    );
  c.drawPath(
    kutle,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-30, -26),
        const Offset(30, 26),
        const [orta, Color(0xFF465038), koyu],
        const [0, 0.5, 1],
      ),
  );
  for (var i = 0; i < 15; i++) {
    final a = math.pi * (0.86 + 1.28 * i / 14);
    final m = Offset(math.cos(a) * 25, math.sin(a) * 22 - 1);
    final r = 6.4 + (i % 3) * 0.9;
    c.drawCircle(
      m,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          m.translate(-2, -2),
          r * 1.3,
          const [acik, orta, koyu],
          const [0, 0.45, 1],
        ),
    );
    c.drawArc(
      Rect.fromCircle(center: m, radius: r * 0.52),
      a,
      4.4,
      false,
      _cizgi(koyu.withValues(alpha: 0.75), 1.1),
    );
  }
  // Yüz: dolgun, sakin.
  final yuz = Path()
    ..moveTo(-17, -10)
    ..cubicTo(-16, -21, 16, -21, 17, -10)
    ..cubicTo(19, 6, 12, 20, 0, 24)
    ..cubicTo(-12, 20, -19, 6, -17, -10)
    ..close();
  c.drawPath(
    yuz,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-17, -12),
        const Offset(18, 14),
        const [Color(0xFFCED0A8), Color(0xFF8E9874), Color(0xFF48543C)],
        const [0, 0.45, 1],
      ),
  );
  c.drawPath(yuz, _cizgi(koyu.withValues(alpha: 0.7), 1.2));
  final hat = _cizgi(koyu.withValues(alpha: 0.85), 1.3)
    ..strokeCap = StrokeCap.round;
  for (final s in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(s * 3.4, -6.4)
        ..quadraticBezierTo(s * 8, -10.4, s * 13, -6.6),
      hat,
    );
    // Göz: kapağı ağır, bakışı boş taş.
    c.drawPath(
      Path()
        ..moveTo(s * 4, -2)
        ..quadraticBezierTo(s * 8.4, -5.6, s * 12.6, -2)
        ..quadraticBezierTo(s * 8.4, 0.8, s * 4, -2)
        ..close(),
      Paint()..color = koyu.withValues(alpha: 0.62),
    );
    // Elmacık gölgesi.
    c.drawPath(
      Path()
        ..moveTo(s * 13.6, 2)
        ..quadraticBezierTo(s * 11, 10, s * 7, 14),
      _cizgi(koyu.withValues(alpha: 0.24), 2.4),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(-1.8, -6)
      ..lineTo(-2.8, 5.4)
      ..quadraticBezierTo(0, 8, 2.8, 5.4),
    hat,
  );
  c.drawPath(
    Path()
      ..moveTo(-5.6, 12.4)
      ..quadraticBezierTo(0, 10.6, 5.6, 12.4)
      ..quadraticBezierTo(0, 16.4, -5.6, 12.4)
      ..close(),
    Paint()..color = const Color(0xFF4C5840),
  );
  c.restore();
}
