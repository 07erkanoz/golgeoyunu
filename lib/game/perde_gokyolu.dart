part of 'perde.dart';

// Gökyolu perdesi: Sâye uçar; Lagari'nin yedi kollu fişeği, sarayın önü,
// kuşların köprüsü, Hüdhüd, kırık güneş ve Tulpar. Galata ile aynı üslup.

const _dLagari = _DeriLook(
  kaftan: Color(0xFFB5502A),
  astar: Color(0xFFE0B050),
  salvar: Color(0xFF2F5A6B),
  kusak: Color(0xFF3F7A5A),
  cizme: Color(0xFF9A3A22),
);

void _gokyoluPerdesi(Canvas c, double time, double u) {
  _P._c = c;
  void sahne(double k, void Function() ciz) {
    final a = _gA(u, k);
    if (a > 0) _katman(c, a, ciz);
  }

  sahne(0, () => _kUcus(c, time, u));
  sahne(1, () => _kFisek(c, time, u));
  sahne(2, () => _kSaray(c, time, u));
  sahne(3, () => _kKopru(c, time, u));
  sahne(4, () => _kHudhudGelir(c, time, u));
  sahne(5, () => _kTulpar(c, time, u));
}

// ------------------------------------------------------------------ gök

/// Bulut: kabarık tepeli, dibi sise karışan; tepelerinde ışık, içinde
/// oyma kıvrımlar. [d] derinlik: 0 uzak ve soluk, 1 yakın ve koyu.
void _kBulut(Canvas c, Offset at, double w, double d, {int tohum = 0}) {
  c.save();
  c.translate(at.dx, at.dy);
  c.drawPicture(
    _sakli('bulut ${w.round()} $d $tohum', (c) => _kBulutCiz(c, w, d, tohum)),
  );
  c.restore();
}

/// Değişmeyen, ayrıntılı çizimler bir kez kaydedilir, her karede yalnız
/// yerine konur (telefonda takılmasın).
final _sakliCizimler = <String, ui.Picture>{};
ui.Picture _sakli(String ad, void Function(Canvas) ciz) =>
    _sakliCizimler.putIfAbsent(ad, () {
      final kayit = ui.PictureRecorder();
      ciz(Canvas(kayit));
      return kayit.endRecording();
    });

void _kBulutCiz(Canvas c, double w, double d, int tohum) {
  const at = Offset.zero;
  double h(int i) {
    final v = math.sin(i * 91.7 + tohum * 47.3) * 43758.5453;
    return v - v.floorToDouble();
  }

  const n = 7;
  final ust = Path();
  final tepeler = <(Offset, double)>[];
  for (var i = 0; i < n; i++) {
    final t = i / (n - 1);
    final kabar = math.sin(math.pi * t);
    final r = w * (0.075 + 0.085 * kabar + 0.035 * h(i));
    final p = Offset(
      at.dx + (t - 0.5) * w * 0.84,
      at.dy - w * (0.13 * kabar + 0.03 * h(i + 9)),
    );
    tepeler.add((p, r));
    ust.addOval(Rect.fromCircle(center: p, radius: r));
  }
  final govde = Path.combine(
    PathOperation.union,
    ust,
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          at.dx - w * 0.5,
          at.dy - w * 0.07,
          at.dx + w * 0.5,
          at.dy + w * 0.055,
        ),
        Radius.circular(w * 0.06),
      ),
    ),
  );
  final renk = Color.lerp(const Color(0xFFC07C46), const Color(0xFF47220F), d)!;
  final isik = Color.lerp(const Color(0xFFEDB877), const Color(0xFFB4683A), d)!;
  final b = govde.getBounds();
  c.drawPath(
    govde,
    Paint()
      ..shader = ui.Gradient.linear(
        b.topCenter,
        b.bottomCenter,
        [isik, renk, renk.withValues(alpha: 0.92), renk.withValues(alpha: 0)],
        const [0, 0.36, 0.66, 1],
      ),
  );
  c.save();
  c.clipPath(govde);
  final oy = _stroke(
    Paint()..color = const Color(0xFFFFE0A8).withValues(alpha: 0.24 - 0.09 * d),
    math.max(0.8, w * 0.006),
  );
  for (final (i, (p, r)) in tepeler.indexed) {
    // Tepenin kenarı ve içine kıvrılan oyma.
    c.drawArc(
      Rect.fromCircle(center: p, radius: r - 1),
      -math.pi * 0.92,
      math.pi * 0.84,
      false,
      oy,
    );
    if (i == 1 || i == 4) {
      final yol = Path();
      for (var j = 0; j <= 14; j++) {
        final q = -2.5 + j * 0.36;
        final rr = r * (0.74 - j * 0.042);
        final x = p.dx + math.cos(q) * rr, y = p.dy + math.sin(q) * rr * 0.92;
        j == 0 ? yol.moveTo(x, y) : yol.lineTo(x, y);
      }
      c.drawPath(yol, oy);
    }
  }
  c.restore();
}

/// Kayan bulut sırası.
void _kBulutlar(
  Canvas c,
  double y,
  double w,
  double d,
  double kay, {
  int tohum = 0,
  double ara = 0.62,
}) {
  final adim = w * ara;
  final ilk = ((-w * 0.5 + kay) / adim).floor();
  for (var i = ilk; i * adim - kay < 780 + w * 0.5; i++) {
    final s = ((i * 7 + tohum * 3) % 5) / 5;
    _kBulut(
      c,
      Offset(i * adim - kay, y + 14 * s - 6),
      w * (0.86 + 0.3 * s),
      d,
      tohum: tohum * 10 + i % 5,
    );
  }
}

/// Alt kısmı dolduran bulut denizi: üç kat, yaklaştıkça koyu.
void _kDeniz(Canvas c, double time, double y, {double hiz = 6, int t = 0}) {
  _kBulutlar(c, y - 26, 170, 0.12, time * hiz * 0.35, tohum: 4 + t);
  _gSis(c, y - 50, y + 60, 0.7);
  _kBulutlar(c, y + 8, 230, 0.5, time * hiz * 0.7, tohum: 2 + t);
  c.drawRect(
    Rect.fromLTRB(-200, y + 24, 980, 460),
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, y + 24), Offset(0, y + 60), [
        const Color(0x004A2411),
        const Color(0xFF4A2411),
      ]),
  );
  _kBulutlar(c, y + 52, 310, 0.95, time * hiz * 1.3, tohum: 1 + t, ara: 0.5);
}

/// Rüzgârın çizgileri: hızlandıkça uzar.
void _kRuzgar(Canvas c, double time, double hiz, double a, {double e = 0}) {
  for (var i = 0; i < 12; i++) {
    final om = 0.6 + (i % 4) * 0.22;
    final k = (time * om * (0.4 + hiz) + i * 0.377) % 1;
    final x = 860 - k * 960, y = 30.0 + (i * 71 % 290);
    final l = (34 + 60 * hiz) * (0.6 + 0.4 * (i % 3));
    c.drawPath(
      Path()
        ..moveTo(x, y + e * (x - 390))
        ..quadraticBezierTo(
          x + l * 0.5,
          y - 4 + e * (x + l * 0.5 - 390),
          x + l,
          y + e * (x + l - 390),
        ),
      _stroke(_hole(0.34 * a * math.sin(math.pi * k)), 1.2),
    );
  }
}

// ------------------------------------------------------------------ 0

/// "Sâye uçuyordu!" Şehir altında küçülür, bulutların arasına yükselir.
void _kUcus(Canvas c, double time, double u) {
  final k = _gEase(_span(u, 0, 0.97));
  _gSehir(c, 372 + 34 * k, 0.16, dx: -30 * k, tohum: 5);
  _gSis(c, 230, 400, 0.9);
  c.save();
  final s = 0.86 - 0.44 * k;
  c.translate(390 - 26 * k, 398 + 66 * k);
  c.scale(s);
  c.translate(-390, -346);
  for (final dx in const [-790.0, 790.0]) {
    c.save();
    c.translate(dx, 0);
    _aYangin(c, time + dx, 1);
    _aIstanbul(c, time, 1);
    c.restore();
  }
  _aYangin(c, time, 1);
  _aIstanbul(c, time, 1);
  c.restore();
  _gSis(c, 260, 420, 0.5 + 0.8 * k);
  _aKor(c, time, 1 - k);
  // Yükseldikçe bulutlar aşağı akar.
  final in_ = 470 - 150 * k;
  _kBulutlar(c, 120 + 150 * k, 150, 0.05, time * 5, tohum: 8, ara: 2.1);
  _kBulutlar(c, in_, 210, 0.35, time * 9, tohum: 3);
  _kBulutlar(c, in_ + 62, 300, 0.9, time * 17, tohum: 6, ara: 0.55);
  _kRuzgar(c, time, 0.35 + 0.3 * k, 0.8);
  final at = Offset(190 + 230 * k, 262 - 106 * k + 5 * math.sin(time * 1.6));
  _wingedSaye(c, at, 1.7, time, 1, spread: 0.5, flap: 0.18, rot: 0.06);
  // Önünden geçen yakın bulut.
  final g = _span(u, 0.42, 0.74);
  if (g > 0 && g < 1) {
    c.save();
    c.translate(980 - 1300 * g, 330 + 90 * g);
    c.saveLayer(
      null,
      Paint()
        ..color = const Color(0xD9000000)
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
    );
    _kBulut(c, Offset.zero, 460, 1, tohum: 21);
    c.restore();
    c.restore();
  }
}

// ------------------------------------------------------------------ 1

/// Yedi kollu fişek: boyalı deri borular, pirinç bilezikler, ardında
/// alev. Burnu sağa bakar, ortası orijinde.
void _kFisekCiz(Canvas c, double time, double ates) {
  final el = _Deri(c, 1);
  if (ates > 0) {
    for (final (kat, r0, r1) in const [
      (1.0, Color(0xFFD9541C), Color(0x00A02410)),
      (0.66, Color(0xFFF59A30), Color(0x00E0601C)),
      (0.36, Color(0xFFFFF0BC), Color(0x00FFC050)),
    ]) {
      for (var i = 0; i < 7; i++) {
        final y = -22.0 + i * 7.4;
        final n = PerdePainter._noise1(time * 11 + i * 9.1);
        final b = (74 + 62 * n) * ates * kat;
        final yan = (i - 3) * 2.4 + 5 * math.sin(time * 17 + i);
        c.drawPath(
          Path()
            ..moveTo(-52, y - 4.2 * (0.5 + kat * 0.5))
            ..quadraticBezierTo(-60 - b * 0.4, y - 7 * kat, -56 - b, y + yan)
            ..quadraticBezierTo(
              -60 - b * 0.4,
              y + 7 * kat,
              -52,
              y + 4.2 * (0.5 + kat * 0.5),
            )
            ..close(),
          Paint()
            ..shader = ui.Gradient.linear(Offset(-52, y), Offset(-56 - b, y), [
              r0,
              r1,
            ]),
        );
      }
    }
    // Kıvılcımlar.
    for (var i = 0; i < 16; i++) {
      final k = (time * (1.6 + i % 4 * 0.4) + i * 0.29) % 1;
      c.drawCircle(
        Offset(-60 - 170 * k, (i * 37 % 44) - 22 + (i % 5 - 2) * 26 * k),
        1.8 * (1 - k) + 0.4,
        Paint()
          ..color = const Color(0xFFFFD070).withValues(alpha: ates * (1 - k)),
      );
    }
  }
  const renk = [Color(0xFFA83A22), Color(0xFFD09030), Color(0xFF356A60)];
  for (var i = 0; i < 7; i++) {
    final y = -22.0 + i * 7.4;
    el._deri(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(-54, y - 3.6, 44, y + 3.6),
          const Radius.circular(2.4),
        ),
      ),
      renk[i % 3],
      kontur: 0.9,
    );
    el._deri(
      Path()
        ..moveTo(43, y - 4.4)
        ..quadraticBezierTo(54, y - 3.4, 62, y)
        ..quadraticBezierTo(54, y + 3.4, 43, y + 4.4)
        ..close(),
      const Color(0xFFE0B050),
      kontur: 0.9,
    );
    el._sira(Offset(-46, y), Offset(-18, y), 4, 0.8);
    el._sira(Offset(8, y), Offset(38, y), 4, 0.8);
  }
  for (final x in const [-38.0, -8.0, 24.0]) {
    el._deri(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 3.4, -28, x + 3.4, 28),
          const Radius.circular(2),
        ),
      ),
      const Color(0xFFC8862E),
      kontur: 1,
    );
    el._sira(Offset(x, -25), Offset(x, 25), 7, 0.9);
  }
}

/// "Yol verin! Lagari Hasan Çelebi geliyor!"
void _kFisek(Canvas c, double time, double u) {
  final k = _span(u, 1.05, 1.80);
  Offset yer(double t) =>
      Offset(-190 + 1190 * t, 392 - 330 * t - 60 * math.sin(math.pi * t));
  final p = yer(k);
  final yakin = math.exp(-math.pow((k - 0.42) / 0.20, 2).toDouble());
  final sars = 2.6 * yakin;
  c.save();
  c.translate(sars * math.sin(time * 47), sars * math.cos(time * 39));
  _kBulutlar(c, 96, 150, 0.03, time * 7, tohum: 5, ara: 1.7);
  _kBulutlar(c, 210, 190, 0.18, time * 13, tohum: 9, ara: 1.5);
  _kDeniz(c, time, 334, hiz: 16);
  _kRuzgar(c, time, 0.5, 0.9);
  // Dumanı: geçtiği yolda kabarır, yavaşça dağılır.
  for (var i = 0; i < 34; i++) {
    final t = i / 34;
    if (t > k) break;
    final yas = (k - t) * 5.2;
    final q = yer(t);
    final a = (0.62 * math.exp(-yas * 0.62)) * math.min(1, (k - t) * 26);
    if (a < 0.02) continue;
    final r = 11 + 17 * math.sqrt(yas);
    final o =
        q +
        Offset(
          -8 * yas + 6 * math.sin(i * 2.3),
          3 * yas + 7 * math.sin(i * 1.7 + time * 0.6),
        );
    c.drawCircle(
      o,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          o - Offset(r * 0.25, r * 0.35),
          r * 1.2,
          [
            const Color(0xFFE8AE72).withValues(alpha: a),
            const Color(0xFF7A3E20).withValues(alpha: a * 0.75),
            const Color(0x007A3E20),
          ],
          const [0, 0.6, 1],
        ),
    );
  }
  // Sâye: rüzgârına kapılıp savrulur, toparlanır.
  final sav = _gEase(_span(u, 1.27, 1.42)) * (1 - _gEase(_span(u, 1.5, 1.78)));
  _wingedSaye(
    c,
    Offset(262 - 58 * sav, 200 - 46 * sav + 5 * math.sin(time * 1.7)),
    1.6,
    time,
    1,
    spread: 0.5,
    flap: 0.2 + 0.35 * sav,
    rot: 0.05 - 0.55 * sav,
  );
  if (k > 0 && k < 1) {
    final yon = math.atan2(yer(k + 0.01).dy - p.dy, yer(k + 0.01).dx - p.dx);
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(yon + 0.03 * math.sin(time * 13));
    c.scale(1.42);
    // Alevin ışığı.
    const h = Offset(-90, 0);
    c.drawCircle(
      h,
      120,
      Paint()
        ..shader = ui.Gradient.radial(h, 120, [
          const Color(0x99FFA040),
          const Color(0x00FFA040),
        ]),
    );
    // Uzak bacağı fişeğin ardında kalır: önce adam, sonra borular, sonra
    // öndeki bacak yerine yalnız gövdesi görünür.
    _Deri.ciz(
      c,
      const Offset(-10, 16),
      92,
      _dLagari,
      _DeriPose(
        egim: 0.30 + 0.05 * math.sin(time * 11),
        bas: -0.34 + 0.10 * math.sin(time * 6),
        omuzOn: 2.55 + 0.38 * math.sin(time * 8),
        dirsekOn: 0.35,
        omuzArka: 1.05,
        dirsekArka: 0.25,
        ayakOn: const Offset(15, -8),
        ayakArka: const Offset(9, -9),
        tabanOn: -0.2,
        etek: -0.35 + 0.12 * math.sin(time * 14),
      ),
    );
    _kFisekCiz(c, time, 1);
    // Bağırışı.
    for (var i = 0; i < 3; i++) {
      final q = (time * 1.5 + i / 3) % 1;
      c.drawArc(
        Rect.fromCircle(center: const Offset(24, -58), radius: 10 + 24 * q),
        -0.75,
        1.1,
        false,
        _stroke(_hole(0.75 * (1 - q)), 1.6),
      );
    }
    c.restore();
  }
  c.restore();
}

// ------------------------------------------------------------------ 2

/// Boğaz: arkada soluk, önde koyu dalgalar.
void _kDalga(
  Canvas c,
  double y,
  double time,
  double boy,
  Color r,
  int t, {
  double sag = 800,
}) {
  final p = Path()..moveTo(-20, 420);
  double yuz(double x) =>
      y +
      boy * math.sin(x / 38 + time * 1.5 + t * 2.1) +
      boy * 0.5 * math.sin(x / 17 - time * 1.1 + t);
  for (var x = -20.0; x <= sag; x += 8) {
    p.lineTo(x, yuz(x));
  }
  p
    ..lineTo(sag, 420)
    ..close();
  c.drawPath(
    p,
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, y - 6), Offset(0, y + 74), [
        Color.lerp(r, const Color(0xFFE8A860), 0.28)!,
        r,
      ]),
  );
  for (var i = 0; i < 15; i++) {
    final x = (i * 61.0 + t * 23 + time * (6 + 3 * t)) % (sag + 40) - 30;
    if (x < -10 || x > sag - 26) continue;
    final yy = yuz(x + 10) + 7 + (i % 3) * 9;
    c.drawPath(
      Path()
        ..moveTo(x, yy)
        ..quadraticBezierTo(x + 11, yy - 4, x + 22, yy),
      _stroke(_hole(0.16 + 0.10 * (i % 2)), 1.1),
    );
  }
}

/// Kıyıdaki kasır: sivri kemerler, geniş saçak, kubbecik.
void _kKasir(Canvas c, double x, double dip) {
  _Deri(c, 1)
    .._deri(
      Path()..addRect(Rect.fromLTRB(x, dip - 122, x + 240, dip)),
      const Color(0xFFB08050),
      kontur: 1.2,
    )
    .._deri(
      Path()
        ..moveTo(x - 24, dip - 118)
        ..quadraticBezierTo(x + 40, dip - 134, x + 74, dip - 158)
        ..lineTo(x + 166, dip - 158)
        ..quadraticBezierTo(x + 200, dip - 134, x + 264, dip - 118)
        ..close(),
      const Color(0xFF3F5A62),
      kontur: 1.4,
    )
    .._deri(
      _aKubbe(x + 120, dip - 157, 40),
      const Color(0xFF4A6A70),
      kontur: 1.4,
    );
  _aAlem(c, Offset(x + 120, dip - 198), 1, 1);
  final el = _Deri(c, 1);
  el._sira(Offset(x - 18, dip - 113), Offset(x + 258, dip - 113), 26, 1.3);
  for (var i = 0; i < 4; i++) {
    final m = x + 32 + i * 58.0;
    final kemer = Path()
      ..moveTo(m - 20, dip)
      ..lineTo(m - 20, dip - 62)
      ..quadraticBezierTo(m - 18, dip - 84, m, dip - 98)
      ..quadraticBezierTo(m + 18, dip - 84, m + 20, dip - 62)
      ..lineTo(m + 20, dip)
      ..close();
    c.drawPath(
      kemer,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, dip - 98), Offset(0, dip), [
          const Color(0xFF3A1C0E),
          const Color(0xFF7A4520),
        ]),
    );
    c.drawPath(kemer, _aOyma(0.55, 1.2));
    el._delik(Offset(m, dip - 106), 1.8);
  }
}

/// Lagari denizde, sonra padişahın önünde: "İsa Peygamber sana selam
/// söyledi!"
void _kSaray(Canvas c, double time, double u) {
  const su = 338.0, dip = 312.0, kiyi = 508.0;
  _gSehir(c, 282, 0.18, dx: 40, tohum: 1);
  _gSis(c, 200, 330, 1);
  _kBulutlar(c, 74, 150, 0.05, time * 4, tohum: 11, ara: 1.9);
  for (var i = 0; i < 4; i++) {
    _gMarti(
      c,
      Offset(
        (time * 13 + i * 190) % 900 - 60,
        96 + 24.0 * (i % 3) + 6 * math.sin(time + i),
      ),
      0.75,
      time + i,
      0.55,
    );
  }
  _kDalga(c, su - 14, time, 2.2, const Color(0xFF9A5C34), 1);
  _kKasir(c, 566, dip);
  // Rıhtım: taş yüzü denizin içine iner, ucunda suya inen basamaklar.
  c.drawRect(
    const Rect.fromLTRB(kiyi + 1, dip + 18, 860, 430),
    _aDeri(dip, 400, 1),
  );
  for (var j = 0; j < 4; j++) {
    final y = dip + 34 + j * 14.0;
    c.drawLine(Offset(kiyi + 2, y), Offset(860, y), _aOyma(0.16, 0.9));
    for (var i = 0; i < 8; i++) {
      final x = kiyi + 26 + i * 44.0 + (j.isOdd ? 22 : 0);
      c.drawLine(Offset(x, y - 14), Offset(x, y), _aOyma(0.14, 0.9));
    }
  }
  _aSet(c, const Rect.fromLTRB(kiyi, dip - 2, 860, dip + 22), 1);
  for (var i = 2; i >= 0; i--) {
    _aSet(
      c,
      Rect.fromLTRB(
        kiyi - 22.0 - i * 22,
        dip + 7 + i * 9.0,
        kiyi + 4,
        dip + 40,
      ),
      1,
    );
  }
  // Padişah: önce şaşar, sonra güler.
  final bow = _gEase(_span(u, 2.71, 2.76)) * (1 - _gEase(_span(u, 2.80, 2.85)));
  final gul = _span(u, 2.81, 2.85);
  final kah = math.sin(time * 15) * gul;
  _Deri.ciz(
    c,
    Offset(682, dip + 2 - 1.4 * kah.abs()),
    186,
    _dPadisah,
    _DeriPose(
      egim: -0.03 - 0.07 * gul + 0.015 * kah,
      bas: -0.22 * gul + 0.05 * kah + 0.02 * math.sin(time * 1.4),
      omuzOn: 0.5 + 0.35 * gul + 0.05 * kah,
      dirsekOn: 1.25 + 0.2 * gul,
      omuzArka: -0.1,
      dirsekArka: 0.5,
      etek: 0.03 * math.sin(time * 1.2),
    ),
    flip: true,
  );

  final fall = _span(u, 2.0, 2.18);
  final yuz = _span(u, 2.30, 2.62);
  final cik = _gEase(_span(u, 2.62, 2.71));
  final x = 208 + 292 * yuz;
  if (fall < 1) {
    // Sönmüş fişekle birlikte takla ata ata düşer.
    c.save();
    c.clipRect(const Rect.fromLTWH(-20, -40, 820, su + 44));
    final q = Offset(120 + 88 * fall, -60 + 420 * fall * fall);
    for (var i = 1; i < 7; i++) {
      final f = math.max(0.0, fall - i * 0.07);
      c.drawCircle(
        Offset(104 + 88 * f, -70 + 420 * f * f),
        6.0 + i * 3,
        Paint()
          ..color = const Color(0xFF6A3A20).withValues(alpha: 0.32 - i * 0.045),
      );
    }
    c.save();
    c.translate(q.dx - 54, q.dy - 26);
    c.rotate(0.9 + fall * 1.3);
    c.scale(0.62);
    _kFisekCiz(c, time, 0);
    c.restore();
    _Deri.ciz(
      c,
      q + const Offset(0, 52),
      104,
      _dLagari,
      _DeriPose(
        egim: 0.1,
        bas: -0.3,
        omuzOn: 2.4 + 0.6 * math.sin(time * 17),
        omuzArka: -2.2 + 0.6 * math.sin(time * 15),
        ayakOn: Offset(12, -8 + 6 * math.sin(time * 14)),
        ayakArka: Offset(-9, -12 + 6 * math.cos(time * 14)),
        etek: -0.4,
      ),
      rot: -0.5 + 2.7 * fall,
    );
    c.restore();
  } else if (cik < 1) {
    // Kulaç: kol suyun üstünden öne uzanır, altından geriye çeker; öteki
    // kol yarım tur arkada. Üç tam kulaçta kıyıya varır.
    final dalis = _gEase(_span(u, 2.18, 2.30));
    final yon = math.pi - 6 * math.pi * yuz;
    double kulac(double q) => q % (2 * math.pi);
    // Çekerken dirsek kırılır, öne uzanırken kol açılır.
    double dirsek(double q) => 0.15 + 0.65 * math.max(0, math.sin(q));
    final kalk = cik;
    c.save();
    c.clipRect(Rect.fromLTRB(-20, 0, 820, su + 5 + 120 * kalk));
    _Deri.ciz(
      c,
      Offset(
        x - 58 * (1 - kalk) + 38 * kalk,
        su +
            38 +
            88 * (1 - dalis) +
            3 * math.sin(time * 6.4) +
            (dip - su - 37) * kalk -
            13 * math.sin(math.pi * kalk),
      ),
      116,
      _dLagari,
      _DeriPose(
        bas: -0.75 * (1 - kalk) + 0.1 * math.sin(yon),
        omuzOn: kulac(yon) * (1 - kalk) + 0.8 * kalk,
        dirsekOn: dirsek(yon) * (1 - kalk) + 0.75 * kalk,
        omuzArka: kulac(yon + math.pi) * (1 - kalk),
        dirsekArka: dirsek(yon + math.pi),
        ayakOn: Offset(3 + 8 * kalk, -4 + 4 * math.sin(time * 13)),
        ayakArka: Offset(-3, -4 - 4 * math.sin(time * 13)),
        tabanOn: 0.7 * (1 - kalk),
        tabanArka: 0.7 * (1 - kalk),
      ),
      rot: 1.28 * (1 - kalk),
      mihver: const Offset(0, -20),
    );
    c.restore();
  }
  _kDalga(c, su, time, 3, const Color(0xFF5A2E1A), 2);
  // Rıhtımın dibinde çalkanan köpük.
  for (var i = 0; i < 13; i++) {
    final x = kiyi - 34 + i * 25.0;
    final h = 0.5 + 0.5 * math.sin(time * 1.7 + i * 1.3);
    c.drawPath(
      Path()
        ..moveTo(x, su + 3 - 2 * h)
        ..quadraticBezierTo(x + 9, su - 3 - 3 * h, x + 19, su + 3 - 2 * h),
      _stroke(_hole(0.22 + 0.34 * h), 1.6),
    );
  }
  if (cik >= 1) {
    final dam = _span(u, 2.71, 2.9);
    final at = Offset(538, dip + 1);
    final gk = math.sin(time * 14) * gul;
    _Deri.ciz(
      c,
      at,
      130,
      _dLagari,
      _DeriPose(
        egim: 0.95 * bow - 0.12 * gul + 0.03 * gk,
        bas: 0.25 * bow - 0.28 * gul + 0.05 * gk,
        omuzOn: 0.35 + 0.75 * bow + 1.5 * gul * (1 - bow),
        dirsekOn: 0.45 + 1.1 * bow,
        omuzArka: -0.2 - 0.9 * bow,
        dirsekArka: 0.3,
        ayakOn: Offset(6 + 5 * bow, 0),
        ayakArka: Offset(-5 - 5 * bow, 0),
        tabanArka: 0.4 * bow,
        kalca: 3 * bow,
      ),
    );
    // Üstünden süzülen sular.
    for (var i = 0; i < 9; i++) {
      final q = (time * 1.4 + i * 0.23) % 1;
      c.drawCircle(
        at + Offset(-20 + (i * 17 % 42), -78 + 78 * q * q),
        1.7,
        _hole(0.8 * (1 - dam) * (1 - q * 0.5)),
      );
    }
  }
  // Sıçrayan su: taç gibi açılır.
  final sp = _span(u, 2.17, 2.32);
  if (sp > 0 && sp < 1) {
    for (var i = 0; i < 26; i++) {
      final yon = -math.pi * (0.12 + 0.76 * (i / 25));
      final v = 118 + 70 * ((i * 37 % 19) / 19);
      final t = sp * 1.5;
      final q =
          Offset(208, su) +
          Offset(
            math.cos(yon) * v * t * 0.72,
            math.sin(yon) * v * t + 150 * t * t,
          );
      if (q.dy > su + 4) continue;
      c.drawCircle(q, 3.4 * (1 - sp * 0.6), _hole(0.9 * (1 - sp)));
    }
  }
  for (var i = 0; i < 3; i++) {
    final h = _span(u, 2.18 + i * 0.03, 2.40 + i * 0.03);
    if (h <= 0 || h >= 1) continue;
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(208, su + 6),
        width: 210 * h,
        height: 26 * h,
      ),
      _stroke(_hole(0.6 * (1 - h)), 1.6),
    );
  }
  // Yüzerken köpüğü.
  if (yuz > 0 && yuz < 1) {
    for (var i = 0; i < 9; i++) {
      final q = (time * 1.3 + i / 9) % 1;
      c.drawCircle(
        Offset(x - 74 * q, su + 1 - 9 * math.sin(math.pi * q) * (i % 3) / 2),
        2.6 * (1 - q),
        _hole(0.75 * (1 - q)),
      );
    }
  }
  // Sâye gülmekten kanatlarını unutur: düşer gibi olur, çırpınıp toparlar.
  final un = _span(u, 2.80, 2.86) * (1 - _span(u, 2.90, 2.96));
  final gulS = _span(u, 2.76, 2.8);
  _wingedSaye(
    c,
    Offset(330, 172 + 54 * _gEase(un) + 5 * math.sin(time * 1.8)),
    1.4,
    time,
    1,
    spread: 0.4,
    flap: 0.14 + 0.5 * _span(u, 2.87, 2.9),
    rot: 0.05 + 0.10 * math.sin(time * 12) * gulS - 0.22 * un,
  );
}

// ------------------------------------------------------------------ 3

/// Zümrüt Kaf Dağı: yontulmuş yüzler; ışığı içinden gelir.
void _kKaf(Canvas c, Offset dip, double s, double time, double a) {
  c.save();
  c.translate(dip.dx, dip.dy);
  c.scale(s);
  const tepe = [
    (-262.0, -70.0, 66.0),
    (252.0, -84.0, 72.0),
    (-196.0, -124.0, 74.0),
    (186.0, -150.0, 80.0),
    (-116.0, -196.0, 84.0),
    (104.0, -222.0, 86.0),
    (-28.0, -262.0, 86.0),
    (30.0, -302.0, 92.0),
  ];
  final isi = Offset(0, -150);
  c.drawCircle(
    isi,
    290,
    Paint()
      ..shader = ui.Gradient.radial(isi, 290, [
        const Color(0xFFBFE8B0).withValues(alpha: 0.42 * a),
        const Color(0x00BFE8B0),
      ]),
  );
  for (final (x, y, w) in tepe) {
    final yuz = [
      (
        Offset(x - w, 0),
        Offset(x - w * 0.34, y * 0.42),
        const Color(0xFF1E4A3C),
      ),
      (
        Offset(x - w * 0.34, y * 0.42),
        Offset(x - w * 0.02, y * 0.30),
        const Color(0xFF2F6A50),
      ),
      (
        Offset(x - w * 0.02, y * 0.30),
        Offset(x + w * 0.42, y * 0.46),
        const Color(0xFF1C4236),
      ),
      (
        Offset(x + w * 0.42, y * 0.46),
        Offset(x + w, 0),
        const Color(0xFF102A24),
      ),
    ];
    for (final (i, (p, q, r)) in yuz.indexed) {
      final f = Path()
        ..moveTo(x, y)
        ..lineTo(p.dx, p.dy)
        ..lineTo(p.dx + (i == 0 ? 0 : -6), 0)
        ..lineTo(q.dx + (i == 3 ? 0 : 6), 0)
        ..lineTo(q.dx, q.dy)
        ..close();
      final par = 0.10 * math.sin(time * 0.9 + x + i);
      c.drawPath(
        f,
        Paint()
          ..shader = ui.Gradient.linear(Offset(x, y), Offset(x, 0), [
            Color.lerp(
              r,
              const Color(0xFF9CD8A0),
              0.24 + par,
            )!.withValues(alpha: a),
            r.withValues(alpha: a),
          ]),
      );
      c.drawPath(
        f,
        _stroke(
          Paint()..color = const Color(0xFFD8F4C8).withValues(alpha: 0.26 * a),
          1.1 / s.clamp(0.4, 2),
        ),
      );
    }
  }
  c.restore();
}

/// "Yalnız kuşların görebildiği bir köprü."
void _kKopru(Canvas c, double time, double u) {
  final ac = _span(u, 3.04, 3.34);
  final par = _gEase(_span(u, 3.12, 3.7));
  final git = _gEase(_span(u, 3.42, 3.98));
  _kBulutlar(c, 88, 150, 0.03, time * 4, tohum: 15, ara: 2.0);
  _kKaf(c, const Offset(650, 330), 0.58, time, 1);
  _gSis(c, 170, 350, 0.75);
  _kDeniz(c, time, 340, hiz: 5, t: 3);
  final yol = Path()
    ..moveTo(60, 316)
    ..cubicTo(210, 170, 420, 120, 640, 196);
  final m = yol.computeMetrics().first;
  // Işıktan ince yol: baştan uca belirir.
  final kes = m.extractPath(0, m.length * par);
  for (final (w, al) in const [(22.0, 0.12), (10.0, 0.22), (2.6, 0.85)]) {
    c.drawPath(
      kes,
      _stroke(Paint()..color = const Color(0xFFFFEDBE).withValues(alpha: al), w)
        ..maskFilter = w > 5
            ? MaskFilter.blur(BlurStyle.normal, w * 0.35)
            : null,
    );
  }
  // Kuşlar kanat kanada: köprünün korkuluğu.
  const n = 46;
  for (var i = 0; i < n; i++) {
    final t = ((i / n) + time * 0.012) % 1;
    final gor = ((par * 1.15 - t) * 9).clamp(0.0, 1.0);
    if (gor <= 0) continue;
    final q = m.getTangentForOffset(m.length * t)!;
    final yan = i.isEven ? -1.0 : 1.0;
    final o =
        q.position +
        Offset(0, yan * (9 - 5 * t)) +
        Offset(
          2.5 * math.sin(time * 1.3 + i * 1.9),
          2.2 * math.sin(time * 1.7 + i * 2.7),
        ) +
        Offset(0, -44 * (1 - gor));
    _gMarti(
      c,
      o,
      (0.98 - 0.52 * t) * (0.85 + 0.15 * (i % 3)),
      time * 1.5 + i * 0.73,
      gor * (0.95 - 0.3 * t),
    );
  }
  // Fişeğin dumanı iki yana çekilir.
  if (ac < 1) {
    final p = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    for (var i = 0; i < 16; i++) {
      final s = i.isEven ? -1.0 : 1.0;
      p.color = const Color(0xFF7A4526)
          .withValues(alpha: 0.42 * (1 - ac) * (1 - ac));
      c.drawCircle(
        Offset(
          390 + s * (30 + i * 17.0) + s * 330 * _gEase(ac),
          120 + (i * 53 % 190) - 30 * ac,
        ),
        44 + (i % 4) * 12.0,
        p,
      );
    }
  }
  final q = m.getTangentForOffset(m.length * (0.10 + 0.34 * git))!.position;
  _wingedSaye(
    c,
    q + Offset(-6, -26 + 5 * math.sin(time * 1.7)),
    1.55 - 0.35 * git,
    time,
    1,
    spread: 0.45,
    flap: 0.16,
    rot: 0.03,
  );
}

// ------------------------------------------------------------------ 4

/// Hüdhüd konmuş: şeftali rengi göğüs, alaca kanat, açılıp kapanan taç.
/// Sağa bakar, ayakları orijinde, boyu ~46. [soz] konuşurken.
void _kHudhud(
  Canvas c,
  Offset ayak,
  double s,
  double time, {
  bool flip = false,
  double tac = 1,
  double soz = 0,
  double kanat = 0,
  bool ucus = false,
  double egil = 0,
}) {
  final el = _Deri(c, 1);
  final sol = math.sin(time * 2.1);
  final bas =
      0.05 * sol +
      soz * (0.13 * math.sin(time * 6.3) + 0.07 * math.sin(time * 9.7));
  c.save();
  c.translate(ayak.dx, ayak.dy);
  c.scale(flip ? -s : s, s);
  for (final x in ucus ? const <double>[] : const [-2.5, 3.0]) {
    c.drawPath(
      Path()
        ..moveTo(x * 0.6, -11)
        ..lineTo(x, -1)
        ..moveTo(x - 2.4, 0)
        ..lineTo(x, -1.4)
        ..lineTo(x + 3.4, 0),
      _stroke(Paint()..color = const Color(0xFF3A1B0E), 1.2),
    );
  }
  c.save();
  c.translate(0, -12);
  c.rotate(0.02 * sol);
  c.translate(0, 12);
  // Kuyruk: kara, ortası ak bantlı.
  final kuy = Path()
    ..moveTo(-10, -20)
    ..lineTo(-37, -9)
    ..lineTo(-35, -2.5)
    ..lineTo(-8, -13)
    ..close();
  el._deri(kuy, const Color(0xFF4A2A1C), kontur: 0.8);
  c.drawPath(
    Path()
      ..moveTo(-25, -14)
      ..lineTo(-21.5, -15.4)
      ..lineTo(-19, -9)
      ..lineTo(-22.6, -7.6)
      ..close(),
    Paint()..color = _Deri._isik.withValues(alpha: 0.85),
  );
  // Kanat: konunca kapanır; uçarken ikisi de çırpar.
  void kanatCiz(double k, double boy) {
    c.save();
    c.translate(ucus ? -1 : 6, -27);
    c.rotate(1.25 * k + 0.03 * sol);
    c.scale(boy, boy);
    final kn = Path()
      ..moveTo(3, -1)
      ..cubicTo(-6, -5, -20, 2, -31, 15)
      ..cubicTo(-20, 18, -4, 15, 2, 8)
      ..close();
    el._deri(kn, const Color(0xFF3E2418), kontur: 0.8);
    c.clipPath(kn);
    for (var i = 0; i < 4; i++) {
      c.drawPath(
        Path()
          ..moveTo(-3.0 - i * 6.2, -4)
          ..quadraticBezierTo(-6.0 - i * 6.2, 6, -1.0 - i * 6.2, 20),
        _stroke(Paint()..color = _Deri._isik.withValues(alpha: 0.88), 2.1),
      );
    }
    c.restore();
  }

  if (ucus) kanatCiz(kanat + 0.35, 1.3);
  // Gövde.
  el._deri(
    Path()
      ..moveTo(-14, -18)
      ..cubicTo(-11, -30, 2, -34, 11, -33)
      ..cubicTo(17, -28, 15, -14, 6, -10.5)
      ..cubicTo(-2, -8, -11, -10, -14, -18)
      ..close(),
    const Color(0xFFD9824A),
    kontur: 0.9,
  );
  kanatCiz(kanat, ucus ? 1.35 : 1);
  // Baş, gaga, taç.
  c.save();
  c.translate(10, -31);
  c.rotate(bas + egil);
  for (var i = 0; i < 8; i++) {
    final ac = -2.95 + i * (0.10 + 0.16 * tac);
    final b = 15.5 - (i - 3.5).abs() * 1.1;
    c.save();
    c.translate(2.5, -8);
    c.rotate(ac + 0.02 * math.sin(time * 5 + i));
    el._deri(
      Path()
        ..moveTo(0, -1.0)
        ..quadraticBezierTo(b * 0.7, -2.5, b, 0)
        ..quadraticBezierTo(b * 0.7, 2.5, 0, 1.0)
        ..close(),
      const Color(0xFFE0904A),
      kontur: 0.5,
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(b - 1.4, 0), width: 4, height: 2.9),
      Paint()..color = const Color(0xFF1E0D06),
    );
    c.drawCircle(Offset(b - 5, 0), 0.75, Paint()..color = _Deri._isik);
    c.restore();
  }
  el._deri(
    Path()
      ..moveTo(-3, 3)
      ..cubicTo(-5, -7, -1, -13, 5, -13)
      ..cubicTo(11, -13, 13, -8, 11.5, -5)
      ..cubicTo(9, 0, 6, 3, 5, 6)
      ..close(),
    const Color(0xFFD9824A),
    kontur: 0.9,
  );
  final ag = soz * (0.5 + 0.5 * math.sin(time * 12.6)) * 0.16;
  for (final (y, r) in [(-7.6, -ag * 0.5), (-6.4, ag)]) {
    c.save();
    c.translate(10.6, y);
    c.rotate(r);
    c.drawPath(
      Path()
        ..moveTo(0, -1.3)
        ..quadraticBezierTo(12, -0.6, 21, 5.4)
        ..quadraticBezierTo(11, 1.6, 0, 1.2)
        ..close(),
      Paint()..color = const Color(0xFF2A140B),
    );
    c.restore();
  }
  c.drawCircle(const Offset(6.6, -7.6), 1.7, Paint()..color = _Deri._isik);
  c.drawCircle(const Offset(7.0, -7.6), 0.95, Paint()..color = _Deri._kontur);
  c.restore();
  c.restore();
  c.restore();
}

/// Kırık güneş: altın yaldızlı deri teker; bir dilimi kopmuş, çatlaklardan
/// ışık sızar.
void _kGunes(Canvas c, Offset m, double r, double time, double a) {
  c.drawCircle(
    m,
    r * 2.7,
    Paint()
      ..shader = ui.Gradient.radial(
        m,
        r * 2.7,
        [
          const Color(0xFFFFE6A8).withValues(alpha: 0.62 * a),
          const Color(0xFFFFC060).withValues(alpha: 0.20 * a),
          const Color(0x00FFC060),
        ],
        const [0, 0.42, 1],
      ),
  );
  c.save();
  c.translate(m.dx, m.dy);
  // Yaldızlı ışınlar: biri uzun biri kısa; kopan yanda yok.
  for (var i = 0; i < 24; i++) {
    final q = i * math.pi / 12 + time * 0.03;
    final yer = (q + 0.35) % (2 * math.pi);
    if (yer < 0.95) continue;
    final b = r * (i.isEven ? 1.52 : 1.28) + 2 * math.sin(time * 2 + i * 1.7);
    final n = Offset(-math.sin(q), math.cos(q)) * (r * 0.075);
    final d = Offset(math.cos(q), math.sin(q));
    final p0 = d * r * 1.09;
    c.drawPath(
      Path()
        ..moveTo((p0 + n).dx, (p0 + n).dy)
        ..lineTo((d * b).dx, (d * b).dy)
        ..lineTo((p0 - n).dx, (p0 - n).dy)
        ..close(),
      Paint()..color = const Color(0xFFD98A2A).withValues(alpha: 0.85 * a),
    );
  }
  void parca(double a0, double a1, Offset kay, double don) {
    c.save();
    c.translate(kay.dx, kay.dy);
    c.rotate(don);
    final p = Path()
      ..moveTo(0, 0)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: r),
        a0,
        a1 - a0,
        false,
      )
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          r,
          [
            const Color(0xFFFFF4CC).withValues(alpha: a),
            const Color(0xFFF7C45C).withValues(alpha: a),
            const Color(0xFFC8742A).withValues(alpha: a),
          ],
          const [0, 0.6, 1],
        ),
    );
    c.save();
    c.clipPath(p);
    for (final k in const [0.45, 0.78]) {
      c.drawCircle(
        Offset.zero,
        r * k,
        _stroke(
          Paint()..color = const Color(0xFF7A3A14).withValues(alpha: 0.55 * a),
          1.2,
        ),
      );
    }
    for (var i = 0; i < 20; i++) {
      final q = i * math.pi / 10;
      c.drawCircle(
        Offset(math.cos(q), math.sin(q)) * r * 0.62,
        r * 0.035,
        Paint()..color = const Color(0xFF7A3A14).withValues(alpha: 0.5 * a),
      );
    }
    c.restore();
    c.drawPath(
      p,
      _stroke(
        Paint()..color = const Color(0xFF4A200C).withValues(alpha: a),
        1.5,
      ),
    );
    c.restore();
  }

  final oy = 1.5 * math.sin(time * 1.1);
  parca(0.62, 2.35, Offset(-1, 2.5 + oy * 0.3), 0);
  parca(2.35, 4.1, Offset(-3, -0.5), 0);
  parca(4.1, 2 * math.pi - 0.35, Offset(1.5, -2.5 - oy * 0.3), 0);
  // Kopan dilim, parçalarıyla uzakta süzülür.
  parca(-0.35, 0.62, Offset(r * 0.46, 5 + oy * 2), 0.16 + 0.03 * oy);
  for (final (x, y, s) in const [
    (1.62, -0.32, 0.10),
    (1.78, 0.36, 0.07),
    (1.46, 0.62, 0.08),
    (1.95, 0.02, 0.05),
  ]) {
    final o = Offset(x * r, y * r + 3 * math.sin(time * 0.9 + x * 9));
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(time * 0.3 + x * 7);
    final b = r * s;
    c.drawPath(
      Path()
        ..moveTo(-b, b * 0.7)
        ..lineTo(0, -b)
        ..lineTo(b, b * 0.5)
        ..close(),
      Paint()..color = const Color(0xFFF2B850).withValues(alpha: a),
    );
    c.restore();
  }
  c.restore();
}

/// "Ben Hüdhüd'üm… Kandilciler onu yalnız kendilerine istedi; güneş
/// kırıldı."
void _kHudhudGelir(Canvas c, double time, double u) {
  final kam = _span(u, 4, 5);
  _gKamera(c, 1 + 0.045 * kam, const Offset(390, 230), () {
    _kBulutlar(c, 100, 140, 0.03, time * 3, tohum: 17, ara: 2.4);
    _kGunes(c, const Offset(590, 118), 50, time, _span(u, 4.0, 4.2));
    _kBulutlar(c, 262, 190, 0.16, time * 4, tohum: 12, ara: 1.1);
    // Uzak bir bulutun üstünde Kandilciler: fenerleri güneşin ışığını çeker.
    final kan = _span(u, 4.5, 4.64);
    if (kan > 0 && ShadowArt.ready) {
      _katman(c, kan, () {
        _kBulut(c, const Offset(628, 290), 270, 0.42, tohum: 31);
        for (final (i, x) in const [574.0, 626.0, 678.0].indexed) {
          const s = 1.12;
          final sal = 0.05 * math.sin(time * 1.5 + i);
          final art = guardLampArt(
            0.1 + i * 0.2,
            0,
            0,
            0,
            sal,
            illustrated: true,
          );
          final d = (art - guardArtFeet) * (guardArtScale * s);
          final l = Offset(x - d.dx, 262 + d.dy);
          c.drawCircle(
            l,
            26,
            Paint()
              ..shader = ui.Gradient.radial(l, 26, [
                Cartoon.danger.withValues(alpha: 0.5),
                Cartoon.danger.withValues(alpha: 0),
              ]),
          );
          for (var j = 0; j < 8; j++) {
            final q = (time * 0.42 + j / 8 + i * 0.13) % 1;
            final bas = const Offset(590, 118) + Offset((i - 1) * 24.0, 44);
            final p =
                Offset.lerp(bas, l, q * q)! +
                Offset(9 * math.sin(q * 7 + i * 2 + time), 0);
            c.drawCircle(p, 2.2 - q, _hole(0.9 * math.sin(math.pi * q)));
          }
          c.save();
          c.translate(x, 262);
          c.scale(-s, s);
          drawShadowGuard(
            c,
            feet: Offset.zero,
            phase: 0.1 + i * 0.2,
            weight: 0,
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
            lampGlass: Cartoon.danger.withValues(alpha: 0.9),
          );
          c.restore();
        }
      });
    }
    _kDeniz(c, time, 356, hiz: 4, t: 5);
    _kBulut(c, const Offset(318, 356), 420, 0.86, tohum: 40);
    _wingedSaye(
      c,
      const Offset(222, 316),
      1.75,
      time,
      1,
      spread: 0.95,
      size: 0.72,
      flap: 0.03,
      fly: false,
    );
    // Uçarak gelir, kanatlarını açıp frenler, konar.
    final in_ = _span(u, 4.04, 4.32);
    const kon = Offset(384, 300);
    if (in_ < 1) {
      final e = _gEase(in_);
      final p =
          Offset.lerp(const Offset(840, 60), kon + const Offset(0, -34), e)! +
          Offset(0, 46 * math.sin(math.pi * e));
      final fren = _span(u, 4.24, 4.32);
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(-0.10 + 0.45 * fren);
      _kHudhud(
        c,
        const Offset(0, 22),
        1.9,
        time,
        flip: true,
        tac: 0.1 + 0.6 * fren,
        kanat: 1.15 + 0.85 * math.sin(time * (13 + 5 * fren)),
        ucus: true,
      );
      c.restore();
    } else {
      final otur = _gEase(_span(u, 4.32, 4.38));
      _kHudhud(
        c,
        kon + Offset(0, -14 * (1 - otur)),
        2.1,
        time,
        flip: true,
        tac:
            0.25 +
            0.75 * _gEase(_span(u, 4.36, 4.44)) +
            0.1 * math.sin(time * 1.9),
        soz: _span(u, 4.40, 4.44) * (1 - _span(u, 4.93, 4.96)),
        kanat: 1 - otur,
      );
    }
  });
}

// ------------------------------------------------------------------ 5

/// Bembeyaz kanatlı at, eklemli: sağa bakar, toynakları orijinin
/// hizasında, boyu ~100. [kos] 1 dörtnala, 0 durur; [bak] başını çevirir.
void _kAt(
  Canvas c,
  Offset yer,
  double h,
  double time, {
  bool flip = false,
  double kos = 1,
  double kanat = 0.4,
  double cirpis = 0,
  double bak = 0,
  double a = 1,
  bool kanatli = true,
  (Color, Color)? don,
  (Color, Color)? cul,
  double? evre,
}) {
  if (a <= 0.01) return;
  final k = h / 100;
  c.save();
  c.translate(yer.dx, yer.dy);
  c.scale(flip ? -k : k, k);
  if (a < 0.99) {
    c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, a));
  }
  const kontur = Color(0xFF5A3018);
  void ak(Path p, {double g = 0, double w = 1.1}) {
    final b = p.getBounds();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, [
          Color.lerp(
            don?.$1 ?? const Color(0xFFFFF6E0),
            don == null ? const Color(0xFFC89A68) : const Color(0xFF241008),
            g,
          )!,
          Color.lerp(
            don?.$2 ?? const Color(0xFFF0D8B0),
            don == null ? const Color(0xFFA87848) : const Color(0xFF241008),
            g,
          )!,
        ]),
    );
    c.drawPath(
      p,
      _stroke(Paint()..color = kontur, w)..strokeJoin = StrokeJoin.round,
    );
  }

  final f = (evre ?? time * 1.55) % 1;
  final zip = kos * 5.5 * math.sin(2 * math.pi * (f + 0.12));
  final sal = kos * 0.075 * math.sin(2 * math.pi * (f + 0.32));
  c.translate(0, -zip - 2 * kos);
  c.translate(0, -58);
  c.rotate(sal);
  c.translate(0, 58);

  final el = _Deri(c, 1);
  // Bacak: kalça, diz ve topuk; ayak dörtnalanın yolunu çizer.
  void bacak(Offset hip, double faz, bool arka, bool uzak) {
    final q = (f + faz) % 1;
    Offset ayak;
    double top;
    if (q < 0.42) {
      final t = q / 0.42;
      ayak = Offset(24 - 48 * t, 0);
      top = 0.5 * t;
    } else {
      final t = (q - 0.42) / 0.58;
      ayak = Offset(-24 + 48 * sm3(t), -21 * math.sin(math.pi * t));
      top = 0.5 + 0.9 * math.sin(math.pi * t) - 0.5 * t;
    }
    final dur = Offset(arka ? -6 : 1, 0);
    final hedef =
        Offset(hip.dx, 0) + Offset.lerp(dur, ayak, kos)! + const Offset(0, -6);
    const ust = 22.0, alt = 20.5;
    var d = hedef - hip;
    final dist = d.distance.clamp(10.0, ust + alt - 0.2);
    d = d / math.max(0.01, d.distance) * dist;
    final al = math.acos(
      ((ust * ust + dist * dist - alt * alt) / (2 * ust * dist)).clamp(
        -1.0,
        1.0,
      ),
    );
    final yon = math.atan2(d.dy, d.dx) + (arka ? al : -al);
    final diz = hip + Offset(math.cos(yon), math.sin(yon)) * ust;
    final bilek = hip + d;
    final g = uzak ? 0.55 : 0.0;
    ak(el._uzuv(diz, bilek, 3.4, 2.5), g: g, w: 1);
    ak(el._uzuv(hip, diz, arka ? 9.6 : 7.6, 3.9), g: g, w: 1);
    c.save();
    c.translate(bilek.dx, bilek.dy);
    c.rotate(top * kos);
    ak(
      Path()
        ..moveTo(-2.4, -1)
        ..lineTo(2.4, -1)
        ..lineTo(5.4, 6)
        ..lineTo(-2.6, 6)
        ..close(),
      g: 0.9,
      w: 0.9,
    );
    c.restore();
  }

  void kanatCiz(double g, double kay) {
    c.save();
    c.translate(5 + kay, -72);
    final ac = -2.15 + 0.95 * (1 - kanat) + 0.55 * math.sin(cirpis + kay * 0.1);
    for (var kat = 0; kat < 2; kat++) {
      final n = kat == 0 ? 9 : 7;
      for (var i = n - 1; i >= 0; i--) {
        final t = i / (n - 1);
        final q = ac - (0.95 * kanat + 0.12) * (t - 0.2) * 1.25;
        final b =
            (kat == 0 ? 66 : 42) *
            (0.62 + 0.38 * math.sin(math.pi * (0.25 + 0.6 * (1 - t))));
        c.save();
        c.rotate(q);
        ak(
          Path()
            ..moveTo(0, -2.4)
            ..cubicTo(b * 0.4, -6.6, b * 0.86, -5.4, b, 0.6)
            ..cubicTo(b * 0.82, 4.4, b * 0.4, 4.2, 0, 2.4)
            ..close(),
          g: g + 0.08 * (i % 2),
          w: 0.8,
        );
        c.drawLine(
          Offset(b * 0.2, -0.4),
          Offset(b * 0.88, 0),
          _stroke(Paint()..color = kontur.withValues(alpha: 0.35), 0.6),
        );
        if (kat == 0) {
          c.drawCircle(
            Offset(b * 0.84, 0),
            1.5,
            Paint()..color = const Color(0xFFB4342A).withValues(alpha: 1 - g),
          );
        }
        c.restore();
      }
    }
    c.restore();
  }

  Path yele(Offset p, double yon, double boy, double en, int t) {
    final u0 = <Offset>[], u1 = <Offset>[];
    for (var i = 0; i <= 8; i++) {
      final s = i / 8;
      final q =
          yon +
          (0.30 + 0.25 * kos) *
              math.sin(time * (3 + 4 * kos) - s * 3.4 + t) *
              s +
          0.75 * s * (1 - kos);
      final o = p + Offset(math.cos(q), math.sin(q)) * boy * s;
      final nn =
          Offset(-math.sin(q), math.cos(q)) *
          en *
          math.sin(math.pi * (0.18 + 0.82 * s));
      u0.add(o + nn);
      u1.add(o - nn);
    }
    final y = Path()..moveTo(p.dx, p.dy);
    for (final o in [...u0, ...u1.reversed]) {
      y.lineTo(o.dx, o.dy);
    }
    return y..close();
  }

  if (kanatli) kanatCiz(0.42, 5);
  bacak(const Offset(20, -47), 0.10, false, true);
  bacak(const Offset(-25, -48), 0.60, true, true);
  // Kuyruk.
  for (var i = 0; i < 4; i++) {
    ak(
      yele(
        Offset(-34, -62 + i * 1.4),
        math.pi + 0.12 - i * 0.14 - 0.75 * (1 - kos),
        44.0 - i * 4,
        3.6,
        i,
      ),
      g: 0.16 * (i % 2) + 0.12,
      w: 0.8,
    );
  }
  bacak(const Offset(-23, -47), 0.50, true, false);
  // Gövde ile boyun tek deri: göğüs dolgun, karın çekik, sağrı yuvarlak.
  final boyun =
      0.10 * kos - 0.12 * bak + sal * -1.2 + 0.02 * math.sin(time * 1.6);
  final cb = math.cos(boyun), sb = math.sin(boyun);
  final donme = Float64List(16)
    ..[0] = cb
    ..[1] = sb
    ..[4] = -sb
    ..[5] = cb
    ..[10] = 1
    ..[12] = 24
    ..[13] = -68
    ..[15] = 1;
  ak(
    Path.combine(
      PathOperation.union,
      Path()
        ..moveTo(-36, -58)
        ..cubicTo(-36, -74, -20, -76, -6, -71)
        ..cubicTo(6, -68, 14, -75, 24, -76)
        ..cubicTo(36, -70, 36, -56, 27, -46)
        ..cubicTo(14, -39, 2, -41, -10, -45)
        ..cubicTo(-22, -42, -34, -44, -36, -58)
        ..close(),
      (Path()
            ..moveTo(-14, 0)
            ..cubicTo(-4, -10, 5, -28, 15, -41)
            ..lineTo(24, -31)
            ..cubicTo(17, -20, 13, -4, 7, 14)
            ..lineTo(-6, 14)
            ..close())
          .transform(donme),
    ),
  );
  bacak(const Offset(23, -48), 0.0, false, false);
  // Omzunda, sağrısında bozkır kıvrımı; sırtında işlemeli çul.
  final iz = don == null ? const Color(0xFF9A5A2A) : _zIsik;
  _mCiz(c, _Mo.burgu, const Offset(25, -57), 6.4, r: iz, a: 0.75);
  _mCiz(c, _Mo.burgu, const Offset(-26, -59), 6.6, r: iz, a: 0.75, ters: true);
  if (cul != null) {
    final p = Path()
      ..moveTo(-15, -74)
      ..quadraticBezierTo(-2, -69, 13, -73)
      ..lineTo(16, -44)
      ..quadraticBezierTo(0, -39, -17, -44)
      ..close();
    el._deri(p, cul.$1);
    c.save();
    c.clipPath(p);
    c.drawPath(
      Path()
        ..moveTo(-18, -47.5)
        ..quadraticBezierTo(0, -42.5, 17, -47.5),
      _stroke(Paint()..color = _Deri._b(cul.$2), 3.6),
    );
    c.restore();
    _mCiz(c, _Mo.koc, const Offset(-0.6, -58.4), 7.4);
    for (var i = 0; i < 7; i++) {
      final x = -14.0 + i * 4.7;
      final y = -43.6 + 3.4 * (1 - (x / 16) * (x / 16));
      el._delik(Offset(x, y - 2.8), 0.8);
      c.drawLine(
        Offset(x, y),
        Offset(x - 1.4 * kos + 0.5 * math.sin(time * 3 + i), y + 5),
        _stroke(Paint()..color = cul.$2, 1.1),
      );
    }
    // Eyer.
    el._deri(
      Path()
        ..moveTo(-11, -72)
        ..quadraticBezierTo(-12, -80, -7, -79)
        ..quadraticBezierTo(0, -72, 6, -80)
        ..quadraticBezierTo(10, -81, 9, -72.4)
        ..quadraticBezierTo(0, -69, -11, -72)
        ..close(),
      cul.$2,
    );
  }
  // Yele ve baş.
  c.save();
  c.translate(24, -68);
  c.rotate(boyun);
  for (var i = 0; i < 6; i++) {
    final s = i / 5;
    ak(
      yele(
        Offset(-3 + 17 * s, -2 - 32 * s),
        math.pi + 0.55 - 0.3 * s - 0.5 * (1 - kos),
        23 - 5 * s,
        3.0,
        i * 2,
      ),
      g: 0.12 * (i % 2) + 0.10,
      w: 0.7,
    );
  }
  c.save();
  c.translate(18, -35);
  c.rotate(0.35 - 0.25 * bak);
  ak(
    Path()
      ..moveTo(-4, -7)
      ..cubicTo(4, -10, 12, -6, 24, 1)
      ..cubicTo(28, 3, 28, 8, 24, 9)
      ..cubicTo(16, 10, 10, 9, 3, 10)
      ..cubicTo(-4, 9, -7, 0, -4, -7)
      ..close(),
  );
  for (final x in const [-3.0, 1.0]) {
    ak(
      Path()
        ..moveTo(x - 2, -6)
        ..quadraticBezierTo(x - 3, -13, x + 1, -16)
        ..quadraticBezierTo(x + 4, -11, x + 3, -7)
        ..close(),
      w: 0.8,
    );
  }
  c.drawCircle(const Offset(6.5, -1), 1.7, Paint()..color = kontur);
  c.drawCircle(const Offset(7.1, -1.5), 0.55, _hole(1));
  c.drawCircle(const Offset(23.5, 4), 0.9, Paint()..color = kontur);
  c.drawPath(
    Path()
      ..moveTo(23, 7.6)
      ..quadraticBezierTo(20, 6.6, 18, 7.4),
    _stroke(Paint()..color = kontur, 0.8),
  );
  if (cul != null) {
    // Başlık: alında hilal, çenede al püskül.
    final k = _stroke(Paint()..color = cul.$2, 1.5);
    c.drawLine(const Offset(13, -5.4), const Offset(12, 9.4), k);
    c.drawPath(
      Path()
        ..moveTo(-1, -8)
        ..quadraticBezierTo(2, 1, 0, 9.6),
      k,
    );
    c.drawLine(const Offset(1, 0), const Offset(12.6, 2), k);
    c.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(12.6, -4), radius: 3)),
        Path()..addOval(
          Rect.fromCircle(center: const Offset(13.8, -4.8), radius: 2.4),
        ),
      ),
      Paint()..color = _zIsik,
    );
    for (final q in const [-0.3, 0.0, 0.3]) {
      c.drawLine(
        const Offset(4, 10),
        Offset(4 + 9 * math.sin(q - 0.5 * kos), 10 + 11 * math.cos(q)),
        _stroke(Paint()..color = const Color(0xFFB4342A), 1.5),
      );
    }
  }
  c.restore();
  c.restore();
  if (kanatli) kanatCiz(0, 0);
  if (a < 0.99) c.restore();
  c.restore();
}

double sm3(double v) => v * v * (3 - 2 * v);

/// "Tulpar! Yiğitlerin atı."
void _kTulpar(Canvas c, double time, double u) {
  final gel = _span(u, 5.02, 5.42);
  final dur = _gEase(_span(u, 5.34, 5.46));
  final git = _span(u, 5.80, 5.97);
  _kBulutlar(c, 92, 150, 0.03, time * 3, tohum: 19, ara: 2.1);
  final e = 1 - (1 - gel) * (1 - gel);
  final x = 930 - 380 * e - 430 * git * git;
  final y = 288 - 24 * math.sin(math.pi * e) - 250 * git * git;
  final kos = math.max(1 - dur, _gEase(_span(u, 5.78, 5.83)));
  // Ardında ışıklı bir iz.
  if (kos > 0.05) {
    for (var i = 0; i < 14; i++) {
      final q = (time * 1.1 + i / 14) % 1;
      c.drawCircle(
        Offset(x + 50 + 150 * q, y - 50 + (i * 31 % 56) + 70 * git * q),
        2.6 * (1 - q),
        _hole(0.8 * (1 - q) * kos),
      );
    }
  }
  final h = Offset(x, y - 70);
  c.drawCircle(
    h,
    150,
    Paint()
      ..shader = ui.Gradient.radial(h, 150, [
        const Color(0xFFFFF2D0).withValues(alpha: 0.42 * (1 - git)),
        const Color(0x00FFF2D0),
      ]),
  );
  _kBulutlar(c, 292, 210, 0.22, time * 4, tohum: 23, ara: 0.8);
  _kAt(
    c,
    Offset(x, y),
    150,
    time,
    flip: true,
    kos: kos,
    kanat: 0.35 + 0.65 * kos,
    cirpis: time * (1.4 + 7 * kos),
    cul: _vTulparCul,
    bak: dur * (1 - _span(u, 5.76, 5.8)),
    a: (1 - _span(u, 5.88, 5.97)) * _span(u, 5.02, 5.07),
  );
  _kBulutlar(c, 330, 250, 0.52, time * 7, tohum: 25, ara: 0.72);
  _kDeniz(c, time, 362, hiz: 4, t: 7);
  _kBulut(c, const Offset(208, 356), 400, 0.86, tohum: 40);
  _wingedSaye(
    c,
    const Offset(142, 316),
    1.75,
    time,
    1,
    spread: 0.95,
    size: 0.72,
    flap: 0.03,
    fly: false,
  );
  _kHudhud(
    c,
    const Offset(254, 302),
    2.1,
    time,
    tac: 0.35 + 0.65 * _gEase(_span(u, 5.42, 5.48)),
    soz: _span(u, 5.44, 5.48) * (1 - _span(u, 5.76, 5.8)),
  );
}
