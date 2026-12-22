// Ak Ana'nın Denizi'nin zararsız sakinleri: bizim denizlerin balıkları,
// vatoz, kılıç, mürekkep balığı, denizatı, yengeç, kestane; uzakta ışıldayan
// büyük sürüler. En derinde, Altay anlatısında yeri sırtında taşıyan Ker
// Balık ağır ağır geçer. Hiçbiri oyunu etkilemez; Sâye yaklaşınca çekilir.
import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'golge_game.dart';
import 'level.dart';

enum DenizTuru {
  cipura,
  lufer,
  barbun,
  orfoz,
  vatoz,
  kilic,
  murekkep,
  denizati,
  yengec,
  kestane,
}

class _Canli {
  _Canli(this.tur, this.yuva, this.gez, this.evre, this.boy);

  final DenizTuru tur;
  final Offset yuva;

  /// Yuvasından yatay ve dikey ne kadar uzaklaşır.
  final Offset gez;
  final double evre, boy;

  /// Sâye'den kaçış kayması.
  Offset kac = Offset.zero;
}

/// Bölümün canlıları: yerleri haritadan, bölüm başına bir kez seçilir.
class DenizCanlilari extends Component with HasGameReference<GolgeGame> {
  // Suyun rengi ve gölgesi (SeaTint, 10) balıkların üstüne de çöker.
  DenizCanlilari(this.yuzey) : super(priority: 9);

  final double yuzey;
  final _hepsi = <_Canli>[];
  double _t = 0;

  /// Testler için: türlere göre sayılar.
  Map<DenizTuru, int> get sayilar => {
    for (final t in DenizTuru.values) t: _hepsi.where((c) => c.tur == t).length,
  };

  @override
  void onLoad() {
    final lv = game.level;
    final r = math.Random(2020);
    final ust = (yuzey / kTile).round();
    bool acik(int c, int s) =>
        c > 0 &&
        c < lv.width - 1 &&
        s > ust &&
        s < lv.height &&
        !lv.solid(c, s) &&
        !lv.airRects.any(
          (a) => a.contains(Offset((c + 0.5) * kTile, (s + 0.5) * kTile)),
        );
    // Yüzenler: her 9x7 karoluk bölmede en çok bir; önü açık olmalı.
    for (var c = 14; c < lv.width - 6; c += 9) {
      for (var s = ust + 3; s < lv.height - 2; s += 7) {
        final cc = c + r.nextInt(5), ss = s + r.nextInt(4);
        final zar = r.nextDouble(), evre = r.nextDouble() * 40;
        if (zar > 0.74) continue;
        var bos = 0;
        while (bos < 7 && acik(cc - bos, ss) && acik(cc + bos, ss)) {
          bos++;
        }
        if (bos < 3 || !acik(cc, ss - 1) || !acik(cc, ss + 1)) continue;
        final derin = (ss - ust) * kTile;
        final tur = switch (zar) {
          < 0.20 => DenizTuru.cipura,
          < 0.36 => derin < 700 ? DenizTuru.lufer : DenizTuru.murekkep,
          < 0.46 => DenizTuru.murekkep,
          < 0.56 => bos >= 6 ? DenizTuru.vatoz : DenizTuru.cipura,
          < 0.61 => bos >= 7 ? DenizTuru.kilic : DenizTuru.lufer,
          _ => derin > 260 ? DenizTuru.orfoz : DenizTuru.cipura,
        };
        final n = switch (tur) {
          DenizTuru.cipura => 3 + r.nextInt(4),
          DenizTuru.lufer => 4 + r.nextInt(4),
          DenizTuru.murekkep => 1 + r.nextInt(2),
          _ => 1,
        };
        for (var i = 0; i < n; i++) {
          _hepsi.add(
            _Canli(
              tur,
              Offset(
                (cc + 0.5) * kTile +
                    (i % 3 - 1) * 40 +
                    (r.nextDouble() - 0.5) * 34,
                (ss + 0.5) * kTile +
                    (i ~/ 3 - 0.5) * 30 +
                    (r.nextDouble() - 0.5) * 26,
              ),
              Offset((bos - 1.6) * kTile * 0.72, 9 + r.nextDouble() * 9),
              evre + i * 0.045,
              0.66 + r.nextDouble() * 0.36,
            ),
          );
        }
      }
    }
    // Dipte yaşayanlar: kayanın üstünde.
    for (var c = 10; c < lv.width - 4; c++) {
      for (var s = ust + 2; s < lv.height; s++) {
        if (!lv.solid(c, s) || !acik(c, s - 1)) continue;
        final zar = r.nextDouble();
        final y = s * kTile.toDouble();
        final x = (c + 0.2 + 0.6 * r.nextDouble()) * kTile;
        final duz =
            lv.solid(c - 1, s) &&
            lv.solid(c + 1, s) &&
            acik(c - 1, s - 1) &&
            acik(c + 1, s - 1);
        if (zar < 0.045 && duz) {
          _hepsi.add(
            _Canli(
              DenizTuru.yengec,
              Offset(x, y),
              const Offset(24, 0),
              r.nextDouble() * 30,
              1,
            ),
          );
        } else if (zar < 0.115) {
          _hepsi.add(
            _Canli(
              DenizTuru.kestane,
              Offset(x, y),
              Offset.zero,
              r.nextDouble() * 9,
              0.8 + r.nextDouble() * 0.5,
            ),
          );
        } else if (zar < 0.155 && duz && acik(c, s - 2)) {
          for (var i = 0; i < 3; i++) {
            _hepsi.add(
              _Canli(
                DenizTuru.barbun,
                Offset(x + (i - 1) * 24, y - 13 - r.nextDouble() * 7),
                const Offset(22, 2),
                r.nextDouble() * 30,
                0.9 + r.nextDouble() * 0.2,
              ),
            );
          }
        }
      }
    }
    // Denizatları yosunların arasında.
    for (final (c0, c1) in lv.def.kelpBeds) {
      for (var c = c0; c <= c1; c += 4) {
        var s = ust + 2;
        while (s < lv.height && !lv.solid(c, s)) {
          s++;
        }
        if (s >= lv.height || s - ust < 6) continue;
        _hepsi.add(
          _Canli(
            DenizTuru.denizati,
            Offset(
              (c + r.nextDouble()) * kTile,
              (s - 2 - r.nextDouble() * 3) * kTile,
            ),
            const Offset(9, 12),
            r.nextDouble() * 20,
            0.9 + r.nextDouble() * 0.3,
          ),
        );
      }
    }
  }

  /// Canlının o anki yeri ve yönü (1 sağ, -1 sol).
  (Offset, double) _yer(_Canli c, double t) {
    final hiz = switch (c.tur) {
      DenizTuru.lufer => 0.42,
      DenizTuru.kilic => 0.34,
      DenizTuru.cipura => 0.24,
      DenizTuru.vatoz => 0.17,
      DenizTuru.murekkep => 0.20,
      DenizTuru.orfoz => 0.10,
      DenizTuru.barbun => 0.33,
      DenizTuru.yengec => 0.30,
      _ => 0.4,
    };
    final a = t * hiz + c.evre;
    return (
      c.yuva +
          Offset(math.sin(a) * c.gez.dx, math.sin(a * 2.3 + c.evre) * c.gez.dy),
      math.cos(a),
    );
  }

  @override
  void update(double dt) {
    _t += dt;
    final p = game.player;
    if (p == null) return;
    final o = p.center.toOffset();
    for (final c in _hepsi) {
      if (c.tur == DenizTuru.kestane || c.tur == DenizTuru.yengec) continue;
      final (yer, _) = _yer(c, _t);
      final uzak = yer + c.kac - o;
      final d = uzak.distance;
      final korku = c.tur == DenizTuru.orfoz ? 60.0 : 88.0;
      if (d < korku && d > 0.1 && !p.isDead) {
        c.kac += uzak / d * (korku - d) * 3.4 * dt;
        if (c.kac.distance > 70) c.kac = c.kac / c.kac.distance * 70;
      } else {
        c.kac *= math.exp(-dt * 0.9);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect.inflate(70);
    for (final c in _hepsi) {
      if (c.yuva.dy < v.top - 80 || c.yuva.dy > v.bottom + 80) continue;
      if (c.yuva.dx < v.left - 200 || c.yuva.dx > v.right + 200) continue;
      final (yer, cos) = _yer(c, _t);
      final o = yer + c.kac;
      if (!v.contains(o)) continue;
      canvas.save();
      canvas.translate(o.dx, o.dy);
      // Dönüş: ince bir an, sonra öteki yana bakar.
      final don = (cos * 5).clamp(-1.0, 1.0);
      final yatay = switch (c.tur) {
        DenizTuru.kestane || DenizTuru.yengec => 1.0,
        _ => don.abs() < 0.16 ? 0.16 * (don < 0 ? -1 : 1) : don,
      };
      canvas.scale(yatay * c.boy, c.boy);
      final t = _t + c.evre * 3;
      switch (c.tur) {
        case DenizTuru.cipura:
          paintCipura(canvas, t);
        case DenizTuru.lufer:
          paintLufer(canvas, t);
        case DenizTuru.barbun:
          paintBarbun(canvas, t);
        case DenizTuru.orfoz:
          paintOrfoz(canvas, t);
        case DenizTuru.vatoz:
          paintVatoz(canvas, t);
        case DenizTuru.kilic:
          paintKilic(canvas, t);
        case DenizTuru.murekkep:
          paintMurekkep(canvas, t);
        case DenizTuru.denizati:
          paintDenizati(canvas, t);
        case DenizTuru.yengec:
          paintYengec(canvas, t, cos.abs());
        case DenizTuru.kestane:
          paintKestane(canvas, t);
      }
      canvas.restore();
    }
  }
}

// -------------------------------------------------------------- çizimler

Paint _boya(double ust, double alt, List<Color> r, [List<double>? d]) =>
    Paint()..shader = ui.Gradient.linear(Offset(0, ust), Offset(0, alt), r, d);

Paint _cizgi(Color r, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = w
  ..color = r;

void _goz(Canvas c, Offset o, double r0) {
  final r = r0 * 0.74;
  c.drawCircle(o, r, Paint()..color = const Color(0xFFC8CDB4));
  c.drawCircle(
    o.translate(r * 0.15, 0),
    r * 0.62,
    Paint()..color = const Color(0xFF0A1416),
  );
}

/// Yandan görülen balık: başı sağda, burnu x=[b]'de, kuyruk sapı -[b]'de.
/// [y] en yüksek yeri; kuyruk yanlara savruldukça kısalıp uzar.
void _balik(
  Canvas c,
  double b,
  double y,
  Paint govde,
  Paint yuzgec,
  double t, {
  double catal = 1,
  double sirtY = 1,
  double hiz = 7,
}) {
  final sal = math.sin(t * hiz);
  final ku = b * 0.62 * (0.78 + 0.22 * sal);
  // Kuyruk.
  c.drawPath(
    Path()
      ..moveTo(-b * 0.92, -y * 0.16)
      ..quadraticBezierTo(-b * 0.92 - ku * 0.5, -y * 0.30, -b - ku, -y * 0.92)
      ..quadraticBezierTo(-b - ku * (1 - 0.45 * catal), 0, -b - ku, y * 0.92)
      ..quadraticBezierTo(-b * 0.92 - ku * 0.5, y * 0.30, -b * 0.92, y * 0.16)
      ..close(),
    yuzgec,
  );
  // Sırt ve karın yüzgeçleri.
  c.drawPath(
    Path()
      ..moveTo(b * 0.34, -y * 0.84)
      ..quadraticBezierTo(
        b * 0.10,
        -y * (1 + 0.62 * sirtY),
        -b * 0.28,
        -y * (0.86 + 0.42 * sirtY),
      )
      ..quadraticBezierTo(
        -b * 0.52,
        -y * (0.6 + 0.3 * sirtY),
        -b * 0.66,
        -y * 0.34,
      )
      ..close()
      ..moveTo(-b * 0.10, y * 0.86)
      ..quadraticBezierTo(-b * 0.34, y * 1.36, -b * 0.52, y * 1.06)
      ..lineTo(-b * 0.60, y * 0.42)
      ..close(),
    yuzgec,
  );
  final g = Path()
    ..moveTo(b, y * 0.06)
    ..cubicTo(b * 0.82, -y * 0.52, b * 0.52, -y, b * 0.08, -y)
    ..cubicTo(-b * 0.42, -y * 0.98, -b * 0.70, -y * 0.34, -b, -y * 0.16)
    ..lineTo(-b, y * 0.16)
    ..cubicTo(-b * 0.70, y * 0.34, -b * 0.40, y * 0.96, b * 0.10, y * 0.92)
    ..cubicTo(b * 0.55, y * 0.86, b * 0.86, y * 0.50, b, y * 0.06)
    ..close();
  c.drawPath(g, govde);
  // Solungaç ve göğüs yüzgeci.
  c.drawArc(
    Rect.fromCenter(
      center: Offset(b * 0.40, 0),
      width: b * 0.30,
      height: y * 1.1,
    ),
    -1.2,
    2.4,
    false,
    _cizgi(const Color(0x55081418), b * 0.035),
  );
  final k = 0.5 + 0.5 * math.sin(t * hiz * 0.6);
  c.drawPath(
    Path()
      ..moveTo(b * 0.36, y * 0.18)
      ..quadraticBezierTo(
        b * 0.10,
        y * (0.30 + 0.4 * k),
        -b * 0.08,
        y * (0.42 + 0.44 * k),
      )
      ..quadraticBezierTo(b * 0.02, y * 0.12, b * 0.36, y * 0.18)
      ..close(),
    yuzgec,
  );
}

/// Çipura: yüksek gövdeli gümüş balık, alnında altın kuşak.
void paintCipura(Canvas c, double t) {
  _balik(
    c,
    13,
    8,
    _boya(
      -8,
      8,
      const [Color(0xFF41606A), Color(0xFF9DB9B6), Color(0xFFDCE8DE)],
      const [0, 0.5, 1],
    ),
    Paint()..color = const Color(0xE64E7078),
    t,
    hiz: 5,
  );
  for (var i = -2; i <= 2; i++) {
    c.drawLine(
      Offset(-7, i * 2.1),
      Offset(5, i * 2.3 - 0.4),
      _cizgi(const Color(0x33304A50), 0.7),
    );
  }
  c.drawLine(
    const Offset(9.0, -3.6),
    const Offset(10.4, -1.8),
    _cizgi(const Color(0xFFE2B44E), 1.8),
  );
  _goz(c, const Offset(7.6, -1.9), 1.6);
}

/// Lüfer: ince uzun, çelik mavisi; çatal kuyruklu hızlı avcı.
void paintLufer(Canvas c, double t) {
  _balik(
    c,
    20,
    5.6,
    _boya(
      -6,
      6,
      const [Color(0xFF214A5A), Color(0xFF6A9CA2), Color(0xFFD2E4DE)],
      const [0, 0.52, 1],
    ),
    Paint()..color = const Color(0xE62E5866),
    t,
    catal: 1.5,
    sirtY: 0.7,
    hiz: 9,
  );
  _goz(c, const Offset(14.5, -1.0), 1.3);
}

/// Barbun: kızıl; bıyıklarıyla kumu yoklar.
void paintBarbun(Canvas c, double t) {
  _balik(
    c,
    11,
    4,
    _boya(
      -4,
      4,
      const [Color(0xFFA2483C), Color(0xFFD88864), Color(0xFFEFD0B4)],
      const [0, 0.5, 1],
    ),
    Paint()..color = const Color(0xE6B86A4C),
    t,
    hiz: 7,
  );
  c.drawLine(
    const Offset(-8, 0.2),
    const Offset(6, 0.2),
    _cizgi(const Color(0x88E8C060), 1),
  );
  for (final k in const [0.0, 1.8]) {
    c.drawPath(
      Path()
        ..moveTo(9.4 - k, 1.6)
        ..quadraticBezierTo(10 - k, 5, 7.5 - k + math.sin(t * 4 + k), 7),
      _cizgi(const Color(0xFFE8B898), 0.8),
    );
  }
  _goz(c, const Offset(7, -1), 1.1);
}

/// Orfoz: kovuğunun önünde ağır ağır duran iri, benekli balık.
void paintOrfoz(Canvas c, double t) {
  _balik(
    c,
    33,
    16,
    _boya(
      -16,
      16,
      const [Color(0xFF3A3A2E), Color(0xFF6E5E44), Color(0xFFA8906A)],
      const [0, 0.55, 1],
    ),
    Paint()..color = const Color(0xF0453E30),
    t,
    catal: -0.5,
    sirtY: 0.75,
    hiz: 2.6,
  );
  final benek = Paint()..color = const Color(0x44D8C492);
  for (var i = 0; i < 17; i++) {
    final x = -21 + (i * 37 % 41) * 1.0;
    final y = -10 + (i * 23 % 19) * 1.0;
    c.drawOval(
      Rect.fromCenter(
        center: Offset(x, y * (1 - (x.abs() / 46))),
        width: 5.0 + i % 3 * 2,
        height: 3.0 + i % 2,
      ),
      benek,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(32, 2.4)
      ..quadraticBezierTo(27, 6.4, 21.5, 5.6),
    _cizgi(const Color(0xAA1C1610), 1.4),
  );
  _goz(c, const Offset(21, -5), 2.6);
}

/// Vatoz: geniş kanatları dalga dalga inip kalkar, kamçı kuyruklu.
void paintVatoz(Canvas c, double t) {
  final k = math.sin(t * 1.7), k2 = math.sin(t * 1.7 - 0.9);
  final kuyruk = Path()..moveTo(-24, 1);
  kuyruk.cubicTo(-44, 2 + 3 * k2, -60, -2 + 5 * k, -84, 2 + 6 * k2);
  c.drawPath(kuyruk, _cizgi(const Color(0xFF29424A), 2));
  // Uzak kanat.
  c.drawPath(
    Path()
      ..moveTo(24, -2)
      ..quadraticBezierTo(12, -12 - 14 * k, -8, -18 - 22 * k)
      ..quadraticBezierTo(-12, -8 - 8 * k2, -25, 0)
      ..close(),
    Paint()..color = const Color(0xFF223A42),
  );
  // Gövde.
  c.drawPath(
    Path()
      ..moveTo(32, 0)
      ..cubicTo(24, -9, 4, -9, -25, 0)
      ..cubicTo(2, 8, 22, 7, 32, 0)
      ..close(),
    _boya(
      -8,
      8,
      const [Color(0xFF5E828A), Color(0xFF32525A), Color(0xFFB8CCC6)],
      const [0, 0.55, 1],
    ),
  );
  // Yakın kanat.
  final yakin = Path()
    ..moveTo(27, 1)
    ..quadraticBezierTo(14, 10 - 15 * k, -6, 23 - 27 * k)
    ..quadraticBezierTo(-10, 10 - 10 * k2, -25, 1)
    ..quadraticBezierTo(2, -3, 27, 1)
    ..close();
  c.drawPath(
    yakin,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -2),
        Offset(-6, 23 - 27 * k),
        const [Color(0xFF6A929A), Color(0xFF2C4A54)],
      ),
  );
  final benek = Paint()..color = const Color(0x66C8E4DE);
  for (final (x, y) in const [
    (14.0, 0.28),
    (6.0, 0.42),
    (-3.0, 0.36),
    (2.0, 0.66),
    (-8.0, 0.60),
    (11.0, 0.50),
  ]) {
    c.drawCircle(Offset(x, 2 + (16 - 22 * k) * y), 1.3, benek);
  }
  _goz(c, const Offset(24, -3), 1.5);
}

/// Kılıç balığı: uzun gagalı, yelken yüzgeçli.
void paintKilic(Canvas c, double t) {
  final sal = math.sin(t * 5);
  final yuz = Paint()..color = const Color(0xFF1E3C4C);
  c.drawPath(
    Path()
      ..moveTo(-44, 0)
      ..quadraticBezierTo(-56, -6, -62 - 3 * sal, -20)
      ..quadraticBezierTo(-54, 0, -62 - 3 * sal, 19)
      ..quadraticBezierTo(-56, 5, -44, 0)
      ..close()
      ..moveTo(18, -8)
      ..quadraticBezierTo(10, -25, 1, -27)
      ..quadraticBezierTo(4, -15, -4, -8)
      ..close()
      ..moveTo(12, 7)
      ..quadraticBezierTo(4, 18, -4, 21)
      ..quadraticBezierTo(0, 12, 2, 6)
      ..close(),
    yuz,
  );
  c.drawPath(
    Path()
      ..moveTo(78, -1)
      ..lineTo(38, -4)
      ..cubicTo(26, -10, 8, -10, -12, -7)
      ..cubicTo(-30, -4, -38, -2, -46, -1.6)
      ..lineTo(-46, 1.6)
      ..cubicTo(-30, 5, -8, 9, 14, 8)
      ..cubicTo(26, 7, 33, 4, 38, 0.6)
      ..close(),
    _boya(
      -10,
      9,
      const [Color(0xFF1E4256), Color(0xFF4E7C8A), Color(0xFFC8DAD6)],
      const [0, 0.5, 1],
    ),
  );
  _goz(c, const Offset(31, -3), 2);
}

/// Mürekkep balığı: çevresini saran ince yüzgeç dalgalanır, kolları önde.
void paintMurekkep(Canvas c, double t) {
  final etek = Path()..moveTo(-21.5, 0);
  for (var i = 0; i <= 12; i++) {
    final u = i / 12;
    etek.lineTo(
      -21.5 + 31.5 * u,
      -8.5 * math.sin(math.pi * (u)) - 2 - 1.5 * math.sin(u * 14 - t * 7),
    );
  }
  for (var i = 12; i >= 0; i--) {
    final u = i / 12;
    etek.lineTo(
      -21.5 + 31.5 * u,
      8.5 * math.sin(math.pi * (u)) + 2 + 1.5 * math.sin(u * 14 - t * 7 + 1),
    );
  }
  etek.close();
  c.drawPath(etek, Paint()..color = const Color(0x99D8B8A8));
  for (var i = 0; i < 5; i++) {
    final y = (i - 2) * 1.9;
    c.drawPath(
      Path()
        ..moveTo(15, y * 0.8)
        ..quadraticBezierTo(
          23,
          y * 1.3 + math.sin(t * 2.2 + i) * 1.4,
          30,
          y * 0.8 + 2 + math.sin(t * 2.2 + i * 0.8) * 2,
        ),
      _cizgi(const Color(0xFFB0806E), 2),
    );
  }
  c.drawOval(
    const Rect.fromLTRB(-20, -8, 12, 8),
    _boya(
      -8,
      8,
      const [Color(0xFFA06A58), Color(0xFFCC9C84), Color(0xFFE8D2BE)],
      const [0, 0.5, 1],
    ),
  );
  c.drawOval(
    const Rect.fromLTRB(7, -5.6, 19, 5.6),
    Paint()..color = const Color(0xFFB88672),
  );
  for (var i = 0; i < 6; i++) {
    final x = -15 + i * 4.4;
    c.drawLine(
      Offset(x, -5),
      Offset(x + 1.6, 3),
      _cizgi(const Color(0x55663428), 1.4),
    );
  }
  _goz(c, const Offset(13, -1), 1.9);
}

/// Denizatı: dik durur, sırt yüzgeci titreşir, kuyruğu kıvrık.
void paintDenizati(Canvas c, double t) {
  c.rotate(0.06 * math.sin(t * 1.4));
  c.drawPath(
    Path()
      ..moveTo(-4, -2)
      ..quadraticBezierTo(-10 - 1.2 * math.sin(t * 16), 1, -4.6, 6)
      ..close(),
    Paint()..color = const Color(0xAAF0D49A),
  );
  final renk = _boya(
    -16,
    18,
    const [Color(0xFFE2B460), Color(0xFFC08A3E), Color(0xFF7A5228)],
    const [0, 0.5, 1],
  );
  c.drawPath(
    Path()
      ..moveTo(0, -9)
      ..cubicTo(5.6, -5, 6.4, 3, 1.6, 8)
      ..cubicTo(-1, 11, -1.6, 14, 1, 16.4)
      ..cubicTo(3.4, 18, 5.6, 15.6, 3.8, 14)
      ..cubicTo(6.8, 15, 5.4, 20, 1, 19)
      ..cubicTo(-4.4, 17.6, -4.6, 12, -3, 8)
      ..cubicTo(-6, 3, -5.6, -4, -3, -9)
      ..close(),
    renk,
  );
  // Baş, boru ağız, taç.
  c.drawPath(
    Path()
      ..moveTo(-4, -10)
      ..quadraticBezierTo(-4.6, -16.4, 0.6, -16.4)
      ..quadraticBezierTo(4, -16, 5, -13)
      ..lineTo(11, -11.4)
      ..lineTo(10.7, -9.4)
      ..lineTo(4, -9.8)
      ..quadraticBezierTo(1, -7, -4, -10)
      ..close()
      ..moveTo(-3, -15)
      ..lineTo(-3.4, -19)
      ..lineTo(-0.8, -17)
      ..lineTo(0.6, -19.6)
      ..lineTo(1.6, -16)
      ..close(),
    renk,
  );
  for (var i = 0; i < 7; i++) {
    final y = -6 + i * 2.7;
    c.drawLine(
      Offset(-3.6, y),
      Offset(3.8 - i * 0.4, y + 0.8),
      _cizgi(const Color(0x555C3A18), 0.8),
    );
  }
  _goz(c, const Offset(1.6, -12.8), 1.3);
}

/// Yengeç: yan yan yürür, durunca kıskacını sallar.
void paintYengec(Canvas c, double t, double hiz) {
  final bacak = _cizgi(const Color(0xFF8A3A2A), 1.7);
  for (final s in const [-1.0, 1.0]) {
    for (var i = 0; i < 3; i++) {
      final a = math.sin(t * 9 * hiz + i * 2 + s) * 1.8 * hiz;
      c.drawPath(
        Path()
          ..moveTo(s * (4 + i), -4)
          ..lineTo(s * (9.4 + i * 1.6), -7 + i * 0.8 + a)
          ..lineTo(s * (11 + i * 1.8), 0.4),
        bacak,
      );
    }
    final k = (1 - hiz) * 2.6 * math.sin(t * 3 + s);
    c.drawLine(
      Offset(s * 6, -7),
      Offset(s * 11, -11 - k),
      _cizgi(const Color(0xFFA84A34), 2.4),
    );
    c.drawPath(
      Path()
        ..moveTo(s * 10, -11 - k)
        ..quadraticBezierTo(s * 15, -12 - k, s * 13, -18 - k)
        ..lineTo(s * 11.6, -14 - k)
        ..lineTo(s * 9.4, -17.4 - k)
        ..quadraticBezierTo(s * 7.4, -13 - k, s * 10, -11 - k)
        ..close(),
      Paint()..color = const Color(0xFFC05A3E),
    );
    c.drawLine(
      Offset(s * 2.2, -9),
      Offset(s * 2.6, -12.4),
      _cizgi(const Color(0xFF8A3A2A), 1),
    );
    c.drawCircle(
      Offset(s * 2.6, -12.8),
      1,
      Paint()..color = const Color(0xFF120A08),
    );
  }
  c.drawOval(
    const Rect.fromLTRB(-8, -10.4, 8, -1.6),
    _boya(-10, -2, const [Color(0xFFD8764E), Color(0xFF8E3C2A)]),
  );
}

/// Deniz kestanesi: dikenleri ağır ağır kımıldar.
void paintKestane(Canvas c, double t) {
  final d = Path();
  for (var i = 0; i < 19; i++) {
    final a =
        math.pi * (1.06 + 0.88 * i / 18) + 0.05 * math.sin(t * 0.9 + i * 1.7);
    final u = Offset(math.cos(a), math.sin(a));
    final b = 9.5 + (i * 7 % 5) * 0.9;
    d
      ..moveTo(u.dx * 3, -3 + u.dy * 3)
      ..lineTo(u.dx * b, -3 + u.dy * b);
  }
  c.drawPath(d, _cizgi(const Color(0xFF3A2A44), 1.1));
  c.drawOval(
    const Rect.fromLTRB(-5.4, -7.6, 5.4, 1.4),
    _boya(-8, 1, const [Color(0xFF6A5078), Color(0xFF1E1428)]),
  );
}

// ------------------------------------------------------------ uzaktakiler

/// Uzakta ışıldayan büyük sürüler ve derinde Ker Balık. Resiflerin önünde,
/// kayaların arkasında.
class UzakDeniz extends Component with HasGameReference<GolgeGame> {
  UzakDeniz(this.yuzey) : super(priority: -4);

  final double yuzey;
  double _t = 0;

  @override
  void update(double dt) => _t += dt;

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    if (v.bottom < yuzey + 60) return;
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(v.left, yuzey + 6, v.right, v.bottom));
    for (final a in game.level.airRects) {
      if (a.overlaps(v)) canvas.clipRect(a, clipOp: ClipOp.difference);
    }
    _kerBalik(canvas, v);
    _suruler(canvas, v);
    canvas.restore();
  }

  /// Sürü: hep birlikte dönen yüzlerce küçük balık; dönerken yanar.
  void _suruler(Canvas canvas, Rect v) {
    const ara = 980.0;
    for (var i = (v.left / ara).floor() - 1; i * ara < v.right + 300; i++) {
      final tohum = (i * 7919) & 0xff;
      final y = yuzey + 170 + (tohum % 7) * 95.0;
      final a = _t * 0.13 + tohum;
      final m = Offset(
        i * ara + 490 + math.sin(a) * 260,
        y + math.sin(a * 1.7) * 46,
      );
      if (m.dx < v.left - 260 ||
          m.dx > v.right + 260 ||
          m.dy > v.bottom + 90 ||
          m.dy < v.top - 90) {
        continue;
      }
      final yon = math.cos(a) < 0 ? -1.0 : 1.0;
      final koyu = Path(), parlak = Path();
      for (var k = 0; k < 90; k++) {
        final b = k * 2.399963 + _t * 0.10;
        final r = math.sqrt(k / 90);
        final dal = math.sin(_t * 0.7 + r * 5 + k * 0.05);
        final o =
            m +
            Offset(
              math.cos(b) * r * 150 + dal * 8,
              math.sin(b) *
                  r *
                  (40 + 14 * math.sin(_t * 0.4 + math.cos(b) * 2)),
            );
        final p = math.sin(o.dx * 0.035 - _t * 1.8 + o.dy * 0.05) > 0.55
            ? parlak
            : koyu;
        p.addPolygon([
          o.translate(yon * 4.6, 0),
          o.translate(0, -1.5),
          o.translate(-yon * 3.2, -0.2),
          o.translate(-yon * 5.4, -1.8),
          o.translate(-yon * 5.4, 1.8),
          o.translate(-yon * 3.2, 0.2),
          o.translate(0, 1.5),
        ], true);
      }
      canvas.drawPath(koyu, Paint()..color = const Color(0x8C16404A));
      canvas.drawPath(parlak, Paint()..color = const Color(0xB3BCE6DE));
    }
  }

  /// Ker Balık: yeri sırtında taşıyan dev balık. Yalnız derinde, ağır ağır
  /// geçer; pulları kilim gibi baklava dizilidir.
  void _kerBalik(Canvas canvas, Rect v) {
    final derin = v.center.dy - yuzey;
    final gor = ((derin - 330) / 260).clamp(0.0, 1.0);
    if (gor <= 0) return;
    const sure = 74.0;
    final u = (_t / sure + 0.30) % 1.0;
    final x = v.left - 520 + (v.width + 1040) * u - (v.left * 0.15) % 60;
    final y = v.top + v.height * 0.40 + 16 * math.sin(_t * 0.3);
    canvas.save();
    canvas.translate(x, y);
    final sal = math.sin(_t * 0.9) * 26;
    final g = Path()
      ..moveTo(330, 10)
      ..cubicTo(300, -70, 180, -122, 30, -118)
      ..cubicTo(-120, -112, -220, -50, -310, -16)
      ..lineTo(-420, -104 + sal)
      ..quadraticBezierTo(-376, 0 + sal * 0.4, -424, 98 + sal)
      ..lineTo(-310, 20)
      ..cubicTo(-210, 66, -90, 108, 40, 104)
      ..cubicTo(190, 98, 296, 66, 330, 10)
      ..close()
      ..moveTo(60, -116)
      ..quadraticBezierTo(-10, -190, -110, -176)
      ..quadraticBezierTo(-80, -140, -96, -96)
      ..close()
      ..moveTo(70, 100)
      ..quadraticBezierTo(20, 168 + sal * 0.4, -50, 176 + sal * 0.4)
      ..quadraticBezierTo(-20, 130, -10, 100)
      ..close();
    canvas.drawPath(
      g,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -150),
          const Offset(0, 130),
          [
            const Color(0xFF3E7480).withValues(alpha: 0.42 * gor),
            const Color(0xFF041A24).withValues(alpha: 0.62 * gor),
          ],
        ),
    );
    final iz = _cizgi(
      const Color(0xFFB8E6DC).withValues(alpha: 0.17 * gor),
      1.6,
    );
    final pul = Path();
    for (var i = 0; i < 9; i++) {
      for (var k = -2; k <= 2; k++) {
        final px = 170.0 - i * 46 - (k.isOdd ? 23 : 0);
        final dar = 1 - math.pow((px - 30).abs() / 330, 2);
        final py = k * 34.0 * dar;
        final b = 15.0 * dar;
        if (b < 4) continue;
        for (final o in const [1.0, 0.45]) {
          pul
            ..moveTo(px + b * 1.3 * o, py)
            ..lineTo(px, py - b * o)
            ..lineTo(px - b * 1.3 * o, py)
            ..lineTo(px, py + b * o)
            ..close();
        }
      }
    }
    canvas.drawPath(pul, iz);
    canvas.drawPath(
      Path()
        ..moveTo(214, -78)
        ..quadraticBezierTo(180, 0, 214, 72),
      iz,
    );
    canvas.drawCircle(
      const Offset(262, -22),
      9,
      Paint()..color = const Color(0xFFE8D9A0).withValues(alpha: 0.42 * gor),
    );
    canvas.drawCircle(
      const Offset(264, -22),
      4.4,
      Paint()..color = const Color(0xFF041218).withValues(alpha: 0.7 * gor),
    );
    canvas.restore();
  }
}
