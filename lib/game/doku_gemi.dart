// Nuh'un Gemisi: her ambarın kendi işi ve yüzü var; güverte tufanın
// göğüne ve denizine açılır. Ambarların lombozları deliktir: ardında aynı
// deniz görünür. Güvertede yol aldıkça fırtına diner, sonunda sudan bir
// dağın doruğu çıkar (güvercinin haberi).
//
// Duvarda yürüyen gölgeler hikâyeyi izler: eşini yitirenler tek başına
// dolaşır; Sâye bir türü kavuşturunca o tür çift yürür.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'ark_animals.dart';
import 'audio.dart';
import 'baski.dart';
import 'golge_game.dart';
import 'level.dart';
import 'palette.dart';
import 'puzzles.dart';

double _hash(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

double _yumusak(double a, double b, double x) {
  final k = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

Paint _cizgi(Color c, double w, [double a = 1]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = w
  ..color = c.withValues(alpha: a);

const _kara = Color(0xFF120A06);
const _kalasK = Color(0xFF44290F);
const _kalasA = Color(0xFF70451F);
const _isik = Color(0xFFB07A48);
const _saman = Color(0xFFA07A3C);

/// Geminin yalpası: denizin ufku, kandiller, asılı ağlar birlikte eğilir.
double gemiYalpa(double t) => math.sin(t * 2 * math.pi / 7) * 0.05;

/// Güvertenin ilk sütunu (haritada kuyunun ağzı).
const int gemiGuverte = 354;

/// Güvertede yolun payı: fırtına bununla diner.
double gemiDinis(double x) =>
    _yumusak(500 * kTile.toDouble(), 636 * kTile.toDouble(), x);

// ------------------------------------------------------- Tufan göğü

/// Tufanın göğü ve denizi, ekran koordinatında. [ufuk] deniz çizgisi,
/// [dinis] 0 fırtına, 1 dingin şafak; [simsek] çakan ışık.
void paintTufan(
  Canvas c,
  double w,
  double h,
  double camX,
  double ufuk,
  double t,
  double dinis,
  double simsek,
) {
  Color ara(int f, int s) => Color.lerp(
    Color.lerp(Color(f), Color(s), dinis),
    const Color(0xFFB8C8E8),
    simsek * 0.45,
  )!;
  final gok = Rect.fromLTWH(0, 0, w, h);
  c.drawRect(
    gok,
    Paint()
      ..shader = Gradient.linear(
        Offset.zero,
        Offset(0, ufuk),
        [
          ara(0xFF0A101E, 0xFF161C38),
          ara(0xFF1C2C46, 0xFF463E5C),
          ara(0xFF5A7090, 0xFFD08A58),
        ],
        const [0, 0.55, 1],
      ),
  );
  // Dinince yıldızlar ve ufkun altından gelen ışık.
  if (dinis > 0.05) {
    for (var i = 0; i < 40; i++) {
      c.drawCircle(
        Offset(_hash(i, 1) * w, _hash(i, 2) * ufuk * 0.6),
        0.6 + _hash(i, 3),
        Paint()
          ..color = const Color(0xFFFFF0D8).withValues(
            alpha: dinis * (0.25 + 0.2 * math.sin(t * (1 + _hash(i, 4)) + i)),
          ),
      );
    }
    final o = Offset(w * 0.66, ufuk + 10);
    c.drawCircle(
      o,
      h * 0.5,
      Paint()
        ..shader = Gradient.radial(o, h * 0.5, [
          const Color(0xFFFFC890).withValues(alpha: 0.55 * dinis),
          const Color(0x00FFC890),
        ]),
    );
  }
  // Bulutların ardında boğulan ay.
  final ay = Offset(w * 0.24, ufuk * 0.42);
  c
    ..drawCircle(
      ay,
      h * 0.26,
      Paint()
        ..shader = Gradient.radial(ay, h * 0.26, [
          const Color(0xFFB8CCEC).withValues(alpha: 0.34),
          const Color(0x00B8CCEC),
        ]),
    )
    ..drawCircle(
      ay,
      h * 0.042,
      Paint()
        ..color = const Color(0xFFC8D4E4)
            .withValues(alpha: 0.75 * (1 - 0.6 * dinis)),
    );
  // Kat kat kara bulut: her katın karnı ayrı, tepesi kabarık.
  for (var k = 0; k < 3; k++) {
    final y = ufuk * (0.2 + k * 0.2);
    final kay = camX * (0.03 + k * 0.03) + t * (6 + k * 5);
    final aralik = 190.0 + k * 40;
    final yol = Path()..moveTo(-40, -20);
    final ust = <Offset>[];
    for (
      var i = (kay / aralik).floor() - 1;
      i * aralik - kay < w + aralik;
      i++
    ) {
      final x = i * aralik - kay;
      ust.add(Offset(x, y + (_hash(i, 7 + k) - 0.5) * 60));
    }
    yol.lineTo(ust.first.dx, ust.first.dy);
    for (var i = 1; i < ust.length; i++) {
      final a = ust[i - 1], b = ust[i];
      final m = (a.dx + b.dx) / 2;
      yol.cubicTo(
        a.dx + aralik * 0.1,
        a.dy + 46,
        m,
        a.dy + 54,
        m,
        (a.dy + b.dy) / 2 + 26,
      );
      yol.cubicTo(
        m + 8,
        b.dy + 58,
        b.dx - aralik * 0.12,
        b.dy + 44,
        b.dx,
        b.dy,
      );
    }
    yol
      ..lineTo(w + 200, -20)
      ..close();
    final renk = Color.lerp(
      Color.lerp(const Color(0xFF0C1426), const Color(0xFF2A3A58), k / 2.6),
      const Color(0xFFC0D0F0),
      simsek * (0.12 + 0.12 * k),
    )!;
    final a = (0.8 - k * 0.12) * (1 - 0.86 * dinis);
    c
      ..drawPath(yol, Paint()..color = renk.withValues(alpha: a))
      ..drawPath(
        yol,
        _cizgi(
          const Color(0xFF9CB0D4),
          1.4,
          (0.34 + 0.5 * simsek) * (1 - 0.8 * dinis),
        ),
      );
  }
  // Sudan çıkan ilk doruk.
  if (dinis > 0.02) {
    final x = w * 0.72 - (camX - 636 * kTile) * 0.05;
    final b = h * 0.2 * dinis;
    Path dag(double en, double boy, double dx) => Path()
      ..moveTo(x + dx - en, ufuk + 8)
      ..quadraticBezierTo(
        x + dx - en * 0.4,
        ufuk - boy * 0.5,
        x + dx - en * 0.12,
        ufuk - boy,
      )
      ..quadraticBezierTo(
        x + dx,
        ufuk - boy * 1.06,
        x + dx + en * 0.12,
        ufuk - boy * 0.97,
      )
      ..quadraticBezierTo(
        x + dx + en * 0.45,
        ufuk - boy * 0.42,
        x + dx + en,
        ufuk + 8,
      )
      ..close();
    c
      ..drawPath(
        dag(h * 0.13, b * 0.5, h * 0.2),
        Paint()..color = const Color(0xFF3A2C40).withValues(alpha: dinis),
      )
      ..drawPath(
        dag(h * 0.26, b, 0),
        Paint()..color = const Color(0xFF2A2036).withValues(alpha: dinis),
      );
    c.save();
    c.clipPath(dag(h * 0.26, b, 0));
    final kar = Path()..moveTo(x - h * 0.2, ufuk - b * 1.2);
    for (var i = 0; i <= 8; i++) {
      kar.lineTo(
        x - h * 0.1 + i * h * 0.026,
        ufuk - b * (i.isEven ? 0.7 : 0.8),
      );
    }
    kar.lineTo(x + h * 0.2, ufuk - b * 1.2);
    c
      ..drawPath(
        kar..close(),
        Paint()..color = const Color(0xFFE8C8B0).withValues(alpha: 0.7 * dinis),
      )
      ..restore();
  }
  // Deniz: ufuk yalpayla eğilir; tepeleri sivri, kat kat dalgalar.
  c.save();
  c.translate(w / 2, ufuk);
  c.rotate(gemiYalpa(t) * (1 - 0.7 * dinis));
  final yari = w * 0.62;
  for (var k = 0; k < 5; k++) {
    final kd = k / 4;
    final y = kd * kd * h * 0.34 + kd * 26;
    final boy = (16 + 58 * kd) * (1 - 0.78 * dinis);
    final en = 110 + 190 * kd;
    final kay =
        camX * (0.04 + 0.16 * kd) + t * (16 + 34 * kd) * (k.isEven ? 1 : -0.7);
    double su(double x) {
      final u = ((x + kay) / en) % 1;
      final v = 1 - (2 * u - 1).abs();
      // Sivri tepe, yayvan çukur.
      return y - boy * v * v - math.sin((x + kay) * 0.013 + k) * boy * 0.3;
    }

    final yol = Path()..moveTo(-yari, h);
    final tepe = Path()..moveTo(-yari, su(-yari));
    for (var x = -yari; x <= yari; x += 9) {
      yol.lineTo(x, su(x));
      tepe.lineTo(x, su(x));
    }
    yol
      ..lineTo(yari, h)
      ..close();
    final renk = Color.lerp(
      Color.lerp(const Color(0xFF3C5270), const Color(0xFF121C30), kd),
      Color.lerp(const Color(0xFF8A6058), const Color(0xFF221C30), kd),
      dinis,
    )!;
    c
      ..drawPath(
        yol,
        Paint()
          ..color = Color.lerp(renk, const Color(0xFF90A6C8), simsek * 0.35)!,
      )
      ..drawPath(
        tepe,
        _cizgi(
          Color.lerp(const Color(0xFF9CB2D0), const Color(0xFFFFD0A0), dinis)!,
          1 + kd * 0.8,
          0.5 + 0.2 * kd + 0.25 * simsek,
        ),
      );
    // Dalganın karnında gölge oyunu tasvirindeki gibi oyma çizgiler.
    if (k > 0) {
      for (var i = ((-yari + kay) / en).floor(); i * en - kay < yari; i++) {
        final x = (i + 0.5) * en - kay;
        for (var j = 1; j < 3; j++) {
          c.drawArc(
            Rect.fromCenter(
              center: Offset(x, su(x) + boy * (0.5 + j * 0.42)),
              width: en * (0.2 + j * 0.13),
              height: boy * 0.9,
            ),
            math.pi * 1.15,
            math.pi * 0.7,
            false,
            _cizgi(const Color(0xFF9CB2D0), 1.2, 0.24 + 0.1 * simsek),
          );
        }
      }
    }
  }
  c.restore();
}

// ------------------------------------------------------------ Ambarlar

/// Kalas duvar: sıra sıra, her tahta kendi tonunda.
void _kalaslar(Canvas c, double w, double boy, int tohum, {double koyu = 0}) {
  const sira = 28.0;
  for (var y = 0.0, r = 0; y < boy; y += sira, r++) {
    var x = -_hash(r + tohum, 2) * 90;
    var i = 0;
    while (x < w) {
      final len = 84.0 + _hash(r * 13 + i + tohum, 3) * 96;
      final k = _hash(r * 7 + i * 3 + tohum, 4);
      final ton = Color.lerp(Color.lerp(_kalasK, _kalasA, k), _kara, koyu)!;
      final b = Rect.fromLTRB(x, -y - sira, x + len, -y);
      c
        ..drawRect(b, Paint()..color = ton)
        ..drawLine(b.topRight, b.bottomRight, _cizgi(_kara, 1.4, 0.8));
      for (var g = 0; g < 2; g++) {
        final gy = b.top + 8 + g * 9 + _hash(r + i, g) * 3;
        c.drawPath(
          Path()
            ..moveTo(x + 4, gy)
            ..quadraticBezierTo(
              x + len * 0.5,
              gy + (k - 0.5) * 7,
              x + len - 5,
              gy + 1,
            ),
          _cizgi(_kara, 0.8, 0.45),
        );
      }
      c
        ..drawCircle(Offset(x + 5, b.top + 8), 1.2, Paint()..color = _kara)
        ..drawCircle(Offset(x + 5, b.bottom - 8), 1.2, Paint()..color = _kara);
      x += len;
      i++;
    }
    c
      ..drawRect(
        Rect.fromLTRB(0, -y - 3, w, -y),
        Paint()..color = _kara.withValues(alpha: 0.75),
      )
      ..drawLine(
        Offset(0, -y - sira + 0.6),
        Offset(w, -y - sira + 0.6),
        _cizgi(_isik, 1, 0.28),
      );
  }
}

/// Posta: tabandan tavana içe kıvrılan kaburga; çiftler balina kaburgası gibi.
void _posta(Canvas c, double x, double boy, {double s = 1}) {
  final p = Path()
    ..moveTo(x - 12 * s, 2)
    ..quadraticBezierTo(x - 24 * s, -boy * 0.5, x - 5 * s, -boy + 26)
    ..quadraticBezierTo(x - 14 * s, -boy + 8, x - 44 * s, -boy)
    ..lineTo(x + 48 * s, -boy)
    ..quadraticBezierTo(x + 20 * s, -boy + 8, x + 11 * s, -boy + 30)
    ..quadraticBezierTo(x + 1 * s, -boy * 0.5, x + 12 * s, 2)
    ..close();
  c
    ..drawPath(
      p.shift(const Offset(-5, 3)),
      Paint()..color = const Color(0x60000000),
    )
    ..drawPath(p, Paint()..color = const Color(0xFF1C110A))
    ..drawPath(
      Path()
        ..moveTo(x + 12 * s, 0)
        ..quadraticBezierTo(x + 1 * s, -boy * 0.5, x + 11 * s, -boy + 30),
      _cizgi(_isik, 1.6, 0.55),
    );
  for (var y = -24.0; y > -boy + 30; y -= 46) {
    c.drawCircle(
      Offset(x - 5 * s, y),
      2,
      Paint()..color = const Color(0xFF4A3018),
    );
  }
}

/// Lomboz: duvarda gerçek bir delik; ardında tufanın denizi.
void _lomboz(Canvas c, Offset o, double r) {
  c
    ..drawCircle(o, r + 8, Paint()..color = _kara)
    ..drawCircle(o, r + 5, _cizgi(const Color(0xFF6A4226), 3))
    ..drawCircle(o, r, Paint()..blendMode = BlendMode.clear);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4 + 0.2;
    c.drawCircle(
      o + Offset(math.cos(a), math.sin(a)) * (r + 5),
      1.6,
      Paint()..color = const Color(0xFFB08A50),
    );
  }
  c
    ..drawArc(
      Rect.fromCircle(center: o, radius: r + 7),
      0.2,
      2,
      false,
      _cizgi(_isik, 1.4, 0.6),
    )
    ..drawLine(o.translate(-r, 0), o.translate(r, 0), _cizgi(_kara, 3))
    ..drawLine(o.translate(0, -r), o.translate(0, r), _cizgi(_kara, 3));
}

/// Karşılıklı duran iki hayvan: Selçuklu taşındaki gibi oyma madalyon.
void _cift(Canvas c, Offset o, String tur, double s, {double a = 1}) {
  final kutu = ArkAnimal.of(tur).silhouette.getBounds();
  final olcek = s * 62 / math.max(kutu.width, kutu.height);
  final cerceve = RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: o.translate(0, -26 * s),
      width: 156 * s,
      height: 78 * s,
    ),
    Radius.circular(8 * s),
  );
  c
    ..drawRRect(cerceve, Paint()..color = _kara.withValues(alpha: 0.5 * a))
    ..drawRRect(cerceve.deflate(3), _cizgi(_isik, 1.4, 0.55 * a));
  for (final d in const [-1.0, 1.0]) {
    c
      ..save()
      ..translate(o.dx + d * 38 * s, o.dy + 4 * s)
      ..scale(-d * olcek, olcek)
      ..translate(-kutu.center.dx, -kutu.bottom);
    final p = ArkAnimal.of(tur);
    c
      ..drawPath(
        p.silhouette,
        Paint()..color = const Color(0xFF6E4726).withValues(alpha: a),
      )
      ..drawPath(
        p.silhouette,
        _cizgi(const Color(0xFFD09A5C), 1.6 / olcek * 0.8, 0.7 * a),
      );
    for (final (y, k) in p.strokes) {
      if (k > 0) c.drawPath(y, _cizgi(const Color(0xFFB88450), k, a));
    }
    c.restore();
  }
  // Aralarında hayat ağacı.
  c.drawLine(
    o.translate(0, 4 * s),
    o.translate(0, -54 * s),
    _cizgi(const Color(0xFFD09A5C), 1.8, 0.7 * a),
  );
  for (var i = 0; i < 4; i++) {
    for (final d in const [-1.0, 1.0]) {
      final y = o.dy - (12 + i * 11) * s;
      c.drawPath(
        Path()
          ..moveTo(o.dx, y)
          ..quadraticBezierTo(
            o.dx + d * 8 * s,
            y - 1 * s,
            o.dx + d * 9 * s,
            y - 9 * s,
          ),
        _cizgi(const Color(0xFFD09A5C), 1.5, 0.7 * a),
      );
    }
  }
}

void _samanlar(Canvas c, double x, double en, double boy, int tohum) {
  final p = Path()
    ..moveTo(x - en / 2, 0)
    ..quadraticBezierTo(x - en * 0.3, -boy * 1.1, x, -boy)
    ..quadraticBezierTo(x + en * 0.34, -boy * 0.9, x + en / 2, 0)
    ..close();
  c.drawPath(p, Paint()..color = const Color(0xFF4A3418));
  for (var i = 0; i < 34; i++) {
    final u = _hash(tohum + i, 5) * 2 - 1;
    final y = -boy * (1 - u * u) * (0.25 + 0.8 * _hash(tohum + i, 6));
    final a = (_hash(tohum + i, 7) - 0.5) * 2.4;
    c.drawLine(
      Offset(x + u * en * 0.46, y),
      Offset(
        x + u * en * 0.46 + math.cos(a) * 15,
        y - math.sin(a).abs() * 8 + 3,
      ),
      _cizgi(_saman, 1.2, 0.25 + 0.4 * _hash(tohum + i, 8)),
    );
  }
}

/// Ahır bölmesi: alçak tahta çit.
void _cit(Canvas c, double x0, double x1) {
  for (var x = x0; x <= x1; x += (x1 - x0) / 3) {
    c.drawRect(
      Rect.fromLTRB(x - 4, -62, x + 4, 0),
      Paint()..color = const Color(0xFF22150C),
    );
    c.drawLine(
      Offset(x + 3.4, -62),
      Offset(x + 3.4, 0),
      _cizgi(_isik, 1, 0.45),
    );
  }
  for (final y in const [-52.0, -30.0]) {
    c
      ..drawRect(
        Rect.fromLTRB(x0, y - 4, x1, y + 4),
        Paint()..color = const Color(0xFF2E1D10),
      )
      ..drawLine(Offset(x0, y - 4), Offset(x1, y - 4), _cizgi(_isik, 1, 0.5));
  }
}

void _fici(Canvas c, Offset o, double s, {bool yatik = false}) {
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..scale(s);
  if (yatik) {
    c
      ..drawCircle(
        const Offset(0, -17),
        17,
        Paint()..color = const Color(0xFF2E1C0F),
      )
      ..drawCircle(
        const Offset(0, -17),
        14,
        _cizgi(const Color(0xFF6A4628), 2, 0.7),
      )
      ..drawCircle(const Offset(0, -17), 3, Paint()..color = _kara);
    for (final x in const [-7.0, 0.0, 7.0]) {
      c.drawLine(Offset(x, -29), Offset(x, -5), _cizgi(_kara, 1, 0.6));
    }
  } else {
    final p = Path()
      ..moveTo(-13, 0)
      ..quadraticBezierTo(-19, -20, -13, -40)
      ..lineTo(13, -40)
      ..quadraticBezierTo(19, -20, 13, 0)
      ..close();
    c..drawPath(
      p,
      Paint()
        ..shader = Gradient.linear(
          const Offset(-18, 0),
          const Offset(18, 0),
          const [Color(0xFF1C110A), Color(0xFF5A3A20), Color(0xFF2A1A0E)],
          const [0, 0.65, 1],
        ),
    );
    for (final y in const [-34.0, -7.0]) {
      c.drawLine(Offset(-15, y), Offset(15, y), _cizgi(_kara, 3));
    }
  }
  c.restore();
}

const double _en = 256;
const double _boy = 224;

/// Ambarın bir gözü. [oda] 0 aslanlar, 1 eşini bekleyenler, 2 kandiller,
/// 3 delikli, 4 yalpalayan. (0, 0) sol alt köşe.
void _ambar(Canvas c, int oda, int i) {
  const w = _en;
  _kalaslar(
    c,
    w,
    _boy,
    oda * 40 + i * 9,
    koyu: oda == 2 ? 0.34 : (oda == 3 ? 0.22 : 0),
  );
  final tek = i.isOdd;
  switch (oda) {
    case 0:
      if (tek) {
        _lomboz(c, const Offset(w / 2, -138), 26);
      } else {
        _cift(c, const Offset(w / 2, -116), 'lion', 1);
      }
      _samanlar(c, tek ? 74 : 178, 96, 34, 3 + i);
      _cit(c, 34, w - 34);
      if (!tek) {
        // Zincir ve halka.
        c.drawArc(
          const Rect.fromLTRB(196, -96, 226, -66),
          0,
          math.pi * 2,
          false,
          _cizgi(const Color(0xFF6A5A4C), 3),
        );
      }
    case 1:
      // Yan yana iki niş: biri dolu, biri boş. Gemiye her canlı eşiyle bindi.
      if (tek) {
        _cift(
          c,
          const Offset(w / 2, -118),
          i % 4 == 1 ? 'elephant' : 'giraffe',
          1.05,
        );
      } else {
        _lomboz(c, const Offset(w / 2, -150), 22);
      }
      for (final (x, dolu) in const [(82.0, true), (174.0, false)]) {
        final n = Path()
          ..moveTo(x - 32, 0)
          ..lineTo(x - 32, -48)
          ..quadraticBezierTo(x - 30, -78, x, -84)
          ..quadraticBezierTo(x + 30, -78, x + 32, -48)
          ..lineTo(x + 32, 0)
          ..close();
        c
          ..drawPath(n, Paint()..color = _kara.withValues(alpha: 0.72))
          ..drawPath(n, _cizgi(const Color(0xFF6A4226), 3))
          ..drawPath(n, _cizgi(_isik, 1, 0.5));
        c
          ..save()
          ..clipPath(n);
        if (dolu) {
          _samanlar(c, x, 60, 22, 20 + i);
          final o = Offset(x, -30);
          c.drawCircle(
            o,
            44,
            Paint()
              ..shader = Gradient.radial(o, 44, const [
                Color(0x50FFB46A),
                Color(0x00FFB46A),
              ]),
          );
        }
        c.restore();
      }
    case 2:
      // Kandiller sökülmüş: boş çengeller, isli daireler, kırık camlar.
      for (var k = 0; k < 4; k++) {
        final x = 40.0 + k * 58;
        final y = -118.0 - (k.isOdd ? 26 : 0);
        c
          ..drawCircle(
            Offset(x, y),
            26,
            Paint()
              ..shader = Gradient.radial(
                Offset(x, y),
                26,
                const [Color(0x66C89A60), Color(0x33A07040), Color(0x00A07040)],
                const [0, 0.6, 1],
              ),
          )
          ..drawOval(
            Rect.fromCenter(center: Offset(x, y - 34), width: 22, height: 46),
            Paint()
              ..shader = Gradient.radial(Offset(x, y - 34), 26, const [
                Color(0xAA060302),
                Color(0x00060302),
              ]),
          )
          ..drawPath(
            Path()
              ..moveTo(x, y - 26)
              ..lineTo(x, y - 12)
              ..arcToPoint(
                Offset(x + 9, y - 10),
                radius: const Radius.circular(5),
                clockwise: false,
              ),
            _cizgi(const Color(0xFF8A7058), 2.4),
          );
        if (_hash(i * 4 + k, 11) > 0.5) {
          // Koparılmış zincir.
          for (var j = 0; j < 3; j++) {
            c.drawOval(
              Rect.fromCenter(
                center: Offset(x + 9, y - 4 + j * 8),
                width: 4,
                height: 8,
              ),
              _cizgi(const Color(0xFF6A5A4C), 1.4),
            );
          }
        }
        // Yerde cam kırıkları.
        for (var j = 0; j < 3; j++) {
          final q = x + (_hash(k * 7 + j, 12) - 0.5) * 44;
          c.drawPath(
            Path()
              ..moveTo(q, 0)
              ..lineTo(q + 4, -7 - j * 2)
              ..lineTo(q + 8, 0)
              ..close(),
            Paint()..color = const Color(0x668AA0C0),
          );
        }
      }
      if (tek) _lomboz(c, const Offset(w / 2 + 2, -58), 18);
    case 3:
      // Su yemiş kalaslar: tortu çizgisi, yosun, yamalar.
      c.drawRect(
        const Rect.fromLTRB(0, -92, w, 0),
        Paint()
          ..shader = Gradient.linear(const Offset(0, -92), Offset.zero, const [
            Color(0x401E3440),
            Color(0xB00C1A24),
          ]),
      );
      final su = Path()..moveTo(0, -92);
      for (var x = 0.0; x <= w; x += 16) {
        su.lineTo(x, -92 + math.sin(x * math.pi / 32) * 2.4);
      }
      c.drawPath(su, _cizgi(const Color(0xFF8AA8B0), 1.8, 0.5));
      for (var k = 0; k < 16; k++) {
        final x = _hash(k + i * 17, 14) * w;
        final l = 8 + _hash(k, 15) * 22;
        c.drawPath(
          Path()
            ..moveTo(x, -90)
            ..quadraticBezierTo(x + 4, -90 + l * 0.6, x - 2, -90 + l),
          _cizgi(const Color(0xFF3E6A58), 2.4, 0.7),
        );
      }
      // Çapraz çakılmış yamalar.
      final o = Offset(tek ? 84 : 172, -134);
      for (final a in const [0.32, -0.38]) {
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(a)
          ..drawRect(
            const Rect.fromLTRB(-52, -9, 52, 9),
            Paint()..color = const Color(0xFF6A4628),
          )
          ..drawLine(
            const Offset(-52, -9),
            const Offset(52, -9),
            _cizgi(_isik, 1.2, 0.7),
          );
        for (final x in const [-44.0, 44.0]) {
          c.drawCircle(Offset(x, 0), 2, Paint()..color = _kara);
        }
        c.restore();
      }
      _lomboz(c, Offset(tek ? 194 : 66, -136), 22);
    default:
      // Yük ambarı: raflarda bağlı fıçılar, çuvallar, halatlar.
      c
        ..drawRect(
          const Rect.fromLTRB(20, -92, w - 20, -84),
          Paint()..color = const Color(0xFF22150C),
        )
        ..drawLine(
          const Offset(20, -92),
          const Offset(w - 20, -92),
          _cizgi(_isik, 1.2, 0.6),
        );
      for (var k = 0; k < 5; k++) {
        if (_hash(k + i * 5, 16) < 0.24) continue;
        _fici(
          c,
          Offset(44.0 + k * 42, -92),
          0.9,
          yatik: _hash(k + i * 5, 17) > 0.55,
        );
      }
      c.drawPath(
        Path()
          ..moveTo(18, -120)
          ..quadraticBezierTo(w / 2, -104, w - 18, -122),
        _cizgi(const Color(0xFF8A6A40), 2.4, 0.8),
      );
      for (var k = 0; k < 3; k++) {
        final x = 50.0 + k * 74 + _hash(k + i, 18) * 14;
        final p = Path()
          ..moveTo(x - 24, 0)
          ..quadraticBezierTo(x - 30, -34, x - 7, -40)
          ..lineTo(x - 10, -50)
          ..lineTo(x + 10, -50)
          ..lineTo(x + 7, -40)
          ..quadraticBezierTo(x + 30, -34, x + 24, 0)
          ..close();
        c
          ..drawPath(p, Paint()..color = const Color(0xFF3E2C1A))
          ..drawPath(p, _cizgi(_isik, 1, 0.35))
          ..drawLine(
            Offset(x - 8, -41),
            Offset(x + 8, -41),
            _cizgi(const Color(0xFF8A6A40), 2),
          );
      }
      if (tek) _lomboz(c, const Offset(w / 2, -172), 20);
  }
  // Tavanın ve tabanın loşluğu.
  c
    ..drawRect(
      const Rect.fromLTRB(0, -_boy, w, -_boy + 64),
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = Gradient.linear(
          const Offset(0, -_boy),
          const Offset(0, -_boy + 64),
          const [Color(0xD0080402), Color(0x00080402)],
        ),
    )
    ..drawRect(
      const Rect.fromLTRB(0, -26, w, 0),
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = Gradient.linear(const Offset(0, -26), Offset.zero, const [
          Color(0x00080402),
          Color(0x90080402),
        ]),
    );
  _posta(c, 0, _boy);
  _posta(c, w, _boy);
  c.drawRect(
    const Rect.fromLTRB(0, -_boy, w, -_boy + 9),
    Paint()..color = _kara,
  );
}

const double _kuyuBoy = 736;

/// Kuyu: güverteye kadar yükselen gövde; dev kaburgalar, ip merdivenler.
void _kuyu(Canvas c, int i) {
  const w = 288.0;
  _kalaslar(c, w, _kuyuBoy, 300 + i * 11);
  for (final (y, x) in const [
    (-150.0, 96.0),
    (-370.0, 196.0),
    (-590.0, 100.0),
  ]) {
    if ((i + (y ~/ 100)).isEven) _lomboz(c, Offset(x, y), 28);
  }
  if (i.isOdd) {
    _cift(c, const Offset(w / 2, -240), 'deer', 1.15);
    _cift(c, const Offset(w / 2, -470), 'horse', 1.15);
  }
  for (final y in const [-200.0, -420.0, -640.0]) {
    c
      ..drawRect(
        Rect.fromLTRB(0, y, w, y + 13),
        Paint()..color = const Color(0xFF1C110A),
      )
      ..drawLine(Offset(0, y), Offset(w, y), _cizgi(_isik, 1.4, 0.5));
  }
  c.drawRect(
    const Rect.fromLTRB(0, -_kuyuBoy, w, 0),
    Paint()
      ..blendMode = BlendMode.srcATop
      ..shader = Gradient.linear(
        const Offset(0, -_kuyuBoy),
        Offset.zero,
        const [Color(0x30101A2C), Color(0x00000000), Color(0x90080402)],
        const [0, 0.4, 1],
      ),
  );
  _posta(c, 0, _kuyuBoy, s: 1.5);
  _posta(c, w, _kuyuBoy, s: 1.5);
}

/// Küpeşte: güvertenin kıyısındaki korkuluk ve direğe çıkan çarmıklar.
void _kupeste(Canvas c, int i) {
  const w = 320.0;
  final koyu = Paint()..color = const Color(0xFF1A100A);
  for (var x = 0.0; x <= w; x += 40) {
    final p = Path()
      ..moveTo(x - 4, 0)
      ..quadraticBezierTo(x - 9, -20, x - 3, -28)
      ..quadraticBezierTo(x - 7, -34, x - 3, -42)
      ..lineTo(x + 3, -42)
      ..quadraticBezierTo(x + 7, -34, x + 3, -28)
      ..quadraticBezierTo(x + 9, -20, x + 4, 0)
      ..close();
    c
      ..drawPath(p, koyu)
      ..drawPath(p, _cizgi(_isik, 0.9, 0.35));
  }
  c
    ..drawRect(const Rect.fromLTRB(0, -50, w, -41), koyu)
    ..drawRect(const Rect.fromLTRB(0, -8, w, 0), koyu)
    ..drawLine(
      const Offset(0, -50),
      const Offset(w, -50),
      _cizgi(_isik, 1.6, 0.6),
    );
  if (i % 3 == 1) {
    // Çarmık: yukarıda birleşen halatlar, basamakları.
    const tepe = Offset(170, -330);
    final ip = _cizgi(const Color(0xFF2A1C12), 2.6);
    for (final x in const [90.0, 130.0, 170.0, 210.0, 250.0]) {
      c.drawLine(Offset(x, -48), tepe, ip);
    }
    for (var k = 1; k < 9; k++) {
      final u = k / 10;
      final y = -48 + (tepe.dy + 48) * u;
      c.drawLine(
        Offset(90 + 80 * u, y),
        Offset(250 - 80 * u, y),
        _cizgi(const Color(0xFF2A1C12), 1.8),
      );
    }
  }
  if (i % 3 == 0) {
    // Küpeşteye bağlı halat roda ve fıçı.
    _fici(c, const Offset(236, 0), 1.05);
    for (var k = 0; k < 3; k++) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(100, -6.0 - k * 6),
          width: 46 - k * 5,
          height: 11,
        ),
        _cizgi(const Color(0xFF6A5030), 3.4),
      );
    }
  }
}

// ------------------------------------------------------------- Bileşen

/// Ambarların dizisi: (oda, ilk sütun, son sütun).
const _odalar = [
  (0, 0, 57),
  (1, 58, 107),
  (2, 108, 164),
  (3, 165, 231),
  (4, 232, 316),
];

/// Geminin içi ve küpeştesi: zeminin arkasında, tufan göğünün önünde.
class GemiMekan extends Component with HasGameReference<GolgeGame> {
  GemiMekan() : super(priority: -1);

  final _baski = <int, Baski>{};
  double _t = 0;

  /// Şimşeğin parlaklığı (0-1): gök, deniz ve yağmur onunla aydınlanır.
  double simsek = 0;
  double _bekle = 5;
  double _gok = -1;

  static const double taban = 26 * kTile + 0.0;
  static const double guverteY = 8 * kTile + 0.0;

  static bool guvertede(double x, double y) =>
      x > gemiGuverte * kTile && y < 14 * kTile;

  @override
  void update(double dt) {
    _t += dt;
    simsek = math.max(0, simsek - dt * 2.2);
    final cam = game.camera.viewfinder.position;
    final dinis = gemiDinis(cam.x);
    _bekle -= dt;
    if (_bekle <= 0) {
      _bekle = 7 + 7 * _hash((_t * 10).floor(), 1);
      if (dinis < 0.5) {
        simsek = 1;
        _gok = 0.7;
      }
    }
    if (_gok > 0) {
      _gok -= dt;
      if (_gok <= 0 && !game.cinematic) {
        GameAudio.instance.play(
          'thunder',
          volume: guvertede(cam.x, cam.y) ? 0.5 : 0.22,
        );
      }
    }
  }

  @override
  void onRemove() {
    for (final b in _baski.values) {
      b.dispose();
    }
    _baski.clear();
    super.onRemove();
  }

  /// Bir tür eşine kavuştu mu?
  bool _kavustu(AnimalKind k) {
    for (final p in game.world.children) {
      if (p is Pedestal && p.kind == k && p.matched) return true;
      if (p is ArkScale && p.solved && (p.kindA == k || p.kindB == k))
        return true;
    }
    return false;
  }

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    for (final (oda, c0, c1) in _odalar) {
      final k = Rect.fromLTRB(
        c0 * kTile.toDouble(),
        taban - _boy,
        (c1 + 1) * kTile.toDouble(),
        taban,
      );
      final cukur = Rect.fromLTRB(k.left, taban, k.right, taban + 4 * kTile);
      if (cukur.overlaps(v)) {
        // Tabandaki çukurların ardı geminin karnı: karanlık.
        canvas.drawRect(cukur, Paint()..color = const Color(0xFF0E0805));
      }
      if (!k.overlaps(v)) continue;
      canvas
        ..save()
        ..clipRect(k);
      _dizi(canvas, v, k, _en, (i) {
        final n = i % 4;
        return _baski[oda * 10 + n] ??= Baski(
          const Rect.fromLTRB(0, -_boy, _en, 0),
          (c) => _ambar(c, oda, n),
          olcek: 1.8,
        );
      });
      _golgeler(canvas, v, k);
      _asili(canvas, v, k, oda);
      canvas.restore();
    }
    final kuyu = Rect.fromLTRB(
      317 * kTile.toDouble(),
      taban - _kuyuBoy,
      gemiGuverte * kTile.toDouble(),
      taban,
    );
    if (kuyu.overlaps(v)) {
      canvas
        ..save()
        ..clipRect(kuyu);
      _dizi(canvas, v, kuyu, 288, (i) {
        final n = i % 2;
        return _baski[100 + n] ??= Baski(
          const Rect.fromLTRB(0, -_kuyuBoy, 288, 0),
          (c) => _kuyu(c, n),
          olcek: 1.5,
        );
      });
      _asili(canvas, v, kuyu, 5);
      canvas.restore();
    }
    final guverte = Rect.fromLTRB(
      gemiGuverte * kTile.toDouble(),
      guverteY - 340,
      game.level.pixelWidth.toDouble(),
      guverteY,
    );
    if (guverte.overlaps(v)) {
      _guvercin(canvas, v);
      final lv = game.level;
      for (
        var c = math.max(gemiGuverte, v.left ~/ kTile - 6);
        c < math.min(lv.width, v.right ~/ kTile + 6);
        c++
      ) {
        if (lv.cell(c, 7) == 'I') _direk(canvas, (c + 0.5) * kTile);
      }
      // Kırık güverte: çukurların ardı ambarın karanlığı, deniz değil.
      canvas.drawRect(
        Rect.fromLTRB(
          guverte.left,
          guverteY,
          guverte.right,
          guverteY + 3 * kTile,
        ),
        Paint()
          ..shader = Gradient.linear(
            const Offset(0, guverteY),
            const Offset(0, guverteY + 3 * kTile),
            const [Color(0xFF2A1A0E), Color(0xFF0A0604)],
          ),
      );
      _dizi(canvas, v, guverte, 320, (i) {
        final n = i % 3;
        return _baski[200 + n] ??= Baski(
          const Rect.fromLTRB(-10, -340, 330, 0),
          (c) => _kupeste(c, n),
          olcek: 1.6,
        );
      });
    }
  }

  /// Güverte direklerinin haritanın üstünde kalan yarısı: seren ve sarılı
  /// yelken.
  void _direk(Canvas c, double x) {
    c.drawRect(
      Rect.fromLTRB(x - 10, -330, x + 10, 2),
      Paint()
        ..shader = Gradient.linear(Offset(x - 10, 0), Offset(x + 10, 0), const [
          Color(0xFF3A2414),
          Color(0xFF0C0705),
        ]),
    );
    final egim = gemiYalpa(_t) * 0.4;
    c
      ..save()
      ..translate(x, -8)
      ..rotate(egim)
      ..drawRect(
        const Rect.fromLTRB(-150, -5, 150, 5),
        Paint()..color = const Color(0xFF1C110A),
      )
      ..drawLine(
        const Offset(-150, -5),
        const Offset(150, -5),
        _cizgi(_isik, 1.2, 0.5),
      );
    final yelken = Path()..moveTo(-140, 4);
    for (var i = 0; i < 7; i++) {
      final a = -140.0 + i * 40;
      yelken.quadraticBezierTo(
        a + 20,
        30 + 3 * math.sin(_t * 2 + i),
        a + 40,
        4,
      );
    }
    c
      ..drawPath(yelken..close(), Paint()..color = const Color(0xFF5A4C40))
      ..restore();
  }

  /// Zeytin dalıyla dönen güvercin: fırtına dinince dağdan gemiye uçar.
  void _guvercin(Canvas c, Rect v) {
    final g = _yumusak(0.35, 0.8, gemiDinis(v.center.dx));
    if (g <= 0) return;
    final u = (_t / 26) % 1;
    final o = Offset(
      v.right + 60 - u * (v.width + 120),
      guverteY - 190 - 46 * math.sin(u * math.pi) + 8 * math.sin(_t * 1.6),
    );
    // Kanat hep açık okunur: yukarıda uzun, aşağıda kısa vurur.
    final cirp = 0.75 + 0.4 * math.sin(_t * 7);
    final ak = Paint()
      ..color = const Color(0xFFF2E8DC).withValues(alpha: 0.9 * g);
    glowDot(c, o, 44, const Color(0xFFFFE8C0), 0.3 * g);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawPath(
        Path()
          ..moveTo(-15, -2)
          ..quadraticBezierTo(-10, -8, -3, -4)
          ..quadraticBezierTo(8, -3, 20, -1)
          ..lineTo(22, 4)
          ..quadraticBezierTo(6, 7, -5, 4)
          ..quadraticBezierTo(-10, 3, -15, -2)
          ..close(),
        ak,
      );
    for (final (dx, k) in const [(0.0, 1.0), (4.0, 0.8)]) {
      c.drawPath(
        Path()
          ..moveTo(-3 + dx, -2)
          ..quadraticBezierTo(2 + dx, -16 * cirp * k, 14 + dx, -24 * cirp * k)
          ..quadraticBezierTo(12 + dx, -8 * cirp * k, 9 + dx, 0)
          ..close(),
        ak,
      );
    }
    // Baş ve yelpaze kuyruk.
    c
      ..drawCircle(const Offset(-12, -4), 4.6, ak)
      ..drawPath(
        Path()
          ..moveTo(14, 0)
          ..lineTo(31, -6)
          ..quadraticBezierTo(34, 1, 30, 8)
          ..close(),
        ak,
      )
      ..drawCircle(
        const Offset(-13.4, -5),
        0.9,
        Paint()..color = _kara.withValues(alpha: g),
      );
    final dal = _cizgi(const Color(0xFF6E8A4A), 1.6, g);
    c.drawLine(const Offset(-15, -1), const Offset(-25, 5), dal);
    for (final q in const [Offset(-19, -1), Offset(-23, 0), Offset(-20, 6)]) {
      c.drawOval(
        Rect.fromCenter(center: q, width: 5, height: 3),
        Paint()..color = dal.color,
      );
    }
    c.restore();
  }

  void _dizi(
    Canvas canvas,
    Rect v,
    Rect k,
    double en,
    Baski Function(int) baski,
  ) {
    for (var i = math.max(0, ((v.left - k.left) / en).floor()); ; i++) {
      final x = k.left + i * en;
      if (x > v.right || x >= k.right) break;
      canvas
        ..save()
        ..translate(x, k.bottom);
      baski(i).draw(canvas);
      canvas.restore();
    }
  }

  /// Duvarda ağır ağır yürüyen gölgeler: kavuşanlar çift, bekleyenler tek.
  void _golgeler(Canvas canvas, Rect v, Rect k) {
    const ara = 440.0;
    const turler = AnimalKind.values;
    final kavusan = [for (final t in turler) _kavustu(t)];
    final kay = _t * 9;
    for (
      var i = ((v.left - kay) / ara).floor() - 1;
      i * ara + kay < v.right + 260;
      i++
    ) {
      final n = i % turler.length;
      final x = i * ara + kay;
      final cift = kavusan[n];
      final tur = arkKind(turler[n]);
      final b = ArkAnimal.of(tur).silhouette.getBounds();
      final olcek = math.min(1.35, 158 / b.height);
      for (final dx in cift ? [0.0, b.width * olcek * 1.04] : const [0.0]) {
        canvas
          ..save()
          ..translate(x + dx, k.bottom - 2 - math.sin(_t * 1.8 + dx).abs())
          ..scale(olcek);
        // Tek kalan durup başını çevirir gibi hafifçe sallanır.
        if (!cift) canvas.skew(math.sin(_t * 0.5 + i) * 0.05, 0);
        drawAnimalShadow(
          canvas,
          tur,
          const Color(0xFF080402).withValues(alpha: cift ? 0.85 : 0.62),
          blur: cift ? 1.2 : 2.4,
        );
        canvas.restore();
      }
    }
  }

  /// Tavandan sarkanlar: yalpayla hepsi birlikte eğilir.
  void _asili(Canvas canvas, Rect v, Rect k, int oda) {
    final egim = -gemiYalpa(_t) * (oda == 4 ? 2.6 : 1.5);
    const ara = 256.0;
    for (var i = math.max(0, ((v.left - k.left) / ara).floor() - 1); ; i++) {
      // Oymaların ve lombozların arasında, postanın yanında.
      final x =
          k.left + i * ara + (oda == 5 ? 150 + (i.isOdd ? 34 : -28) : 228);
      if (x > v.right + 60 || x > k.right) break;
      canvas
        ..save()
        ..translate(x, k.top + 8)
        ..rotate(egim + math.sin(_t * 1.3 + i) * 0.012);
      final boy = oda == 5 ? 420.0 : 62.0 + 22 * _hash(i, 21);
      switch (oda) {
        case 2:
          // Kandili sökülmüş ip: ucunda boş çengel.
          canvas
            ..drawLine(
              Offset.zero,
              Offset(0, boy),
              _cizgi(const Color(0xFF3A281A), 1.8),
            )
            ..drawArc(
              Rect.fromLTWH(-1, boy - 4, 10, 10),
              0,
              math.pi,
              false,
              _cizgi(const Color(0xFF8A7058), 2.2),
            );
        case 4 when i.isOdd:
          // Ağ içinde yük.
          final a = _cizgi(const Color(0xFF6A5030), 1.4);
          canvas
            ..drawLine(Offset.zero, Offset(0, boy - 16), a)
            ..drawOval(
              Rect.fromCenter(
                center: Offset(0, boy + 10),
                width: 46,
                height: 52,
              ),
              Paint()..color = const Color(0xFF2A1A0E),
            );
          for (final d in const [-14.0, -5.0, 5.0, 14.0]) {
            canvas.drawPath(
              Path()
                ..moveTo(0, boy - 18)
                ..quadraticBezierTo(d * 2, boy + 6, d * 0.4, boy + 36),
              a,
            );
          }
        default:
          canvas.drawLine(Offset.zero, Offset(0, boy), _cizgi(_kara, 1.8));
          final o = Offset(0, boy + 9);
          final titre = 0.92 + 0.08 * math.sin(_t * 6 + i * 2);
          glowDot(canvas, o, 190, const Color(0xFFFFA85A), 0.42 * titre);
          glowDot(canvas, o, 34, const Color(0xFFFFD898), 0.55 * titre);
          canvas
            ..drawPath(
              Path()
                ..moveTo(-6, boy)
                ..lineTo(6, boy)
                ..lineTo(9, boy + 17)
                ..lineTo(-9, boy + 17)
                ..close(),
              Paint()..color = const Color(0xFFFFE2A8),
            )
            ..drawRect(
              Rect.fromLTRB(-10, boy - 3, 10, boy + 1),
              Paint()..color = _kara,
            )
            ..drawRect(
              Rect.fromLTRB(-11, boy + 16, 11, boy + 20),
              Paint()..color = _kara,
            )
            ..drawLine(Offset(0, boy), Offset(0, boy + 17), _cizgi(_kara, 1.4));
      }
      canvas.restore();
    }
    if (oda == 3) {
      // Tavandan damlalar.
      for (var i = (v.left / 150).floor(); i * 150 < v.right; i++) {
        final x = i * 150 + _hash(i, 22) * 110;
        final u = (_t * 0.55 + _hash(i, 23)) % 1;
        final y = k.top + 10 + (k.height - 12) * u * u;
        canvas.drawLine(
          Offset(x, y),
          Offset(x, y + 6),
          _cizgi(const Color(0xFFA8C4DC), 1.4, 0.6),
        );
      }
    }
  }
}

/// Güvertede yağan yağmur ve küpeşteye vuran dalganın serpintisi.
class GemiYagmuru extends Component with HasGameReference<GolgeGame> {
  GemiYagmuru(this.mekan) : super(priority: 39);

  final GemiMekan mekan;
  double _t = 0;

  @override
  void update(double dt) => _t += dt;

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    if (v.right < gemiGuverte * kTile || v.top > GemiMekan.guverteY) return;
    final guc = 1 - gemiDinis(v.center.dx);
    if (guc < 0.03) return;
    final alan = Rect.fromLTRB(
      math.max(v.left, gemiGuverte * kTile.toDouble()),
      v.top,
      v.right,
      GemiMekan.guverteY,
    );
    canvas
      ..save()
      ..clipRect(alan);
    final p = _cizgi(
      const Color(0xFFB8CCE8),
      1,
      (0.26 + 0.3 * mekan.simsek) * guc,
    );
    final yuk = GemiMekan.guverteY - v.top + 40;
    for (var i = 0; i < 90; i++) {
      final hiz = 620 + 240 * _hash(i, 31);
      final y = v.top - 20 + (_hash(i, 32) * yuk + _t * hiz) % yuk;
      final x =
          v.left -
          60 +
          (_hash(i, 33) * (v.width + 120) - _t * 150 - v.left * 0.2) %
              (v.width + 120);
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 17), p);
    }
    // Serpinti: dalga her yalpada küpeşteyi aşar.
    final u = (_t / 7) % 1;
    if (u < 0.22) {
      final a = math.sin(u / 0.22 * math.pi) * guc;
      for (var i = 0; i < 46; i++) {
        final x = v.left + (i + _hash(i, 34)) / 46 * v.width;
        final boy = 40 + 70 * _hash(i, 35);
        canvas.drawCircle(
          Offset(
            x + 20 * u,
            GemiMekan.guverteY - 40 - boy * math.sin(u / 0.22 * math.pi),
          ),
          1.2 + 2 * _hash(i, 36),
          Paint()..color = const Color(0xFFD0DEF0).withValues(alpha: 0.4 * a),
        );
      }
    }
    canvas.restore();
  }
}
