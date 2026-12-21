import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

/// Su İyesi'nin bir andaki duruşu.
class SuIyesiPose {
  const SuIyesiPose({
    this.t = 0,
    this.lift = 1,
    this.target = const Offset(40, -44),
    this.headTilt = -0.1,
    this.gaze = 0,
    this.eyes = 1,
    this.breath = 0,
    this.jab = 0,
  });

  /// Saç, kuyruk ve kumaşın dalgalanma saati.
  final double t;

  /// Gösteren kol: 0 yanda, 1 [target] yönüne uzanmış.
  final double lift;
  final Offset target;
  final double headTilt;

  /// Bakış: -1 sola, 0 karşıya, 1 sağa (gösterdiği yana).
  final double gaze;

  /// Göz açıklığı (0 kapalı).
  final double eyes;

  /// Soluk (-1..1).
  final double breath;

  /// "Orası" der gibi kolu biraz daha uzatma (0-1).
  final double jab;
}

/// Su İyesi'nin çizimi: anaç bir su kadını. Başında Hakas, Altay ve Tatar
/// anlatılarındaki kanat biçimli boynuzlar (sedef, yuvarlak tüylü);
/// omuzlarında şal, önünde uzun örgüler; belden aşağısı balık kuyruğu.
/// Beden koordinatları: bel su yüzünde (0, 0), yukarı -y; gösteren kol +x
/// yanındadır.
class SuIyesi {
  SuIyesi._();

  static const _hairDark = Color(0xFF23575F);
  static const _hairLight = Color(0xFF3F8A90);
  static const _skinLight = Color(0xFFFFEBD9);
  static const _skinShade = Color(0xFFE9BFA6);
  static const _dressLight = Color(0xFF9ED9CB);
  static const _dressDark = Color(0xFF3F9391);
  static const _shawl = Color(0xFFF3EBDD);

  static const shoulder = Offset(9, -28);
  static const double _upper = 14, _fore = 13;

  /// Kalınlığı değişen, yumuşak şerit.
  static Path _tube(List<Offset> pts, List<double> w) {
    final l = <Offset>[], r = <Offset>[];
    for (var j = 0; j < pts.length; j++) {
      final d = pts[math.min(j + 1, pts.length - 1)] - pts[math.max(j - 1, 0)];
      final n = Offset(-d.dy, d.dx) / (d.distance + 1e-6);
      l.add(pts[j] + n * w[j]);
      r.add(pts[j] - n * w[j]);
    }
    return Path()..addPolygon([...l, ...r.reversed], true);
  }

  static Offset _q(Offset a, Offset b, Offset c, double u) =>
      Offset.lerp(Offset.lerp(a, b, u)!, Offset.lerp(b, c, u)!, u)!;

  static Paint _fill(Color c, double a) =>
      Paint()..color = c.withValues(alpha: c.a * a);

  static Paint _line(Color c, double w, double a) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..color = c.withValues(alpha: c.a * a);

  /// Çizer; dönen değer gösteren parmağın ucu (beden koordinatları).
  static Offset paint(Canvas c, SuIyesiPose p, double a) {
    // Kolun kemikleri.
    const rest = math.pi / 2 - 0.25;
    final want = math.atan2(
      p.target.dy - shoulder.dy,
      p.target.dx - shoulder.dx,
    );
    final ang = rest + (want - rest) * p.lift;
    final sh = shoulder + Offset(0, -0.5 * p.breath);
    // Kalkarken dirsek önden gider, el geriden gelir.
    final reach =
        (_upper + _fore) *
        (0.91 -
            0.17 * math.sin(p.lift.clamp(0.0, 1.0) * math.pi) +
            0.075 * p.jab);
    final wrist = sh + Offset(math.cos(ang), math.sin(ang)) * reach;
    final bend = math.acos(
      ((_upper * _upper + reach * reach - _fore * _fore) / (2 * _upper * reach))
          .clamp(-1.0, 1.0),
    );
    final elbow =
        sh + Offset(math.cos(ang + bend), math.sin(ang + bend)) * _upper;
    final dir = (wrist - elbow) / (wrist - elbow).distance;
    final nrm = Offset(-dir.dy, dir.dx);
    final tip = wrist + dir * 7.4 - nrm * 0.7;

    // Suyun yumuşak ışığı: bedenin çevresinde ince bir hâle.
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, -26), width: 34, height: 62),
      Paint()
        ..color = const Color(0xFFBFEFE6).withValues(alpha: 0.16 * a)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    _tail(c, p, a);
    _backHair(c, p, a);
    _torso(c, p, a);
    _pointingArm(c, p, a, sh, elbow, wrist, dir, nrm);
    _restingArm(c, p, a);
    _drawShawl(c, p, a);
    c.save();
    c.translate(0, -36 - 0.6 * p.breath);
    c.rotate(p.headTilt);
    c.translate(0, 36);
    _horns(c, a);
    _face(c, p, a);
    c.restore();
    _braids(c, p, a);
    _restingHand(c, p, a);
    return tip;
  }

  static void _tail(Canvas c, SuIyesiPose p, double a) {
    final pts = <Offset>[], w = <double>[];
    for (var i = 0; i <= 12; i++) {
      final u = i / 12;
      final sway = math.sin(p.t * 1.5 - u * 2.6) * 3.2 * u * u;
      pts.add(
        _q(
              const Offset(0, -1),
              const Offset(-1, 24),
              const Offset(-15, 29),
              u,
            ) +
            Offset(sway * 0.4, sway),
      );
      w.add(7.2 * math.pow(1 - u, 0.75) + 1.5 + 1.6 * math.sin(u * math.pi));
    }
    final end = pts.last;
    final flick = math.sin(p.t * 1.5 - 3) * 2;
    final fin = Path()
      ..moveTo(end.dx + 2, end.dy)
      ..cubicTo(
        end.dx - 3,
        end.dy - 4,
        end.dx - 5,
        end.dy - 11,
        end.dx - 11,
        end.dy - 11 + flick,
      )
      ..cubicTo(
        end.dx - 10,
        end.dy - 6,
        end.dx - 8,
        end.dy - 3,
        end.dx - 8,
        end.dy,
      )
      ..cubicTo(
        end.dx - 10,
        end.dy + 2,
        end.dx - 13,
        end.dy + 4,
        end.dx - 14,
        end.dy + 7 + flick,
      )
      ..cubicTo(
        end.dx - 7,
        end.dy + 7,
        end.dx - 2,
        end.dy + 4,
        end.dx + 2,
        end.dy,
      )
      ..close();
    final body = Paint()
      ..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(-18, 32), [
        _dressDark.withValues(alpha: a),
        const Color(0xFF7CC9CF).withValues(alpha: a),
      ]);
    c.drawPath(fin, body);
    c.drawPath(_tube(pts, w), body);
    final scale = _line(const Color(0xFFD5F5EE), 0.45, 0.5 * a);
    for (var i = 2; i < 10; i++) {
      for (var k = -1; k <= 1; k++) {
        final x = (k + (i.isEven ? 0.5 : 0)) * w[i] * 0.55;
        c.drawArc(
          Rect.fromCircle(center: pts[i] + Offset(x, 0), radius: 1.4),
          0,
          math.pi,
          false,
          scale,
        );
      }
    }
  }

  static void _backHair(Canvas c, SuIyesiPose p, double a) {
    c.drawPath(
      Path()
        ..moveTo(0, -51.5)
        ..cubicTo(8.5, -51.5, 9, -43, 8.6, -37)
        ..cubicTo(8.4, -33, 9, -30, 7.5, -27)
        ..lineTo(-7.5, -27)
        ..cubicTo(-9, -30, -8.4, -33, -8.6, -37)
        ..cubicTo(-9, -43, -8.5, -51.5, 0, -51.5)
        ..close(),
      _fill(_hairDark, a),
    );
  }

  static void _torso(Canvas c, SuIyesiPose p, double a) {
    final b = 0.35 * p.breath;
    // Dolgun, yumuşak hatlı beden: inen omuzlar, geniş göğüs, yuvarlak kalça.
    final body = Path()
      ..moveTo(0, 2.5)
      ..lineTo(-8.8, 2)
      ..cubicTo(-9.8, -4, -7.4, -8, -7.4, -12)
      ..cubicTo(-7.6, -15, -9.6 - b, -17, -9.8 - b, -21)
      ..cubicTo(-10.4 - b, -25, -11, -28, -8.4, -30.4 - b)
      ..cubicTo(-6, -32, -3.4, -32.4, -2.6, -33.6)
      ..lineTo(2.6, -33.6)
      ..cubicTo(3.4, -32.4, 6, -32, 8.4, -30.4 - b)
      ..cubicTo(11, -28, 10.4 + b, -25, 9.8 + b, -21)
      ..cubicTo(9.6 + b, -17, 7.6, -15, 7.4, -12)
      ..cubicTo(7.4, -8, 9.8, -4, 8.8, 2)
      ..close();
    c.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(3, -32),
          const Offset(-4, 4),
          [_dressLight.withValues(alpha: a), _dressDark.withValues(alpha: a)],
        ),
    );
    // Boyun ve yuvarlak yaka.
    c.drawPath(
      Path()
        ..moveTo(-2.7, -39)
        ..lineTo(-2.7, -33.6)
        ..cubicTo(-4.5, -32.4, -5.6, -31.6, -6, -30.8)
        ..quadraticBezierTo(0, -23.8, 6, -30.8)
        ..cubicTo(5.6, -31.6, 4.5, -32.4, 2.7, -33.6)
        ..lineTo(2.7, -39)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -38),
          const Offset(0, -30),
          [_skinShade.withValues(alpha: a), _skinLight.withValues(alpha: a)],
        ),
    );
    // Dökümler ve kuşak.
    final fold = _line(const Color(0xFF2C7476), 0.5, 0.45 * a);
    for (final x in const [-5.0, -2.0, 1.6, 5.0]) {
      c.drawPath(
        Path()
          ..moveTo(x * 0.8, -9.5)
          ..quadraticBezierTo(x * 0.9, -4, x * 1.35, 1.6),
        fold,
      );
    }
    c.drawPath(
      Path()
        ..moveTo(-7.4, -12.6)
        ..quadraticBezierTo(0, -10, 7.4, -12.6)
        ..lineTo(7.5, -9.8)
        ..quadraticBezierTo(0, -7.2, -7.5, -9.8)
        ..close(),
      _fill(const Color(0xFFE6C98E), a),
    );
    for (var i = -2; i <= 2; i++) {
      c.drawCircle(
        Offset(i * 2.6, -10.1 + (2 - i.abs()) * 0.35),
        0.6,
        _fill(const Color(0xFF3F9391), a),
      );
    }
  }

  static Paint _sleeve(double a) => Paint()
    ..shader = ui.Gradient.linear(const Offset(0, -34), const Offset(0, -8), [
      const Color(0xFFB4E4D8).withValues(alpha: a),
      const Color(0xFF5FAFA8).withValues(alpha: a),
    ]);

  /// Bol kollu kol; [from]-[mid]-[to] kemikleri, ağzı [drop] kadar sarkar.
  static void _sleeveArm(
    Canvas c,
    double a,
    Offset from,
    Offset mid,
    Offset to,
    Offset drop,
  ) {
    final skin = _fill(_skinLight, a);
    c.drawPath(
      _tube([Offset.lerp(mid, to, 0.4)!, to], const [1.9, 1.55]),
      skin,
    );
    final cuff = Offset.lerp(mid, to, 0.62)!;
    final pts = <Offset>[], w = <double>[];
    for (var i = 0; i <= 8; i++) {
      pts.add(_q(from, mid, cuff, i / 8 * 0.88));
      w.add(3.7 - 0.5 * math.sin(i / 8 * math.pi));
    }
    final d = (to - mid) / (to - mid).distance;
    final n = Offset(-d.dy, d.dx);
    final paint = _sleeve(a);
    c.drawCircle(from, 3.7, paint);
    c.drawCircle(Offset.lerp(mid, from, 0.12)!, 2.7, paint);
    c.drawPath(_tube(pts, w), paint);
    // Sarkan kol ağzı.
    final start = Offset.lerp(from, mid, 0.55)!;
    final low = cuff + drop * 0.8;
    final high = cuff - n * 3.3;
    final hem = cuff + d * 1.8 + drop * 0.25;
    final belly = mid + drop * 0.62;
    final lip = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(belly.dx, belly.dy, low.dx, low.dy)
      ..quadraticBezierTo(hem.dx, hem.dy, high.dx, high.dy)
      ..lineTo((mid - n * 2.4).dx, (mid - n * 2.4).dy)
      ..close();
    c.drawPath(lip, paint);
    c.drawPath(
      Path()
        ..moveTo(low.dx, low.dy)
        ..quadraticBezierTo(hem.dx, hem.dy, high.dx, high.dy),
      _line(const Color(0xFFE6C98E), 0.8, a),
    );
  }

  /// Öbür el göğsünde, kalbinin üstünde.
  static void _restingArm(Canvas c, SuIyesiPose p, double a) {
    final from = Offset(-9, -28 - 0.5 * p.breath);
    const mid = Offset(-12.6, -14.2);
    final to = _restWrist(p);
    _sleeveArm(
      c,
      a,
      from,
      mid,
      to,
      Offset(-0.5 + 0.4 * math.sin(p.t * 1.2), 7.5),
    );
  }

  static Offset _restWrist(SuIyesiPose p) =>
      Offset(-4.4, -17.6 - 0.4 * p.breath);

  /// Göğsündeki el; şalın ve örgünün önünde.
  static void _restingHand(Canvas c, SuIyesiPose p, double a) {
    final to = _restWrist(p);
    final skin = _fill(_skinLight, a);
    c.save();
    c.translate(to.dx, to.dy);
    c.rotate(-0.42);
    c.drawOval(
      Rect.fromCenter(center: const Offset(1.4, 0), width: 5, height: 3.8),
      skin,
    );
    for (var i = 0; i < 4; i++) {
      c.drawLine(
        Offset(2.6, -1.3 + i * 0.85),
        Offset(5.8 - (i - 1.2).abs() * 0.5, -1.5 + i * 0.95),
        _line(_skinLight, 1.05, a),
      );
    }
    c.restore();
  }

  static void _pointingArm(
    Canvas c,
    SuIyesiPose p,
    double a,
    Offset sh,
    Offset elbow,
    Offset wrist,
    Offset dir,
    Offset nrm,
  ) {
    _sleeveArm(
      c,
      a,
      sh,
      elbow,
      wrist,
      Offset(-1 + 0.8 * math.sin(p.t * 1.3 + 1), 8.5),
    );
    final palm = wrist + dir * 1.6;
    c.drawCircle(palm, 2.05, _fill(_skinLight, a));
    final f = _line(_skinLight, 1.2, a);
    c.drawLine(palm - nrm * 0.7, wrist + dir * 6.8 - nrm * 0.7, f);
    // Yumuşakça kıvrılmış öbür parmaklar ve başparmak.
    for (var i = 0; i < 3; i++) {
      final b = palm + nrm * (0.3 + i * 0.75) + dir * 0.8;
      c.drawLine(b, b + dir * (2.1 - i * 0.35) + nrm * 0.7, f);
    }
    c.drawLine(palm - nrm * 1.2, palm + dir * 1.8 - nrm * 2.2, f);
  }

  static void _drawShawl(Canvas c, SuIyesiPose p, double a) {
    final b = 0.5 * p.breath;
    final sway = 0.6 * math.sin(p.t * 1.1);
    final shawl = Path()
      ..moveTo(-4.2, -33.4 - b)
      ..cubicTo(-8, -33, -12.6, -31, -13.2, -26 - b)
      ..cubicTo(-13.2, -23.5, -12, -22.5, -10.6, -22.6)
      ..cubicTo(-8, -25.5, -4, -24.4, 0.2, -20)
      ..cubicTo(4, -24.4, 8, -25.5, 10.6, -22.6)
      ..cubicTo(12, -22.5, 13.2, -23.5, 13.2, -26 - b)
      ..cubicTo(12.6, -31, 8, -33, 4.2, -33.4 - b)
      ..cubicTo(4.6, -30, 2.4, -26.5, 0.2, -24.6)
      ..cubicTo(-2.4, -26.5, -4.6, -30, -4.2, -33.4 - b)
      ..close();
    c.drawPath(shawl, _fill(_shawl, 0.96 * a));
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(s * 0.2, -22)
          ..quadraticBezierTo(s * 2.2, -18, s * 1.8 + sway, -13.5)
          ..lineTo(s * 3.9 + sway, -14.3)
          ..quadraticBezierTo(s * 4, -19, s * 0.9, -22.6)
          ..close(),
        _fill(_shawl, 0.96 * a),
      );
      c.drawPath(
        Path()
          ..moveTo(s * 5.4, -31.6)
          ..quadraticBezierTo(s * 9.6, -30, s * 10.8, -25),
        _line(const Color(0xFFC9B99B), 0.45, 0.7 * a),
      );
    }
    c.drawCircle(
      const Offset(0.2, -22.4),
      1.6,
      _fill(const Color(0xFFE6C98E), a),
    );
    c.drawCircle(const Offset(0.2, -22.4), 0.8, _fill(_dressDark, a));
  }

  /// Kanat biçimli boynuzlar: başın iki yanından yumuşakça kıvrılan,
  /// yuvarlak tüylü, sedef renkli.
  static void _horns(Canvas c, double a) {
    for (final s in const [-1.0, 1.0]) {
      c.save();
      c.scale(s, 1);
      final pearl = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(4, -48),
          const Offset(16, -64),
          [
            const Color(0xFFE8D9C6).withValues(alpha: a),
            const Color(0xFFFFFAF0).withValues(alpha: a),
          ],
        );
      // Dıştan içe üç kat yuvarlak tüy.
      const root = Offset(4.6, -47.5);
      for (final (i, mid, end, w) in const [
        (0, Offset(11.5, -45.5), Offset(17, -49.5), 1.9),
        (1, Offset(12.5, -48.5), Offset(19, -54.5), 2.1),
        (2, Offset(12.5, -52), Offset(19, -60), 2.3),
        (3, Offset(9.5, -56), Offset(17, -65), 2.5),
      ]) {
        final pts = <Offset>[], ws = <double>[];
        for (var k = 0; k <= 48; k++) {
          final u = k / 48;
          pts.add(_q(root, mid, end, u));
          ws.add(
            w * math.sqrt(math.max(0, 1 - math.pow(u, 9))) * (0.75 + 0.35 * u),
          );
        }
        final f = _tube(pts, ws);
        c.drawPath(f, pearl);
        c.drawPath(
          f,
          _line(const Color(0xFF8FBFC4), 0.4, (0.55 + i * 0.05) * a),
        );
        c.drawPath(
          Path()
            ..moveTo(pts[12].dx, pts[12].dy)
            ..quadraticBezierTo(pts[28].dx, pts[28].dy, pts[41].dx, pts[41].dy),
          _line(const Color(0xFFBFD9D6), 0.35, 0.8 * a),
        );
      }
      c.restore();
    }
  }

  static void _face(Canvas c, SuIyesiPose p, double a) {
    // Yuvarlak, yumuşak yüz.
    final face = Path()
      ..moveTo(0, -49.5)
      ..cubicTo(5, -49.5, 6.3, -46, 6.1, -42.4)
      ..cubicTo(5.9, -38.6, 3, -35.6, 0, -35.6)
      ..cubicTo(-3, -35.6, -5.9, -38.6, -6.1, -42.4)
      ..cubicTo(-6.3, -46, -5, -49.5, 0, -49.5)
      ..close();
    c.drawPath(
      face,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(0.6, -43.5), 9, [
          const Color(0xFFFFF1E2).withValues(alpha: a),
          const Color(0xFFF3CFB6).withValues(alpha: a),
        ]),
    );
    final g = p.gaze * 1.1;
    for (final s in const [-1.0, 1.0]) {
      // Yanak.
      final ck = Offset(s * 3.7 + g * 0.5, -39.7);
      c.drawCircle(
        ck,
        1.8,
        Paint()
          ..shader = ui.Gradient.radial(ck, 1.8, [
            const Color(0xFFE88F80).withValues(alpha: 0.5 * a),
            const Color(0x00E88F80),
          ]),
      );
      final e = Offset(s * 2.5 + g * 0.5, -42.2);
      final open = p.eyes.clamp(0.0, 1.0);
      if (open > 0.15) {
        final almond = Path()
          ..moveTo(e.dx - 1.5, e.dy + 0.15)
          ..quadraticBezierTo(e.dx, e.dy - 2.1 * open, e.dx + 1.5, e.dy + 0.15)
          ..quadraticBezierTo(e.dx, e.dy + 1.2 * open, e.dx - 1.5, e.dy + 0.15)
          ..close();
        c.drawPath(almond, _fill(const Color(0xFFFFFDF8), a));
        c.save();
        c.clipPath(almond);
        final iris = e + Offset(g * 0.55, -0.15);
        c.drawCircle(iris, 0.95, _fill(const Color(0xFF2F6F70), a));
        c.drawCircle(iris, 0.5, _fill(const Color(0xFF12292E), a));
        c.drawCircle(
          iris + const Offset(0.35, -0.4),
          0.26,
          _fill(const Color(0xFFFFFFFF), a),
        );
        c.restore();
      }
      // Üst kirpik; göz kapanınca aşağı kavislenir.
      c.drawPath(
        Path()
          ..moveTo(e.dx - 1.6, e.dy + 0.15)
          ..quadraticBezierTo(
            e.dx,
            e.dy + (open > 0.15 ? -2.15 * open : 1.2),
            e.dx + 1.6,
            e.dy + 0.15,
          ),
        _line(const Color(0xFF3A3A3C), 0.5, 0.9 * a),
      );
      // Yumuşak, hafif yukarı kavisli kaş.
      c.drawPath(
        Path()
          ..moveTo(s * 1.2 + g * 0.5, -44.7)
          ..quadraticBezierTo(
            s * 2.8 + g * 0.5,
            -45.6,
            s * 4.3 + g * 0.4,
            -44.2,
          ),
        _line(_hairDark, 0.5, 0.75 * a),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(0.2 + g * 0.8, -41)
        ..quadraticBezierTo(0.8 + g * 0.9, -39.9, -0.1 + g * 0.8, -39.7),
      _line(const Color(0xFFCB9178), 0.4, 0.8 * a),
    );
    // Gülümseme.
    c.drawPath(
      Path()
        ..moveTo(-1.8 + g * 0.6, -38.3)
        ..quadraticBezierTo(g * 0.7, -36.8, 1.8 + g * 0.6, -38.3)
        ..quadraticBezierTo(g * 0.7, -37.6, -1.8 + g * 0.6, -38.3)
        ..close(),
      Paint()..color = const Color(0xFFC4665C).withValues(alpha: a),
    );
    c.drawPath(
      Path()
        ..moveTo(-1.9 + g * 0.6, -38.4)
        ..quadraticBezierTo(g * 0.7, -37.2, 1.9 + g * 0.6, -38.4),
      _line(const Color(0xFFB4584F), 0.4, a),
    );
    // Ortadan ayrılmış, yüzü çevreleyen saç.
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(0, -51.8)
          ..cubicTo(s * 7, -52.2, s * 9, -46, s * 8.2, -39)
          ..cubicTo(s * 8, -37, s * 7.4, -35.4, s * 6.4, -34.6)
          ..cubicTo(s * 6.6, -38, s * 6.6, -41, s * 5.6, -43.6)
          ..cubicTo(s * 4.4, -46.4, s * 1.8, -47.4, 0, -49.6)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -52),
            Offset(s * 8, -36),
            [_hairLight.withValues(alpha: a), _hairDark.withValues(alpha: a)],
          ),
      );
      for (final k in const [0.35, 0.7]) {
        c.drawPath(
          Path()
            ..moveTo(s * 0.8, -50.9)
            ..cubicTo(
              s * (4 + 2.4 * k),
              -50.4 + k,
              s * (6 + 1.6 * k),
              -46,
              s * (6.2 + 1.2 * k),
              -40,
            ),
          _line(const Color(0xFF7FC0BE), 0.35, 0.6 * a),
        );
      }
    }
    // Alındaki nişan.
    c.drawCircle(
      const Offset(0, -47.4),
      0.95,
      _fill(const Color(0xFFE6C98E), a),
    );
    c.drawCircle(
      const Offset(0, -47.4),
      0.55,
      _fill(const Color(0xFF3FA3B8), a),
    );
  }

  /// Omuzlardan öne dökülen uzun örgüler.
  static void _braids(Canvas c, SuIyesiPose p, double a) {
    for (final s in const [-1.0, 1.0]) {
      const n = 14;
      for (var i = 0; i < n; i++) {
        final u = i / (n - 1);
        final sw = math.sin(p.t * 1.2 - u * 1.8 + s) * 1.1 * u;
        final at =
            _q(
              Offset(s * 7.2, -35.6),
              Offset(s * 8.4, -27),
              Offset(s * 5.8, -7.5),
              u,
            ) +
            Offset(sw, 0);
        final r = 1.95 - 0.7 * u;
        for (final k in const [-1.0, 1.0]) {
          c.save();
          c.translate(at.dx + k * r * 0.42, at.dy);
          c.rotate(k * 0.6);
          c.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: r * 1.5,
              height: r * 2.6,
            ),
            _fill(k > 0 ? _hairLight : const Color(0xFF2F6F75), a),
          );
          c.restore();
        }
        if (i == n - 1) {
          c.drawCircle(
            at + const Offset(0, 1.6),
            1.15,
            _fill(const Color(0xFFE6C98E), a),
          );
          c.drawOval(
            Rect.fromCenter(
              center: at + const Offset(0, 4),
              width: 1.9,
              height: 4,
            ),
            _fill(_hairDark, a),
          );
        }
      }
    }
  }
}
