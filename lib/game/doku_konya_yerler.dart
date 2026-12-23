// Konya'nın Selçuklu yapıları, 17. yüzyıl gecesinde: Alâeddin Tepesi'nde
// alçak duvarlı cami ile piramit külahlı kümbet, geniş taş taçkapılı
// Karatay Medresesi, yazı kuşakları düğümlenen kapısı ve o zaman henüz
// yıkılmamış uzun, yivli minaresiyle İnce Minareli Medrese, sur kapısı,
// Mevlânâ'nın dilimli Yeşil Kubbe'si. Renkler bölümün ay ışığı laciverdi.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'baski.dart';
import 'golge_game.dart';
import 'level.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

const _tasAcik = Color(0xFF3A4666);
const _tas = Color(0xFF222B45);
const _tasKoyu = Color(0xFF121828);
const _kar = Color(0xFFA9B8D4);
const _ay = Color(0xFF8A9CC0);
const _mum = Color(0xFFFFC27A);
const _cini = Color(0xFF2E7C82);
const _ic = Color(0xFF070A14);

Paint _yuz(Rect b, {Color a = _tasAcik, Color k = _tasKoyu}) => Paint()
  ..shader = Gradient.linear(
    b.centerRight,
    b.centerLeft,
    [a, _tas, k],
    const [0, 0.45, 1],
  );

/// Kesme taş duvar: gövde, belli belirsiz sıralar, üstünde kar.
void _duvar(Canvas c, Rect r, {bool kar = true, int tohum = 0}) {
  c.drawRect(
    r.shift(const Offset(-4, 4)),
    Paint()..color = const Color(0x40000000),
  );
  c.drawRect(r, _yuz(r));
  final derz = Paint()
    ..strokeWidth = 0.9
    ..color = const Color(0x40060A14);
  for (var y = r.top + 11, i = 0; y < r.bottom; y += 11, i++) {
    c.drawLine(Offset(r.left, y), Offset(r.right, y), derz);
    for (var x = r.left + 13 + (i.isOdd ? 11 : 0); x < r.right; x += 23) {
      if (_hash(tohum + i * 31 + x.round(), 1) < 0.35) continue;
      c.drawLine(Offset(x, y), Offset(x, math.min(y + 11, r.bottom)), derz);
    }
  }
  c.drawLine(
    r.topRight,
    r.bottomRight,
    Paint()
      ..strokeWidth = 1.4
      ..color = _ay.withValues(alpha: 0.5),
  );
  if (kar) _karUst(c, r.left - 2, r.right + 2, r.top);
}

void _karUst(Canvas c, double x0, double x1, double y) {
  final p = Path()..moveTo(x0, y + 2);
  for (var x = x0; x <= x1; x += 6) {
    p.lineTo(x, y - 3.4 - math.sin(x * 0.19) * 1.3);
  }
  p
    ..lineTo(x1, y + 2)
    ..close();
  c.drawPath(p, Paint()..color = _kar);
}

Path _sivriKemer(double cx, double by, double w, double h) => Path()
  ..moveTo(cx - w / 2, by)
  ..lineTo(cx - w / 2, by - h * 0.55)
  ..quadraticBezierTo(cx - w / 2, by - h * 0.86, cx, by - h)
  ..quadraticBezierTo(cx + w / 2, by - h * 0.86, cx + w / 2, by - h * 0.55)
  ..lineTo(cx + w / 2, by)
  ..close();

void _pencere(Canvas c, double x, double y, double w, double h, bool yanik) {
  final p = _sivriKemer(x, y, w, h);
  c.drawPath(p, Paint()..color = yanik ? const Color(0xFFC88A4C) : _ic);
  if (yanik) {
    final o = Offset(x, y - h * 0.4);
    c.drawCircle(
      o,
      h * 1.5,
      Paint()
        ..shader = Gradient.radial(o, h * 1.5, [
          _mum.withValues(alpha: 0.28),
          _mum.withValues(alpha: 0),
        ]),
    );
  }
}

/// Basık Selçuklu kubbesi, kasnağıyla; tepesinde kar.
void _kubbe(Canvas c, double cx, double by, double r, {bool cinili = false}) {
  final kasnak = Rect.fromLTRB(cx - r * 0.96, by - r * 0.34, cx + r * 0.96, by);
  c.drawRect(kasnak, _yuz(kasnak));
  if (cinili) {
    c.drawRect(
      Rect.fromLTRB(cx - r * 0.96, by - r * 0.24, cx + r * 0.96, by - r * 0.12),
      Paint()..color = _cini.withValues(alpha: 0.55),
    );
  }
  final b = Rect.fromLTRB(cx - r, by - r * 1.2, cx + r, by - r * 0.3);
  final p = Path()
    ..moveTo(cx - r, by - r * 0.32)
    ..cubicTo(
      cx - r * 0.96,
      by - r * 0.92,
      cx - r * 0.5,
      by - r * 1.2,
      cx,
      by - r * 1.24,
    )
    ..cubicTo(
      cx + r * 0.5,
      by - r * 1.2,
      cx + r * 0.96,
      by - r * 0.92,
      cx + r,
      by - r * 0.32,
    )
    ..close();
  c.drawPath(p, _yuz(b));
  c.save();
  c.clipPath(p);
  c.drawPath(
    Path()
      ..moveTo(cx - r * 0.7, by - r * 1.4)
      ..lineTo(cx - r * 0.66, by - r * 0.92)
      ..quadraticBezierTo(
        cx - r * 0.1,
        by - r * 0.84,
        cx + r * 0.2,
        by - r * 0.96,
      )
      ..quadraticBezierTo(
        cx + r * 0.6,
        by - r * 0.82,
        cx + r * 0.8,
        by - r * 0.9,
      )
      ..lineTo(cx + r, by - r * 1.4)
      ..close(),
    Paint()..color = _kar.withValues(alpha: 0.9),
  );
  c.restore();
}

/// Kümbet: çokgen gövde, sivri piramit külah.
void _kumbet(Canvas c, double cx, double by, double w, double h) {
  final g = Rect.fromLTRB(cx - w / 2, by - h * 0.56, cx + w / 2, by);
  _duvar(c, g, kar: false, tohum: cx.round());
  for (final k in const [-0.22, 0.2]) {
    c.drawLine(
      Offset(cx + w * k, g.top),
      Offset(cx + w * k, g.bottom),
      Paint()
        ..strokeWidth = 1.2
        ..color = const Color(0x66060A14),
    );
  }
  _pencere(c, cx, by - h * 0.2, w * 0.17, h * 0.15, false);
  final kul = Path()
    ..moveTo(cx - w * 0.58, g.top)
    ..lineTo(cx, by - h)
    ..lineTo(cx + w * 0.58, g.top)
    ..close();
  c.drawPath(
    kul,
    _yuz(Rect.fromLTRB(cx - w * 0.6, by - h, cx + w * 0.6, g.top)),
  );
  c.drawPath(
    Path()
      ..moveTo(cx - w * 0.3, by - h * 0.77)
      ..lineTo(cx, by - h)
      ..lineTo(cx + w * 0.58, g.top)
      ..lineTo(cx + w * 0.2, g.top - h * 0.05)
      ..close(),
    Paint()..color = _kar.withValues(alpha: 0.6),
  );
}

/// Yivli tuğla minare: taş kaide, sırlı tuğla yivler, şerefeler, külah.
void _minare(
  Canvas c,
  double cx,
  double by,
  double w,
  double h,
  List<double> ser,
) {
  final kaide = Rect.fromLTRB(cx - w * 0.95, by - h * 0.16, cx + w * 0.95, by);
  _duvar(c, kaide, kar: false, tohum: 9);
  final g = Rect.fromLTRB(cx - w / 2, by - h * 0.9, cx + w / 2, by - h * 0.15);
  c.drawRect(g, _yuz(g));
  for (var k = 0; k < 4; k++) {
    final x = g.left + w * (k + 0.5) / 4;
    c.drawLine(
      Offset(x, g.top),
      Offset(x, g.bottom),
      Paint()
        ..strokeWidth = w * 0.1
        ..color = (k.isEven ? _cini : _tasKoyu).withValues(alpha: 0.42),
    );
  }
  for (final s in ser) {
    final y = by - h * s;
    c.drawPath(
      Path()
        ..moveTo(cx - w * 0.5, y + w * 0.7)
        ..lineTo(cx - w * 1.05, y)
        ..lineTo(cx + w * 1.05, y)
        ..lineTo(cx + w * 0.5, y + w * 0.7)
        ..close(),
      Paint()..color = _tas,
    );
    _karUst(c, cx - w * 1.1, cx + w * 1.1, y);
    c.drawCircle(
      Offset(cx + w * 0.6, y - 5),
      1.8,
      Paint()..color = _mum.withValues(alpha: 0.9),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(cx - w * 0.62, g.top)
      ..lineTo(cx, by - h * 1.02)
      ..lineTo(cx + w * 0.62, g.top)
      ..close(),
    Paint()..color = const Color(0xFF1A2438),
  );
}

/// Alâeddin Tepesi: karlı höyük, üstünde uzun alçak cami, kümbetler, köşk
/// yıkıntısı.
void _alaeddin(Canvas c) {
  final tepe = Path()
    ..moveTo(-520, 0)
    ..cubicTo(-400, -30, -330, -112, -230, -120)
    ..lineTo(250, -122)
    ..cubicTo(340, -112, 410, -34, 520, 0)
    ..close();
  c.drawPath(
    tepe,
    Paint()
      ..shader = Gradient.linear(const Offset(0, -122), Offset.zero, const [
        Color(0xFF56658A),
        Color(0xFF161E32),
      ]),
  );
  for (var i = 0; i < 13; i++) {
    final x = -400.0 + i * 66;
    final y = -20.0 - _hash(i, 3) * 60 * (1 - (x / 480).abs());
    c.drawLine(
      Offset(x, y),
      Offset(x + 4, y - 26),
      Paint()
        ..strokeWidth = 2.2
        ..color = const Color(0xFF0C1220),
    );
    c.drawLine(
      Offset(x + 2, y - 13),
      Offset(x + 13, y - 24),
      Paint()
        ..strokeWidth = 1.3
        ..color = const Color(0xFF0C1220),
    );
  }
  _minare(c, 176, -118, 17, 178, const [0.72]);
  _duvar(c, const Rect.fromLTRB(-214, -186, 150, -118), tohum: 3);
  _kubbe(c, 74, -184, 36);
  _kumbet(c, -36, -170, 62, 132);
  _kumbet(c, 22, -172, 44, 92);
  for (var i = 0; i < 9; i++) {
    _pencere(c, -190 + i * 39, -138, 9, 24, i % 4 == 1);
  }
  _pencere(c, -64, -118, 30, 52, true);
  // II. Kılıç Arslan Köşkü'nden kalan yüksek burç.
  final k = Path()
    ..moveTo(-306, -106)
    ..lineTo(-300, -214)
    ..lineTo(-284, -206)
    ..lineTo(-276, -222)
    ..lineTo(-262, -210)
    ..lineTo(-250, -116)
    ..close();
  c.drawPath(k, _yuz(const Rect.fromLTRB(-306, -222, -250, -106)));
  _pencere(c, -278, -160, 13, 26, false);
}

/// Karatay Medresesi: geniş mermer taçkapı (iç içe geçen örgü kemer, iki
/// yanında burma sütunçe), ardında tepesi açık kubbe.
void _karatay(Canvas c) {
  _kubbe(c, 96, -122, 92, cinili: true);
  _duvar(c, const Rect.fromLTRB(-230, -126, 236, 0), tohum: 5);
  final kapi = const Rect.fromLTRB(-206, -178, -38, 0);
  c.drawRect(
    kapi.shift(const Offset(-4, 4)),
    Paint()..color = const Color(0x50000000),
  );
  c.drawRect(
    kapi,
    _yuz(kapi, a: const Color(0xFF66759A), k: const Color(0xFF26304A)),
  );
  _karUst(c, kapi.left - 3, kapi.right + 3, kapi.top);
  // Çerçeve kuşakları.
  final kus = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = const Color(0xFF8E9DBE).withValues(alpha: 0.75);
  c
    ..drawRect(kapi.deflate(8), kus)
    ..drawRect(kapi.deflate(15), kus..strokeWidth = 1.1);
  // İki renk taşlı örgü kemer.
  const cx = -122.0;
  for (var i = 0; i < 13; i++) {
    final a0 = math.pi + math.pi * i / 13,
        a1 = math.pi + math.pi * (i + 1) / 13;
    Offset q(double a, double r) =>
        Offset(cx + math.cos(a) * r, -74 + math.sin(a) * r * 1.12);
    c.drawPath(
      Path()
        ..moveTo(q(a0, 36).dx, q(a0, 36).dy)
        ..lineTo(q(a0, 54).dx, q(a0, 54).dy)
        ..lineTo(q(a1, 54).dx, q(a1, 54).dy)
        ..lineTo(q(a1, 36).dx, q(a1, 36).dy)
        ..close(),
      Paint()
        ..color = i.isEven ? const Color(0xFF8A98B8) : const Color(0xFF1E2740),
    );
  }
  c.drawPath(
    _sivriKemer(cx, 0, 70, 116),
    Paint()..color = const Color(0xFF10172A),
  );
  // Mukarnas: kat kat küçük nişler.
  for (var r = 0; r < 3; r++) {
    for (var k = 0; k < 5 - r; k++) {
      final x = cx + (k - (4 - r) / 2) * 12;
      c.drawPath(
        _sivriKemer(x, -76.0 - r * 11, 10, 11),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = const Color(0xFF7E8DAE).withValues(alpha: 0.8),
      );
    }
  }
  _pencere(c, cx, 0, 34, 58, true);
  for (final x in const [cx - 44, cx + 44]) {
    c.drawRect(
      Rect.fromLTWH(x - 4, -72, 8, 72),
      Paint()..color = const Color(0xFF7583A4),
    );
    for (var y = -70.0; y < 0; y += 8) {
      c.drawLine(
        Offset(x - 4, y + 5),
        Offset(x + 4, y),
        Paint()
          ..strokeWidth = 1.4
          ..color = const Color(0xFF2A3450),
      );
    }
  }
  for (final x in const [24.0, 88.0, 152.0, 206.0]) {
    _pencere(c, x, -44, 15, 34, x == 88);
  }
}

/// İnce Minareli Medrese: kapıda iki geniş yazı kuşağı yükselir, kemerin
/// üstünde düğümlenir; yanında iki şerefeli uzun minare.
void _inceMinare(Canvas c) {
  _kubbe(c, 58, -112, 74);
  _duvar(c, const Rect.fromLTRB(-150, -116, 190, 0), tohum: 7);
  _minare(c, 214, 0, 34, 430, const [0.52, 0.78]);
  final kapi = const Rect.fromLTRB(-142, -190, -8, 0);
  c.drawRect(
    kapi.shift(const Offset(-4, 4)),
    Paint()..color = const Color(0x50000000),
  );
  c.drawRect(
    kapi,
    _yuz(kapi, a: const Color(0xFF5C6A8C), k: const Color(0xFF222B44)),
  );
  _karUst(c, kapi.left - 3, kapi.right + 3, kapi.top);
  const cx = -75.0;
  // Yazı kuşakları.
  Path kusak(double s) => Path()
    ..moveTo(cx + s * 15, 0)
    ..lineTo(cx + s * 15, -84)
    ..cubicTo(cx + s * 15, -108, cx - s * 17, -112, cx - s * 17, -130)
    ..cubicTo(cx - s * 17, -146, cx + s * 14, -146, cx + s * 14, -164)
    ..lineTo(cx + s * 14, -186);
  for (final s in const [-1.0, 1.0]) {
    c.drawPath(
      kusak(s),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 17
        ..color = const Color(0xFF1A2338),
    );
    c.drawPath(
      kusak(s),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..color = const Color(0xFF7C8AAC),
    );
    // Yazı: kuşak boyunca dik çizikler ve kıvrımlar.
    for (final m in kusak(s).computeMetrics()) {
      for (var d = 4.0; d < m.length; d += 6.5) {
        final t = m.getTangentForOffset(d);
        if (t == null) continue;
        final n = Offset(-t.vector.dy, t.vector.dx);
        final v = _hash(d.round() + (s > 0 ? 50 : 0), 8);
        c.drawLine(
          t.position - n * (4.4 - 2 * v),
          t.position + n * (4.4 * v),
          Paint()
            ..strokeWidth = 1.5
            ..color = const Color(0xFF1E2842),
        );
      }
    }
  }
  final giris = _sivriKemer(cx, 0, 46, 84);
  c.drawPath(giris, Paint()..color = const Color(0xFF0C1222));
  _pencere(c, cx, 0, 30, 54, true);
  // Kenarda kabartma hayat ağaçları.
  for (final x in const [-126.0, -24.0]) {
    final y0 = -70.0;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF8E9CBC).withValues(alpha: 0.7);
    c.drawLine(Offset(x, y0), Offset(x, y0 - 78), p);
    for (var k = 0; k < 5; k++) {
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, y0 - 12 - k * 13)
            ..quadraticBezierTo(
              x + s * 9,
              y0 - 16 - k * 13,
              x + s * 9,
              y0 - 26 - k * 13,
            ),
          p,
        );
      }
    }
  }
  for (final x in const [30.0, 82.0, 136.0]) {
    _pencere(c, x, -40, 14, 32, x == 136);
  }
}

/// Sur kapısı: iki kare burç, aralarında sivri kemer; üstünde çift başlı
/// kartal kabartması.
void _surKapisi(Canvas c) {
  _duvar(c, const Rect.fromLTRB(-420, -104, 420, 0), tohum: 11);
  for (var x = -412.0; x < 412; x += 26) {
    final r = Rect.fromLTWH(x, -118, 14, 15);
    c.drawRect(r, _yuz(r));
    _karUst(c, r.left - 1, r.right + 1, r.top);
  }
  for (final x in const [-104.0, 104.0]) {
    _duvar(c, Rect.fromLTRB(x - 40, -188, x + 40, 0), tohum: x.round());
    for (var k = 0; k < 3; k++) {
      final r = Rect.fromLTWH(x - 38 + k * 30, -204, 16, 17);
      c.drawRect(r, _yuz(r));
      _karUst(c, r.left - 1, r.right + 1, r.top);
    }
    _pencere(c, x, -118, 10, 26, true);
  }
  _duvar(c, const Rect.fromLTRB(-64, -150, 64, 0), tohum: 14);
  c.drawPath(_sivriKemer(0, 0, 78, 104), Paint()..color = _ic);
  final kp = Paint()..color = const Color(0xFF8A98B8);
  for (final s in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(0, -112)
        ..quadraticBezierTo(s * 9, -122, s * 27, -138)
        ..quadraticBezierTo(s * 24, -122, s * 15, -113)
        ..lineTo(s * 5, -108)
        ..close(),
      kp,
    );
    c.drawPath(
      Path()
        ..moveTo(0, -124)
        ..quadraticBezierTo(s * 3, -138, s * 9, -139)
        ..lineTo(s * 13, -135)
        ..quadraticBezierTo(s * 6, -132, s * 4, -120)
        ..close(),
      kp,
    );
  }
}

/// Mevlânâ Dergâhı: silindir gövdeli, on altı dilimli Yeşil Kubbe; yanında
/// alçak kubbeler, derviş hücrelerinin sıra bacaları.
void _dergah(Canvas c) {
  _duvar(c, const Rect.fromLTRB(-300, -74, 330, 0), tohum: 21);
  for (var i = 0; i < 9; i++) {
    final x = -276.0 + i * 36;
    _kubbe(c, x, -72, 15);
    final b = Rect.fromLTWH(x + 13, -108, 6, 24);
    c.drawRect(b, _yuz(b));
    c.drawRect(Rect.fromLTWH(x + 12, -110, 8, 3), Paint()..color = _kar);
    _pencere(c, x, -26, 10, 22, i % 3 == 0);
  }
  _duvar(c, const Rect.fromLTRB(70, -128, 316, 0), tohum: 23);
  _kubbe(c, 258, -126, 52);
  _minare(c, 40, -60, 15, 236, const [0.7]);
  // Yeşil Kubbe.
  const cx = 142.0;
  final g = const Rect.fromLTRB(cx - 46, -236, cx + 46, -124);
  _duvar(c, g, kar: false, tohum: 25);
  c.drawRect(
    const Rect.fromLTRB(cx - 46, -238, cx + 46, -222),
    Paint()..color = const Color(0xFF1C5458),
  );
  final kul = Path()
    ..moveTo(cx - 50, -236)
    ..lineTo(cx - 44, -300)
    ..lineTo(cx, -372)
    ..lineTo(cx + 44, -300)
    ..lineTo(cx + 50, -236)
    ..close();
  c.drawPath(
    kul,
    Paint()
      ..shader = Gradient.linear(
        const Offset(cx + 50, 0),
        const Offset(cx - 50, 0),
        const [Color(0xFF3E8C82), Color(0xFF1E5A55), Color(0xFF0E2E30)],
        const [0, 0.5, 1],
      ),
  );
  for (var i = -3; i <= 3; i++) {
    c.drawPath(
      Path()
        ..moveTo(cx + i * 14, -236)
        ..lineTo(cx + i * 12.4, -300)
        ..lineTo(cx, -372),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF0B2628).withValues(alpha: 0.75),
    );
  }
  c.drawLine(
    const Offset(cx, -372),
    const Offset(cx, -394),
    Paint()
      ..strokeWidth = 2
      ..color = const Color(0xFFD8B860),
  );
  for (final x in const [cx - 24, cx, cx + 24]) {
    _pencere(c, x, -156, 11, 28, x == cx);
  }
}

typedef KonyaYeri = (int tur, int sutun, int satir, double kayma, double boy);

/// Bölümün yapıları kendi mahallelerinde; kameradan biraz ağır kayar.
class KonyaYerleri extends Component with HasGameReference<GolgeGame> {
  KonyaYerleri(this.yerler) : super(priority: -1);

  final List<KonyaYeri> yerler;

  static final _tur = <(void Function(Canvas), Rect)>[
    (_alaeddin, const Rect.fromLTRB(-530, -310, 530, 6)),
    (_karatay, const Rect.fromLTRB(-240, -245, 245, 6)),
    (_inceMinare, const Rect.fromLTRB(-155, -445, 260, 6)),
    (_surKapisi, const Rect.fromLTRB(-425, -215, 425, 6)),
    (_dergah, const Rect.fromLTRB(-305, -398, 335, 6)),
  ];
  final _baski = <int, Baski>{};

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
    for (final (tur, sutun, satir, kay, boy) in yerler) {
      final (ciz, kutu) = _tur[tur];
      final x = v.center.dx + (sutun * kTile - v.center.dx) * kay;
      final y = (satir + 1) * kTile + 5.0;
      if (!Rect.fromLTRB(
        x + kutu.left * boy,
        y + kutu.top * boy,
        x + kutu.right * boy,
        y,
      ).overlaps(v)) {
        continue;
      }
      canvas
        ..save()
        ..translate(x, y)
        ..scale(boy);
      (_baski[tur] ??= Baski(kutu, ciz, olcek: 1.8)).draw(canvas);
      canvas.restore();
    }
  }
}

/// Ufuktaki şehir: düz damlı evlerin arasında yalnız kümbetler, tek tük
/// alçak kubbe ve tek minare (Selçuklu Konya'sında çift minareli selâtin
/// camisi yoktur). [tur] 0 kümbet, 1 kubbeli medrese, 2 minareli mescit.
void paintUfukYapisi(Canvas c, double x, double base, double k, int tur) {
  c.save();
  c.translate(x, base);
  c.scale(k);
  switch (tur) {
    case 0:
      _kumbet(c, 0, 0, 40, 92);
    case 1:
      _duvar(c, const Rect.fromLTRB(-58, -36, 58, 0), tohum: 2);
      _kubbe(c, 8, -34, 26);
      _pencere(c, -34, 0, 15, 27, true);
      _pencere(c, 38, -10, 7, 14, false);
    default:
      _duvar(c, const Rect.fromLTRB(-44, -32, 40, 0), tohum: 4);
      _kubbe(c, -6, -30, 20);
      _minare(c, 52, 0, 11, 118, const [0.7]);
      _pencere(c, -8, 0, 13, 23, true);
  }
  c.restore();
}
