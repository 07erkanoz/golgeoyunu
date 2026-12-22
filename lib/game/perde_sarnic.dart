part of 'perde.dart';

// Yerebatan: su iyesi, Medusa başları, sal, vana; perdede de oyunda da aynı.

// ------------------------------------------------------------- figürler

/// Dalgalanan deri şerit: [n] noktalarından geçer, [w0]'dan [w1]'e incelir.
Path _sSerit(List<Offset> n, double w0, double w1) {
  final u = <Offset>[], v = <Offset>[];
  for (var i = 0; i < n.length; i++) {
    final d = n[math.min(n.length - 1, i + 1)] - n[math.max(0, i - 1)];
    final nn = Offset(-d.dy, d.dx) / math.max(0.01, d.distance);
    final w = _agLerp(w0, w1, i / (n.length - 1)) / 2;
    u.add(n[i] + nn * w);
    v.add(n[i] - nn * w);
  }
  return Path()..addPolygon([...u, ...v.reversed], true);
}

/// Su iyesi: suların sahibi. Yosun saçlarını altın tarakla tarar; başında
/// sedef kanat boynuzlar, belden aşağısı balık. Beli orijinde, omzu
/// (9, −28); [aci] gösteren kolun yönü, [kalk] 0–1 kolun kalkışı. Dönen
/// değer parmağının ucu.
Offset _sSuIyesi(
  Canvas c,
  double t, {
  double aci = -0.4,
  double kalk = 1,
  double goz = 1,
  double bak = 0,
  double bas = 0,
}) {
  const cam = Color(0xFF2E7A70),
      koyu = Color(0xFF17443F),
      altin = Color(0xFFDC9C40);
  const sedef = Color(0xFFF2E2C0), ten = Color(0xFFEFC79A);
  const k = 0.47;
  final el = _Deri(c, 1, 0.5);
  final nef = math.sin(t * 1.8);
  c.save();
  c.scale(k);
  // Suyun ışığı ardında.
  _rIsik(c, const Offset(0, -48), 150, 0.62, const Color(0xFFBFE8D4));
  // Kuyruk: suyun içinde kıvrılır.
  final ky = [
    for (var i = 0; i <= 14; i++)
      Offset(
        (10 + 26 * i / 14) * math.sin(i * 0.30 + t * 1.2) * i / 14 +
            16 * i / 14,
        -6 + 98 * i / 14,
      ),
  ];
  final son = ky.last;
  for (final y in const [-1.0, 1.0]) {
    el._deri(
      Path()
        ..moveTo(son.dx, son.dy - 6)
        ..quadraticBezierTo(
          son.dx + y * 14,
          son.dy + 4,
          son.dx + y * 34,
          son.dy + 24 + 4 * nef,
        )
        ..quadraticBezierTo(son.dx + y * 12, son.dy + 20, son.dx, son.dy + 8)
        ..close(),
      altin,
    );
  }
  el._deri(_sSerit(ky, 38, 9), cam);
  for (var i = 1; i < 13; i++) {
    final w = 15 * (1 - i / 15);
    for (var j = -1; j <= 1; j++) {
      c.drawArc(
        Rect.fromCenter(
          center: ky[i].translate(j * w * 0.72, 0),
          width: w * 0.8,
          height: 8,
        ),
        0.2,
        math.pi - 0.4,
        false,
        _aOyma(0.6, 1),
      );
    }
  }
  // Saçı: yosun gibi, omuzlarından suya iner.
  for (var i = 0; i < 12; i++) {
    final y = i.isEven ? -1.0 : 1.0;
    final j = i ~/ 2;
    el._deri(
      _sSerit(
        [
          for (var q = 0; q <= 12; q++)
            Offset(
              y * (7 + j * 1.6 + (20 + j * 4) * math.sin(q / 12 * 1.9)) +
                  (3 + 3 * q / 12) * math.sin(t * 1.5 - q * 0.5 + i * 0.8),
              -96 + (92 - j * 6) * q / 12,
            ),
        ],
        9,
        2.4,
      ),
      j.isEven ? koyu : cam,
      kontur: 0.8,
    );
  }
  // Gövde: pul pul giysi, göğsünde nazar boncuğu.
  final gov = Path()
    ..moveTo(-19, -61)
    ..quadraticBezierTo(0, -69, 19, -61)
    ..cubicTo(16, -44, 13, -32, 15, -20)
    ..quadraticBezierTo(21, -8, 19, 4)
    ..quadraticBezierTo(0, 12, -19, 4)
    ..quadraticBezierTo(-21, -8, -15, -20)
    ..cubicTo(-13, -32, -16, -44, -19, -61)
    ..close();
  el._deri(gov, const Color(0xFF3F9A8C), kontur: 1.2);
  _mCiz(c, _Mo.eli, Offset(0, -26 + 0.5 * nef), 9);
  _mCiz(c, _Mo.su, const Offset(-9, -44), 5.4, a: 0.8);
  _mCiz(c, _Mo.su, const Offset(9, -44), 5.4, a: 0.8, ters: true);
  el._deri(
    Path()
      ..moveTo(-20, -8)
      ..quadraticBezierTo(0, 0, 20, -8)
      ..lineTo(20, 0)
      ..quadraticBezierTo(0, 9, -20, 0)
      ..close(),
    altin,
    kontur: 0.9,
  );
  for (var i = 0; i < 7; i++) {
    el._delik(
      Offset(-15 + i * 5.0, -1.4 + 3.2 * (1 - math.pow((i - 3) / 3, 2))),
      1.2,
    );
  }
  // Dinlenen kolu: altın tarakla saçında.
  final tr = 4 * math.sin(t * 1.1);
  final dirsek = Offset(-36, -42 + tr * 0.4), eli2 = Offset(-27, -66 + tr);
  el._deri(el._uzuv(const Offset(-17, -58), dirsek, 6, 4.8), ten, kontur: 0.9);
  c.save();
  c.translate(eli2.dx, eli2.dy);
  c.rotate(-0.5);
  el._deri(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-13, -9, 13, -2),
        const Radius.circular(3),
      ),
    ),
    altin,
    kontur: 0.8,
  );
  for (var i = 0; i < 8; i++) {
    c.drawLine(
      Offset(-11 + i * 3.1, -2),
      Offset(-11 + i * 3.1, 7),
      _stroke(Paint()..color = altin, 1.3),
    );
  }
  _mCiz(c, _Mo.koc, const Offset(0, -5.4), 3, r: _Deri._kontur);
  c.restore();
  el._deri(el._uzuv(dirsek, eli2, 4.8, 3.6), ten, kontur: 0.9);
  c.drawCircle(eli2, 4.4, Paint()..color = ten);
  // Gösteren kolu.
  const om = Offset(19, -60);
  final q = _agLerp(1.35, aci, kalk);
  final d =
      om + Offset(math.cos(q + 0.22 * kalk), math.sin(q + 0.22 * kalk)) * 29;
  final e =
      d + Offset(math.cos(q - 0.12 * kalk), math.sin(q - 0.12 * kalk)) * 27;
  final yon = Offset(math.cos(q - 0.1), math.sin(q - 0.1));
  final uc = e + yon * 17;
  el._deri(el._uzuv(d, e, 4.8, 3.4), ten, kontur: 0.9);
  c.drawLine(e, uc, _stroke(Paint()..color = _Deri._kontur, 4.2));
  c.drawLine(e, uc, _stroke(Paint()..color = ten, 2.8));
  final n = Offset(-yon.dy, yon.dx);
  for (var i = 1; i <= 3; i++) {
    c.drawCircle(
      e + yon * 4 + n * (1.0 + i * 2.0),
      2.3,
      Paint()..color = Color.lerp(ten, _Deri._kontur, 0.12 * i)!,
    );
  }
  // Yeni: suya karışan ince tül.
  el._deri(
    Path()
      ..moveTo(om.dx - 4, om.dy - 5)
      ..lineTo(d.dx + n.dx * -5, d.dy + n.dy * -5)
      ..quadraticBezierTo(
        d.dx + 4,
        d.dy + 18 + 3 * nef,
        d.dx - 12,
        d.dy + 33 + 4 * nef,
      )
      ..quadraticBezierTo(om.dx + 4, om.dy + 26, om.dx - 5, om.dy + 14)
      ..close(),
    cam,
    kontur: 1,
  );
  _mCiz(c, _Mo.burgu, (om + d) / 2 + const Offset(-2, 11), 6);
  // Baş.
  c.save();
  c.translate(0, -66 + 0.6 * nef);
  c.rotate(bas);
  // Kanat biçimli sedef boynuzlar.
  for (final y in const [-1.0, 1.0]) {
    c.save();
    c.scale(y, 1);
    for (var i = 0; i < 6; i++) {
      final a = -0.15 - i * 0.24;
      _wTuy(
        el,
        Offset(8 + i * 0.6, -21 - i * 1.4),
        a,
        26 + 5 * math.sin(i * 0.6),
        4.4,
        i.isEven ? sedef : const Color(0xFFCFE4D4),
      );
    }
    c.restore();
  }
  el._deri(
    el._uzuv(const Offset(0, 6), const Offset(0, -5), 4.6, 4.2),
    ten,
    kontur: 0.8,
  );
  el._deri(
    Path()
      ..moveTo(0, 0)
      ..cubicTo(-8, -1, -12.4, -9, -12, -18)
      ..cubicTo(-11, -30, 11, -30, 12, -18)
      ..cubicTo(12.4, -9, 8, -1, 0, 0)
      ..close(),
    ten,
    kontur: 1,
  );
  const cizgi = Color(0xFF123230);
  final bx = 1.7 * bak;
  for (final y in const [-1.0, 1.0]) {
    if (goz > 0.05) {
      c.drawPath(
        Path()
          ..moveTo(y * 1.8 + bx, -13)
          ..quadraticBezierTo(y * 5.4 + bx, -13 - 4.6 * goz, y * 9 + bx, -13.4)
          ..quadraticBezierTo(y * 5.4 + bx, -13 + 2.4 * goz, y * 1.8 + bx, -13)
          ..close(),
        Paint()..color = const Color(0xFFFFFBEC),
      );
      c.drawCircle(
        Offset(y * 5.4 + bx * 1.7, -13.6),
        1.9 * math.min(1, goz + 0.2),
        Paint()..color = const Color(0xFF1E6A60),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(y * 1.4 + bx, -12.8)
        ..quadraticBezierTo(
          y * 5.4 + bx,
          -13 - 5.4 * goz + 2 * (1 - goz),
          y * 9.8 + bx,
          -13.6,
        ),
      _stroke(Paint()..color = cizgi, 1.2),
    );
    c.drawPath(
      Path()
        ..moveTo(y * 1.8 + bx, -19.6)
        ..quadraticBezierTo(y * 6 + bx, -22, y * 10 + bx, -19),
      _stroke(Paint()..color = cizgi, 1.2),
    );
    c.drawCircle(
      Offset(y * 7 + bx, -8),
      2.5,
      Paint()..color = const Color(0x66C0605A),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(0.6 + bx, -13)
      ..quadraticBezierTo(-2 + bx * 1.4, -8.8, 0.8 + bx, -8),
    _stroke(Paint()..color = const Color(0xAA6A3820), 0.9),
  );
  c.drawPath(
    Path()
      ..moveTo(-3 + bx, -4.8)
      ..quadraticBezierTo(bx, -2.4, 3 + bx, -4.8),
    _stroke(Paint()..color = const Color(0xFFA03A30), 1.4),
  );
  // Alnına dökülen saç, inci dizisi.
  el._deri(
    Path()
      ..moveTo(-12.6, -12)
      ..cubicTo(-17, -36, 17, -36, 12.6, -12)
      ..quadraticBezierTo(10, -22, 0, -24.6)
      ..quadraticBezierTo(-10, -22, -12.6, -12)
      ..close(),
    koyu,
    kontur: 0.9,
  );
  for (var i = 0; i < 7; i++) {
    final a = math.pi * (0.16 + 0.68 * i / 6);
    c.drawCircle(
      Offset(-math.cos(a) * 11.4, -17 - math.sin(a) * 9.6),
      1.6,
      Paint()..color = sedef,
    );
  }
  _mCiz(c, _Mo.goz, const Offset(0, -29.5), 3.4);
  c.restore();
  // Boncuk.
  c.drawCircle(
    const Offset(0, -58),
    4.4,
    Paint()..color = const Color(0xFF1E5A8A),
  );
  c.drawCircle(
    const Offset(0, -58),
    2.9,
    Paint()..color = const Color(0xFFF4F0E0),
  );
  c.drawCircle(
    const Offset(0, -58),
    1.5,
    Paint()..color = const Color(0xFF123050),
  );
  c.restore();
  return uc * k;
}

/// Medusa: Yerebatan'ın taş başı. Gözlerinin ortası orijinde, yılanlarıyla
/// boyu ~74. [zaman] yılanların saati, [guc] kıvranışı, [goz] 0 kapalı
/// 1 açık, [muhur] kendi yansımasında donmuş, [gerin] göz kapağı çatlar.
void _sMedusa(
  Canvas c,
  double zaman, {
  double guc = 0.4,
  double goz = 0,
  bool muhur = false,
  double gerin = 0,
}) {
  final tas = muhur ? const Color(0xFF8A8074) : const Color(0xFFA08460);
  final koyu = muhur ? const Color(0xFF5E564E) : const Color(0xFF6E5438);
  final yil = muhur ? const Color(0xFF6A6458) : const Color(0xFF4E6A48);
  final el = _Deri(c, 1, 0.12);
  c.save();
  c.scale(0.74);
  // Yılanlar: arkada, on bir kol.
  for (var i = 0; i < 11; i++) {
    final q0 = -math.pi - 0.42 + i * (math.pi + 0.84) / 10;
    final b = 34.0 + 9 * math.sin(i * 1.9);
    final kok = Offset(math.cos(q0) * 21, -6 + math.sin(q0) * 21);
    final n = [
      for (var j = 0; j <= 12; j++)
        () {
          final u = j / 12;
          final yan =
              (5 + 6 * guc) *
                  math.sin(zaman * (1.6 + 1.6 * guc) - u * 5 + i * 1.3) *
                  u +
              7 * math.sin(i * 2.3) * u * u;
          return kok +
              Offset(math.cos(q0), math.sin(q0)) * b * u +
              Offset(-math.sin(q0), math.cos(q0)) * yan;
        }(),
    ];
    el._deri(
      _sSerit(n, 9, 4.6),
      i.isEven ? yil : Color.lerp(yil, koyu, 0.5)!,
      kontur: 0.9,
    );
    for (var j = 2; j < 12; j += 2) {
      el._delik(n[j], 1.0);
    }
    final d = n[12] - n[11], a = math.atan2(d.dy, d.dx);
    c.save();
    c.translate(n[12].dx, n[12].dy);
    c.rotate(a);
    el._deri(
      Path()
        ..moveTo(-3, -4)
        ..quadraticBezierTo(5, -7, 12, -1)
        ..lineTo(12, 1.4)
        ..quadraticBezierTo(5, 7, -3, 4)
        ..close(),
      yil,
      kontur: 0.9,
    );
    c.drawCircle(
      const Offset(5, -2.4),
      1.2,
      Paint()..color = goz > 0.3 ? const Color(0xFFE8FFC8) : _zIsik,
    );
    if (!muhur && math.sin(zaman * 2.4 + i * 2) > 0.55) {
      final k = _stroke(Paint()..color = const Color(0xFFB4342A), 1);
      c.drawLine(const Offset(12, 0), const Offset(17, 0), k);
      c.drawLine(const Offset(17, 0), const Offset(20, -2.4), k);
      c.drawLine(const Offset(17, 0), const Offset(20, 2.4), k);
    }
    c.restore();
  }
  // Taş yüz.
  final yuz = Path()
    ..moveTo(0, 33)
    ..cubicTo(-15, 31, -25, 16, -25, -4)
    ..cubicTo(-25, -30, 25, -30, 25, -4)
    ..cubicTo(25, 16, 15, 31, 0, 33)
    ..close();
  el._deri(yuz, tas, kontur: 1.5);
  c.save();
  c.clipPath(yuz);
  final cat = _stroke(Paint()..color = const Color(0x99301C10), 1.1);
  for (final l in const [
    [(-24.0, 6.0), (-15.0, 9.0), (-17.0, 17.0), (-9.0, 24.0)],
    [(10.0, -28.0), (14.0, -18.0), (9.0, -12.0)],
    [(24.0, 10.0), (17.0, 13.0), (18.0, 22.0)],
  ]) {
    final p = Path()..moveTo(l.first.$1, l.first.$2);
    for (final o in l.skip(1)) {
      p.lineTo(o.$1, o.$2);
    }
    c.drawPath(p, cat);
  }
  // Alın çatkısı: motifli.
  final cat2 = Path()
    ..moveTo(-27, -11)
    ..quadraticBezierTo(0, -25, 27, -11)
    ..lineTo(27, -21)
    ..quadraticBezierTo(0, -36, -27, -21)
    ..close();
  el._deri(cat2, koyu);
  for (var i = -2; i <= 2; i++) {
    _mCiz(
      c,
      i.isEven ? _Mo.goz : _Mo.cengel,
      Offset(i * 9.0, -23.4 + 0.95 * i * i),
      3.9,
      a: 0.9,
    );
  }
  c.restore();
  // Kaşlar, gözler.
  final k = _stroke(Paint()..color = const Color(0xFF241209), 2.2);
  for (final y in const [-1.0, 1.0]) {
    if (goz > 0.02) {
      final m = Offset(y * 10, 0);
      _rIsik(c, m, 15 + 9 * goz, 0.95 * goz, const Color(0xFFD8F8C0));
      c.drawPath(
        Path()
          ..moveTo(y * 3.4, 0.6)
          ..quadraticBezierTo(y * 10, -7.6 * goz, y * 17.4, -1.4)
          ..quadraticBezierTo(y * 10, 6 * goz, y * 3.4, 0.6)
          ..close(),
        Paint()..color = const Color(0xFFF8FFE4),
      );
      c.drawOval(
        Rect.fromCenter(center: m, width: 2.6, height: 8 * goz),
        Paint()..color = const Color(0xFF1E3A18),
      );
    } else {
      c.drawPath(
        Path()
          ..moveTo(y * 3.4, 0.6)
          ..quadraticBezierTo(y * 10, 5.4, y * 17.4, -0.6),
        k,
      );
      for (var i = 0; i < 3; i++) {
        c.drawLine(
          Offset(y * (7 + i * 3.4), 3.6 - (i - 1).abs() * 0.5),
          Offset(y * (7.6 + i * 3.8), 6.6),
          _stroke(Paint()..color = const Color(0xFF241209), 1),
        );
      }
      if (gerin > 0) {
        c.drawPath(
          Path()
            ..moveTo(y * 6, 1.8)
            ..lineTo(y * (9 + 3 * gerin), 3.4)
            ..lineTo(y * (12 + 3 * gerin), 1.4),
          _stroke(
            Paint()..color = const Color(0xFFE8FFC8).withValues(alpha: gerin),
            1.6,
          ),
        );
      }
    }
    c.drawPath(
      Path()
        ..moveTo(y * 2.6, -5.4 - 1.4 * goz)
        ..quadraticBezierTo(y * 10, -12 - 2 * goz, y * 19, -6.4),
      k,
    );
  }
  // Burun, ağız.
  c.drawPath(
    Path()
      ..moveTo(-2.4, -4)
      ..lineTo(-4.6, 11)
      ..quadraticBezierTo(0, 14, 4.6, 11)
      ..lineTo(2.4, -4),
    _stroke(Paint()..color = const Color(0xB3301C10), 1.4),
  );
  c.drawPath(
    Path()
      ..moveTo(-8.4, 20)
      ..quadraticBezierTo(-4, 17, 0, 18.6)
      ..quadraticBezierTo(4, 17, 8.4, 20)
      ..quadraticBezierTo(0, 25.6 + 2 * goz, -8.4, 20)
      ..close(),
    Paint()..color = const Color(0xFF4A2A1C),
  );
  c.drawLine(
    const Offset(-7, 20.2),
    const Offset(7, 20.2),
    _stroke(Paint()..color = const Color(0xFF1E0D06), 1.1),
  );
  c.restore();
}

/// Sal: [w] eninde, üstü y=0'da. Uçları görünen yuvarlak tomruklar, halat
/// bağları, üstünde püsküllü kilim, iki başında koçboynuzu oyma direk,
/// kıçta fener ve dümen küreği. [yat] sırık üstünde yatar.
void _sSal(Canvas c, double w, double t, {bool yat = true, double isik = 1}) {
  final el = _Deri(c, 1, 0.10);
  const odun = Color(0xFF8A5628),
      koyu = Color(0xFF5A3418),
      kes = Color(0xFFD8A868);
  final u = w / 96;
  c.save();
  c.scale(u);
  // Sudaki koyu yansıma.
  c.drawOval(
    const Rect.fromLTRB(-4, 9, 100, 19),
    Paint()..color = const Color(0x66080403),
  );
  // Kıç direği ile feneri, dümen küreği.
  c.save();
  c.translate(5, 0);
  c.rotate(0.02 * math.sin(t * 1.4));
  _rIsik(
    c,
    const Offset(8, -42),
    30,
    (0.7 + 0.06 * math.sin(t * 7)) * isik,
    const Color(0xFFFFD890),
  );
  c.drawLine(
    const Offset(0, 6),
    const Offset(-1, -45),
    _stroke(Paint()..color = _Deri._kontur, 3.6),
  );
  c.drawLine(
    const Offset(0, 6),
    const Offset(-1, -45),
    _stroke(Paint()..color = odun, 2.2),
  );
  c.drawPath(
    Path()
      ..moveTo(-1, -45)
      ..quadraticBezierTo(0, -53, 8, -51),
    _stroke(Paint()..color = _Deri._kontur, 2.4),
  );
  final f = Offset(8 + 1.5 * math.sin(t * 1.9), -42);
  c.drawLine(
    const Offset(8, -51),
    f.translate(0, -5),
    _stroke(Paint()..color = _Deri._kontur, 0.9),
  );
  el._deri(
    Path()
      ..moveTo(f.dx - 3, f.dy - 5)
      ..lineTo(f.dx + 3, f.dy - 5)
      ..quadraticBezierTo(f.dx + 6.6, f.dy, f.dx + 3.4, f.dy + 6)
      ..lineTo(f.dx - 3.4, f.dy + 6)
      ..quadraticBezierTo(f.dx - 6.6, f.dy, f.dx - 3, f.dy - 5)
      ..close(),
    const Color(0xFFE0A040),
    kontur: 0.9,
  );
  c.drawOval(
    Rect.fromCenter(center: f.translate(0, 0.6), width: 4, height: 6.4),
    _hole(0.95 * isik),
  );
  c.restore();
  // Kürek: suya iner, salla birlikte salınır.
  c.save();
  c.translate(3, -4);
  c.rotate(0.62 + 0.10 * math.sin(t * 1.3));
  c.drawLine(
    const Offset(0, -17),
    const Offset(0, 24),
    _stroke(Paint()..color = _Deri._kontur, 3),
  );
  c.drawLine(
    const Offset(0, -17),
    const Offset(0, 24),
    _stroke(Paint()..color = odun, 1.8),
  );
  el._deri(
    Path()
      ..moveTo(-1.6, 18)
      ..quadraticBezierTo(-5.6, 27, -3, 35)
      ..lineTo(3, 35)
      ..quadraticBezierTo(5.6, 27, 1.6, 18)
      ..close(),
    koyu,
    kontur: 0.9,
  );
  c.restore();
  // Yan kirişler: tomrukların üstünde ve altında.
  el._deri(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(1, 8.4, 95, 12),
        const Radius.circular(1.8),
      ),
    ),
    koyu,
    kontur: 0.9,
  );
  // Tomruk uçları: yıl halkalarıyla.
  for (var i = 0; i < 9; i++) {
    final m = Offset(7 + i * 10.25, 6.2);
    final r = 5.0 + 0.45 * math.sin(i * 2.4);
    c.drawCircle(m, r + 0.7, Paint()..color = _Deri._kontur);
    c.drawCircle(
      m,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          m.translate(-1, -1.2),
          r * 1.2,
          [kes, odun, koyu],
          const [0, 0.72, 1],
        ),
    );
    for (final q in const [0.64, 0.36]) {
      c.drawCircle(
        m,
        r * q,
        _stroke(Paint()..color = const Color(0x995A3014), 0.7),
      );
    }
    c.drawLine(
      m,
      m + Offset(math.cos(i * 2.1), math.sin(i * 2.1)) * r * 0.8,
      _stroke(Paint()..color = const Color(0x995A3014), 0.6),
    );
  }
  // Güverte tahtası.
  el._deri(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-1, -0.6, 97, 3),
        const Radius.circular(1.6),
      ),
    ),
    odun,
    kontur: 0.9,
  );
  c.drawLine(const Offset(1, 0), const Offset(95, 0), _aOyma(0.75, 0.9));
  for (var i = 0; i < 8; i++) {
    c.drawLine(
      Offset(11 + i * 10.6, 0.2),
      Offset(11 + i * 10.6, 2.8),
      _stroke(Paint()..color = const Color(0x8A2A1408), 0.7),
    );
  }
  // Halat bağları.
  for (final x in const [17.5, 78.5]) {
    for (var i = 0; i < 4; i++) {
      final p = Path()
        ..moveTo(x - 3 + i * 2, -1.2)
        ..quadraticBezierTo(x - 1.6 + i * 2, 6, x - 3.4 + i * 2, 12.6);
      c.drawPath(p, _stroke(Paint()..color = _Deri._kontur, 2));
      c.drawPath(p, _stroke(Paint()..color = const Color(0xFFD0A868), 1.2));
    }
  }
  // Kilim: ortadan sarkar.
  final sal = 0.5 * math.sin(t * 1.4);
  final kl = Path()
    ..moveTo(31, -1.6)
    ..lineTo(65, -1.6)
    ..lineTo(65.4 + sal * 0.4, 10)
    ..lineTo(30.6 + sal * 0.4, 10)
    ..close();
  el._deri(kl, const Color(0xFFA82E24), kontur: 0.9);
  for (final (y, r) in const [
    (0.6, Color(0xFFE0A040)),
    (8.6, Color(0xFF2F6F6A)),
  ]) {
    c.drawLine(
      Offset(31.4, y),
      Offset(64.8, y),
      _stroke(Paint()..color = r, 1.2),
    );
  }
  for (var i = 0; i < 4; i++) {
    _mCiz(
      c,
      i.isEven ? _Mo.koc : _Mo.goz,
      Offset(35.4 + i * 8.4 + sal * 0.2, 4.7),
      3,
      a: 1,
    );
  }
  for (var i = 0; i < 12; i++) {
    c.drawLine(
      Offset(32 + i * 2.9 + sal * 0.4, 10),
      Offset(32 + i * 2.9 + sal * 1.4, 12.8),
      _stroke(Paint()..color = const Color(0xFFE0A040), 0.8),
    );
  }
  // Baş direği: koçboynuzu oyma.
  el._deri(
    Path()
      ..moveTo(90, 3)
      ..cubicTo(93, -4, 97, -7, 101, -14)
      ..cubicTo(103, -20, 96, -22, 95, -17)
      ..quadraticBezierTo(98, -18, 97.4, -15)
      ..cubicTo(93, -9, 88, -5, 86, 3)
      ..close(),
    odun,
    kontur: 1,
  );
  el._delik(const Offset(95.4, -8), 0.9);
  if (yat) {
    c.drawLine(
      const Offset(14, -3),
      const Offset(90, -5),
      _stroke(Paint()..color = _Deri._kontur, 3),
    );
    c.drawLine(
      const Offset(14, -3),
      const Offset(90, -5),
      _stroke(Paint()..color = const Color(0xFFA87038), 1.8),
    );
  }
  c.restore();
}

/// Sırık: Sâye'nin elinden suya; [evre] ile dayanır, iter, toplanır.
void _sSirik(Canvas c, Offset el, double evre, double yon, double s) {
  final it = math.sin(evre);
  final d = Offset(-yon * (0.30 + 0.26 * it), 1);
  final n = d / d.distance;
  final a = el - n * 34 * s, b = el + n * (52 + 5 * it) * s;
  c.drawLine(a, b, _stroke(Paint()..color = _Deri._kontur, 3.4 * s));
  c.drawLine(a, b, _stroke(Paint()..color = const Color(0xFFA87038), 2.1 * s));
  for (final q in const [0.16, 0.24]) {
    final o = Offset.lerp(a, b, q)!;
    c.drawCircle(o, 1.4 * s, Paint()..color = const Color(0xFFD8A040));
  }
}

/// Bakır vana: Selçuklu yıldızı çark; [don] dönüşü, [par] gösterilince
/// parlar. Ayağı orijinde, boyu ~30.
void _sVana(Canvas c, double don, double t, {double par = 0}) {
  const bakir = Color(0xFFB06A38), koyu = Color(0xFF6A3A1E);
  final el = _Deri(c, 1, 0.14);
  _rIsik(c, const Offset(0, -19), 34, 0.8 * par);
  el._deri(
    Path()..addRect(const Rect.fromLTRB(-4, -16, 4, 0)),
    bakir,
    kontur: 1,
  );
  for (final y in const [-3.0, -13.6]) {
    el._deri(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(-6.4, y - 1.8, 6.4, y + 1.8),
          const Radius.circular(1),
        ),
      ),
      koyu,
      kontur: 0.8,
    );
    el._delik(Offset(-4.4, y), 0.7);
    el._delik(Offset(4.4, y), 0.7);
  }
  c.save();
  c.translate(0, -20);
  c.rotate(don);
  // Sekiz köşeli jant.
  for (final (r, w, b) in [(10.4, 4.0, _Deri._kontur), (10.4, 2.6, bakir)]) {
    final p = Path();
    for (var i = 0; i <= 16; i++) {
      final a = i * math.pi / 8, rr = i.isEven ? r : r * 0.86;
      i == 0 ? p.moveTo(rr, 0) : p.lineTo(math.cos(a) * rr, math.sin(a) * rr);
    }
    c.drawPath(
      p..close(),
      _stroke(Paint()..color = b, w)..strokeJoin = StrokeJoin.round,
    );
  }
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2 + math.pi / 8;
    final o = Offset(math.cos(a), math.sin(a)) * 9;
    c.drawLine(Offset.zero, o, _stroke(Paint()..color = _Deri._kontur, 3));
    c.drawLine(Offset.zero, o, _stroke(Paint()..color = bakir, 1.7));
  }
  c.drawCircle(Offset.zero, 4.4, Paint()..color = _Deri._kontur);
  c.drawCircle(Offset.zero, 3.6, Paint()..color = const Color(0xFFD89048));
  _mCiz(c, _Mo.yildiz, Offset.zero, 2.6, r: _Deri._kontur);
  c.restore();
}

// ---------------------------------------------------------------- sarnıç

const _sSu = 356.0;

/// Sarnıç: üç sıra sütun, kemerler, yarıktan düşen ışık. [kay] kanal
/// boyunca kayış.
void _sHol(Canvas c, double t, {double kay = 0}) {
  c.drawRect(
    const Rect.fromLTRB(-60, -60, 840, 460),
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(420, 230),
        520,
        const [Color(0x40100604), Color(0x9E140805), Color(0xF00A0403)],
        const [0, 0.55, 1],
      ),
  );
  for (final (s, a, ara, hiz) in const [
    (0.52, 0.34, 88.0, 0.25),
    (0.74, 0.58, 132.0, 0.5),
  ]) {
    final dx = -(kay * hiz) % ara;
    c.save();
    c.translate(dx, 0);
    c.drawPicture(
      _sakli('sarnic sirasi $s', (c) {
        c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, a));
        final ust = 330 * (1 - s) * 0.62;
        final kara = _zTas(ust, _sSu, koyu: 0.5);
        for (var x = -ara * 2; x < 780 + ara * 3; x += ara) {
          final w = 20 * s;
          c.drawRect(
            Rect.fromLTRB(x - w / 2, ust + 30 * s, x + w / 2, _sSu),
            kara,
          );
          c.drawRect(
            Rect.fromLTRB(x - w * 0.9, ust + 22 * s, x + w * 0.9, ust + 32 * s),
            kara,
          );
          c.drawPath(
            Path()
              ..moveTo(x, ust + 24 * s)
              ..quadraticBezierTo(
                x + ara / 2,
                ust - 52 * s,
                x + ara,
                ust + 24 * s,
              )
              ..lineTo(x + ara, -60)
              ..lineTo(x, -60)
              ..close(),
            kara,
          );
        }
        c.restore();
      }),
    );
    c.restore();
    _gSis(c, 240, _sSu, 0.18);
  }
  // Tavandaki yarıktan inen ışık.
  final gx = 470 - kay * 0.5 % 900;
  c.drawPath(
    Path()..addPolygon([
      Offset(gx - 14, -60),
      Offset(gx + 26, -60),
      Offset(gx - 60, _sSu),
      Offset(gx - 190, _sSu),
    ], true),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -40),
        const Offset(0, _sSu),
        const [Color(0x99FFE0A8), Color(0x0DFFE0A8)],
      ),
  );
}

/// Ön sütunlar ve kemerleri.
void _sOn(Canvas c, List<double> xs, {double kay = 0}) {
  c.save();
  c.translate(-kay, 0);
  c.drawPicture(
    _sakli('sarnic on $xs', (c) {
      for (var i = 0; i < xs.length - 1; i++) {
        _aKemer(c, xs[i] + 15, xs[i + 1] - 15, 4, 1);
      }
      for (final x in xs) {
        _aSutun(c, x, 30, 2, _sSu, 1);
        for (var j = 0; j < 5; j++) {
          _mCiz(
            c,
            j.isEven ? _Mo.goz : _Mo.su,
            Offset(x, 96.0 + j * 46),
            6.4,
            a: 0.38,
          );
        }
      }
    }),
  );
  c.restore();
}

/// Kara su: kırık yansımalar.
void _sSuYuzu(Canvas c, double t, {double kay = 0}) {
  c.drawRect(
    const Rect.fromLTRB(-60, _sSu, 840, 460),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, _sSu),
        const Offset(0, 408),
        const [Color(0xE6203028), Color(0xFF060A08)],
      ),
  );
  for (var i = 0; i < 34; i++) {
    final x =
        ((i * 137.0 -
                kay * (0.7 + 0.02 * (i % 5)) +
                9 * math.sin(t * 0.8 + i)) %
            900) -
        50;
    final y = _sSu + 5 + (i * 29 % 38);
    c.drawLine(
      Offset(x, y),
      Offset(x + 12 + (i % 4) * 8, y),
      _aOyma(0.18 + 0.2 * math.sin(t * 1.3 + i * 1.7).abs(), 1.2),
    );
  }
}

/// Taş set: üstü y=350.
void _sSet(Canvas c, double x0, double x1) => c.drawPicture(
  _sakli('sarnic seti $x0 $x1', (c) {
    final r = Rect.fromLTRB(x0, 350, x1, 460);
    c.drawRect(r, _zTas(350, 412, koyu: 0.35));
    c.drawLine(Offset(x0, 350), Offset(x1, 350), _aOyma(0.75, 2));
    c.drawLine(Offset(x1, 350), Offset(x1, 460), _aOyma(0.4, 1.3));
    _mKusak(c, Offset(math.max(x0, -30), 374), Offset(x1 - 10, 374), 20, const [
      _Mo.su,
      _Mo.goz,
    ], a: 0.5);
  }),
);

/// "Saçları yosun gibi dalgalanan bir su iyesi… 'Önce suyu aç.'"
void _sOnceSu(Canvas c, double t, double k) {
  final cik = _gEase(_span(k, 0.10, 0.34)), kol = _gEase(_span(k, 0.60, 0.72));
  _sHol(c, t);
  _sOn(c, const [-30.0, 150.0, 330.0, 730.0, 910.0]);
  const x = 560.0;
  _rIsik(c, const Offset(x, 280), 230, 0.7 * cik, const Color(0xFFBFE8D4));
  _sSuYuzu(c, t);
  _sSet(c, -60, 430);
  c.save();
  c.translate(92, 350);
  c.scale(2.1);
  _sVana(c, 0, t, par: kol);
  c.restore();
  // Sudan yükselir; belden aşağısı suyun içinde seçilir.
  void iye() {
    c.save();
    c.translate(x, _sSu - 14 + 190 * (1 - cik) + 3 * math.sin(t * 1.1));
    c.scale(-3.0, 3.0);
    _sSuIyesi(
      c,
      t,
      aci: -0.02,
      kalk: kol,
      bak: 0.5 + 0.5 * kol,
      bas: 0.04 * math.sin(t * 0.9) + 0.06 * kol,
      goz: math.pow(math.sin(t * 0.8 + 1).abs(), 0.05).toDouble(),
    );
    c.restore();
  }

  c.save();
  c.clipRect(const Rect.fromLTRB(-60, -60, 840, _sSu + 1));
  iye();
  c.restore();
  c.save();
  c.clipRect(const Rect.fromLTRB(430, _sSu + 1, 840, 460));
  _katman2(c, 0.34, iye);
  c.restore();
  _wHalka(c, const Offset(x, _sSu + 8), t, 0.9, w: 130);
  _wSicra(c, const Offset(x, _sSu), _span(k, 0.10, 0.28), s: 1.2);
  // Sözü bitince Sâye vanaya döner, çevirir.
  final git = _gEase(_span(k, 0.80, 0.98));
  _agSaye(c, Offset(_agLerp(330, 262, git), 354), 1.85, t, 1, flip: k > 0.80);
}

/// "'Gözüne bakanı taşa çevirir.' Sâye gözlerini yumup geçti."
void _sIkiBas(Canvas c, double t, double k) {
  final ac = _gEase(_span(k, 0.26, 0.40)) * (1 - _gEase(_span(k, 0.90, 0.98)));
  _sHol(c, t);
  _sOn(c, const [-110.0, 60.0, 720.0, 890.0]);
  // Başların üstüne oturmuş iki kısa sütun: biri yan, biri ters.
  for (final (x, ust) in const [(276.0, 236.0), (520.0, 232.0)]) {
    c.drawPicture(
      _sakli('medusa sutunu $x', (c) {
        _aSutun(c, x, 44, 2, ust, 1);
      }),
    );
  }
  _sSet(c, -60, 840);
  void bas(double x, double y, double rot, double e) {
    _rIsik(c, Offset(x, y), 130, 0.30 + 0.35 * ac, const Color(0xFFD8F0C0));
    c.save();
    c.translate(x, y);
    c.rotate(rot);
    c.scale(2.0);
    _sMedusa(
      c,
      t + e,
      guc: 0.35 + 0.6 * ac,
      goz: ac,
      gerin: _span(k, 0.20, 0.27) * (1 - ac),
    );
    c.restore();
  }

  bas(276, 292, -math.pi / 2, 0);
  bas(520, 300, math.pi, 3);
  // Bakışları kesişen iki soluk huzme.
  if (ac > 0) {
    for (final (a, q) in const [
      (Offset(276, 292), -0.42),
      (Offset(520, 300), math.pi + 0.42),
    ]) {
      final d = Offset(math.cos(q), math.sin(q)), n = Offset(-d.dy, d.dx);
      c.drawPath(
        Path()
          ..addPolygon([a, a + d * 420 + n * 70, a + d * 420 - n * 70], true),
        Paint()
          ..shader = ui.Gradient.linear(a, a + d * 420, [
            const Color(0xFFD8F0C0).withValues(alpha: 0.42 * ac),
            const Color(0x00D8F0C0),
          ]),
      );
    }
  }
  final x = _agLerp(40, 150, _span(k, 0.02, 0.22)) + 560 * _span(k, 0.46, 0.96);
  _agSaye(
    c,
    Offset(x, 354),
    1.75,
    t,
    1,
    jar: 1 - 0.7 * _span(k, 0.40, 0.46) * (1 - _span(k, 0.92, 0.97)),
  );
  // Yumduğu gözleri: ışığı kısılmış avucunun ardında, ince bir tül iner.
  final yum = _span(k, 0.42, 0.48) * (1 - _span(k, 0.90, 0.95));
  if (yum > 0) {
    for (var i = 0; i < 3; i++) {
      final q = (t * 0.6 + i / 3) % 1;
      c.drawCircle(
        Offset(x + 6, 262),
        22 + 16 * q,
        _stroke(_hole(0.4 * yum * (1 - q)), 1.2),
      );
    }
  }
}

/// "Bir sala atlayıp karanlık kanallardan kaçtı… bir merdiven…"
void _sSalla(Canvas c, double t, double k) {
  final bin = _gEase(_span(k, 0.30, 0.42)), git = _gEase(_span(k, 0.42, 0.94));
  final kay = 1500 * git;
  _sHol(c, t, kay: kay);
  _sOn(c, const [
    -20.0,
    210.0,
    470.0,
    760.0,
    1050.0,
    1340.0,
    1620.0,
    1880.0,
    2140.0,
    2400.0,
  ], kay: kay);
  // Ardındaki nefes: iki göz.
  final kb = _span(k, 0.03, 0.10) * (1 - _span(k, 0.44, 0.56));
  if (kb > 0) {
    c.save();
    c.translate(-kay * 0.6, 0);
    _wKarabasan(
      c,
      Offset(40, 372),
      1.15,
      t,
      uzan: 0.35 + 0.4 * _span(k, 0.20, 0.34),
      a: 0.95 * kb,
    );
    c.restore();
  }
  // Merdiven: yukarıda yanan şehir.
  final mx = 640 + 1500 - kay;
  if (mx < 900) {
    _rIsik(c, Offset(mx + 150, 90), 330, 0.9, const Color(0xFFFF9A48));
    c.save();
    c.translate(mx, 0);
    c.drawPicture(
      _sakli('sarnic merdiveni', (c) {
        for (var i = 0; i < 12; i++) {
          final r = Rect.fromLTRB(i * 22.0, 350 - i * 22.0, 420, 460);
          c.drawRect(r, _zTas(90, 380, koyu: 0.3));
          c.drawLine(r.topLeft, r.topRight, _aOyma(0.75, 1.6));
          c.drawLine(r.topLeft, r.topLeft.translate(0, 22), _aOyma(0.35, 1.1));
        }
        for (var i = 0; i < 5; i++) {
          _mCiz(
            c,
            i.isEven ? _Mo.yildiz : _Mo.goz,
            Offset(60 + i * 44.0, 366 - i * 44.0),
            9,
            a: 0.55,
          );
        }
      }),
    );
    _aAlev(c, const Offset(250, 88), 0.5, t, 0.9, 141);
    c.restore();
  }
  _sSuYuzu(c, t, kay: kay);
  c.save();
  c.translate(-kay, 0);
  _sSet(c, -60, 330);
  c.restore();
  const sx = 372.0, u = 2.05;
  final inis = _span(k, 0.95, 1.0);
  final y = _sSu - 5 + 2.4 * math.sin(t * 1.4);
  c.save();
  c.translate(sx, y);
  c.rotate(0.012 * math.sin(t * 1.4 + 1));
  _sSal(c, 96 * u, t, yat: bin < 1);
  c.restore();
  // Yarılan suyun izi.
  for (var i = 0; i < 6; i++) {
    final q = (t * 0.9 + i / 6) % 1;
    c.drawLine(
      Offset(sx - 6 - 110 * q, y + 20 + 8 * q),
      Offset(sx - 26 - 130 * q, y + 20 + 9 * q),
      _stroke(_hole(0.55 * (1 - q) * (git > 0 && git < 1 ? 1 : 0.2)), 1.6),
    );
  }
  final o = bin < 1
      ? Offset(
          _agLerp(_agLerp(120, 262, _span(k, 0.14, 0.30)), sx + 92, bin),
          354 - 46 * math.sin(math.pi * bin) + (y - 354) * bin,
        )
      : Offset(sx + 92, y);
  if (bin >= 1 && inis <= 0) {
    _sSirik(c, o + const Offset(34, -52), t * 2.1, 1, 1.8);
  }
  PerdeSaye.riding = bin > 0;
  _agSaye(
    c,
    o,
    1.7,
    t,
    1,
    flip: k > 0.05 && k < 0.13,
    raise: bin >= 1 ? 0.5 : 0,
  );
  PerdeSaye.riding = false;
}
