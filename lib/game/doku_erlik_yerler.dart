// Erlik'in katı boş bir karanlık değil: Altay anlatılarındaki demir saray,
// boğa boynuzlu kara kapı, ölmüş devin kaburgaları ve dallarında kut
// kafesleri asılı kuru ağaç. Hepsi mor karanlıkta, yalnız kenarları ırmağın
// soğuk ışığını alır.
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

const _govde = Color(0xFF241A38);
const _koyu = Color(0xFF100A1C);
const _kenar = Color(0xFF8A78BC);
const _mor = Color(0xFFB08AF0);
const _kut = Color(0xFFFFC890);

Paint _dolgu(Rect b) => Paint()
  ..shader = Gradient.linear(
    b.topRight,
    b.bottomLeft,
    const [Color(0xFF3A2C58), _govde, _koyu],
    const [0, 0.4, 1],
  );

Paint _cizgi(double w, [double a = 0.45]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = w
  ..color = _kenar.withValues(alpha: a);

void _isik(Canvas c, Offset o, double r, Color renk, double a) => c.drawCircle(
  o,
  r,
  Paint()
    ..shader = Gradient.radial(o, r, [
      renk.withValues(alpha: a),
      renk.withValues(alpha: 0),
    ]),
);

/// Kara Kapı: iki demir kanat, üstünde boğa başı ve hilal boynuzlar.
void _karaKapi(Canvas c) {
  const b = Rect.fromLTRB(-190, -360, 190, 0);
  for (final s in const [-1.0, 1.0]) {
    final d = Rect.fromLTRB(s < 0 ? -190 : 120, -372, s < 0 ? -120 : 190, 0);
    c.drawRect(d, _dolgu(d));
    c.drawRect(d, _cizgi(1.4, 0.35));
    for (var y = -350.0; y < -10; y += 34) {
      c.drawLine(Offset(d.left, y), Offset(d.right, y), _cizgi(1, 0.18));
    }
  }
  final kemer = Path()
    ..moveTo(-128, 0)
    ..lineTo(-128, -230)
    ..quadraticBezierTo(-120, -322, 0, -340)
    ..quadraticBezierTo(120, -322, 128, -230)
    ..lineTo(128, 0)
    ..close();
  c.drawPath(kemer, Paint()..color = const Color(0xFF0A0612));
  c.save();
  c.clipPath(kemer);
  for (final s in const [-1.0, 1.0]) {
    final k = Rect.fromLTRB(s < 0 ? -126 : 5, -340, s < 0 ? -5 : 126, 0);
    c.drawRect(k, _dolgu(b));
    for (var r = 0; r < 7; r++) {
      final y = -22.0 - r * 46;
      c.drawLine(Offset(k.left, y), Offset(k.right, y), _cizgi(4, 0.13));
      for (var i = 0; i < 4; i++) {
        c.drawCircle(
          Offset(k.left + 16 + i * 29, y),
          3.2,
          Paint()..color = _kenar.withValues(alpha: 0.42),
        );
      }
    }
    // Kapı halkası.
    c.drawCircle(Offset(s * 26, -128), 15, _cizgi(4, 0.5));
  }
  // Aralıktan sızan ışık.
  c.drawRect(
    const Rect.fromLTRB(-4, -330, 4, 0),
    Paint()..color = _mor.withValues(alpha: 0.65),
  );
  _isik(c, const Offset(0, -120), 150, _mor, 0.3);
  c.restore();
  c.drawPath(kemer, _cizgi(2.4, 0.5));
  // Boğa başı.
  final bas = Path()
    ..moveTo(-36, -398)
    ..quadraticBezierTo(-34, -352, -15, -330)
    ..quadraticBezierTo(0, -318, 15, -330)
    ..quadraticBezierTo(34, -352, 36, -398)
    ..quadraticBezierTo(0, -416, -36, -398)
    ..close();
  c.drawPath(bas, _dolgu(const Rect.fromLTRB(-40, -416, 40, -318)));
  c.drawPath(bas, _cizgi(1.8, 0.55));
  for (final s in const [-1.0, 1.0]) {
    final boynuz = Path()
      ..moveTo(s * 30, -404)
      ..cubicTo(s * 92, -404, s * 132, -440, s * 118, -500)
      ..cubicTo(s * 112, -452, s * 78, -432, s * 26, -424)
      ..close();
    c.drawPath(boynuz, _dolgu(const Rect.fromLTRB(-130, -500, 130, -400)));
    c.drawPath(boynuz, _cizgi(1.8, 0.6));
    c.drawOval(
      Rect.fromCenter(center: Offset(s * 17, -378), width: 13, height: 6),
      Paint()..color = _mor.withValues(alpha: 0.95),
    );
    _isik(c, Offset(s * 17, -378), 26, _mor, 0.45);
  }
}

/// Ölmüş devin kaburgaları: omurga yukarıda, kemikler yere inen kemerler.
void _kaburga(Canvas c) {
  final omurga = <Offset>[
    for (var i = 0; i <= 14; i++)
      Offset(
        -300.0 + i * 43,
        -262 - 46 * math.sin(math.pi * i / 14) + (i > 11 ? (i - 11) * 16 : 0),
      ),
  ];
  for (var i = 1; i < 12; i++) {
    final o = omurga[i];
    for (final on in const [false, true]) {
      final w = 74.0 * (0.62 + 0.38 * math.sin(math.pi * i / 12));
      final s = on ? 1.0 : -0.7;
      final p = Path()
        ..moveTo(o.dx, o.dy)
        ..cubicTo(
          o.dx + s * w,
          o.dy + 40,
          o.dx + s * w * 1.05,
          -90,
          o.dx + s * w * 0.35 + (_hash(i, 4) - 0.5) * 12,
          -4 - 60 * _hash(i, on ? 5 : 6),
        );
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = on ? 11 : 7
          ..color = on ? const Color(0xFF372A54) : const Color(0xFF1A1229),
      );
      if (on) c.drawPath(p.shift(const Offset(3.4, -1)), _cizgi(1.5, 0.45));
    }
  }
  for (final o in omurga) {
    final p = Path()
      ..moveTo(o.dx - 19, o.dy + 9)
      ..lineTo(o.dx - 13, o.dy - 9)
      ..lineTo(o.dx - 2, o.dy - 25)
      ..lineTo(o.dx + 13, o.dy - 9)
      ..lineTo(o.dx + 19, o.dy + 9)
      ..close();
    c.drawPath(p, Paint()..color = const Color(0xFF372A54));
    c.drawPath(p, _cizgi(1.3, 0.45));
  }
  // Kafatası: yere yaslı, göz çukurunda soluk ışık.
  final k = Path()
    ..moveTo(302, -6)
    ..cubicTo(286, -92, 336, -158, 404, -148)
    ..cubicTo(462, -140, 484, -92, 470, -62)
    ..lineTo(494, -40)
    ..lineTo(486, -8)
    ..close();
  c.drawPath(k, _dolgu(const Rect.fromLTRB(300, -158, 494, 0)));
  c.drawPath(k, _cizgi(2, 0.5));
  c.drawOval(
    const Rect.fromLTRB(388, -108, 436, -66),
    Paint()..color = const Color(0xFF08050F),
  );
  _isik(c, const Offset(412, -86), 34, _mor, 0.5);
  for (var i = 0; i < 6; i++) {
    c.drawLine(
      Offset(420.0 + i * 12, -34),
      Offset(418.0 + i * 12, -14),
      _cizgi(2, 0.4),
    );
  }
}

/// Demir saray: kat kat burçlar, mazgallarda mor ışık, önünde asma köprü.
void _saray(Canvas c) {
  void burc(double x, double w, double h, int t) {
    final r = Rect.fromLTRB(x - w / 2, -h, x + w / 2, 0);
    final p = Path()
      ..addRect(r)
      ..moveTo(r.left - 7, -h)
      ..lineTo(x, -h - w * 2.1)
      ..lineTo(r.right + 7, -h)
      ..close();
    c.drawPath(p, _dolgu(Rect.fromLTRB(r.left, -h - w * 2, r.right, 0)));
    c.drawPath(p, _cizgi(1.3, 0.34));
    c.drawLine(
      Offset(r.right - 1, -h),
      Offset(r.right - 1, -8),
      _cizgi(1.8, 0.36),
    );
    for (var y = -h + 26, k = 0; y < -40; y += 42, k++) {
      if (_hash(t * 9 + k, 7) < 0.35) continue;
      final m = Rect.fromCenter(center: Offset(x, y), width: 5, height: 17);
      c.drawRRect(
        RRect.fromRectAndRadius(m, const Radius.circular(2.5)),
        Paint()..color = _mor.withValues(alpha: 0.85),
      );
      _isik(c, Offset(x, y), 20, _mor, 0.32);
    }
  }

  for (final (i, (x, w, h)) in const [
    (-330.0, 40.0, 130.0),
    (330.0, 40.0, 140.0),
    (-250.0, 46.0, 196.0),
    (252.0, 46.0, 188.0),
    (-168.0, 52.0, 262.0),
    (170.0, 52.0, 254.0),
    (-86.0, 56.0, 330.0),
    (88.0, 56.0, 318.0),
    (0.0, 74.0, 412.0),
  ].indexed) {
    burc(x, w, h, i);
  }
  const sur = Rect.fromLTRB(-392, -84, 392, 0);
  c.drawRect(sur, _dolgu(sur));
  for (var x = -390.0; x < 388; x += 26) {
    c.drawRect(Rect.fromLTWH(x, -97, 15, 14), Paint()..color = _govde);
  }
  c.drawLine(const Offset(-392, -84), const Offset(392, -84), _cizgi(1.4, 0.3));
  final kapi = Path()
    ..moveTo(-33, 0)
    ..lineTo(-33, -52)
    ..quadraticBezierTo(0, -112, 33, -52)
    ..lineTo(33, 0)
    ..close();
  c.drawPath(kapi, Paint()..color = const Color(0xFF07040D));
  c.drawPath(kapi, _cizgi(2, 0.6));
  _isik(c, const Offset(0, -34), 74, _mor, 0.34);
}

/// Kut ağacı: yaprağı olmayan ulu ağaç; dallarında çalınmış kutların
/// kafesleri, her birinde küçük ılık bir ışık.
void _kutAgaci(Canvas c) {
  void dal(Offset o, double a, double boy, double w, int t) {
    if (boy < 16) return;
    final m =
        o +
        Offset(math.cos(a), math.sin(a)) * boy * 0.55 +
        Offset(_hash(t, 8) * 14 - 7, 0);
    final u = o + Offset(math.cos(a + 0.12), math.sin(a + 0.12)) * boy;
    final p = Path()
      ..moveTo(o.dx, o.dy)
      ..quadraticBezierTo(m.dx, m.dy, u.dx, u.dy);
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w
        ..color = const Color(0xFF241938),
    );
    c.drawPath(p.shift(Offset(w * 0.32, -w * 0.12)), _cizgi(1.2, 0.36));
    final n = t < 40 ? 3 : 2;
    for (var i = 0; i < n; i++) {
      final f = (i - (n - 1) / 2) * 0.72 + (_hash(t * 5 + i, 9) - 0.5) * 0.4;
      dal(
        u,
        a + f,
        boy * (0.62 + 0.12 * _hash(t + i, 10)),
        w * 0.62,
        t * 3 + i + 1,
      );
    }
  }

  dal(const Offset(0, 4), -math.pi / 2 - 0.06, 158, 40, 1);
  for (final s in const [-1.0, 1.0]) {
    for (var i = 0; i < 3; i++) {
      c.drawPath(
        Path()
          ..moveTo(s * 12, -26)
          ..quadraticBezierTo(
            s * (34 + i * 16),
            -20 + i * 5,
            s * (62 + i * 34),
            4,
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 11.0 - i * 3
          ..color = const Color(0xFF241938),
      );
    }
  }
  for (final (i, (x, y, ip)) in const [
    (-168.0, -246.0, 62.0),
    (-112.0, -318.0, 96.0),
    (-52.0, -262.0, 74.0),
    (22.0, -344.0, 118.0),
    (84.0, -268.0, 70.0),
    (142.0, -300.0, 104.0),
    (190.0, -232.0, 52.0),
  ].indexed) {
    c.drawLine(Offset(x, y), Offset(x, y + ip), _cizgi(1.4, 0.5));
    final o = Offset(x, y + ip + 15);
    final kf = Path()
      ..moveTo(o.dx - 11, o.dy + 14)
      ..lineTo(o.dx - 11, o.dy - 5)
      ..quadraticBezierTo(o.dx, o.dy - 20, o.dx + 11, o.dy - 5)
      ..lineTo(o.dx + 11, o.dy + 14)
      ..close();
    final yanik = i.isOdd || i == 0;
    if (yanik) _isik(c, o, 44, _kut, 0.42);
    c.drawPath(kf, Paint()..color = const Color(0x99100A1C));
    if (yanik) c.drawCircle(o, 3.6, Paint()..color = const Color(0xFFFFE8C4));
    c.drawPath(kf, _cizgi(1.5, 0.75));
    for (final dx in const [-5.0, 0.0, 5.0]) {
      c.drawLine(
        Offset(o.dx + dx, o.dy + 14),
        Offset(o.dx + dx, o.dy - 11),
        _cizgi(1.1, 0.7),
      );
    }
  }
}

/// Yer: (tür, sütun, satır, kayma, boy).
class ErlikYerleri extends Component with HasGameReference<GolgeGame> {
  ErlikYerleri(this.yerler) : super(priority: -1);

  final List<(int, int, int, double, double)> yerler;

  static final _tur = <(void Function(Canvas), Rect)>[
    (_karaKapi, const Rect.fromLTRB(-200, -510, 200, 6)),
    (_kaburga, const Rect.fromLTRB(-400, -350, 505, 6)),
    (_saray, const Rect.fromLTRB(-405, -580, 405, 6)),
    (_kutAgaci, const Rect.fromLTRB(-340, -480, 340, 14)),
  ];
  final _baski = <int, Baski>{};
  double _t = 0;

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
    for (final (tur, sutun, satir, kay, boy) in yerler) {
      final (ciz, kutu) = _tur[tur];
      final x = v.center.dx + (sutun * kTile - v.center.dx) * kay;
      final y = (satir + 1) * kTile + 6.0;
      final k = Rect.fromLTRB(
        x + kutu.left * boy,
        y + kutu.top * boy,
        x + kutu.right * boy,
        y,
      );
      if (!k.overlaps(v)) continue;
      // Ardında ırmağın soluk pusu: kara siluet ona karşı okunur.
      final o = Offset(k.center.dx, y - k.height * 0.35);
      final r = k.height * 0.95;
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..shader = Gradient.radial(o, r, [
            const Color(0xFF6E5AAE)
                .withValues(alpha: 0.3 + 0.03 * math.sin(_t * 0.8 + sutun)),
            const Color(0x006E5AAE),
          ]),
      );
      canvas
        ..save()
        ..translate(x, y)
        ..scale(boy);
      (_baski[tur] ??= Baski(kutu, ciz, olcek: 1.7)).draw(canvas);
      canvas.restore();
    }
  }
}
