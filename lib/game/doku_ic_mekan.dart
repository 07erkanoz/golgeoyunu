// Konya'nın iç mekânları: Şeb-i Arûs gecesinde Mevlânâ Dergâhı'nın
// Semâhanesi ve türbesi. Gerçeğinden tanınan şeyler: Semâhane'de sivri
// kemerler, ahşap mahfil, uzun zincirlerle halka hâlinde inen cam kandiller;
// türbede boyalı kalın ayaklar, sikkeli sandukalar, gümüş kafes, kırmızı ak
// palmet kuşağı, kemerlerin arasında ahşap gergiler. 19. yüzyılda eklenen
// billur avize çizilmez. Hat levhaları yerine
// yalnız rumi kıvrım çizilir (okunmayan yazı uydurulmaz).
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'baski.dart';
import 'golge_game.dart';
import 'level.dart';
import 'palette.dart';

/// Kapalı mekân: (tür, ilk sütun, ilk satır, son sütun, son satır), hepsi
/// içeride. Tür 0 Semâhane, 1 türbe, 2 Semâhane'nin alçak girişi,
/// 3 Karatay Medresesi.
typedef IcMekan = (int tur, int c0, int r0, int c1, int r1);

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

class _Ton {
  const _Ton({
    required this.siva,
    required this.sivaAlt,
    required this.golge,
    required this.cizgi,
    required this.ahsap,
    required this.ahsapIsik,
    required this.kizil,
    required this.cini,
    required this.altin,
    required this.cam,
  });
  final Color siva, sivaAlt, golge, cizgi, ahsap, ahsapIsik;
  final Color kizil, cini, altin, cam;
}

/// Yüzlerce kandille ısınmış salon.
const _kandil = _Ton(
  siva: Color(0xFF4A3426),
  sivaAlt: Color(0xFF8A6240),
  golge: Color(0xFF1C110E),
  cizgi: Color(0xFFB08A60),
  ahsap: Color(0xFF1E120C),
  ahsapIsik: Color(0xFF7E5432),
  kizil: Color(0xFF8A3A2A),
  cini: Color(0xFF2E6A66),
  altin: Color(0xFFD8A85A),
  cam: Color(0xFF6E86B8),
);

Path _kemer(double cx, double by, double w, double bel, double tepe) => Path()
  ..moveTo(cx - w / 2, by)
  ..lineTo(cx - w / 2, by - bel)
  ..cubicTo(
    cx - w / 2,
    by - bel - (tepe - bel) * 0.6,
    cx - w * 0.2,
    by - tepe + (tepe - bel) * 0.12,
    cx,
    by - tepe,
  )
  ..cubicTo(
    cx + w * 0.2,
    by - tepe + (tepe - bel) * 0.12,
    cx + w / 2,
    by - bel - (tepe - bel) * 0.6,
    cx + w / 2,
    by - bel,
  )
  ..lineTo(cx + w / 2, by)
  ..close();

Paint _cizgi(Color c, double w, [double a = 1]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = w
  ..color = c.withValues(alpha: a);

Paint _dik(Rect r, Color ust, Color alt) =>
    Paint()..shader = Gradient.linear(r.topCenter, r.bottomCenter, [ust, alt]);

/// Rumi kıvrım: dalgalanan dal, her kıvrımında sarmal ve yarım yaprak.
void _rumi(Canvas c, Rect r, Color renk, {double kalin = 1.6}) {
  final p = _cizgi(renk, kalin, 0.8);
  final d = Paint()..color = renk.withValues(alpha: 0.7);
  final n = math.max(1, (r.width / (r.height * 1.15)).round());
  final en = r.width / n;
  final y = r.center.dy;
  final dal = Path()..moveTo(r.left, y);
  for (var i = 0; i < n; i++) {
    final x = r.left + i * en;
    final s = i.isEven ? -1.0 : 1.0;
    dal.cubicTo(
      x + en * 0.3,
      y + s * r.height * 0.6,
      x + en * 0.7,
      y + s * r.height * 0.6,
      x + en,
      y,
    );
    // Dalın içine dönen sarmal.
    final o = Offset(x + en * 0.5, y + s * r.height * 0.02);
    final q = r.height * 0.24;
    final sar = Path()..moveTo(x + en * 0.72, y + s * r.height * 0.36);
    for (var k = 1; k <= 14; k++) {
      final a = s * (0.9 + k * 0.42);
      final m = q * (1 - k / 17);
      sar.lineTo(o.dx + math.cos(a) * m, o.dy + math.sin(a) * m);
    }
    c
      ..drawPath(sar, p)
      ..drawCircle(o, q * 0.26, d);
    // Yarım yaprak.
    final l = Offset(x + en, y);
    c.drawPath(
      Path()
        ..moveTo(l.dx, l.dy)
        ..quadraticBezierTo(
          l.dx - q * 0.2,
          l.dy + s * q * 1.3,
          l.dx - q * 1.1,
          l.dy + s * q * 1.5,
        )
        ..quadraticBezierTo(l.dx - q * 1.2, l.dy + s * q * 0.5, l.dx, l.dy)
        ..close(),
      d,
    );
  }
  c.drawPath(dal, p);
}

/// Yuvarlak levha.
void _levha(Canvas c, Offset o, double r, _Ton t, int tohum) {
  c
    ..drawCircle(o, r, Paint()..color = t.golge)
    ..drawCircle(o, r - 1.5, _cizgi(t.altin, 1.6, 0.6));
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12;
    c.drawCircle(
      o + Offset(math.cos(a), math.sin(a)) * (r + 2),
      1.7,
      Paint()..color = t.golge,
    );
  }
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3 + tohum;
    c.drawCircle(
      o + Offset(math.cos(a), math.sin(a)) * r * 0.42,
      r * 0.3,
      _cizgi(t.altin, 1.2, 0.55),
    );
  }
  c.drawCircle(o, r * 0.2, Paint()..color = t.altin.withValues(alpha: 0.6));
}

/// Sikkeli derviş, oturur ya da ayakta; yalnız siluet.
void _dervis(Canvas c, double x, double by, double b, _Ton t, {int saz = 0}) {
  final k = Paint()..color = t.ahsap;
  c.drawPath(
    Path()
      ..moveTo(x - 13 * b, by)
      ..quadraticBezierTo(x - 12 * b, by - 24 * b, x - 4 * b, by - 28 * b)
      ..lineTo(x + 4 * b, by - 28 * b)
      ..quadraticBezierTo(x + 12 * b, by - 24 * b, x + 13 * b, by)
      ..close(),
    k,
  );
  c.drawCircle(Offset(x, by - 32 * b), 5 * b, k);
  final sikke = Path()
    ..moveTo(x - 5 * b, by - 34 * b)
    ..lineTo(x - 3.6 * b, by - 49 * b)
    ..quadraticBezierTo(x, by - 51 * b, x + 3.6 * b, by - 49 * b)
    ..lineTo(x + 5 * b, by - 34 * b)
    ..close();
  c
    ..drawPath(sikke, k)
    ..drawPath(
      Path()
        ..moveTo(x + 4.4 * b, by - 35 * b)
        ..lineTo(x + 3.4 * b, by - 48 * b)
        ..moveTo(x + 5 * b, by - 28 * b)
        ..quadraticBezierTo(x + 11 * b, by - 24 * b, x + 12.5 * b, by - 6 * b),
      _cizgi(t.altin, 1.3, 0.6),
    );
  if (saz == 1) {
    // Ney: ağızdan sağa aşağı.
    c.drawLine(
      Offset(x + 3 * b, by - 30 * b),
      Offset(x + 22 * b, by - 12 * b),
      _cizgi(t.altin, 2, 0.85),
    );
  } else if (saz == 2) {
    // Kudüm: iki küçük tas.
    for (final d in const [-7.0, 8.0]) {
      c.drawArc(
        Rect.fromCenter(
          center: Offset(x + d * b, by - 9 * b),
          width: 13 * b,
          height: 14 * b,
        ),
        0,
        math.pi,
        true,
        Paint()..color = t.ahsapIsik,
      );
    }
  }
}

void _pencere(Canvas c, double cx, double by, double w, double h, _Ton t) {
  final p = _kemer(cx, by, w, h * 0.62, h);
  final r = p.getBounds();
  c
    ..drawPath(
      p,
      _dik(r, t.cam.withValues(alpha: 0.85), t.cam.withValues(alpha: 0.4)),
    )
    ..save()
    ..clipPath(p);
  final d = _cizgi(t.golge, 1.4, 0.9);
  for (var x = r.left + w / 4; x < r.right - 1; x += w / 4) {
    c.drawLine(Offset(x, r.top), Offset(x, r.bottom), d);
  }
  for (var y = r.bottom - w / 4; y > r.top; y -= w / 4) {
    c.drawLine(Offset(r.left, y), Offset(r.right, y), d);
  }
  c
    ..restore()
    ..drawPath(p, _cizgi(t.golge, 3));
}

/// Kafesli korkuluk.
void _korkuluk(Canvas c, Rect r, _Ton t, {Color? renk}) {
  final k = renk ?? t.ahsap;
  c.drawRect(r, Paint()..color = t.golge.withValues(alpha: 0.55));
  final l = _cizgi(k, 1.7);
  c
    ..save()
    ..clipRect(r);
  for (var x = r.left - r.height; x < r.right; x += 8) {
    c
      ..drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), l)
      ..drawLine(Offset(x, r.top), Offset(x + r.height, r.bottom), l);
  }
  c.restore();
  c
    ..drawRect(
      Rect.fromLTRB(r.left, r.top - 5, r.right, r.top),
      Paint()..color = k,
    )
    ..drawRect(
      Rect.fromLTRB(r.left, r.bottom, r.right, r.bottom + 5),
      Paint()..color = k,
    )
    ..drawLine(
      r.topLeft.translate(0, -5),
      r.topRight.translate(0, -5),
      _cizgi(t.altin, 1, 0.45),
    );
}

// ------------------------------------------------------------- Semâhane

const double _shEn = 288;
const double _shBoy = 1024;

/// Bir göz: iki ayak arasında sivri kemer, içinde ahşap mahfil. (0, 0) gözün
/// sol alt köşesi. [tur]: 0 boş mahfil, 1 dinleyen dervişler, 2 mutrıp.
void _semahaneGoz(Canvas c, _Ton t, int tur) {
  const w = _shEn;
  final duvar = const Rect.fromLTRB(0, -_shBoy, w, 0);
  c.drawRect(
    duvar,
    Paint()
      ..shader = Gradient.linear(
        duvar.bottomCenter,
        duvar.topCenter,
        [t.sivaAlt, t.siva, Color.lerp(t.siva, t.golge, 0.75)!, t.golge],
        const [0, 0.42, 0.8, 1],
      ),
  );
  // Kemer oyuğu.
  final oyuk = _kemer(w / 2, 0, w - 62, 372, 560);
  c.drawPath(
    oyuk,
    _dik(
      oyuk.getBounds(),
      Color.lerp(t.golge, t.siva, 0.3)!,
      Color.lerp(t.golge, t.sivaAlt, 0.62)!,
    ),
  );
  c
    ..save()
    ..clipPath(oyuk);
  _pencere(c, w / 2, -396, 54, 88, t);
  // Üst kat: mahfilin arkasında alçak ışık.
  final ust = const Offset(w / 2, -262);
  c.drawCircle(
    ust,
    150,
    Paint()
      ..shader = Gradient.radial(ust, 150, [
        t.altin.withValues(alpha: 0.6),
        t.altin.withValues(alpha: 0),
      ]),
  );
  if (tur == 1) {
    for (var i = 0; i < 5; i++) {
      _dervis(
        c,
        62.0 + i * 41 + _hash(i, 3) * 6,
        -244,
        1.12 + _hash(i, 9) * 0.14,
        t,
      );
    }
  } else if (tur == 2) {
    _dervis(c, 72, -246, 1.2, t);
    _dervis(c, 118, -246, 1.25, t, saz: 1);
    _dervis(c, 170, -246, 1.22, t, saz: 2);
    _dervis(c, 218, -246, 1.2, t, saz: 1);
  }
  // Mahfil: döşeme kirişi, kafes, alttan taşıyan direkler.
  _korkuluk(c, const Rect.fromLTRB(0, -250, w, -222), t);
  c.drawRect(const Rect.fromLTRB(0, -217, w, -200), Paint()..color = t.ahsap);
  for (var x = 34.0; x < w; x += 14) {
    c.drawRect(Rect.fromLTWH(x, -200, 6, 8), Paint()..color = t.ahsap);
  }
  for (final x in const [w * 0.34, w * 0.66]) {
    c.drawRect(Rect.fromLTRB(x - 5, -192, x + 5, 0), Paint()..color = t.ahsap);
    c.drawLine(
      Offset(x + 4, -190),
      Offset(x + 4, 0),
      _cizgi(t.ahsapIsik, 1.4, 0.8),
    );
    for (final s in const [-1.0, 1.0]) {
      c.drawLine(Offset(x, -166), Offset(x + s * 24, -192), _cizgi(t.ahsap, 5));
    }
  }
  // Alt kat: duvarda alçak parmaklık ve kapalı pencere nişi.
  for (final x in const [w * 0.5]) {
    final n = _kemer(x, -44, 46, 62, 96);
    c
      ..drawPath(n, Paint()..color = t.golge.withValues(alpha: 0.75))
      ..drawPath(n, _cizgi(t.cizgi, 1.4, 0.45));
  }
  final parmak = _cizgi(t.ahsap, 2.4);
  c.drawLine(const Offset(0, -34), const Offset(w, -34), _cizgi(t.ahsap, 3.4));
  for (var x = 36.0; x < w - 30; x += 11) {
    c.drawLine(Offset(x, -40), Offset(x, 0), parmak);
  }
  c.restore();
  // Kemerin gölgesi ve boyalı çift çizgisi.
  c
    ..drawPath(oyuk, _cizgi(t.golge, 7, 0.55))
    ..drawPath(_kemer(w / 2, 0, w - 46, 374, 572), _cizgi(t.kizil, 3.4, 0.9))
    ..drawPath(_kemer(w / 2, 0, w - 36, 376, 580), _cizgi(t.cizgi, 1.2, 0.5));
  // Ahşap gergi.
  c.drawRect(
    const Rect.fromLTRB(20, -384, w - 20, -374),
    Paint()..color = t.ahsap,
  );
  c.drawLine(
    const Offset(20, -384),
    const Offset(w - 20, -384),
    _cizgi(t.ahsapIsik, 1.2, 0.8),
  );
  // Ayakların kesme taşı.
  final derz = _cizgi(t.golge, 1, 0.35);
  for (var y = -20.0, i = 0; y > -372; y -= 20, i++) {
    c
      ..drawLine(Offset(0, y), Offset(25, y), derz)
      ..drawLine(Offset(w - 25, y), Offset(w, y), derz);
    final j = i.isOdd ? 12.0 : 0.0;
    c.drawLine(Offset(w - j, y), Offset(w - j, y + 20), derz);
  }
  // Köşeliklerde levhalar, üstte kızıl zeminli kıvrımlı kuşak.
  _levha(c, const Offset(0, -596), 24, t, 3);
  _levha(c, const Offset(w, -596), 24, t, 3);
  const kus = Rect.fromLTRB(0, -704, w, -664);
  c.drawRect(kus, Paint()..color = t.kizil.withValues(alpha: 0.7));
  _rumi(c, kus.deflate(6), Color.lerp(t.altin, t.siva, 0.15)!, kalin: 2);
  c
    ..drawLine(kus.topLeft, kus.topRight, _cizgi(t.altin, 1.6, 0.6))
    ..drawLine(kus.bottomLeft, kus.bottomRight, _cizgi(t.altin, 1.6, 0.6));
  // Kasnak pencereleri, üstlerinde ince kuşak; kubbenin yıldızlı karanlığı.
  for (final x in const [w * 0.25, w * 0.75]) {
    final o = Offset(x, -800);
    c.drawCircle(
      o,
      92,
      Paint()
        ..shader = Gradient.radial(o, 92, [
          t.cam.withValues(alpha: 0.22),
          t.cam.withValues(alpha: 0),
        ]),
    );
    _pencere(c, x, -752, 50, 108, t);
    c.drawPath(_kemer(x, -748, 66, 72, 124), _cizgi(t.kizil, 2.4, 0.8));
  }
  for (final x in const [0.0, w * 0.5, w]) {
    _levha(c, Offset(x, -806), 19, t, 7);
  }
  c.drawRect(
    const Rect.fromLTRB(0, -916, w, -890),
    Paint()..color = t.kizil.withValues(alpha: 0.5),
  );
  _rumi(
    c,
    const Rect.fromLTRB(0, -914, w, -892),
    t.altin.withValues(alpha: 0.8),
    kalin: 1.4,
  );
  for (var i = 0; i < 22; i++) {
    c.drawCircle(
      Offset(_hash(i, 1) * w, -930 - _hash(i, 2) * 88),
      1 + _hash(i, 3) * 1.4,
      Paint()..color = t.altin.withValues(alpha: 0.4),
    );
  }
  // Ayağın dibinde gölge: döşemeye oturur.
  c.drawRect(
    const Rect.fromLTRB(0, -16, w, 0),
    _dik(
      const Rect.fromLTRB(0, -16, w, 0),
      t.golge.withValues(alpha: 0),
      t.golge.withValues(alpha: 0.6),
    ),
  );
}

/// Cam kandil: üç zincirli kâse; (0, 0) kâsenin ortası.
void _camKandil(Canvas c, Offset o, double s, _Ton t, double yan) {
  final z = _cizgi(t.cizgi, 1, 0.55);
  final bag = o.translate(0, -34 * s);
  for (final d in const [-11.0, 0.0, 11.0]) {
    c.drawLine(bag, o.translate(d * s, -3 * s), z);
  }
  c.drawCircle(bag, 2.6 * s, Paint()..color = t.ahsapIsik);
  glowDot(c, o.translate(0, -4), 46 * s, const Color(0xFFFFC27A), 0.34 * yan);
  final k = Path()
    ..moveTo(o.dx - 12 * s, o.dy - 4 * s)
    ..cubicTo(
      o.dx - 11 * s,
      o.dy + 8 * s,
      o.dx - 4 * s,
      o.dy + 9 * s,
      o.dx,
      o.dy + 11 * s,
    )
    ..cubicTo(
      o.dx + 4 * s,
      o.dy + 9 * s,
      o.dx + 11 * s,
      o.dy + 8 * s,
      o.dx + 12 * s,
      o.dy - 4 * s,
    )
    ..close();
  c
    ..drawPath(k, Paint()..color = const Color(0x66FFD9A0))
    ..drawPath(k, _cizgi(const Color(0xFFFFE8C0), 1, 0.7))
    ..drawOval(
      Rect.fromCenter(
        center: o.translate(0, -5 * s),
        width: 3.6 * s,
        height: 8 * s * yan,
      ),
      Paint()..color = const Color(0xFFFFF0C8),
    );
}

// ----------------------------------------------------------------- Türbe

const double _tbEn = 448;
const double _tbBoy = 384;

/// Kalın yuvarlak ayak: çini etek, çiçekli göbek, yazı kuşağı.
void _ayak(Canvas c, double cx, _Ton t) {
  final r = Rect.fromLTRB(cx - 40, -_tbBoy, cx + 40, 0);
  c.drawRect(
    r.shift(const Offset(-8, 0)),
    Paint()..color = t.golge.withValues(alpha: 0.5),
  );
  c.drawRect(
    r,
    Paint()
      ..shader = Gradient.linear(
        r.centerLeft,
        r.centerRight,
        [
          t.golge,
          Color.lerp(t.kizil, t.sivaAlt, 0.35)!,
          Color.lerp(t.kizil, t.golge, 0.45)!,
        ],
        const [0, 0.62, 1],
      ),
  );
  c
    ..save()
    ..clipRect(r);
  // Etek: altıgen çini.
  c.drawRect(
    Rect.fromLTRB(r.left, -92, r.right, 0),
    Paint()..color = t.cini.withValues(alpha: 0.42),
  );
  for (var y = -84.0, s = 0; y < 0; y += 15, s++) {
    for (var x = r.left + (s.isOdd ? 9 : 0); x <= r.right; x += 18) {
      final p = Path();
      for (var k = 0; k < 6; k++) {
        final a = math.pi / 6 + k * math.pi / 3;
        final q = Offset(x + math.cos(a) * 7.4, y + math.sin(a) * 7.4);
        k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      c.drawPath(p..close(), _cizgi(t.altin, 1.1, 0.5));
    }
  }
  // Göbekler.
  for (final (y, b) in const [(-146.0, 1.0), (-216.0, 0.8)]) {
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4;
      final o = Offset(cx + 4 + math.cos(a) * 15 * b, y + math.sin(a) * 15 * b);
      c.drawCircle(
        o,
        6.4 * b,
        Paint()..color = (k.isEven ? t.cini : t.altin).withValues(alpha: 0.6),
      );
    }
    c.drawCircle(
      Offset(cx + 4, y),
      7 * b,
      Paint()..color = t.altin.withValues(alpha: 0.85),
    );
    for (final d in const [-34.0, 38.0]) {
      c.drawCircle(
        Offset(cx + d, y - 34),
        7,
        Paint()..color = t.cini.withValues(alpha: 0.5),
      );
    }
  }
  for (final y in const [-94.0, -190.0, -250.0, -288.0]) {
    c.drawLine(Offset(r.left, y), Offset(r.right, y), _cizgi(t.altin, 2, 0.6));
  }
  _rumi(c, Rect.fromLTRB(r.left + 3, -284, r.right - 3, -254), t.altin);
  c.restore();
  c.drawLine(
    Offset(r.right - 1, -_tbBoy),
    Offset(r.right - 1, 0),
    _cizgi(t.altin, 1.6, 0.35),
  );
}

/// Kırmızı ak palmet kuşağı.
void _palmet(Canvas c, double x0, double x1, double y, _Ton t) {
  c.drawRect(
    Rect.fromLTRB(x0, y - 18, x1, y),
    Paint()..color = t.kizil.withValues(alpha: 0.85),
  );
  final ak = Paint()
    ..color = Color.lerp(
      t.sivaAlt,
      const Color(0xFFFFF4E0),
      0.45,
    )!.withValues(alpha: 0.75);
  for (var x = x0 + 9; x < x1 - 4; x += 18) {
    c.drawPath(
      Path()
        ..moveTo(x, y - 16)
        ..quadraticBezierTo(x + 8, y - 9, x + 3, y - 4)
        ..lineTo(x + 7, y - 1)
        ..lineTo(x - 7, y - 1)
        ..lineTo(x - 3, y - 4)
        ..quadraticBezierTo(x - 8, y - 9, x, y - 16)
        ..close(),
      ak,
    );
  }
}

/// Sanduka: örtülü, baş ucunda destarlı sikke.
void _sanduka(
  Canvas c,
  double x,
  double by,
  double b,
  Color ortu,
  _Ton t, {
  bool pir = false,
}) {
  c
    ..save()
    ..translate(x, by)
    ..scale(b);
  final g = Path()
    ..moveTo(-66, 0)
    ..lineTo(-60, -40)
    ..lineTo(46, -56)
    ..lineTo(62, -50)
    ..lineTo(70, 0)
    ..close();
  final r = g.getBounds();
  c
    ..drawPath(
      g,
      _dik(
        r,
        Color.lerp(ortu, const Color(0xFFFFE0B0), 0.22)!,
        Color.lerp(ortu, t.golge, 0.6)!,
      ),
    )
    ..save()
    ..clipPath(g);
  // Örtünün sırması ve kıvrımları.
  for (final k in const [0.0, 7.0]) {
    c.drawLine(
      Offset(-70, -8 - k),
      Offset(74, -8 - k),
      _cizgi(t.altin, 1.6, 0.75),
    );
  }
  for (var i = -3; i <= 3; i++) {
    c.drawPath(
      Path()
        ..moveTo(i * 18.0, -58)
        ..quadraticBezierTo(i * 18.0 + 5, -28, i * 18.0 - 2, 0),
      _cizgi(t.golge, 2, 0.28),
    );
  }
  if (pir) {
    _rumi(c, const Rect.fromLTRB(-56, -40, 62, -19), t.altin, kalin: 1.4);
  }
  c.restore();
  c.drawLine(
    const Offset(-60, -40),
    const Offset(46, -56),
    _cizgi(t.altin, 1.6, 0.7),
  );
  // Sikke ve destar.
  final sk = Path()
    ..moveTo(44, -58)
    ..lineTo(48, -92)
    ..quadraticBezierTo(54, -96, 60, -92)
    ..lineTo(64, -56)
    ..close();
  c.drawPath(
    sk,
    _dik(sk.getBounds(), const Color(0xFFA88A62), const Color(0xFF5E4630)),
  );
  final des = pir
      ? t.cini
      : Color.lerp(t.sivaAlt, const Color(0xFFF4EAD8), 0.6)!;
  for (final (dy, w) in const [(-60.0, 32.0), (-67.0, 34.0), (-74.0, 28.0)]) {
    final o = Rect.fromCenter(center: Offset(54, dy), width: w, height: 10);
    c
      ..drawOval(o, Paint()..color = Color.lerp(des, t.golge, 0.12)!)
      ..drawArc(
        o,
        math.pi * 1.1,
        math.pi * 0.8,
        false,
        _cizgi(const Color(0xFFFFE8C0), 1, 0.45),
      );
  }
  c.restore();
}

/// [tur]: 0 yan yana sandukalar, 1 pencere, rahle ve şamdanlar, 2 dört küçük
/// sanduka, 3 Mevlânâ'nın sandukası.
void _turbeGoz(Canvas c, _Ton t, int tur) {
  const w = _tbEn;
  final duvar = const Rect.fromLTRB(0, -_tbBoy, w, 0);
  c.drawRect(
    duvar,
    Paint()
      ..shader = Gradient.linear(
        duvar.bottomCenter,
        duvar.topCenter,
        [t.sivaAlt, t.siva, t.golge],
        const [0, 0.55, 1],
      ),
  );
  final oyuk = _kemer(w / 2, 0, w - 84, 236, 364);
  c
    ..drawPath(
      oyuk,
      _dik(
        oyuk.getBounds(),
        Color.lerp(t.golge, t.kizil, 0.28)!,
        Color.lerp(t.siva, t.sivaAlt, 0.4)!,
      ),
    )
    ..save()
    ..clipPath(oyuk);
  final is_ = const Offset(w / 2, -150);
  c.drawCircle(
    is_,
    210,
    Paint()
      ..shader = Gradient.radial(is_, 210, [
        t.altin.withValues(alpha: tur == 3 ? 0.5 : 0.3),
        t.altin.withValues(alpha: 0),
      ]),
  );
  // Çini etek ve palmet kuşağı.
  c.drawRect(
    const Rect.fromLTRB(0, -96, w, 0),
    Paint()..color = t.cini.withValues(alpha: 0.26),
  );
  for (var x = 48.0; x < w - 40; x += 22) {
    for (var y = -84.0; y < 0; y += 22) {
      c.save();
      c.translate(x + ((y / 22).floor().isOdd ? 11 : 0), y);
      for (var k = 0; k < 2; k++) {
        c.rotate(k * math.pi / 4);
        c.drawRect(const Rect.fromLTRB(-5, -5, 5, 5), _cizgi(t.altin, 1, 0.3));
      }
      c.restore();
    }
  }
  _palmet(c, 40, w - 40, -96, t);
  if (tur == 1) {
    _pencere(c, w / 2, -140, 64, 112, t);
    for (final s in const [-1.0, 1.0]) {
      _levha(c, Offset(w / 2 + s * 92, -186), 26, t, 30 + s.round());
    }
    // Rahle.
    final a = _cizgi(t.ahsap, 6);
    c
      ..drawLine(const Offset(w / 2 - 22, 0), const Offset(w / 2 + 16, -46), a)
      ..drawLine(const Offset(w / 2 + 22, 0), const Offset(w / 2 - 16, -46), a)
      ..drawPath(
        Path()
          ..moveTo(w / 2 - 28, -52)
          ..quadraticBezierTo(w / 2 - 12, -58, w / 2, -46)
          ..quadraticBezierTo(w / 2 + 12, -58, w / 2 + 28, -52),
        _cizgi(const Color(0xFFD8C8A8), 4, 0.8),
      );
    for (final s in const [-1.0, 1.0]) {
      final x = w / 2 + s * 78;
      c
        ..drawPath(
          Path()
            ..moveTo(x - 15, 0)
            ..quadraticBezierTo(x - 5, -10, x - 4, -34)
            ..lineTo(x + 4, -34)
            ..quadraticBezierTo(x + 5, -10, x + 15, 0)
            ..close(),
          Paint()..color = t.altin.withValues(alpha: 0.7),
        )
        ..drawRect(
          Rect.fromLTRB(x - 3.5, -66, x + 3.5, -34),
          Paint()..color = const Color(0xFFD8C8A8),
        );
      final o = Offset(x, -72);
      c
        ..drawCircle(
          o,
          44,
          Paint()
            ..shader = Gradient.radial(o, 44, const [
              Color(0x70FFC27A),
              Color(0x00FFC27A),
            ]),
        )
        ..drawOval(
          Rect.fromCenter(center: o, width: 5, height: 12),
          Paint()..color = const Color(0xFFFFE8B0),
        );
    }
  } else {
    // Boyalı pano ve yazı kuşakları.
    final p = Rect.fromLTRB(
      tur == 3 ? 78 : 96,
      -238,
      w - (tur == 3 ? 78 : 96),
      -126,
    );
    c
      ..drawRect(
        p,
        Paint()
          ..color = Color.lerp(tur == 2 ? t.kizil : t.cini, t.golge, 0.45)!,
      )
      ..drawRect(p, _cizgi(t.altin, 2.4, 0.7));
    _rumi(
      c,
      Rect.fromLTRB(p.left + 12, p.top + 12, p.right - 12, p.top + 50),
      t.altin,
      kalin: 2.2,
    );
    c.drawLine(
      Offset(p.left, p.top + 60),
      Offset(p.right, p.top + 60),
      _cizgi(t.altin, 1.4, 0.6),
    );
    _rumi(
      c,
      Rect.fromLTRB(p.left + 12, p.top + 68, p.right - 12, p.bottom - 14),
      t.altin.withValues(alpha: 0.7),
    );
    // Seki ve sandukalar.
    c.drawRect(
      const Rect.fromLTRB(0, -36, w, 0),
      Paint()..color = Color.lerp(t.sivaAlt, t.golge, 0.45)!,
    );
    c.drawLine(
      const Offset(0, -36),
      const Offset(w, -36),
      _cizgi(t.altin, 1.2, 0.5),
    );
    switch (tur) {
      case 0:
        _sanduka(c, 142, -36, 1.18, const Color(0xFF2E4A44), t);
        _sanduka(c, 306, -36, 1.24, const Color(0xFF5A2E34), t);
      case 2:
        for (final (x, b, k) in const [
          (108.0, 0.66, Color(0xFF34405E)),
          (196.0, 0.72, Color(0xFF2E4A44)),
          (284.0, 0.62, Color(0xFF5A2E34)),
          (358.0, 0.5, Color(0xFF34405E)),
        ]) {
          _sanduka(c, x, -36, b * 1.12, k, t);
        }
      default:
        _sanduka(c, 214, -36, 1.6, const Color(0xFF6A4A26), t, pir: true);
    }
    // Gümüş kafes.
    const gumus = Color(0xFF8E98A8);
    final g = Color.lerp(gumus, t.golge, 0.3)!;
    _korkuluk(c, const Rect.fromLTRB(42, -30, w - 42, -5), t, renk: g);
    for (var x = 60.0; x < w - 40; x += 82) {
      c
        ..drawRect(Rect.fromLTRB(x - 3, -42, x + 3, 0), Paint()..color = g)
        ..drawPath(
          Path()
            ..moveTo(x, -56)
            ..quadraticBezierTo(x + 7, -48, x, -41)
            ..quadraticBezierTo(x - 7, -48, x, -56),
          Paint()..color = gumus,
        );
    }
  }
  c.restore();
  c
    ..drawPath(oyuk, _cizgi(t.golge, 6, 0.6))
    ..drawPath(_kemer(w / 2, 0, w - 70, 238, 374), _cizgi(t.kizil, 3, 0.9));
  // Ahşap gergi.
  c.drawRect(const Rect.fromLTRB(0, -254, w, -244), Paint()..color = t.ahsap);
  c.drawLine(
    const Offset(0, -254),
    const Offset(w, -254),
    _cizgi(t.ahsapIsik, 1.2, 0.8),
  );
  _ayak(c, 0, t);
  _ayak(c, w, t);
}

/// Alçak giriş: kapalı kemerli nişler, ahşap lambri.
void _giris(Canvas c, _Ton t) {
  const r = Rect.fromLTRB(0, -128, 160, 0);
  c.drawRect(r, _dik(r, Color.lerp(t.siva, t.golge, 0.5)!, t.sivaAlt));
  final n = _kemer(80, 0, 112, 62, 112);
  c
    ..drawPath(
      n,
      _dik(n.getBounds(), t.golge, Color.lerp(t.golge, t.sivaAlt, 0.6)!),
    )
    ..drawPath(n, _cizgi(t.kizil, 2.6, 0.85));
  c.save();
  c.clipPath(n);
  _korkuluk(c, const Rect.fromLTRB(24, -30, 136, -5), t);
  c.restore();
  for (var y = -18.0; y > -128; y -= 18) {
    c
      ..drawLine(Offset(0, y), Offset(22, y), _cizgi(t.golge, 1, 0.35))
      ..drawLine(Offset(138, y), Offset(160, y), _cizgi(t.golge, 1, 0.35));
  }
}

// --------------------------------------------------------------- Karatay

const double _krEn = 800;
const double _krBoy = 448;
const _krLac = Color(0xFF0C1E34);
const _krTur = Color(0xFF3E9EA6);
const _krAk = Color(0xFFCFE4EA);
const _krAltin = Color(0xFFC8A45C);

/// Yirmi dört kollu yıldız: kubbenin çini ağı.
void _yildiz(Canvas c, Offset o, double rx, double ry) {
  for (var k = 0; k < 24; k++) {
    final a = k * math.pi / 12;
    final d = Offset(math.cos(a) * rx, math.sin(a) * ry);
    c.drawLine(
      o + d * 0.34,
      o + d,
      _cizgi(k.isEven ? _krTur : _krAk, 1.3, 0.8),
    );
  }
  c
    ..drawOval(
      Rect.fromCenter(center: o, width: rx * 0.62, height: ry * 0.62),
      Paint()..color = _krTur,
    )
    ..drawOval(
      Rect.fromCenter(center: o, width: rx * 0.26, height: ry * 0.26),
      Paint()..color = _krAltin,
    );
}

/// Karatay Medresesi'nin içi: yıldız ağlı lacivert kubbe, tepesinde açıklık,
/// köşelerde yelpaze gibi açılan üçgenler, çini etek, eyvan ve havuz.
void _karatay(Canvas c) {
  const r = Rect.fromLTRB(0, -_krBoy, _krEn, 0);
  c.drawRect(r, _dik(r, const Color(0xFF16233A), const Color(0xFF3A4C62)));
  // Kubbe: içinden bakılan yarım küre.
  const o = Offset(400, -292);
  const rx = 352.0, ry = 172.0;
  final kubbe = Path()
    ..moveTo(o.dx - rx, o.dy)
    ..arcTo(
      Rect.fromCenter(center: o, width: rx * 2, height: ry * 2),
      math.pi,
      math.pi,
      false,
    )
    ..arcTo(
      Rect.fromCenter(center: o, width: rx * 2, height: 62),
      0,
      math.pi,
      false,
    )
    ..close();
  c
    ..drawPath(kubbe, Paint()..color = _krLac)
    ..save()
    ..clipPath(kubbe);
  Offset kure(double a, double k) =>
      Offset(o.dx + math.cos(a) * rx * k, o.dy - 6 - math.sin(a) * ry * k);
  // Yıldızdan yıldıza giden ağ.
  for (final (k, n) in const [(0.93, 11), (0.68, 9), (0.42, 7)]) {
    for (var i = 0; i < n; i++) {
      final a = math.pi * (i + 0.5) / n;
      final q = kure(a, k);
      for (final b in [a + math.pi / n, a - math.pi / n]) {
        c
          ..drawLine(q, kure(b, k), _cizgi(_krTur, 1, 0.55))
          ..drawLine(q, kure(b, k - 0.25), _cizgi(_krTur, 1, 0.4));
      }
      _yildiz(c, q, 36 * (0.5 + k * 0.5), 26 * (0.5 + k * 0.5));
    }
  }
  // Açıklık: gece göğü.
  const gok = Offset(400, -440);
  c
    ..drawCircle(
      gok,
      150,
      Paint()
        ..shader = Gradient.radial(gok, 150, const [
          Color(0x80B8D0F4),
          Color(0x00B8D0F4),
        ]),
    )
    ..drawOval(
      Rect.fromCenter(center: gok, width: 124, height: 44),
      Paint()..color = _krAltin,
    )
    ..drawOval(
      Rect.fromCenter(center: gok, width: 112, height: 36),
      Paint()..color = const Color(0xFF8FA8D0),
    )
    ..restore();
  // Kubbenin eteği: kıvrım kuşağı.
  c
    ..save()
    ..clipRect(
      Rect.fromLTRB(o.dx - rx - 8, o.dy - 14, o.dx + rx + 8, o.dy + 60),
    );
  for (final (w, renk) in const [(30.0, Color(0xFF0A1628)), (2.0, _krAltin)]) {
    c.drawArc(
      Rect.fromCenter(center: o, width: rx * 2, height: 62),
      0,
      math.pi,
      false,
      _cizgi(renk, w),
    );
  }
  for (var i = 1; i < 34; i++) {
    final a = math.pi * i / 34;
    final q = Offset(o.dx + math.cos(a) * rx, o.dy + math.sin(a) * 31);
    c
      ..drawCircle(q.translate(0, 8), 4, _cizgi(_krAk, 1.4, 0.7))
      ..drawCircle(q.translate(0, -6), 2, Paint()..color = _krTur);
  }
  c.restore();
  // Köşelerde beşer üçgen: kareden daireye açılan yelpaze.
  for (final s in const [-1.0, 1.0]) {
    final uc = Offset(400 + s * 366, -150);
    for (var k = 0; k < 5; k++) {
      Offset kenar(double t) {
        final a = math.pi / 2 - s * (0.62 + t * 0.92);
        return Offset(
          o.dx + math.cos(a) * rx * 0.985,
          o.dy + 18 + math.sin(a) * 31,
        );
      }

      final a = kenar(k / 5 + 0.012), b = kenar((k + 1) / 5 - 0.012);
      final p = Path()
        ..moveTo(uc.dx - s * k * 3, uc.dy)
        ..lineTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..close();
      c
        ..drawPath(
          p,
          Paint()..color = k.isEven ? _krLac : const Color(0xFF14404E),
        )
        ..save()
        ..clipPath(p);
      for (var q = 1; q < 9; q++) {
        final m = Offset.lerp(uc, Offset.lerp(a, b, 0.5)!, q / 9)!;
        c.drawCircle(
          m,
          1 + q * 0.3,
          Paint()..color = (q.isEven ? _krTur : _krAk).withValues(alpha: 0.7),
        );
      }
      c
        ..restore()
        ..drawPath(p, _cizgi(_krTur, 1.4, 0.75));
    }
  }
  // Eyvan: derin sivri kemer; içinde loş bir pencere.
  final ey = _kemer(400, 0, 250, 118, 226);
  c
    ..drawPath(
      ey,
      _dik(ey.getBounds(), const Color(0xFF070F1E), const Color(0xFF1C3044)),
    )
    ..drawPath(_kemer(400, 0, 270, 120, 238), _cizgi(_krLac, 16))
    ..drawPath(_kemer(400, 0, 288, 122, 248), _cizgi(_krTur, 2, 0.8))
    ..drawPath(_kemer(400, 0, 252, 118, 226), _cizgi(_krAltin, 1.6, 0.7));
  _pencere(c, 400, -92, 48, 76, _kandil);
  // Çini etek: turkuaz altıgenler, arada altın.
  for (final (x0, x1) in const [(0.0, 252.0), (548.0, 800.0)]) {
    final e = Rect.fromLTRB(x0, -136, x1, 0);
    c
      ..drawRect(e, Paint()..color = const Color(0xFF123244))
      ..save()
      ..clipRect(e);
    for (var y = -128.0, s = 0; y < 14; y += 21, s++) {
      for (var x = x0 + (s.isOdd ? 12.5 : 0); x < x1 + 20; x += 25) {
        final p = Path();
        for (var k = 0; k < 6; k++) {
          final a = math.pi / 6 + k * math.pi / 3;
          final q = Offset(x + math.cos(a) * 12, y + math.sin(a) * 12);
          k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
        }
        final h = _hash((x * 3 + y * 7).round(), 41);
        c
          ..drawPath(
            p..close(),
            Paint()
              ..color = Color.lerp(
                const Color(0xFF17505C),
                const Color(0xFF2C7C86),
                h,
              )!,
          )
          ..drawPath(p, _cizgi(const Color(0xFF0A2030), 1.6))
          ..drawCircle(
            Offset(x, y),
            2,
            Paint()..color = _krAltin.withValues(alpha: 0.55),
          );
      }
    }
    c.restore();
    final kus = Rect.fromLTRB(x0, -158, x1, -136);
    c.drawRect(kus, Paint()..color = _krLac);
    _rumi(c, kus.deflate(4), _krAk.withValues(alpha: 0.8), kalin: 1.4);
    c
      ..drawLine(kus.topLeft, kus.topRight, _cizgi(_krAltin, 1.6, 0.7))
      ..drawLine(kus.bottomLeft, kus.bottomRight, _cizgi(_krAltin, 1.6, 0.7));
  }
  // Talebelerin rahleleri havuza dönük.
  for (final s in const [-1.0, 1.0]) {
    final x = 400 + s * 208;
    c
      ..drawLine(
        Offset(x - 18, 0),
        Offset(x + 14, -36),
        _cizgi(const Color(0xFF1C120E), 5),
      )
      ..drawLine(
        Offset(x + 18, 0),
        Offset(x - 14, -36),
        _cizgi(const Color(0xFF1C120E), 5),
      )
      ..drawPath(
        Path()
          ..moveTo(x - 24, -42)
          ..quadraticBezierTo(x - 10, -48, x, -37)
          ..quadraticBezierTo(x + 10, -48, x + 24, -42),
        _cizgi(const Color(0xFFD8C8A8), 3.6, 0.85),
      );
  }
  // Havuzun taş çanağı.
  final can = Path()
    ..moveTo(276, 0)
    ..lineTo(268, -25)
    ..lineTo(532, -25)
    ..lineTo(524, 0)
    ..close();
  c
    ..drawPath(
      can,
      _dik(can.getBounds(), const Color(0xFF6A7C94), const Color(0xFF243246)),
    )
    ..drawLine(
      const Offset(268, -25),
      const Offset(532, -25),
      _cizgi(_krAk, 2.4, 0.7),
    );
  for (var x = 290.0; x < 520; x += 22) {
    c.drawRect(Rect.fromLTWH(x, -17, 14, 11), _cizgi(_krTur, 1.3, 0.7));
  }
}

/// Havuzdaki gök: ay ve yıldızlar suyun yüzünde kıpırdar; açıklıktan inen
/// ışık ona değer.
void _havuz(Canvas c, Offset o, double t) {
  final su = Rect.fromCenter(
    center: o.translate(400, -26),
    width: 252,
    height: 26,
  );
  c.drawPath(
    Path()
      ..moveTo(o.dx + 356, o.dy - 436)
      ..lineTo(o.dx + 444, o.dy - 436)
      ..lineTo(o.dx + 508, o.dy - 26)
      ..lineTo(o.dx + 292, o.dy - 26)
      ..close(),
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = Gradient.linear(
        o.translate(400, -436),
        o.translate(400, -26),
        [
          const Color(0xFFA8C4F0)
              .withValues(alpha: 0.2 + 0.02 * math.sin(t * 0.7)),
          const Color(0xFFA8C4F0).withValues(alpha: 0.05),
        ],
      ),
  );
  c
    ..drawOval(su, Paint()..color = const Color(0xFF0C2036))
    ..save()
    ..clipPath(Path()..addOval(su));
  for (var i = 0; i < 16; i++) {
    final x = su.left + su.width * _hash(i, 51) + math.sin(t * 0.9 + i) * 3;
    final y = su.top + su.height * _hash(i, 52);
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 5, height: 1.8),
      Paint()
        ..color = _krAk.withValues(
          alpha: 0.35 + 0.3 * math.sin(t * 1.6 + i * 2).abs(),
        ),
    );
  }
  // Ay: suda kırılan dilimler.
  for (var k = -3; k <= 3; k++) {
    final w = 58 * math.sqrt(1 - k * k / 13);
    c.drawOval(
      Rect.fromCenter(
        center: su.center.translate(math.sin(t * 1.4 + k * 0.9) * 4, k * 3.0),
        width: w,
        height: 2.6,
      ),
      Paint()..color = const Color(0xFFEAF2FF).withValues(alpha: 0.85),
    );
  }
  c
    ..restore()
    ..drawOval(su, _cizgi(_krAk, 1.6, 0.6));
  final p = su.center;
  c.drawCircle(
    p,
    170,
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = Gradient.radial(p, 170, const [
        Color(0x3090B4E8),
        Color(0x0090B4E8),
      ]),
  );
}

// --------------------------------------------------------------- Bileşen

/// Bölümün iç mekânları: gökyüzünü ve şehri örter, zeminin arkasında durur.
class IcMekanlar extends Component with HasGameReference<GolgeGame> {
  IcMekanlar(this.yerler) : super(priority: -1);

  final List<IcMekan> yerler;

  final _baski = <int, Baski>{};
  double _t = 0;

  static Rect kutu(IcMekan m) => Rect.fromLTRB(
    m.$2 * kTile.toDouble(),
    m.$3 * kTile.toDouble(),
    (m.$4 + 1) * kTile.toDouble(),
    (m.$5 + 1) * kTile.toDouble(),
  );

  @override
  void update(double dt) => _t += dt;

  @override
  void onRemove() {
    for (final b in _baski.values) {
      b.dispose();
    }
    _baski.clear();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    const t = _kandil;
    for (final m in yerler) {
      final k = kutu(m);
      if (!k.overlaps(v)) continue;
      final en = switch (m.$1) {
        0 => _shEn,
        1 => _tbEn,
        3 => _krEn,
        _ => 160.0,
      };
      canvas
        ..save()
        ..clipRect(k.inflate(1))
        // Gözlerin ek yerinden dışarısı sızmasın.
        ..drawRect(k, Paint()..color = t.siva);
      final n = (k.width / en).ceil();
      for (var i = 0; i < n; i++) {
        final x = k.left + i * en;
        if (x > v.right || x + en < v.left) continue;
        final tur = _gozTuru(m.$1, i, n);
        final b = _baski[m.$1 * 10 + tur] ??= switch (m.$1) {
          0 => Baski(
            const Rect.fromLTRB(0, -_shBoy, _shEn, 0),
            (c) => _semahaneGoz(c, t, tur),
            olcek: 1.6,
          ),
          1 => Baski(
            const Rect.fromLTRB(0, -_tbBoy, _tbEn, 0),
            (c) => _turbeGoz(c, t, tur),
            olcek: 1.8,
          ),
          3 => Baski(
            const Rect.fromLTRB(0, -_krBoy, _krEn, 0),
            _karatay,
            olcek: 1.6,
          ),
          _ => Baski(
            const Rect.fromLTRB(0, -128, 160, 0),
            (c) => _giris(c, t),
            olcek: 1.8,
          ),
        };
        canvas
          ..save()
          ..translate(x, k.bottom);
        b.draw(canvas);
        canvas.restore();
      }
      if (m.$1 == 3) {
        _havuz(canvas, k.bottomLeft, _t);
      } else {
        _kandiller(canvas, m.$1, k, v, t);
      }
      canvas.restore();
    }
  }

  static int _gozTuru(int tur, int i, int n) => switch (tur) {
    0 => i == 2 ? 2 : (i.isEven ? 0 : 1),
    1 => i == n - 2 ? 3 : const [0, 1, 2][i % 3],
    _ => 0,
  };

  /// Zincirle inen kandiller: Semâhane'de halka halka, türbede ayak arası.
  void _kandiller(Canvas c, int tur, Rect k, Rect v, _Ton t) {
    final (ara, boy, s) = switch (tur) {
      0 => (64.0, 300.0, 0.82),
      1 => (112.0, 196.0, 0.8),
      _ => (80.0, 92.0, 0.62),
    };
    final zincir = _cizgi(t.cizgi, 1.1, 0.38);
    for (
      var i = ((v.left - k.left) / ara).floor();
      i * ara + k.left < v.right + ara;
      i++
    ) {
      final x = k.left + (i + 0.5) * ara;
      if (x < k.left + 20 || x > k.right - 20) continue;
      if (tur == 2 && i.isEven) continue;
      final dalga = tur == 0
          ? 34 * math.sin(i * 0.9)
          : (i.isEven ? 14.0 : -6.0);
      final o = Offset(
        x + math.sin(_t * 0.6 + i * 1.7) * 1.6,
        k.bottom - boy - dalga,
      );
      // Zincir yukarıda karanlığa karışır.
      final ust = Offset(x, math.max(k.top, o.dy - 330));
      final alt = o.translate(0, -34 * s);
      c.drawLine(
        ust,
        alt,
        zincir
          ..shader = Gradient.linear(ust, alt, [
            t.cizgi.withValues(alpha: 0),
            t.cizgi.withValues(alpha: 0.42),
          ]),
      );
      _camKandil(c, o, s, t, 0.9 + 0.1 * math.sin(_t * 7 + i * 2.3));
    }
  }
}
