import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;

import 'rig.dart';
import 'kandilci_art.dart';

/// Bekçi ve Medusa çizimleri (kullanıcının verdiği paketteki vektörler,
/// assets/art/bekci_medusa.json). Her parça yüklemede bir kez `Picture`
/// olarak kaydedilir; karede yalnız yerleştirilir. Yüklenemezse eski kod
/// çizimleri kullanılır.
abstract final class ShadowArt {
  static Map<String, dynamic>? _data;
  static final _guard = <String, ui.Picture>{};
  static final _medusa = <String, ui.Picture>{};

  static bool get ready => _data != null;

  static Future<void> load() async {
    if (_data != null) return;
    try {
      final text = await rootBundle.loadString('assets/art/bekci_medusa.json');
      final data = jsonDecode(text) as Map<String, dynamic>;
      _record(data['guard'] as Map<String, dynamic>, _guard);
      _record(data['medusa'] as Map<String, dynamic>, _medusa);
      _data = data;
      await KandilciArt.load();
    } catch (_) {
      // Çizim yoksa kod çizimine düşülür.
    }
  }

  static List<Offset> snakeRoots(int i) => [
    for (final p in (_data!['snakes'] as List)[i] as List)
      Offset(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
  ];

  static void guard(Canvas c, String id) {
    final p = _guard[id];
    if (p != null) c.drawPicture(p);
  }

  /// Bekçinin parçası, bütün boyaları tek opak renge çevrilmiş (saydamlık
  /// ve degrade saydamlığı korunur). Ara katman + renk filtresiyle aynı
  /// sonuç (renk opakken birebir), ama her karede ara katman açmadan.
  /// Renk başına bir kez kaydedilir.
  static void guardTinted(Canvas c, String id, Color color) {
    final set = _tinted.putIfAbsent(color, () {
      if (_tinted.length > 4) _tinted.clear();
      final out = <String, ui.Picture>{};
      final src = _data!['guard'] as Map<String, dynamic>;
      final parts = src['parts'] as Map<String, dynamic>;
      _tint = ColorFilter.mode(color, BlendMode.srcIn);
      for (final id in parts.keys) {
        final rec = ui.PictureRecorder();
        _node(ui.Canvas(rec), parts[id], 1, src);
        out[id] = rec.endRecording();
      }
      _tint = null;
      return out;
    });
    final p = set[id];
    if (p != null) c.drawPicture(p);
  }

  static final _tinted = <Color, Map<String, ui.Picture>>{};
  static ColorFilter? _tint;

  static void medusa(Canvas c, String id) {
    final p = _medusa[id];
    if (p != null) c.drawPicture(p);
  }

  // ------------------------------------------------------ vektör okuma

  static void _record(Map<String, dynamic> src, Map<String, ui.Picture> out) {
    final parts = src['parts'] as Map<String, dynamic>;
    for (final id in parts.keys) {
      final rec = ui.PictureRecorder();
      _node(ui.Canvas(rec), parts[id], 1, src);
      out[id] = rec.endRecording();
    }
  }

  static double _num(dynamic v, [double fallback = 0]) {
    if (v == null) return fallback;
    if (v is num) return v.toDouble();
    final s = v.toString();
    return s.endsWith('%')
        ? double.parse(s.substring(0, s.length - 1)) / 100
        : double.parse(s);
  }

  static Color _hex(String s, [double opacity = 1]) =>
      Color(int.parse(s.substring(1), radix: 16) | 0xff000000)
          .withAlpha((opacity * 255).round().clamp(0, 255));

  static Path _path(dynamic n) {
    final p = Path();
    final a = n['a'] as Map<String, dynamic>;
    if (n['tag'] == 'ellipse') {
      return p..addOval(
        Rect.fromCenter(
          center: Offset(_num(a['cx']), _num(a['cy'])),
          width: 2 * _num(a['rx']),
          height: 2 * _num(a['ry']),
        ),
      );
    }
    for (final dynamic row in n['ops'] as List) {
      final v = (row as List).skip(1).map(_num).toList();
      switch (row[0]) {
        case 'M':
          p.moveTo(v[0], v[1]);
        case 'L':
          p.lineTo(v[0], v[1]);
        case 'Q':
          p.quadraticBezierTo(v[0], v[1], v[2], v[3]);
        case 'C':
          p.cubicTo(v[0], v[1], v[2], v[3], v[4], v[5]);
        case 'Z':
          p.close();
      }
    }
    return p;
  }

  static Paint _paint(
    String value,
    List box,
    double opacity,
    Map<String, dynamic> src,
  ) {
    final paint = Paint()
      ..isAntiAlias = true
      ..colorFilter = _tint;
    if (!value.startsWith('url(')) return paint..color = _hex(value, opacity);
    final g = src['gradients'][value.substring(5, value.length - 1)];
    final a = g['a'];
    final x = _num(box[0]), y = _num(box[1]);
    final w = _num(box[2]), h = _num(box[3]);
    final colors = <Color>[];
    final stops = <double>[];
    for (final st in g['stops'] as List) {
      colors.add(
        _hex(
          st['stop-color'] ?? '#000000',
          _num(st['stop-opacity'], 1) * opacity,
        ),
      );
      stops.add(_num(st['offset']));
    }
    if (g['kind'] == 'linearGradient') {
      paint.shader = ui.Gradient.linear(
        Offset(x + _num(a['x1']) * w, y + _num(a['y1']) * h),
        Offset(x + _num(a['x2'], 1) * w, y + _num(a['y2']) * h),
        colors,
        stops,
      );
    } else {
      paint.shader = ui.Gradient.radial(
        Offset(x + _num(a['cx'], .5) * w, y + _num(a['cy'], .5) * h),
        math.max(.001, _num(a['r'], .5) * math.max(w, h)),
        colors,
        stops,
      );
    }
    return paint;
  }

  static void _node(
    Canvas canvas,
    dynamic n,
    double inherited,
    Map<String, dynamic> src,
  ) {
    final a = n['a'] as Map<String, dynamic>;
    final opacity = inherited * _num(a['opacity'], 1);
    canvas.save();
    final transform = a['transform'];
    if (transform != null) {
      for (final m in RegExp(
        r'(translate|rotate|scale)\(([^)]+)\)',
      ).allMatches(transform as String)) {
        final v = m[2]!
            .trim()
            .split(RegExp(r'[ ,]+'))
            .map(double.parse)
            .toList();
        switch (m[1]) {
          case 'translate':
            canvas.translate(v[0], v.length > 1 ? v[1] : 0);
          case 'rotate':
            canvas.rotate(v[0] * math.pi / 180);
          case 'scale':
            canvas.scale(v[0], v.length > 1 ? v[1] : v[0]);
        }
      }
    }
    final clip = a['clip-path'];
    if (clip != null) {
      final paths =
          src['clips'][(clip as String).substring(5, clip.length - 1)] as List?;
      if (paths != null && paths.isNotEmpty) {
        canvas.clipPath(_path(paths.first));
      }
    }
    if (n['tag'] == 'g') {
      for (final child in n['children'] as List) {
        _node(canvas, child, opacity, src);
      }
    } else if (n['tag'] == 'path' || n['tag'] == 'ellipse') {
      final p = _path(n);
      final box = n['box'] as List;
      final fill = a['fill'] ?? '#000000';
      if (fill != 'none') canvas.drawPath(p, _paint(fill, box, opacity, src));
      final stroke = a['stroke'];
      if (stroke != null && stroke != 'none') {
        canvas.drawPath(
          p,
          _paint(stroke, box, opacity, src)
            ..style = PaintingStyle.stroke
            ..strokeWidth = _num(a['stroke-width'], 1)
            ..strokeCap = a['stroke-linecap'] == 'round'
                ? StrokeCap.round
                : StrokeCap.butt
            ..strokeJoin = a['stroke-linejoin'] == 'round'
                ? StrokeJoin.round
                : StrokeJoin.miter,
        );
      }
    }
    canvas.restore();
  }
}

// ================================================================ Bekçi

/// Çizimin ölçeği (sanat birimi → dünya pikseli) ve ayak noktası.
const double guardArtScale = 0.08;
const Offset guardArtFeet = Offset(275, 777);

/// Fenerin asılı olduğu kanca ve fenerin ortası (sanat birimi).
const Offset guardLampPivot = Offset(542, 184);
const Offset guardLampCenter = Offset(550, 303);

/// Perdedeki boyalı deri Kandilci ([drawShadowGuard] `deri`): çizimin
/// kıvrımları kalır, renkleri tek bir soğuk koyu tona iner.
const _guardLeather = ColorFilter.matrix([
  0.20, 0.29, 0.07, 0, 15, //
  0.15, 0.30, 0.08, 0, 10, //
  0.15, 0.29, 0.17, 0, 16, //
  0, 0, 0, 1, 0, //
]);

/// Bekçinin karanlık silueti. Çizim bekçinin yerel alanında, ayakları
/// [feet]'te; [phase] adım döngüsü (0-1), [weight] yürüyüş miktarı, [run]
/// koşu, [lean] öne eğilme, [lampAngle] fenerin kancadaki salınımı, [doubt]
/// başın şüpheyle kalkışı. Gözler [eye] renginde yanar; fener ışığı
/// çağıran kod tarafından çizilir (ışığın yeri oyunun mantığıyla aynı).
void drawShadowGuard(
  Canvas c, {
  required Offset feet,
  required double phase,
  required double weight,
  required double run,
  required double lean,
  required double lampAngle,
  required double doubt,
  double staffAngle = 0,
  double? flameTime,
  bool silhouette = false,
  bool deri = false,
  required Color ink,
  required Color rim,
  required Color eye,
  required Color lampGlass,
  bool konsept = false,
  Color konseptBack = const Color(0xFFFFA65A),
}) {
  c.save();
  c.translate(feet.dx, feet.dy);
  c.scale(guardArtScale);
  c.translate(-guardArtFeet.dx, -guardArtFeet.dy);
  if (KandilciArt.ready) {
    final layer = ink.a < 1 || silhouette;
    if (layer) {
      c.saveLayer(
        null,
        Paint()
          ..color = ink
          ..colorFilter = silhouette
              ? (deri
                    ? _guardLeather
                    : ColorFilter.mode(
                        ink.withValues(alpha: 1),
                        BlendMode.srcIn,
                      ))
              : null,
      );
    }
    final kon = konsept && !silhouette && !layer;
    if (kon) {
      // Konsept denemesi: aynı çizim önce iki ışık renginde, biraz kaydırılarak
      // çizilir; üstüne gelen asıl çizimden geriye ince kenarlar kalır
      // (önde fenerin camgöbeği, arkada sarnıcın sıcak kehribarı).
      for (final (color, shift, alpha) in [
        (konseptBack, const Offset(-7, -5), 0.6),
        (rim.withValues(alpha: 1), const Offset(7, -3), 0.75),
      ]) {
        c.save();
        c.translate(shift.dx, shift.dy);
        c.saveLayer(
          null,
          Paint()
            ..color = Color.fromRGBO(255, 255, 255, alpha)
            ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
        );
        _paintIllustratedGuard(
          c,
          phase,
          weight,
          run,
          lean,
          lampAngle,
          flameTime ?? 0,
          const Color(0x00000000),
        );
        c.restore();
        c.restore();
      }
    }
    _paintIllustratedGuard(
      c,
      phase,
      weight,
      run,
      lean,
      lampAngle,
      flameTime ?? 0,
      silhouette ? const Color(0) : lampGlass,
      eyes: silhouette ? null : eye,
    );
    if (layer) c.restore();
    if (silhouette && lampGlass.a > 0) {
      final center = guardLampArt(
        phase,
        weight,
        run,
        lean,
        lampAngle,
        illustrated: true,
      );
      c.save();
      c.translate(center.dx, center.dy);
      c.rotate(lampAngle);
      c.drawPath(
        Path()
          ..moveTo(-21, -35)
          ..lineTo(21, -35)
          ..lineTo(16, 23)
          ..lineTo(-16, 23)
          ..close(),
        Paint()..color = lampGlass.withValues(alpha: lampGlass.a * 0.68),
      );
      c.restore();
    }
    c.restore();
    return;
  }
  const bounds = Rect.fromLTRB(60, 80, 760, 820);
  void body() => _guardBody(
    c,
    phase,
    weight,
    run,
    lean,
    lampAngle,
    doubt,
    staffAngle: staffAngle,
  );
  // Kenar ışığı: gövdenin biraz kaydırılmış kopyası, ışık renginde.
  c.saveLayer(
    bounds,
    Paint()..colorFilter = ColorFilter.mode(rim, BlendMode.srcIn),
  );
  c.translate(-10, -8);
  body();
  c.translate(10, 8);
  c.restore();
  // Gövde: koyu renk opak, ara katmansız aynı sonuç (Skia'da her karede
  // renk filtreli ara katman telefonda pahalıydı). Opak değilse eski yol.
  if (ink.a >= 1) {
    _guardBody(
      c,
      phase,
      weight,
      run,
      lean,
      lampAngle,
      doubt,
      tint: ink,
      staffAngle: staffAngle,
    );
  } else {
    c.saveLayer(
      bounds,
      Paint()..colorFilter = ColorFilter.mode(ink, BlendMode.srcIn),
    );
    body();
    c.restore();
  }
  // Başlığın karanlığında iki göz.
  c.save();
  _headFrame(c, phase, weight, run, lean, doubt);
  final e = Paint()..color = eye;
  c.drawOval(
    Rect.fromCenter(center: const Offset(349, 247), width: 30, height: 13),
    e,
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(369, 250), width: 24, height: 11),
    e,
  );
  c.restore();
  // Cam, gövdeyle ve fenerin kancasındaki dönüşle aynı dönüşümü taşır.
  final lamp = guardLampArt(
    phase,
    weight,
    run,
    lean,
    lampAngle,
    staffAngle: staffAngle,
  );
  c.save();
  c.translate(lamp.dx, lamp.dy);
  c.rotate(lean + staffAngle + lampAngle);
  final glass = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-35, -48, 70, 96),
    const Radius.circular(18),
  );
  if (flameTime == null) {
    c.drawRRect(glass, Paint()..color = lampGlass);
  } else {
    c.clipRRect(glass);
    c.drawRRect(
      glass,
      Paint()..color = lampGlass.withValues(alpha: lampGlass.a * 0.42),
    );
    final flicker =
        math.sin(flameTime * 8.2) * 0.65 + math.sin(flameTime * 17.3) * 0.35;
    final tip = Offset(
      flicker * 11 - lampAngle * 14,
      -22 - 7 * flicker - doubt * 7,
    );
    final flame = Path()
      ..moveTo(-19, 30)
      ..cubicTo(-29, 8, tip.dx - 3, 1, tip.dx, tip.dy)
      ..cubicTo(tip.dx + 5, tip.dy + 9, 28, 8, 19, 30)
      ..quadraticBezierTo(0, 44, -19, 30)
      ..close();
    c.drawPath(flame, Paint()..color = lampGlass);
    c.drawOval(
      Rect.fromCenter(center: Offset(tip.dx * .3, 19), width: 16, height: 27),
      Paint()
        ..color = const Color(0xFFF3FFF8).withValues(alpha: lampGlass.a * 0.86),
    );
    c.drawLine(
      const Offset(-26, -31),
      const Offset(-26, 21),
      Paint()
        ..color = const Color(0xFFF3FFF8).withValues(alpha: lampGlass.a * 0.55)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }
  c.restore();
  c.restore();
}

const _guardStaffGrip = Offset(440, 350);

const _illustratedHip = Offset(275, 602);
const _illustratedScale = 1.4908256880733946;
const _illustratedOrigin = Offset(
  275 - 114 * _illustratedScale,
  777 - 433 * _illustratedScale,
);
final _illustratedPivot =
    _illustratedOrigin +
    Offset(274 * _illustratedScale, 37 * _illustratedScale);

double _illustratedRun(double run) => ((run * 130 - 45) / 85).clamp(0.0, 1.0);

double illustratedGuardStride(double run) => 33 + 17 * _illustratedRun(run);

double _easeFoot(double t) {
  final u = t.clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

double _illustratedTilt(double phase, double weight, double lean) =>
    lean * .42 + math.sin(phase * 2 * math.pi) * .018 * weight;

Offset _illustratedBob(double phase, double weight) => Offset(
  math.sin(phase * 4 * math.pi) * 1.6 * weight,
  -math.cos(phase * 4 * math.pi) * 3.1 * weight,
);

Offset _illustratedHook(double phase, double weight, double lean) =>
    _rot(
      _illustratedPivot,
      _illustratedHip,
      _illustratedTilt(phase, weight, lean),
    ) +
    _illustratedBob(phase, weight);

final _legPaints = <String, Paint>{};

void _illustratedLeg(
  Canvas c,
  String key,
  double x,
  double phase,
  double weight,
  double run,
) {
  final img = KandilciArt.image(key);
  final w = img.width.toDouble(), h = img.height.toDouble();
  const bootWidth = .66, bootHeight = .59;
  const calfWidth = 1.36;
  Offset bootVector(Offset v) => Offset(v.dx * bootWidth, v.dy * bootHeight);
  final hipSource = Offset(w * .47, h * .025);
  final kneeSource = Offset(w * .35, h * .395);
  final ankleSource = Offset(w * .32, h * .773);

  // Ayak basarken hızla aynı miktarda geriye gider; yalnız havadayken öne döner.
  final phaseInStep = phase % 1.0;
  final sprint = _illustratedRun(run);
  final stance = .61 - .16 * sprint;
  final span = illustratedGuardStride(run) * stance / guardArtScale * weight;
  final double walk, lift, roll, support;
  if (phaseInStep < stance) {
    final t = phaseInStep / stance;
    walk = span * (.5 - t);
    lift = 0;
    roll =
        (-.14 * (1 - _easeFoot(t / .19)) + .32 * _easeFoot((t - .63) / .37)) *
        weight;
    support = .16 + .63 * _easeFoot((t - .44) / .30);
  } else {
    final t = (phaseInStep - stance) / (1 - stance);
    final wave = math.sin(t * math.pi);
    walk = span * (_easeFoot(t) - .5);
    lift = wave * wave * (24 + 22 * sprint) * weight;
    roll =
        (.32 * (1 - _easeFoot(t / .61)) - .14 * _easeFoot((t - .46) / .54)) *
        weight;
    support = .79 - .63 * _easeFoot(t);
  }
  final touch = Offset(w * support, h * .982);
  final floorPoint = Offset(
    x + walk + (touch.dx - w * .42) * bootWidth,
    777 - lift,
  );
  final ankle = floorPoint + _rotV(bootVector(ankleSource - touch), roll);
  final hip = Offset(x - 7 * weight, 574 + _illustratedBob(phase, weight).dy);
  final leg = ankle - hip;
  final forward = Offset(leg.dy, -leg.dx) / leg.distance;
  // Keep the supporting leg nearly straight and let the swing leg flex.
  final knee = Offset.lerp(hip, ankle, .49)! + forward * (8 + lift * .65);

  double angle(Offset v) => math.atan2(v.dy, v.dx);
  final thighAngle = angle(knee - hip) - angle(kneeSource - hipSource);
  final shinAngle = angle(ankle - knee) - angle(ankleSource - kneeSource);
  final thighScale = (knee - hip).distance / (kneeSource - hipSource).distance;
  final shinScale =
      (ankle - knee).distance / (ankleSource - kneeSource).distance;
  Offset skin(Offset p) {
    final y = p.dy / h;
    final upper = hip + _rotV((p - hipSource) * thighScale, thighAngle);
    final shinPoint = p - kneeSource;
    final lower =
        knee +
        _rotV(
          Offset(shinPoint.dx * calfWidth, shinPoint.dy) * shinScale,
          shinAngle,
        );
    final boot = ankle + _rotV(bootVector(p - ankleSource), roll);
    return Offset.lerp(
      Offset.lerp(upper, lower, _easeFoot((y - .31) / .17)),
      boot,
      _easeFoot((y - .66) / .10),
    )!;
  }

  const cols = 5, rows = 13;
  final points = <Offset>[], uv = <Offset>[];
  final indices = <int>[];
  for (var row = 0; row <= rows; row++) {
    for (var col = 0; col <= cols; col++) {
      final tex = Offset(w * col / cols, h * row / rows);
      points.add(skin(tex));
      uv.add(tex);
      if (row == rows || col == cols) continue;
      final n = row * (cols + 1) + col;
      final below = n + cols + 1;
      indices.addAll([n, n + 1, below, n + 1, below + 1, below]);
    }
  }
  final mesh = ui.Vertices(
    ui.VertexMode.triangles,
    points,
    textureCoordinates: uv,
    indices: indices,
  );
  final paint = _legPaints.putIfAbsent(
    key,
    () => Paint()
      ..filterQuality = FilterQuality.low
      // The source has cyan edge lighting painted into the leather.
      ..colorFilter = const ColorFilter.matrix([
        .52,
        .11,
        0,
        0,
        0,
        .43,
        .12,
        0,
        0,
        0,
        .36,
        0,
        .13,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ])
      ..shader = ui.ImageShader(
        img,
        TileMode.clamp,
        TileMode.clamp,
        Float64List.fromList([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]),
      ),
  );
  c.drawVertices(mesh, BlendMode.srcOver, paint);
  mesh.dispose();
}

void _paintIllustratedGuard(
  Canvas c,
  double phase,
  double weight,
  double run,
  double lean,
  double lampAngle,
  double time,
  Color lampGlass, {
  Color? eyes,
}) {
  _illustratedLeg(c, 'leg_far', 249, phase + .5, weight, run);
  _illustratedLeg(c, 'leg_near', 294, phase, weight, run);
  final bob = _illustratedBob(phase, weight);
  c.save();
  c.translate(_illustratedHip.dx + bob.dx, _illustratedHip.dy + bob.dy);
  c.rotate(_illustratedTilt(phase, weight, lean));
  c.translate(-_illustratedHip.dx, -_illustratedHip.dy);
  final sprite = KandilciArt.image('guard_body');
  final bounds = Rect.fromLTWH(
    _illustratedOrigin.dx,
    _illustratedOrigin.dy,
    sprite.width * _illustratedScale,
    sprite.height * _illustratedScale,
  );
  // Palto, el ve asa tek özgün çizim. Alttaki eski adım pikselleri
  // gizlenir; asanın alt bölümü ise aynı çizimde korunur.
  c.clipPath(
    Path()
      ..addRect(
        Rect.fromLTRB(
          bounds.left,
          bounds.top,
          bounds.right,
          bounds.top + 331 * _illustratedScale,
        ),
      )
      ..addRect(
        Rect.fromLTRB(
          bounds.left + 206 * _illustratedScale,
          bounds.top + 331 * _illustratedScale,
          bounds.right,
          bounds.bottom,
        ),
      ),
  );
  KandilciArt.draw(c, 'guard_body', bounds);
  if (eyes != null && eyes.a > 0) {
    // Kukuletanın karanlığında iki parlayan göz (konsept).
    for (final (p, r) in const [
      (Offset(186, 92), 5.5),
      (Offset(170, 95), 4.5),
    ]) {
      final e = bounds.topLeft + p * _illustratedScale;
      c.drawCircle(
        e,
        r * 4,
        Paint()
          ..shader = ui.Gradient.radial(e, r * 4, [
            eyes.withValues(alpha: 0.45 * eyes.a),
            eyes.withValues(alpha: 0),
          ]),
      );
      c.drawOval(
        Rect.fromCenter(center: e, width: r * 2.2, height: r * 1.5),
        Paint()..color = Color.lerp(eyes, const Color(0xFFFFFFFF), 0.5)!,
      );
    }
  }
  c.restore();

  final hook = _illustratedHook(phase, weight, lean);
  final lamp = guardLampCenter - guardLampPivot;
  c.save();
  c.translate(hook.dx, hook.dy);
  c.rotate(lampAngle);
  KandilciArt.draw(c, 'lantern', Rect.fromLTWH(lamp.dx - 41, -6, 82, 177));
  if (lampGlass.a > 0) {
    final glow = lamp + Offset(math.sin(time * 8.3) * 2, 0);
    c.drawCircle(
      glow,
      38,
      Paint()
        ..shader = ui.Gradient.radial(glow, 38, [
          lampGlass.withValues(
            alpha: (0.22 + 0.10 * math.sin(time * 11)) * lampGlass.a,
          ),
          lampGlass.withValues(alpha: 0),
        ]),
    );
  }
  c.restore();
}

/// Fenerin ortası (sanat birimi): ışık ve görüş buradan çıkar.
Offset guardLampArt(
  double phase,
  double weight,
  double run,
  double lean,
  double lampAngle, {
  double staffAngle = 0,
  bool illustrated = false,
}) {
  if (illustrated && KandilciArt.ready) {
    return _illustratedHook(phase, weight, lean) +
        _rotV(guardLampCenter - guardLampPivot, lampAngle);
  }
  final shift = _shift(phase, weight);
  final bob = _bob(phase, weight);
  final hip = Offset(276, 588 + bob);
  final hook = _rot(guardLampPivot, _guardStaffGrip, staffAngle);
  final offset = _rotV(
    guardLampCenter - guardLampPivot,
    staffAngle + lampAngle,
  );
  return _rot(hook + offset + shift + Offset(0, bob), hip, lean);
}

double _bob(double phase, double weight) =>
    -math.cos(2 * math.pi * phase * 2) * 3.4 * weight;

Offset _shift(double phase, double weight) => Offset(
  math.sin(2 * math.pi * phase) * 4 * weight,
  math.cos(2 * math.pi * phase) * 2.5 * weight,
);

Offset _rotV(Offset v, double a) => Offset(
  v.dx * math.cos(a) - v.dy * math.sin(a),
  v.dx * math.sin(a) + v.dy * math.cos(a),
);

Offset _rot(Offset p, Offset about, double a) => about + _rotV(p - about, a);

/// Ayağın yeri (sanat birimi, kalçanın altına göre): duruşta yerde geriye
/// kayar (dünyada sabit), salınımda kalkıp öne gelir.
Offset _foot(double p, double weight, double run) {
  p %= 1;
  const duty = 0.62;
  final cycle = (26 + 20 * run) / guardArtScale;
  final span = cycle * duty * weight;
  if (p < duty) return Offset(span * (.5 - p / duty), 0);
  final u = (p - duty) / (1 - duty);
  final e = 0.5 - math.cos(u * math.pi) / 2;
  final wave = math.sin(math.pi * u);
  return Offset(-span / 2 + span * e, -(43 + 30 * run) * wave * wave * weight);
}

void _headFrame(
  Canvas c,
  double phase,
  double weight,
  double run,
  double lean,
  double doubt,
) {
  final bob = _bob(phase, weight);
  final hip = Offset(276, 588 + bob);
  c.translate(hip.dx, hip.dy);
  c.rotate(lean);
  c.translate(-hip.dx, -hip.dy + bob);
  const neck = Offset(305, 282);
  c.translate(neck.dx, neck.dy);
  c.rotate(-0.22 * doubt);
  c.translate(-neck.dx + doubt * 14, -neck.dy);
}

void _bone(
  Canvas c,
  Offset a,
  Offset b,
  double r1,
  double r2, [
  Color color = const Color(0xFF000000),
]) {
  final v = b - a;
  final l = math.max(.001, v.distance);
  final n = Offset(-v.dy / l, v.dx / l);
  final paint = Paint()..color = color;
  c.drawPath(
    Path()..addPolygon([a + n * r1, b + n * r2, b - n * r2, a - n * r1], true),
    paint,
  );
  c.drawCircle(a, r1, paint);
  c.drawCircle(b, r2, paint);
}

void _guardBody(
  Canvas c,
  double phase,
  double weight,
  double run,
  double lean,
  double lampAngle,
  double doubt, {
  Color? tint,
  double staffAngle = 0,
}) {
  // [tint]: parçalar doğrudan bu renkte çizilir (ara katman yok).
  void part(String id) => tint == null
      ? ShadowArt.guard(c, id)
      : ShadowArt.guardTinted(c, id, tint);
  void bone(Offset a, Offset b, double r1, double r2) =>
      _bone(c, a, b, r1, r2, tint ?? const Color(0xFF000000));

  final bob = _bob(phase, weight);
  final hipY = 588 + bob;
  // Bacaklar (kalçadan bileğe iki kemik, çizilmiş çizme).
  void leg(double hipX, double footX, double p, String boot, double bootX) {
    final f = _foot(p, weight, run);
    final foot = Offset(footX + f.dx, 777 + f.dy);
    final ankle = foot - const Offset(0, 46);
    final hip = Offset(hipX, hipY);
    final (knee, end) = solveLimb(hip, ankle, 94, 90, bend: 1);
    bone(hip, knee, 14, 12);
    bone(knee, end, 12, 9);
    c.save();
    c.translate(end.dx - bootX, end.dy + 46 - 777);
    part(boot);
    c.restore();
  }

  leg(244, 244, phase + .5, 'boot-back', 224);
  leg(309, 309, phase, 'boot-front', 350);
  // Üst beden kalçadan öne eğilir.
  final hip = Offset(276, hipY);
  c.save();
  c.translate(hip.dx, hip.dy);
  c.rotate(lean);
  c.translate(-hip.dx, -hip.dy + bob);
  c.save();
  c.translate(192, 350);
  c.rotate(-.06 * math.sin(2 * math.pi * phase) * weight - run * 0.2);
  c.translate(-192, -350);
  part('arm-back');
  c.restore();
  for (final id in ['torso', 'belt-and-pouch', 'coat-wear']) {
    part(id);
  }
  c.save();
  c.translate(251, 459);
  c.rotate(.08 * math.sin(2 * math.pi * phase + .5) * weight);
  c.translate(-251, -459);
  part('keys');
  c.restore();
  c.save();
  const neck = Offset(305, 282);
  c.translate(neck.dx, neck.dy);
  c.rotate(-0.22 * doubt);
  c.translate(-neck.dx + doubt * 14, -neck.dy);
  part('head');
  c.restore();
  final shift = _shift(phase, weight);
  const shoulder = Offset(301, 341);
  final wrist = _guardStaffGrip + shift;
  final (elbow, end) = solveLimb(shoulder, wrist, 90, 87, bend: -1);
  bone(shoulder, elbow, 17, 15);
  bone(elbow, end, 14, 11);
  c.save();
  c.translate(shift.dx, shift.dy);
  c.translate(_guardStaffGrip.dx, _guardStaffGrip.dy);
  c.rotate(staffAngle);
  c.translate(-_guardStaffGrip.dx, -_guardStaffGrip.dy);
  part('staff');
  part('hand-front');
  c.translate(guardLampPivot.dx, guardLampPivot.dy);
  c.rotate(lampAngle);
  c.translate(-guardLampPivot.dx, -guardLampPivot.dy);
  part('lantern');
  c.restore();
  c.restore();
}

// ================================================================ Medusa

/// Medusa'nın görsel durumu: yılanların zamanı ve enerjisi (gözler açıldıkça
/// kıvranır, taşa dönünce donar).
class MedusaArtState {
  double snakeTime = 0;
  double energy = .25;

  void update(double dt, {required double eyes, required bool sealed}) {
    if (sealed) return;
    snakeTime += dt;
    energy += (.25 + .75 * eyes - energy) * (1 - math.exp(-dt * 4));
  }
}

/// Çizimin ölçeği ve gözlerin ortası (sanat birimi).
const double medusaArtScale = 0.105;
const Offset medusaEyes = Offset(363, 392);

/// Sarnıç taşı tonunda Medusa: canlı yılanlar, açılıp kapanan gözler.
/// Gözlerin ortası yerelde [eyesAt]'tadır.
void drawStoneMedusa(
  Canvas c,
  MedusaArtState s, {
  required Offset eyesAt,
  required double eyes,
  required bool sealed,
  double lidStrain = 0,
}) {
  c.save();
  c.translate(eyesAt.dx, eyesAt.dy);
  c.scale(medusaArtScale);
  c.translate(-medusaEyes.dx, -medusaEyes.dy);
  c.saveLayer(
    const Rect.fromLTRB(-60, -60, 760, 760),
    Paint()
      ..colorFilter = ColorFilter.matrix(
        sealed
            ? const <double>[
                0.28, 0.42, 0.10, 0, 0, //
                0.27, 0.42, 0.10, 0, 0, //
                0.25, 0.40, 0.10, 0, 0, //
                0, 0, 0, 1, 0,
              ]
            : const <double>[
                0.30, 0.45, 0.10, 0, 0, //
                0.28, 0.45, 0.10, 0, 0, //
                0.24, 0.38, 0.10, 0, 0, //
                0, 0, 0, 1, 0,
              ],
      ),
  );
  for (var i = 0; i < 9; i++) {
    _snake(c, s, i);
  }
  for (final id in ['stone-base', 'face-planes', 'ears', 'eye-sockets']) {
    ShadowArt.medusa(c, id);
  }
  final e = eyes.clamp(0.0, 1.0);
  if (e < 1) {
    c.saveLayer(
      const Rect.fromLTRB(280, 360, 450, 430),
      Paint()..color = Color.fromRGBO(255, 255, 255, 1 - e),
    );
    ShadowArt.medusa(c, 'eyes-closed');
    c.restore();
  }
  if (lidStrain > 0 && !sealed) {
    final growth = lidStrain.clamp(0.0, 1.0);
    final seam = Paint()
      ..color = const Color(0xFF100E0C).withValues(alpha: 0.90 * growth)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final (x, side) in [(322.0, -1.0), (407.0, 1.0)]) {
      c.drawPath(
        Path()
          ..moveTo(x, 391)
          ..lineTo(x + side * 9 * growth, 392 + 3 * growth)
          ..lineTo(x + side * 17 * growth, 391 - 4 * growth)
          ..lineTo(x + side * 28 * growth, 392 + 2 * growth),
        seam,
      );
      if (growth > .45) {
        c.drawPath(
          Path()
            ..moveTo(x + side * 14 * growth, 391)
            ..lineTo(x + side * 19 * growth, 391 + 10 * growth)
            ..lineTo(x + side * 15 * growth, 391 + 15 * growth),
          seam,
        );
      }
    }
  }
  if (e > 0) {
    c.save();
    c.translate(0, 392);
    c.scale(1, math.max(.02, e));
    c.translate(0, -392);
    ShadowArt.medusa(c, 'eyes-awake');
    c.restore();
  }
  for (final id in [
    'nose',
    'mouth',
    'carved-hair-band',
    'temple-curls',
    'cracks',
    'medusa-face-texture',
    'stone-edge-light',
  ]) {
    ShadowArt.medusa(c, id);
  }
  c.restore();
  c.restore();
}

void _snake(Canvas c, MedusaArtState s, int index) {
  final raw = ShadowArt.snakeRoots(index);
  final pts = <Offset>[];
  for (var j = 0; j < raw.length; j++) {
    if (j == 0) {
      pts.add(raw[j]);
      continue;
    }
    final w = math.pow(j / 6, 1.2).toDouble();
    pts.add(
      raw[j] +
          Offset(
            math.sin(
                  s.snakeTime * (1.15 + index * .071) + index * 1.7 + j * .6,
                ) *
                10 *
                w *
                s.energy,
            math.sin(s.snakeTime * (.86 + index * .053) + index + j * .8) *
                8 *
                w *
                s.energy,
          ),
    );
  }
  final samples = <Offset>[];
  for (var seg = 0; seg < pts.length - 1; seg++) {
    final a = pts[math.max(0, seg - 1)], b = pts[seg], cc = pts[seg + 1];
    final d = pts[math.min(pts.length - 1, seg + 2)];
    for (var j = 0; j < 6; j++) {
      final t = j / 6, t2 = t * t, t3 = t2 * t;
      samples.add(
        (b * 2 +
                (cc - a) * t +
                (a * 2 - b * 5 + cc * 4 - d) * t2 +
                (-a + b * 3 - cc * 3 + d) * t3) *
            .5,
      );
    }
  }
  samples.add(pts.last);
  final left = <Offset>[], right = <Offset>[];
  for (var i = 0; i < samples.length; i++) {
    final v =
        samples[math.min(i + 1, samples.length - 1)] -
        samples[math.max(i - 1, 0)];
    final l = math.max(.001, v.distance);
    final r = 16 + (10 - 16) * (i / (samples.length - 1));
    final n = Offset(-v.dy / l * r, v.dx / l * r);
    left.add(samples[i] + n);
    right.add(samples[i] - n);
  }
  final outline = Path()..addPolygon([...left, ...right.reversed], true);
  c.drawPath(outline, Paint()..color = const Color(0xFF4E6A60));
  c.drawPath(
    outline,
    Paint()
      ..color = const Color(0xFF263B39)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );
  final tangent = samples.last - samples[samples.length - 2];
  c.save();
  c.translate(samples.last.dx, samples.last.dy);
  c.rotate(math.atan2(tangent.dy, tangent.dx));
  ShadowArt.medusa(c, 'snake-${(index + 1).toString().padLeft(2, '0')}-head');
  c.restore();
}
