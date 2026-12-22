// Ötüken'in gerçek yeri: Moğolistan'da Hangay Dağları ile Orhun Vadisi.
// Ormanın açıklıklarında oranın taşları durur, fotoğraflarına bakılarak:
// geyik taşları (tepesi eğik dikili taş, üstünde uçar gibi dizilmiş uzun
// gagalı geyikler, güneş ve ay halkası, kemer), taş yüzlü dikme, balballar
// ve kaplumbağa kaideli Bilge Kağan yazıtı. Renkler ormanın loş yeşili.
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

const _isik = Color(0xFF8E9A7C);
const _govde = Color(0xFF56634E);
const _golge = Color(0xFF26301F);
const _oyma = Color(0xFF1C2418);
const _gunes = Color(0xFFFFF2B0);

/// Taşın yüzü: ışık sağdan (yaprakların ardındaki güneş), dibi yosunlu.
void _tas(Canvas c, Path p, Rect b, int tohum) {
  c.drawPath(
    p.shift(const Offset(-4, 3)),
    Paint()..color = const Color(0x44000000),
  );
  c.drawPath(
    p,
    Paint()
      ..shader = Gradient.linear(
        b.centerRight,
        b.centerLeft,
        const [_isik, _govde, _golge],
        const [0, 0.4, 1],
      ),
  );
  c.save();
  c.clipPath(p);
  for (var i = 0; i < 16; i++) {
    final o = Offset(
      b.left + _hash(tohum + i, 1) * b.width,
      b.top + _hash(tohum + i, 2) * b.height,
    );
    c.drawOval(
      Rect.fromCenter(
        center: o,
        width: 3 + _hash(tohum + i, 3) * 9,
        height: 2 + _hash(tohum + i, 4) * 4,
      ),
      Paint()..color = (i.isEven ? _golge : _isik).withValues(alpha: 0.22),
    );
  }
  // Yosun: dipten yukarı.
  c.drawRect(
    b,
    Paint()
      ..shader = Gradient.linear(
        Offset(0, b.bottom - b.height * 0.4),
        Offset(0, b.bottom),
        const [Color(0x002E4A24), Color(0xCC2E4A24)],
      ),
  );
  c.restore();
  c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = _gunes.withValues(alpha: 0.24),
  );
}

/// Dibine dizilmiş iri taşlar.
void _dip(Canvas c, double yari, int tohum) {
  for (var i = 0; i < 6; i++) {
    final x = -yari + i * yari * 2 / 5;
    final r = 7 + _hash(tohum + i, 6) * 8;
    final p = Path()
      ..moveTo(x - r, 2)
      ..quadraticBezierTo(x - r, -r * 0.9, x - r * 0.1, -r)
      ..quadraticBezierTo(x + r * 1.1, -r * 0.8, x + r, 2)
      ..close();
    _tas(c, p, Rect.fromLTRB(x - r, -r, x + r, 2), tohum + i * 7);
  }
}

/// Geyik taşlarının geyiği: koşar değil, uçar gibi; uzun gaga, sırta
/// yatmış dalgalı boynuz.
void _geyik(Canvas c, Offset o, double s, double aci) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(aci);
  c.scale(s);
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 2.4
    ..color = _oyma;
  // Gövde, boyun, gaga.
  c.drawPath(
    Path()
      ..moveTo(-13, 5)
      ..quadraticBezierTo(-10, -2, -2, 0)
      ..quadraticBezierTo(6, -1, 10, -8)
      ..quadraticBezierTo(13, -12, 25, -13),
    p,
  );
  c.drawPath(
    Path()
      ..moveTo(-13, 5)
      ..quadraticBezierTo(-4, 8, 6, 4)
      ..quadraticBezierTo(13, 1, 13, -8),
    p,
  );
  // Boynuz: sırt boyunca kıvrım kıvrım.
  final b = Path()..moveTo(11, -11);
  for (var i = 0; i < 4; i++) {
    final x = 7.0 - i * 7;
    b
      ..quadraticBezierTo(x + 2, -20, x - 2, -14)
      ..quadraticBezierTo(x - 4, -9, x - 5, -13);
  }
  c.drawPath(b, p..strokeWidth = 1.8);
  // Toplanmış bacaklar.
  c.drawLine(const Offset(-8, 6), const Offset(-3, 11), p);
  c.drawLine(const Offset(4, 5), const Offset(9, 9), p);
  c.restore();
}

void _geyikTasi(Canvas c, double h, int tohum) {
  final w = h * 0.2;
  final p = Path()
    ..moveTo(-w * 0.62, 2)
    ..quadraticBezierTo(-w * 0.44, -h * 0.5, -w * 0.52, -h * 0.9)
    ..lineTo(-w * 0.34, -h * 0.965)
    ..lineTo(w * 0.42, -h)
    ..quadraticBezierTo(w * 0.56, -h * 0.96, w * 0.5, -h * 0.86)
    ..quadraticBezierTo(w * 0.42, -h * 0.4, w * 0.6, 2)
    ..close();
  _tas(c, p, Rect.fromLTRB(-w * 0.62, -h, w * 0.6, 2), tohum);
  c.save();
  c.clipPath(p);
  final iz = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..color = _oyma;
  // Tepede güneş ve ay halkası, altında boncuk dizisi.
  c.drawCircle(Offset(w * 0.06, -h * 0.9), w * 0.15, iz);
  c.drawCircle(Offset(-w * 0.28, -h * 0.87), w * 0.08, iz);
  for (var i = 0; i < 7; i++) {
    c.drawCircle(
      Offset(-w * 0.45 + i * w * 0.15, -h * 0.8 + math.sin(i * 0.9) * 2),
      1.7,
      Paint()..color = _oyma,
    );
  }
  for (var i = 0; i < 3; i++) {
    _geyik(c, Offset(-w * 0.08, -h * (0.67 - i * 0.165)), w / 41, -0.32);
  }
  // Kemer: iki çizgi, arasında üçgenler.
  for (final y in const [0.23, 0.17]) {
    c.drawLine(Offset(-w, -h * y), Offset(w, -h * (y + 0.006)), iz);
  }
  for (var i = 0; i < 6; i++) {
    final x = -w * 0.5 + i * w * 0.2;
    c.drawPath(
      Path()
        ..moveTo(x, -h * 0.18)
        ..lineTo(x + w * 0.1, -h * 0.224)
        ..lineTo(x + w * 0.2, -h * 0.18),
      iz..strokeWidth = 1.4,
    );
    iz.strokeWidth = 2.2;
  }
  c.restore();
  _dip(c, w * 0.95, tohum + 40);
}

/// Yüzlü dikme: yalın kaş, burun, ağız.
void _yuzluTas(Canvas c, double h, int tohum) {
  final w = h * 0.17;
  final p = Path()
    ..moveTo(-w * 0.5, 2)
    ..lineTo(-w * 0.46, -h * 0.9)
    ..quadraticBezierTo(-w * 0.4, -h, 0, -h)
    ..quadraticBezierTo(w * 0.42, -h, w * 0.47, -h * 0.9)
    ..lineTo(w * 0.52, 2)
    ..close();
  _tas(c, p, Rect.fromLTRB(-w * 0.5, -h, w * 0.52, 2), tohum);
  final iz = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.2
    ..color = _oyma;
  final y = -h * 0.88;
  c.drawPath(
    Path()
      ..moveTo(-w * 0.32, y)
      ..quadraticBezierTo(-w * 0.12, y - 4, -w * 0.05, y + 1)
      ..lineTo(-w * 0.09, y + w * 0.34)
      ..lineTo(w * 0.09, y + w * 0.34)
      ..lineTo(w * 0.05, y + 1)
      ..quadraticBezierTo(w * 0.12, y - 4, w * 0.32, y),
    iz,
  );
  c.drawLine(
    Offset(-w * 0.12, y + w * 0.52),
    Offset(w * 0.12, y + w * 0.52),
    iz,
  );
  c.drawPath(
    Path()
      ..moveTo(-w * 0.4, y - w * 0.1)
      ..quadraticBezierTo(-w * 0.36, y + w * 0.8, 0, y + w * 0.86)
      ..quadraticBezierTo(w * 0.36, y + w * 0.8, w * 0.4, y - w * 0.1),
    iz..strokeWidth = 1.4,
  );
  iz.strokeWidth = 1.8;
  for (var i = 0; i < 2; i++) {
    _geyik(c, Offset(0, -h * (0.56 - i * 0.15)), w / 44, -0.45);
  }
  _dip(c, w * 1.1, tohum + 20);
}

/// Balbal: elinde kadeh tutan alçak taş kişi.
void _balbal(Canvas c, double h, int tohum) {
  final w = h * 0.42;
  final p = Path()
    ..moveTo(-w * 0.5, 2)
    ..lineTo(-w * 0.5, -h * 0.5)
    ..quadraticBezierTo(-w * 0.48, -h * 0.66, -w * 0.24, -h * 0.68)
    ..quadraticBezierTo(-w * 0.34, -h * 0.98, 0, -h)
    ..quadraticBezierTo(w * 0.34, -h * 0.98, w * 0.24, -h * 0.68)
    ..quadraticBezierTo(w * 0.5, -h * 0.66, w * 0.5, -h * 0.5)
    ..lineTo(w * 0.52, 2)
    ..close();
  _tas(c, p, Rect.fromLTRB(-w * 0.5, -h, w * 0.52, 2), tohum);
  final iz = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.7
    ..color = _oyma;
  c
    ..drawLine(Offset(-w * 0.16, -h * 0.86), Offset(-w * 0.04, -h * 0.86), iz)
    ..drawLine(Offset(w * 0.04, -h * 0.86), Offset(w * 0.16, -h * 0.86), iz)
    ..drawLine(Offset(0, -h * 0.85), Offset(0, -h * 0.78), iz)
    // Bıyık.
    ..drawPath(
      Path()
        ..moveTo(-w * 0.14, -h * 0.75)
        ..quadraticBezierTo(0, -h * 0.785, w * 0.14, -h * 0.75),
      iz,
    )
    // Kollar ve kadeh.
    ..drawPath(
      Path()
        ..moveTo(-w * 0.4, -h * 0.52)
        ..quadraticBezierTo(-w * 0.34, -h * 0.34, -w * 0.02, -h * 0.4)
        ..moveTo(w * 0.42, -h * 0.52)
        ..quadraticBezierTo(w * 0.36, -h * 0.24, 0, -h * 0.27),
      iz,
    )
    ..drawPath(
      Path()
        ..moveTo(-w * 0.06, -h * 0.47)
        ..lineTo(-w * 0.03, -h * 0.4)
        ..lineTo(w * 0.09, -h * 0.4)
        ..lineTo(w * 0.12, -h * 0.47)
        ..close(),
      iz,
    )
    ..drawLine(Offset(-w * 0.5, -h * 0.18), Offset(w * 0.5, -h * 0.18), iz);
}

/// Bilge Kağan yazıtı: kaplumbağa kaide üstünde, yukarı daralan, tepesi
/// yuvarlak ve kabartmalı yüksek taş; yüzünde dikey yazı sıraları.
void _yazit(Canvas c) {
  const h = 236.0;
  // Kaplumbağa kaide.
  final kabuk = Path()
    ..moveTo(-78, 2)
    ..quadraticBezierTo(-84, -30, -40, -38)
    ..quadraticBezierTo(0, -46, 40, -38)
    ..quadraticBezierTo(80, -30, 74, 2)
    ..close();
  final bas = Path()
    ..moveTo(66, -4)
    ..quadraticBezierTo(80, -30, 98, -28)
    ..quadraticBezierTo(112, -24, 106, -14)
    ..quadraticBezierTo(92, -10, 84, 2)
    ..close();
  _tas(c, bas, const Rect.fromLTRB(66, -30, 112, 2), 61);
  _tas(c, kabuk, const Rect.fromLTRB(-84, -44, 80, 2), 62);
  final iz = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..color = _oyma;
  c.save();
  c.clipPath(kabuk);
  for (var r = 0; r < 3; r++) {
    for (var k = 0; k < 8; k++) {
      final o = Offset(-78 + k * 23 + (r.isOdd ? 11.5 : 0), -34 + r * 14);
      final q = Path();
      for (var a = 0; a <= 6; a++) {
        final t = a * math.pi / 3;
        final u = o + Offset(math.cos(t) * 12, math.sin(t) * 7.6);
        a == 0 ? q.moveTo(u.dx, u.dy) : q.lineTo(u.dx, u.dy);
      }
      c.drawPath(q, iz);
    }
  }
  c.restore();
  c.drawCircle(const Offset(99, -22), 1.7, Paint()..color = _oyma);
  final tas = Path()
    ..moveTo(-41, -34)
    ..lineTo(-33, -h * 0.86)
    ..quadraticBezierTo(-31, -h, 0, -h)
    ..quadraticBezierTo(31, -h, 33, -h * 0.86)
    ..lineTo(42, -34)
    ..close();
  _tas(c, tas, const Rect.fromLTRB(-41, -h, 42, -34), 63);
  c.save();
  c.clipPath(tas);
  // Tepede birbirine dolanan iki ejderin kabartması.
  for (final s in const [-1.0, 1.0]) {
    final q = Path()..moveTo(s * 30, -h * 0.83);
    for (var k = 1; k <= 24; k++) {
      final f = k / 24;
      q.lineTo(
        s * (30 - 34 * f) + math.sin(f * 11) * 5,
        -h * 0.83 - math.sin(f * math.pi * 0.9) * 30,
      );
    }
    c.drawPath(q, iz..strokeWidth = 4.4);
    c.drawPath(
      q.shift(const Offset(1.4, -1.2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = _isik.withValues(alpha: 0.6),
    );
  }
  iz.strokeWidth = 1.3;
  c.drawLine(const Offset(-40, -h * 0.8), const Offset(40, -h * 0.8), iz);
  // Yazı sıraları: yukarıdan aşağı, kısa köşeli çizikler.
  for (var k = 0; k < 9; k++) {
    final x = -28.0 + k * 7;
    for (var y = -h * 0.77; y < -52; y += 6.6) {
      final v = _hash((k * 100 + y).round(), 70);
      if (v < 0.12) continue;
      final q = Path();
      if (v < 0.4) {
        q
          ..moveTo(x, y)
          ..lineTo(x, y + 4.4);
      } else if (v < 0.62) {
        q
          ..moveTo(x - 1.8, y)
          ..lineTo(x + 1.6, y + 2.2)
          ..lineTo(x - 1.6, y + 4.4);
      } else if (v < 0.82) {
        q
          ..moveTo(x - 1.8, y + 4.4)
          ..lineTo(x, y)
          ..lineTo(x + 1.8, y + 4.4);
      } else {
        q
          ..moveTo(x - 1.6, y)
          ..lineTo(x + 1.6, y + 4.4)
          ..moveTo(x + 1.6, y + 1)
          ..lineTo(x + 1.6, y - 1);
      }
      c.drawPath(q, iz..strokeWidth = 1.05);
    }
  }
  // Çatlak.
  c.drawPath(
    Path()
      ..moveTo(-38, -h * 0.55)
      ..lineTo(-14, -h * 0.52)
      ..lineTo(2, -h * 0.57)
      ..lineTo(22, -h * 0.53)
      ..lineTo(38, -h * 0.56),
    iz..strokeWidth = 1.8,
  );
  c.restore();
}

/// Taşların yeri: (tür, sütun, aranacak satır, boy). Tür: 0 geyik taşı,
/// 1 yüzlü dikme, 2 balbal, 3 yazıt.
class OtukenTaslari extends Component with HasGameReference<GolgeGame> {
  OtukenTaslari(this.yerler) : super(priority: -1);

  final List<(int, int, int, double)> yerler;
  final _parca = <(Offset, Baski)>[];

  @override
  void onMount() {
    super.onMount();
    final lv = game.level;
    for (final (i, (tur, col, satir, boy)) in yerler.indexed) {
      var r = satir;
      while (r < lv.height && !lv.solid(col, r)) {
        r++;
      }
      if (r >= lv.height) continue;
      void ciz(Canvas c) {
        switch (tur) {
          case 0:
            _geyikTasi(c, boy, i * 13 + 5);
          case 1:
            _yuzluTas(c, boy, i * 13 + 5);
          case 2:
            _balbal(c, boy, i * 13 + 5);
          default:
            c.scale(boy);
            _yazit(c);
        }
      }

      _parca.add((
        Offset((col + 0.5) * kTile, r * kTile.toDouble()),
        Baski(
          tur == 3
              ? Rect.fromLTRB(-95 * boy, -245 * boy, 120 * boy, 8)
              : Rect.fromLTRB(-boy * 0.45, -boy - 6, boy * 0.45, 8),
          ciz,
        ),
      ));
    }
  }

  @override
  void onRemove() {
    for (final (_, r) in _parca) {
      r.dispose();
    }
    _parca.clear();
    super.onRemove();
  }

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect.inflate(150);
    for (final (o, r) in _parca) {
      if (!view.contains(o)) continue;
      canvas
        ..save()
        ..translate(o.dx, o.dy);
      r.draw(canvas);
      canvas.restore();
    }
  }
}

// ------------------------------------------------------------- Yapraklar

final _demet = <int, Baski>{};

/// Kayın dalı demeti: düz daire yerine üst üste binen küçük, sivri uçlu
/// yapraklar; altında güneşi alan açık yapraklar, sarkan ince sürgünler.
/// Birim: yarıçapı 1 olan demet, [r] ile büyütülür.
void paintYaprakDemeti(Canvas c, Offset o, double r, int tohum, Color renk) {
  final k = tohum % 6;
  final resim = _demet[k] ??= Baski(
    const Rect.fromLTRB(-56, -46, 56, 76),
    (c) => _demetCiz(c, k, renk),
    olcek: 2.4,
  );
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..scale(r / 40);
  resim.draw(c);
  c.restore();
}

void _demetCiz(Canvas c, int tohum, Color renk) {
  void yaprak(Offset o, double a, double s, Color renk) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(a);
    c.drawPath(
      Path()
        ..moveTo(-s, 0)
        ..quadraticBezierTo(-s * 0.2, -s * 0.72, s * 1.1, 0)
        ..quadraticBezierTo(-s * 0.2, s * 0.72, -s, 0)
        ..close(),
      Paint()..color = renk,
    );
    c.restore();
  }

  final koyu = Color.lerp(renk, const Color(0xFF000000), 0.32)!;
  final acik = Color.lerp(renk, const Color(0xFF8AB070), 0.34)!;
  // Sarkan sürgünler.
  for (var i = 0; i < 4; i++) {
    final x = -26 + _hash(tohum * 9 + i, 11) * 52;
    final boy = 22 + _hash(tohum * 9 + i, 12) * 26;
    final p = Path()
      ..moveTo(x, 14)
      ..quadraticBezierTo(x + 3, 14 + boy * 0.5, x - 3, 18 + boy);
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = koyu,
    );
    for (var q = 0; q < 6; q++) {
      final f = (q + 1) / 6;
      yaprak(
        Offset(x + (q.isEven ? 4 : -4), 14 + boy * f),
        q.isEven ? 0.9 : 2.2,
        4.6,
        q > 3 ? acik : renk,
      );
    }
  }
  // Gövde kütlesi.
  final kutle = Path();
  for (var i = 0; i <= 18; i++) {
    final a = i * math.pi * 2 / 18;
    final rr = 31 * (0.86 + 0.26 * _hash(tohum * 31 + i % 18, 13));
    final q = Offset(math.cos(a) * rr * 1.12, math.sin(a) * rr * 0.86);
    i == 0 ? kutle.moveTo(q.dx, q.dy) : kutle.lineTo(q.dx, q.dy);
  }
  c.drawPath(kutle..close(), Paint()..color = koyu);
  for (var i = 0; i < 78; i++) {
    final a = _hash(tohum * 77 + i, 14) * math.pi * 2;
    final rr = 37 * math.sqrt(_hash(tohum * 77 + i, 15));
    final o = Offset(math.cos(a) * rr * 1.1, math.sin(a) * rr * 0.86);
    final asagi = o.dy / 32;
    yaprak(
      o,
      a + (_hash(tohum + i, 16) - 0.5) * 1.4,
      5.4 + _hash(tohum + i, 17) * 3.6,
      Color.lerp(
        Color.lerp(koyu, renk, 0.55 + 0.45 * _hash(tohum + i, 18))!,
        acik,
        (asagi * 0.8).clamp(0.0, 0.85),
      )!,
    );
  }
}
