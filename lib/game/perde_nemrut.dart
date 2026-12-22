part of 'perde.dart';

// Nemrut Dağı: karda yatan taş başlar, Antiochos'un kibri; ardından gün
// doğumu perdesi: Nemrud'un sandığı, ateşin gül bahçesi, sivrisinek, taş dev.

const _dAntiochos = _DeriLook(
  kaftan: Color(0xFF8E3A2A),
  astar: Color(0xFFE0B050),
  salvar: Color(0xFF2F5A6B),
  cizme: Color(0xFFB8803A),
  baslik: _DBaslik.tac,
  baslikRenk: Color(0xFFE8B850),
  sakal: _DSakal.yok,
  sakalRenk: Color(0xFF5A3418),
  pelerin: Color(0xFF3E5A7A),
  genis: 1.1,
);
const _dTanri = _DeriLook(
  kaftan: Color(0xFFC89A58),
  astar: Color(0xFF8A4A24),
  salvar: Color(0xFFC08A50),
  kusak: Color(0xFFE0B050),
  cizme: Color(0xFF8A5A2C),
  baslik: _DBaslik.acik,
  sakalRenk: Color(0xFF8A5A2C),
  pelerin: Color(0xFFB07A34),
  genis: 1.2,
);
const _dNemrud = _DeriLook(
  kaftan: Color(0xFF5A2A5E),
  astar: Color(0xFFE0A83E),
  salvar: Color(0xFF7A2A24),
  cizme: Color(0xFF8A5A24),
  baslik: _DBaslik.tac,
  baslikRenk: Color(0xFFF0C050),
  sakal: _DSakal.uzun,
  sakalRenk: Color(0xFF241410),
  pelerin: Color(0xFF9A2A24),
  uzun: true,
  genis: 1.3,
);
const _dIbrahim = _DeriLook(
  kaftan: Color(0xFFF6EBD0),
  astar: Color(0xFFE0C080),
  salvar: Color(0xFFE8D8B4),
  kusak: Color(0xFFD9A441),
  cizme: Color(0xFFC0904A),
  baslikRenk: Color(0xFFFFF8E8),
  sakal: _DSakal.yok,
  uzun: true,
  nurlu: true,
);
const _dBasat = _DeriLook(
  kaftan: Color(0xFFB06A2C),
  astar: Color(0xFFD9A441),
  salvar: Color(0xFF6A3A24),
  baslik: _DBaslik.bork,
  baslikRenk: Color(0xFF8A5A2C),
);

void _nemrutPerdesi(Canvas c, double time, double u) {
  _mTakim = const [_Mo.yildiz, _Mo.cinte];
  _P._c = c;
  void sahne(double k, void Function() ciz) {
    final a = _gA(u, k);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _tUyanis(c, time, u));
  sahne(1, () => _tElSikisma(c, time, u));
  sahne(2, () => _tTepe(c, time, u));
  sahne(3, () => _tGozyasi(c, time, u));
  sahne(4, () => _tFenerler(c, time, u));
}

// ------------------------------------------------------------------ taş

Paint _tTas(double y0, double y1, {double koyu = 0, double a = 1}) =>
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, y0), Offset(0, y1), [
        Color.lerp(
          const Color(0xFF94623A),
          const Color(0xFF3A2012),
          koyu,
        )!.withValues(alpha: a),
        Color.lerp(
          const Color(0xFF422414),
          const Color(0xFF180B06),
          koyu,
        )!.withValues(alpha: a),
      ]);

Paint _tCizgi(double w, [double a = 0.8]) =>
    _stroke(Paint()..color = const Color(0xFF2E1A10).withValues(alpha: a), w)
      ..strokeJoin = StrokeJoin.round;

/// Boyalı tasvirleri taş kabartmaya çeviren süzgeç.
const _tKabartma = ColorFilter.matrix([
  0.62, 0.62, 0.40, 0, 42, //
  0.50, 0.52, 0.34, 0, 30, //
  0.38, 0.40, 0.28, 0, 20, //
  0, 0, 0, 1, 0, //
]);

/// Nemrut'un taş başı, karşıdan. Çenesi orijinde, boyu 200. [tur] 0 kral
/// (uzun taç), 1 sakallı tanrı, 2 kartal, 3 tanrıça.
void _tBasCiz(Canvas c, int tur, double koyu) {
  final tas = _tTas(-200, 10, koyu: koyu);
  void p(Path y, [double w = 1.8]) {
    c.drawPath(y, tas);
    c.drawPath(y, _tCizgi(w));
  }

  if (tur == 2) {
    // Kartal: çatık alın, iri gaga, boyun tüyleri.
    p(
      Path()
        ..moveTo(-52, 6)
        ..cubicTo(-60, -50, -52, -112, -24, -134)
        ..quadraticBezierTo(0, -146, 24, -134)
        ..cubicTo(52, -112, 60, -50, 52, 6)
        ..close(),
    );
    for (var j = 0; j < 4; j++) {
      for (var i = 0; i < 6; i++) {
        final x = -42.0 + i * 17 + (j.isOdd ? 8 : 0);
        if (x.abs() < 20 && j < 2) continue;
        c.drawArc(
          Rect.fromLTWH(x - 8, -52.0 + j * 14, 16, 15),
          0,
          math.pi,
          false,
          _tCizgi(1.2, 0.55),
        );
      }
    }
    for (final y in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(y * 6, -100)
          ..quadraticBezierTo(y * 24, -116, y * 44, -104)
          ..quadraticBezierTo(y * 26, -106, y * 8, -90)
          ..close(),
        _tCizgi(1.6)..style = PaintingStyle.fill,
      );
      c.drawCircle(Offset(y * 25, -94), 7, _tCizgi(1.8));
    }
    p(
      Path()
        ..moveTo(-15, -98)
        ..quadraticBezierTo(0, -110, 15, -98)
        ..cubicTo(19, -72, 10, -46, 0, -32)
        ..cubicTo(-10, -46, -19, -72, -15, -98)
        ..close(),
      2,
    );
    c.drawPath(
      Path()
        ..moveTo(-12, -64)
        ..quadraticBezierTo(0, -58, 12, -64),
      _tCizgi(1.4),
    );
    return;
  }
  // Saç bukleleri.
  for (final y in const [-1.0, 1.0]) {
    for (var j = 0; j < 6; j++) {
      for (var i = 0; i < 2; i++) {
        final o = Offset(y * (39 + i * 8 - j * 0.6), -98 + j * 14.0);
        final q = Path()..addOval(Rect.fromCircle(center: o, radius: 8.6));
        p(q, 1.4);
        c.drawArc(
          Rect.fromCircle(center: o, radius: 4.4),
          0.6,
          4.2,
          false,
          _tCizgi(1.1, 0.6),
        );
      }
    }
  }
  // Boyun kırığı ve yüz.
  p(
    Path()
      ..moveTo(-26, -14)
      ..lineTo(-30, 8)
      ..lineTo(-12, 4)
      ..lineTo(2, 11)
      ..lineTo(18, 5)
      ..lineTo(31, 9)
      ..lineTo(26, -14)
      ..close(),
  );
  p(
    Path()
      ..moveTo(0, -2)
      ..cubicTo(-22, -3, -37, -30, -38, -62)
      ..cubicTo(-39, -94, -30, -112, 0, -113)
      ..cubicTo(30, -112, 39, -94, 38, -62)
      ..cubicTo(37, -30, 22, -3, 0, -2)
      ..close(),
    2,
  );
  if (tur == 1) {
    // Sakal: dalga dalga.
    final s = Path()
      ..moveTo(-36, -52)
      ..cubicTo(-34, -18, -26, 6, 0, 12)
      ..cubicTo(26, 6, 34, -18, 36, -52)
      ..quadraticBezierTo(22, -36, 0, -38)
      ..quadraticBezierTo(-22, -36, -36, -52)
      ..close();
    p(s);
    c.save();
    c.clipPath(s);
    for (var i = -4; i <= 4; i++) {
      c.drawPath(
        Path()
          ..moveTo(i * 8.0, -46)
          ..quadraticBezierTo(i * 8.0 + 6, -28, i * 6.0, -14)
          ..quadraticBezierTo(i * 6.0 - 6, -2, i * 4.0, 12),
        _tCizgi(1.3, 0.6),
      );
    }
    c.restore();
  }
  switch (tur) {
    case 0:
      // Kommagene tacı: yukarı genişleyen beş sivri dilim, kartal ve yıldız
      // kabartmaları, yanlardan inen kanatlar.
      final t = Path()..moveTo(-42, -102);
      t.lineTo(-50, -168);
      for (var i = 0; i < 5; i++) {
        final x = -42.0 + i * 21;
        t
          ..lineTo(x, -206.0 - (i == 2 ? 10 : 0) + (i - 2).abs() * 4)
          ..lineTo(x + 10.5, -176);
      }
      t
        ..lineTo(50, -168)
        ..lineTo(42, -102)
        ..quadraticBezierTo(0, -114, -42, -102)
        ..close();
      p(t, 2.2);
      p(
        Path()
          ..moveTo(-44, -98)
          ..quadraticBezierTo(0, -110, 44, -98)
          ..lineTo(45, -114)
          ..quadraticBezierTo(0, -127, -45, -114)
          ..close(),
        1.8,
      );
      for (var i = 0; i < 7; i++) {
        final o = Offset(-34.0 + i * 11.4, -112.0 - 4 + (i - 3).abs() * 1.7);
        c.drawPath(
          Path()
            ..moveTo(o.dx, o.dy - 5)
            ..lineTo(o.dx + 4, o.dy)
            ..lineTo(o.dx, o.dy + 5)
            ..lineTo(o.dx - 4, o.dy)
            ..close(),
          _tCizgi(1.2),
        );
      }
      for (final x in const [-27.0, 0.0, 27.0]) {
        for (var i = 0; i < 8; i++) {
          final q = i * math.pi / 4;
          c.drawLine(
            Offset(x, -148),
            Offset(x + math.cos(q) * 8, -148 + math.sin(q) * 8),
            _tCizgi(1.2, 0.65),
          );
        }
      }
    case 1:
      p(
        Path()
          ..moveTo(-40, -96)
          ..cubicTo(-46, -128, -26, -146, 0, -147)
          ..cubicTo(26, -146, 46, -128, 40, -96)
          ..quadraticBezierTo(0, -116, -40, -96)
          ..close(),
      );
      for (var i = -3; i <= 3; i++) {
        c.drawPath(
          Path()
            ..moveTo(i * 5.0, -145)
            ..quadraticBezierTo(i * 15.0, -128, i * 12.4, -106),
          _tCizgi(1.2, 0.55),
        );
      }
    default:
      // Tanrıça: meyve sepeti gibi yüksek başlık.
      p(
        Path()
          ..moveTo(-34, -104)
          ..lineTo(-40, -150)
          ..quadraticBezierTo(0, -164, 40, -150)
          ..lineTo(34, -104)
          ..quadraticBezierTo(0, -116, -34, -104)
          ..close(),
      );
      for (var i = 0; i < 5; i++) {
        c.drawCircle(
          Offset(-25.0 + i * 12.4, -134.0 - 3 + (i - 2).abs() * 1.8),
          5.6,
          _tCizgi(1.2, 0.7),
        );
      }
  }
  // Kaş kemeri ve burun; ucu kırık.
  for (final y in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(y * 6, -76)
        ..quadraticBezierTo(y * 18, -87, y * 32, -78),
      _tCizgi(2.6),
    );
  }
  p(
    Path()
      ..moveTo(-5, -76)
      ..lineTo(-9.5, -46)
      ..quadraticBezierTo(-4, -41, 2, -44)
      ..lineTo(9.5, -47)
      ..lineTo(5, -76)
      ..close(),
    1.5,
  );
  // Çatlaklar, likenler.
  c.drawPath(
    Path()
      ..moveTo(30, -100)
      ..lineTo(22, -84)
      ..lineTo(27, -66)
      ..lineTo(18, -52),
    _tCizgi(1.4, 0.7),
  );
  c.drawPath(
    Path()
      ..moveTo(-34, -40)
      ..lineTo(-25, -30)
      ..lineTo(-27, -18),
    _tCizgi(1.3, 0.6),
  );
  for (var i = 0; i < 26; i++) {
    c.drawCircle(
      Offset((i * 47 % 72) - 36.0, -8.0 - (i * 29 % 92)),
      0.7 + (i % 3) * 0.4,
      _tCizgi(1, 0.32)..style = PaintingStyle.fill,
    );
  }
}

/// Taş baş ve canlanan yüzü. [goz] göz kapakları (0 kapalı), [bak] bakış,
/// [soz] konuşma, [yas] sağ gözünden süzülen damla (0-1).
void _tBas(
  Canvas c,
  Offset cene,
  double h,
  int tur,
  double time, {
  double goz = 0,
  double bak = 0,
  double soz = 0,
  double rot = 0,
  double koyu = 0,
  double yas = 0,
  double kar = 1,
}) {
  c.save();
  c.translate(cene.dx, cene.dy);
  c.rotate(rot);
  c.scale(h / 200);
  c.drawPicture(_sakli('tas bas $tur $koyu', (c) => _tBasCiz(c, tur, koyu)));
  if (tur != 2) {
    for (final y in const [-1.0, 1.0]) {
      final m = Offset(y * 18.5, -67);
      final kirp = 1 - math.pow(math.sin(time * 0.7), 40).toDouble();
      final ac = goz * kirp;
      final yuv = Path()
        ..moveTo(m.dx - 11.5, m.dy)
        ..quadraticBezierTo(
          m.dx,
          m.dy - 11.5 * math.max(0.12, ac),
          m.dx + 11.5,
          m.dy,
        )
        ..quadraticBezierTo(
          m.dx,
          m.dy + 8.5 * math.max(0.25, ac),
          m.dx - 11.5,
          m.dy,
        )
        ..close();
      if (ac > 0.05) {
        c.drawCircle(
          m,
          22,
          Paint()
            ..shader = ui.Gradient.radial(m, 22, [
              const Color(0xFFFFE8A8).withValues(alpha: 0.55 * ac),
              const Color(0x00FFE8A8),
            ]),
        );
        c.drawPath(yuv, Paint()..color = const Color(0xFFFFF2CC));
        c.save();
        c.clipPath(yuv);
        final g = m.translate(bak * 5.4, 0.6);
        c.drawCircle(g, 5.6, Paint()..color = const Color(0xFF7A4A20));
        c.drawCircle(g, 2.9, Paint()..color = const Color(0xFF1A0C06));
        c.drawCircle(
          g.translate(-1.5, -1.7),
          1.2,
          Paint()..color = const Color(0xFFFFFFFF),
        );
        c.restore();
      } else {
        c.drawPath(yuv, _tTas(-80, -55, koyu: 0.25 + koyu * 0.6));
      }
      c.drawPath(yuv, _tCizgi(1.8));
    }
    // Ağız.
    if (tur != 1) {
      final ag =
          soz *
          (0.5 + 0.5 * math.sin(time * 7.3)) *
          (0.6 + 0.4 * math.sin(time * 3.1));
      c.drawPath(
        Path()
          ..moveTo(-13, -26)
          ..quadraticBezierTo(-5, -32, 0, -29)
          ..quadraticBezierTo(5, -32, 13, -26)
          ..quadraticBezierTo(0, -20 + 9 * ag, -13, -26)
          ..close(),
        Paint()
          ..color = Color.lerp(
            const Color(0xFF8A6448),
            const Color(0xFF2A140C),
            math.min(1, ag * 2),
          )!,
      );
      c.drawPath(
        Path()
          ..moveTo(-13, -26)
          ..quadraticBezierTo(-5, -32, 0, -29)
          ..quadraticBezierTo(5, -32, 13, -26)
          ..quadraticBezierTo(0, -20 + 9 * ag, -13, -26)
          ..close(),
        _tCizgi(1.5),
      );
      c.drawPath(
        Path()
          ..moveTo(-8, -16 + 5 * ag)
          ..quadraticBezierTo(0, -13 + 5 * ag, 8, -16 + 5 * ag),
        _tCizgi(1.2, 0.5),
      );
    }
    if (yas > 0) {
      final k = _gEase(yas);
      final o = Offset(-20 - 4 * k, -60 + 52 * k);
      c.drawLine(const Offset(-19, -60), o, _stroke(_hole(0.7), 2.2));
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - 7)
          ..cubicTo(o.dx + 5, o.dy, o.dx + 4, o.dy + 5, o.dx, o.dy + 5)
          ..cubicTo(o.dx - 4, o.dy + 5, o.dx - 5, o.dy, o.dx, o.dy - 7)
          ..close(),
        _hole(1),
      );
    }
  }
  if (kar > 0) {
    // Başına konmuş kar.
    final ust = tur == 0 ? -168.0 : (tur == 2 ? -134.0 : -146.0);
    final w = tur == 0 ? 49.0 : 27.0;
    c.drawPath(
      Path()
        ..moveTo(-w, ust + 5)
        ..quadraticBezierTo(-w * 0.6, ust - 11, -w * 0.2, ust - 4)
        ..quadraticBezierTo(w * 0.2, ust - 14, w * 0.6, ust - 5)
        ..quadraticBezierTo(w * 0.9, ust - 6, w, ust + 5)
        ..quadraticBezierTo(w * 0.5, ust + 9, 0, ust + 4)
        ..quadraticBezierTo(-w * 0.5, ust + 10, -w, ust + 5)
        ..close(),
      Paint()..color = const Color(0xFFDCA260).withValues(alpha: 0.95 * kar),
    );
  }
  c.restore();
}

/// Dibine yığılmış kar.
void _tKarYigin(Canvas c, Offset o, double w, double h) {
  final p = Path()
    ..moveTo(o.dx - w, o.dy + 12)
    ..cubicTo(
      o.dx - w * 0.7,
      o.dy - h * 0.4,
      o.dx - w * 0.4,
      o.dy - h,
      o.dx - w * 0.1,
      o.dy - h * 0.7,
    )
    ..cubicTo(
      o.dx + w * 0.2,
      o.dy - h * 1.2,
      o.dx + w * 0.6,
      o.dy - h * 0.5,
      o.dx + w,
      o.dy + 12,
    )
    ..close();
  c.drawPath(
    p,
    Paint()
      ..shader = ui.Gradient.linear(
        o.translate(0, -h),
        o.translate(0, 12),
        const [Color(0xFFD89C58), Color(0xFF4E2C16)],
      ),
  );
  c.drawPath(
    Path()
      ..moveTo(o.dx - w * 0.6, o.dy - 1)
      ..quadraticBezierTo(o.dx - w * 0.2, o.dy - h * 0.4, o.dx + w * 0.3, o.dy),
    _stroke(Paint()..color = const Color(0x668A5E40), 1),
  );
}

/// Tümülüs: kırma taştan koni. [yigin] 0-1 yükselişi.
void _tTumulus(
  Canvas c,
  double x,
  double dip,
  double w,
  double h, {
  double uzak = 0,
}) {
  c.drawPicture(
    _sakli('tumulus $x $dip $w $h $uzak', (c) {
      final p = Path()
        ..moveTo(x - w, dip + 30)
        ..lineTo(x - w, dip)
        ..cubicTo(
          x - w * 0.55,
          dip - h * 0.42,
          x - w * 0.12,
          dip - h * 0.98,
          x,
          dip - h,
        )
        ..cubicTo(
          x + w * 0.12,
          dip - h * 0.98,
          x + w * 0.55,
          dip - h * 0.42,
          x + w,
          dip,
        )
        ..lineTo(x + w, dip + 30)
        ..close();
      Color r(int v) => Color.lerp(Color(v), const Color(0xFFCB8E58), uzak)!;
      c.drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(x - w * 0.5, dip - h),
            Offset(x + w * 0.5, dip),
            [r(0xFF5E3820), r(0xFF24120A)],
          ),
      );
      c.save();
      c.clipPath(p);
      for (var j = 0; j < 22; j++) {
        final y = dip - h + j * h / 20;
        for (var i = 0; i < 40; i++) {
          final xx = x - w + i * w / 19 + (j.isOdd ? w / 38 : 0);
          c.drawArc(
            Rect.fromLTWH(xx, y, w / 21, h / 26),
            math.pi,
            math.pi,
            false,
            _stroke(
              Paint()
                ..color = const Color(0xFFFFC27A).withValues(
                  alpha:
                      (0.10 + 0.10 * ((i * 7 + j) % 3) / 2) * (1 - uzak * 0.7),
                ),
              1,
            ),
          );
        }
      }
      // Kar: tepede örtü, yamaçta düzensiz öbekler.
      double n(double v) => PerdePainter._noise1(v + x) * 2 - 1;
      final ka = Path()..moveTo(x - w, dip - h - 20);
      for (var i = 0; i <= 40; i++) {
        final xx = x - w * 0.5 + w * i / 40;
        ka.lineTo(
          xx,
          dip - h * 0.80 + n(i * 0.8) * h * 0.07 + n(i * 2.1) * h * 0.03,
        );
      }
      ka
        ..lineTo(x + w, dip - h - 20)
        ..close();
      final kr = Paint()..color = r(0xFFD89C58).withValues(alpha: 0.86);
      c.drawPath(ka, kr);
      for (var i = 0; i < 15; i++) {
        final t = 0.30 + 0.62 * ((i * 37 % 100) / 100);
        final xx = x + w * t * (((i * 61 % 100) / 50) - 1) * 0.86;
        final yy = dip - h * (1 - t) + 6;
        final b = 9.0 + (i * 13 % 14);
        c.drawPath(
          Path()
            ..moveTo(xx - b, yy)
            ..quadraticBezierTo(
              xx - b * 0.3,
              yy - b * 0.34,
              xx + b * 0.4,
              yy - b * 0.1,
            )
            ..quadraticBezierTo(xx + b, yy, xx + b * 1.3, yy + b * 0.16)
            ..quadraticBezierTo(xx + b * 0.2, yy + b * 0.36, xx - b, yy)
            ..close(),
          kr,
        );
      }
      c.restore();
      c.drawPath(p, _aOyma(0.4 * (1 - uzak * 0.6), 1.1));
    }),
  );
}

double _tYer(double x) => 350 + 4 * math.sin(x / 80) + 2.2 * math.sin(x / 29);

/// Doğu yamacı: gök, tümülüs, kar.
void _tArka(Canvas c, double time, {double gece = 0.6, double yildiz = 1}) {
  _dGece(c, gece, time, yildiz: (22 * yildiz).round());
  _tTumulus(c, 410, 350, 330, 262, uzak: 0.34);
  _gSis(c, 236, 352, 0.6);
}

// ------------------------------------------------------------------ 0

/// "Karların içinde kocaman taş başlar yatıyordu."
void _tUyanis(Canvas c, double time, double u) {
  _tArka(c, time);
  // Uzakta, aşağıda Fırat: ay ışığında kıvrılır.
  final konus = _span(u, 0.0, 0.40);
  _dKarYer(c, _tYer, koyu: 0.28);
  _tBas(c, const Offset(92, 352), 118, 3, time, rot: -0.16);
  _tKarYigin(c, const Offset(92, 356), 66, 18);
  _tBas(c, const Offset(684, 350), 138, 1, time, rot: 0.13);
  _tKarYigin(c, const Offset(690, 356), 78, 20);
  _tBas(c, const Offset(568, 344), 92, 2, time, rot: 0.05, koyu: 0.12);
  _tKarYigin(c, const Offset(566, 350), 54, 14);
  final goz = _gEase(_span(u, 0.72, 0.80));
  final tit = _span(u, 0.70, 0.74) * (1 - _span(u, 0.78, 0.84));
  _tBas(
    c,
    Offset(424 + 1.2 * tit * math.sin(time * 50), 348),
    226,
    0,
    time,
    rot: -0.05,
    goz: goz,
    bak: -0.9 * goz,
    kar: 1 - 0.8 * goz,
  );
  _tKarYigin(c, const Offset(424, 356), 104, 24);
  if (goz > 0 && goz < 1 || tit > 0) {
    // Uyanınca tacından dökülen kar.
    for (var i = 0; i < 18; i++) {
      final k = (_span(u, 0.72, 0.86) * 1.4 - i * 0.02).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      c.drawCircle(
        Offset(372.0 + i * 6.2, 158 + 190 * k * k),
        3 - 1.4 * k,
        Paint()..color = const Color(0xFFDCA260),
      );
    }
  }
  // Sâye kanatlarıyla süzülüp konar, sonra irkilir.
  final x = _agLerp(-50, 232, 1 - (1 - konus) * (1 - konus));
  final y0 = _tYer(232) + 3;
  final irk = _gEase(_span(u, 0.76, 0.80));
  if (konus < 1) {
    _wingedSaye(
      c,
      Offset(x, 110 + (y0 - 110) * konus * konus),
      1.75,
      time,
      1,
      spread: 0.5,
      flap: 0.2,
      rot: 0.06,
      fly: true,
    );
  } else {
    _wingedSaye(
      c,
      Offset(232 - 26 * irk, y0),
      1.75,
      time,
      1,
      spread: 0.95,
      size: 0.72,
      flap: 0.02,
      fly: false,
    );
  }
  _dKar(c, time, 0, 0.8, n: 40);
}

// ------------------------------------------------------------------ 1

/// "Bir zamanlar tanrılarla el sıkışır, kendimi onlardan sayardım."
void _tElSikisma(Canvas c, double time, double u) {
  _tArka(c, time, gece: 0.5);
  _dKarYer(c, _tYer, koyu: 0.24);
  // Kabartma taşı.
  const r = Rect.fromLTRB(428, 62, 730, 352);
  final tas = Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left + 5, r.top + 16)
    ..lineTo(r.left + 40, r.top + 2)
    ..lineTo(r.right - 66, r.top)
    ..lineTo(r.right - 24, r.top + 20)
    ..lineTo(r.right, r.top + 62)
    ..lineTo(r.right - 2, r.bottom)
    ..close();
  c.drawPath(tas, _tTas(r.top, r.bottom, koyu: 0.10));
  c.save();
  c.clipPath(tas);
  for (var i = 0; i < 60; i++) {
    c.drawCircle(
      Offset(r.left + (i * 83 % 300), r.top + (i * 57 % 290)),
      0.8 + (i % 3) * 0.5,
      _tCizgi(1, 0.25)..style = PaintingStyle.fill,
    );
  }
  c.restore();
  c.drawPath(tas, _tCizgi(2.4));
  c.drawPath(
    Path()..addRect(const Rect.fromLTRB(446, 84, 712, 336)),
    _tCizgi(1.6, 0.6),
  );
  c.drawPath(
    Path()
      ..moveTo(700, 128)
      ..lineTo(676, 162)
      ..lineTo(690, 204)
      ..lineTo(668, 236),
    _tCizgi(1.8, 0.7),
  );
  // Kabartmadakiler: anlatıldıkça renk gelir, el sıkışırlar.
  final can = _gEase(_span(u, 1.24, 1.42)) * (1 - _gEase(_span(u, 1.80, 1.92)));
  final sal = 0.10 * math.sin(time * 4.4) * can;
  final kral = _DeriPose(
    egim: 0.02,
    bas: -0.10 * can,
    omuzOn: 1.30 + sal,
    dirsekOn: 0.18,
    omuzArka: -0.15,
    ayakOn: const Offset(7, 0),
  );
  final tanri = _DeriPose(
    omuzOn: 1.25 + sal,
    dirsekOn: 0.18,
    omuzArka: -0.2,
    ayakOn: const Offset(7, 0),
  );
  void ikisi() {
    _Deri.ciz(c, const Offset(516, 332), 196, _dAntiochos, kral);
    _Deri.ciz(c, const Offset(646, 332), 200, _dTanri, tanri, flip: true);
  }

  c.saveLayer(null, Paint()..colorFilter = _tKabartma);
  ikisi();
  c.restore();
  if (can > 0) _katman2(c, can, ikisi);
  if (can > 0) {
    const m = Offset(581, 186);
    c.drawCircle(
      m,
      120,
      Paint()
        ..shader = ui.Gradient.radial(m, 120, [
          const Color(0xFFFFE8B0).withValues(alpha: 0.40 * can),
          const Color(0x00FFE8B0),
        ]),
    );
  }
  _tKarYigin(c, const Offset(580, 356), 170, 15);
  final soz = _span(u, 1.05, 1.09) * (1 - _span(u, 1.92, 1.95));
  _tBas(
    c,
    const Offset(286, 350),
    232,
    0,
    time,
    rot: -0.05 + 0.006 * math.sin(time * 3) * soz,
    goz: 1,
    bak: _span(u, 1.22, 1.28) * 1.8 - 0.9 - 1.8 * _span(u, 1.84, 1.9),
    soz: soz,
    kar: 0.2,
  );
  _tKarYigin(c, const Offset(286, 358), 104, 24);
  _agSaye(c, Offset(104, _tYer(104) + 3), 1.75, time, 1);
  _dKar(c, time, 0, 0.7, n: 30);
}

// ------------------------------------------------------------------ 2

/// Tahtta oturan taş tanrı; başı ayrıca çizilir ([bas] null ise başsız).
void _tHeykel(Canvas c, double x, double dip, double h, double koyu) {
  c.drawPicture(
    _sakli('heykel $x $dip $h $koyu', (c) {
      c.save();
      c.translate(x, dip);
      c.scale(h / 150);
      final tas = _tTas(-150, 0, koyu: koyu);
      void p(Path y) {
        c.drawPath(y, tas);
        c.drawPath(y, _tCizgi(1.8));
      }

      // Taht, gövde, dizler, ayaklar: bloklar üst üste.
      p(Path()..addRect(const Rect.fromLTRB(-46, -128, 46, 0)));
      p(
        Path()
          ..moveTo(-34, -146)
          ..quadraticBezierTo(0, -158, 34, -146)
          ..lineTo(41, -78)
          ..lineTo(-41, -78)
          ..close(),
      );
      p(
        Path()
          ..moveTo(-39, -82)
          ..lineTo(39, -82)
          ..lineTo(43, -52)
          ..lineTo(-43, -52)
          ..close(),
      );
      for (final y in const [-1.0, 1.0]) {
        p(Path()..addRect(Rect.fromLTRB(y * 22 - 14, -54, y * 22 + 14, -8)));
        p(Path()..addRect(Rect.fromLTRB(y * 22 - 16, -10, y * 22 + 16, 2)));
        // Kollar dizlerde.
        c.drawPath(
          Path()
            ..moveTo(y * 31, -138)
            ..lineTo(y * 34, -96)
            ..lineTo(y * 20, -70),
          _tCizgi(2, 0.7),
        );
      }
      for (var i = -3; i <= 3; i++) {
        c.drawPath(
          Path()
            ..moveTo(i * 8.0, -142)
            ..quadraticBezierTo(i * 7.0 + 5, -112, i * 9.0, -84),
          _tCizgi(1.2, 0.5),
        );
      }
      c.restore();
    }),
  );
}

/// "Tepeye taş üstüne taş yığdırdım, altına yattım… Başım omzumdan
/// yuvarlandı."
void _tTepe(Canvas c, double time, double u) {
  final sars = _span(u, 2.55, 2.58) * (1 - _span(u, 2.78, 2.90));
  _dGece(c, 0.42, time, yildiz: 14);
  c.save();
  c.translate(
    4.6 * sars * math.sin(time * 47),
    3 * sars * math.sin(time * 39 + 1),
  );
  // Tümülüs taş taş yükselir.
  final yig = _gEase(_span(u, 2.03, 2.40));
  const dip = 342.0;
  c.save();
  c.clipRect(const Rect.fromLTRB(-60, -60, 840, dip + 4));
  c.translate(0, 262 * (1 - yig));
  _tTumulus(c, 226, dip, 300, 270);
  c.restore();
  if (yig < 1) {
    for (var i = 0; i < 30; i++) {
      final k = (time * 1.1 + i * 0.137) % 1;
      final x = 226 + ((i * 61 % 200) - 100) * (1.0 - 0.5 * yig);
      final yer = dip - 262 * yig * (1 - (x - 226).abs() / 300);
      final y = -20 + (yer + 20) * k * k;
      c.save();
      c.translate(x, y);
      c.rotate(k * 7 + i);
      c.drawRect(
        const Rect.fromLTWH(-5, -4, 10, 8),
        Paint()..color = const Color(0xFF8A684A),
      );
      c.drawRect(const Rect.fromLTWH(-5, -4, 10, 8), _tCizgi(1.1));
      c.restore();
    }
  }
  // Altındaki mezar odası: kral uzanmış, başında bir kandil.
  final oda = _gEase(_span(u, 2.34, 2.46));
  if (oda > 0) {
    _katman2(c, oda, () {
      final o = RRect.fromRectAndCorners(
        const Rect.fromLTRB(126, 254, 328, 336),
        topLeft: const Radius.circular(34),
        topRight: const Radius.circular(34),
      );
      c.drawRRect(
        o,
        Paint()
          ..shader = ui.Gradient.radial(const Offset(160, 290), 160, const [
            Color(0xFFF0B868),
            Color(0xFF6A3A1C),
          ]),
      );
      c.drawRRect(o, _tCizgi(3));
      c.drawRect(const Rect.fromLTRB(150, 312, 312, 334), _tTas(300, 336));
      c.drawRect(const Rect.fromLTRB(150, 312, 312, 334), _tCizgi(1.6));
      _Deri.ciz(
        c,
        const Offset(232, 362),
        142,
        _dAntiochos,
        const _DeriPose(omuzOn: 0.5, dirsekOn: 1.5, omuzArka: 0.3),
        rot: -math.pi / 2,
        mihver: const Offset(0, -46),
      );
      _aAlev(c, const Offset(142, 300), 0.16, time, 1, 7);
    });
  }
  // Teras ve oturan tanrılar.
  c.drawRect(
    const Rect.fromLTRB(-60, dip, 840, 440),
    _tTas(dip, 400, koyu: 0.45),
  );
  for (var i = 0; i < 9; i++) {
    c.drawLine(
      Offset(430.0 + i * 44, dip),
      Offset(424.0 + i * 47, 420),
      _tCizgi(1.2, 0.5),
    );
  }
  _aSet(c, const Rect.fromLTRB(420, dip - 8, 860, dip + 14), 1);
  const kisi = [(486.0, 3), (582.0, 0), (678.0, 1), (766.0, 2)];
  final dus = _span(u, 2.60, 2.95);
  for (final (x, tur) in kisi) {
    final k = tur == 0 ? 0.0 : 0.16;
    _tHeykel(c, x, dip - 8, tur == 0 ? 142 : 122, k);
    final hb = tur == 0 ? 118.0 : 94.0;
    final omuz = dip - 8 - (tur == 0 ? 143.0 : 123.0);
    if (tur != 0 || dus <= 0) {
      _tBas(
        c,
        Offset(x, omuz + 4),
        hb,
        tur,
        time,
        koyu: k,
        kar: 0,
        rot: 0.03 * sars * math.sin(time * 31 + x),
      );
    }
  }
  // Tozlar.
  if (sars > 0) {
    for (var i = 0; i < 16; i++) {
      final k = (time * 0.9 + i * 0.13) % 1;
      c.drawCircle(
        Offset(440 + (i * 71 % 360) + 12 * k, dip - 6 - 50 * k),
        7 + 18 * k,
        Paint()
          ..color = const Color(0xFFC8A078)
              .withValues(alpha: 0.35 * sars * (1 - k)),
      );
    }
  }
  if (dus > 0) {
    // Başı omzundan kayar, basamağa çarpar, karın içine yuvarlanır.
    const om = Offset(582, dip - 147);
    final Offset p;
    final double q;
    if (dus < 0.55) {
      final t = dus / 0.55;
      p = Offset(om.dx - 74 * t, om.dy + (dip - 6 - om.dy) * t * t);
      q = -1.9 * t;
    } else {
      final t = (dus - 0.55) / 0.45;
      p = Offset(
        om.dx - 74 - 98 * _gEase(t),
        dip -
            6 +
            40 * _gEase(t) -
            26 * math.sin(math.pi * math.min(1, t * 1.4)),
      );
      q = -1.9 - 4.5 * _gEase(t);
    }
    c.save();
    c.translate(p.dx, p.dy - 34);
    c.rotate(q);
    _tBas(c, const Offset(0, 38), 112, 0, time, kar: 0);
    c.restore();
  }
  c.restore();
}

// ------------------------------------------------------------------ 3

/// "Gemiden çaldıkları ışığı doğu terasında, gün doğarken yakacaklar."
void _tGozyasi(Canvas c, double time, double u) {
  _tArka(c, time, gece: 0.5);
  // Doğu terası: sunak, çevresinde fenerler; anlattıkça belirir.
  final gor = _gEase(_span(u, 3.36, 3.52));
  if (gor > 0) {
    _katman2(c, gor, () {
      const m = Offset(646, 176);
      c.drawCircle(
        m,
        170,
        Paint()
          ..shader = ui.Gradient.radial(m, 170, [
            const Color(0xFFFFE0A0).withValues(alpha: 0.75),
            const Color(0x00FFE0A0),
          ]),
      );
      for (final (l, t, w) in const [
        (548.0, 268.0, 196.0),
        (576.0, 244.0, 140.0),
        (606.0, 206.0, 80.0),
      ]) {
        final r = Rect.fromLTRB(l, t, l + w, 350);
        c.drawRect(r, _tTas(t, 350, koyu: 0.22));
        c.drawRect(r, _tCizgi(1.8));
      }
      _aAlev(c, const Offset(646, 206), 0.62, time, 1, 13);
      // Çalınan ışık tek bir küre olur.
      for (var i = 0; i < 14; i++) {
        final k = (time * 0.35 + i / 14) % 1;
        final q = i * 2.4 + time;
        c.drawCircle(
          m + Offset(math.cos(q), math.sin(q) * 0.6) * (95 * (1 - k)),
          2.6 * k + 0.6,
          _hole(0.9 * math.sin(math.pi * k)),
        );
      }
      for (final (x, sol, f) in const [
        (556.0, false, 0.1),
        (738.0, true, 0.6),
      ]) {
        _tKandilci(c, Offset(x, 268), 1.5, time, f, sol: sol);
      }
    });
  }
  _dKarYer(c, _tYer, koyu: 0.24);
  final soz = _span(u, 3.26, 3.30) * (1 - _span(u, 3.92, 3.95));
  _tBas(
    c,
    const Offset(330, 348),
    300,
    0,
    time,
    rot: -0.05,
    goz: 0.72,
    bak: -0.8 + 1.6 * _span(u, 3.36, 3.42) - 1.4 * _span(u, 3.78, 3.84),
    soz: soz,
    kar: 0.2,
    yas: _span(u, 3.05, 3.24) * (1 - _span(u, 3.30, 3.34)),
  );
  _tKarYigin(c, const Offset(330, 360), 134, 30);
  _agSaye(c, Offset(112, _tYer(112) + 3), 1.85, time, 1);
  _dKar(c, time, 0, 0.7, n: 30);
}

/// Boyalı Kandilci: ayakları [ayak]'ta.
void _tKandilci(
  Canvas c,
  Offset ayak,
  double s,
  double time,
  double faz, {
  bool sol = false,
  double yuru = 0,
  double isik = 1,
  double? don,
}) {
  if (!ShadowArt.ready) return;
  // Dönerken kâğıt gibi incelir.
  var yon = don ?? (sol ? -1.0 : 1.0);
  if (yon.abs() < 0.12) yon = yon < 0 ? -0.12 : 0.12;
  final sal = 0.055 * math.sin(time * 1.6 + faz * 9);
  final art = guardLampArt(faz % 1.0, yuru, 0, 0, sal, illustrated: true);
  final d = (art - guardArtFeet) * (guardArtScale * s);
  final l = ayak + Offset(d.dx * yon, d.dy);
  final r = 24.0 * s;
  c.drawCircle(
    l,
    r,
    Paint()
      ..shader = ui.Gradient.radial(l, r, [
        Cartoon.danger.withValues(alpha: 0.5 * isik),
        Cartoon.danger.withValues(alpha: 0),
      ]),
  );
  c.save();
  c.translate(ayak.dx, ayak.dy);
  c.scale(s * yon, s);
  drawShadowGuard(
    c,
    feet: Offset.zero,
    phase: faz % 1.0,
    weight: yuru,
    run: 0,
    lean: 0,
    lampAngle: sal,
    doubt: 0,
    flameTime: time,
    silhouette: true,
    deri: true,
    ink: PerdePainter._ink,
    rim: Cartoon.danger.withValues(alpha: 0.4),
    eye: Cartoon.danger,
    lampGlass: Cartoon.danger.withValues(alpha: 0.95),
  );
  c.restore();
}

// ------------------------------------------------------------------ 4

/// "Başların arasında fenerler kıpırdadı. Kandilciler buradaydı!"
void _tFenerler(Canvas c, double time, double u) {
  _tArka(c, time, gece: 0.75);
  // Uzakta sırtı aşan fenerler.
  for (var i = 0; i < 5; i++) {
    final k = _span(u, 4.22 + i * 0.03, 4.95 + i * 0.03);
    if (k <= 0) continue;
    final x = 700 - i * 34 - 120 * k;
    _katman2(c, math.min(1, k * 6), () {
      _tKandilci(
        c,
        Offset(x, 344 - 130 * math.max(0, 1 - (x - 410).abs() / 330) * 0.8),
        0.8,
        time,
        -x / 0.8 / illustratedGuardStride(0),
        sol: true,
        yuru: 1,
      );
    });
  }
  _gSis(c, 260, 352, 0.6);
  _dKarYer(c, _tYer, koyu: 0.42);
  // Büyük Kandilciler başların ardından çıkar.
  final gel = _gEase(_span(u, 4.28, 4.62));
  void iri(double x0, double x1, double s, bool sol) {
    final x = _agLerp(x0, x1, gel);
    _tKandilci(
      c,
      Offset(x, _tYer(x) - 2),
      s,
      time,
      (sol ? -x : x) / s / illustratedGuardStride(0),
      sol: sol,
      yuru: 1 - _span(u, 4.54, 4.64),
    );
  }

  iri(890, 598, 3.0, true);
  iri(960, 716, 2.6, true);
  _tBas(c, const Offset(684, 352), 132, 1, time, rot: 0.13);
  _tKarYigin(c, const Offset(690, 358), 78, 20);
  _tBas(c, const Offset(92, 354), 118, 3, time, rot: -0.16);
  _tKarYigin(c, const Offset(92, 358), 66, 18);
  final kork = _gEase(_span(u, 4.34, 4.44));
  _tBas(
    c,
    const Offset(404, 350),
    226,
    0,
    time,
    rot: -0.05,
    goz: 1,
    bak: -0.8 + 1.8 * kork,
    soz: _span(u, 4.04, 4.07) * (1 - _span(u, 4.24, 4.27)),
    kar: 0.2,
  );
  _tKarYigin(c, const Offset(404, 358), 104, 24);
  // Sâye geri çekilir, başın gölgesine siner.
  final x = _agLerp(212, 262, _span(u, 4.50, 4.72));
  _agSaye(
    c,
    Offset(x, _tYer(x) + 3),
    1.75,
    time,
    1,
    jar: 1 - 0.75 * _span(u, 4.46, 4.56),
    kneel: _gEase(_span(u, 4.76, 4.86)),
  );
  _dKar(c, time, 0, 0.7, n: 30);
}

// ================================================================ gün doğumu

void _gunDogumuPerdesi(Canvas c, double time, double u) {
  _mTakim = const [_Mo.yildiz, _Mo.cinte];
  _P._c = c;
  void sahne(double k, void Function() ciz) {
    final a = _gA(u, k);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _tPusu(c, time, u));
  sahne(1, () => _tSandik(c, time, u));
  sahne(2, () => _tGulBahcesi(c, time, u));
  sahne(3, () => _tSinek(c, time, u));
  sahne(4, () => _tDevDogar(c, time, u));
  sahne(5, () => _tKostu(c, time, u));
}

/// Anlatan baş ile ardına sinmiş Sâye: önde, solda.
void _tAnlatan(
  Canvas c,
  double time, {
  double soz = 1,
  double bak = 0.9,
  double gul = 0,
}) {
  final yer = Path()
    ..moveTo(-60, 356)
    ..quadraticBezierTo(90, 340, 236, 358)
    ..quadraticBezierTo(300, 368, 372, 440)
    ..lineTo(-60, 440)
    ..close();
  c.drawPath(
    yer,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 344),
        const Offset(0, 410),
        const [Color(0xFF6E4022), Color(0xFF5A3A28)],
      ),
  );
  _agSaye(c, const Offset(46, 353), 1.45, time, 1, kneel: 1 - gul, smile: gul);
  _tBas(
    c,
    const Offset(160, 356),
    178,
    0,
    time,
    rot: -0.04,
    goz: 1,
    bak: bak,
    soz: soz,
    kar: 0.2,
  );
  _tKarYigin(c, const Offset(160, 362), 84, 19);
}

/// Şafak: doğudan yükselen ışık.
void _tSafak(Canvas c, double g, {Offset m = const Offset(660, 330)}) {
  c.drawCircle(
    m,
    430,
    Paint()
      ..shader = ui.Gradient.radial(
        m,
        430,
        [
          const Color(0xFFFFF0C0).withValues(alpha: 0.85 * g),
          const Color(0xFFF8A858).withValues(alpha: 0.45 * g),
          const Color(0x00F8A858),
        ],
        const [0, 0.4, 1],
      ),
  );
}

/// Doğu terası: basamaklı taş sunak.
void _tTeras(Canvas c, {double x = 520}) {
  c.drawPicture(
    _sakli('teras $x', (c) {
      for (final (i, (l, t)) in [
        (x - 60, 322.0),
        (x, 296.0),
        (x + 44, 270.0),
      ].indexed) {
        final r = Rect.fromLTRB(l, t, 900, 460);
        c.drawRect(r, _tTas(t, 420, koyu: 0.26 + 0.04 * i));
        c.drawRect(r, _tCizgi(2));
        for (var k = 0; k < 9; k++) {
          c.drawLine(
            Offset(l + 26 + k * 44, t),
            Offset(l + 26 + k * 44, t + 26),
            _tCizgi(1.2, 0.5),
          );
        }
      }
    }),
  );
}

// ------------------------------------------------------------------ d0

/// "Bu dağın bir adı daha var. Nemrud."
void _tPusu(Canvas c, double time, double u) {
  _tSafak(c, 0.25);
  _tArka(c, time, gece: 0.62);
  _tTeras(c);
  for (final (i, x) in const [604.0, 668.0, 732.0].indexed) {
    final y = x + 16 * math.sin(time * 0.35 + i * 2);
    final hiz = math.cos(time * 0.35 + i * 2);
    final sol = hiz < 0;
    _tKandilci(
      c,
      Offset(y, 270),
      1.7,
      time,
      (sol ? -y : y) / 1.7 / illustratedGuardStride(0),
      don: (hiz * 7).clamp(-1.0, 1.0).toDouble(),
      yuru: math.min(1, hiz.abs() * 5),
    );
  }
  _dKarYer(c, (x) => x < 470 ? _tYer(x) : 460, koyu: 0.4);
  // Kayaların ardı.
  final gir = _gEase(_span(u, 0.03, 0.20));
  final x = _agLerp(250, 116, gir);
  _tBas(
    c,
    const Offset(300, 352),
    236,
    0,
    time,
    rot: -0.05,
    goz: 1,
    bak: -0.9,
    soz: _span(u, 0.24, 0.28) * (1 - _span(u, 0.93, 0.96)),
    kar: 0.2,
  );
  _tKarYigin(c, const Offset(300, 360), 108, 24);
  _agSaye(
    c,
    Offset(x, _tYer(x) + 4),
    1.75,
    time,
    1,
    flip: gir < 0.98,
    kneel: _gEase(_span(u, 0.22, 0.30)),
    jar: 1 - 0.4 * _span(u, 0.2, 0.3),
  );
  _tBas(c, const Offset(34, 366), 128, 1, time, rot: -0.2, koyu: 0.3);
  _tKarYigin(c, const Offset(34, 370), 76, 18);
  _dKar(c, time, 0, 0.5, n: 22);
}

// ------------------------------------------------------------------ d1

/// Yandan uçan kartal: iri kanat, sarı gaga; boyu ~60.
void _tKartal(Canvas c, Offset o, double s, double f, {bool sol = false}) {
  final v = math.sin(f);
  final el = _Deri(c, 1);
  c.save();
  c.translate(o.dx, o.dy - 3 * s * v);
  c.scale(sol ? -s : s, s);
  void kanat(double g, double kx) {
    for (var i = 8; i >= 0; i--) {
      final t = i / 8;
      c.save();
      c.translate(kx - 4 * t, -3);
      c.rotate(-math.pi / 2 - 0.5 - 0.34 * t + 1.05 * (1 - v) * 0.8 - 0.75 * t);
      final b = 40 - 15 * t;
      el._deri(
        Path()
          ..moveTo(0, -2.6)
          ..quadraticBezierTo(b * 0.6, -5, b, 0)
          ..quadraticBezierTo(b * 0.6, 4.4, 0, 2.6)
          ..close(),
        Color.lerp(
          i.isEven ? const Color(0xFF8A5A2C) : const Color(0xFF6A4020),
          const Color(0xFF2A160C),
          g,
        )!,
        kontur: 0.8,
      );
      c.restore();
    }
  }

  kanat(0.45, 5);
  el._deri(
    Path()
      ..moveTo(-14, -2)
      ..lineTo(-34, -5)
      ..lineTo(-36, 2)
      ..lineTo(-33, 8)
      ..lineTo(-13, 6)
      ..close(),
    const Color(0xFFD8B078),
  );
  el._deri(
    Path()
      ..moveTo(-16, 0)
      ..cubicTo(-8, -9, 8, -10, 16, -8)
      ..cubicTo(22, -4, 14, 9, 0, 10)
      ..cubicTo(-8, 10, -14, 6, -16, 0)
      ..close(),
    const Color(0xFF7A4A24),
  );
  el._deri(
    Path()
      ..moveTo(12, -7)
      ..cubicTo(14, -15, 26, -16, 29, -9)
      ..cubicTo(29, -4, 22, 1, 14, 2)
      ..close(),
    const Color(0xFFE8D0A0),
  );
  c.drawPath(
    Path()
      ..moveTo(28, -11)
      ..quadraticBezierTo(37, -11, 36, -2)
      ..quadraticBezierTo(32, -5, 27, -4.6)
      ..close(),
    Paint()..color = const Color(0xFFD8942C),
  );
  c.drawCircle(const Offset(23.5, -9.4), 1.4, Paint()..color = _Deri._kontur);
  kanat(0, 1);
  c.restore();
}

/// Yay ve ok: el ortasında; [ger] kirişin gerilmesi.
void _tYay(
  Canvas c,
  Offset el,
  double aci,
  double s,
  double ger, {
  bool ok = true,
}) {
  c.save();
  c.translate(el.dx, el.dy);
  c.rotate(aci);
  c.scale(s);
  final kiris = Path()
    ..moveTo(-8, -34)
    ..lineTo(-8 - 24 * ger, 0)
    ..lineTo(-8, 34);
  c.drawPath(kiris, _stroke(Paint()..color = const Color(0xFFF0DCB0), 1.1));
  final yay = Path()
    ..moveTo(-8, -34)
    ..cubicTo(-2, -26, 7, -14, 3, 0)
    ..cubicTo(7, 14, -2, 26, -8, 34);
  c.drawPath(yay, _stroke(Paint()..color = _Deri._kontur, 5.4));
  c.drawPath(yay, _stroke(Paint()..color = const Color(0xFFA8622C), 3.4));
  if (ok) _tOk(c, Offset(-8 - 24 * ger + 48, 0), 0, 1);
  c.restore();
}

void _tOk(Canvas c, Offset uc, double aci, double s, {bool kan = false}) {
  c.save();
  c.translate(uc.dx, uc.dy);
  c.rotate(aci);
  c.scale(s);
  c.drawLine(
    const Offset(-48, 0),
    const Offset(-4, 0),
    _stroke(Paint()..color = const Color(0xFF6A3A1C), 2),
  );
  c.drawPath(
    Path()
      ..moveTo(2, 0)
      ..lineTo(-9, -4.6)
      ..lineTo(-6, 0)
      ..lineTo(-9, 4.6)
      ..close(),
    Paint()..color = kan ? const Color(0xFFB02418) : const Color(0xFF5A5450),
  );
  for (final y in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(-48, 0)
        ..lineTo(-54, y * 5)
        ..lineTo(-43, y * 5)
        ..lineTo(-37, 0)
        ..close(),
      Paint()..color = const Color(0xFFC8432E),
    );
  }
  c.restore();
}

/// Nemrud'un kenti: basamaklı kuleler, mazgallı surlar (minaresiz çağ).
void _tBabil(Canvas c, double y, double a) {
  c.saveLayer(
    Rect.fromLTRB(-80, y - 190, 860, 480),
    Paint()..color = Color.fromRGBO(0, 0, 0, a),
  );
  c.translate(0, y);
  c.drawPicture(
    _sakli('babil', (c) {
      final ink = _ink(1);
      c.drawRect(const Rect.fromLTRB(-80, -24, 860, 200), ink);
      for (var x = -80.0; x < 860; x += 15) {
        c.drawRect(Rect.fromLTWH(x, -31, 8, 9), ink);
      }
      for (final (x, w, n) in const [
        (120.0, 190.0, 5),
        (430.0, 270.0, 7),
        (716.0, 170.0, 4),
      ]) {
        for (var i = 0; i < n; i++) {
          final g = w * (1 - i / (n + 0.6));
          c.drawRect(
            Rect.fromLTRB(x - g / 2, -24.0 - (i + 1) * 21, x + g / 2, 0),
            ink,
          );
        }
        c.drawPath(
          Path()
            ..moveTo(x - 9, -24)
            ..lineTo(x - 5, -24.0 - n * 21)
            ..lineTo(x + 5, -24.0 - n * 21)
            ..lineTo(x + 9, -24)
            ..close(),
          _hole(0.5),
        );
      }
      for (final x in const [20.0, 268.0, 590.0, 806.0]) {
        c.drawRect(Rect.fromLTRB(x - 13, -72, x + 13, 0), ink);
        for (final d in const [-13.0, -4.0, 5.0]) {
          c.drawRect(Rect.fromLTWH(x + d, -79, 7, 8), ink);
        }
      }
    }),
  );
  c.restore();
}

/// "Dört kartalı bir sandığa bağladı, önlerine et astı…"
void _tSandik(Canvas c, double time, double u) {
  final yuk = _gEase(_span(u, 1.05, 1.74));
  _tSafak(c, 0.3 + 0.3 * yuk, m: const Offset(560, 120));
  // Aşağıda küçülen kuleli kent.
  _tBabil(c, 372 + 150 * yuk, 0.34);
  _kBulutlar(c, 60 + 60 * yuk, 170, 0.05, time * 6, tohum: 42, ara: 1.9);
  final m = Offset(
    540 + 5 * math.sin(time * 1.1),
    330 - 118 * yuk + 6 * math.sin(time * 2.3),
  );
  final egr = 0.03 * math.sin(time * 1.4);
  _kBulutlar(c, 470 - 178 * yuk, 210, 0.2, time * 9, tohum: 43, ara: 0.9);
  c.save();
  c.translate(m.dx, m.dy);
  c.rotate(egr);
  // Direkler, uçlarında et; kartallar ona uzanır.
  for (final y in const [-1.0, 1.0]) {
    final u0 = Offset(y * 60, -10), u1 = Offset(y * 128, -172);
    c.drawLine(u0, u1, _stroke(Paint()..color = _Deri._kontur, 6));
    c.drawLine(u0, u1, _stroke(Paint()..color = const Color(0xFF8A5628), 3.8));
    c.drawLine(
      u1,
      u1.translate(y * 8, 20),
      _stroke(Paint()..color = const Color(0xFF3A1E10), 1.4),
    );
    _Deri(c, 1)
      .._deri(
        Path()..addOval(
          Rect.fromCenter(
            center: u1.translate(y * 9, 32),
            width: 17,
            height: 25,
          ),
        ),
        const Color(0xFFC03A28),
      )
      .._deri(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: u1.translate(y * 9, 17),
              width: 5,
              height: 9,
            ),
            const Radius.circular(2),
          ),
        ),
        const Color(0xFFF0DCB8),
      );
    for (final (k, dx, dy) in const [(0, 158.0, -92.0), (1, 102.0, -58.0)]) {
      final o = Offset(y * dx, dy + 5 * math.sin(time * 2.7 + k * 2 + y));
      c.drawLine(
        Offset(y * 58, 4),
        o.translate(0, 6),
        _stroke(Paint()..color = const Color(0xFF3A1E10), 1.6),
      );
      _tKartal(c, o, 0.98, time * 8.4 + k * 1.7 + y, sol: y < 0);
    }
  }
  // Nemrud: yayını göğe gerer.
  final ger = _gEase(_span(u, 1.62, 1.78)) * (1 - _span(u, 1.80, 1.805));
  final at = _gEase(_span(u, 1.54, 1.64));
  final p = _DeriPose(
    egim: -0.08 * at,
    bas: -0.12 - 0.34 * at,
    omuzOn: 0.7 + 1.55 * at,
    dirsekOn: 0.5 - 0.42 * at,
    omuzArka: 0.4 + 1.6 * at - 0.5 * ger,
    dirsekArka: 0.6 + 0.8 * ger,
    etek: 0.06 * math.sin(time * 1.8),
  );
  const f = Offset(-6, 6);
  _Deri.ciz(c, f, 134, _dNemrud, p);
  _tYay(
    c,
    _Deri.el(f, 134, _dNemrud, p),
    0.15 - 1.15 * at,
    0.9,
    ger,
    ok: u < 1.80,
  );
  // Sandık: oymalı, demir kuşaklı.
  final el = _Deri(c, 1);
  el._deri(
    Path()
      ..moveTo(-66, -34)
      ..lineTo(66, -34)
      ..lineTo(58, 26)
      ..lineTo(-58, 26)
      ..close(),
    const Color(0xFFA05A28),
    kontur: 1.8,
  );
  for (final x in const [-40.0, 0.0, 40.0]) {
    el._deri(
      Path()..addRect(Rect.fromLTRB(x - 5, -35, x + 5, 27)),
      const Color(0xFF8A7458),
    );
  }
  el
    .._sira(const Offset(-58, -26), const Offset(58, -26), 13, 1.5)
    .._lale(const Offset(-20, 0), 9)
    .._lale(const Offset(20, 0), 9);
  c.restore();
  if (u >= 1.80) {
    final k = _span(u, 1.80, 1.92);
    _tOk(c, m + Offset(60 + 190 * k, -150 - 260 * k), -0.98, 0.95);
  }
  _kBulutlar(c, 520 - 190 * yuk, 280, 0.6, time * 14, tohum: 44, ara: 0.75);
  _tAnlatan(c, time);
}

// ------------------------------------------------------------------ d2

/// Gül: kat kat taç yapraklar.
void _tGul(Canvas c, Offset o, double r, double ac, int t) {
  if (ac <= 0.02) return;
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(ac);
  c.rotate(t * 0.7);
  final renk = [
    const Color(0xFFB8302C),
    const Color(0xFFD85A50),
    const Color(0xFFE8948A),
  ][t % 3];
  for (final (k, n) in const [(1.0, 6), (0.66, 5), (0.36, 4)]) {
    for (var i = 0; i < n; i++) {
      final q = i / n * 2 * math.pi + k * 2;
      final m = Offset(math.cos(q), math.sin(q)) * r * k * 0.55;
      c.drawCircle(
        m,
        r * k * 0.52,
        Paint()
          ..color = Color.lerp(const Color(0xFF6A1412), renk, k * 0.6 + 0.4)!,
      );
      c.drawCircle(
        m,
        r * k * 0.52,
        _stroke(Paint()..color = const Color(0x884A0C0A), 0.7),
      );
    }
  }
  c.drawCircle(Offset.zero, r * 0.16, Paint()..color = const Color(0xFFF8D880));
  c.restore();
}

/// "Ona boyun eğmeyen İbrahim Peygamber'i ateşe attırdı. Ama ateş bir gül
/// bahçesine döndü."
void _tGulBahcesi(Canvas c, double time, double u) {
  final gul = _gEase(_span(u, 2.60, 2.80));
  final yan = _gEase(_span(u, 2.28, 2.38)) * (1 - gul);
  _tSafak(c, 0.35 + 0.5 * gul, m: const Offset(600, 210));
  _tBabil(c, 352, 0.24);
  _gSis(c, 250, 352, 0.6);
  c.drawRect(
    const Rect.fromLTRB(-60, 348, 840, 440),
    _tTas(348, 410, koyu: 0.35),
  );
  // Nemrud'un balkonu.
  _aSet(c, const Rect.fromLTRB(268, 300, 408, 330), 1);
  c.drawRect(
    const Rect.fromLTRB(282, 330, 394, 350),
    _tTas(320, 352, koyu: 0.3),
  );
  // Kanlı ok düşer, kral böbürlenir.
  final ok = _span(u, 2.03, 2.14);
  final bob = _span(u, 2.14, 2.18) * (1 - _gEase(_span(u, 2.26, 2.32)));
  final emir =
      _gEase(_span(u, 2.27, 2.32)) * (1 - _gEase(_span(u, 2.58, 2.66)));
  final sas = _gEase(_span(u, 2.64, 2.72));
  final np = _DeriPose(
    egim: -0.10 * bob + 0.03 * emir - 0.12 * sas,
    bas: -0.26 * bob + 0.02 * math.sin(time * 1.3) + 0.16 * sas,
    omuzOn: 0.35 + 2.1 * bob + 1.25 * emir + 0.9 * sas,
    dirsekOn: 0.5 - 0.3 * bob - 0.3 * emir + 0.7 * sas,
    omuzArka: -0.1 + 1.9 * bob + 0.7 * sas,
    dirsekArka: 0.3,
    etek: 0.04 * math.sin(time * 1.4),
  );
  _Deri.ciz(c, const Offset(330, 302), 168, _dNemrud, np);
  if (ok > 0 && u < 2.3) {
    _tOk(
      c,
      Offset(432 - 14 * ok, -30 + 376 * ok * ok),
      math.pi / 2 +
          0.05 +
          (ok >= 1
              ? 0.05 * math.sin(time * 30) * (1 - _span(u, 2.14, 2.17))
              : 0),
      1.05,
      kan: true,
    );
  }
  const m = Offset(606, 348);
  // Odun yığını ve ateş; ateş güle döner.
  if (gul < 1) {
    final el = _Deri(c, 1);
    _katman2(c, 1 - gul, () {
      for (var j = 0; j < 3; j++) {
        for (var i = 0; i < 6 - j; i++) {
          final o = Offset(m.dx - 88 + i * 36 + j * 18, m.dy - 4 - j * 11);
          el._deri(
            el._uzuv(o, o.translate(34, -3), 6, 5),
            const Color(0xFF7A4A26),
          );
        }
      }
    });
  }
  for (var i = 0; i < 6; i++) {
    final x = m.dx - 100 + i * 40.0;
    if (yan > 0.02) {
      _aAlev(
        c,
        Offset(x, m.dy - 6),
        (1.1 + 0.5 * math.sin(i * 1.9).abs()) * yan,
        time,
        1,
        50 + i,
      );
    }
  }
  // Nurdan bir insan: yüzü görünmez.
  final ib = _span(u, 2.36, 2.46);
  if (ib > 0) {
    c.drawCircle(
      m.translate(0, -80),
      170,
      Paint()
        ..shader = ui.Gradient.radial(m.translate(0, -80), 170, [
          const Color(0xFFFFF6D8).withValues(alpha: (0.5 + 0.35 * gul) * ib),
          const Color(0x00FFF6D8),
        ]),
    );
    _Deri.ciz(
      c,
      m.translate(0, -2),
      152,
      _dIbrahim,
      _DeriPose(
        omuzOn: 0.65 + 0.3 * gul,
        dirsekOn: 1.0 - 0.3 * gul,
        omuzArka: 0.55 + 0.25 * gul,
        dirsekArka: 0.9 - 0.2 * gul,
        etek: 0.03 * math.sin(time * 1.2),
      ),
      nur: 0.92,
      flip: true,
      a: ib,
    );
  }
  // Güller, yapraklar, bülbül.
  if (gul > 0) {
    for (var i = 0; i < 30; i++) {
      final x = m.dx - 150 + (i * 53 % 300);
      final h = 16.0 + (i * 37 % 56) * (1 - (x - m.dx).abs() / 260);
      final a = _gEase((gul * 1.7 - (x - m.dx).abs() / 240).clamp(0.0, 1.0));
      if (a <= 0) continue;
      final o = Offset(
        x + 2 * math.sin(time * 1.2 + i),
        m.dy + 8 - h * a + (i % 3) * 4,
      );
      c.drawPath(
        Path()
          ..moveTo(x, m.dy + 14)
          ..quadraticBezierTo(x + 5, m.dy - h * 0.4, o.dx, o.dy),
        _stroke(Paint()..color = const Color(0xFF3E5A2C), 2),
      );
      for (final y in const [-1.0, 1.0]) {
        c.save();
        c.translate(x + 2, m.dy + 6 - h * 0.45 * a);
        c.rotate(y > 0 ? -0.5 : math.pi + 0.5);
        c.drawOval(
          Rect.fromLTWH(0, -2.6, 11 * a, 5.2),
          Paint()..color = const Color(0xFF5A7A38),
        );
        c.restore();
      }
      _tGul(c, o, 8.5 + (i % 3) * 1.6, a, i);
    }
    for (var i = 0; i < 18; i++) {
      final k = (time * 0.22 + i / 18) % 1;
      c.save();
      c.translate(
        m.dx - 170 + (i * 71 % 340) + 18 * math.sin(time + i),
        90 + 250 * k,
      );
      c.rotate(time * 1.4 + i);
      c.drawOval(
        const Rect.fromLTWH(-4, -2.4, 8, 4.8),
        Paint()
          ..color = const Color(0xFFD85A50)
              .withValues(alpha: 0.9 * gul * math.sin(math.pi * k)),
      );
      c.restore();
    }
  }
  _tAnlatan(c, time);
}

// ------------------------------------------------------------------ d3

/// Sivrisinek: ince uzun, kanatları seçilmeyecek kadar hızlı.
void _tSivrisinek(
  Canvas c,
  Offset o,
  double s,
  double time, {
  bool sol = true,
}) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(sol ? -s : s, s);
  c.rotate(0.18);
  final k = _stroke(Paint()..color = const Color(0xFF241410), 1.1);
  for (final (x, y) in const [(-2.0, 12.0), (3.0, 13.0), (7.0, 11.0)]) {
    c.drawPath(
      Path()
        ..moveTo(x, 2)
        ..lineTo(x - 6, 7)
        ..lineTo(x - 3, y + 1.5 * math.sin(time * 9 + x)),
      k,
    );
  }
  for (final q in const [-0.5, -0.95]) {
    c.save();
    c.translate(1, -2);
    c.rotate(q + 0.3 * math.sin(time * 70));
    c.drawOval(
      const Rect.fromLTWH(-23, -4, 24, 8),
      Paint()..color = const Color(0xFFFFF4D8).withValues(alpha: 0.62),
    );
    c.drawOval(
      const Rect.fromLTWH(-23, -4, 24, 8),
      _stroke(Paint()..color = const Color(0x99402418), 0.6),
    );
    c.restore();
  }
  final el = _Deri(c, 1);
  el
    .._deri(
      Path()
        ..moveTo(2, -2)
        ..quadraticBezierTo(-12, -4, -21, 5)
        ..quadraticBezierTo(-10, 5, 2, 3)
        ..close(),
      const Color(0xFF6A3A24),
      kontur: 0.7,
    )
    .._deri(
      Path()..addOval(const Rect.fromLTWH(0, -4.4, 9, 8.6)),
      const Color(0xFF8A5A2C),
      kontur: 0.7,
    )
    .._deri(
      Path()..addOval(const Rect.fromLTWH(8, -3.4, 6, 6)),
      const Color(0xFF4A2A18),
      kontur: 0.6,
    );
  c.drawLine(const Offset(13.6, 0.6), const Offset(23, 4), k);
  c.drawCircle(const Offset(11.6, -1), 1, Paint()..color = _Deri._isik);
  c.restore();
}

/// "Koca kral bir sineğe yenildi."
void _tSinek(Canvas c, double time, double u) {
  _tSafak(c, 0.6, m: const Offset(560, 150));
  // Taht salonu: üstünde kabartmalı kiriş.
  c.drawRect(
    const Rect.fromLTRB(-60, -60, 840, 24),
    _tTas(-30, 24, koyu: 0.42),
  );
  c.drawRect(
    const Rect.fromLTRB(-60, 2, 840, 6),
    _tCizgi(1, 0.5)..style = PaintingStyle.fill,
  );
  for (var i = 0; i < 21; i++) {
    c.drawCircle(Offset(4.0 + i * 40, 14), 4.4, _tCizgi(1.4, 0.7));
  }
  for (final x in const [256.0, 392.0, 528.0, 664.0]) {
    _aSutun(c, x, 24, 20, 352, 0.62);
  }
  c.drawRect(
    const Rect.fromLTRB(-60, 348, 840, 440),
    _tTas(348, 410, koyu: 0.35),
  );
  final gir = _span(u, 3.40, 3.46); // burnundan girer
  final cil = _span(u, 3.46, 3.50) * (1 - _span(u, 3.74, 3.80));
  final dus = _gEase(_span(u, 3.74, 3.86));
  final x = 584 + 16 * cil * math.sin(time * 6);
  const h = 236.0;
  final p = _DeriPose(
    egim: 0.10 * math.sin(time * 9) * cil + 0.34 * dus,
    bas: 0.24 * math.sin(time * 13) * cil + 0.3 * dus,
    omuzOn: 0.4 + 2.15 * cil + 0.35 * (1 - gir) * math.sin(time * 5).abs(),
    dirsekOn: 0.5 + 1.1 * cil + 0.25 * math.sin(time * 17) * cil,
    omuzArka: 0.1 + 2.0 * cil,
    dirsekArka: 0.4 + 1.2 * cil + 0.25 * math.sin(time * 19) * cil,
    kalca: 19 * dus,
    ayakOn: Offset(6 + 10 * dus, 0),
    ayakArka: Offset(-6 - 5 * dus, 0),
    etek: 0.05 * math.sin(time * 6) * cil,
  );
  _Deri.ciz(c, Offset(x, 352), h, _dNemrud, p, flip: true);
  // Sinek: çevresinde döner, burnuna yönelir.
  final bur = Offset(x - 30, 352 - h * 0.885);
  if (gir < 1) {
    final yak = _gEase(_span(u, 3.24, 3.42));
    final q = time * 2.1;
    final o = Offset.lerp(
      Offset(500 + 120 * math.cos(q), 110 + 46 * math.sin(q * 1.7)),
      bur,
      yak,
    )!;
    // Uçuşunun izi.
    for (var i = 1; i < 12; i++) {
      final qq = q - i * 0.09;
      c.drawCircle(
        Offset.lerp(
          Offset(500 + 120 * math.cos(qq), 110 + 46 * math.sin(qq * 1.7)),
          bur,
          yak,
        )!,
        1.4,
        _hole(0.6 * (1 - i / 12) * (1 - yak)),
      );
    }
    _tSivrisinek(
      c,
      o,
      1.5 * (1 - 0.75 * gir),
      time,
      sol: math.sin(q) > 0 && yak < 0.4 ? true : false,
    );
  }
  // Başında vızıltı halkaları.
  if (cil > 0) {
    final b = Offset(x - 6, 352 - h * 0.93);
    for (var i = 0; i < 3; i++) {
      final k = (time * 1.6 + i / 3) % 1;
      final z = Path();
      for (var j = 0; j <= 40; j++) {
        final q = j / 40 * 2 * math.pi;
        final r = 30 + 34 * k + 3 * math.sin(q * 12 + time * 20);
        final o = b + Offset(math.cos(q) * r, math.sin(q) * r * 0.8);
        j == 0 ? z.moveTo(o.dx, o.dy) : z.lineTo(o.dx, o.dy);
      }
      c.drawPath(z, _stroke(_hole(0.6 * cil * (1 - k)), 1.5));
    }
  }
  if (dus > 0.6) {
    // Yenince çıkar, tepesinde keyifle döner.
    final q = time * 3;
    _tSivrisinek(
      c,
      Offset(x - 40 + 34 * math.cos(q), 170 + 14 * math.sin(q * 1.6)),
      1.3,
      time,
      sol: math.sin(q) > 0,
    );
  }
  _tAnlatan(
    c,
    time,
    soz: 1 - _span(u, 3.80, 3.84),
    gul: _gEase(_span(u, 3.80, 3.90)),
  );
}

// ------------------------------------------------------------------ d4

/// Taştan dev: üst üste bloklar, tacı, köz gibi gözleri. Ayakları
/// orijinde, boyu 230. [kalk] doğruluşu.
void _tDev(
  Canvas c,
  Offset ayak,
  double s,
  double time,
  double kalk, {
  bool sol = true,
  double adim = 0,
}) {
  c.save();
  c.translate(ayak.dx, ayak.dy);
  c.scale(sol ? -s : s, s);
  void blok(Rect r, double q, Offset m, int t, {double koyu = 0.08}) {
    c.save();
    c.translate(m.dx, m.dy);
    c.rotate(q);
    final p = Path()
      ..moveTo(r.left + 4, r.top)
      ..lineTo(r.right - 6, r.top + 2)
      ..lineTo(r.right, r.top + 9)
      ..lineTo(r.right - 2, r.bottom - 5)
      ..lineTo(r.right - 9, r.bottom)
      ..lineTo(r.left + 5, r.bottom - 1)
      ..lineTo(r.left, r.bottom - 9)
      ..lineTo(r.left + 1, r.top + 7)
      ..close();
    c.drawPath(p, _tTas(r.top, r.bottom, koyu: koyu));
    c.save();
    c.clipPath(p);
    for (var i = 0; i < 3; i++) {
      c.drawPath(
        Path()
          ..moveTo(r.left + r.width * ((t * 37 + i * 41) % 100) / 100, r.top)
          ..lineTo(
            r.left + r.width * ((t * 53 + i * 29) % 100) / 100,
            r.center.dy,
          )
          ..lineTo(
            r.left + r.width * ((t * 17 + i * 61) % 100) / 100,
            r.bottom,
          ),
        _tCizgi(1.2, 0.5),
      );
    }
    c.drawLine(
      Offset(r.left, r.top + 3),
      Offset(r.right, r.top + 4),
      _aOyma(0.55, 1.4),
    );
    c.restore();
    c.drawPath(p, _tCizgi(2.2));
    c.restore();
  }

  final cok = 1 - kalk;
  final nefes = 1.5 * math.sin(time * 1.4);
  final g = Offset(0, -92 + 62 * cok + nefes * 0.4);
  final kol = 0.12 * math.sin(time * 1.1);
  // Uzaktaki kol ve bacak.
  blok(
    const Rect.fromLTRB(-15, 0, 17, 52),
    0.35 + 0.8 * cok + kol,
    g + const Offset(36, -72),
    3,
    koyu: 0.35,
  );
  blok(
    const Rect.fromLTRB(-13, 0, 15, 46),
    0.1 + 0.3 * cok,
    g + const Offset(18, -4),
    5,
    koyu: 0.35,
  );
  blok(
    const Rect.fromLTRB(-16, 0, 20, 50),
    -0.05,
    Offset(20 + 9 * cok, -50),
    6,
    koyu: 0.35,
  );
  blok(
    const Rect.fromLTRB(-15, 0, 17, 48),
    -0.12 - 0.5 * cok,
    g + const Offset(-22, -2),
    1,
  );
  blok(
    const Rect.fromLTRB(-19, 0, 21, 52),
    0.04 + adim * 0.1,
    Offset(-26 - 7 * cok, -52),
    2,
  );
  // Gövde.
  blok(const Rect.fromLTRB(-36, -26, 36, 14), 0.02, g, 7);
  blok(const Rect.fromLTRB(-52, -84, 50, -20), 0.14 * cok, g, 8, koyu: 0);
  // Göğsünde kabartma güneş.
  final gm = g + const Offset(2, -52);
  for (var i = 0; i < 12; i++) {
    final q = i * math.pi / 6;
    c.drawLine(
      gm + Offset(math.cos(q), math.sin(q)) * 11,
      gm + Offset(math.cos(q), math.sin(q)) * 19,
      _tCizgi(2, 0.6),
    );
  }
  c.drawCircle(gm, 9, _tCizgi(2, 0.7));
  // Baş: taçlı, köz gözlü.
  c.save();
  c.translate(g.dx + 4, g.dy - 82);
  c.rotate(0.35 * cok - 0.04);
  blok(const Rect.fromLTRB(-26, -44, 27, 4), 0, Offset.zero, 11, koyu: 0.02);
  final tac = Path()..moveTo(-29, -42);
  for (var i = 0; i < 5; i++) {
    tac
      ..lineTo(-27.0 + i * 13.4, -72.0 - (i == 2 ? 8 : 0))
      ..lineTo(-20.0 + i * 13, -55);
  }
  tac
    ..lineTo(31, -42)
    ..close();
  c.drawPath(tac, _tTas(-80, -40));
  c.drawPath(tac, _tCizgi(2.2));
  final yan = 0.65 + 0.35 * math.sin(time * 5.1);
  for (final (x, w) in const [(2.0, 9.0), (18.0, 7.0)]) {
    final o = Offset(x, -24);
    c.drawCircle(
      o,
      19,
      Paint()
        ..shader = ui.Gradient.radial(o, 19, [
          const Color(0xFFFF8A30).withValues(alpha: 0.85 * kalk * yan),
          const Color(0x00FF8A30),
        ]),
    );
    c.drawPath(
      Path()
        ..moveTo(o.dx - w, o.dy - 3)
        ..lineTo(o.dx + w * 0.8, o.dy + 1)
        ..lineTo(o.dx + w * 0.5, o.dy + 5)
        ..lineTo(o.dx - w * 0.7, o.dy + 3)
        ..close(),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF3A2014),
          const Color(0xFFFFD070),
          kalk,
        )!,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(-6, -8)
      ..lineTo(8, -11)
      ..lineTo(22, -7),
    _tCizgi(3),
  );
  c.restore();
  // Yakındaki kol: omuz, dirsek, yumruk.
  const om = Offset(-46, -76);
  final q0 = 0.10 + 0.9 * cok - kol;
  blok(const Rect.fromLTRB(-20, -14, 18, 48), q0, g + om, 4);
  final dir = g + om + Offset(-math.sin(q0), math.cos(q0)) * 46;
  blok(const Rect.fromLTRB(-18, -4, 18, 48), q0 - 0.55, dir, 9);
  c.restore();
}

/// "Doğu terasında taştan bir dev doğruluyordu; Nemrud'un kendisi gibi."
void _tDevDogar(Canvas c, double time, double u) {
  final sars = _span(u, 4.0, 4.04) * (1 - _span(u, 4.52, 4.70));
  final kalk = _gEase(_span(u, 4.12, 4.62));
  final gun = _span(u, 4.3, 5.0);
  c.save();
  c.translate(
    4 * sars * math.sin(time * 43),
    2.6 * sars * math.sin(time * 37 + 1),
  );
  _tSafak(c, 0.5 + 0.45 * gun, m: Offset(640, 330 - 60 * gun));
  _tArka(c, time, gece: 0.42 * (1 - gun), yildiz: 0.5);
  _tTeras(c);
  c.save();
  c.clipRect(const Rect.fromLTRB(-60, -60, 840, 272));
  _tDev(c, Offset(656, 272 + 96 * (1 - kalk)), 1.02, time, kalk);
  c.restore();
  // Dökülen taşlar ve toz.
  for (var i = 0; i < 26; i++) {
    final k = (time * 0.9 + i * 0.173) % 1;
    final g = math.max(sars, 1 - _span(u, 4.5, 4.75)) * _span(u, 4.06, 4.12);
    if (g <= 0) break;
    final x = 560.0 + (i * 67 % 200);
    c.save();
    c.translate(x, 60 + 60 * (1 - kalk) + 210 * k * k);
    c.rotate(k * 9 + i);
    final b = 2.0 + (i % 4) * 1.6;
    c.drawRect(
      Rect.fromLTWH(-b, -b, 2 * b, 2 * b),
      Paint()..color = const Color(0xFF8A684A).withValues(alpha: g),
    );
    c.restore();
    c.drawCircle(
      Offset(x + 20, 268 - 40 * k),
      8 + 22 * k,
      Paint()
        ..color = const Color(0xFFD8B080).withValues(alpha: 0.28 * g * (1 - k)),
    );
  }
  _dKarYer(c, (x) => x < 470 ? _tYer(x) : 460, koyu: 0.3);
  final bak = _span(u, 4.06, 4.12);
  _tBas(
    c,
    const Offset(300, 352),
    236,
    0,
    time,
    rot: -0.05,
    goz: 1,
    bak: -0.9 + 1.9 * bak,
    kar: 0.2,
  );
  _tKarYigin(c, const Offset(300, 360), 108, 24);
  _agSaye(c, Offset(116 - 14 * bak, _tYer(108) + 4), 1.75, time, 1);
  c.restore();
}

// ------------------------------------------------------------------ d5

/// "'Ben de küçüğüm.' Ve deve doğru koştu."
void _tKostu(Canvas c, double time, double u) {
  final masal =
      _gEase(_span(u, 5.10, 5.20)) * (1 - _gEase(_span(u, 5.48, 5.56)));
  final kos = _span(u, 5.60, 5.98);
  _tSafak(c, 0.98, m: const Offset(640, 262));
  _tArka(c, time, gece: 0.05, yildiz: 0);
  // Gün diski devin ardında.
  c.drawCircle(
    const Offset(650, 236),
    62,
    Paint()..color = const Color(0xFFFFE8A8),
  );
  _tTeras(c);
  final ad = _span(u, 5.56, 5.98);
  _tDev(
    c,
    Offset(656 - 12 * ad, 272),
    1.02,
    time,
    1,
    adim: math.sin(time * 2) * ad,
  );
  // Masal: tümülüsün yüzüne düşen gölgeler; Basat, aslanı ve Tepegöz.
  if (masal > 0) {
    c.saveLayer(
      const Rect.fromLTRB(0, 0, 780, 352),
      Paint()
        ..colorFilter = ColorFilter.mode(
          const Color(0xFF1E0E08).withValues(alpha: 0.80 * masal),
          BlendMode.srcIn,
        )
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 1.3, sigmaY: 1.3),
    );
    final vur = math.sin(time * 2.6);
    final bp = _DeriPose(
      egim: 0.16,
      omuzOn: 1.9 + 0.35 * vur,
      dirsekOn: 0.25,
      omuzArka: 0.7,
      ayakOn: const Offset(12, 0),
      ayakArka: const Offset(-12, 0),
      tabanArka: 0.4,
    );
    const bf = Offset(338, 344);
    _Deri.ciz(c, bf, 92, _dBasat, bp);
    final e = _Deri.el(bf, 92, _dBasat, bp);
    c.drawLine(e, e + Offset(46, -36 - 12 * vur), _stroke(_ink(1), 4));
    _nHayvan(c, MythShapes.lion, const Offset(262, 346), 54, _P._ink);
    _Deri.ciz(
      c,
      const Offset(468, 346),
      246,
      const _DeriLook(
        kaftan: Color(0xFF6A4A2C),
        astar: Color(0xFF6A4A2C),
        salvar: Color(0xFF6A4A2C),
        baslik: _DBaslik.acik,
        genis: 1.6,
      ),
      _DeriPose(
        egim: 0.12,
        bas: 0.2,
        omuzOn: 1.2 - 0.25 * vur,
        dirsekOn: 0.7,
        omuzArka: 2.2 + 0.2 * vur,
        dirsekArka: 0.4,
        ayakOn: const Offset(10, 0),
        ayakArka: const Offset(-9, 0),
      ),
      flip: true,
    );
    c.restore();
    // Tek gözü.
    const g = Offset(430, 126);
    c.drawCircle(
      g,
      30,
      Paint()
        ..shader = ui.Gradient.radial(g, 30, [
          const Color(0xFFFFC860).withValues(alpha: 0.8 * masal),
          const Color(0x00FFC860),
        ]),
    );
    c.drawOval(Rect.fromCenter(center: g, width: 22, height: 14), _hole(masal));
    c.drawCircle(g.translate(-3, 1), 4, _ink(masal));
  }
  double yer(double x) =>
      x < 452 ? _tYer(x) : (x < 512 ? 322 : (x < 556 ? 296 : 270));
  _dKarYer(c, (x) => x < 470 ? _tYer(x) : 460, koyu: 0.2);
  _tBas(
    c,
    const Offset(196, 352),
    200,
    0,
    time,
    rot: -0.05,
    goz: 1,
    bak: -0.9 + 1.9 * _span(u, 5.60, 5.66),
    kar: 0.2,
  );
  _tKarYigin(c, const Offset(196, 360), 94, 22);
  // Ayağa kalkar, koşar; tozu dumana katar.
  final x = _agLerp(70, 440, kos * kos * (1.6 - 0.6 * kos));
  if (kos > 0) {
    for (var i = 0; i < 9; i++) {
      final k = (time * 1.7 + i / 9) % 1;
      c.drawCircle(
        Offset(x - 12 - 46 * k, yer(x) - 2 - 13 * k),
        3 + 8 * k,
        Paint()
          ..color = const Color(0xFFDCA260)
              .withValues(alpha: 0.7 * (1 - k) * math.min(1, kos * 8)),
      );
    }
  }
  _agSaye(
    c,
    Offset(x, yer(x) + 4),
    1.7,
    time,
    1,
    kneel: 1 - _gEase(_span(u, 5.04, 5.12)),
  );
}
