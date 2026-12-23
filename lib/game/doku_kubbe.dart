// XXI · Kubbenin Kaburgaları: Sâye gerçekten Kubbe-i Hadrâ'nın gövdesine
// tırmanır. Dilimli, turkuaz çinili silindir gövde; üstünde kıvrım kuşağı,
// karlı saçak ve dilimli külah, tepesinde alem. Kandilcilerin ustayı
// yukarı çıkarırken kurduğu ahşap iskele külahla terası birleştirir.
// Dünyaya sabittir: raflar gövdenin önünde durur.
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

const _acik = Color(0xFF3F8F86);
const _orta = Color(0xFF1F5E5A);
const _koyu = Color(0xFF0C2B2E);
const _lacivert = Color(0xFF14264A);
const _altin = Color(0xFFC8A45C);
const _kar = Color(0xFFA9B8D4);
const _ay = Color(0xFFBFD0F0);

Paint _cizgi(Color c, double w, [double a = 1]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = w
  ..color = c.withValues(alpha: a);

class YesilKubbe extends Component with HasGameReference<GolgeGame> {
  YesilKubbe() : super(priority: -1);

  /// Gövdenin ekseni, yarıçapı; saçağın, külah tepesinin ve zeminin yeri.
  static const double eksen = 231.5 * kTile;
  static const double yari = 25.5 * kTile;
  static const double sacak = 22 * kTile + 0.0;
  static const double tepe = 1.4 * kTile;
  static const double zemin = 52 * kTile + 0.0;

  /// Ustanın terasını taşıyan duvarın ilk sütunu.
  static const int teras = 258;

  static const _dilim = 16;

  Baski? _kusak, _tas;

  @override
  void onRemove() {
    _kusak?.dispose();
    _tas?.dispose();
    _kusak = _tas = null;
    super.onRemove();
  }

  /// Silindirin üstünde i. dilimin sınırı (-1..1): kenarlarda daralır.
  static double _sinir(int i) => math.sin((i / _dilim - 0.5) * math.pi);

  @override
  void render(Canvas canvas) {
    final v = game.camera.visibleWorldRect;
    if (v.right < eksen - yari - 80) return;
    _terasDuvari(canvas, v);
    _iskele(canvas, v);
    _govde(canvas, v);
    _kulah(canvas, v);
  }

  Color _isik(double u, double ic) {
    // Ay sağda: gövdenin sağ yanı aydınlık. [ic] dilimin kendi bombesi.
    final k = (0.5 + 0.5 * math.sin(u * 1.25 + 0.35)) * 0.7 + ic * 0.3;
    return k < 0.5
        ? Color.lerp(_koyu, _orta, k * 2)!
        : Color.lerp(_orta, _acik, (k - 0.5) * 2)!;
  }

  void _govde(Canvas c, Rect v) {
    final ust = math.max(sacak, v.top - 10),
        alt = math.min(zemin, v.bottom + 10);
    if (alt <= ust) return;
    for (var i = 0; i < _dilim; i++) {
      final a = eksen + yari * _sinir(i), b = eksen + yari * _sinir(i + 1);
      if (b < v.left || a > v.right) continue;
      final u = _sinir(i);
      final r = Rect.fromLTRB(a, ust, b + 0.6, alt);
      c
        ..drawRect(
          r,
          Paint()
            ..shader = Gradient.linear(
              r.centerLeft,
              r.centerRight,
              [_isik(u, 0), _isik(u, 0.75), _isik(u, 1), _isik(u, 0.1)],
              const [0, 0.4, 0.72, 1],
            ),
        )
        ..drawLine(
          Offset(a, ust),
          Offset(a, alt),
          _cizgi(const Color(0xFF061618), 3, 0.7),
        )
        ..drawLine(
          Offset(a + 3, ust),
          Offset(a + 3, alt),
          _cizgi(_ay, 1, 0.12),
        );
      // Çini sıraları: her dilimde kendi bombesiyle.
      final derz = _cizgi(const Color(0xFF07201F), 1, 0.4);
      for (var y = (ust / 26).ceil() * 26.0; y < alt; y += 26) {
        c.drawPath(
          Path()
            ..moveTo(a, y)
            ..quadraticBezierTo((a + b) / 2, y + 5, b, y),
          derz,
        );
        // Tek tük dökülmüş ya da açık çini.
        final h = _hash(i * 97 + (y ~/ 26), 3);
        if (h > 0.86) {
          final x = a + (b - a) * _hash(i + (y ~/ 26) * 7, 4) * 0.7;
          c.drawRect(
            Rect.fromLTWH(x, y + 3, (b - a) * 0.22, 20),
            Paint()..color = (h > 0.94 ? _koyu : _acik).withValues(alpha: 0.4),
          );
        }
      }
    }
    // Pencereler: içerideki kandillerin ışığı.
    for (final (i, y) in const [
      (4, 1090.0),
      (7, 1090.0),
      (10, 1090.0),
      (13, 1090.0),
      (5, 1306.0),
      (9, 1306.0),
    ]) {
      final a = eksen + yari * _sinir(i), b = eksen + yari * _sinir(i + 1);
      final x = (a + b) / 2, w = (b - a) * 0.42;
      if (x + 90 < v.left ||
          x - 90 > v.right ||
          y < v.top - 90 ||
          y - 120 > v.bottom) {
        continue;
      }
      final p = Path()
        ..moveTo(x - w / 2, y)
        ..lineTo(x - w / 2, y - 48)
        ..quadraticBezierTo(x - w / 2, y - 72, x, y - 84)
        ..quadraticBezierTo(x + w / 2, y - 72, x + w / 2, y - 48)
        ..lineTo(x + w / 2, y)
        ..close();
      final o = Offset(x, y - 40);
      c
        ..drawCircle(
          o,
          96,
          Paint()
            ..shader = Gradient.radial(o, 96, const [
              Color(0x55FFC27A),
              Color(0x00FFC27A),
            ]),
        )
        ..drawPath(p, Paint()..color = const Color(0xFFC88A4C))
        ..drawPath(p, _cizgi(_lacivert, 6))
        ..drawPath(p, _cizgi(_altin, 1.4, 0.7));
      for (var q = y - 14; q > y - 74; q -= 16) {
        c.drawLine(
          Offset(x - w / 2, q),
          Offset(x + w / 2, q),
          _cizgi(const Color(0xFF3A2414), 1.6),
        );
      }
      c.drawLine(
        Offset(x, y),
        Offset(x, y - 80),
        _cizgi(const Color(0xFF3A2414), 1.6),
      );
    }
    // Lacivert kuşak: saçağın altında kıvrım süsü.
    _kusakCiz(c, v, sacak + 34, 74);
    _kusakCiz(c, v, zemin - 330, 44);
    // Kare kaide.
    final k = Rect.fromLTRB(
      eksen - yari - 34,
      zemin - 190,
      eksen + yari + 34,
      zemin,
    );
    if (k.overlaps(v)) {
      _taslar(c, k, v);
      _karUst(c, k.left - 4, k.right + 4, k.top);
    }
    // Kenarlar: solda gölge, sağda ay ışığı.
    c
      ..drawRect(
        Rect.fromLTRB(eksen - yari, ust, eksen - yari + 150, alt),
        Paint()
          ..shader = Gradient.linear(
            Offset(eksen - yari, 0),
            Offset(eksen - yari + 150, 0),
            const [Color(0xB0060E14), Color(0x00060E14)],
          ),
      )
      ..drawLine(
        Offset(eksen + yari - 1, ust),
        Offset(eksen + yari - 1, alt),
        _cizgi(_ay, 2, 0.45),
      );
  }

  void _kusakCiz(Canvas c, Rect v, double y, double boy) {
    if (y > v.bottom || y + boy < v.top) return;
    final r = Rect.fromLTRB(eksen - yari, y, eksen + yari, y + boy);
    c
      ..drawRect(r, Paint()..color = _lacivert)
      ..drawLine(r.topLeft, r.topRight, _cizgi(_altin, 2.4, 0.75))
      ..drawLine(r.bottomLeft, r.bottomRight, _cizgi(_altin, 2.4, 0.75));
    final b = _kusak ??= Baski(const Rect.fromLTRB(0, 0, 160, 74), (c) {
      final p = _cizgi(const Color(0xFFD8E4EC), 2.6, 0.75);
      c.drawPath(
        Path()
          ..moveTo(0, 37)
          ..cubicTo(26, 4, 54, 4, 80, 37)
          ..cubicTo(106, 70, 134, 70, 160, 37),
        p,
      );
      for (final (x, s) in const [(40.0, 1.0), (120.0, -1.0)]) {
        final sar = Path()..moveTo(x + 24, 37 + s * 8);
        for (var k = 1; k <= 15; k++) {
          final a = s * (0.5 + k * 0.42);
          final m = 17 * (1 - k / 18);
          sar.lineTo(x + math.cos(a) * m, 37 + s * 8 + math.sin(a) * m);
        }
        c
          ..drawPath(sar, p)
          ..drawCircle(
            Offset(x, 37 + s * 8),
            4,
            Paint()..color = _altin.withValues(alpha: 0.9),
          );
      }
      for (final x in const [0.0, 80.0, 160.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, 20)
            ..quadraticBezierTo(x + 10, 37, x, 54)
            ..quadraticBezierTo(x - 10, 37, x, 20),
          Paint()..color = _altin.withValues(alpha: 0.7),
        );
      }
    });
    // Kuşak da silindirle birlikte kenarlarda sıkışır.
    c
      ..save()
      ..clipRect(r);
    for (var i = 0; i < _dilim; i++) {
      final a = eksen + yari * _sinir(i), d = eksen + yari * _sinir(i + 1);
      if (d < v.left || a > v.right) continue;
      c
        ..save()
        ..translate(a, y)
        ..scale((d - a) / 160, boy / 74);
      b.draw(c);
      c.restore();
    }
    c
      ..drawRect(
        r,
        Paint()
          ..shader = Gradient.linear(
            r.centerLeft,
            r.centerRight,
            const [Color(0xC0060E14), Color(0x30060E14), Color(0x00060E14)],
            const [0, 0.35, 1],
          ),
      )
      ..restore();
  }

  void _kulah(Canvas c, Rect v) {
    if (v.top > sacak + 40) return;
    const t = Offset(eksen, tepe);
    const en = yari + 26;
    for (var i = 0; i < _dilim; i++) {
      final a = Offset(eksen + en * _sinir(i), sacak);
      final b = Offset(eksen + en * _sinir(i + 1), sacak);
      if (math.max(b.dx, t.dx) < v.left || math.min(a.dx, t.dx) > v.right) {
        continue;
      }
      final u = _sinir(i);
      final p = Path()
        ..moveTo(t.dx, t.dy)
        ..lineTo(a.dx, a.dy)
        ..quadraticBezierTo((a.dx + b.dx) / 2, sacak + 16, b.dx + 0.6, b.dy)
        ..close();
      c
        ..drawPath(
          p,
          Paint()
            ..shader = Gradient.linear(
              a,
              b + const Offset(1, 0),
              [_isik(u, 0), _isik(u, 0.9), _isik(u, 0.2)],
              const [0, 0.6, 1],
            ),
        )
        ..drawLine(t, a, _cizgi(const Color(0xFF061618), 3, 0.7));
      for (var k = 1; k < 26; k++) {
        final q = k / 26;
        final l = Offset.lerp(t, a, q)!, r = Offset.lerp(t, b, q)!;
        c.drawPath(
          Path()
            ..moveTo(l.dx, l.dy)
            ..quadraticBezierTo((l.dx + r.dx) / 2, l.dy + 6 * q, r.dx, r.dy),
          _cizgi(const Color(0xFF07201F), 1, 0.36),
        );
      }
      // Rüzgârın bıraktığı kar: dilim aralarında, aşağı doğru çoğalır.
      final s0 = Offset.lerp(t, a, 0.6 + 0.2 * _hash(i, 9))!;
      final kar = Path()
        ..moveTo(s0.dx, s0.dy)
        ..quadraticBezierTo(
          (s0.dx + a.dx) / 2,
          (s0.dy + a.dy) / 2,
          a.dx,
          a.dy + 2,
        )
        ..lineTo(a.dx + (b.dx - a.dx) * 0.24, a.dy + 6)
        ..quadraticBezierTo(
          (s0.dx + a.dx) / 2 + (b.dx - a.dx) * 0.05,
          (s0.dy + a.dy) / 2,
          s0.dx,
          s0.dy,
        )
        ..close();
      c.drawPath(
        kar,
        Paint()
          ..shader = Gradient.linear(s0, a, [
            _kar.withValues(alpha: 0),
            _kar.withValues(alpha: 0.6),
          ]),
      );
    }
    _karUst(c, eksen - en - 4, eksen + en + 4, sacak + 12);
    c.drawRect(
      const Rect.fromLTRB(eksen - en, sacak + 12, eksen + en, sacak + 26),
      Paint()..color = _koyu,
    );
    // Alem: üst üste küreler (tepesi haritanın üstünde kalır).
    c.drawLine(t, t.translate(0, -60), _cizgi(_altin, 4));
    for (final (dy, r) in const [(-6.0, 11.0), (-26.0, 8.0), (-42.0, 5.5)]) {
      c
        ..drawCircle(t.translate(0, dy), r, Paint()..color = _altin)
        ..drawCircle(
          t.translate(r * 0.3, dy - r * 0.3),
          r * 0.3,
          Paint()..color = const Color(0xFFFFEFC0),
        );
    }
  }

  /// Kesme taş yüzey: bir kez basılan 192'lik döşeme.
  void _taslar(Canvas c, Rect r, Rect v) {
    final b = _tas ??= Baski(const Rect.fromLTRB(0, 0, 192, 192), (c) {
      c.drawRect(
        const Rect.fromLTRB(0, 0, 192, 192),
        Paint()..color = const Color(0xFF1D2740),
      );
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 4; x++) {
          final k = _hash(y * 5 + x, 12);
          final q = Rect.fromLTWH(
            x * 48.0 + (y.isOdd ? -24 : 0),
            y * 24.0,
            47,
            23,
          );
          for (final d in const [0.0, 192.0]) {
            c.drawRect(
              q.translate(d, 0),
              Paint()
                ..color = Color.lerp(
                  const Color(0xFF1E2944),
                  const Color(0xFF33405F),
                  k,
                )!,
            );
          }
        }
      }
    }, olcek: 1.4);
    c
      ..save()
      ..clipRect(r);
    for (var y = r.top; y < r.bottom; y += 192) {
      if (y > v.bottom || y + 192 < v.top) continue;
      for (var x = r.left; x < r.right; x += 192) {
        if (x > v.right || x + 192 < v.left) continue;
        c
          ..save()
          ..translate(x, y);
        b.draw(c);
        c.restore();
      }
    }
    c.restore();
  }

  void _karUst(Canvas c, double x0, double x1, double y) {
    final p = Path()..moveTo(x0, y + 4);
    for (var x = x0; x <= x1; x += 9) {
      p.lineTo(x, y - 5 - math.sin(x * 0.11) * 2.4);
    }
    c.drawPath(
      p
        ..lineTo(x1, y + 4)
        ..close(),
      Paint()..color = _kar,
    );
  }

  /// Terasın altındaki yapı: dergâhın yüksek duvarı.
  void _terasDuvari(Canvas c, Rect v) {
    final r = Rect.fromLTRB(
      teras * kTile + 8.0,
      12 * kTile + 0.0,
      311 * kTile + 0.0,
      zemin,
    );
    if (!r.overlaps(v)) return;
    _taslar(c, r, v);
    for (var y = r.top + 230; y < r.bottom - 100; y += 330) {
      for (var x = r.left + 150; x < r.right - 60; x += 260) {
        if (x > v.right + 80 ||
            x < v.left - 80 ||
            y > v.bottom + 60 ||
            y < v.top - 120) {
          continue;
        }
        final yanik = _hash((x + y * 3).round(), 21) > 0.55;
        final p = Path()
          ..moveTo(x - 20, y)
          ..lineTo(x - 20, y - 54)
          ..quadraticBezierTo(x - 18, y - 78, x, y - 88)
          ..quadraticBezierTo(x + 18, y - 78, x + 20, y - 54)
          ..lineTo(x + 20, y)
          ..close();
        if (yanik) {
          final o = Offset(x, y - 40);
          c.drawCircle(
            o,
            90,
            Paint()
              ..shader = Gradient.radial(o, 90, const [
                Color(0x44FFC27A),
                Color(0x00FFC27A),
              ]),
          );
        }
        c
          ..drawPath(
            p,
            Paint()
              ..color = yanik
                  ? const Color(0xFFB87E46)
                  : const Color(0xFF080C18),
          )
          ..drawPath(p, _cizgi(const Color(0xFF46557A), 4));
      }
    }
    c.drawLine(r.topLeft, r.bottomLeft, _cizgi(const Color(0xFF060A14), 6));
  }

  /// İskele: külah ile teras arasında direkler, çaprazlar, bağ ipleri.
  void _iskele(Canvas c, Rect v) {
    const x0 = 242 * kTile + 0.0, x1 = teras * kTile + 10.0;
    const y0 = 11 * kTile + 0.0, y1 = 52 * kTile + 0.0;
    if (v.right < x0 || v.left > x1) return;
    const ahsap = Color(0xFF2A1C14);
    const kenar = Color(0xFF7A5A40);
    const goz = 5.2 * kTile;
    void direk(Offset a, Offset b, double w) => c
      ..drawLine(a, b, _cizgi(ahsap, w))
      ..drawLine(
        a.translate(w * 0.3, 0),
        b.translate(w * 0.3, 0),
        _cizgi(kenar, 1.2, 0.5),
      );
    for (var x = x0; x <= x1; x += goz) {
      direk(Offset(x, y0), Offset(x, y1), 9);
    }
    for (var y = y0 + 40; y < y1; y += goz) {
      if (y > v.bottom + goz || y < v.top - goz) continue;
      direk(Offset(x0 - 14, y), Offset(x1, y), 6);
      for (var x = x0; x + goz <= x1 + 4; x += goz) {
        final ters = ((x + y) / goz).round().isEven;
        direk(
          Offset(ters ? x : x + goz, y),
          Offset(ters ? x + goz : x, y + goz),
          4.5,
        );
        c.drawCircle(Offset(x, y), 7, Paint()..color = const Color(0xFF6A5034));
      }
    }
  }
}
