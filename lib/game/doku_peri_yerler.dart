// Peri Bacaları'nın gerçek yerleri, fotoğraflarına bakılarak: Göreme'nin
// kemerli kaya kilisesi, Paşabağ'ın üç başlı bacası, badanalı ağızlarıyla
// güvercinlik yamacı, Zelve'nin oyuk kayalığı, tırtıklı tepesi ve delik
// deşik yüzüyle Uçhisar Kalesi. Ayrıca oynanan bacalar: dikdörtgen direk
// yerine şapkalı, dibi yayvan tüf. Renkler bölümün kendi alacakaranlığı.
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

const _sun = Color(0xFFFFC890);
const _lamba = Color(0xFFFFC27A);

/// Bir kayanın tonları: güneş yanı, gölge yanı, oyukların içi.
class _Ton {
  const _Ton(this.isik, this.govde, this.golge, this.oyuk);
  final Color isik, govde, golge, oyuk;
}

const _uzak = _Ton(
  Color(0xFF8A5F4C),
  Color(0xFF6B4637),
  Color(0xFF452B23),
  Color(0xFF24140F),
);
const _yakin = _Ton(
  Color(0xFF6E4836),
  Color(0xFF462C20),
  Color(0xFF231510),
  Color(0xFF0E0705),
);

/// Aşınmış tüf kütlesi: yumuşak kuşaklar, yağmurun oyduğu dikey oluklar,
/// güneş alan kenar, dibe doğru koyulaşma.
void _kaya(Canvas c, Path p, Rect b, _Ton t, int tohum, {double oluk = 1}) {
  c.drawPath(
    p.shift(const Offset(4, 5)),
    Paint()..color = const Color(0x40000000),
  );
  c.drawPath(
    p,
    Paint()
      ..shader = Gradient.linear(
        b.centerLeft,
        b.centerRight,
        [t.isik, t.govde, t.golge],
        const [0, 0.42, 1],
      ),
  );
  c.save();
  c.clipPath(p);
  // Çökelti kuşakları.
  final kusak = Paint();
  for (
    var y = b.top + 30;
    y < b.bottom;
    y += 34 + _hash(tohum + y.round()) * 30
  ) {
    final k = _hash(tohum + y.round(), 2);
    kusak.color = (k < 0.5 ? t.isik : t.golge).withValues(alpha: 0.14);
    final q = Path()..moveTo(b.left, y);
    for (var x = b.left; x <= b.right; x += 18) {
      q.lineTo(x, y + math.sin(x * 0.021 + y) * 5);
    }
    for (var x = b.right; x >= b.left; x -= 18) {
      q.lineTo(x, y + 9 + 9 * k + math.sin(x * 0.03 + y) * 4);
    }
    c.drawPath(q..close(), kusak);
  }
  // Dikey oluklar: tepeden inen, aşağıda sönen.
  final n = (b.width / 26 * oluk).round();
  for (var i = 0; i < n; i++) {
    final x = b.left + (i + _hash(tohum + i, 3)) * b.width / n;
    final len = b.height * (0.3 + 0.6 * _hash(tohum + i, 4));
    final w = 3 + _hash(tohum + i, 5) * 9;
    final q = Path()
      ..moveTo(x, b.top - 6)
      ..quadraticBezierTo(x + w, b.top + len * 0.5, x + w * 0.4, b.top + len)
      ..quadraticBezierTo(
        x - w * 0.6,
        b.top + len * 0.5,
        x - w * 0.5,
        b.top - 6,
      )
      ..close();
    c.drawPath(
      q,
      Paint()
        ..shader = Gradient.linear(Offset(x, b.top), Offset(x, b.top + len), [
          t.golge.withValues(alpha: 0.5),
          t.golge.withValues(alpha: 0),
        ]),
    );
    c.drawPath(
      Path()
        ..moveTo(x + w * 0.5, b.top)
        ..quadraticBezierTo(
          x + w * 1.3,
          b.top + len * 0.5,
          x + w * 0.6,
          b.top + len,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = t.isik.withValues(alpha: 0.35),
    );
  }
  c.drawRect(
    Rect.fromLTRB(b.left - 20, b.top - 20, b.right + 20, b.bottom + 280),
    Paint()
      ..shader = Gradient.linear(
        Offset(0, b.bottom - b.height * 0.45),
        Offset(0, b.bottom),
        [const Color(0x00000000), t.golge.withValues(alpha: 0.75)],
      ),
  );
  c.restore();
  c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = _sun.withValues(alpha: 0.26),
  );
}

/// Tırtıklı tepe çizgisi olan kütle; [profil] 0-1 arası yükseklikler.
Path _kutle(double w, double h, List<double> profil, int tohum, double dis) {
  // Dibi zeminin altına iner: önünde yarık varsa kaya boşlukta kalmaz.
  final p = Path()..moveTo(-w / 2, 260);
  final n = profil.length - 1;
  for (var i = 0; i < n; i++) {
    for (var k = 0; k < 5; k++) {
      final f = k / 5;
      final e = profil[i] + (profil[i + 1] - profil[i]) * (f * f * (3 - 2 * f));
      final x = -w / 2 + w * (i + f) / n;
      final d = (_hash(tohum + i * 7 + k, 6) - 0.35) * dis;
      p.lineTo(x, -h * e - d);
    }
  }
  return p
    ..lineTo(w / 2, -h * profil.last)
    ..lineTo(w / 2, 260)
    ..close();
}

/// Kayaya oyulmuş ağız; [isikli] ise içinde kandil yanar.
void _delik(
  Canvas c,
  Offset o,
  double w,
  double h,
  _Ton t, {
  bool isikli = false,
  int tohum = 0,
}) {
  final k = _hash(tohum, 7);
  final p = Path()
    ..moveTo(o.dx - w / 2, o.dy)
    ..lineTo(o.dx - w * (0.48 + 0.08 * k), o.dy - h * 0.55)
    ..quadraticBezierTo(
      o.dx - w * 0.4,
      o.dy - h * (0.98 + 0.08 * k),
      o.dx + w * 0.06,
      o.dy - h,
    )
    ..quadraticBezierTo(
      o.dx + w * 0.46,
      o.dy - h * 0.95,
      o.dx + w * 0.5,
      o.dy - h * 0.5,
    )
    ..lineTo(o.dx + w * 0.47, o.dy)
    ..close();
  c.drawPath(p, Paint()..color = isikli ? const Color(0xFFB87440) : t.oyuk);
  if (isikli) {
    c.drawPath(
      p,
      Paint()
        ..shader = Gradient.radial(
          Offset(o.dx, o.dy - h * 0.25),
          math.max(w, h) * 0.8,
          [_lamba.withValues(alpha: 0.8), const Color(0x00B87440)],
        ),
    );
  }
  c.drawLine(
    Offset(o.dx - w / 2 - 1, o.dy),
    Offset(o.dx + w / 2 + 1, o.dy),
    Paint()
      ..strokeWidth = 1.6
      ..color = t.isik.withValues(alpha: 0.8),
  );
}

/// Badanalı güvercin ağzı: kenarı düzensiz, solmuş ak bir yüz; içinde yan
/// yana ince uzun delikler, altında tünek çıkıntısı.
void _kusAgzi(Canvas c, Offset o, double s, _Ton t, int tohum) {
  double q(int k) => (_hash(tohum + k, 8) - 0.5) * 3 * s;
  final w = (15 + 9 * _hash(tohum, 9)) * s, h = (12 + 8 * _hash(tohum, 10)) * s;
  c.drawPath(
    Path()
      ..moveTo(o.dx - w / 2 + q(1), o.dy + h / 2)
      ..lineTo(o.dx - w / 2 + q(2), o.dy - h / 2 + q(3))
      ..quadraticBezierTo(
        o.dx,
        o.dy - h / 2 - 3 * s + q(4),
        o.dx + w / 2 + q(5),
        o.dy - h / 2 + q(6),
      )
      ..lineTo(o.dx + w / 2 + q(7), o.dy + h / 2)
      ..close(),
    Paint()
      ..color = Color.lerp(
        const Color(0xFFA98A70),
        t.isik,
        0.35 + 0.5 * _hash(tohum, 11),
      )!,
  );
  final n = w > 19 * s ? 3 : 2;
  final d = Paint()..color = t.oyuk;
  for (var i = 0; i < n; i++) {
    final x = o.dx + (i - (n - 1) / 2) * 6 * s;
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x - 1.7 * s, o.dy - 3.4 * s, 3.4 * s, 7 * s),
        topLeft: Radius.circular(1.7 * s),
        topRight: Radius.circular(1.7 * s),
      ),
      d,
    );
  }
  c.drawLine(
    Offset(o.dx - w / 2, o.dy + h / 2),
    Offset(o.dx + w / 2, o.dy + h / 2),
    Paint()
      ..strokeWidth = 1.5 * s
      ..color = t.golge,
  );
}

/// Güvercinlik Vadisi: yamaçta yüzlerce badanalı ağız.
void _guvercinYamaci(Canvas c) {
  const w = 1080.0, h = 430.0;
  final p = _kutle(
    w,
    h,
    const [
      0.12,
      0.5,
      0.72,
      0.66,
      0.86,
      0.94,
      0.82,
      0.98,
      0.86,
      0.6,
      0.66,
      0.3,
      0.08,
    ],
    11,
    26,
  );
  _kaya(c, p, const Rect.fromLTWH(-w / 2, -h - 20, w, h + 20), _uzak, 11);
  c.save();
  c.clipPath(p);
  // Seyrek ızgara, her ağız kendi yerinde kaymış: üst üste binmez.
  for (var r = 0; r < 6; r++) {
    for (var k = 0; k < 17; k++) {
      final i = r * 17 + k;
      if (_hash(i, 21) < 0.36) continue;
      final x = (k - 8 + (r.isOdd ? 0.5 : 0) + (_hash(i, 22) - 0.5) * 0.5) * 52;
      final y = -h * 0.24 - (r + (_hash(i, 23) - 0.5) * 0.6) * 42;
      _kusAgzi(c, Offset(x, y), 0.62 + 0.36 * _hash(i, 24), _uzak, i);
    }
  }
  for (var i = 0; i < 9; i++) {
    _delik(
      c,
      Offset((_hash(i, 24) - 0.5) * w * 0.74, -12 - _hash(i, 25) * 46),
      22 + _hash(i, 26) * 26,
      26 + _hash(i, 27) * 22,
      _uzak,
      isikli: i % 4 == 1,
      tohum: i,
    );
  }
  c.restore();
}

/// Göreme'deki gibi oyma cepheli kaya kilise: çift büyük kemer, ince
/// sütunlar, altında sağır nişler ve alçak kapı.
void _kayaKilise(Canvas c) {
  const w = 560.0, h = 420.0;
  final p = _kutle(
    w,
    h,
    const [0.05, 0.42, 0.7, 0.9, 1, 0.95, 0.8, 0.52, 0.3, 0.06],
    31,
    16,
  );
  _kaya(c, p, const Rect.fromLTWH(-w / 2, -h - 20, w, h + 20), _yakin, 31);
  // Cephe: kaya düzlenmiş, hafif içeride.
  const yuz = Rect.fromLTRB(-116, -300, 116, 0);
  c.drawRect(
    yuz,
    Paint()
      ..shader = Gradient.linear(yuz.topLeft, yuz.bottomRight, const [
        Color(0xFF7A523E),
        Color(0xFF3C251B),
      ]),
  );
  c.drawRect(
    yuz,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFF24140E),
  );
  Path nal(double cx, double by, double r, double ayak) => Path()
    ..moveTo(cx - r * 0.86, by)
    ..lineTo(cx - r * 0.86, by - ayak)
    ..arcToPoint(
      Offset(cx + r * 0.86, by - ayak),
      radius: Radius.circular(r),
      largeArc: true,
    )
    ..lineTo(cx + r * 0.86, by)
    ..close();
  final cizgi = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6
    ..color = const Color(0xFF9A6A50);
  for (final x in const [-54.0, 54.0]) {
    final a = nal(x, -176, 42, 34);
    c.drawPath(
      a,
      Paint()
        ..shader = Gradient.linear(Offset(x, -290), Offset(x, -176), const [
          Color(0xFF1C0F0A),
          Color(0xFF4A2D20),
        ]),
    );
    c.drawPath(a, cizgi);
    c.drawPath(nal(x, -176, 32, 32), cizgi..strokeWidth = 1.4);
    cizgi.strokeWidth = 2.6;
  }
  // Sütunlar ve silme.
  for (final x in const [-104.0, 0.0, 104.0]) {
    c.drawRect(
      Rect.fromCenter(center: Offset(x, -196), width: 10, height: 76),
      Paint()..color = const Color(0xFF8A5E48),
    );
    c.drawRect(
      Rect.fromCenter(center: Offset(x, -236), width: 18, height: 7),
      Paint()..color = const Color(0xFFA47458),
    );
  }
  c.drawRect(
    const Rect.fromLTRB(-116, -170, 116, -162),
    Paint()..color = const Color(0xFF9A6A50),
  );
  for (var i = 0; i < 5; i++) {
    final x = -84.0 + i * 42;
    final a = nal(x, -104, 15, 30);
    c.drawPath(a, Paint()..color = const Color(0xFF2C1A12));
    c.drawPath(a, cizgi..strokeWidth = 1.6);
  }
  c.drawRect(
    const Rect.fromLTRB(-116, -96, 116, -90),
    Paint()..color = const Color(0xFF85593F),
  );
  // Kapı: içeride kandil.
  _delik(c, const Offset(0, 0), 46, 76, _yakin, isikli: true, tohum: 5);
  for (final x in const [-76.0, 76.0]) {
    _delik(c, Offset(x, -30), 20, 34, _yakin, tohum: 8);
  }
}

/// Zelve: sivri tepeli kayalık, dev bir oyuk ve çevresinde mağaralar.
void _zelve(Canvas c) {
  const w = 1000.0, h = 520.0;
  final p = _kutle(
    w,
    h,
    const [
      0.06,
      0.38,
      0.62,
      0.5,
      0.78,
      0.7,
      0.96,
      0.8,
      1,
      0.76,
      0.88,
      0.55,
      0.62,
      0.3,
      0.05,
    ],
    47,
    46,
  );
  _kaya(
    c,
    p,
    const Rect.fromLTWH(-w / 2, -h - 40, w, h + 40),
    _uzak,
    47,
    oluk: 1.5,
  );
  c.save();
  c.clipPath(p);
  // Dev oyuk: üstü kemerli, içi gölgeli, dibinde evler.
  final oyuk = Path()
    ..moveTo(40, -96)
    ..cubicTo(26, -250, 96, -340, 176, -330)
    ..cubicTo(260, -322, 286, -210, 262, -96)
    ..close();
  c.drawPath(
    oyuk,
    Paint()
      ..shader = Gradient.linear(
        const Offset(40, -330),
        const Offset(262, -96),
        const [Color(0xFF1C100C), Color(0xFF4E3226)],
      ),
  );
  c.drawPath(
    oyuk,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _sun.withValues(alpha: 0.22),
  );
  for (final (x, y, ww, hh, l) in const [
    (90.0, -100.0, 24.0, 30.0, true),
    (134.0, -104.0, 18.0, 22.0, false),
    (196.0, -100.0, 26.0, 34.0, false),
    (160.0, -170.0, 16.0, 20.0, false),
    (-60.0, -110.0, 46.0, 40.0, false),
    (-130.0, -96.0, 26.0, 34.0, true),
    (-206.0, -130.0, 34.0, 30.0, false),
    (-280.0, -84.0, 30.0, 38.0, false),
    (-150.0, -196.0, 20.0, 22.0, false),
    (-86.0, -230.0, 18.0, 18.0, false),
    (-8.0, -200.0, 16.0, 22.0, false),
    (330.0, -110.0, 32.0, 34.0, true),
    (376.0, -170.0, 18.0, 20.0, false),
    (-340.0, -60.0, 24.0, 30.0, false),
  ]) {
    _delik(c, Offset(x, y), ww, hh, _uzak, isikli: l, tohum: (x + y).round());
  }
  c.restore();
}

/// Uçhisar Kalesi: vadinin en yüksek kayası; iki büyük sırtı, tırtıklı
/// tepesi, yüzünü kaplayan irili ufaklı odalar.
void _uchisar(Canvas c) {
  const w = 900.0, h = 760.0;
  final p = _kutle(
    w,
    h,
    const [
      0.05,
      0.14,
      0.24,
      0.52,
      0.74,
      0.8,
      0.92,
      1,
      0.98,
      0.9,
      0.93,
      0.72,
      0.55,
      0.26,
      0.16,
      0.05,
    ],
    71,
    30,
  );
  _kaya(
    c,
    p,
    const Rect.fromLTWH(-w / 2, -h - 30, w, h + 30),
    _yakin,
    71,
    oluk: 0.8,
  );
  c.save();
  c.clipPath(p);
  // İki yüzü ayıran büyük sırt.
  final sirt = Path()
    ..moveTo(70, -h - 20)
    ..cubicTo(96, -h * 0.7, 60, -h * 0.5, 104, -h * 0.28)
    ..lineTo(150, 0)
    ..lineTo(330, 0)
    ..cubicTo(270, -h * 0.4, 210, -h * 0.7, 190, -h - 20)
    ..close();
  c.drawPath(sirt, Paint()..color = const Color(0x55140A07));
  for (var i = 0; i < 62; i++) {
    final v = _hash(i, 33);
    final y = -h * (0.05 + 0.82 * v);
    final yari = w * (0.36 - 0.22 * v);
    final x = (_hash(i, 34) - 0.5) * 2 * yari;
    final b = 9 + _hash(i, 35) * (i % 9 == 0 ? 40 : 17);
    _delik(
      c,
      Offset(x, y),
      b,
      b * (0.9 + 0.5 * _hash(i, 36)),
      _yakin,
      isikli: i % 8 == 3,
      tohum: i * 3,
    );
  }
  c.restore();
  // Eteğinde köy evleri: düz damlı, kesme taş.
  for (var i = 0; i < 9; i++) {
    final x = -400.0 + i * 96 + _hash(i, 37) * 30;
    final hh = 40 + _hash(i, 38) * 34;
    final ww = 62 + _hash(i, 39) * 30;
    c.drawRect(
      Rect.fromLTWH(x, -hh, ww, hh),
      Paint()..color = Color.lerp(_yakin.govde, _yakin.golge, _hash(i, 40))!,
    );
    c.drawRect(
      Rect.fromLTWH(x - 3, -hh - 4, ww + 6, 5),
      Paint()..color = const Color(0xFF7A523E),
    );
    _delik(
      c,
      Offset(x + ww * 0.32, -hh * 0.4),
      9,
      14,
      _yakin,
      isikli: i % 3 != 0,
      tohum: i,
    );
    _delik(c, Offset(x + ww * 0.7, -hh * 0.4), 9, 14, _yakin, tohum: i + 5);
  }
}

/// Paşabağ'daki üç başlı baca.
void _ucBasli(Canvas c) {
  final p = Path()
    ..moveTo(-150, 0)
    ..cubicTo(-128, -130, -122, -200, -96, -292)
    ..lineTo(-62, -296)
    ..cubicTo(-52, -270, -46, -262, -36, -270)
    ..cubicTo(-28, -320, -24, -352, -18, -384)
    ..lineTo(22, -386)
    ..cubicTo(30, -350, 36, -310, 44, -262)
    ..cubicTo(54, -254, 62, -258, 68, -276)
    ..lineTo(100, -274)
    ..cubicTo(122, -190, 132, -120, 156, 0)
    ..close();
  _kaya(c, p, const Rect.fromLTWH(-150, -390, 306, 390), _yakin, 91);
  for (final (x, y, s) in const [
    (-79.0, -290.0, 1.0),
    (2.0, -380.0, 1.16),
    (84.0, -270.0, 0.92),
  ]) {
    c.save();
    c.translate(x, y);
    c.scale(s);
    final sapka = Path()
      ..moveTo(-34, 4)
      ..cubicTo(-40, -10, -20, -20, -10, -46)
      ..quadraticBezierTo(0, -58, 9, -45)
      ..cubicTo(18, -22, 40, -12, 34, 4)
      ..quadraticBezierTo(0, 12, -34, 4)
      ..close();
    c.drawPath(sapka, Paint()..color = const Color(0xFF2A1812));
    c.drawPath(
      Path()
        ..moveTo(-33, 0)
        ..cubicTo(-36, -10, -20, -20, -10, -46),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _sun.withValues(alpha: 0.4),
    );
    c.restore();
  }
  for (final (x, y, b, l) in const [
    (-20.0, -40.0, 26.0, true),
    (40.0, -96.0, 18.0, false),
    (-52.0, -150.0, 16.0, true),
    (8.0, -210.0, 15.0, false),
  ]) {
    _delik(c, Offset(x, y), b, b * 1.3, _yakin, isikli: l, tohum: b.round());
  }
}

/// Yerler: (çizen, dünya sütunu, ufuktan kayma payı 0-1, ölçek).
final _yerler = <(void Function(Canvas), int, double, double)>[
  (_guvercinYamaci, 128, 0.5, 0.95),
  (_kayaKilise, 296, 0.62, 0.95),
  (_ucBasli, 345, 0.62, 1.0),
  (_guvercinYamaci, 432, 0.5, 1.0),
  (_zelve, 588, 0.55, 1.05),
  (_uchisar, 655, 0.5, 1.12),
];

/// Uzaktaki gerçek yerler: kameradan ağır kayar, kendi sütununda karşıya
/// gelir.
class PeriYerleri extends Component with HasGameReference<GolgeGame> {
  PeriYerleri() : super(priority: -1);

  final _resim = <void Function(Canvas), Baski>{};

  /// Çizimlerin kapladığı alan.
  static Rect _alan(void Function(Canvas) ciz) => ciz == _uchisar
      ? const Rect.fromLTRB(-470, -800, 480, 200)
      : ciz == _zelve
      ? const Rect.fromLTRB(-510, -575, 515, 200)
      : ciz == _guvercinYamaci
      ? const Rect.fromLTRB(-550, -465, 555, 200)
      : ciz == _kayaKilise
      ? const Rect.fromLTRB(-290, -445, 295, 200)
      : const Rect.fromLTRB(-165, -450, 170, 10);

  @override
  void onRemove() {
    for (final r in _resim.values) {
      r.dispose();
    }
    _resim.clear();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect;
    for (final (ciz, sutun, kay, k) in _yerler) {
      final x = view.center.dx + (sutun * kTile - view.center.dx) * kay;
      if ((x - view.center.dx).abs() > view.width / 2 + 620) continue;
      canvas.save();
      canvas.translate(x, 26 * kTile + 6);
      canvas.scale(k);
      (_resim[ciz] ??= Baski(_alan(ciz), ciz, olcek: 1.5)).draw(canvas);
      canvas.restore();
    }
  }
}

/// Oynanan kayalar: haritadaki direkler gerçek peri bacası olur (dibi
/// yayvan gövde, üstünde şapka taşı), geniş setler yontulmuş tüf; bağ
/// teraslarının önü kuru taş duvar. Çarpışma karelerde kalır.
class PeriKayalari extends Component with HasGameReference<GolgeGame> {
  PeriKayalari() : super(priority: 1);

  final _parca = <Baski>[];
  static const _taban = 26;

  @override
  void onMount() {
    super.onMount();
    final lv = game.level;
    // Zeminde duran sütun: tepesi.
    int tepe(int c) {
      if (!lv.solid(c, _taban - 1)) return -1;
      var r = _taban - 1;
      while (r > 0 && lv.solid(c, r - 1)) {
        r--;
      }
      return r;
    }

    var c = 1;
    while (c < lv.width - 1) {
      final t = tepe(c);
      if (t < 0) {
        c++;
        continue;
      }
      var e = c;
      while (e + 1 < lv.width && tepe(e + 1) == t) {
        e++;
      }
      if (t > 1 && e - c < 13) _ekle(lv, c, e, t);
      c = e + 1;
    }
    // Katlar arasındaki ip delikleri: ardı kaya.
    for (final (c0, r0, r1) in const [
      (643, 10, 11),
      (660, 16, 17),
      (660, 3, 5),
    ]) {
      final kutu = Rect.fromLTRB(
        c0 * kTile.toDouble() - 1,
        r0 * kTile.toDouble(),
        (c0 + 1) * kTile.toDouble() + 1,
        (r1 + 1) * kTile.toDouble(),
      );
      _oda.add(
        Baski(
          kutu,
          (c) => c.drawRect(kutu, Paint()..color = const Color(0xFF1A0F0B)),
          olcek: 1,
        ),
      );
    }
    // Uçhisar'ın içindeki üç kat oda.
    for (final (r0, r1) in const [(18, 21), (12, 15), (6, 9)]) {
      final kutu = Rect.fromLTRB(
        641.5 * kTile,
        r0 * kTile.toDouble(),
        662 * kTile.toDouble(),
        (r1 + 1) * kTile.toDouble(),
      );
      _oda.add(Baski(kutu, (c) => _kaleOdasi(c, kutu, r0)));
    }
  }

  final _oda = <Baski>[];

  /// Kalenin içi: oyulmuş arka duvar, vadiye bakan pencereler, nişler.
  void _kaleOdasi(Canvas c, Rect b, int tohum) {
    c.drawRect(
      b,
      Paint()
        ..shader = Gradient.linear(b.topLeft, b.bottomLeft, const [
          Color(0xFF1E120D),
          Color(0xFF3E271C),
        ]),
    );
    c.save();
    c.clipRect(b);
    for (var y = b.top + 14; y < b.bottom; y += 21) {
      final q = Path()..moveTo(b.left, y);
      for (var x = b.left; x <= b.right; x += 16) {
        q.lineTo(x, y + math.sin(x * 0.024 + y) * 4);
      }
      c.drawPath(
        q,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = const Color(0xFF5A3A2B).withValues(alpha: 0.2),
      );
    }
    var x = b.left + 74;
    var i = 0;
    while (x < b.right - 60) {
      final v = _hash(tohum * 3 + i, 70);
      final o = Offset(x, b.bottom - 34 - 14 * v);
      if (i.isEven) {
        // Pencere: ardında alacakaranlık.
        final w = 34 + 18 * v;
        final p = Path()
          ..moveTo(o.dx - w / 2, o.dy)
          ..lineTo(o.dx - w * 0.52, o.dy - 30)
          ..quadraticBezierTo(o.dx - w * 0.36, o.dy - 58, o.dx + 3, o.dy - 56)
          ..quadraticBezierTo(
            o.dx + w * 0.5,
            o.dy - 54,
            o.dx + w / 2,
            o.dy - 26,
          )
          ..lineTo(o.dx + w * 0.47, o.dy)
          ..close();
        c.drawPath(
          p.shift(const Offset(-4, 2)),
          Paint()..color = const Color(0xFF120906),
        );
        c.drawPath(
          p,
          Paint()
            ..shader = Gradient.linear(
              Offset(0, o.dy - 58),
              Offset(0, o.dy),
              const [Color(0xFF5E3440), Color(0xFFC07A5C)],
            ),
        );
        c.save();
        c.clipPath(p);
        // Uzakta bacalar.
        for (var k = 0; k < 3; k++) {
          final bx = o.dx - w * 0.4 + k * w * 0.36;
          final bh = 14 + 14 * _hash(i * 7 + k + tohum, 71);
          c.drawPath(
            Path()
              ..moveTo(bx - 7, o.dy)
              ..lineTo(bx - 2.5, o.dy - bh)
              ..lineTo(bx + 2.5, o.dy - bh)
              ..lineTo(bx + 7, o.dy)
              ..close(),
            Paint()..color = const Color(0xFF6B4334),
          );
          c.drawOval(
            Rect.fromCenter(
              center: Offset(bx, o.dy - bh),
              width: 9,
              height: 4.5,
            ),
            Paint()..color = const Color(0xFF4A2C22),
          );
        }
        c.restore();
        c.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = _sun.withValues(alpha: 0.35),
        );
      } else {
        _delik(
          c,
          o + const Offset(0, -6),
          20,
          26,
          _yakin,
          isikli: v > 0.45,
          tohum: i + tohum,
        );
      }
      x += 92 + 36 * v;
      i++;
    }
    c.restore();
  }

  void _ekle(Level lv, int c0, int c1, int t) {
    // Şapkanın gövdeden taşan kareleri.
    var s0 = c0, s1 = c1;
    while (lv.solid(s0 - 1, t) && !lv.solid(s0 - 1, _taban - 1)) {
      s0--;
    }
    while (lv.solid(s1 + 1, t) && !lv.solid(s1 + 1, _taban - 1)) {
      s1++;
    }
    final teras = c0 >= 480 && c1 <= 560;
    final kutu = Rect.fromLTRB(
      s0 * kTile - 24,
      t * kTile - 24,
      (s1 + 1) * kTile + 24,
      _taban * kTile + 8,
    );
    final x0 = c0 * kTile.toDouble(), x1 = (c1 + 1) * kTile.toDouble();
    final y0 = t * kTile.toDouble(), y1 = _taban * kTile.toDouble();
    void ciz(Canvas cv) {
      if (teras) {
        _teras(cv, x0, x1, y0, y1, c0);
      } else {
        _baca(
          cv,
          x0,
          x1,
          y0,
          y1,
          s0 * kTile.toDouble(),
          (s1 + 1) * kTile.toDouble(),
          c0,
        );
      }
    }

    _parca.add(Baski(kutu, ciz));
  }

  void _baca(
    Canvas c,
    double x0,
    double x1,
    double y0,
    double y1,
    double s0,
    double s1,
    int tohum,
  ) {
    final h = y1 - y0;
    final p = Path()..moveTo(x0 - 1, y0 + 6);
    double yay(double k) => 2 + 9 * k * k * k;
    const n = 12;
    for (var i = 0; i <= n; i++) {
      final k = i / n;
      p.lineTo(x0 - yay(k) - _hash(tohum + i, 50) * 3, y0 + 6 + (h - 4) * k);
    }
    for (var i = n; i >= 0; i--) {
      final k = i / n;
      p.lineTo(x1 + yay(k) + _hash(tohum + i, 51) * 3, y0 + 6 + (h - 4) * k);
    }
    p.close();
    _kaya(
      c,
      p,
      Rect.fromLTRB(x0 - 12, y0, x1 + 12, y1),
      const _Ton(
        Color(0xFF75503D),
        Color(0xFF4A2F23),
        Color(0xFF22140F),
        Color(0xFF0D0705),
      ),
      tohum,
    );
    final genis = x1 - x0;
    // Oyuklar: kapı, pencere, badanalı güvercin ağızları.
    const ton = _yakin;
    var y = y1 - 6;
    var i = 0;
    while (y > y0 + 84) {
      final v = _hash(tohum + i, 52);
      for (var q = 0; q < (genis / 90).ceil(); q++) {
        final x = x0 + 18 + _hash(tohum + i * 5 + q * 11, 53) * (genis - 36);
        if (v < 0.4) {
          _kusAgzi(c, Offset(x, y - 14), 1.05, ton, tohum + i);
        } else {
          _delik(
            c,
            Offset(x, y),
            15 + 8 * v,
            20 + 10 * v,
            ton,
            isikli: v > 0.8,
            tohum: tohum + i,
          );
        }
      }
      y -= 58 + 44 * _hash(tohum + i, 54);
      i++;
    }
    // Şapka taşı: koyu, sert; üstü basılan düzlük.
    final tas = Path()
      ..moveTo(s0 - 7, y0 + 10)
      ..quadraticBezierTo(s0 - 9, y0 - 1, s0 + 5, y0 - 2)
      ..lineTo(s1 - 6, y0 - 2)
      ..quadraticBezierTo(s1 + 10, y0, s1 + 6, y0 + 12)
      ..cubicTo(s1 - 4, y0 + 30, x1 + 6, y0 + 36, (x0 + x1) / 2, y0 + 37)
      ..cubicTo(x0 - 6, y0 + 36, s0 - 2, y0 + 28, s0 - 7, y0 + 10)
      ..close();
    c.drawPath(
      tas.shift(const Offset(3, 7)),
      Paint()..color = const Color(0x55000000),
    );
    c.drawPath(
      tas,
      Paint()
        ..shader = Gradient.linear(Offset(0, y0), Offset(0, y0 + 36), const [
          Color(0xFF4A3026),
          Color(0xFF1C100C),
        ]),
    );
    c.drawPath(
      Path()
        ..moveTo(s0 - 5, y0 + 4)
        ..quadraticBezierTo(s0 - 4, y0 - 1, s0 + 6, y0 - 1.4)
        ..lineTo(s1 - 6, y0 - 1.4)
        ..quadraticBezierTo(s1 + 4, y0 - 1, s1 + 5, y0 + 4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = _sun.withValues(alpha: 0.55),
    );
  }

  /// Bağ terası: kuru taş duvar, üstünde kışın budanmış asma kütükleri.
  void _teras(Canvas c, double x0, double x1, double y0, double y1, int tohum) {
    c.drawRect(
      Rect.fromLTRB(x0, y0, x1, y1),
      Paint()..color = const Color(0xFF1A0F0B),
    );
    var y = y0 + 4;
    var r = 0;
    while (y < y1) {
      final hh = 11 + _hash(tohum + r, 60) * 6;
      var x = x0 - _hash(tohum + r, 61) * 14;
      var q = 0;
      while (x < x1) {
        final ww = 14 + _hash(tohum + r * 31 + q, 62) * 24;
        final v = _hash(tohum + r * 17 + q, 63);
        final d = (y - y0) / (y1 - y0);
        final kutu = Rect.fromLTRB(
          math.max(x, x0),
          y,
          math.min(x + ww - 2, x1),
          math.min(y + hh - 2, y1),
        );
        if (kutu.width > 3 && kutu.height > 2) {
          c.drawRRect(
            RRect.fromRectAndRadius(kutu, const Radius.circular(3.5)),
            Paint()
              ..color = Color.lerp(
                Color.lerp(const Color(0xFF4A2F23), const Color(0xFF6E4A38), v),
                const Color(0xFF1E120D),
                d * 0.7,
              )!,
          );
        }
        x += ww;
        q++;
      }
      y += hh;
      r++;
    }
    // Toprak üstü ve ışık alan kenar.
    c.drawRect(
      Rect.fromLTRB(x0 - 2, y0 - 1.5, x1 + 2, y0 + 5),
      Paint()..color = const Color(0xFF5A3C2C),
    );
    c.drawLine(
      Offset(x0 - 2, y0 - 1.5),
      Offset(x1 + 2, y0 - 1.5),
      Paint()
        ..strokeWidth = 1.4
        ..color = _sun.withValues(alpha: 0.5),
    );
    final dal = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF160C08);
    for (var x = x0 + 26; x < x1 - 14; x += 58) {
      final e = (_hash(x.round(), 64) - 0.5) * 12;
      c.drawPath(
        Path()
          ..moveTo(x, y0)
          ..quadraticBezierTo(x + e, y0 - 9, x + e * 0.4, y0 - 19),
        dal..strokeWidth = 5,
      );
      for (var k = 0; k < 4; k++) {
        final a = -math.pi / 2 + (k - 1.5) * 0.62;
        final u = Offset(x + e * 0.4, y0 - 18);
        c.drawPath(
          Path()
            ..moveTo(u.dx, u.dy)
            ..quadraticBezierTo(
              u.dx + math.cos(a) * 9,
              u.dy + math.sin(a) * 7,
              u.dx + math.cos(a) * 15 + 3,
              u.dy + math.sin(a) * 15 + 4,
            ),
          dal..strokeWidth = 1.7,
        );
      }
    }
  }

  @override
  void onRemove() {
    for (final r in _parca) {
      r.dispose();
    }
    _parca.clear();
    for (final r in _oda) {
      r.dispose();
    }
    _oda.clear();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect;
    for (final b in _parca) {
      if (b.kutu.overlaps(view)) b.draw(canvas);
    }
  }
}

/// Kalenin oda duvarları, zeminin ve oyuncunun ardında.
class PeriOdalari extends Component with HasGameReference<GolgeGame> {
  PeriOdalari(this.kayalar) : super(priority: -1);

  final PeriKayalari kayalar;

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect;
    for (final b in kayalar._oda) {
      if (b.kutu.overlaps(view)) b.draw(canvas);
    }
  }
}

/// Oynanan kayalar ve kale odaları birlikte kurulur.
List<Component> periKayalari() {
  final k = PeriKayalari();
  return [k, PeriOdalari(k)];
}
