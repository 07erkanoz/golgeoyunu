part of 'perde.dart';

// Boyalı deri tasvirler: açılıştaki Karagöz ile Hacivat gibi yarı saydam
// boyalı, oymalı (nevreganla delinmiş) deri; kalça, diz, omuz, dirsek ve
// boyun çivili eklemlerdir. Boy 100 birim, ayaklar orijinde, sağa bakar.

enum _DBaslik { sarik, kavuk, bork, kulah, acik, tul, tac }

enum _DSakal { yok, kisa, uzun }

/// Bir tasvirin boyaları ve kesimi.
class _DeriLook {
  const _DeriLook({
    required this.kaftan,
    required this.astar,
    required this.salvar,
    this.kusak = const Color(0xFFD9A441),
    this.cizme = const Color(0xFF9A2E1E),
    this.baslik = _DBaslik.sarik,
    this.baslikRenk = const Color(0xFFF0DDB8),
    this.sakal = _DSakal.kisa,
    this.sakalRenk = const Color(0xFF2A1810),
    this.pelerin,
    this.uzun = false,
    this.genis = 1,
    this.nurlu = false,
    this.motif = _Mo.lale,
  });

  final Color kaftan, astar, salvar, kusak, cizme, baslikRenk, sakalRenk;
  final _DBaslik baslik;
  final _DSakal sakal;

  /// Sırtından dökülen kürklü pelerin.
  final Color? pelerin;

  /// Kaftan bileğe dek iner (padişah, bilge).
  final bool uzun;
  final double genis;

  /// Peygamber: yüzü çizilmez; minyatürlerdeki gibi peçeli, başı nurdan
  /// alevle çevrilidir.
  final bool nurlu;

  /// Kaftanına işlenen motif: kişinin kimliği.
  final _Mo motif;
}

/// Eklemlerin açıları. Kollar: omuz açısı 0 aşağı, artı öne; dirsek artı
/// içe. Ayaklar: ayak merkezine göre yer (null ise dik durur).
class _DeriPose {
  const _DeriPose({
    this.egim = 0,
    this.bas = 0,
    this.omuzOn = 0.25,
    this.dirsekOn = 0.35,
    this.omuzArka = -0.15,
    this.dirsekArka = 0.3,
    this.ayakOn = const Offset(5, 0),
    this.ayakArka = const Offset(-5, 0),
    this.tabanOn = 0,
    this.tabanArka = 0,
    this.kalca = 0,
    this.etek = 0,
    this.kanat,
    this.cirpis = 0,
    this.kanatAci = 0,
  });

  /// [yol] (kendi boyunun birimiyle) yürüyen adım: basan ayak yerde kalır.
  /// [guc] 0 duruş, 1 yürüyüş, 1,6 koşu.
  factory _DeriPose.yuru(
    double yol,
    double guc, {
    double guc01 = 1,
    double omuz = 0,
    double? kanat,
    double cirpis = 0,
  }) {
    final boy = 15.0 * guc; // yarım adım
    final basma = 0.62 - 0.14 * (guc - 1).clamp(0.0, 1.0);
    final tur = 2 * boy / basma;
    final f = guc <= 0 ? 0.0 : (yol / tur) % 1;
    // Adımın boyu sabittir, [guc01] yalnız genliği söndürür: yavaşlarken
    // evre zıplamaz.
    final g = guc * guc01;
    (Offset, double) ayak(double q) {
      q %= 1;
      if (guc <= 0) return (Offset.zero, 0);
      if (q < basma) {
        final k = q / basma;
        final topuk = k > 0.7 ? (k - 0.7) / 0.3 : 0.0;
        return (
          Offset(boy - 2 * boy * k, -2.5 * topuk) * guc01,
          0.5 * topuk * guc01,
        );
      }
      final k = (q - basma) / (1 - basma);
      final e = k * k * (3 - 2 * k);
      return (
        Offset(
              -boy + 2 * boy * e,
              -math.sin(k * math.pi) * 9 * guc - 2.5 * (1 - k),
            ) *
            guc01,
        (0.5 * (1 - k) - 0.35 * math.sin(k * math.pi)) * guc01,
      );
    }

    final (on, tOn) = ayak(f);
    final (arka, tArka) = ayak(f + 0.5);
    final s = math.sin(2 * math.pi * f);
    return _DeriPose(
      egim: 0.05 * g * g,
      bas: -0.04 * g,
      omuzOn: 0.12 - 0.5 * g * math.cos(2 * math.pi * f) + omuz,
      dirsekOn: 0.35 + 0.3 * g,
      omuzArka: 0.12 + 0.5 * g * math.cos(2 * math.pi * f),
      dirsekArka: 0.35 + 0.3 * g,
      ayakOn: on,
      ayakArka: arka,
      tabanOn: tOn,
      tabanArka: tArka,
      kalca: 1.4 * g * math.cos(4 * math.pi * f).abs(),
      etek: -0.10 * g + 0.05 * s * g,
      kanat: kanat,
      cirpis: cirpis,
    );
  }

  final double egim, bas, omuzOn, dirsekOn, omuzArka, dirsekArka;
  final Offset ayakOn, ayakArka;
  final double tabanOn, tabanArka;

  /// Kalçanın alçalması (birim).
  final double kalca;

  /// Eteğin ve pelerinin geride kalışı (radyan).
  final double etek;

  /// Sırtında kanat: null yok, 0 kapalı, 1 açık; [cirpis] -1..1.
  final double? kanat;
  final double cirpis;

  /// Kanadın ayaklara doğru yatması (radyan): yatık uçarken yelken gibi
  /// dikilmesin.
  final double kanatAci;

  _DeriPose lerp(_DeriPose o, double t) {
    double l(double a, double b) => a + (b - a) * t;
    return _DeriPose(
      egim: l(egim, o.egim),
      bas: l(bas, o.bas),
      omuzOn: l(omuzOn, o.omuzOn),
      dirsekOn: l(dirsekOn, o.dirsekOn),
      omuzArka: l(omuzArka, o.omuzArka),
      dirsekArka: l(dirsekArka, o.dirsekArka),
      ayakOn: Offset.lerp(ayakOn, o.ayakOn, t)!,
      ayakArka: Offset.lerp(ayakArka, o.ayakArka, t)!,
      tabanOn: l(tabanOn, o.tabanOn),
      tabanArka: l(tabanArka, o.tabanArka),
      kalca: l(kalca, o.kalca),
      etek: l(etek, o.etek),
      kanat: kanat == null && o.kanat == null
          ? null
          : l(kanat ?? 0, o.kanat ?? 0),
      cirpis: l(cirpis, o.cirpis),
      kanatAci: l(kanatAci, o.kanatAci),
    );
  }
}

const _dHezarfen = _DeriLook(
  kaftan: Color(0xFF2F6F73),
  astar: Color(0xFFC8862E),
  salvar: Color(0xFF7A2A20),
  kusak: Color(0xFFD9A441),
  cizme: Color(0xFFB8702C),
);

const _dPadisah = _DeriLook(
  kaftan: Color(0xFF8E2420),
  astar: Color(0xFFE0B050),
  salvar: Color(0xFF274A6A),
  kusak: Color(0xFFF0D080),
  cizme: Color(0xFFD9A441),
  baslik: _DBaslik.kavuk,
  pelerin: Color(0xFF2E5A45),
  uzun: true,
  genis: 1.28,
);

/// Tasviri çizen el.
class _Deri {
  _Deri(this.c, this.a, [this.nur = 0]);

  /// Boyanın kısılmaması (0-1): ışıklı kişiler (Ak Ana, melek).
  final double nur;
  Color _r(Color k) => nur <= 0 ? _b(k) : Color.lerp(_b(k), k, nur)!;

  final Canvas c;

  /// Görünürlük: bütün tasvir tek katmanda söner (parçalar birbirinin
  /// içinden görünmez).
  final double a;

  static const _ten = Color(0xFFD9A066);
  static const _kontur = Color(0xFF1E0D06);
  static const _isik = Color(0xFFFFE3A8);

  /// Kısık boya: perde gölge kalsın, Sâye'yi bastırmasın. Koyu, derin
  /// renkler; ortası arkadan vuran ışıkla ısınır (vitray gibi).
  static final _boyalar = <int, Color>{};
  static Color _b(Color c) => _boyalar.putIfAbsent(c.toARGB32(), () {
    final h = HSLColor.fromColor(c);
    return Color.lerp(
      h
          .withLightness((h.lightness * 0.44).clamp(0.05, 0.34))
          .withSaturation((h.saturation * 0.95).clamp(0.0, 1.0))
          .toColor(),
      const Color(0xFF2A1208),
      0.12,
    )!;
  });

  static void ciz(
    Canvas c,
    Offset feet,
    double h,
    _DeriLook l,
    _DeriPose p, {
    double a = 1,
    bool flip = false,
    double rot = 0,
    Offset? mihver,
    double nur = 0,
  }) {
    if (a <= 0.01) return;
    c.save();
    c.translate(feet.dx, feet.dy);
    final k = h / 100;
    c.scale(flip ? -k : k, k);
    if (rot != 0) {
      final m = mihver ?? const Offset(0, -46);
      c.translate(m.dx, m.dy);
      c.rotate(rot);
      c.translate(-m.dx, -m.dy);
    }
    final layer = a < 0.99;
    if (layer) {
      c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, a));
    }
    _Deri(c, a, nur)._hepsi(l, p);
    if (layer) c.restore();
    c.restore();
  }

  // ------------------------------------------------------------ deri

  /// Arkadan ışık alan boyalı deri: ortası aydınlık, kenarı koyu; çevresi
  /// koyu kontur.
  void _deri(Path p, Color boya, {double kontur = 1.1}) {
    final b = p.getBounds();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.radial(
          b.center,
          math.max(6, b.longestSide * 0.62),
          [
            Color.lerp(_r(boya), _isik, 0.16)!,
            _r(boya),
            Color.lerp(_r(boya), _kontur, 0.55)!,
          ],
          const [0, 0.55, 1],
        ),
    );
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = kontur * 0.9
        ..strokeJoin = StrokeJoin.round
        ..color = nur <= 0
            ? _kontur
            : Color.lerp(_kontur, const Color(0xFF8A6850), nur * 0.75)!,
    );
  }

  /// Oyma: ışığın geçtiği delikler.
  void _delik(Offset at, double r) =>
      c.drawCircle(at, r, Paint()..color = _isik.withValues(alpha: 0.92));

  void _sira(Offset p, Offset q, int n, double r) {
    for (var i = 0; i < n; i++) {
      _delik(Offset.lerp(p, q, (i + 0.5) / n)!, r);
    }
  }

  void _cizgi(Path p, Color renk, double w) => c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = renk == _kontur || renk.a < 1 ? renk : _r(renk),
  );

  /// Lale: Osmanlı kumaşının motifi, deriye oyulmuş.
  void _lale(Offset at, double s) {
    final p = Paint()..color = _isik.withValues(alpha: 0.88);
    c.drawPath(
      Path()
        ..moveTo(at.dx, at.dy + s)
        ..quadraticBezierTo(
          at.dx - s * 0.9,
          at.dy + s * 0.5,
          at.dx - s * 0.7,
          at.dy - s,
        )
        ..quadraticBezierTo(
          at.dx - s * 0.3,
          at.dy - s * 0.3,
          at.dx,
          at.dy - s * 1.1,
        )
        ..quadraticBezierTo(
          at.dx + s * 0.3,
          at.dy - s * 0.3,
          at.dx + s * 0.7,
          at.dy - s,
        )
        ..quadraticBezierTo(at.dx + s * 0.9, at.dy + s * 0.5, at.dx, at.dy + s)
        ..close(),
      p,
    );
  }

  void _civi(Offset at) {
    c.drawCircle(at, 1.5, Paint()..color = _kontur);
    c.drawCircle(at, 0.7, Paint()..color = _isik);
  }

  /// Uçları yuvarlak, kalınlığı değişen uzuv.
  Path _uzuv(Offset p, Offset q, double r0, double r1) {
    final d = q - p;
    final n = Offset(-d.dy, d.dx) / math.max(0.01, d.distance);
    final ang = math.atan2(d.dy, d.dx);
    return Path()
      ..moveTo((p + n * r0).dx, (p + n * r0).dy)
      ..arcTo(
        Rect.fromCircle(center: p, radius: r0),
        ang + math.pi / 2,
        math.pi,
        false,
      )
      ..lineTo((q - n * r1).dx, (q - n * r1).dy)
      ..arcTo(
        Rect.fromCircle(center: q, radius: r1),
        ang - math.pi / 2,
        math.pi,
        false,
      )
      ..close();
  }

  static Color _koyu(Color r, [double k = 0.34]) => Color.lerp(r, _kontur, k)!;

  // ------------------------------------------------------------ parçalar

  void _hepsi(_DeriLook l, _DeriPose p) {
    final hip = Offset(0, -46 + p.kalca);
    Offset ust(Offset q) => hip + rotKalem(q - const Offset(0, -46), p.egim);
    final omuz = ust(Offset(0.5, -75));
    final boyun = ust(const Offset(1, -79));

    if (p.kanat != null) _kanat(omuz + const Offset(-3, 2), p, arka: true);
    _kol(
      l,
      omuz + Offset(-2.5 * l.genis, 1),
      p.omuzArka + p.egim,
      p.dirsekArka,
      arka: true,
    );
    // İki kanat da sırttadır: gövdenin ardında kalır.
    if (p.kanat != null) _kanat(omuz + const Offset(-3, 2), p);
    if (l.pelerin != null) _pelerin(l, omuz, p);
    _bacak(l, hip + const Offset(-2, 0), p.ayakArka, p.tabanArka, arka: true);
    _bacak(l, hip + const Offset(2, 0), p.ayakOn, p.tabanOn);
    _govde(l, hip, p);
    _bas(l, boyun, p.egim * 0.4 + p.bas);
    _kol(l, omuz + Offset(1.5 * l.genis, 1), p.omuzOn + p.egim, p.dirsekOn);
  }

  /// Öndeki elin yeri ([ciz] ile aynı hesap), perde koordinatında.
  static Offset el(
    Offset feet,
    double h,
    _DeriLook l,
    _DeriPose p, {
    bool flip = false,
  }) {
    final hip = Offset(0, -46 + p.kalca);
    final omuz =
        hip +
        rotKalem(const Offset(0.5, -29), p.egim) +
        Offset(1.5 * l.genis, 1);
    Offset yon(double a) => Offset(math.sin(a), math.cos(a));
    final a = p.omuzOn + p.egim;
    final q = omuz + yon(a) * 17 + yon(a + p.dirsekOn) * 19;
    final k = h / 100;
    return feet + Offset((flip ? -q.dx : q.dx) * k, q.dy * k);
  }

  /// Arkadaki elin yeri.
  static Offset elArka(
    Offset feet,
    double h,
    _DeriLook l,
    _DeriPose p, {
    bool flip = false,
  }) {
    final omuz =
        Offset(0, -46 + p.kalca) +
        rotKalem(const Offset(0.5, -29), p.egim) +
        Offset(-2.5 * l.genis, 1);
    Offset yon(double a) => Offset(math.sin(a), math.cos(a));
    final a = p.omuzArka + p.egim;
    final q = omuz + yon(a) * 17 + yon(a + p.dirsekArka) * 19;
    final k = h / 100;
    return feet + Offset((flip ? -q.dx : q.dx) * k, q.dy * k);
  }

  static Offset rotKalem(Offset v, double r) => Offset(
    v.dx * math.cos(r) - v.dy * math.sin(r),
    v.dx * math.sin(r) + v.dy * math.cos(r),
  );

  void _bacak(
    _DeriLook l,
    Offset hip,
    Offset ayak,
    double taban, {
    bool arka = false,
  }) {
    const ust = 20.9, alt = 20.6;
    final bilek = ayak + const Offset(0, -5);
    var d = bilek - hip;
    final dist = d.distance.clamp(4.0, ust + alt - 0.1);
    d = d / math.max(0.01, d.distance) * dist;
    final base = math.atan2(d.dy, d.dx);
    final al = math.acos(
      ((ust * ust + dist * dist - alt * alt) / (2 * ust * dist)).clamp(
        -1.0,
        1.0,
      ),
    );
    final diz = hip + Offset(math.cos(base - al), math.sin(base - al)) * ust;
    final son = hip + d;
    final renk = arka ? _koyu(l.salvar) : l.salvar;
    final cizme = arka ? _koyu(l.cizme) : l.cizme;
    // Çizme: konçu, kalkık burnu.
    c.save();
    c.translate(son.dx, son.dy);
    c.rotate(taban);
    _deri(
      Path()
        ..moveTo(-3.4, -8)
        ..lineTo(3.2, -8)
        ..lineTo(3.6, 0.5)
        ..quadraticBezierTo(8, 1.2, 11.5, -0.6)
        ..quadraticBezierTo(13.2, -2.2, 13, -4)
        ..quadraticBezierTo(14.6, 2.6, 9, 5)
        ..lineTo(-3.8, 5)
        ..quadraticBezierTo(-4.6, 0, -3.4, -8)
        ..close(),
      cizme,
    );
    _sira(const Offset(-2.6, -6), const Offset(2.6, -6), 3, 0.55);
    c.restore();
    // Bol şalvar: diz altında toplanır.
    _deri(_uzuv(diz, son + const Offset(0, -6), 5.6, 3.6), renk);
    _deri(_uzuv(hip, diz, 7.4, 6), renk);
    if (!arka) {
      _sira(hip + const Offset(0, 6), diz, 4, 0.7);
      _civi(diz);
    }
  }

  void _govde(_DeriLook l, Offset hip, _DeriPose p) {
    final w = l.genis;
    // Etek: kalçadan salınır.
    final boy = l.uzun ? 41.0 : 25.0;
    c.save();
    c.translate(hip.dx, hip.dy - 4);
    c.rotate(
      p.egim * 0.35 * (l.uzun ? 1 - (p.kalca / 34).clamp(0.0, 1.0) : 1) -
          p.etek,
    );
    // Çökünce uzun kaftan yere serilir, yere batmaz.
    if (l.uzun && p.kalca > 2) {
      c.scale(1 + p.kalca * 0.010, (42 - p.kalca) / 42);
    }
    final yay = l.uzun ? 15.0 : 13.0;
    final etek = Path()
      ..moveTo(-7.5 * w, -2)
      ..cubicTo(-10 * w, boy * 0.4, -yay * w, boy * 0.7, -yay * w, boy)
      ..quadraticBezierTo(-yay * w * 0.4, boy + 3.5, 0, boy + 1)
      ..quadraticBezierTo(yay * w * 0.5, boy + 3.5, yay * w * 0.92, boy - 0.5)
      ..cubicTo(yay * w * 0.9, boy * 0.6, 9 * w, boy * 0.3, 7.5 * w, -2)
      ..close();
    _deri(etek, l.kaftan);
    c.save();
    c.clipPath(etek);
    // Önden açılan kaftan: astarın şeridi.
    _deri(
      Path()
        ..moveTo(1.5 * w, -4)
        ..lineTo(5.5 * w, -4)
        ..lineTo(9.5 * w, boy + 6)
        ..lineTo(3.5 * w, boy + 6)
        ..close(),
      l.astar,
      kontur: 0.8,
    );
    // Etek ucu şeridi ve oymaları.
    _cizgi(
      Path()
        ..moveTo(-yay * w - 2, boy - 4.6)
        ..quadraticBezierTo(0, boy - 1, yay * w + 2, boy - 4.6),
      l.kusak,
      2.2,
    );
    c.restore();
    for (var i = 0; i < 6; i++) {
      final x = -yay * w * 0.82 + i * yay * w * 0.33;
      if (x > 2 * w && x < 9 * w) continue;
      _delik(Offset(x, boy - 0.2 - (i - 3).abs() * 0.25), 0.8);
    }
    _mCiz(c, l.motif, Offset(-4.4 * w, boy * 0.34), 3.6, a: 0.92);
    _mCiz(c, l.motif, Offset(-7.6 * w, boy * 0.66), 3.6, a: 0.92);
    if (l.uzun) _mCiz(c, l.motif, Offset(-1.6 * w, boy * 0.72), 3.6, a: 0.92);
    c.restore();

    // Göğüs.
    c.save();
    c.translate(hip.dx, hip.dy);
    c.rotate(p.egim);
    final gogus = Path()
      ..moveTo(-7.4 * w, 0)
      ..cubicTo(-9.5 * w, -10, -10.5 * w, -20, -9 * w, -28)
      ..quadraticBezierTo(-6 * w, -33, 0, -33.5)
      ..quadraticBezierTo(6.5 * w, -33, 8.6 * w, -27)
      ..cubicTo(10.5 * w, -18, 9 * w, -9, 7.4 * w, 0)
      ..close();
    _deri(gogus, l.kaftan);
    c.save();
    c.clipPath(gogus);
    _deri(
      Path()
        ..moveTo(-1, -35)
        ..lineTo(6, -35)
        ..quadraticBezierTo(9 * w, -18, 5.5 * w, 2)
        ..lineTo(1.5 * w, 2)
        ..quadraticBezierTo(5 * w, -18, -1, -35)
        ..close(),
      l.astar,
      kontur: 0.8,
    );
    c.restore();
    // Çaprazlar: yatay ilikler.
    for (var i = 0; i < 4; i++) {
      final y = -27.0 + i * 6;
      _cizgi(
        Path()
          ..moveTo(-4.5 * w, y)
          ..lineTo(2.2 * w + i * 0.3, y + 0.8),
        l.kusak,
        1.1,
      );
      _delik(Offset(-5.0 * w, y), 0.75);
    }
    // Kuşak: üç kat sarılı.
    _deri(
      Path()
        ..moveTo(-8 * w, -6)
        ..quadraticBezierTo(0, -3.5, 8 * w, -6)
        ..lineTo(8.2 * w, 1)
        ..quadraticBezierTo(0, 3.6, -8.2 * w, 1)
        ..close(),
      l.kusak,
    );
    for (final y in const [-3.4, -1.0]) {
      _cizgi(
        Path()
          ..moveTo(-7.8 * w, y)
          ..quadraticBezierTo(0, y + 2.5, 7.8 * w, y),
        _koyu(l.kusak, 0.45),
        0.6,
      );
    }
    c.restore();
  }

  void _pelerin(_DeriLook l, Offset omuz, _DeriPose p) {
    c.save();
    c.translate(omuz.dx, omuz.dy);
    c.rotate(p.egim * 0.5 - p.etek * 1.4);
    // Oturunca, çökünce pelerin yere serilir, yere batmaz.
    if (p.kalca > 6) c.scale(1, 1 - p.kalca / 62);
    final w = l.genis;
    final yol = Path()
      ..moveTo(2, -2)
      ..quadraticBezierTo(-12 * w, 0, -14 * w, 14)
      ..cubicTo(-17 * w, 34, -20 * w, 52, -21 * w, 70)
      ..quadraticBezierTo(-12 * w, 74, -2, 71)
      ..lineTo(2, 10)
      ..close();
    _deri(yol, l.pelerin!);
    // Kürk kenar.
    for (var i = 0; i < 12; i++) {
      final t = i / 11;
      final q = Offset(-14 * w - 7 * w * t, 12 + 57 * t);
      c.drawCircle(q, 2.5, Paint()..color = _b(const Color(0xFFEBD8B4)));
      c.drawCircle(q + const Offset(0.4, 0.6), 0.6, Paint()..color = _kontur);
    }
    for (var i = 0; i < 4; i++) {
      _mCiz(c, l.motif, Offset(-9.5 * w - i * 0.9, 16 + i * 14.0), 4, a: 0.92);
    }
    c.restore();
  }

  void _kol(
    _DeriLook l,
    Offset omuz,
    double aci,
    double dirsek, {
    bool arka = false,
  }) {
    const ust = 17.0, alt = 15.0;
    Offset yon(double a) => Offset(math.sin(a), math.cos(a));
    final e = omuz + yon(aci) * ust;
    final el = e + yon(aci + dirsek) * alt;
    final renk = arka ? _koyu(l.kaftan) : l.kaftan;
    final ten = arka ? _koyu(_ten, 0.25) : _ten;
    // El: avuç ve parmaklar.
    final d = yon(aci + dirsek);
    final n = Offset(-d.dy, d.dx);
    _deri(
      Path()
        ..moveTo((el + n * 2).dx, (el + n * 2).dy)
        ..quadraticBezierTo(
          (el + d * 5 + n * 2.6).dx,
          (el + d * 5 + n * 2.6).dy,
          (el + d * 8.2 + n * 0.6).dx,
          (el + d * 8.2 + n * 0.6).dy,
        )
        ..quadraticBezierTo(
          (el + d * 7.6 - n * 1.4).dx,
          (el + d * 7.6 - n * 1.4).dy,
          (el + d * 4.2 - n * 1.6).dx,
          (el + d * 4.2 - n * 1.6).dy,
        )
        ..lineTo((el + d * 5 - n * 3.6).dx, (el + d * 5 - n * 3.6).dy)
        ..quadraticBezierTo(
          (el + d * 2 - n * 3.2).dx,
          (el + d * 2 - n * 3.2).dy,
          (el - n * 2).dx,
          (el - n * 2).dy,
        )
        ..close(),
      ten,
      kontur: 0.8,
    );
    // Ön kol: daralan kol ağzı, altın manşet.
    _deri(_uzuv(e, el, 4.2, 3.2), renk);
    _cizgi(
      Path()
        ..moveTo((el - d * 1.5 + n * 3.1).dx, (el - d * 1.5 + n * 3.1).dy)
        ..lineTo((el - d * 1.5 - n * 3.1).dx, (el - d * 1.5 - n * 3.1).dy),
      l.kusak,
      1.8,
    );
    _deri(_uzuv(omuz, e, 5.6 * math.sqrt(l.genis), 4.4), renk);
    if (!arka) {
      _sira(omuz + yon(aci) * 4, e, 3, 0.8);
      _civi(e);
      _civi(omuz);
    }
  }

  void _bas(_DeriLook l, Offset boyun, double aci) {
    c.save();
    c.translate(boyun.dx, boyun.dy);
    c.rotate(aci);
    if (l.nurlu) {
      _nurluBas(l);
      c.restore();
      return;
    }
    // Karagöz tasvirleri gibi: iri, badem göz; belirgin burun.
    _deri(
      Path()
        ..moveTo(-3.4, 2.5)
        ..lineTo(-3.6, -2)
        ..cubicTo(-8, -5, -8.4, -14, -4, -18)
        ..cubicTo(0, -21, 6, -19.5, 7.4, -15.6)
        ..quadraticBezierTo(8.2, -13.6, 8, -12.6)
        ..quadraticBezierTo(11.6, -9.6, 12, -8)
        ..quadraticBezierTo(10.6, -6.8, 8.4, -7.2)
        ..quadraticBezierTo(9.4, -5.6, 8.4, -5)
        ..quadraticBezierTo(9, -3.8, 7.8, -3)
        ..quadraticBezierTo(7.6, -0.4, 4.4, 0)
        ..lineTo(3.6, 2.5)
        ..close(),
      _ten,
    );
    // Kulak.
    c.drawOval(
      Rect.fromCenter(center: const Offset(-1.6, -9.6), width: 3, height: 4.4),
      Paint()..color = _b(_koyu(_ten, 0.3)),
    );
    // Göz: ışık geçen badem, kara bebek, sürmeli kapak.
    c.drawPath(
      Path()
        ..moveTo(3.2, -11.4)
        ..quadraticBezierTo(5.8, -14.2, 8, -11.8)
        ..quadraticBezierTo(5.8, -9.8, 3.2, -11.4)
        ..close(),
      Paint()..color = const Color(0xFFFFF4DA),
    );
    c.drawCircle(const Offset(6.3, -11.8), 1.15, Paint()..color = _kontur);
    _cizgi(
      Path()
        ..moveTo(2.8, -11.4)
        ..quadraticBezierTo(5.8, -14.4, 8.2, -11.9),
      _kontur,
      0.8,
    );
    _cizgi(
      Path()
        ..moveTo(2.6, -15)
        ..quadraticBezierTo(5.4, -17, 8, -14.6),
      _kontur,
      1.2,
    );
    // Sakal ve bıyık.
    if (l.sakal != _DSakal.yok) {
      final uzun = l.sakal == _DSakal.uzun ? 14.0 : 3.6;
      _deri(
        Path()
          ..moveTo(-1.6, -8)
          ..quadraticBezierTo(0.4, -4.6, 3, -5.6)
          ..quadraticBezierTo(5.6, -7.4, 8.6, -6.8)
          ..quadraticBezierTo(7.6, -5.2, 8.6, -4)
          ..quadraticBezierTo(9.8, uzun * 0.4, 6.4, uzun)
          ..quadraticBezierTo(0.4, uzun * 0.7, -2.6, -2.6)
          ..close(),
        l.sakalRenk,
        kontur: 0.7,
      );
      _cizgi(
        Path()
          ..moveTo(9.6, -6.6)
          ..quadraticBezierTo(6.6, -7.8, 3.4, -4.6),
        l.sakalRenk,
        1.6,
      );
      for (var i = 0; i < 3; i++) {
        _cizgi(
          Path()
            ..moveTo(1.6 + i * 2, -3.4)
            ..lineTo(2.4 + i * 1.6, uzun * 0.7),
          _isik.withValues(alpha: 0.45),
          0.35,
        );
      }
    }
    _baslik(l);
    c.restore();
  }

  void _nurluBas(_DeriLook l) {
    const m = Offset(1, -12);
    c.drawCircle(
      m,
      34,
      Paint()
        ..shader = ui.Gradient.radial(
          m,
          34,
          [
            const Color(0xFFFFF6D8),
            const Color(0xAAFFE6A0),
            const Color(0x00FFE6A0),
          ],
          const [0, 0.45, 1],
        ),
    );
    // Nurdan alev: tepeye doğru uzar.
    for (var i = 0; i < 11; i++) {
      final q = -math.pi / 2 + (i - 5) * 0.34;
      final d = Offset(math.cos(q), math.sin(q));
      final n = Offset(-d.dy, d.dx) * 3.4;
      final b = 25.0 - (i - 5).abs() * 1.7;
      final p = m + d * 10;
      c.drawPath(
        Path()
          ..moveTo((p + n).dx, (p + n).dy)
          ..quadraticBezierTo(
            (m + d * (b * 0.8) + n * 0.7).dx,
            (m + d * (b * 0.8) + n * 0.7).dy,
            (m + d * b).dx,
            (m + d * b).dy,
          )
          ..quadraticBezierTo(
            (m + d * (b * 0.8) - n * 0.7).dx,
            (m + d * (b * 0.8) - n * 0.7).dy,
            (p - n).dx,
            (p - n).dy,
          )
          ..close(),
        Paint()..color = const Color(0xFFF6C860),
      );
    }
    // Peçe.
    final p = Path()
      ..moveTo(-8, -16)
      ..cubicTo(-7, -24, 8, -24, 9.4, -15)
      ..cubicTo(11, -8, 10.5, 0, 8, 9)
      ..quadraticBezierTo(1, 13, -6, 8)
      ..cubicTo(-8.6, 0, -9, -8, -8, -16)
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -22),
          const Offset(0, 11),
          const [Color(0xFFFFFDF2), Color(0xFFE8D4AC)],
        ),
    );
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = const Color(0xFFB08A50),
    );
    for (final x in const [-3.0, 1.5, 5.6]) {
      c.drawPath(
        Path()
          ..moveTo(x * 0.8, -13)
          ..quadraticBezierTo(x * 1.3, -2, x, 8.4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = const Color(0x88B08A50),
      );
    }
    _baslik(l);
  }

  void _baslik(_DeriLook l) {
    switch (l.baslik) {
      case _DBaslik.sarik:
        _deri(
          Path()
            ..moveTo(-5, -19)
            ..quadraticBezierTo(-4, -29, 1.5, -29.5)
            ..quadraticBezierTo(7, -28, 7, -19)
            ..close(),
          const Color(0xFF9A2E1E),
        );
        _deri(
          Path()
            ..moveTo(-8.8, -13.6)
            ..cubicTo(-12, -18, -9, -25, -1, -24.6)
            ..cubicTo(7, -26, 12.6, -20.5, 9.4, -15)
            ..quadraticBezierTo(1, -17.6, -8.8, -13.6)
            ..close(),
          l.baslikRenk,
        );
        for (var i = 0; i < 4; i++) {
          _cizgi(
            Path()
              ..moveTo(-8.6 + i * 3.4, -15.2 - i * 0.5)
              ..quadraticBezierTo(-5 + i * 3.6, -21, 0.6 + i * 2.6, -24.6),
            _koyu(l.baslikRenk, 0.4),
            0.7,
          );
        }
      case _DBaslik.kavuk:
        // İri, dilimli kavuk; önünde mücevherli sorguç, uçuşan tüy.
        final govde = Path()
          ..moveTo(-9.5, -14)
          ..cubicTo(-18, -19, -17, -34, -4, -35)
          ..cubicTo(9, -37, 17, -27, 11, -15.4)
          ..quadraticBezierTo(1, -18.6, -9.5, -14)
          ..close();
        _deri(
          Path()
            ..moveTo(-4, -34)
            ..quadraticBezierTo(-3, -42, 1, -42.5)
            ..quadraticBezierTo(6, -41.5, 6, -34)
            ..close(),
          const Color(0xFF8E2420),
        );
        _deri(govde, l.baslikRenk);
        c.save();
        c.clipPath(govde);
        for (var i = 0; i < 7; i++) {
          _cizgi(
            Path()
              ..moveTo(-12.0 + i * 3.8, -12)
              ..quadraticBezierTo(-17.0 + i * 5.6, -25, -5.0 + i * 1.6, -36),
            _koyu(l.baslikRenk, 0.38),
            0.8,
          );
        }
        c.restore();
        _cizgi(
          Path()
            ..moveTo(6, -22)
            ..cubicTo(9, -34, 6, -44, 12, -52),
          const Color(0xFF2F6F73),
          2.6,
        );
        for (var i = 0; i < 7; i++) {
          final t = i / 6;
          final q = Offset(7 + 4 * t * t, -30 - 20 * t);
          _cizgi(
            Path()
              ..moveTo(q.dx, q.dy)
              ..lineTo(q.dx - 4.4 + 2 * t, q.dy - 3.6),
            const Color(0xFF3E8C98),
            0.9,
          );
          _cizgi(
            Path()
              ..moveTo(q.dx, q.dy)
              ..lineTo(q.dx + 4 - 1.5 * t, q.dy - 3.6),
            const Color(0xFF3E8C98),
            0.9,
          );
        }
        c.drawCircle(const Offset(6, -22), 3.1, Paint()..color = _kontur);
        c.drawCircle(
          const Offset(6, -22),
          2.4,
          Paint()..color = const Color(0xFFE0B050),
        );
        c.drawCircle(
          const Offset(6, -22),
          1.2,
          Paint()..color = const Color(0xFFC03028),
        );
      case _DBaslik.tul:
        // Kadın: hotoz ve omza inen tül.
        _deri(
          Path()
            ..moveTo(6.6, -17.6)
            ..cubicTo(2, -27, -9, -25, -9.6, -13)
            ..cubicTo(-10, -4, -13, 6, -14, 14)
            ..quadraticBezierTo(-6, 13, -3.6, 4)
            ..cubicTo(-5, -4, -4, -13, 6.6, -17.6)
            ..close(),
          l.baslikRenk,
        );
        _sira(const Offset(-8.6, -10), const Offset(-12.4, 11), 5, 0.7);
      case _DBaslik.bork:
        _deri(
          Path()
            ..moveTo(-8.4, -14)
            ..quadraticBezierTo(-7, -31, 0, -33)
            ..quadraticBezierTo(7.6, -30, 8.6, -15.4)
            ..quadraticBezierTo(0, -18, -8.4, -14)
            ..close(),
          l.baslikRenk,
        );
        for (var i = 0; i < 7; i++) {
          c.drawCircle(
            Offset(-8.2 + i * 2.8, -14.6 - (i - 3).abs() * -0.2),
            2.2,
            Paint()..color = _b(const Color(0xFFEBD8B4)),
          );
        }
      case _DBaslik.kulah:
        _deri(
          Path()
            ..moveTo(-7.6, -14.6)
            ..quadraticBezierTo(-6, -33, 0.6, -41)
            ..quadraticBezierTo(6.6, -32, 8, -15.6)
            ..quadraticBezierTo(0, -18, -7.6, -14.6)
            ..close(),
          l.baslikRenk,
        );
        _sira(const Offset(-6.6, -18), const Offset(7, -18.6), 5, 0.7);
      case _DBaslik.tac:
        // Saç ve sivri dilimli altın taç.
        _deri(
          Path()
            ..moveTo(-7.6, -5)
            ..cubicTo(-12, -12, -9.6, -21, -4, -21)
            ..lineTo(8, -17)
            ..quadraticBezierTo(0, -15.6, -2.4, -10)
            ..quadraticBezierTo(-4, -5.6, -7.6, -5)
            ..close(),
          l.sakalRenk,
        );
        final t = Path()..moveTo(-8.6, -14.6);
        for (var i = 0; i < 5; i++) {
          t
            ..lineTo(-10.4 + i * 4.4, -29.0 - (i == 2 ? 4 : 0))
            ..lineTo(-7.4 + i * 4.0, -21);
        }
        t
          ..lineTo(9.4, -28)
          ..lineTo(9, -15.8)
          ..quadraticBezierTo(0, -18.6, -8.6, -14.6)
          ..close();
        _deri(t, l.baslikRenk);
        _sira(const Offset(-8, -17.6), const Offset(8.6, -18), 5, 0.9);
      case _DBaslik.acik:
        _deri(
          Path()
            ..moveTo(-7.6, -7)
            ..cubicTo(-12, -14, -8, -22.6, 0, -21.6)
            ..cubicTo(6, -22.4, 8.8, -18.6, 7.8, -15.2)
            ..quadraticBezierTo(1, -17.4, -2.6, -11)
            ..quadraticBezierTo(-4, -7, -7.6, -7)
            ..close(),
          l.sakalRenk,
        );
    }
  }

  /// Kartal kanadı: üç sıra tüy, sırttaki çıtaya bağlı. [p.kanat] 0 katlı,
  /// 1 açık; [p.cirpis] uçları indirip kaldırır.
  void _kanat(Offset kok, _DeriPose p, {bool arka = false}) {
    final ac = p.kanat!.clamp(0.0, 1.0);
    c.save();
    c.translate(kok.dx, kok.dy);
    c.rotate(p.egim);
    // Yandan bakışta iki kanat da arkaya ve yukarı açılır.
    final kok2 =
        (arka ? -0.42 : -0.12) * (0.25 + 0.75 * ac) +
        (1 - ac) * 0.78 -
        p.cirpis * 0.55 * ac;
    c.scale(-1, 1);
    c.rotate(-0.55 * ac + kok2 + 0.55 + p.kanatAci);
    final boy = 40 + 34 * ac;
    Color t(int r) {
      const renk = [Color(0xFF5A3218), Color(0xFF9A6428), Color(0xFFD9A441)];
      return arka ? _koyu(renk[r]) : renk[r];
    }

    // Telekler (uzun), örtü tüyleri (orta), omuz tüyleri (kısa).
    for (final (r, n, l0, l1, y0) in [
      (0, 11, 0.40, 0.62, 0.0),
      (1, 9, 0.24, 0.36, 0.0),
      (2, 7, 0.13, 0.18, 0.0),
    ]) {
      for (var i = n - 1; i >= 0; i--) {
        final k = i / (n - 1);
        final x =
            boy * (0.10 + 0.86 * k) * (r == 0 ? 1 : (r == 1 ? 0.92 : 0.80));
        final len =
            boy * (l0 + (l1 - l0) * math.sin(math.pi * (0.25 + 0.6 * k)));
        // Katlıyken teleklerin hepsi kanat boyunca yatar.
        final yon = 0.16 + (1.29 - 0.95 * k) * ac + p.cirpis * 0.12 * k * ac;
        final ust = -math.sin(k * math.pi * 0.8) * boy * 0.10 + y0;
        c.save();
        c.translate(x, ust);
        c.rotate(yon);
        final w = boy * (r == 0 ? 0.052 : 0.046);
        _deri(
          Path()
            ..moveTo(0, -w * 0.6)
            ..quadraticBezierTo(len * 0.6, -w * 1.25, len, 0)
            ..quadraticBezierTo(len * 0.6, w * 1.15, 0, w * 0.6)
            ..close(),
          t(r),
          kontur: 0.6,
        );
        if (r != 1) {
          _cizgi(
            Path()
              ..moveTo(len * 0.15, 0)
              ..lineTo(len * 0.85, 0),
            _isik.withValues(alpha: arka ? 0.25 : 0.5),
            0.4,
          );
        }
        c.restore();
      }
    }
    // Üst çıta: ahşap iskelet, deri bağlar.
    final cita = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(boy * 0.45, -boy * 0.17, boy * 0.98, -boy * 0.06);
    _cizgi(cita, _kontur, 3.4);
    _cizgi(
      cita,
      arka ? _koyu(const Color(0xFFB8702C)) : const Color(0xFFB8702C),
      2,
    );
    if (!arka) {
      for (final k in const [0.2, 0.5, 0.8]) {
        final m = cita.computeMetrics().first;
        _civi(m.getTangentForOffset(m.length * k)!.position);
      }
    }
    c.restore();
  }
}
