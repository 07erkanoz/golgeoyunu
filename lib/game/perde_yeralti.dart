part of 'perde.dart';

// Ötüken, Ak Ana'nın Denizi, Erlik'in Katı ve Ergenekon perdelerinin
// tasvirleri: oturan kişi, davullu kam, Karabasan, kara kaz, ak kanatlı
// Umay, başını kaldıran at, kafes, yeraltının soğuk bezi, ihtiyar demirci.

/// Sâye: kavanozunun ışığı [jar] ile kısılır (saklanırken söner); [flip]
/// sola bakar, [rot] gövdeyi ayak noktasından döndürür.
void _sayeJ(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  double jar = 1,
  bool flip = false,
  double rot = 0,
}) {
  if (a <= 0) return;
  _P._c = c;
  c.save();
  c.translate(feet.dx, feet.dy);
  c.rotate(rot);
  c.scale(flip ? -s : s, s);
  _P._saye(_ink(a), _hole(a), time, jar: jar);
  c.restore();
}

/// Kam: tüylü başlık, cübbe; bir elinde çerçeve davul, ötekinde tokmak.
/// [beat] 0-1 tokmağın davula inişi (1'de vurur); [seated] bağdaş kurar.
/// Boyu (ayakta) [h] piksel.
void _kamOrman(
  Canvas c,
  Offset feet,
  double h,
  double a,
  double time, {
  bool flip = false,
  bool seated = false,
  double beat = 0,
  double speak = 0,
}) {
  if (a <= 0) return;
  final s = h / 116;
  final ink = _ink(a);
  c.save();
  c.translate(feet.dx, feet.dy + math.sin(time * 1.3 + feet.dx) * 0.8);
  c.scale(flip ? -s : s, s);
  if (seated) c.translate(0, 40);
  c.save();
  if (seated) c.clipRect(const Rect.fromLTRB(-80, -200, 80, -40));
  c.drawPath(MythFigures.kamSilhouette, ink);
  c.restore();
  // Cübbe süsü: göğüste zımba gülü, etekte delik sırası.
  _rosette(c, const Offset(-1, -66), 6, a);
  _punchRow(c, const Offset(-12, -46), const Offset(12, -46), 6, 1.1, a);
  if (seated) {
    c.drawRRect(
      RRect.fromLTRBR(-34, -54, 36, -40, const Radius.circular(7)),
      ink,
    );
    _punchRow(c, const Offset(-26, -44), const Offset(28, -44), 7, 1.0, a);
  }
  // Konuşurken başı hafifçe sallanır: ağzın önünde ince ses çizgileri.
  if (speak > 0) {
    final p = _stroke(_hole(0.7 * a * speak), 1.4);
    for (var i = 0; i < 3; i++) {
      final r = 8.0 + i * 6 + (time * 14) % 6;
      c.drawArc(
        Rect.fromCircle(center: const Offset(8, -98), radius: r),
        -0.5,
        1.0,
        false,
        p,
      );
    }
  }
  // Çerçeve davul: sol elde, gövdenin önünde; derisinde ışık deliği
  // çemberi.
  final drum = Rect.fromCenter(
    center: const Offset(26, -64),
    width: 26,
    height: 34,
  );
  c.drawOval(drum, ink);
  c.drawOval(drum.deflate(4), _stroke(_hole(0.55 * a), 1.2));
  _rosette(c, drum.center, 6, a);
  if (beat > 0.85) {
    c.drawOval(drum.inflate(5), _stroke(_hole(a * (beat - 0.85) * 5), 1.6));
  }
  // Tokmak: sağ elden davula iner.
  final hand = const Offset(-22, -56);
  final ang = -1.9 + beat * 1.6;
  c.drawLine(
    hand,
    hand + Offset(math.cos(ang), math.sin(ang)) * 34,
    _stroke(_ink(a), 3),
  );
  c.restore();
}

/// Karabasan: uyuyanın göğsüne çöken kara ağırlık. Dalgalanan bir kütle,
/// [dir] yönüne uzanan kolları, açılıp kapanan ışık gözleri. [scatter]
/// 0-1 ışıkta parçalanıp dağılır.
void _karabasan(
  Canvas c,
  Offset center,
  double r,
  double a,
  double time, {
  double dir = 1,
  double reach = 1,
  double scatter = 0,
}) {
  if (a <= 0) return;
  final k = r / 62;
  if (scatter > 0) {
    final n = 16;
    for (var i = 0; i < n; i++) {
      final ang = i / n * math.pi * 2 + i * 0.3;
      final d = (20 + scatter * 170) * k;
      c.drawCircle(
        center + Offset(math.cos(ang) * d, math.sin(ang) * d * 0.6),
        (18 - 12 * scatter) * k,
        _ink(a * (1 - scatter)),
      );
    }
    if (scatter >= 1) return;
  }
  final body = a * (1 - scatter);
  final blob = Path();
  for (var i = 0; i <= 20; i++) {
    final t = i / 20 * math.pi * 2;
    final rr = (62 + 12 * math.sin(time * 3 + i * 1.7)) * k * (1 - scatter);
    final p = center + Offset(math.cos(t) * rr * 1.2, math.sin(t) * rr * 0.75);
    i == 0 ? blob.moveTo(p.dx, p.dy) : blob.lineTo(p.dx, p.dy);
  }
  c.drawPath(blob..close(), _ink(body));
  final arm = _stroke(_ink(body), 7 * k);
  for (var i = 0; i < 4; i++) {
    arm.strokeWidth = (7.0 - i) * k;
    final rch = (70 + 20 * math.sin(time * 2.4 + i)) * k * reach;
    final o = center + Offset(dir * 50 * k, (-30 + i * 18) * k);
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy)
        ..quadraticBezierTo(
          o.dx + dir * rch * 0.5,
          o.dy - 20 * k + i * 2 * k,
          o.dx + dir * rch,
          o.dy + (10 - i * 4) * k,
        ),
      arm,
    );
  }
  // Göz kırpma: kapanıp açılır.
  final bt = (time % 4) / 0.28;
  final blink = bt < 1 ? 1 - 0.85 * math.sin(math.pi * bt) : 1.0;
  for (final dx in [-14.0, 14.0]) {
    c.drawOval(
      Rect.fromCenter(
        center: center + Offset((dx + 20 * dir) * k, -16 * k),
        width: 14 * k,
        height: 6 * blink * k,
      ),
      _hole(body),
    );
  }
}

/// At: başı boyun çivisinden iner ya da kalkar ([lift] 0 başı yerde, 1
/// başı dik); uzun yelesi dalgalanır. [h] piksel boy, ayaklar [feet]'te.
void _horseLift(
  Canvas c,
  Offset feet,
  double h,
  double a,
  double lift,
  double time, {
  bool flip = false,
  double speak = 0,
}) {
  if (a <= 0) return;
  final s = h / 100;
  final ink = _ink(a);
  const pivot = Offset(14, -60);
  c.save();
  c.translate(feet.dx, feet.dy);
  c.scale(flip ? -s : s, s);
  // Gövde: baş ve boyun dışında.
  c.save();
  c.clipRect(
    const Rect.fromLTRB(14, -130, 90, -50),
    clipOp: ui.ClipOp.difference,
  );
  c.drawPath(MythShapes.horse, ink);
  c.restore();
  _punchRow(c, const Offset(-34, -62), const Offset(8, -66), 7, 1.4, a);
  _rosette(c, const Offset(-12, -52), 6, a);
  // Baş ve boyun: çividen döner.
  c.save();
  c.translate(pivot.dx, pivot.dy);
  c.rotate((1 - lift) * 0.95 + math.sin(time * 1.1) * 0.03);
  c.translate(-pivot.dx, -pivot.dy);
  c.save();
  c.clipRect(const Rect.fromLTRB(14, -130, 90, -50));
  c.drawPath(MythShapes.horse, ink);
  c.restore();
  // Uzun yele: boynun sırtından dalgalanarak dökülür.
  const crest = [
    Offset(16, -74),
    Offset(24, -84),
    Offset(33, -92),
    Offset(42, -98),
  ];
  final strand = _stroke(_ink(a), 2.2);
  for (var i = 0; i < 12; i++) {
    final t = i / 11;
    final f = (t * 3).floor().clamp(0, 2);
    final p = Offset.lerp(crest[f], crest[f + 1], t * 3 - f)!;
    final w = math.sin(time * 2.6 + i * 0.7);
    c.drawPath(
      Path()
        ..moveTo(p.dx, p.dy)
        ..cubicTo(
          p.dx - 8,
          p.dy + 2 + w * 2,
          p.dx - 14,
          p.dy + 10 - w * 2,
          p.dx - 22 - t * 6,
          p.dy + 18 + w * 3,
        ),
      strand,
    );
  }
  c.drawCircle(const Offset(47, -86), 2.4, _hole(a));
  if (speak > 0) {
    final p = _stroke(_hole(0.7 * a * speak), 1.4);
    for (var i = 0; i < 3; i++) {
      final r = 6.0 + i * 5 + (time * 12) % 5;
      c.drawArc(
        Rect.fromCircle(center: const Offset(60, -76), radius: r),
        -0.6,
        1.2,
        false,
        p,
      );
    }
  }
  c.restore();
  // Boyun çivisi: Karagöz tasvirindeki gibi eklem.
  c.drawCircle(pivot, 6, ink);
  c.drawCircle(pivot, 2, _hole(0.7 * a));
  c.restore();
}

/// Yeraltının bezi: kandil ışığı soğur, perde koyu ve soğuk olur (Erlik'in
/// ülkesi); ortada soluk bir ay ışığı kalır.
void _coldCloth(Canvas c, double a) {
  if (a <= 0) return;
  c.drawRect(
    const Rect.fromLTWH(0, 0, 780, 400),
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(400, 220),
        480,
        [
          const Color(0xFF7C8898).withValues(alpha: 0.72 * a),
          const Color(0xFF3A4252).withValues(alpha: 0.85 * a),
          const Color(0xFF0E1018).withValues(alpha: 0.95 * a),
        ],
        const [0, 0.55, 1],
      ),
  );
}

// ---------------------------------------------------------------- Ötüken

// ---------------------------------------------------- Ak Ana'nın Denizi

// ---------------------------------------------------------- Erlik'in Katı

// --------------------------------------------------------------- Ergenekon
