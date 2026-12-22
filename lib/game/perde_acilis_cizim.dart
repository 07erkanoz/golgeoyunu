part of 'perde.dart';

// Açılış perdesinin çizimleri: yanan İstanbul, alevler, seyirci çocuklar,
// usta ve sarnıcın sütunları. Karagöz ile Hacivat gibi oymalı, boyalı deri.

const _aZemin = 330.0;

/// Deri boyası: üstten aşağı koyulaşan, ışığı geçiren kahve.
Paint _aDeri(double y0, double y1, double a, {Color? ust, Color? alt}) =>
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, y0), Offset(0, y1), [
        (ust ?? const Color(0xFF43200F)).withValues(alpha: a),
        (alt ?? const Color(0xFF1C0C06)).withValues(alpha: a),
      ]);

Paint _aOyma(double a, [double w = 0.9]) =>
    _stroke(Paint()..color = const Color(0xFFFFC27A).withValues(alpha: a), w);

/// Soğan değil, basık Osmanlı kubbesi: yarıçap [r], eteği [by].
Path _aKubbe(double x, double by, double r, [double boy = 0.86]) => Path()
  ..moveTo(x - r, by)
  ..cubicTo(
    x - r * 1.02,
    by - r * boy * 0.72,
    x - r * 0.52,
    by - r * boy * 1.18,
    x,
    by - r * boy * 1.2,
  )
  ..cubicTo(
    x + r * 0.52,
    by - r * boy * 1.18,
    x + r * 1.02,
    by - r * boy * 0.72,
    x + r,
    by,
  )
  ..close();

/// Alem: küreler ve hilal.
void _aAlem(Canvas c, Offset at, double s, double a) {
  final ink = _ink(a);
  c.drawLine(at, at.translate(0, -13 * s), _stroke(_ink(a), 1.4 * s));
  c.drawCircle(at.translate(0, -3 * s), 2.1 * s, ink);
  c.drawCircle(at.translate(0, -7 * s), 1.5 * s, ink);
  c.drawArc(
    Rect.fromCircle(center: at.translate(0, -15.5 * s), radius: 3.1 * s),
    -math.pi * 0.28,
    math.pi * 1.56,
    false,
    _stroke(_ink(a), 1.4 * s),
  );
}

/// Kurşun kubbe: dilimleri oyma, alevin vurduğu yan sıcak.
void _aKubbeCiz(Canvas c, double x, double by, double r, double a) {
  final p = _aKubbe(x, by, r);
  final tepe = by - r * 1.03;
  c.drawPath(p, _aDeri(tepe, by, a));
  c.save();
  c.clipPath(p);
  for (final k in const [-0.72, -0.42, -0.14, 0.14, 0.42, 0.72]) {
    c.drawPath(
      Path()
        ..moveTo(x + r * k, by)
        ..quadraticBezierTo(x + r * k * 1.02, by - r * 0.72, x, tepe),
      _aOyma(0.22 * a, 0.8),
    );
  }
  c.restore();
  c.drawPath(p, _aOyma(0.34 * a, 1));
}

/// Minare: petek, mukarnaslı şerefeler, kurşun külah.
void _aMinare(
  Canvas c,
  double x,
  double ust,
  double w,
  double a, {
  List<double> serefe = const [],
  double dip = _aZemin,
}) {
  final ink = _aDeri(ust, dip, a);
  c.drawPath(
    Path()
      ..moveTo(x - w * 1.7, dip)
      ..lineTo(x - w * 1.7, dip - 62)
      ..lineTo(x - w * 1.05, dip - 78)
      ..lineTo(x - w * 0.86, ust)
      ..lineTo(x + w * 0.86, ust)
      ..lineTo(x + w * 1.05, dip - 78)
      ..lineTo(x + w * 1.7, dip - 62)
      ..lineTo(x + w * 1.7, dip)
      ..close(),
    ink,
  );
  for (final k in const [-0.35, 0.35]) {
    c.drawLine(
      Offset(x + w * k, ust + 4),
      Offset(x + w * k, dip - 80),
      _aOyma(0.18 * a, 0.7),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(x - w * 1.2, ust + 1)
      ..quadraticBezierTo(x - w * 0.5, ust - 16, x, ust - 36)
      ..quadraticBezierTo(x + w * 0.5, ust - 16, x + w * 1.2, ust + 1)
      ..close(),
    ink,
  );
  _aAlem(c, Offset(x, ust - 35), 0.62, a);
  for (final y in serefe) {
    // Mukarnas: basamak basamak taşar.
    for (final (i, k) in const [1.15, 1.5, 1.95].indexed) {
      c.drawRect(
        Rect.fromLTRB(x - w * k, y + 8 - i * 3.0, x + w * k, y + 11 - i * 3.0),
        ink,
      );
    }
    c.drawRect(Rect.fromLTRB(x - w * 2.0, y - 5, x + w * 2.0, y + 3), ink);
    for (var i = 0; i < 5; i++) {
      final gx = x - w * 1.6 + i * w * 0.8;
      c.drawLine(Offset(gx, y - 3.4), Offset(gx, y + 1), _aOyma(0.5 * a, 1));
    }
  }
}

/// Kemerli oyma pencere.
void _aPencere(Canvas c, double x, double y, double w, double h, Paint p) =>
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x - w / 2, y, w, h),
        topLeft: Radius.circular(w / 2),
        topRight: Radius.circular(w / 2),
      ),
      p,
    );

/// Cumbalı ahşap ev: taşan kat, eli böğründeler, tahta kaplama, kiremit.
void _aEv(Canvas c, double l, double r, double top, double a) {
  final m = (l + r) / 2, w = r - l;
  final alt = _aDeri(
    top,
    _aZemin,
    a,
    ust: const Color(0xFF3A1B0D),
    alt: const Color(0xFF1A0B05),
  );
  // Alt kat, kapısı.
  c.drawRect(Rect.fromLTRB(l + 7, top + 34, r - 7, _aZemin), alt);
  _aPencere(c, m, _aZemin - 24, w * 0.2, 24, _ink(a));
  c.drawRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTWH(m - w * 0.1, _aZemin - 24, w * 0.2, 24),
      topLeft: Radius.circular(w * 0.1),
      topRight: Radius.circular(w * 0.1),
    ),
    _aOyma(0.4 * a),
  );
  // Cumbayı taşıyan payandalar.
  for (final s in const [-1.0, 1.0]) {
    final x = s < 0 ? l + 7 : r - 7;
    c.drawPath(
      Path()
        ..moveTo(x, top + 48)
        ..quadraticBezierTo(x + s * 1, top + 40, x + s * 8, top + 35)
        ..lineTo(x, top + 35)
        ..close(),
      _ink(a),
    );
  }
  // Üst kat: tahta kaplama.
  final kat = Rect.fromLTRB(l, top, r, top + 37);
  c.drawRect(
    kat,
    _aDeri(
      top,
      top + 37,
      a,
      ust: const Color(0xFF54290F),
      alt: const Color(0xFF2C1409),
    ),
  );
  for (var y = top + 5; y < top + 36; y += 5) {
    c.drawLine(Offset(l + 1, y), Offset(r - 1, y), _aOyma(0.13 * a, 0.7));
  }
  c.drawRect(Rect.fromLTRB(l - 2, top + 35, r + 2, top + 39), _ink(a));
  // Çatı: hafif sarkan saçak, kiremit sıraları, baca.
  c.drawRect(Rect.fromLTWH(m + w * 0.18, top - 30, 7, 20), _ink(a));
  c.drawRect(Rect.fromLTWH(m + w * 0.18 - 1.5, top - 32, 10, 3), _ink(a));
  final cati = Path()
    ..moveTo(l - 10, top + 4)
    ..quadraticBezierTo(l + w * 0.16, top - 6, m - w * 0.12, top - 23)
    ..lineTo(m + w * 0.12, top - 23)
    ..quadraticBezierTo(r - w * 0.16, top - 6, r + 10, top + 4)
    ..close();
  c.drawPath(
    cati,
    _aDeri(
      top - 23,
      top + 4,
      a,
      ust: const Color(0xFF6E2C14),
      alt: const Color(0xFF38150A),
    ),
  );
  c.save();
  c.clipPath(cati);
  for (var j = 0; j < 4; j++) {
    final y = top - 18 + j * 6.0;
    for (var x = l - 12 + (j.isOdd ? 3.0 : 0.0); x < r + 12; x += 6) {
      c.drawArc(
        Rect.fromLTWH(x, y, 6, 5),
        0,
        math.pi,
        false,
        _aOyma(0.2 * a, 0.7),
      );
    }
  }
  c.restore();
  c.drawPath(cati, _aOyma(0.3 * a));
}

/// Yanan İstanbul: sisin içinde uzak yamaç, arkada küçük cami, önde
/// Süleymaniye gibi basamaklı kubbeler, dört ince minare, ahşap evler.
/// Pencere ışıkları [_Acilis._windows]'ta.
void _aIstanbul(Canvas c, double time, double a) {
  if (a >= 0.999) {
    c.drawPicture(_sakli('istanbul', (c) => _aIstanbulCiz(c, 0, 1)));
    return;
  }
  _aIstanbulCiz(c, 0, a);
}

void _aIstanbulCiz(Canvas c, double time, double a) {
  c.save();
  c.translate(0, -28);
  _gSehir(c, 262, 0.20 * a, tohum: 3);
  c.restore();
  // Yamacın önüne kızıl sis.
  c.drawRect(
    const Rect.fromLTRB(-200, 200, 980, _aZemin),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 200),
        const Offset(0, _aZemin),
        [
          const Color(0x00E8793A),
          const Color(0xFFE8793A).withValues(alpha: 0.42 * a),
        ],
      ),
  );
  // Arkadaki cami.
  final far = a * 0.62;
  c.drawRect(
    const Rect.fromLTRB(566, 262, 684, _aZemin),
    _aDeri(262, _aZemin, far),
  );
  for (final x in const [586.0, 664.0]) {
    _aKubbeCiz(c, x, 264, 20, far);
  }
  c.drawRect(const Rect.fromLTRB(594, 244, 656, 266), _aDeri(236, 266, far));
  _aKubbeCiz(c, 625, 246, 34, far);
  _aAlem(c, const Offset(625, 211), 0.7, far);
  _aMinare(c, 552, 156, 3.6, far, serefe: const [200]);
  _aMinare(c, 698, 156, 3.6, far, serefe: const [200]);

  // Büyük cami: gövde, revak, yarım kubbeler, kasnak, ana kubbe.
  _aMinare(c, 190, 98, 5.2, a, serefe: const [150, 204]);
  _aMinare(c, 410, 98, 5.2, a, serefe: const [150, 204]);
  c.drawRect(
    const Rect.fromLTRB(212, 256, 388, _aZemin),
    _aDeri(250, _aZemin, a),
  );
  for (final x in const [226.0, 374.0]) {
    _aKubbeCiz(c, x, 258, 17, a);
    _aAlem(c, Offset(x, 240.5), 0.45, a);
  }
  for (final x in const [262.0, 338.0]) {
    _aKubbeCiz(c, x, 252, 28, a);
  }
  // Ağırlık kuleleri.
  for (final x in const [246.0, 354.0]) {
    c.drawRect(Rect.fromLTRB(x - 5, 204, x + 5, 254), _aDeri(200, 254, a));
    _aKubbeCiz(c, x, 205, 6.4, a);
  }
  c.drawRect(const Rect.fromLTRB(250, 206, 350, 234), _aDeri(196, 234, a));
  for (var i = 0; i < 9; i++) {
    _aPencere(
      c,
      260 + i * 10.0,
      212,
      5,
      12,
      Paint()..color = const Color(0xFFFFB65A).withValues(alpha: 0.5 * a),
    );
  }
  _aKubbeCiz(c, 300, 208, 55, a);
  _aAlem(c, const Offset(300, 151.5), 1, a);
  // Büyük kemerin oyması ve revak kemerleri.
  for (final (r, k) in const [(44.0, 0.42), (38.0, 0.2)]) {
    c.drawArc(
      Rect.fromCircle(center: const Offset(300, 276), radius: r),
      math.pi,
      math.pi,
      false,
      _aOyma(k * a, 1.1),
    );
  }
  c.drawRect(const Rect.fromLTRB(206, 288, 394, 292), _ink(a));
  for (var i = 0; i < 9; i++) {
    final x = 216 + i * 21.0;
    _aKubbeCiz(c, x, 290, 9, a);
    _aPencere(c, x, 299, 13, 31, _ink(a));
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x - 6.5, 299, 13, 31),
        topLeft: const Radius.circular(6.5),
        topRight: const Radius.circular(6.5),
      ),
      _aOyma(0.3 * a, 0.8),
    );
  }

  // Ahşap evler ve aralarda serviler.
  for (final (x, h) in const [
    (98.0, 66.0),
    (174.0, 78.0),
    (424.0, 84.0),
    (508.0, 62.0),
    (712.0, 72.0),
  ]) {
    _gServi(c, Offset(x, _aZemin), h, time, a, 0);
  }
  _aEv(c, -30, 12, 244, a);
  _aEv(c, 514, 550, 272, a);
  _aEv(c, 104, 164, 260, a);
  _aEv(c, 22, 90, 248, a);
  _aEv(c, 432, 502, 256, a);
  _aEv(c, 724, 800, 260, a);
  // Sokak: Kandilcilerin yürüdüğü taş yol.
  c.drawRect(
    const Rect.fromLTRB(-200, _aZemin - 1, 980, 420),
    _aDeri(
      _aZemin,
      400,
      a,
      ust: const Color(0xFF3C180B),
      alt: const Color(0xFF140805),
    ),
  );
  // Arnavut kaldırımı.
  for (var j = 0; j < 6; j++) {
    final w = 15.0 + j * 5, h = 5.0 + j * 2.4;
    final y = _aZemin + 3 + j * (4.0 + j * 1.9);
    for (var i = 0; i < 820 / w; i++) {
      final x = -20 + i * w + (j.isOdd ? w / 2 : 0);
      final g = 0.5 + 0.5 * math.sin(i * 12.9 + j * 4.7);
      c.drawArc(
        Rect.fromLTWH(x + 1, y, w - 2, h * 1.5),
        math.pi * 1.08,
        math.pi * 0.84,
        false,
        _aOyma((0.10 + 0.24 * g) * a, 1),
      );
    }
  }
}

/// Bir evin alevi: ayrı ayrı yalayan diller, içe doğru sararır. Uçları
/// kopup yükselir; hiçbir dil aynı anda aynı şeyi yapmaz.
void _aAlev(Canvas c, Offset dip, double s, double time, double a, int tohum) {
  double n(double x) => PerdePainter._noise1(x + tohum * 17.3) * 2 - 1;
  void kat(double k, Color alt, Color ust, double sa) {
    final p = Path();
    // Yerden kabaran gövde ve ondan ayrılan kıvrık diller.
    for (final (o, uz, en) in const [
      (-0.62, 0.62, 15.0),
      (0.58, 0.70, 15.0),
      (0.0, 1.0, 20.0),
    ]) {
      final x = dip.dx + o * 17 * s * k;
      final boy =
          uz *
          (76 + 20 * n(time * 1.5 + o * 9) + 6 * n(time * 4.6 + o * 5)) *
          s *
          k;
      final w = en * s * k;
      final yat = (9 * n(time * 1.1 + o * 7) + 6 + o * 9) * s * k;
      final kiv = 9 * n(time * 1.9 + 4 + o * 6) * s * k;
      final y = dip.dy;
      p
        ..moveTo(x, y + 8)
        ..cubicTo(
          x - w * 1.5,
          y + 6,
          x - w * 1.35,
          y - boy * 0.34,
          x - w * 0.55 + kiv * 0.4,
          y - boy * 0.54,
        )
        ..cubicTo(
          x - w * 0.1 + kiv,
          y - boy * 0.70,
          x + yat * 0.4 - w * 0.1,
          y - boy * 0.84,
          x + yat,
          y - boy,
        )
        ..cubicTo(
          x + yat + w * 0.28,
          y - boy * 0.78,
          x + w * 0.35 + kiv,
          y - boy * 0.66,
          x + w * 0.85 + kiv * 0.4,
          y - boy * 0.46,
        )
        ..cubicTo(x + w * 1.5, y - boy * 0.24, x + w * 1.35, y + 6, x, y + 8)
        ..close();
    }
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(dip, dip.translate(0, -78 * s * k), [
          alt.withValues(alpha: sa * a),
          ust.withValues(alpha: sa * a * 0.86),
        ]),
    );
  }

  // Arkasındaki kızartı.
  final h = dip.translate(0, -26 * s);
  c.drawCircle(
    h,
    64 * s,
    Paint()
      ..shader = ui.Gradient.radial(h, 64 * s, [
        const Color(0xFFFF8A3A)
            .withValues(alpha: (0.30 + 0.06 * n(time * 3.1)) * a),
        const Color(0x00FF8A3A),
      ]),
  );
  kat(1, const Color(0xFFD9541C), const Color(0xFF9E2412), 0.92);
  kat(0.72, const Color(0xFFF08A28), const Color(0xFFD9541C), 0.92);
  kat(0.42, const Color(0xFFFFDC8A), const Color(0xFFF7A83C), 0.95);
}

void _aYangin(Canvas c, double time, double a) {
  if (a <= 0) return;
  const damlar = [
    (56.0, 228.0, 1.2),
    (134.0, 241.0, 1.0),
    (-10.0, 224.0, 0.9),
    (467.0, 236.0, 1.25),
    (531.0, 254.0, 0.75),
    (762.0, 240.0, 1.1),
  ];
  for (final (x, y, s) in damlar) {
    _gDuman(c, Offset(x + 6, y - 46 * s), time, 1.25 * a, s: 1.25 * s);
  }
  for (final (i, (x, y, s)) in damlar.indexed) {
    _aAlev(c, Offset(x, y), s, time, a, i);
  }
}

/// Havada savrulan korlar: yükselir, salınır, söner.
void _aKor(Canvas c, double time, double a) {
  if (a <= 0) return;
  for (var i = 0; i < 26; i++) {
    final om = 3.4 + (i % 5) * 0.7;
    final k = ((time + i * 1.37) / om) % 1;
    final tur = ((time + i * 1.37) / om).floor();
    final x0 = ((i * 137 + tur * 211) % 820) - 20.0;
    final at = Offset(
      x0 + 50 * k + 13 * math.sin(time * 1.7 + i * 2.1) * k,
      262 - 230 * math.pow(k, 0.85).toDouble(),
    );
    final g = math.min(1, k * 8) * (1 - k);
    c.drawCircle(
      at,
      1.1 + (i % 3) * 0.5,
      Paint()..color = const Color(0xFFFFB04A).withValues(alpha: 0.95 * g * a),
    );
  }
}

// ---------------------------------------------------------------- çocuklar

/// Seyirci çocuk, arkadan: omuzları, saçı ya da başlığı; perdenin ışığı
/// kenarlarından taşar. Orijin çenesinin hizası, [r] baş yarıçapı.
void _aCocuk(Canvas c, double r, int tur, double time, double salin, double a) {
  const koyu = Color(0xFF120805);
  final (Color giysi, Color bas) = switch (tur) {
    1 => (const Color(0xFF2A1420), const Color(0xFF3A2413)),
    2 => (const Color(0xFF152025), const Color(0xFF3E120C)),
    3 => (const Color(0xFF2B1A0E), const Color(0xFF33201C)),
    4 => (const Color(0xFF1C2214), const Color(0xFF150A06)),
    _ => (const Color(0xFF26130B), const Color(0xFF150A06)),
  };
  Paint boya(Color k, double y0, double y1) => Paint()
    ..shader = ui.Gradient.linear(Offset(0, y0), Offset(0, y1), [
      k.withValues(alpha: a),
      Color.lerp(k, koyu, 0.85)!.withValues(alpha: a),
    ]);
  // Perdeden taşan ışık: yalnız üst kenarda.
  void kenar(Path p, [double g = 1]) {
    c.save();
    c.clipPath(p);
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.16
        ..shader = ui.Gradient.linear(Offset(0, -r * 2.3), Offset(0, r * 1.7), [
          const Color(0xFFFFC070).withValues(alpha: 0.75 * g * a),
          const Color(0x00FFC070),
        ])
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.05),
    );
    c.restore();
  }

  final omuz = Path()
    ..moveTo(-r * 2.0, r * 4)
    ..cubicTo(-r * 1.95, r * 1.35, -r * 1.35, r * 0.85, -r * 0.42, r * 0.5)
    ..lineTo(-r * 0.36, -r * 0.3)
    ..lineTo(r * 0.36, -r * 0.3)
    ..lineTo(r * 0.42, r * 0.5)
    ..cubicTo(r * 1.35, r * 0.85, r * 1.95, r * 1.35, r * 2.0, r * 4)
    ..close();
  c.drawPath(omuz, boya(giysi, 0, r * 3));
  kenar(omuz);
  // Yaka dikişi.
  c.drawPath(
    Path()
      ..moveTo(-r * 0.62, r * 0.72)
      ..quadraticBezierTo(0, r * 1.05, r * 0.62, r * 0.72),
    _aOyma(0.28 * a, 1),
  );
  final kafa = Path()
    ..moveTo(0, -r * 1.98)
    ..cubicTo(r * 0.72, -r * 1.98, r * 1.0, -r * 1.5, r * 0.96, -r * 0.95)
    ..cubicTo(r * 0.92, -r * 0.35, r * 0.55, r * 0.08, 0, r * 0.1)
    ..cubicTo(-r * 0.55, r * 0.08, -r * 0.92, -r * 0.35, -r * 0.96, -r * 0.95)
    ..cubicTo(-r * 1.0, -r * 1.5, -r * 0.72, -r * 1.98, 0, -r * 1.98)
    ..close();
  if (tur != 3) {
    for (final s in const [-1.0, 1.0]) {
      final kulak = Path()
        ..addOval(
          Rect.fromCenter(
            center: Offset(s * r * 0.98, -r * 0.82),
            width: r * 0.34,
            height: r * 0.52,
          ),
        );
      // Işık kulağın içinden geçer.
      c.drawPath(
        kulak,
        Paint()..color = const Color(0xFF6E2A14).withValues(alpha: a),
      );
      kenar(kulak, 0.8);
    }
  }
  c.drawPath(kafa, boya(const Color(0xFF1D0F08), -r * 2, 0));
  kenar(kafa);
  switch (tur) {
    case 1:
      // Örme takke: dilimler ve kenar bordürü.
      final t = Path()
        ..moveTo(-r * 1.0, -r * 1.22)
        ..cubicTo(-r * 0.98, -r * 2.2, r * 0.98, -r * 2.2, r * 1.0, -r * 1.22)
        ..quadraticBezierTo(0, -r * 0.98, -r * 1.0, -r * 1.22)
        ..close();
      c.drawPath(t, boya(bas, -r * 2.1, -r));
      c.save();
      c.clipPath(t);
      for (final k in const [-0.55, 0.0, 0.55]) {
        c.drawPath(
          Path()
            ..moveTo(r * k * 1.25, -r)
            ..quadraticBezierTo(r * k * 1.2, -r * 1.7, 0, -r * 2.0),
          _aOyma(0.32 * a, 0.9),
        );
      }
      c.drawPath(
        Path()
          ..moveTo(-r, -r * 1.42)
          ..quadraticBezierTo(0, -r * 1.18, r, -r * 1.42),
        _aOyma(0.45 * a, 1),
      );
      c.restore();
      kenar(t);
    case 2:
      // Fes ve sallanan püskülü.
      final f = Path()
        ..moveTo(-r * 0.92, -r * 1.3)
        ..lineTo(-r * 0.68, -r * 2.35)
        ..quadraticBezierTo(0, -r * 2.5, r * 0.68, -r * 2.35)
        ..lineTo(r * 0.92, -r * 1.3)
        ..quadraticBezierTo(0, -r * 1.05, -r * 0.92, -r * 1.3)
        ..close();
      c.drawPath(f, boya(bas, -r * 2.4, -r));
      kenar(f);
      final uc = Offset(r * (0.86 + 0.30 * salin), -r * 1.5);
      c.drawPath(
        Path()
          ..moveTo(0, -r * 2.42)
          ..quadraticBezierTo(r * 0.72, -r * 2.62, uc.dx, uc.dy),
        _stroke(Paint()..color = koyu.withValues(alpha: a), r * 0.11),
      );
      c.drawLine(
        uc,
        uc.translate(r * 0.05 * salin, r * 0.42),
        _stroke(Paint()..color = koyu.withValues(alpha: a), r * 0.2),
      );
    case 3:
      // Yazma: tepeden omuza iner, ucu ensede; kenarı oyalı.
      final y = Path()
        ..moveTo(0, -r * 2.14)
        ..cubicTo(r * 1.0, -r * 2.12, r * 1.2, -r * 1.2, r * 1.08, -r * 0.4)
        ..cubicTo(r * 1.05, r * 0.3, r * 1.3, r * 0.7, r * 1.36, r * 1.0)
        ..quadraticBezierTo(r * 0.6, r * 1.15, 0, r * 1.95)
        ..quadraticBezierTo(-r * 0.6, r * 1.15, -r * 1.36, r * 1.0)
        ..cubicTo(-r * 1.3, r * 0.7, -r * 1.05, r * 0.3, -r * 1.08, -r * 0.4)
        ..cubicTo(-r * 1.2, -r * 1.2, -r * 1.0, -r * 2.12, 0, -r * 2.14)
        ..close();
      c.drawPath(y, boya(bas, -r * 2.1, r * 2));
      for (var i = 0; i < 9; i++) {
        final k = i / 8 * 2 - 1;
        c.drawCircle(
          Offset(r * 1.22 * k, r * (1.70 - 0.80 * k.abs())),
          r * 0.055,
          Paint()..color = const Color(0xFFFFC27A).withValues(alpha: 0.5 * a),
        );
      }
      for (final (x, yy) in const [
        (-0.45, -1.2),
        (0.4, -0.7),
        (-0.2, -0.1),
        (0.5, 0.35),
        (-0.6, 0.45),
      ]) {
        c.drawCircle(
          Offset(r * x, r * yy),
          r * 0.07,
          Paint()..color = const Color(0xFFFFC27A).withValues(alpha: 0.26 * a),
        );
      }
      kenar(y);
    case 4:
      // İki örgülü kız: örgüler omuzlarında.
      for (final s in const [-1.0, 1.0]) {
        for (var j = 0; j < 4; j++) {
          final at = Offset(
            s * r * (0.72 + 0.10 * j) + salin * j * r * 0.05,
            r * (-0.15 + 0.36 * j),
          );
          final p = Path()
            ..addOval(
              Rect.fromCenter(
                center: at,
                width: r * (0.42 - 0.04 * j),
                height: r * 0.46,
              ),
            );
          c.drawPath(p, boya(const Color(0xFF24130A), -r, r * 2));
          kenar(p, 0.9);
        }
        c.drawCircle(
          Offset(s * r * 1.04 + salin * r * 0.2, r * 1.22),
          r * 0.15,
          Paint()..color = const Color(0xFF7E2416).withValues(alpha: a),
        );
      }
      c.drawLine(
        Offset(0, -r * 1.94),
        Offset(0, -r * 0.1),
        _aOyma(0.30 * a, 1),
      );
    default:
      // Dağınık saç.
      final s = Path()
        ..moveTo(-r * 0.98, -r * 0.62)
        ..cubicTo(
          -r * 1.22,
          -r * 1.3,
          -r * 1.0,
          -r * 2.05,
          -r * 0.28,
          -r * 2.08,
        )
        ..quadraticBezierTo(-r * 0.12, -r * 2.34, r * 0.12, -r * 2.30)
        ..quadraticBezierTo(r * 0.06, -r * 2.16, r * 0.16, -r * 2.10)
        ..cubicTo(r * 0.98, -r * 2.08, r * 1.24, -r * 1.3, r * 0.98, -r * 0.62)
        ..quadraticBezierTo(r * 0.84, -r * 0.30, r * 0.62, -r * 0.18)
        ..quadraticBezierTo(r * 0.46, -r * 0.34, r * 0.30, -r * 0.08)
        ..quadraticBezierTo(r * 0.10, -r * 0.30, -r * 0.10, -r * 0.04)
        ..quadraticBezierTo(-r * 0.26, -r * 0.30, -r * 0.46, -r * 0.12)
        ..quadraticBezierTo(-r * 0.80, -r * 0.26, -r * 0.98, -r * 0.62)
        ..close();
      c.drawPath(s, boya(bas, -r * 2.1, 0));
      for (final k in const [-0.6, -0.2, 0.25, 0.65]) {
        c.drawPath(
          Path()
            ..moveTo(r * 0.02, -r * 2.0)
            ..quadraticBezierTo(r * k * 1.5, -r * 1.5, r * k, -r * 0.45),
          _aOyma(0.20 * a, 0.9),
        );
      }
      kenar(s);
  }
}

// -------------------------------------------------------------------- usta

/// Hayal ustası: sikkesi, aksakalı, eski hırkası.
const _dUsta = _DeriLook(
  kaftan: Color(0xFFC07A34),
  astar: Color(0xFF9E3A20),
  salvar: Color(0xFF5A4636),
  kusak: Color(0xFFA8482C),
  cizme: Color(0xFF5E3422),
  baslik: _DBaslik.kulah,
  baslikRenk: Color(0xFFD0924A),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFFE9DCC4),
  uzun: true,
);

// ------------------------------------------------------------------ sarnıç

/// Yerebatan sütunu: kaide, hafif bombeli gövde, akantus başlık.
void _aSutun(Canvas c, double x, double w, double top, double su, double a) {
  final boya = Paint()
    ..shader = ui.Gradient.linear(
      Offset(x - w * 0.6, 0),
      Offset(x + w * 0.6, 0),
      [
        const Color(0xFF140A07).withValues(alpha: a),
        const Color(0xFF3B2516).withValues(alpha: a),
        const Color(0xFF241409).withValues(alpha: a),
        const Color(0xFF0E0705).withValues(alpha: a),
      ],
      const [0, 0.34, 0.62, 1],
    );
  c.drawPath(
    Path()
      ..moveTo(x - w * 0.46, top + 38)
      ..quadraticBezierTo(x - w * 0.56, (top + su) / 2, x - w * 0.52, su - 20)
      ..lineTo(x + w * 0.52, su - 20)
      ..quadraticBezierTo(x + w * 0.56, (top + su) / 2, x + w * 0.46, top + 38)
      ..close(),
    boya,
  );
  // Kaide: iki silme, bir taban.
  for (final (k, y0, y1) in const [
    (0.62, 22.0, 16.0),
    (0.74, 16.0, 9.0),
    (0.88, 9.0, -4.0),
  ]) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(x - w * k, su - y0, x + w * k, su - y1),
        const Radius.circular(2),
      ),
      boya,
    );
  }
  // Bilezik ve başlık.
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(x - w * 0.58, top + 34, x + w * 0.58, top + 40),
      const Radius.circular(3),
    ),
    boya,
  );
  c.drawPath(
    Path()
      ..moveTo(x - w * 0.48, top + 35)
      ..cubicTo(
        x - w * 0.52,
        top + 20,
        x - w * 0.72,
        top + 14,
        x - w * 0.98,
        top + 8,
      )
      ..lineTo(x + w * 0.98, top + 8)
      ..cubicTo(
        x + w * 0.72,
        top + 14,
        x + w * 0.52,
        top + 20,
        x + w * 0.48,
        top + 35,
      )
      ..close(),
    boya,
  );
  c.drawRect(Rect.fromLTRB(x - w * 1.06, top, x + w * 1.06, top + 9), boya);
  final oy = _aOyma(0.26 * a, 0.9);
  for (final k in const [-0.62, -0.22, 0.22, 0.62]) {
    c.drawPath(
      Path()
        ..moveTo(x + w * k * 0.62, top + 34)
        ..quadraticBezierTo(
          x + w * k * 0.7,
          top + 20,
          x + w * k * 1.35,
          top + 12,
        ),
      oy,
    );
  }
  c.drawLine(Offset(x - w * 0.98, top + 9), Offset(x + w * 0.98, top + 9), oy);
  // Taş ekleri ve ıslak parıltı.
  for (var y = top + 118; y < su - 40; y += 96) {
    c.drawLine(
      Offset(x - w * 0.5, y),
      Offset(x + w * 0.5, y),
      _aOyma(0.13 * a, 0.9),
    );
  }
  c.drawLine(
    Offset(x - w * 0.2, top + 60),
    Offset(x - w * 0.22, su - 26),
    _aOyma(0.12 * a, w * 0.09),
  );
}

/// Sütunların arasındaki tuğla kemer.
void _aKemer(Canvas c, double x0, double x1, double y, double a) {
  final m = (x0 + x1) / 2, r = (x1 - x0) / 2;
  const kal = 15.0;
  final boy = 52 / r;
  Path yay(double k) => Path()
    ..arcTo(
      Rect.fromCenter(
        center: Offset(m, y),
        width: 2 * (r + k),
        height: 2 * (r + k) * boy,
      ),
      math.pi,
      math.pi,
      true,
    );
  c.drawPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTRB(x0 - 16, y - 260, x1 + 16, y))
      ..addPath(yay(0)..close(), Offset.zero),
    Paint()..color = const Color(0xFF130A06).withValues(alpha: a),
  );
  c.drawPath(yay(1), _aOyma(0.24 * a, 1));
  c.drawPath(yay(kal), _aOyma(0.15 * a, 1));
  for (var i = 1; i < 18; i++) {
    final q = math.pi + math.pi * i / 18;
    Offset at(double k) =>
        Offset(m + math.cos(q) * (r + k), y + math.sin(q) * (r + k) * boy);
    c.drawLine(at(1), at(kal), _aOyma(0.15 * a, 0.9));
  }
}

/// Taş set: yontma bloklar, kırık kenar, suya değen yosun.
void _aSet(Canvas c, Rect r, double a) {
  final p = Path()
    ..moveTo(r.left + 3, r.top)
    ..lineTo(r.right - 9, r.top)
    ..lineTo(r.right - 5, r.top + 4)
    ..lineTo(r.right, r.top + 6)
    ..lineTo(r.right - 1, r.bottom)
    ..lineTo(r.left + 1, r.bottom)
    ..lineTo(r.left, r.top + 4)
    ..close();
  c.drawPath(
    p,
    _aDeri(
      r.top,
      r.bottom,
      a,
      ust: const Color(0xFF4A2F1C),
      alt: const Color(0xFF130A07),
    ),
  );
  c.drawLine(
    Offset(r.left + 4, r.top + 1),
    Offset(r.right - 10, r.top + 1),
    _aOyma(0.5 * a, 1.2),
  );
  c.drawLine(
    Offset(r.left + 1, r.top + 11),
    Offset(r.right - 1, r.top + 11),
    _aOyma(0.18 * a, 0.9),
  );
  for (final (k, alt) in const [
    (0.17, false),
    (0.43, false),
    (0.71, false),
    (0.29, true),
    (0.58, true),
    (0.86, true),
  ]) {
    final x = r.left + r.width * k;
    c.drawLine(
      Offset(x, r.top + (alt ? 11 : 1)),
      Offset(x, alt ? r.bottom : r.top + 11),
      _aOyma(0.2 * a, 0.9),
    );
  }
}
