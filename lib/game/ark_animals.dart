import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'myth_shapes.dart';

/// Gemi'nin hayvanları: oyma ahşap heykeller ve duvara düşen gölgeleri.
/// Aslan, geyik ve at gerçek hayvandan alınmış kamu malı siluetler
/// (MythShapes); fil ile zürafa aynı ölçülerle burada çizilir. Ayaklar y = 0
/// çizgisinde, baş sağda.
class ArkAnimal {
  ArkAnimal({
    required this.silhouette,
    this.strokes = const [],
    this.oyma = const [],
    this.benek = const [],
    this.uzak,
    required this.eye,
  });

  /// Bütün biçim: gövde, baş, dört bacak.
  final Path silhouette;

  /// Kuyruk, boynuz, diş gibi çizgiyle çizilen parçalar: (yol, kalınlık);
  /// kalınlık 0 ise dolu şekildir.
  final List<(Path, double)> strokes;

  /// Ustanın bıçağı: yele, kulak, omuz ve sağrı kıvrımları (yol, derinlik).
  final List<(Path, double)> oyma;

  /// Zürafanın benekleri, geyiğin ak lekeleri gibi oyuklar.
  final List<Path> benek;

  /// Uzak bacakların gövdenin dışında kalan kısmı: bir ton gölgede.
  final Path? uzak;

  final Offset eye;

  static final Map<String, ArkAnimal> _cache = {};

  static ArkAnimal of(String kind) => _cache[kind] ??= _build(kind);

  static const kinds = ['lion', 'elephant', 'giraffe', 'deer', 'horse'];
}

/// Kapalı Catmull-Rom eğrisi: noktalardan yumuşak bir dış hat.
Path smoothClosed(List<Offset> p) => _smooth(p);

Path _smooth(List<Offset> p) {
  final n = p.length;
  final path = Path()..moveTo(p[0].dx, p[0].dy);
  for (var i = 0; i < n; i++) {
    final p0 = p[(i - 1 + n) % n];
    final p1 = p[i];
    final p2 = p[(i + 1) % n];
    final p3 = p[(i + 2) % n];
    final c1 = p1 + (p2 - p0) / 6;
    final c2 = p2 - (p3 - p1) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  return path..close();
}

/// Açık eğri (kuyruk, boynuz).
Path _curve(List<Offset> p) {
  final path = Path()..moveTo(p[0].dx, p[0].dy);
  for (var i = 0; i < p.length - 1; i++) {
    final p0 = p[math.max(0, i - 1)];
    final p1 = p[i];
    final p2 = p[i + 1];
    final p3 = p[math.min(p.length - 1, i + 2)];
    final c1 = p1 + (p2 - p0) / 6;
    final c2 = p2 - (p3 - p1) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  return path;
}

List<Offset> _o(List<double> v) => [
  for (var i = 0; i < v.length; i += 2) Offset(v[i], v[i + 1]),
];

/// Köşeli birleşen yumuşak eğriler: her parça kendi içinde akar, parçaların
/// birleştiği yer (toynak, ayak tabanı) keskin kalır.
Path _sekil(List<List<double>> parcalar) {
  final yol = Path();
  for (var k = 0; k < parcalar.length; k++) {
    yol.extendWithPath(_curve(_o(parcalar[k])), Offset.zero);
  }
  return yol..close();
}

/// Uzak bacaklardan gövdenin örtmediği yer.
Path _ardinda(List<Path> ps) =>
    Path.combine(PathOperation.difference, _birlestir(ps.sublist(1)), ps.first);

Path _birlestir(List<Path> ps) =>
    ps.reduce((a, b) => Path.combine(PathOperation.union, a, b));

Path _olcekle(Path p, double s) => p.transform(
  (Float64List(16)
    ..[0] = s
    ..[5] = s
    ..[10] = 1
    ..[15] = 1),
);

/// Hazır siluetten oyma hayvan: çizgiler siluetin kendi ölçüsünde verilir.
ArkAnimal _hazir(
  Path yol,
  double s, {
  required Offset goz,
  List<(List<double>, double)> oyma = const [],
  List<Path> benek = const [],
}) => ArkAnimal(
  silhouette: _olcekle(yol, s),
  oyma: [for (final (p, w) in oyma) (_olcekle(_curve(_o(p)), s), w)],
  benek: [for (final b in benek) _olcekle(b, s)],
  eye: goz * s,
);

ArkAnimal _build(String kind) {
  switch (kind) {
    case 'lion':
      return _hazir(
        MythShapes.lion,
        0.62,
        goz: const Offset(57, -80),
        oyma: [
          // Yelenin gövdeye bittiği yer, içinde kat kat tutamlar.
          ([4, -84, 4, -70, 10, -56, 18, -44, 28, -32], 2.2),
          ([12, -88, 13, -72, 20, -58, 30, -44], 1.5),
          ([22, -92, 22, -76, 29, -62, 38, -50], 1.5),
          ([33, -95, 32, -80, 38, -66, 45, -56], 1.5),
          ([49, -95, 43, -84, 45, -72, 52, -62], 2),
          // Burun ve ağız.
          ([60, -76, 63, -72, 62, -68], 1.2),
          ([67, -67, 61, -66, 56, -62], 1.4),
          // Sağrı ve omuz.
          ([-26, -76, -17, -64, -20, -50, -34, -42], 1.8),
          ([-44, -74, -50, -60, -48, -48], 1.2),
          ([12, -44, 16, -34, 17, -22], 1.4),
          ([-8, -46, -4, -56, -6, -66], 1),
          ([0, -46, 2, -54], 1),
        ],
      );
    case 'deer':
      return _hazir(
        MythShapes.deer,
        0.84,
        goz: const Offset(37, -65.5),
        oyma: [
          ([20, -54, 12, -46, 13, -36, 21, -28], 1.7),
          ([-27, -52, -17, -44, -19, -33, -28, -27], 1.7),
          ([46, -61, 42, -61.5], 1.1),
          ([25, -60, 28, -48, 24, -38], 1.1),
        ],
        benek: [
          for (final (x, y) in const [
            (-14.0, -47.0),
            (-6.0, -48.0),
            (2.0, -48.0),
            (-10.0, -41.0),
            (-2.0, -42.0),
            (6.0, -42.0),
          ])
            Path()..addOval(
              Rect.fromCenter(center: Offset(x, y), width: 3, height: 2.4),
            ),
        ],
      );
    case 'horse':
      return _hazir(
        MythShapes.horse,
        0.78,
        goz: const Offset(50, -89),
        oyma: [
          // Yele tutamları.
          ([22, -86, 28, -78, 27, -70], 1.5),
          ([28, -92, 34, -84, 33, -75], 1.5),
          ([35, -97, 41, -89, 39, -80], 1.5),
          ([43, -99, 46, -94], 1.3),
          ([-20, -74, -10, -64, -13, -52, -24, -44], 1.8),
          ([22, -72, 16, -60, 21, -48, 32, -44], 1.8),
          ([-50, -62, -52, -48, -50, -36], 1.2),
          ([55, -72, 52, -74], 1.1),
        ],
      );
    case 'elephant':
      final fil = [
        _sekil([
          // Sağrıdan sırta, omuza, başın kubbesine, hortumun ucuna.
          [
            -45, -44, -46, -56, -41, -67, -30, -74, -14, -77, 2, -75, //
            14, -74, 22, -74, 27, -72, 32, -76, 39, -79, 46, -76, //
            51, -69, 54, -59, 56, -48, 57.5, -36, 58, -24, 59.5, -14, //
            63, -8.5, 68, -8, 70, -11, //
          ],
          [
            70, -11, 74, -9, 73, -4, 67, -1, 60, -2, 55, -7, //
            52.5, -16, 51, -28, 49, -38, 46, -44, 42, -42, 38, -39, //
            34, -36, 32.5, -30, 32.5, -18, 33, -8, 35, -2, 35, 0, //
          ],
          [
            21, 0, 21, -6, 20.5, -16, 18, -26, 13, -31, 2, -30.5, //
            -8, -31, -15, -34, -18, -28, -19.5, -18, -21, -8, -20, 0, //
          ],
          [-34, 0, -34.5, -6, -35, -16, -39, -26, -43, -34, -45, -44],
        ]),
        // Uzak bacaklar: ön ileri, arka geride adımda.
        _sekil([
          [30, -40, 37, -32, 41, -20, 44, -9, 47, -3, 47, 0],
          [34.5, 0, 34, -6, 30, -16, 24, -28, 22, -36],
        ]),
        _sekil([
          [-18, -40, -11, -30, -9, -18, -7, -7, -5, 0],
          [-17.5, 0, -18, -8, -20.5, -20, -26, -34],
        ]),
      ];
      return ArkAnimal(
        silhouette: _birlestir(fil),
        uzak: _ardinda(fil),
        strokes: [
          (_curve(_o([-44, -60, -50, -50, -51, -36, -49, -28])), 2),
          (_smooth(_o([-51, -31, -47, -31, -46, -21, -50, -18, -52, -24])), 0),
          // Fildişi: hortumun önünde yukarı kıvrılır.
          (_curve(_o([45, -46, 52, -38, 61, -35, 68, -39])), 3),
        ],
        oyma: [
          // Kulak: geniş, alt ucu sivri.
          (
            _smooth(
              _o([
                26,
                -74,
                34,
                -72,
                39,
                -63,
                37,
                -51,
                31,
                -41,
                25,
                -33,
                19,
                -39,
                11.5,
                -52,
                11,
                -65,
                17,
                -73,
              ]),
            ),
            2.4,
          ),
          (_curve(_o([22, -66, 21, -56, 25, -45])), 1.1),
          (_curve(_o([28, -67, 29, -57, 28, -47])), 1.1),
          // Sağrı, omuz, karın.
          (_curve(_o([-24, -70, -14, -58, -16, -44, -28, -36])), 1.8),
          (_curve(_o([11, -44, 10, -36, 16, -30])), 1.6),
          (_curve(_o([-10, -40, 0, -38, 8, -40])), 1),
          // Hortumun boğumları.
          for (final (x, y, w) in const [
            (49.5, -52.0, 7.0),
            (50.5, -45.0, 6.6),
            (51.5, -38.0, 6.2),
            (52.5, -31.0, 5.6),
            (53.0, -24.0, 5.4),
            (54.0, -17.0, 5.2),
          ])
            (_curve(_o([x, y, x + w * 0.5, y + 1.6, x + w, y])), 0.9),
          // Tırnaklar.
          for (final x in const [25.0, 29.0, 33.0, -31.0, -27.0, -23.0])
            (_curve(_o([x - 1.6, 0, x, -2.6, x + 1.6, 0])), 0.9),
        ],
        eye: const Offset(44, -64),
      );
    default: // zürafa
      final zurafa = [
        _sekil([
          [
            -26, -56, -26, -64, -20, -69, -10, -72, 1, -75, 9, -80, //
            15, -88, 20, -98, 24.5, -109, 28, -117, 32, -121, 36, -121, //
            41, -117, 47, -111.5, 53, -107, 55.5, -103.5, 53.5, -100.5, //
            48, -100, 42, -101.5, 37, -104, 34, -103, 31.5, -96, //
            29, -86, 27, -76, 25.5, -68, 24, -60, 22.5, -51, 21.5, -41, //
            21.6, -33, 22.6, -29.5, 21.4, -25, 20.6, -14, 21, -6, //
            24, -2, 24.4, 0, //
          ],
          [
            17, 0, 17.4, -6, 17.4, -14, 16.8, -25, 16, -31, 15.4, -40, //
            12.6, -50, 6, -53, -4, -52.5, -11, -52, -13, -45, //
            -15.6, -36, -17, -29, -16.8, -18, -16.4, -7, -13.6, -2, -13, 0, //
          ],
          [
            -20.6, 0, -20.6, -6, -21.4, -17, -23.4, -28, -22.4, -36, //
            -24, -46, -26, -56, //
          ],
        ]),
        _sekil([
          [
            21,
            -58,
            25,
            -46,
            28.6,
            -35,
            30,
            -29,
            30.6,
            -17,
            32.4,
            -6,
            35.6,
            -2,
            36,
            0,
          ],
          [28.8, 0, 28.6, -6, 26.8, -16, 24.8, -28, 20, -40, 13, -52],
        ]),
        _sekil([
          [
            -10,
            -56,
            -8.6,
            -44,
            -9.6,
            -34,
            -8.6,
            -27,
            -6.6,
            -15,
            -5,
            -6,
            -2,
            -2,
            -1.6,
            0,
          ],
          [-9, 0, -9.4, -6, -11.4, -16, -14.2, -28, -14.6, -38, -18, -52],
        ]),
      ];
      return ArkAnimal(
        silhouette: _birlestir(zurafa),
        uzak: _ardinda(zurafa),
        strokes: [
          (_curve(_o([31, -119, 29.6, -127])), 2.4),
          (_curve(_o([35.4, -120, 35.6, -128])), 2.4),
          (
            Path()
              ..addOval(
                Rect.fromCircle(
                  center: const Offset(29.4, -127.8),
                  radius: 2.1,
                ),
              )
              ..addOval(
                Rect.fromCircle(
                  center: const Offset(35.7, -128.8),
                  radius: 2.1,
                ),
              ),
            0,
          ),
          (
            _smooth(_o([30, -116, 25, -119.5, 19, -120, 21, -115.5, 27, -113])),
            0,
          ),
          (_curve(_o([-25, -64, -30, -56, -31, -44])), 1.7),
          (
            _smooth(
              _o([-32.4, -46, -29.4, -46, -28.6, -37, -31.4, -33, -33.4, -38]),
            ),
            0,
          ),
          // Dik yele.
          for (var i = 0; i < 9; i++)
            (
              _curve(
                _o([
                  9.0 + i * 2.05,
                  -80 - i * 4.0 - (i > 1 ? 1.0 : 0),
                  6.4 + i * 2.05,
                  -83 - i * 4.0 - (i > 1 ? 1.0 : 0),
                ]),
              ),
              1.6,
            ),
        ],
        oyma: [
          (_curve(_o([54, -103, 49.5, -103.6])), 1),
          (_curve(_o([22, -66, 15, -62, 14, -54])), 1.4),
          (_curve(_o([-18, -68, -11, -61, -13, -53])), 1.4),
        ],
        benek: [
          for (final p in const [
            [
              -22.0,
              -65.0,
              -16.0,
              -67.0,
              -14.0,
              -61.0,
              -19.0,
              -58.0,
              -23.0,
              -60.0,
            ],
            [-12.0, -69.0, -5.0, -70.0, -4.0, -64.0, -10.0, -62.0],
            [-2.0, -71.0, 5.0, -73.0, 7.0, -66.0, 0.0, -64.0],
            [8.0, -76.0, 14.0, -79.0, 16.0, -72.0, 10.0, -69.0],
            [-10.0, -60.0, -4.0, -62.0, -2.0, -56.0, -8.0, -55.0],
            [0.0, -61.0, 7.0, -63.0, 8.0, -57.0, 2.0, -55.5],
            [10.0, -66.0, 17.0, -69.0, 18.0, -62.0, 12.0, -60.0],
            [-22.0, -55.0, -17.0, -56.0, -16.0, -48.0, -20.0, -47.0],
            [15.0, -87.0, 20.0, -89.0, 21.0, -82.0, 16.0, -80.0],
            [19.0, -78.0, 24.0, -79.0, 23.0, -72.0, 19.0, -71.0],
            [21.0, -97.0, 26.0, -98.0, 25.5, -91.0, 21.0, -90.0],
            [25.0, -106.0, 30.0, -106.0, 29.0, -100.0, 25.0, -100.0],
            [15.0, -57.0, 21.0, -58.0, 20.0, -50.0, 17.0, -49.0],
          ])
            _smooth(_o(p)),
        ],
        eye: const Offset(39.5, -112),
      );
  }
}

const _agacAcik = Color(0xFFE0A768);
const _agac = Color(0xFF8E5A30);
const _agacKoyu = Color(0xFF3A1E10);

/// Oyma ahşap heykel: yuvarlak gövdesi üstten fenerle aydınlık, karnı ve
/// bacak içleri gölgede; kıvrımlar ustanın bıçağıyla açılmış oluk.
void drawCarvedAnimal(Canvas c, String kind, {double glow = 0}) {
  final a = ArkAnimal.of(kind);
  final b = a.silhouette.getBounds();
  Paint cizgi(Color r, double w, [double al = 1]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = r.withValues(alpha: al);
  if (glow > 0) {
    // Eşine kavuştu: ılık bir ışık.
    c.drawPath(
      a.silhouette,
      Paint()
        ..color = const Color(0xFFFFD08A).withValues(alpha: 0.5 * glow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }
  // Kuyruk, boynuz, diş: gövdenin ardında; altı koyu, üstü ışıklı.
  for (final (p, w) in a.strokes) {
    final dis = kind == 'elephant' && w == 3;
    if (w == 0) {
      c
        ..drawPath(p, Paint()..color = _agac)
        ..drawPath(p, cizgi(_agacKoyu, 0.8));
    } else {
      c
        ..drawPath(p, cizgi(_agacKoyu, w + 1))
        ..drawPath(p, cizgi(dis ? const Color(0xFFE8D8B8) : _agac, w));
    }
  }
  c
    ..drawPath(a.silhouette, cizgi(_agacKoyu, 1.8))
    ..drawPath(
      a.silhouette,
      Paint()
        ..shader = Gradient.linear(
          Offset(b.center.dx - 8, b.top),
          Offset(b.center.dx + 6, b.bottom),
          const [Color(0xFFC08648), _agac, Color(0xFF5C351B), _agacKoyu],
          const [0, 0.35, 0.68, 1],
        ),
    )
    ..save()
    ..clipPath(a.silhouette)
    // Yuvarlaklık: alttan kalın gölge, üstten ince ışık.
    ..drawPath(
      a.silhouette.shift(const Offset(-1.4, -3)),
      cizgi(_agacKoyu, 5, 0.32),
    )
    ..drawPath(
      a.silhouette.shift(const Offset(0.8, 1.3)),
      cizgi(_agacAcik, 2, 0.85),
    );
  if (a.uzak != null) {
    c
      ..drawPath(
        a.uzak!,
        Paint()..color = const Color(0xFF1E0E06).withValues(alpha: 0.58),
      )
      ..drawPath(a.uzak!, cizgi(_agacKoyu, 1.2, 0.8));
  }
  // Ahşabın damarı: çok hafif, gövde boyunca.
  for (var y = b.top + 4; y < b.bottom; y += 5) {
    final g = Path()..moveTo(b.left, y);
    for (var x = b.left; x <= b.right; x += 6) {
      g.lineTo(x, y + math.sin(x * 0.07 + y * 0.4) * 2);
    }
    c.drawPath(g, cizgi(_agacKoyu, 0.5, 0.2));
  }
  for (final p in a.benek) {
    c
      ..drawPath(p, Paint()..color = _agacKoyu.withValues(alpha: 0.62))
      ..drawPath(p.shift(const Offset(0.4, 0.7)), cizgi(_agacAcik, 0.6, 0.45));
  }
  for (final (p, w) in a.oyma) {
    c
      ..drawPath(
        p.shift(const Offset(0.7, 0.9)),
        cizgi(_agacAcik, w * 0.7, 0.55),
      )
      ..drawPath(p, cizgi(_agacKoyu, w, 0.85));
  }
  c.restore();
  // Göz: oyuk, içinde küçük bir ışık.
  c
    ..drawCircle(a.eye, 1.9, Paint()..color = const Color(0xFF1A0C06))
    ..drawCircle(
      a.eye.translate(0.5, -0.5),
      0.6,
      Paint()..color = const Color(0xFFFFE0A8),
    );
}

/// Hayvanın duvara düşen gölgesi: yumuşak kenarlı, tek parça.
void drawAnimalShadow(Canvas c, String kind, Color color, {double blur = 2.5}) {
  final a = ArkAnimal.of(kind);
  final p = Paint()
    ..color = color
    ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null;
  c.drawPath(a.silhouette, p);
  for (final (s, w) in a.strokes) {
    if (w == 0) {
      c.drawPath(s, p);
    } else {
      c.drawPath(
        s,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..maskFilter = p.maskFilter,
      );
    }
  }
}
