// Derinkuyu'nun renk ve doku katmanları (CARTOON açıkken), gerçek yer altı
// şehrinin fotoğraflarına bakılarak: tüfe kazmayla oyulmuş duvar, eğri
// ağızlı odalar, odadan odaya pencereler, dar basamaklı tüneller, geçidin
// yanında ayakta duran delikli sürgü taşları, isli kandil nişleri, sonradan
// taşla örülmüş ağızlar. Renkler bölümün kendi közlü karanlığıdır.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';

import 'baski.dart';
import 'golge_game.dart';
import 'level.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

const _ember = Color(0xFFFFB070);
const _flame = Color(0xFFFFC27A);

/// [cam]: kameranın dünya konumu; [t]: kandillerin titremesi için zaman.
void paintDerinkuyuBackdrop(
  Canvas c,
  double w,
  double h,
  double camX,
  double camY,
  double t,
) {
  final dy = -camY * 0.05;
  _duvar(c, w, h, camX * 0.2, dy);
  _tavan(c, w, h, camX * 0.35, dy);
}

/// Oyma duvar ve odalar: yerin altındaki şehrin kesiti. Gerçek Derinkuyu'da
/// düzgün kemer, sütun sırası yoktur: tüf kazmayla elle oyulmuş, ağızlar
/// eğri büğrü, odadan odaya bakan pencereler, dar basamaklı tüneller ve
/// geçidin yanında ayakta duran delikli sürgü taşları vardır.
void _duvar(Canvas c, double w, double h, double off, double dy) {
  final wall = Rect.fromLTWH(0, 0, w, h);
  c.drawRect(
    wall,
    Paint()
      ..shader = Gradient.linear(
        Offset(0, h * 0.05),
        Offset(0, h),
        const [Color(0xFF1A0D08), Color(0xFF361A11), Color(0xFF5C2A19)],
        const [0, 0.5, 1],
      ),
  );
  // Tüfün iri dalgaları: elle oyulan duvar düz değildir.
  final swell = Paint()..color = const Color(0x24000000);
  for (var k = 0; k < 4; k++) {
    final y0 = h * (0.12 + k * 0.25) + dy;
    final p = Path()..moveTo(-20, y0);
    for (var x = -20.0; x <= w + 40; x += 40) {
      p.lineTo(
        x,
        y0 +
            math.sin((x + off) * 0.007 + k * 2.1) * 16 +
            math.sin((x + off) * 0.019 + k) * 7,
      );
    }
    for (var x = w + 40; x >= -20; x -= 40) {
      p.lineTo(x, y0 + 46 + math.sin((x + off) * 0.011 + k * 1.3) * 18);
    }
    c.drawPath(p..close(), swell);
  }
}

/// Derinkuyu'nun gerçek mekânları, kendi katlarının arka duvarında: (tür,
/// orta sütun, ayak satırı, ölçek). Ahırlar üstte, şırahane ve küpler onun
/// altında, tonozlu salon ortada, kaya kilise en altta (gerçekte de öyle).
const _mekanlar = <(int, int, int, double)>[
  // Kilerler (giriş katı)
  (1, 4, 15, 1), (9, 10, 15, 1.1), (0, 18, 15, 1), (4, 31, 15, 1),
  (2, 39, 15, 0.85), (1, 47, 15, 0.8), (3, 55, 15, 0.8),
  // Ahırlar ve üstündeki kapaklı oda
  (5, 69, 25, 1), (5, 77, 25, 0.95), (0, 60, 25, 0.8),
  (5, 68, 15, 0.8), (2, 82, 15, 0.8), (4, 92, 23, 1.0),
  // Şırahane
  (6, 84, 23, 1.15), (3, 104, 23, 1.0), (0, 98, 23, 0.8),
  (9, 114, 19, 0.75), (2, 121, 19, 0.7), (4, 132, 19, 0.7),
  (9, 144, 19, 0.75),
  // Havalandırma bacası ve kuyu
  (1, 154, 19, 0.7), (3, 168, 39, 1), (0, 164, 25, 0.8), (1, 168, 31, 0.8),
  (2, 155, 34, 0.8), (1, 178, 39, 0.9), (0, 184, 39, 0.8),
  // Tonozlu salon
  (3, 191, 22, 0.75), (7, 203, 23, 0.98), (7, 213, 23, 0.98),
  (1, 220, 23, 0.72), (7, 233, 23, 0.98), (2, 241, 23, 0.8),
  // Kaya kilise ve en alt kat
  (8, 265, 43, 1.02), (0, 255, 43, 0.6), (1, 275, 43, 1),
  (4, 284, 43, 1.1), (2, 284, 36, 1), (3, 297, 43, 1.2), (0, 296, 36, 1),
  (1, 303, 43, 1), (4, 309, 36, 0.9), (0, 311, 43, 1.2), (2, 303, 36, 0.8),
  // Kuyunun içi: her katın kuyuya bakan ağzı
  (0, 322, 27, 0.62), (2, 328, 19, 0.6), (0, 328, 27, 0.62),
  (4, 322, 19, 0.6), (0, 322, 11, 0.62), (4, 328, 11, 0.6),
  (1, 328, 35, 0.7),
  // Çıkışa doğru
  (1, 335, 7, 0.75), (9, 356, 7, 1), (4, 366, 7, 1), (9, 379, 7, 1),
  (1, 387, 7, 1.1), (2, 401, 7, 0.85), (3, 410, 7, 0.8), (10, 425, 7, 1.05),
];

/// Kazma izli arka duvar ve üstündeki oyma mekânlar. Zeminle birlikte kayar:
/// ağızlar basılan kata oturur.
class DerinkuyuMekan extends Component with HasGameReference<GolgeGame> {
  DerinkuyuMekan() : super(priority: -1);

  double _t = 0;
  final _resim = <int, Baski>{};

  @override
  void update(double dt) => _t += dt;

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
    canvas.drawRect(
      view,
      Paint()
        ..filterQuality = FilterQuality.low
        ..shader = _desen(0, 0),
    );
    for (final (i, (tur, col, row, k)) in _mekanlar.indexed) {
      final x = (col + 0.5) * kTile;
      final y = (row + 1) * kTile.toDouble();
      if (x < view.left - 190 ||
          x > view.right + 190 ||
          y < view.top - 10 ||
          y - 300 > view.bottom) {
        continue;
      }
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(k);
      (_resim[i] ??= Baski(
        const Rect.fromLTRB(-185, -310, 185, 16),
        (c) => _odaCiz(c, tur, i % 7),
      )).draw(canvas);
      final kandil = _kandiller[tur];
      if (kandil != null) _alev(canvas, kandil, i);
      canvas.restore();
    }
  }

  void _alev(Canvas c, Offset o, int i) {
    final f = 0.8 + 0.2 * math.sin(_t * 7 + i * 2.7) * math.sin(_t * 3.1 + i);
    for (final (r, a) in const [(46.0, 0.05), (22.0, 0.09), (9.0, 0.16)]) {
      c.drawCircle(o, r, Paint()..color = _flame.withValues(alpha: a * f));
    }
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy + 3)
        ..quadraticBezierTo(o.dx - 2.6, o.dy, o.dx, o.dy - 5 - 2 * f)
        ..quadraticBezierTo(o.dx + 2.6, o.dy, o.dx, o.dy + 3),
      Paint()..color = _flame.withValues(alpha: 0.9),
    );
  }
}

/// Kandil nişi olan odalarda alevin yeri (oda konumuna göre).
const _kandiller = <int, Offset>{
  0: Offset(34, -62),
  1: Offset(-54, -78),
  3: Offset(66, -84),
  6: Offset(-28, -88),
  9: Offset(33, -58),
};

/// Elle oyulmuş ağız: tabanı düz, yanları şişkin, tepesi eğri.
Path _agiz(int tohum, double gw, double gh) {
  const n = 15;
  final pts = <Offset>[];
  for (var k = 0; k <= n; k++) {
    final a = math.pi * k / n;
    final cs = math.cos(a), sn = math.max(0.0, math.sin(a));
    final r = 0.95 + 0.09 * _hash(tohum * 17 + k, 80);
    // Tabana inerken hafif içe döner (fotoğraflardaki yumurta biçimi).
    final foot = 1 - 0.12 * math.pow((2 * k / n - 1).abs(), 6);
    pts.add(
      Offset(
        -cs.sign * math.pow(cs.abs(), 0.72) * gw / 2 * r * foot,
        -math.pow(sn, 0.66).toDouble() * gh * r,
      ),
    );
  }
  final p = Path()..moveTo(pts.first.dx, 0);
  for (var k = 0; k < pts.length - 1; k++) {
    final m = (pts[k] + pts[k + 1]) / 2;
    p.quadraticBezierTo(pts[k].dx, pts[k].dy, m.dx, m.dy);
  }
  return p
    ..lineTo(pts.last.dx, 0)
    ..close();
}

/// Oyuk: kalın duvarın yanağı, içeride ışığa göre aydınlanan boşluk.
void _oyuk(
  Canvas c,
  Path agiz,
  Rect b, {
  required Offset isik,
  double guc = 1,
  void Function(Canvas)? icerisi,
}) {
  // Ağzın çevresinde yıpranmış, hafif çukur kenar.
  c.drawPath(
    agiz,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0x40000000),
  );
  // Yanak: duvarın kalınlığı.
  c.drawPath(
    agiz,
    Paint()
      ..shader = Gradient.linear(b.centerLeft, b.centerRight, [
        const Color(0xFF6A3520),
        const Color(0xFF3A1C12),
      ]),
  );
  c.save();
  c.clipPath(agiz);
  c.save();
  c.translate(b.width * 0.09, -b.height * 0.035);
  c.drawPath(
    agiz,
    Paint()
      ..shader = Gradient.radial(
        isik,
        math.max(b.width, b.height) * 0.95,
        [
          Color.lerp(const Color(0xFF1C0D08), const Color(0xFF8A4526), guc)!,
          Color.lerp(const Color(0xFF140905), const Color(0xFF3E1C11), guc)!,
          const Color(0xFF0E0604),
        ],
        const [0, 0.5, 1],
      ),
  );
  c.clipPath(agiz);
  c.drawRect(
    b.inflate(20),
    Paint()
      ..filterQuality = FilterQuality.low
      ..shader = _desen(0, 0),
  );
  icerisi?.call(c);
  c.restore();
  // Taban: aşınmış, az aydınlık.
  c.drawRect(
    Rect.fromLTRB(b.left, -7, b.right, 0),
    Paint()..color = const Color(0xFF5A2E1C).withValues(alpha: 0.7),
  );
  c.restore();
  c.drawPath(
    agiz,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = _ember.withValues(alpha: 0.26),
  );
}

/// Uzaklaşan dar basamaklar (ortadan aşınmış).
void _basamak(Canvas c, double gw, double gh, {int n = 8}) {
  for (var k = n; k >= 0; k--) {
    final f = k / n;
    final ww = gw * (1 - 0.45 * f);
    final y = -gh * 0.6 * f;
    final hh = gh * 0.6 / n * (1.1 - 0.3 * f);
    final shade = 1 - 0.62 * f;
    c.drawRect(
      Rect.fromLTRB(-ww / 2, y - hh, ww / 2, y),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF120805),
          const Color(0xFF42200F),
          shade,
        )!,
    );
    c.drawPath(
      Path()
        ..moveTo(-ww / 2, y - hh)
        ..quadraticBezierTo(0, y - hh + 3.4, ww / 2, y - hh)
        ..lineTo(ww / 2, y - hh + 2.4)
        ..quadraticBezierTo(0, y - hh + 6.2, -ww / 2, y - hh + 2.4)
        ..close(),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF22100A),
          const Color(0xFF9A5432),
          shade,
        )!,
    );
  }
}

/// Ayakta duran sürgü taşı: ortası delik, kenarı kaba yontulu.
void _tekerlek(Canvas c, Offset o, double r, int tohum) {
  final p = Path();
  for (var k = 0; k <= 26; k++) {
    final a = k * math.pi * 2 / 26;
    final rr = r * (0.965 + 0.05 * _hash(tohum * 5 + k % 26, 90));
    final q = o + Offset(math.cos(a) * rr * 0.93, math.sin(a) * rr);
    k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
  }
  p.close();
  // Yuvasındaki gölgesi, sonra kalınlığı, sonra yüzü.
  c.drawPath(
    p.shift(const Offset(-9, 3)),
    Paint()..color = const Color(0xA0080403),
  );
  c.drawPath(
    p.shift(const Offset(6, 1)),
    Paint()..color = const Color(0xFF2A140C),
  );
  c.drawPath(
    p,
    Paint()
      ..shader = Gradient.radial(
        o + Offset(r * 0.5, -r * 0.4),
        r * 1.7,
        const [Color(0xFF8A4E30), Color(0xFF55301E), Color(0xFF24110A)],
        const [0, 0.45, 1],
      ),
  );
  c.save();
  c.clipPath(p);
  c.drawRect(
    Rect.fromCircle(center: o, radius: r),
    Paint()
      ..filterQuality = FilterQuality.low
      ..shader = _desen(o.dx, o.dy),
  );
  c.restore();
  final d = Rect.fromCenter(center: o, width: r * 0.24, height: r * 0.3);
  c.drawOval(d, Paint()..color = const Color(0xFF0A0403));
  c.drawArc(
    d,
    0.3,
    2.2,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = _ember.withValues(alpha: 0.4),
  );
}

/// Kandil nişi: duvarda küçük, isli bir oyuk.
void _nis(Canvas c, Offset o) {
  final p = _agiz(3, 17, 22).shift(o + const Offset(0, 6));
  // Üstündeki yüzyıllık is.
  c.drawPath(
    Path()
      ..moveTo(o.dx - 6, o.dy - 12)
      ..quadraticBezierTo(o.dx - 9, o.dy - 34, o.dx + 2, o.dy - 46)
      ..quadraticBezierTo(o.dx + 9, o.dy - 30, o.dx + 6, o.dy - 12)
      ..close(),
    Paint()..color = const Color(0x55060302),
  );
  c.drawPath(p, Paint()..color = const Color(0xFF110704));
  c.drawOval(
    Rect.fromCenter(center: o + const Offset(0, 4), width: 9, height: 3.4),
    Paint()..color = const Color(0xFF4A2818),
  );
}

/// Erzak küpü: omzu geniş, ağzı dar, tabana yarı gömülü.
void _kup(Canvas c, Offset o, double k) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(k);
  final g = Path()
    ..moveTo(-12, 0)
    ..cubicTo(-26, -20, -22, -44, -9, -50)
    ..lineTo(-10, -57)
    ..lineTo(10, -57)
    ..lineTo(9, -50)
    ..cubicTo(22, -44, 26, -20, 12, 0)
    ..close();
  c.drawPath(
    g.shift(const Offset(-4, 2)),
    Paint()..color = const Color(0x80060302),
  );
  c.drawPath(
    g,
    Paint()
      ..shader = Gradient.linear(
        const Offset(-22, 0),
        const Offset(22, 0),
        const [Color(0xFF2A140C), Color(0xFF7E4327), Color(0xFF3A1C12)],
        const [0, 0.65, 1],
      ),
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(0, -57), width: 20, height: 5),
    Paint()..color = const Color(0xFF120604),
  );
  c.drawPath(
    Path()
      ..moveTo(-20, -34)
      ..quadraticBezierTo(0, -29, 20, -34),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0x90301509),
  );
  c.restore();
}

/// Mekânların resmini çizer: 0 oda, 1 basamaklı tünel, 2 pencereli sedir,
/// 3 sürgü taşı, 4 örülmüş ağız, 5 ahır yemlikleri, 6 şırahane, 7 tonozlu
/// salon, 8 kaya kilise, 9 küpler, 10 taş kemer.
void _odaCiz(Canvas c, int tur, int tohum) {
  final s = 0.9 + 0.22 * _hash(tohum, 95);
  // Duvarda küçük yuvarlak hava delikleri.
  for (var k = 0; k < 2; k++) {
    final o = Offset(
      (_hash(tohum + k * 7, 96) - 0.5) * 250,
      -130 - _hash(tohum + k * 5, 97) * 60,
    );
    final r = 4 + _hash(tohum + k, 98) * 5;
    c.drawOval(
      Rect.fromCenter(center: o, width: r * 2, height: r * 2.3),
      Paint()..color = const Color(0xFF0C0503),
    );
    c.drawArc(
      Rect.fromCenter(center: o, width: r * 2, height: r * 2.3),
      0.4,
      2.0,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _ember.withValues(alpha: 0.25),
    );
  }
  switch (tur) {
    case 0: // Oda: içinde bir oda daha.
      final gw = 168 * s, gh = 138 * s;
      final p = _agiz(tohum + 1, gw, gh);
      _oyuk(
        c,
        p,
        p.getBounds(),
        isik: const Offset(28, -62),
        icerisi: (c) {
          final q = _agiz(tohum + 11, 52 * s, 78 * s);
          c.save();
          c.translate(-26 * s, -8);
          _oyuk(c, q, q.getBounds(), isik: const Offset(0, -20), guc: 0.25);
          c.restore();
          _nis(c, const Offset(19, -57));
          // Sedir: duvar dibinde oyma oturak.
          c.drawRect(
            Rect.fromLTRB(26 * s, -22, gw / 2 + 10, 4),
            Paint()..color = const Color(0xFF4A2415),
          );
          c.drawRect(
            Rect.fromLTRB(26 * s, -24, gw / 2 + 10, -20),
            Paint()..color = const Color(0xFF7E4327),
          );
        },
      );
    case 1: // Dar basamaklı tünel.
      final p = _agiz(tohum + 2, 62 * s, 150 * s);
      _oyuk(
        c,
        p,
        p.getBounds(),
        isik: const Offset(0, -118),
        guc: 0.75,
        icerisi: (c) => _basamak(c, 56 * s, 150 * s),
      );
      _nis(c, _kandiller[1]! + const Offset(0, 3));
    case 2: // Pencereler: odadan odaya bakan üç ağız, altında oyma tezgâh.
      for (final (x, ww, hh, k) in const [
        (-62.0, 50.0, 66.0, 3),
        (2.0, 32.0, 36.0, 4),
        (48.0, 30.0, 58.0, 5),
      ]) {
        final p = _agiz(tohum + k, ww * s, hh * s);
        c.save();
        c.translate(x * s, -48);
        _oyuk(c, p, p.getBounds(), isik: Offset(8, -hh * 0.6), guc: 0.7);
        c.restore();
      }
      final bench = Path()
        ..moveTo(-104 * s, -40)
        ..quadraticBezierTo(0, -47, 92 * s, -41)
        ..lineTo(96 * s, -31)
        ..quadraticBezierTo(0, -35, -106 * s, -30)
        ..close();
      c.drawPath(bench, Paint()..color = const Color(0xFF713C24));
      c.drawPath(
        Path()
          ..moveTo(-104 * s, -31)
          ..quadraticBezierTo(0, -35, 94 * s, -31)
          ..lineTo(84 * s, 0)
          ..lineTo(-96 * s, 0)
          ..close(),
        Paint()
          ..shader = Gradient.linear(const Offset(0, -34), Offset.zero, const [
            Color(0xFF331810),
            Color(0x00331810),
          ]),
      );
    case 3: // Sürgü taşı ve yanındaki dar, basamaklı geçit.
      final p = _agiz(tohum + 6, 48 * s, 122 * s);
      c.save();
      c.translate(24, 0);
      _oyuk(
        c,
        p,
        p.getBounds(),
        isik: const Offset(0, -92),
        guc: 0.85,
        icerisi: (c) => _basamak(c, 42 * s, 120 * s, n: 6),
      );
      c.restore();
      _tekerlek(c, Offset(-50 * s, -53 * s), 54 * s, tohum);
      // Taşın yuvarlandığı oluk.
      c.drawPath(
        Path()
          ..moveTo(-116 * s, -6)
          ..quadraticBezierTo(-50 * s, 5, 26, -3)
          ..lineTo(26, 4)
          ..quadraticBezierTo(-50 * s, 12, -116 * s, 3)
          ..close(),
        Paint()..color = const Color(0xFF6A3822),
      );
      _nis(c, _kandiller[3]! + const Offset(0, 3));
    case 4: // Sonradan taşla örülmüş ağız.
      final p = _agiz(tohum + 8, 104 * s, 112 * s);
      final b = p.getBounds();
      _oyuk(
        c,
        p,
        b,
        isik: const Offset(0, -50),
        guc: 0.15,
        icerisi: (c) {
          for (var r = 0; r < 9; r++) {
            var x = b.left - _hash(r, 40 + tohum) * 16;
            while (x < b.right) {
              final ww = 11 + _hash((x * 3).round() + r * 31, 41) * 15;
              final y = -r * 13.5;
              final v = _hash((x * 7).round() + r * 13, 42);
              c.drawRRect(
                RRect.fromRectAndRadius(
                  Rect.fromLTWH(x, y - 12, ww - 2, 11 + v * 2),
                  Radius.circular(3 + v * 3),
                ),
                Paint()
                  ..color = Color.lerp(
                    const Color(0xFF2E160D),
                    const Color(0xFF64361F),
                    v,
                  )!,
              );
              x += ww;
            }
          }
        },
      );
    case 5: // Ahır: duvara oyulmuş yemlikler, üstlerinde yular delikleri.
      for (var k = 0; k < 3; k++) {
        final x = (k - 1) * 74.0;
        final p = _agiz(tohum + k * 3, 60, 50);
        c.save();
        c.translate(x, -30);
        _oyuk(c, p, p.getBounds(), isik: const Offset(10, -34), guc: 0.5);
        c.restore();
        // Yemliğin önü: kenarı hayvanların boynundan aşınmış set.
        final set = Path()
          ..moveTo(x - 36, -34)
          ..quadraticBezierTo(x, -24, x + 36, -35)
          ..lineTo(x + 38, 0)
          ..lineTo(x - 38, 0)
          ..close();
        c.drawPath(
          set,
          Paint()
            ..shader = Gradient.linear(
              const Offset(0, -34),
              Offset.zero,
              const [Color(0xFF6A3821), Color(0xFF2E160D)],
            ),
        );
        c.drawPath(
          Path()
            ..moveTo(x - 36, -34)
            ..quadraticBezierTo(x, -24, x + 36, -35),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = _ember.withValues(alpha: 0.4),
        );
        // İçinde bir tutam saman.
        final saman = Paint()
          ..strokeWidth = 1.2
          ..color = const Color(0xFFA8743C).withValues(alpha: 0.75);
        for (var q = 0; q < 14; q++) {
          final sx = x - 22 + _hash(q + k * 20, 51) * 42;
          final a = -2.6 + _hash(q + k * 20, 52) * 2.0;
          c.drawLine(
            Offset(sx, -29),
            Offset(sx + math.cos(a) * 9, -30 + math.sin(a) * 7),
            saman,
          );
        }
        // Yular deliği: taşa oyulmuş halka.
        final d = Offset(x + 37, -52);
        c.drawCircle(d, 6, Paint()..color = const Color(0xFF7A4229));
        c.drawCircle(d, 3, Paint()..color = const Color(0xFF0C0503));
      }
    case 6: // Şırahane: üzümün ezildiği yüksek tekne, akıtma oluğu, küp.
      final p = _agiz(tohum + 5, 210, 150);
      _oyuk(
        c,
        p,
        p.getBounds(),
        isik: const Offset(-30, -86),
        guc: 0.8,
        icerisi: (c) {
          _nis(c, const Offset(-44, -84));
          final tekne = Path()
            ..moveTo(-116, -58)
            ..lineTo(22, -56)
            ..lineTo(26, 6)
            ..lineTo(-116, 6)
            ..close();
          c.drawPath(
            tekne,
            Paint()
              ..shader = Gradient.linear(
                const Offset(-60, -58),
                const Offset(-40, 0),
                const [Color(0xFF7A4229), Color(0xFF33180F)],
              ),
          );
          c.drawLine(
            const Offset(-116, -57),
            const Offset(23, -55),
            Paint()
              ..strokeWidth = 5
              ..color = const Color(0xFF9A5A38),
          );
          // Akıtma deliği ve şıranın bıraktığı koyu iz.
          c.drawCircle(
            const Offset(8, -36),
            5,
            Paint()..color = const Color(0xFF120604),
          );
          c.drawPath(
            Path()
              ..moveTo(4, -34)
              ..quadraticBezierTo(9, -14, 5, 0)
              ..lineTo(13, 0)
              ..quadraticBezierTo(14, -18, 12, -34)
              ..close(),
            Paint()..color = const Color(0x90280A08),
          );
          _kup(c, const Offset(52, 0), 1.0);
        },
      );
    case 7: // Tonozlu salon: uzayıp giden beşik tonoz, iki yanında sedir.
      const gw = 262.0, gh = 116.0;
      Path kemer(double ww, double hh, double cx, double by) => Path()
        ..moveTo(cx - ww / 2, by)
        ..lineTo(cx - ww / 2, by - hh * 0.5)
        ..cubicTo(
          cx - ww / 2,
          by - hh * 1.02,
          cx - ww * 0.28,
          by - hh,
          cx,
          by - hh,
        )
        ..cubicTo(
          cx + ww * 0.28,
          by - hh,
          cx + ww / 2,
          by - hh * 1.02,
          cx + ww / 2,
          by - hh * 0.5,
        )
        ..lineTo(cx + ww / 2, by)
        ..close();
      // İçeri doğru küçülen dilimler: derinlik.
      const n = 7;
      for (var k = 0; k <= n; k++) {
        final f = k / n;
        final e = 1 - math.pow(1 - f, 1.7) * 1.0;
        final ww = gw * (1 - 0.72 * e), hh = gh * (1 - 0.66 * e);
        final sh = kemer(ww, hh, 16 * e, -14 * e);
        final ton = Color.lerp(
          const Color(0xFF4A2516),
          const Color(0xFF160A06),
          e,
        )!;
        c.drawPath(sh, Paint()..color = ton);
        c.drawPath(
          sh,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5 - e * 0.8
            ..color = _ember.withValues(alpha: 0.34 * (1 - 0.75 * e)),
        );
      }
      c.save();
      c.clipPath(kemer(gw, gh, 0, 0));
      c.drawRect(
        const Rect.fromLTWH(-140, -124, 280, 130),
        Paint()
          ..filterQuality = FilterQuality.low
          ..shader = _desen(0, 0),
      );
      // İki yanda oyma sedirler, içeri doğru alçalır.
      for (final y in const [-1.0, 1.0]) {
        final sedir = Path()
          ..moveTo(y * gw / 2, -30)
          ..lineTo(y * 46 + 14, -24)
          ..lineTo(y * 46 + 14, -13)
          ..lineTo(y * gw / 2, 0)
          ..close();
        c.drawPath(sedir, Paint()..color = const Color(0xFF5E301D));
        c.drawLine(
          Offset(y * gw / 2, -30),
          Offset(y * 46 + 14, -24),
          Paint()
            ..strokeWidth = 2
            ..color = const Color(0xFF9A5A38),
        );
      }
      c.restore();
      // Salonun solundaki küçük odaların kapıları.
      for (final (x, ww) in const [(-92.0, 26.0), (-60.0, 17.0)]) {
        final q = _agiz(tohum + 3, ww, ww * 1.9);
        c.drawPath(
          q.shift(Offset(x, -27)),
          Paint()..color = const Color(0xFF0D0503),
        );
      }
    case 8: // Kaya kilise: haç planlı salonun nişi, oyma haç, iki yan kol.
      for (final y in const [-1.0, 1.0]) {
        final q = _agiz(tohum + 7, 74, 176);
        c.save();
        c.translate(y * 112, 0);
        _oyuk(c, q, q.getBounds(), isik: const Offset(0, -120), guc: 0.45);
        c.restore();
      }
      final p = _agiz(tohum + 4, 150, 270);
      _oyuk(
        c,
        p,
        p.getBounds(),
        isik: const Offset(0, -96),
        guc: 0.95,
        icerisi: (c) {
          final q = _agiz(tohum + 9, 92, 196);
          c.save();
          c.translate(-8, -12);
          _oyuk(c, q, q.getBounds(), isik: const Offset(0, -60), guc: 0.6);
          c.restore();
          // Oyma haç: kolları uçlara doğru genişler (Kapadokya'daki gibi).
          c.save();
          c.translate(-6, -138);
          final kol = Path()
            ..moveTo(-3.5, -4)
            ..lineTo(-8, -27)
            ..lineTo(8, -27)
            ..lineTo(3.5, -4)
            ..close();
          for (var k = 0; k < 4; k++) {
            c.drawPath(
              kol.shift(const Offset(1.4, 1.4)),
              Paint()..color = const Color(0xFF9A5A38),
            );
            c.drawPath(kol, Paint()..color = const Color(0xFF1C0C07));
            c.rotate(math.pi / 2);
          }
          c.drawCircle(
            Offset.zero,
            6,
            Paint()..color = const Color(0xFF1C0C07),
          );
          c.restore();
          // Taş sunak.
          c.drawRect(
            const Rect.fromLTRB(-34, -40, 22, 0),
            Paint()..color = const Color(0xFF52291A),
          );
          c.drawRect(
            const Rect.fromLTRB(-40, -46, 28, -38),
            Paint()..color = const Color(0xFF8E5236),
          );
        },
      );
    case 9: // Küpler: tabana gömülü sıra sıra erzak küpleri.
      final p = _agiz(tohum + 2, 190, 104);
      _oyuk(
        c,
        p,
        p.getBounds(),
        isik: const Offset(20, -60),
        guc: 0.6,
        icerisi: (c) => _nis(c, const Offset(20, -56)),
      );
      for (final (x, k) in const [
        (-66.0, 0.86),
        (-30.0, 1.05),
        (14.0, 0.8),
        (56.0, 0.98),
      ]) {
        _kup(c, Offset(x, 2), k);
      }
    case 10: // Taş kemer: girişin kesme taştan örülü kemeri, dışarının ışığı.
      final ic = Path()
        ..moveTo(-52, 0)
        ..lineTo(-52, -62)
        ..arcToPoint(const Offset(52, -62), radius: const Radius.circular(52))
        ..lineTo(52, 0)
        ..close();
      for (var k = 0; k <= 12; k++) {
        final a0 = math.pi + math.pi * k / 13 + 0.02;
        final a1 = math.pi + math.pi * (k + 1) / 13 - 0.02;
        Offset q(double a, double r) =>
            Offset(math.cos(a) * r, -62 + math.sin(a) * r);
        final v = _hash(k, 44);
        c.drawPath(
          Path()
            ..moveTo(q(a0, 53).dx, q(a0, 53).dy)
            ..lineTo(q(a0, 80 + v * 5).dx, q(a0, 80 + v * 5).dy)
            ..lineTo(q(a1, 80 + v * 5).dx, q(a1, 80 + v * 5).dy)
            ..lineTo(q(a1, 53).dx, q(a1, 53).dy)
            ..close(),
          Paint()
            ..color = Color.lerp(
              const Color(0xFF5A3322),
              const Color(0xFF8A5238),
              v,
            )!,
        );
      }
      for (var r = 0; r < 4; r++) {
        for (final y in const [-1.0, 1.0]) {
          final v = _hash(r * 2 + (y > 0 ? 1 : 0), 45);
          c.drawRect(
            Rect.fromLTRB(
              y < 0 ? -82 - v * 4 : 53,
              -62 + r * 15.5 + 1,
              y < 0 ? -53 : 82 + v * 4,
              -62 + (r + 1) * 15.5,
            ),
            Paint()
              ..color = Color.lerp(
                const Color(0xFF4A2A1C),
                const Color(0xFF7C4830),
                v,
              )!,
          );
        }
      }
      c.save();
      c.clipPath(ic);
      c.drawPath(
        ic,
        Paint()
          ..shader = Gradient.linear(const Offset(0, -112), Offset.zero, const [
            Color(0xFF4A2516),
            Color(0xFFB87A4C),
          ]),
      );
      _basamak(c, 96, 118, n: 7);
      c.restore();
    default:
      break;
  }
}

/// Tavan: elle oyulmuş, dalgalı alt kenarı kandil ışığını yakalar.
void _tavan(Canvas c, double w, double h, double off, double dy) {
  double yy(double x) {
    final u = x + off;
    return h * 0.075 +
        dy +
        math.sin(u * 0.0061) * 15 +
        math.sin(u * 0.017 + 1.7) * 8 +
        math.sin(u * 0.053) * 2.4;
  }

  final p = Path()..moveTo(-10, -10);
  final edge = Path()..moveTo(-10, yy(-10));
  for (var x = -10.0; x <= w + 12; x += 12) {
    p.lineTo(x, yy(x));
    edge.lineTo(x, yy(x));
  }
  p
    ..lineTo(w + 12, -10)
    ..close();
  c.drawPath(
    p.shift(const Offset(0, 10)),
    Paint()..color = const Color(0x40000000),
  );
  c.drawPath(p, Paint()..color = const Color(0xFF110806));
  c.drawPath(
    edge,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _ember.withValues(alpha: 0.2),
  );
}

/// Zemin: tüfe vurulmuş keski izleri (sıra sıra kısa oyuklar, dünyada
/// süren), yüzeye yakın sıcak tüf rengi, üstte aşınmış taban dudağı;
/// tavan karolarının alt kenarı közün ışığını alır.
void paintDerinkuyuTile(
  Canvas c,
  Level lv,
  int col,
  int row,
  double x,
  double y,
) {
  const t = kTile;
  var depth = 0;
  while (depth < 3 && row - depth - 1 >= 0 && lv.solid(col, row - depth - 1)) {
    depth++;
  }
  var below = 0;
  while (below < 3 &&
      row + below + 1 < lv.height &&
      lv.solid(col, row + below + 1)) {
    below++;
  }
  final near = math.min(depth, below);
  final top = row > 0 && !lv.solid(col, row - 1);
  final bottom = row + 1 < lv.height && !lv.solid(col, row + 1);
  final left = !lv.solid(col - 1, row);
  final right = !lv.solid(col + 1, row);
  final tile = Rect.fromLTWH(x, y, t, t);
  if (near < 3) {
    final a = 1 - near / 3;
    c.save();
    c.clipRect(tile);
    c.drawRect(
      tile,
      Paint()..color = const Color(0xFF2A160E).withValues(alpha: 0.65 * a),
    );
    // Kazma izleri: elle oyulmuş tüf, dünyada süren desen.
    c.drawRect(
      tile,
      Paint()
        ..filterQuality = FilterQuality.low
        ..color = Color.fromRGBO(0, 0, 0, a)
        ..shader = _desen(0, 0),
    );
    c.restore();
  }
  if (left) {
    c.drawLine(
      Offset(x + 0.7, y + (top ? 5 : 0)),
      Offset(x + 0.7, y + t),
      Paint()
        ..color = _ember.withValues(alpha: 0.16)
        ..strokeWidth = 1.1,
    );
  }
  if (bottom) {
    // Tavan elle oyulmuştur: alt kenarı girintili çıkıntılı, dünyada süren.
    double yy(double wx) =>
        y +
        t +
        1.5 +
        math.sin(wx * 0.047) * 2.2 +
        math.sin(wx * 0.131 + 1) * 1.6 +
        math.sin(wx * 0.31) * 0.8;
    final kaba = Path()..moveTo(x - 0.5, y + t - 3);
    final kenar = Path()..moveTo(x - 0.5, yy(x));
    for (var wx = x; wx <= x + t; wx += 4) {
      kaba.lineTo(wx, yy(wx));
      kenar.lineTo(wx, yy(wx));
    }
    kaba
      ..lineTo(x + t + 0.5, y + t - 3)
      ..close();
    c.drawPath(kaba, Paint()..color = const Color(0xFF180C08));
    c.drawPath(
      kenar,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _ember.withValues(alpha: 0.24),
    );
  }
  if (bottom) {
    // Oyuğun köşesi yuvarlaktır: tavan duvara kıvrılarak iner.
    for (final side in const [-1, 1]) {
      if (!lv.solid(col + side, row + 1)) continue;
      const q = 19.0;
      final ex = side < 0 ? x : x + t;
      c.drawPath(
        Path()
          ..moveTo(ex, y + t - 1)
          ..lineTo(ex - side * q, y + t - 1)
          ..quadraticBezierTo(ex, y + t, ex, y + t + q)
          ..close(),
        Paint()..color = const Color(0xFF180C08),
      );
    }
  }
  if (!top) return;
  // Aşınmış taban dudağı: ayak basa basa yuvarlanmış açık tüf.
  double lower(double wx) =>
      y + 4 + math.sin(wx * 0.21) * 1.0 + math.sin(wx * 0.08 + 1) * 0.9;
  double upper(double wx) => y - 0.8 - math.max(0, math.sin(wx * 0.06)) * 1.2;
  final x0 = left ? x - 1 : x - 0.5;
  final x1 = right ? x + t + 1 : x + t + 0.5;
  final lip = Path()..moveTo(x0, upper(x0));
  for (var wx = x0; wx <= x1; wx += 2) {
    lip.lineTo(wx, upper(wx));
  }
  lip.lineTo(x1, upper(x1));
  if (right) lip.quadraticBezierTo(x1 + 1, y + 2, x1 - 1, y + 5);
  for (var wx = x1 - 1; wx >= x0; wx -= 2) {
    lip.lineTo(wx, lower(wx));
  }
  if (left) lip.quadraticBezierTo(x0 - 1, y + 2, x0, upper(x0));
  lip.close();
  c.drawPath(lip, Paint()..color = const Color(0xFF4A2A1C));
  final rim = Path()..moveTo(x0, upper(x0));
  for (var wx = x0; wx <= x1; wx += 2) {
    rim.lineTo(wx, upper(wx));
  }
  c.drawPath(
    rim,
    Paint()
      ..color = _ember.withValues(alpha: 0.42)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke,
  );
}

/// Kazma izi deseni: derin, kısa, birbirine benzemeyen oyuklar; her izin bir
/// yanı gölgede, bir yanı ışıkta. Kenarları birbirini tutar (döşenir).
const _boy = 224;
Image? _kazma;
Image _kazmaResmi() => _kazma ??= () {
  final rec = PictureRecorder();
  final c = Canvas(rec);
  final dark = Paint()
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  for (var i = 0; i < 300; i++) {
    final x = _hash(i, 101) * _boy;
    final y = _hash(i, 102) * _boy;
    final a = 1.15 + (_hash(i, 103) - 0.5) * 0.9;
    final len = 5 + _hash(i, 104) * 11;
    final d = Offset(math.cos(a), math.sin(a)) * len;
    final kalin = 1.4 + _hash(i, 105) * 2.4;
    for (final ox in const [-_boy, 0, _boy]) {
      for (final oy in const [-_boy, 0, _boy]) {
        final o = Offset(x + ox, y + oy);
        if (o.dx < -24 || o.dy < -24 || o.dx > _boy + 24 || o.dy > _boy + 24) {
          continue;
        }
        c.drawLine(
          o,
          o + d,
          dark
            ..strokeWidth = kalin
            ..color = const Color(0x3A080302),
        );
        c.drawLine(
          o + Offset(kalin * 0.7, 0),
          o + d + Offset(kalin * 0.7, 0),
          dark
            ..strokeWidth = 0.9
            ..color = const Color(0x1EFFB070),
        );
      }
    }
  }
  return rec.endRecording().toImageSync(_boy, _boy);
}();

ImageShader _desen(double x, double y) => ImageShader(
  _kazmaResmi(),
  TileMode.repeated,
  TileMode.repeated,
  Float64List.fromList([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x, y, 0, 1]),
);

/// Tırmanılan yer: kuyunun duvarına oyulmuş el ayak oyukları, önünde ip.
void paintDerinkuyuIp(Canvas c, double x, double y, int row) {
  for (var i = 0; i < 2; i++) {
    final side = (row * 2 + i).isEven ? -1.0 : 1.0;
    final o = Offset(x + kTile / 2 + side * 8, y + 8 + i * 16);
    final r = Rect.fromCenter(center: o, width: 11, height: 7);
    c.drawOval(r, Paint()..color = const Color(0xFF0B0504));
    c.drawArc(
      r,
      0.3,
      2.5,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = _ember.withValues(alpha: 0.4),
    );
  }
  final cx = x + kTile / 2;
  c.drawLine(
    Offset(cx, y),
    Offset(cx, y + kTile),
    Paint()
      ..strokeWidth = 3.6
      ..color = const Color(0xFF2A170D),
  );
  final kat = Paint()
    ..strokeWidth = 1.2
    ..color = const Color(0xFFA06C42).withValues(alpha: 0.8);
  for (var k = 0.0; k < kTile; k += 4) {
    c.drawLine(Offset(cx - 1.6, y + k + 2.6), Offset(cx + 1.6, y + k), kat);
  }
}

/// Tüf ayak: oda oyulurken tavanı taşısın diye bırakılmış kaya; tavana ve
/// tabana doğru yayılır, yüzü kazma izli. Ardına saklanılır.
void paintTufAyak(Canvas c, double cx, double top, double alt, int tohum) {
  final h = alt - top;
  final p = Path()..moveTo(cx - 30, top - 2);
  const n = 10;
  double en(double k) => 13 + 17 * math.pow((2 * k - 1).abs(), 3.4).toDouble();
  for (var i = 1; i <= n; i++) {
    final k = i / n;
    p.lineTo(cx - en(k) - _hash(tohum + i, 120) * 2.6, top + h * k);
  }
  for (var i = n; i >= 0; i--) {
    final k = i / n;
    p.lineTo(cx + en(k) + _hash(tohum + i, 121) * 2.6, top + h * k);
  }
  p.close();
  c.drawPath(
    p,
    Paint()
      ..shader = Gradient.linear(
        Offset(cx - 24, 0),
        Offset(cx + 24, 0),
        const [Color(0xFF4E2C1D), Color(0xFF2C170F), Color(0xFF120906)],
        const [0, 0.45, 1],
      ),
  );
  c.save();
  c.clipPath(p);
  c.drawRect(
    Rect.fromLTRB(cx - 34, top, cx + 34, alt),
    Paint()
      ..filterQuality = FilterQuality.low
      ..shader = _desen(0, 0),
  );
  c.restore();
  c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _ember.withValues(alpha: 0.28),
  );
}
