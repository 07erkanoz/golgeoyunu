// Yeni Sâye (A1): A1 çiziminin kendi parçalarından kesik kâğıt kukla.
// Parçalar tek bir duruş koordinatında (assets/kukla/saye_a1.json); kol,
// bacak, etek ve örgü "deri giydirme" ile eklemde yumuşakça bükülür (dikiş
// yok); örgü, atkı uçları, etek ve kavanozun ipi yaylı fizikle oynar;
// bacaklar ayağın yerine göre çözülür (topuk basar, ağırlık ayağa biner,
// parmak iter). Önizleme araçları (tools/preview/kukla*_test.dart) da
// buradaki parçaları kullanır.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data' show Float64List;
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

import 'palette.dart' show kInk;

typedef V = ui.Offset;

/// 2B dönüşüm: x' = a·x + c·y + tx, y' = b·x + d·y + ty.
class Af {
  const Af(this.a, this.b, this.c, this.d, this.tx, this.ty);
  final double a, b, c, d, tx, ty;
  Af operator *(Af o) => Af(
    a * o.a + c * o.b,
    b * o.a + d * o.b,
    a * o.c + c * o.d,
    b * o.c + d * o.d,
    a * o.tx + c * o.ty + tx,
    b * o.tx + d * o.ty + ty,
  );
  static Af t(V p) => Af(1, 0, 0, 1, p.dx, p.dy);
  static Af r(double th) =>
      Af(math.cos(th), math.sin(th), -math.sin(th), math.cos(th), 0, 0);
  static Af s(double k) => Af(k, 0, 0, k, 0, 0);

  /// Duruştaki [rest] noktası dünyada [at]'a gelir, [th] kadar döner.
  static Af bone(V at, double th, double k, V rest) =>
      t(at) * r(th) * s(k) * t(-rest);
  V call(V p) => V(a * p.dx + c * p.dy + tx, b * p.dx + d * p.dy + ty);
}

double sm(double v) {
  final c = v.clamp(0.0, 1.0);
  return c * c * (3 - 2 * c);
}

double ang(V v) => math.atan2(v.dy, v.dx);
V rot(V v, double th) => V(
  v.dx * math.cos(th) - v.dy * math.sin(th),
  v.dx * math.sin(th) + v.dy * math.cos(th),
);

/// Bir katman: halkaları ve her köşenin kemik ağırlıkları.
class Layer {
  Layer(this.rings, this.color, this.weights);
  final List<List<V>> rings;
  final ui.Color color;
  final List<List<List<(int, double)>>> weights;

  ui.Path path(List<Af> bones) {
    // Deliği olan parçalar (etek oymaları) çift-tek kuralıyla; ötekiler
    // kendi üstüne katlanınca delik açılmasın diye sıfır-olmayan kuralla.
    final p = ui.Path()
      ..fillType = rings.length > 1
          ? ui.PathFillType.evenOdd
          : ui.PathFillType.nonZero;
    for (var r = 0; r < rings.length; r++) {
      final pts = <V>[];
      for (var i = 0; i < rings[r].length; i++) {
        var x = 0.0, y = 0.0;
        for (final (b, w) in weights[r][i]) {
          final q = bones[b](rings[r][i]);
          x += q.dx * w;
          y += q.dy * w;
        }
        pts.add(V(x, y));
      }
      p.addPolygon(pts, true);
    }
    return p;
  }

  /// Etek oymaları gibi iç halkaların yolu (altın işlemeler için).
  ui.Path innerPath(List<Af> bones) {
    final p = ui.Path();
    for (var r = 1; r < rings.length; r++) {
      final pts = <V>[];
      for (var i = 0; i < rings[r].length; i++) {
        var x = 0.0, y = 0.0;
        for (final (b, w) in weights[r][i]) {
          final q = bones[b](rings[r][i]);
          x += q.dx * w;
          y += q.dy * w;
        }
        pts.add(V(x, y));
      }
      p.addPolygon(pts, true);
    }
    return p;
  }
}

/// Zincirin (örgü, atkı) yaylı fiziği: uçlar ağırlıkla sarkar, köke geç
/// tepki verir; duruştaki biçimine doğru yumuşakça çekilir.
class Chain {
  Chain(this.rest, this.stiff);
  final List<V> rest;
  final List<double> stiff;
  List<V>? p, prev;

  void step(Af parent, double k, double dt, V gravity, V wind) {
    final target = [for (final r in rest) parent(r)];
    p ??= List.of(target);
    prev ??= List.of(target);
    final pp = p!, pv = prev!;
    pp[0] = target[0];
    pv[0] = target[0];
    for (var i = 1; i < pp.length; i++) {
      final v = (pp[i] - pv[i]) * 0.92;
      pv[i] = pp[i];
      pp[i] = pp[i] + v + (gravity + wind) * (dt * dt);
    }
    for (var it = 0; it < 4; it++) {
      for (var i = 1; i < pp.length; i++) {
        if (it == 0) {
          // Biçimine dön: kendi kolunun duruştaki yönüne göre (yalnız ilk
          // adımda uygulanır ki rüzgâr ve savrulma ezilmesin).
          final restDir = rest[i] - rest[i - 1];
          final parentRot = i == 1
              ? ang(target[1] - target[0]) - ang(rest[1] - rest[0])
              : ang(pp[i - 1] - pp[i - 2]) - ang(rest[i - 1] - rest[i - 2]);
          final want = pp[i - 1] + rot(restDir, parentRot) * k;
          pp[i] = pp[i] + (want - pp[i]) * (stiff[i] * 0.65);
        }
        // Boyu sabit.
        final restDir = rest[i] - rest[i - 1];
        final d = pp[i] - pp[i - 1];
        final len = restDir.distance * k;
        if (d.distance > 1e-6) {
          pp[i] = pp[i - 1] + d / d.distance * len;
        }
      }
    }
  }

  /// Her kolun dönüşümü.
  List<Af> bones(double k) => [
    for (var i = 0; i + 1 < rest.length; i++)
      Af.bone(
        p![i],
        ang(p![i + 1] - p![i]) - ang(rest[i + 1] - rest[i]),
        k,
        rest[i],
      ),
  ];
}

/// Çoklu çizgi üzerinde en yakın noktanın baştan uzaklığı.
double along(List<V> line, V v) {
  var best = double.infinity, at = 0.0, acc = 0.0;
  for (var i = 0; i + 1 < line.length; i++) {
    final a = line[i], b = line[i + 1];
    final ab = b - a;
    final t =
        (((v - a).dx * ab.dx + (v - a).dy * ab.dy) /
                (ab.dx * ab.dx + ab.dy * ab.dy))
            .clamp(0.0, 1.0);
    final q = a + ab * t;
    final d = (v - q).distance;
    if (d < best) {
      best = d;
      at = acc + ab.distance * t;
    }
    acc += ab.distance;
  }
  return at;
}

/// Zincir boyunca ağırlık: köşe hangi kolun üstündeyse onun, eklemlerde
/// komşusuyla karışık.
List<(int, double)> chainWeights(List<V> line, V v, int first, double band) {
  final u = along(line, v);
  var acc = 0.0;
  final joints = <double>[];
  for (var i = 0; i + 1 < line.length; i++) {
    acc += (line[i + 1] - line[i]).distance;
    joints.add(acc);
  }
  final n = line.length - 1;
  final w = List.filled(n, 0.0);
  var seg = 0;
  while (seg < n - 1 && u > joints[seg]) {
    seg++;
  }
  w[seg] = 1;
  // Eklemin iki yanında yumuşak geçiş.
  if (seg > 0) {
    final k = sm((u - (joints[seg - 1] - band)) / (2 * band));
    w[seg] = k;
    w[seg - 1] = 1 - k;
  }
  if (seg < n - 1 && u > joints[seg] - band) {
    final k = sm((u - (joints[seg] - band)) / (2 * band));
    final base = w[seg];
    w[seg] = base * (1 - k);
    w[seg + 1] = base * k;
  }
  return [
    for (var i = 0; i < n; i++)
      if (w[i] > 1e-4) (first + i, w[i]),
  ];
}

// ------------------------------------------------------------ oyundaki Sâye

/// Kuklayı süren oyuncu durumu (her karede Player doldurur).
class KuklaInput {
  /// Yerde mi, havada mı, tutunuyor mu, zincirde mi: [KuklaMode].
  KuklaMode mode = KuklaMode.ground;

  /// İleri doğru hız (bakış yönünde +) ve düşey hız, dünya birimi/sn.
  double forward = 0;
  double vy = 0;

  /// Çömelme (1), parmak ucu (0..1 arası hafif çöküş), itme.
  bool crouching = false;
  bool sneaking = false;
  bool pushing = false;
  V? pushTarget;

  /// Yuvarlanmanın ilerlemesi (0..1); eksi: yuvarlanmıyor.
  double roll = -1;

  /// Dizlerin kırılması (0..1; kayakta), çömelmeden ayrı: kavanoz saklanmaz.
  double bend = 0;

  /// Kayakta: gövde öne eğik, kollar dengede; [skiAir] 1 iken havada
  /// (dizler karna toplanır, kayaklar ayakla birlikte kalkar, kollar açılır).
  bool ski = false;
  double skiAir = 0;

  /// Kavanozun örtülmesi (0..1): çömelince, saklanınca.
  double shield = 0;

  /// İniş çöküşü (sn, geri sayar) ve en büyük değeri.
  double landDip = 0;

  /// Tutunulan kenarın köşesi (ayak merkezine göre, bakış yönünde +x).
  V grip = V.zero;

  /// Kenara çıkışın ilerlemesi (0..1).
  double climb = 0;

  /// Tutunurken kendini ne kadar yukarı çekmiş (0: kollar gergin asılı, 1:
  /// dirsekler bükük, göğsü kenarda; alçak kenarlarda başı yukarıda kalsın).
  double pull = 0;

  /// Perde (yönetilen sahne): tırmanışta eller sete tam oturur, dirsek yön
  /// değiştirmez (oyunda kapalı; oyundaki tırmanış değişmez).
  bool exactArms = false;

  /// Perde: her adım tam boyunda, adım sayısı gidilen yola göre. Yavaş
  /// giderken adım sıklaşmaz, yavaşlar (oyunda kapalı: oyundaki yürüyüş
  /// değişmez). Kapalıyken yavaş yürüyüşte adım kısalır, saniyede bir
  /// buçuğun altına inmez; perdede yavaş kayan Sâye kısacık, sık adımlar
  /// atıyordu.
  bool longStride = false;

  /// Perde: ayaklar tek tek basar ([SayeKukla._planFeet]). Basan ayak
  /// dünyada kıpırdamaz; durunca geride kalan ayak kısa bir adımla toplanır.
  bool steps = false;

  /// Perde: zeminin yükselip alçalması (aşağı +, birim/sn; yokuş, merdiven).
  double slopeV = 0;

  /// Bir dizinin üstüne çöküş (0..1; perde).
  double kneel = 0;

  /// Ayak merkezinin dünyadaki yüksekliği (zincirde el el üstüne tırmanış).
  double worldY = 0;

  /// Kavanozun ışığı (0..1) ve titreşim.
  double light = 1;

  /// Öne/aşağı uzanma (0..1): sudan kavanozu alırken veya önünde tutarken.
  double reach = 0;

  /// Yüzüşte kulaç evresi (tam sayı = bir kulaç); boşsa kendi zamanıyla.
  double? stroke;

  // Oyun hareketleri; PerdeSaye kendi sahne pozlarını kullanır.
  bool naturalMotion = false;
  bool ledgeContact = false;
  double chainScale = 1;
  double chainWave = 0;
  double chainRail = 0;
  double ropeTilt = 0;
  double ropePump = 0;
  double ledgeSway = 0;
  V? ledgeAhead;
  bool jarOnBelt = false;
  double iceGlide = 0;
  double skiLoad = 0;
  double waterExit = 0;
  double breathEffort = 0;
  bool surfaceBreath = false;

  /// Aynı girişin kopyası (gölge, Sâye'nin bir an önceki hâlini tekrar eder).
  KuklaInput copy() => KuklaInput()
    ..mode = mode
    ..forward = forward
    ..vy = vy
    ..crouching = crouching
    ..sneaking = sneaking
    ..pushing = pushing
    ..pushTarget = pushTarget
    ..roll = roll
    ..bend = bend
    ..ski = ski
    ..skiAir = skiAir
    ..shield = shield
    ..landDip = landDip
    ..grip = grip
    ..climb = climb
    ..pull = pull
    ..worldY = worldY
    ..light = light
    ..reach = reach
    ..stroke = stroke
    ..naturalMotion = naturalMotion
    ..chainScale = chainScale
    ..chainWave = chainWave
    ..chainRail = chainRail
    ..ropeTilt = ropeTilt
    ..ropePump = ropePump
    ..ledgeContact = ledgeContact
    ..ledgeSway = ledgeSway
    ..ledgeAhead = ledgeAhead
    ..jarOnBelt = jarOnBelt
    ..iceGlide = iceGlide
    ..skiLoad = skiLoad
    ..waterExit = waterExit
    ..breathEffort = breathEffort
    ..surfaceBreath = surfaceBreath;
}

enum KuklaMode { ground, air, hang, climbUp, vine, swim, swing, glide }

class _Pose {
  _Pose({
    required this.hip,
    required this.lean,
    this.headA = 0,
    required this.fF,
    this.pF = 0,
    required this.fB,
    this.pB = 0,
    this.sf = 0,
    this.ef = 0,
    this.sb = 0.81,
    this.eb = 0.6,
  });
  V hip;
  double lean, headA;
  V fF;
  double pF;
  V fB;
  double pB;
  double sf, ef, sb, eb;

  _Pose lerp(_Pose o, double t) {
    double l(double a, double b) => a + (b - a) * t;
    // Kol açıları IK'dan gelir ve ±π'de farklı sarılmış olabilir: doğrusal
    // karışım kolu uzun yoldan (neredeyse tam tur) döndürür.
    double a(double a, double b) =>
        a + math.atan2(math.sin(b - a), math.cos(b - a)) * t;
    return _Pose(
      hip: V.lerp(hip, o.hip, t)!,
      lean: l(lean, o.lean),
      headA: l(headA, o.headA),
      fF: V.lerp(fF, o.fF, t)!,
      pF: l(pF, o.pF),
      fB: V.lerp(fB, o.fB, t)!,
      pB: l(pB, o.pB),
      sf: a(sf, o.sf),
      ef: a(ef, o.ef),
      sb: a(sb, o.sb),
      eb: a(eb, o.eb),
    );
  }
}

/// Oyundaki Sâye kuklası: her oyuncunun kendi fiziği (örgü, atkı, etek,
/// kavanoz) ve adım evresi; parçalar bütün kuklalarda ortak.
class SayeKukla {
  // ------------------------------------------------------ ortak parçalar
  // Simsiyah (0xFF07050F) veya morumsu ton yerine doğal mat is-antrasit siyahı.
  static const ink = ui.Color(0xFF181514);
  static const red = ui.Color(0xFFC2402E);
  // Uzaktaki kol ve bacak bir ton açık mat antrasit: iki bacak birbirine karışmaz.
  static const far = ui.Color(0xFF24201E);

  /// Önizlemede uzuvlar ayrı renkte (yakın kol kırmızı, yakın bacak turuncu,
  /// uzak kol mavi, uzak bacak camgöbeği): hangi kol hangi bacakla salınıyor
  /// görünsün.
  static bool debugLimbs = false;
  static const _debugLimb = {
    'kolF': ui.Color(0xFFE03020),
    'bacakF': ui.Color(0xFFF09020),
    'kolB': ui.Color(0xFF2040E0),
    'bacakB': ui.Color(0xFF20C0D0),
  };

  // Kemikler.
  static const _torso = 0, _skirt = 1, _head = 2;
  static const _upF = 3, _foF = 4, _upB = 5, _foB = 6;
  static const _thF = 7, _shF = 8, _ftF = 9, _thB = 10, _shB = 11, _ftB = 12;
  static const _braid0 = 13, _scarf0 = 18;
  // Duruştaki eklem yerleri.
  static const _hip0 = V(830, 1330);
  static const _neck = V(813, 705);
  static const _waist = V(845, 1050);
  static const _sF = V(905, 770), _eF = V(1085, 960), _hF = V(1420, 955);
  // Uzaktaki kol ve bacak öndekinin hemen ardında; bacaklar başın altında.
  static const _backArm = V(-55, 0),
      _nearLeg = V(-84, 0),
      _backLeg = V(-106, 0);
  static const _legH = V(900, 1330),
      _legK = V(921, 1540),
      _legA = V(957, 1732.5);
  // Gövdenin yan hatları: (y, eski sırt, eski karın, yeni sırt, yeni karın).
  static const _torsoLine = <(double, double, double, double, double)>[
    (690, 762, 812, 762, 812),
    (750, 724, 938, 726, 930),
    (800, 707, 961, 712, 942),
    (900, 691, 985, 702, 942),
    (1000, 682, 1002, 700, 946),
    (1050, 683, 1020, 700, 955),
    (1100, 666, 1041, 688, 972),
    (1200, 624, 1085, 650, 1016),
    (1300, 569, 1127, 600, 1064),
    (1370, 533, 1158, 566, 1094),
    (1450, 620, 1080, 640, 1030),
  ];
  // Tabanın yere değen iki ucu: topuğun dibi ve burnun altı.
  static const _toe = V(1110, 1892.5), _heel = V(925, 1892.5);
  static const _sole = 1892.5;

  /// Duruş çiziminden dünya birimine ölçek: Sâye ~36 birim boyunda (çarpışma
  /// kutusu 28; baş ve örgüler kutunun üstüne taşar).
  static const k = 0.021;

  /// Önizleme araçlarındaki (k = 0,24) piksel ölçüleri buraya: 1 px.
  static const _px = k / 0.24;

  static final Map<String, Layer> _layers = {};
  static List<V> _braidLine = const [];
  static List<V> _scarfLine = const [];
  static bool get ready => _layers.isNotEmpty;

  /// Son yükleme hatası (tanı için).
  static String? lastError;

  static final _lt = (_legK - _legH).distance, _ls = (_legA - _legK).distance;
  static final double _legLen = (_lt + _ls) * k;
  static final _upper = (_eF - _sF).distance, _fore = (_hF - _eF).distance;

  /// Ayakta kalçanın yüksekliği (ayak merkezine göre): bacaklar doğal dik.
  static final double _standY = -(_sole - _legA.dy) * k - _legLen * 0.968;

  /// Kalçanın yatay yeri: ayaklar ayak merkezinin (kutunun ortasının)
  /// altında.
  static final double _hipX =
      -((_toe.dx + _heel.dx) / 2 - _hip0.dx + _nearLeg.dx) * k;

  static Future<void> load() async {
    if (ready) return;
    try {
      final data = jsonDecode(
        await rootBundle.loadString('assets/kukla/saye_a1.json'),
      ) as Map<String, dynamic>;
      _build(data);
    } catch (e) {
      lastError = '$e';
      _layers.clear();
    }
  }

  static void _build(Map<String, dynamic> data) {
    List<List<V>> ringsOf(dynamic j, [V shift = V.zero]) => [
      for (final r in j as List)
        [
          for (final q in r as List)
            V((q[0] as num).toDouble(), (q[1] as num).toDouble()) + shift,
        ],
    ];
    List<V> pts(dynamic j) => [
      for (final q in j as List)
        V((q[0] as num).toDouble(), (q[1] as num).toDouble()),
    ];
    final L = data['layers'] as Map<String, dynamic>;
    // Çizimde çizmenin burnu yerden kalkıktı, dururken ayakları havaya
    // bakıyordu: taban düzlenir, burun yere iner.
    List<List<V>> legRings(V shift) => [
      for (final r in ringsOf(L['bacak']))
        [
          for (final v in r)
            v +
                shift +
                V(
                  // Şalvarın dizdeki kabarıklığı biraz alınır.
                  -0.26 *
                      math.max(0.0, v.dx - 930) *
                      math.exp(-math.pow((v.dy - 1530) / 130, 2)),
                  0.114 *
                      math.max(0.0, v.dx - 945) *
                      sm((v.dy - (_legA.dy + 10)) / 90),
                ),
        ],
    ];
    _braidLine = pts(data['braid']);
    _scarfLine = pts(data['scarf']);

    // Çizimde gövde öne, arkaya taştığının iki katı taşıyordu ve beli yoktu
    // (göbekli duruyordu): sırt ve karın hattı [_torsoLine]'a çekilir.
    double warp(V v) {
      var i = 0;
      while (i < _torsoLine.length - 2 && v.dy > _torsoLine[i + 1].$1) {
        i++;
      }
      final a = _torsoLine[i], b = _torsoLine[i + 1];
      final t = ((v.dy - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0);
      double mix(double p, double q) => p + (q - p) * t;
      final b0 = mix(a.$2, b.$2), f0 = mix(a.$3, b.$3);
      final b1 = mix(a.$4, b.$4), f1 = mix(a.$5, b.$5);
      return b1 + (v.dx - b0) / (f0 - b0) * (f1 - b1);
    }

    List<List<V>> bodyRings() => [
      for (final r in ringsOf(L['govde']))
        [for (final v in r) V(warp(v), v.dy)],
    ];

    Layer layer(
      List<List<V>> rings,
      ui.Color color,
      List<(int, double)> Function(V) w,
    ) => Layer(rings, color, [
      for (final r in rings) [for (final v in r) w(v)],
    ]);

    List<(int, double)> limb(V v, List<V> line, int a, int b, double band) {
      final u = along(line, v);
      final j = (line[1] - line[0]).distance;
      final kk = sm((u - (j - band)) / (2 * band));
      return [if (kk < 1) (a, 1 - kk), if (kk > 0) (b, kk)];
    }

    List<(int, double)> leg(V v, V shift, int th, int sh, int ft) {
      final h = _legH + shift, kn0 = _legK + shift, a = _legA + shift;
      final foot = sm((v.dy - (a.dy - 25)) / 50);
      // Diz geniş bir alanda bükülür (kumaş gibi): bacağın boyu boyunca.
      final u = along([h, kn0, a], v);
      final j = (kn0 - h).distance;
      final kn = sm((u - (j - 120)) / 240);
      final out = <(int, double)>[];
      if ((1 - foot) * (1 - kn) > 0) out.add((th, (1 - foot) * (1 - kn)));
      if ((1 - foot) * kn > 0) out.add((sh, (1 - foot) * kn));
      if (foot > 0) out.add((ft, foot));
      return out;
    }

    _layers
      ..clear()
      ..addAll({
        'kolB': layer(
          ringsOf(L['kol'], _backArm),
          far,
          (v) => limb(
            v,
            [_sF + _backArm, _eF + _backArm, _hF + _backArm],
            _upB,
            _foB,
            40,
          ),
        ),
        'bacakB': layer(
          legRings(_backLeg),
          far,
          (v) => leg(v, _backLeg, _thB, _shB, _ftB),
        ),
        'atki': layer(
          ringsOf(L['atki_uclar']),
          red,
          (v) => chainWeights(_scarfLine, v, _scarf0, 30),
        ),
        'orgu': layer(
          ringsOf(L['orgu']),
          ink,
          (v) => chainWeights(_braidLine, v, _braid0, 25),
        ),
        'kurdele': layer(
          ringsOf(L['kurdele']),
          red,
          (v) => chainWeights(_braidLine, v, _braid0, 25),
        ),
        'bacakF': layer(
          legRings(_nearLeg),
          ink,
          (v) => leg(v, _nearLeg, _thF, _shF, _ftF),
        ),
        'govde': layer(bodyRings(), ink, (v) {
          final kk = sm((v.dy - 940) / 300);
          return [if (kk < 1) (_torso, 1 - kk), if (kk > 0) (_skirt, kk)];
        }),
        'bas': layer(ringsOf(L['bas']), ink, (v) => [(_head, 1)]),
        'goz': layer(
          ringsOf(data['eye']),
          const ui.Color(0xFFFFF1CF),
          (v) => [(_head, 1)],
        ),
        'dugum': layer(ringsOf(L['atki_dugum']), red, (v) => [(_torso, 1)]),
        'kolF': layer(
          ringsOf(L['kol']),
          ink,
          (v) => limb(v, [_sF, _eF, _hF], _upF, _foF, 40),
        ),
      });
  }

  static const _order = [
    'kolB',
    'bacakB',
    'atki',
    'orgu',
    'kurdele',
    'bacakF',
    'govde',
    'bas',
    'dugum',
    'kolF',
  ];

  // ------------------------------------------------------ kuklanın kendisi
  Chain? _braid, _scarf;
  double _skirtA = 0, _skirtV = 0;
  double _jarA = 0, _jarV = 0;
  V _prevHand = V.zero;
  V _handVel = V.zero;
  double _walked = 0;
  double _prevForward = 0;
  bool _fresh = true;
  double _time = 0;

  // Adım evresi, adımın genliği (durunca ayaklar birleşir), koşu payı.
  double _q = 0;
  double _amp = 0;
  double _run = 0;
  double _crouch = 0;
  double _hideArm = 0;
  double _reach = 0;
  double _push = 0;
  double _skiS = 0, _skiAirS = 0, _skiLift = 0;

  /// Kayakta havadayken ayakların kalkışı (kukla birimi): kayaklar da bu
  /// kadar yukarıda çizilir.
  double get skiLift => _skiLift;

  /// Kayakta havada olma (0..1, yumuşak geçişli).
  double get skiAir => _skiAirS;
  double _climbed = 0;
  double? _prevWorldY;

  // Hâller arası geçiş.
  KuklaMode? _mode;
  _Pose? _from;
  _Pose? _shown;

  // Ayak kilidi: [_ground]'un bastığını söylediği ayak, son çizilen yerinden
  // gövdenin ilerlediği kadar geri gider; adım boyu ya da evre değişse de
  // (kalkış, dönüş, iniş karışımı) yerde kaymaz. Analitik yerle fark
  // ayak havadayken kapanır.
  KuklaInput? _mainIn;
  bool _plantF = false, _plantB = false, _landing = false;
  bool _wasPlantF = false, _wasPlantB = false;
  double _lockF = 0, _lockB = 0;

  /// Yürüyüşün adım boyu için yavaşlamada yumuşatılmış hız.
  double _gaitV = 0;

  /// Havadaki pozun yumuşatılmış dikey hızı.
  double _airVy = 0;

  /// Yüzüşün yumuşatılmış hızı (poz karışımı için).
  double _swimSpeed = 0;

  /// Önceki karenin kulaç evresi (yalnız suda).
  double? _lastStroke;
  double _blendT = 1;
  double _blendDur = 0.1;

  // Son karenin kemikleri, kavanozu, ışığı.
  List<Af> _bones = const [];
  V _jar = V.zero;
  double _light = 1;
  double _hide = 0;
  double _jarBelt = 0;
  double _jarJolt = 0;
  double _breathPhase = 0;
  double _breathEffort = 0;

  /// Kavanozun yeri (ayak merkezine göre, bakış yönünde +x).
  V get jar => _jar;

  /// Omuz (ayak merkezine göre, bakış yönünde +x): kanatlar buraya takılır.
  V get shoulder => _bones.isEmpty ? V(0, _standY - 11) : _bones[_torso](_sF);

  /// Ayakların topuğu ve parmak ucu (ayak merkezine göre): yere basan uç
  /// kaymaz (testler).
  List<V> get soles => _bones.length > _ftB
      ? [
          _bones[_ftF](_heel + _nearLeg),
          _bones[_ftF](_toe + _nearLeg),
          _bones[_ftB](_heel + _backLeg),
          _bones[_ftB](_toe + _backLeg),
        ]
      : const [];

  /// Başlıca eklemler (ayak merkezine göre, bakış yönünde +x): hareket
  /// ölçümü testleri sıçramayı ve kaymayı bunlardan okur.
  Map<String, V> get joints => _bones.length > _ftB
      ? {
          'bas': _bones[_head](const V(940, 465)),
          'kalca': _bones[_torso](_hip0),
          'el': _bones[_foF](_hF),
          'arkaEl': _bones[_foB](_hF + _backArm),
          'diz': _bones[_shF](_legK + _nearLeg),
          'arkaDiz': _bones[_shB](_legK + _backLeg),
          'topuk': _bones[_ftF](_heel + _nearLeg),
          'parmak': _bones[_ftF](_toe + _nearLeg),
          'arkaTopuk': _bones[_ftB](_heel + _backLeg),
          'arkaParmak': _bones[_ftB](_toe + _backLeg),
        }
      : const {};

  static double _approach(double v, double to, double dt, double secs) =>
      v + (to - v) * (1 - math.exp(-dt / secs));

  // Ayağın yerdeki noktası: duruşta parmak ucu ve topuk zeminde.
  static double _footX(V shift) => _hipX + (_toe.dx - _hip0.dx + shift.dx) * k;
  static V _onToe(double xt, double y, double p) =>
      V(xt, y) + rot(_legA - _toe, p) * k;
  static V _onHeel(double xh, double y, double p) =>
      V(xh, y) + rot(_legA - _heel, p) * k;

  /// Adımın [ph] evresinde ayak (bilek ve eğim): yerdeyken dünyayla aynı
  /// yerde durur (topuk değer, düzleşir, parmak iter); havada parmağın
  /// kalktığı yerden topuğun değeceği yere kesintisiz bir yay çizer.
  (V, double) _gaitFoot(
    double ph,
    V shift,
    double g,
    double stance,
    double e,
    double run,
    double rest, [
    double liftK = 1,
  ]) {
    final heelBack = (_toe.dx - _heel.dx) * k;
    final base = _footX(shift) - 4 * _px + rest;
    if (ph < stance) {
      final u = ph / stance;
      final xt = base + g / 2 - g * u;
      if (u < 0.12) {
        final p = -0.22 * (1 - sm(u / 0.12)) * e;
        return (_onHeel(xt - heelBack, 0, p), p);
      }
      final p = 0.55 * sm((u - 0.62) / 0.38) * e;
      return (_onToe(xt, 0, p), p);
    }
    final u = (ph - stance) / (1 - stance);
    final p = (0.55 * (1 - sm(u / 0.55)) - 0.22 * sm((u - 0.45) / 0.55)) * e;
    // Havadaki ayak kavisli bir yayla doğrudan arkadan öne süzülür (havada
    // geri gitmez ya da gövdenin önüne fırlamaz).
    final arc = math.sin(math.pi * math.pow(u, 1 - 0.25 * run));
    final lift =
        (0.68 * (1 - 0.45 * _crouch) +
            arc * _legLen * (0.13 + 0.26 * run) * liftK) *
        e;
    final c0 = base - g / 2, c1 = base + g / 2 - heelBack;
    final cx = c0 + (c1 - c0) * sm(u);
    final ankle = V.lerp(
      _onToe(cx, -lift, p),
      _onHeel(cx, -lift, p),
      sm((u - 0.25) / 0.55),
    )!;
    return (ankle, p);
  }

  void _lockFeet(_Pose pose, KuklaInput i, double dt) {
    final shown = _shown;
    final ground = i.mode == KuklaMode.ground && shown != null;
    final adv = i.forward * (1 - i.iceGlide) * dt;
    final relax = math.exp(-dt / 0.08);
    // Dururken kalan fark yavaşça kapanır (ayaklar dinlenme yerine döner).
    final rest = math.exp(-dt / 0.3);
    // Yerde sabit kalan bilek değil temas noktası: basarken topuk, sonra
    // ayak parmak ucuna yuvarlanır.
    double contact(V ankle, double pitch, double now) =>
        ankle.dx + rot((now < 0 ? _heel : _toe) - _legA, pitch).dx * k;
    double lock(
      bool plant,
      bool was,
      V? prev,
      double prevP,
      V x,
      double p,
      double off,
    ) {
      if (ground && plant && was && prev != null) {
        final o = contact(prev, prevP, p) - adv - contact(x, p, p);
        return i.forward.abs() < 1 ? o * rest : o.clamp(-4.0, 4.0);
      }
      return off * relax;
    }

    // İnişte havadan yere karışım sürerken yürüyüş evresi havada dese de
    // tabanı yere değen ayak basıyor sayılır (yoksa yerde ileri sürüklenir).
    if (ground && _landing && _blendT < _blendDur) {
      bool sole(V ankle, double p) =>
          ankle.dy +
              math.max(rot(_heel - _legA, p).dy, rot(_toe - _legA, p).dy) * k >
          -0.7;
      _plantF = _plantF || sole(pose.fF, pose.pF);
      _plantB = _plantB || sole(pose.fB, pose.pB);
    }
    _lockF = lock(
      _plantF,
      _wasPlantF,
      shown?.fF,
      shown?.pF ?? 0,
      pose.fF,
      pose.pF,
      _lockF,
    );
    _lockB = lock(
      _plantB,
      _wasPlantB,
      shown?.fB,
      shown?.pB ?? 0,
      pose.fB,
      pose.pB,
      _lockB,
    );
    _wasPlantF = _plantF && ground;
    _wasPlantB = _plantB && ground;
    if (_lockF.abs() > 1e-4) pose.fF = pose.fF + V(_lockF, 0);
    if (_lockB.abs() > 1e-4) pose.fB = pose.fB + V(_lockB, 0);
  }

  // Dururken canlılık ve hızlanıp yavaşlarken gövdenin ağırlığı.
  double _idle = 0, _idleT = 0;
  double _kneelS = 0;

  /// Elindeki kavanozun kolu tuttuğu (0-1); eksi: daha belli değil.
  double _held = -1;
  double _slowV = 0, _swayA = 0, _swayV = 0;

  /// [from]-[to] arasında yumuşakça açılıp kapanan pencere (0-1).
  static double _window(double t, double from, double to) =>
      sm((t - from) / 0.55) * (1 - sm((t - to + 0.55) / 0.55));

  /// Durma süresi ve gövde yayı; yalnız oyuncunun kendi girdisiyle ilerler.
  void _stepPresence(KuklaInput i, double dt) {
    final calm =
        i.forward.abs() < 1 &&
        !i.crouching &&
        !i.sneaking &&
        !i.pushing &&
        !i.ski &&
        i.reach < 0.05 &&
        i.landDip <= 0;
    _idleT = calm ? _idleT + dt : 0;
    _idle = _approach(_idle, calm ? 1 : 0, dt, calm ? 0.45 : 0.09);
    // Yön değişince hız kukla ekseninde işaret değiştirir; gövde aynı
    // dünyada kaldığı için geciken hız da aynalanır.
    if (i.forward * _prevForward < 0) _slowV = -_slowV;
    _slowV = _approach(_slowV, i.forward, dt, 0.13);
    final free = !i.crouching && !i.pushing && !i.ski && i.iceGlide < 0.01;
    final target = free
        ? ((i.forward - _slowV) / 150).clamp(-1.0, 1.0) * 0.17
        : 0.0;
    // Az sönümlü yay: durunca geriye yaslanır, hafifçe öne gelip oturur.
    _swayV += ((target - _swayA) * 190 - _swayV * 15) * dt;
    _swayA += _swayV * dt;
  }

  // ------------------------------------------ perdede tek tek atılan adım
  // Ayak 0 yakındaki, 1 uzaktaki. Yerler ayak merkezine göre, ayağın
  // dinlenme yerinden farktır; gövde ilerledikçe basan ayak geri kalır.
  bool _planOn = false;
  final _foot = [0.0, 0.0]; // parmak ucu
  final _footY = [0.0, 0.0]; // yokuşta ayak merkezine göre yüksekliği
  final _footToY = [0.0, 0.0];
  final _footTo = [0.0, 0.0]; // havadaki ayağın varacağı yer
  final _footP = [0.0, 0.0]; // kalkarkenki eğim
  final _footLand = [9.0, 9.0]; // basalı geçen süre
  final _footStrike = [0.0, 0.0]; // basarken topuğun eğimi
  int _inAir = -1;
  int _lastSwing = 0;
  double _swingT = 0, _swingD = 0.4, _swingLen = 0;
  double _still = 0;

  static final _footHome = [
    // Dururken ayaklar üst üste binmez: yakındaki önde, uzaktaki arkada.
    _footX(_nearLeg) + 4 * _px,
    _footX(_backLeg) - 11 * _px,
  ];
  static final _footLen = (_toe.dx - _heel.dx) * k;

  /// Yüzünü öbür yana döndü: ayaklar yerde kaldığı yerde kalır.
  void turned() {
    for (var j = 0; j < 2; j++) {
      _foot[j] = -_foot[j];
      _footTo[j] = -_footTo[j];
    }
  }

  /// Geride kalan ayağın topuğu kalkar.
  static double _toeOff(double back) => 0.55 * sm((back - 1.4) / 6.5);

  List<(V, double)> _planFeet(KuklaInput i, double dt) {
    final v = i.forward.abs();
    final dir = i.forward < 0 ? -1.0 : 1.0;
    if (!_planOn) {
      _planOn = true;
      _inAir = -1;
      final p = _shown;
      for (var j = 0; j < 2; j++) {
        _footLand[j] = 9;
        _footY[j] = 0;
        _foot[j] = p == null
            ? 0
            : ((j == 0 ? p.fF : p.fB).dx -
                      rot(_legA - _toe, j == 0 ? p.pF : p.pB).dx * k -
                      _footHome[j])
                  .clamp(-9.0, 9.0);
      }
    }
    final moving = v > 1;
    _still = moving ? 0 : _still + dt;
    // İnsan gibi: hızlandıkça adım hem uzar hem sıklaşır.
    final len = moving
        ? (2.7 * math.sqrt(v)).clamp(4.5, _legLen * 1.08).toDouble() *
              (dir > 0 ? 1 : 0.5) // geri çekilirken küçük adımlar
        : 0.0;
    final adv = i.forward * dt;
    for (var j = 0; j < 2; j++) {
      _foot[j] -= adv;
      _footTo[j] -= adv;
      _footY[j] = (_footY[j] - i.slopeV * dt).clamp(-5.0, 5.0);
      _footToY[j] = (_footToY[j] - i.slopeV * dt).clamp(-5.0, 5.0);
      _footLand[j] += dt;
    }
    void lift(int j, double dur) {
      _inAir = j;
      _swingT = 0;
      _swingD = dur;
      _swingLen = len;
      _footP[j] = _toeOff(-_foot[j] * dir) * dir;
      _footTo[j] = moving ? len / 2 * dir + i.forward * dur : 0;
      _footToY[j] = moving
          ? (i.slopeV / v * len / 2 + i.slopeV * dur).clamp(-5.0, 5.0)
          : 0;
    }

    if (_inAir < 0) {
      if (moving) {
        // Hızlanırken geride kalan ayak bacağın boyunu aşmadan kalkar.
        if ((_foot[0] + _foot[1]) / 2 * dir < -0.2 * len ||
            math.min(_foot[0] * dir, _foot[1] * dir) < -0.68 * _legLen) {
          final d = (_foot[0] - _foot[1]) * dir;
          final j = d.abs() < 0.8 ? 1 - _lastSwing : (d < 0 ? 0 : 1);
          lift(j, (0.8 * len / v).clamp(0.2, 0.5).toDouble());
        }
      } else if (_still > 0.10) {
        final j =
            _foot[0].abs() + _footY[0].abs() > _foot[1].abs() + _footY[1].abs()
            ? 0
            : 1;
        if (_foot[j].abs() > 0.7 || _footY[j].abs() > 0.5) {
          lift(j, 0.30 + 0.012 * _foot[j].abs());
          _swingLen = _foot[j].abs();
        }
      }
    }
    if (_inAir >= 0) {
      final j = _inAir;
      // Adım sürerken gövde hızlandıysa ayak da çabuklaşır.
      final due = moving ? (0.8 * len / v).clamp(0.2, 0.5) : _swingD;
      _swingT += dt * math.max(1, _swingD / due);
      final left = math.max(0.0, _swingD - _swingT);
      final to = moving ? len / 2 * dir + i.forward * left : 0.0;
      // Hız değişirse varacağı yer yumuşakça kayar.
      _footTo[j] = _approach(_footTo[j], to, dt, 0.07);
      final toY = moving
          ? (i.slopeV / v * len / 2 + i.slopeV * left).clamp(-5.0, 5.0)
          : 0.0;
      _footToY[j] = _approach(_footToY[j], toY, dt, 0.07);
      if (_swingT >= _swingD) {
        _foot[j] = _footTo[j];
        _footY[j] = _footToY[j];
        _footLand[j] = 0;
        _footStrike[j] =
            -0.2 * dir * (_swingLen / 11).clamp(0.0, 1.0).toDouble();
        _lastSwing = j;
        _inAir = -1;
      }
    }
    // Kolların, başın ve eteğin evresi adımdan okunur.
    double phase;
    if (_inAir >= 0) {
      phase = 0.58 + 0.42 * (_swingT / _swingD) + (_inAir == 1 ? 0.5 : 0);
    } else {
      final ds = v > 1 ? 0.2 * len / v : 0.2;
      phase =
          0.08 * (_footLand[_lastSwing] / ds).clamp(0.0, 1.0) +
          (_lastSwing == 1 ? 0.5 : 0);
    }
    var d = (phase - _q) % 1.0;
    if (d > 0.5) d -= 1;
    _q = (_q + d * (1 - math.exp(-dt / 0.05))) % 1.0;

    return [
      for (var j = 0; j < 2; j++)
        if (j == _inAir)
          () {
            final u = (_swingT / _swingD).clamp(0.0, 1.0);
            final size = (_swingLen / 11).clamp(0.0, 1.0).toDouble();
            final strike = -0.2 * dir * size;
            final p =
                _footP[j] * (1 - sm(u / 0.55)) + strike * sm((u - 0.45) / 0.55);
            final up =
                math.sin(math.pi * math.pow(u, 0.9)) *
                _legLen *
                (0.075 + 0.085 * size);
            final x0 = _footHome[j] + _foot[j];
            final x1 = _footHome[j] + _footTo[j];
            final w = sm(u);
            final y = _footY[j] + (_footToY[j] - _footY[j]) * w - up;
            final toe = x0 + (x1 - x0) * w;
            // Parmaktan kalkar, topuğun üstüne iner.
            final h = dir > 0 ? sm((u - 0.25) / 0.55) : 0.0;
            return (
              V.lerp(_onToe(toe, y, p), _onHeel(toe - _footLen, y, p), h)!,
              p,
            );
          }()
        else
          () {
            final x = _footHome[j] + _foot[j];
            final land = 1 - sm(_footLand[j] / 0.11);
            if (land > 0 && dir > 0) {
              final p = _footStrike[j] * land;
              return (_onHeel(x - _footLen, _footY[j], p), p);
            }
            final p = _toeOff(-_foot[j] * dir) * (dir > 0 ? 1 : 0);
            return (_onToe(x, _footY[j], p), p);
          }(),
    ];
  }

  /// Taklada ne kadar toplanmış (0-1).
  static double _taklaTop(double t) =>
      sm(t / 0.24) * (1 - sm((t - 0.74) / 0.26));

  /// Takla: öne dalar, dizlerini çekip top olur, sırtının üstünden döner ve
  /// çömelmeden koşuya açılır. Gövde kemiklerle döner (tuval döndürülmez):
  /// örgü, atkı ve kavanoz dönüşün ardından savrulur.
  _Pose _takla(_Pose yer, double t) {
    // Topun merkezi: yuvarlanırken yerden hep aynı yükseklikte.
    const c = V(0.5, -8.2);
    final don = 2 * math.pi * sm((t - 0.05) / 0.82);
    final top = _taklaTop(t);
    const kalca = V(-2.6, 2.4), ayak = V(3.4, 2.6);
    const egim = 0.70;
    final hip = c + rot(kalca, don);
    final lean = egim + don;
    final yakin = c + rot(ayak, don),
        uzak = c + rot(ayak + const V(-1.6, -0.6), don);
    // Eller dizlerin önünde, kavanoz kucağında.
    final (sf, ef) = _armTo(
      _shoulder(hip, lean, V.zero),
      c + rot(const V(6.4, 0.6), don),
      lean,
      1,
    );
    final (sb, eb) = _armTo(
      _shoulder(hip, lean, _backArm),
      c + rot(const V(5.6, 2.2), don),
      lean,
      1,
    );
    final p = _Pose(
      hip: hip,
      lean: lean,
      headA: 0.95,
      fF: yakin,
      pF: don + 0.35,
      fB: uzak,
      pB: don + 0.35,
      sf: sf,
      ef: ef,
      sb: sb,
      eb: eb,
    );
    // Dönüşün ikinci yarısında duruşa tam tur sonrasından karışır.
    final tur = don > math.pi ? 2 * math.pi : 0.0;
    yer
      ..lean += tur
      ..pF += tur
      ..pB += tur;
    final s = yer.lerp(p, top);
    // Yere hep değer: baş, sırt, etek ve ayaklardan en alttaki zemine oturur
    // (baş yere gömülmez, gövde havada kalmaz).
    final boyun = s.hip + rot(_neck - _hip0, s.lean) * k;
    final bas = boyun + rot(const V(845, 455) - _neck, s.lean + s.headA) * k;
    final alt = [
      bas.dy + 5.2,
      _shoulder(s.hip, s.lean, V.zero).dy + 2.6,
      s.hip.dy + 3.2,
      s.fF.dy + 2.0,
      s.fB.dy + 2.0,
    ].reduce(math.max);
    final kay = V(0, -alt * sm(top * 1.6));
    s
      ..hip += kay
      ..fF += kay
      ..fB += kay;
    _plantF = _plantB = false;
    double sar(double a) => math.atan2(math.sin(a), math.cos(a));
    return s
      ..lean = sar(s.lean)
      ..pF = sar(s.pF)
      ..pB = sar(s.pB);
  }

  _Pose _ground(KuklaInput i, double dt) {
    final alive = i.naturalMotion && identical(i, _mainIn);
    if (alive) _stepPresence(i, dt);
    final idle = alive ? _idle : 0.0;
    final sway = alive ? _swayA : 0.0;
    // Ağırlık bir ayaktan öbürüne geçer; aralarda durur.
    final shift =
        idle * (math.sin(_idleT * 0.75) * 1.7).clamp(-1.0, 1.0).toDouble();
    // On bir saniyede bir: önce yukarı çevresine, sonra kavanozuna bakar.
    final turn = _idleT % 11;
    final lookUp = idle * _window(turn, 3.2, 5.4);
    final lookJar = idle * _window(turn, 7.4, 9.8);
    final v = i.forward.abs() * (1 - i.iceGlide);
    // Yavaş giderken de belirgin yürüyüş (perdede ağır yürüyüş): adım
    // kısalır ama saniyede iki adımın altına inmez, kollar yine sallanır.
    final plan = i.steps && v < (_planOn ? 66 : 56);
    // Yürüyüşten koşuya (ve geri) poz kısa bir karışımla geçer.
    if (i.steps && plan != _planOn && _shown != null && _mode == i.mode) {
      _from = _shown;
      _blendT = 0;
      _blendDur = 0.14;
    }
    if (!plan) _planOn = false;
    _amp = plan
        ? _approach(
            _amp,
            (math.sqrt(v / 26)).clamp(0.0, 1.0) * (v > 1 ? 1 : 0),
            dt,
            v > 1 ? 0.16 : 0.22,
          )
        : _approach(_amp, (v / 4).clamp(0.0, 1.0), dt, 0.06);
    _run = _approach(_run, ((v - 60) / 80).clamp(0.0, 1.0), dt, 0.15);
    _crouch = _approach(
      _crouch,
      i.crouching ? 1 : math.max(i.bend, i.sneaking ? 0.22 : 0),
      dt,
      0.08,
    );
    // Yalnız kavanoz varken ve uzanmıyorken çömelince kavanozu göğsüne saklar.
    final wantHide = i.crouching && i.light > 0.02 && i.reach < 0.05
        ? i.shield
        : 0.0;
    _hideArm = _approach(_hideArm, wantHide, dt, 0.08);
    _reach = _approach(_reach, i.reach.clamp(0.0, 1.0), dt, 0.07);
    _push = _approach(_push, i.pushing ? 1 : 0, dt, 0.1);
    final e = _amp, run = _run, kk = _crouch;
    // Tam çömelme: gövde öne kapanır, dizler iyice bükülür, baş ileri
    // bakar. Hafif çökmelerde (iniş, parmak ucu) karışmaz.
    final deep = i.naturalMotion ? sm((kk - 0.35) / 0.65) * (1 - _push) : 0.0;
    // Kalça salınımıyla desteklenen doğal adım açıklığı: çok sık ve telaşlı
    // adımlar yerine akıcı, okunaklı adım ritmi.
    final gBase =
        _legLen *
        (i.naturalMotion
            ? (1.60 - 0.10 * run - 0.26 * kk - 0.14 * _push)
            : (1.14 + 0.32 * run - 0.32 * kk - 0.12 * _push));
    final st0 = i.naturalMotion
        ? 0.62 - 0.32 * run + 0.026 * kk + 0.04 * _push
        : 0.58 - 0.28 * run;
    // Adım boyu yavaşlamayı kısa bir gecikmeyle izler: duvara çarpınca hız
    // tek karede sıfırlansa da havadaki ayak geri fırlamaz. Hızlanırken
    // gecikmez (basan ayak hızla aynı akmalı).
    _gaitV = v >= _gaitV ? v : _approach(_gaitV, v, dt, 0.06);
    final g = i.longStride
        ? gBase * e
        : math.min(gBase, _gaitV * st0 / 0.85) * e;
    // Kısa adımda ayak da az kalkar.
    final size = gBase > 0 ? (g / gBase).clamp(0.0, 1.0) : 0.0;
    var cad = 0.0;
    var stance = st0;
    if (v > 1 && g > 0.05) {
      cad = math.min(2.4 + 0.7 * run, v * st0 / g);
      stance = (g * cad / v).clamp(0.22, 0.68);
    }
    // Geri geri yürüyüşte evre tersine akar.
    final planned = plan ? _planFeet(i, dt) : null;
    if (planned == null) {
      _q = (_q + cad * dt * (i.forward < 0 ? -1 : 1)) % 1.0;
    } else {
      stance = 0.58;
    }
    final q = _q, qB = (q + 0.5) % 1.0;
    if (identical(i, _mainIn)) {
      final gait = planned == null && i.iceGlide < 0.001 && e > 0.02;
      _plantF = gait && q < stance;
      _plantB = gait && qB < stance;
    }
    var fF =
        planned?[0] ??
        _gaitFoot(
          q,
          _nearLeg,
          g,
          stance,
          e,
          run,
          (i.naturalMotion ? 13 : -3) * _px * (1 - e),
          0.45 + 0.55 * size,
        );
    var fB =
        planned?[1] ??
        _gaitFoot(
          qB,
          _backLeg,
          g,
          stance,
          e,
          run,
          (i.naturalMotion ? -20 : 2) * _px * (1 - e),
          0.45 + 0.55 * size,
        );
    // Diz çöküş: uzaktaki ayak geri açılıp dizini yere koyar, yakındaki
    // önde basar.
    _kneelS = _approach(_kneelS, i.kneel, dt, 0.05);
    final kn = sm(_kneelS);
    if (kn > 0.001) {
      final arc = math.sin(math.pi * kn) * 1.4;
      fF = (
        V.lerp(fF.$1, _onToe(_footHome[0] + 5.2, 0, 0), kn)! - V(0, arc),
        fF.$2 * (1 - kn),
      );
      fB = (
        V.lerp(fB.$1, _onToe(_footHome[1] - 7.0, 0, 1.05), kn)! -
            V(0, arc * 0.5),
        fB.$2 + (1.05 - fB.$2) * kn,
      );
    }
    final two = math.cos(4 * math.pi * (q - stance / 2));
    final weight = math.cos(4 * math.pi * (q - 0.15));
    final bob = i.naturalMotion
        ? two * (5.4 - 9.2 * run) * _px * (1 - 0.53 * kk - 0.29 * _push)
        : (run < 0.5 ? two * 3.8 : -two * 4.8) * _px;
    final breath =
        math.sin(_time * 2.6) * (i.naturalMotion ? 0.52 : 1.2) * _px * (1 - e);
    final dip = sm(i.landDip / 0.16);
    final farFwd = math.sin(2 * math.pi * (q - 0.07));
    final nearFwd = -math.sin(2 * math.pi * (q - 0.05));
    // Gövde dik; yürürken her adımda yumuşak ağırlık aktarımı; çömelince,
    // uzanırken ve iterken doğal öne eğiliş.
    final lean =
        (0.05 + (i.naturalMotion ? 0.21 : 0.22) * run + 0.016 * two) * e +
        sway -
        0.014 * shift +
        0.03 * lookJar -
        0.02 * lookUp +
        (i.naturalMotion ? 0.004 : 0.02) +
        (i.naturalMotion ? 0.25 : 0.38) * kk +
        0.47 * deep +
        0.035 * two * deep * e +
        0.22 * _reach +
        (i.naturalMotion ? 0.39 : 0.30) * _push +
        0.20 * dip;
    final hipY =
        _standY -
        (i.naturalMotion ? 0.23 * (1 - e) * (1 - kk) * (1 - _push) : 0) -
        bob * e +
        _legLen * 0.035 * run * e -
        breath +
        kk * _legLen * (i.naturalMotion ? 0.47 : 0.58) +
        deep * _legLen * 0.25 +
        kn * (-_lt * k - 0.9 - _standY) +
        (i.naturalMotion ? _push * (0.65 + 0.28 * weight * e) : 0) +
        dip * 32 * _px +
        0.16 * shift.abs();
    // Bacak basan ayağa yetişmeli (yetişmezse ayak kayar, havada kalır):
    // yalnız bacak boyu yetmediğinde kalça gerektiği kadar alçalır; dururken
    // dizler bükülmez.
    final hipX = i.naturalMotion
        ? _hipX +
              0.57 * (1 - e) +
              0.55 * shift -
              0.57 * kk -
              2.5 * deep -
              5.1 * _push +
              0.56 * weight * e * (1 - run)
        : _hipX - 16 * _px * kk;
    final pushBack = i.naturalMotion ? 2.8 * _push : 0.0;
    final front =
        fF.$1 +
        V((i.naturalMotion ? 8 : 16) * _px * kk + 1.3 * deep - pushBack, 0);
    final rear =
        fB.$1 -
        V((i.naturalMotion ? 7 : 12) * _px * kk + 1.5 * deep + pushBack, 0) +
        // Arkadaki topuk kalkar, parmak ucu yerde kalır.
        (_onToe(0, 0, 0.52) - _onToe(0, 0, 0)) * (deep * (1 - e));
    var y = hipY;
    for (final (f, shift) in [(front, _nearLeg), (rear, _backLeg)]) {
      final h0 = V(hipX, 0) + rot(_legH + shift - _hip0, lean) * k;
      final pelvisDx = ((f.dx - h0.dx) * 0.24).clamp(-1.8, 1.8);
      final legHip = V(h0.dx + pelvisDx, h0.dy);
      final dx = (f.dx - legHip.dx).abs();
      final reach = _legLen * 0.992;
      if (dx < reach) {
        final maxRise = f.dy - math.sqrt(reach * reach - dx * dx) - legHip.dy;
        if (y < maxRise) y = maxRise;
      }
    }
    final hasJar = i.light > 0.02;
    _held = _held < 0
        ? (hasJar ? 1 : 0)
        : _approach(_held, hasJar ? 1 : 0, dt, 0.11);
    final held = sm(_held);
    // Çizimde üst kol +46,5°, önkol 0° (yatay) çizilidir: ef=0 iken dirsek
    // doğal ~47° kırıktır. Kavanoz taşırken kol gövdenin önünde seçik ve
    // zarifçe uzanır (sf≈-0.06, ef≈0.04) ve adımla yumuşakça esner.
    // Kollar bacakların tersine salınır: yakın bacak öndeyken yakın kol
    // geride (aynı yandaki kol ve bacak birlikte gidince kukla gibi durur).
    final sfJar =
        -0.06 * (1 - 0.3 * run * e) +
        (-0.02 + 0.22 * run) * e +
        (0.22 + 0.30 * run) * nearFwd * e +
        math.sin(_time * 2.2) * 0.025 * (1 - e);
    final efJar =
        0.04 +
        (0.08 + 0.18 * run) * e +
        (0.06 + 0.08 * run) * math.sin(2 * math.pi * (q - 0.16)) * e +
        math.cos(_time * 2.2) * 0.02 * (1 - e);
    final sfEmpty =
        0.70 +
        (0.12 - 0.22 * run) * e +
        (0.34 + 0.30 * run) * nearFwd * e +
        math.sin(_time * 2.2) * 0.025 * (1 - e);
    final efEmpty =
        0.46 + (0.14 - 0.50 * run) * e - 0.18 * math.max(0, -nearFwd) * e;
    final headNod = math.sin(4 * math.pi * (q - stance / 2 - 0.08));
    var pose = _Pose(
      hip: V(hipX, y),
      lean: lean,
      headA:
          (-0.04 - 0.045 * headNod - (i.naturalMotion ? 0.10 : 0.04) * run) *
              e -
          0.55 * sway -
          0.17 * lookUp +
          0.19 * lookJar +
          math.sin(_time * 1.3) * 0.025 * (1 - e) -
          (i.naturalMotion ? 0.19 : 0.12) * kk -
          0.47 * deep +
          0.28 * _reach -
          0.2 * _push,
      fF: front,
      pF: fF.$2,
      fB: rear,
      pB: fB.$2 + (0.18 * kk + 0.34 * deep) * (1 - e),
      // Uzaktaki kol uzaktaki bacağın tersine salınır; öne gelince
      // gövdenin önünden görünür.
      sb:
          0.81 +
          (0.50 - 0.18 * run) * e +
          (farFwd > 0 ? 0.30 + 0.25 * run : 0.50 + 0.40 * run) * farFwd * e +
          math.sin(_time * 2.6) * 0.025 * (1 - e) +
          // Aniden dururken boştaki kol öne savrulup dengeler.
          2.2 * math.min(0.0, sway) +
          0.05 * shift,
      eb: 0.54 + (0.24 - 0.80 * run) * e - 0.30 * math.max(0, -farFwd) * e,
      // Kavanoz sönüp giderken kol pat diye inmez.
      sf:
          sfEmpty +
          ((i.naturalMotion
                      ? -0.07 +
                            0.28 * (1 - e) +
                            0.08 * nearFwd * e -
                            0.05 * run * e -
                            0.10 * lookJar -
                            0.6 * sway
                      : sfJar) -
                  sfEmpty) *
              held,
      ef:
          efEmpty +
          ((i.naturalMotion
                      ? 0.04 +
                            0.07 * run -
                            0.34 * (1 - e) -
                            0.10 * lookJar +
                            0.045 * math.sin(2 * math.pi * (q - 0.16)) * e
                      : efJar) -
                  efEmpty) *
              held,
    );
    // Çömelince kavanozu iki eliyle göğsüne/karnına kapatarak saklar.
    if (_hideArm > 0.001) {
      final hide = sm(_hideArm / 0.8);
      pose
        ..sf += (0.82 - pose.sf) * hide
        ..ef += (-1.38 - pose.ef) * hide
        ..sb += (0.64 - pose.sb) * hide
        ..eb += (-1.15 - pose.eb) * hide;
    }
    // Kavanozu yerden alırken veya önünde tutarken iki koluyla öne uzanır.
    if (_reach > 0.001) {
      final r = sm(_reach);
      pose
        ..sf += ((-0.08 + 0.26 * kk) - pose.sf) * r
        ..ef += ((0.14 + 0.22 * kk) - pose.ef) * r
        ..sb += ((0.08 + 0.24 * kk) - pose.sb) * r
        ..eb += ((0.18 + 0.18 * kk) - pose.eb) * r;
    }
    // Sahne animasyonundaki bağımsız itme pozu. Oyundaki eller gerçek
    // sandığın yüzeyine step() içinde, son poz üzerinden yerleştirilir.
    if (_push > 0 && !i.naturalMotion) {
      final p = _push;
      pose
        ..sf += (-0.35 - pose.sf) * p
        ..ef += (0.55 - pose.ef) * p
        ..sb += (-0.25 - pose.sb) * p
        ..eb += (0.5 - pose.eb) * p;
    }
    // Buzda adım döngüsü söner; dizler yükü alır, tabanlar birlikte kayar.
    if (i.iceGlide > 0.001) {
      final ice = i.iceGlide;
      final dir = i.forward.sign;
      pose
        ..lean += (0.17 * dir + 0.025 * math.sin(_time * 6)) * ice
        ..hip += V(-0.95 * dir, 1.35) * ice
        ..fF = V.lerp(pose.fF, _onToe(_footX(_nearLeg) + 2.1 * dir, 0, 0), ice)!
        ..fB = V.lerp(pose.fB, _onToe(_footX(_backLeg) - 2.4 * dir, 0, 0), ice)!
        ..pF *= 1 - ice
        ..pB *= 1 - ice
        ..sb += 0.35 * ice;
    }
    // Kayak: dizler bükük, gövde öne eğik, baş ileri bakar; kavanozlu kol
    // önde alçakta, öteki kol dengede. Havada dizler karna toplanır
    // (kayaklarla ayaklar kalkar), kollar iki yana açılır.
    _skiS = _approach(_skiS, i.ski ? 1 : 0, dt, 0.1);
    _skiAirS = _approach(_skiAirS, i.ski ? i.skiAir : 0, dt, 0.07);
    _skiLift = 0;
    if (_skiS > 0.001) {
      final sk = _skiS, a = _skiAirS;
      final lift = _legLen * 0.45 * a * sk;
      _skiLift = lift;
      double to(double from, double g, double air) =>
          from + (g + (air - g) * a - from) * sk;
      pose
        ..lean += (0.25 + 0.19 * i.skiLoad - 0.18 * a) * sk
        ..headA = to(pose.headA, -0.26, -0.18)
        ..fF = pose.fF + V(2 * _px * sk, -lift)
        ..fB = pose.fB + V(-2 * _px * sk, -lift)
        ..hip =
            pose.hip +
            V(
              -0.6 * sk * i.skiLoad,
              -lift * 0.3 + 1.20 * (1 - a) * sk * i.skiLoad,
            )
        ..pF = pose.pF * (1 - sk)
        ..pB = pose.pB * (1 - sk)
        ..sf = to(pose.sf, hasJar ? 0.12 : 0.3, -0.7)
        ..ef = to(pose.ef, hasJar ? 0.1 : 0.25, 0.2)
        ..sb = to(pose.sb, 1.35, -1.3)
        ..eb = to(pose.eb, 0.4, 0.3);
    }
    if (i.roll >= 0) return _takla(pose, i.roll);
    return pose;
  }

  _Pose _air(KuklaInput i) {
    // A1 eylem sayfasındaki gibi üç anahtar poz arasında geçer:
    // kalkış (uzak kol yukarı uzanır, kavanozlu kol aşağıda geride, ön diz
    // karna çekilir, arka bacak gergin), tepe (dizler göğse toplanır, kollar
    // dizleri sarar), düşüş (bacaklar inişe açılır, kollar dengede yukarıda).
    // Kalça yerinde kalır: dizler toplanınca ayaklar yükselir, beden
    // kutunun içinde aşağı inmez.
    final rise = sm((-_airVy / 580).clamp(0.0, 1.0) * 1.5);
    final tuck = i.naturalMotion
        ? sm(1 - (_airVy.abs() / 370).clamp(0.0, 1.0))
        : 1 - (_airVy.abs() / 380).clamp(0.0, 1.0);
    final fall = i.naturalMotion
        ? sm(((_airVy - 60) / 360).clamp(0.0, 1.0))
        : sm(((_airVy - 120) / 520).clamp(0.0, 1.0));
    final fwd = (i.forward.abs() / 160).clamp(0.0, 1.0);
    final fl = math.sin(_time * 7.2) * fall;
    final rest = math.max(0.0, 1 - rise - tuck - fall);
    final sum = rest + rise + tuck + fall;
    // [n]: duruş, [r]: kalkış, [t]: tepe, [f]: düşüş hedeflerinin karışımı.
    double mix(double n, double r, double t, double f) =>
        (n * rest + r * rise + t * tuck + f * fall) / sum;
    final hasJar = i.light > 0.02;
    // Yükselirken beden uzanır (arka bacak ve boştaki kol gergin); düşerken
    // toplanır: ön bacak yere uzanır, arka diz kırık, boştaki kol önde dengede.
    final natural = i.naturalMotion;
    final reachF =
        _legLen *
        (natural
            ? mix(0.9, 0.7, 0.46, 0.84 + 0.03 * fl)
            : mix(0.9, 0.52, 0.44, 0.9 + 0.03 * fl));
    final reachB =
        _legLen *
        (natural
            ? mix(0.95, 1.0, 0.52, 0.64 - 0.04 * fl)
            : mix(0.95, 0.98, 0.5, 0.8 - 0.04 * fl));
    final hipY = -(_sole - _legA.dy) * k - _legLen * 0.95;
    final hxF = _hipX + (_legH.dx - _hip0.dx + _nearLeg.dx) * k;
    final hxB = _hipX + (_legH.dx - _hip0.dx + _backLeg.dx) * k;
    final aF = V(
      hxF +
          (mix(6, 24, 24, (natural ? 30 : 12) + 4 * fl) +
                  8 * fwd * (rise + tuck)) *
              _px,
      hipY + reachF,
    );
    final aB = V(
      hxB + (mix(-4, -16, 16, -10 - 4 * fl) - 6 * fwd * rise) * _px,
      hipY + reachB,
    );
    final pose = _Pose(
      hip: V(_hipX, hipY),
      lean:
          mix(
            0.03,
            natural ? -0.08 : -0.04,
            0.12,
            (natural ? 0.10 : -0.03) + 0.03 * fl,
          ) +
          0.1 * fwd,
      headA: natural ? mix(0, -0.20, 0.04, 0.10) : mix(0, -0.14, 0.04, 0.12),
      fF: aF,
      pF: mix(0, 0.2, -0.15, 0.45),
      fB: aB,
      pB: mix(0, natural ? 0.62 : 0.5, 0.35, 0.55),
      sb: natural
          ? mix(0.9, -1.05, 0.25, -0.45 + 0.12 * fl)
          : mix(0.9, -1.9, 0.25, -1.0 + 0.15 * fl),
      eb: mix(0.5, 0.15, -0.7, 0.3),
      sf: hasJar
          ? (i.naturalMotion
                ? mix(-0.06, -0.15, -0.19, -0.09)
                : mix(0.1, 0.75, -0.1, -0.35 - 0.06 * fl))
          : mix(0.7, 0.9, 0.1, -0.8 + 0.12 * fl),
      ef: hasJar ? mix(0, 0.1, -0.35, 0.15) : mix(0.4, 0.2, -0.6, 0.25),
    );
    final exit = i.waterExit;
    if (exit <= 0) return pose;
    // Sudan çıkarken yukarı uzayıp bacakları geriden toplar; havadaki
    // normal poza yumuşakça döner. Takla, varsa ayrı dönüşte uygulanır.
    // İlk 0,06 sn'de devreye girer: havadaki poza tek karede geçilmesin.
    final launch = sm(exit) * sm((1 - exit) / 0.18);
    final trail = launch * _legLen;
    pose
      ..lean = pose.lean * (1 - launch) + 0.10 * launch
      ..headA -= 0.26 * launch
      ..fF = V.lerp(pose.fF, V(hxF - 1.2, hipY + _legLen * 0.94), launch)!
      ..fB = V.lerp(pose.fB, V(hxB - 2.9, hipY + _legLen * 0.98), launch)!
      ..pF += 0.27 * launch
      ..pB += 0.43 * launch
      ..sf += 0.26 * launch
      ..ef += 0.16 * launch
      ..sb = _angleMix(pose.sb, 0.55, launch)
      ..eb = _angleMix(pose.eb, 0.12, launch)
      ..hip += V(0, -0.055 * trail);
    return pose;
  }

  /// İki kemikli kolun açıları: el [hand]a uzanır (dirsek [elbow] yönüne).
  (double, double) _armTo(V shoulder, V hand, double lean, double elbow) {
    final l1 = _upper * k, l2 = _fore * k;
    var d = hand - shoulder;
    final dist = d.distance.clamp((l1 - l2).abs() + 0.01, l1 + l2 - 0.01);
    d = d.distance < 1e-6 ? V(dist, 0) : d / d.distance * dist;
    final alpha = math.acos(
      ((l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)).clamp(-1.0, 1.0),
    );
    final th = ang(d) + elbow * alpha;
    final elbowAt = shoulder + V(math.cos(th), math.sin(th)) * l1;
    final th2 = ang(shoulder + d - elbowAt);
    final sf = th - ang(_eF - _sF) - lean;
    final ef = th2 - ang(_hF - _eF) - lean - sf;
    return (sf, ef);
  }

  V _shoulder(V hip, double lean, V off) =>
      hip + rot(_sF + off - _hip0, lean) * k;

  double _angleMix(double from, double to, double t) =>
      from + math.atan2(math.sin(to - from), math.cos(to - from)) * t;

  /// Kenara çıkarken omuz tutunma noktasının hemen yanından geçer; el o
  /// kadar yaklaşamaz, hedef omzun içinden geçerken kol tek karede döner.
  /// Hedef omza en az bu kadar uzak kalsın diye öne kayar (omuz geçtikçe
  /// bir çember boyunca, kesintisiz).
  V _reachable(V shoulder, V hand) {
    final m = (_upper - _fore).abs() * k + 2.5;
    final dy = hand.dy - shoulder.dy;
    if (dy.abs() >= m) return hand;
    final minX = shoulder.dx + math.sqrt(m * m - dy * dy);
    return hand.dx >= minX ? hand : V(minX, hand.dy);
  }

  /// Dirsek yönü geriden öne dönerken (-1 → 1) ara değerler [_armTo]'da
  /// tutarlı bir çözüm vermez: hedef üst kol boyundayken ön kol tek karede
  /// ters döner. Burada omuz açısı düz kol yönünden geçer, dirseğin iç açısı
  /// aynalanarak açılıp kapanır: el bir an kalkar, kesintisiz yeniden konar.
  (double, double) _armBend(V shoulder, V hand, double lean, double bend) {
    if (bend <= -1 || bend >= 1) return _armTo(shoulder, hand, lean, bend);
    final l1 = _upper * k, l2 = _fore * k;
    var d = hand - shoulder;
    final dist = d.distance.clamp((l1 - l2).abs() + 0.01, l1 + l2 - 0.01);
    d = d.distance < 1e-6 ? V(dist, 0) : d / d.distance * dist;
    final alpha = math.acos(
      ((l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)).clamp(-1.0, 1.0),
    );
    final base = ang(d);
    // Dirsek geride (-1) tam çözümün ön kol iç açısı.
    final th0 = base - alpha;
    final elbow0 = shoulder + V(math.cos(th0), math.sin(th0)) * l1;
    final t2 = ang(shoulder + d - elbow0) - th0;
    final phi0 = math.atan2(math.sin(t2), math.cos(t2));
    final th = base + bend * alpha;
    final th2 = th - bend * phi0;
    final sf = th - ang(_eF - _sF) - lean;
    final ef = th2 - ang(_hF - _eF) - lean - sf;
    return (sf, ef);
  }

  void _ledgeArms(_Pose pose, V edge, double weight, double bend) {
    final shF = _shoulder(pose.hip, pose.lean, V.zero);
    final shB = _shoulder(pose.hip, pose.lean, _backArm);
    final (sf, ef) = _armBend(
      shF,
      _reachable(shF, edge + const V(1.15, 0.05)),
      pose.lean,
      bend,
    );
    final (sb, eb) = _armBend(
      shB,
      _reachable(shB, edge + const V(0.35, 0.25)),
      pose.lean,
      bend,
    );
    pose
      ..sf = _angleMix(pose.sf, sf, weight)
      ..ef = _angleMix(pose.ef, ef, weight)
      ..sb = _angleMix(pose.sb, sb, weight)
      ..eb = _angleMix(pose.eb, eb, weight);
  }

  _Pose _ledgeHang(KuklaInput i) {
    final sway = i.ledgeSway.clamp(-3.0, 2.5);
    final lean = -0.10 + sway * 0.020;
    final reach = (_upper + _fore) * k;
    final shoulder = i.grip + V(-3.3 + sway * 0.34, reach * 0.94);
    final hip = shoulder - rot(_sF - _hip0, lean) * k;
    return _Pose(
      hip: hip,
      lean: lean,
      headA: -0.20,
      fF: hip + V(3.0 + sway * 0.50, _legLen * 0.69),
      pF: 0.21,
      fB: hip + V(-2.0 + sway * 0.42, _legLen * 0.96),
      pB: 0.46,
    );
  }

  _Pose _ledgeClimb(KuklaInput i, double dt) {
    final phase = i.climb.clamp(0.0, 1.0);
    final hang = _ledgeHang(i);
    final stand = _ground(KuklaInput()..light = i.light, dt);
    final load = sm((phase - 0.06) / 0.52);
    final rise = i.exactArms
        ? sm((phase - 0.44) / 0.56)
        : sm((phase - 0.37) / 0.63);
    final pose = hang.lerp(stand, rise);
    final brace = i.grip + const V(0.5, 0);
    pose
      ..hip = V.lerp(hang.hip, V(brace.dx - 4, brace.dy + 1.6), load)!
      ..lean = -0.10 + 0.40 * math.sin(math.pi * phase)
      ..headA = -0.20 * (1 - rise);
    if (i.exactArms) {
      // Önce taban taş hizasının üstüne kalkar, sonra kenarı aşar.
      (V, double) plant(V start, double angle, double t, double x) {
        final toe = start + rot(_toe - _legA, angle) * k;
        final lift = sm(t / 0.46);
        final across = sm((t - 0.42) / 0.36);
        final land = sm((t - 0.78) / 0.22);
        final raised = i.grip.dy - 2.1;
        final pitch = angle * (1 - lift);
        return (
          _onToe(
            toe.dx + (i.grip.dx + x - toe.dx) * across,
            toe.dy + (raised - toe.dy) * lift + 2.1 * land,
            pitch,
          ),
          pitch,
        );
      }

      final (front, frontPitch) = plant(
        hang.fF,
        hang.pF,
        (phase - .11) / .46,
        6.6,
      );
      final (back, backPitch) = plant(
        hang.fB,
        hang.pB,
        (phase - .39) / .44,
        3.2,
      );
      pose
        ..fF = front
        ..pF = frontPitch
        ..fB = back
        ..pB = backPitch;
    } else {
      pose
        ..fF = V.lerp(hang.fF, brace, sm((phase - 0.12) / 0.42))!
        ..fB = V.lerp(
          hang.fB,
          i.grip + const V(3, 0),
          sm((phase - 0.42) / 0.41),
        )!;
    }
    pose
      ..hip = V.lerp(pose.hip, stand.hip, rise)!
      ..fF = V.lerp(pose.fF, stand.fF, sm((phase - 0.77) / 0.23))!
      ..fB = V.lerp(pose.fB, stand.fB, sm((phase - 0.84) / 0.16))!;
    return pose;
  }

  _Pose _hang(KuklaInput i) {
    // Kenara asılı: eller köşenin üstünde, gövde kenarın altında sarkar,
    // [pull] arttıkça dirsekler bükülüp omuzlar kenarın üstüne yükselir.
    final grip = i.grip + const V(1.4, 0.2);
    final lean = 0.06 + 0.18 * i.pull;
    final reach = (_upper + _fore) * k * 0.92;
    // Asılıyken kollar yukarıda dimdik (beden ellerin altında sarkar);
    // çekindikçe dirsekler bükülür.
    final shoulder =
        grip + V(-1.8 - 0.2 * i.pull, reach * (0.94 - 1.3 * i.pull));
    final hip = shoulder - rot(_sF - _hip0, lean) * k;
    final (sf, ef) = _armTo(_shoulder(hip, lean, V.zero), grip, lean, -0.85);
    final (sb, eb) = _armTo(
      _shoulder(hip, lean, _backArm),
      grip - const V(0.7, 0),
      lean,
      -0.85,
    );
    final sway = math.sin(_time * 2.4) * 0.8 * (1 - 0.5 * i.pull);
    final hx = hip.dx + (_legH.dx - _hip0.dx) * k;
    final dropF = hip.dy + _legLen * (0.82 - 0.26 * i.pull);
    final dropB = hip.dy + _legLen * (0.92 - 0.10 * i.pull);
    return _Pose(
      hip: hip,
      lean: lean,
      headA: -0.14 - 0.12 * i.pull,
      fF: V(hx + 1.6 + 1.8 * i.pull + sway, dropF),
      pF: 0.38,
      fB: V(hx - 0.6 - sway * 0.6, dropB),
      pB: 0.55,
      sf: sf,
      ef: ef,
      sb: sb,
      eb: eb,
    );
  }

  _Pose _climbUp(KuklaInput i, double dt) {
    // Doğal 3 evreli tırmanış (saye_A1_sudan_cikis_codex.png):
    // 1) Ellerle sete bastırıp göğsü yukarı çeker, ön dizini sete kaldırır (c: 0..0.35)
    // 2) Ön ayağı sete basar, gövdeyi dizin üstüne öne aktarır (c: 0.30..0.65)
    // 3) Ellerini setten çekip çömelik vaziyetten yumuşakça doğrulur (c: 0.60..1.0)
    final c = i.climb.clamp(0.0, 1.0);
    final handGrip = i.grip + const V(2.2, 0.2);
    final pullPhase = sm(c / 0.32);
    final kneePhase = sm((c - 0.12) / 0.38);
    final standPhase = sm((c - 0.52) / 0.48);

    final hang = _hang(
      KuklaInput()
        ..grip = i.grip
        ..pull = math.max(i.pull, pullPhase),
    );
    final crouchGround = _ground(
      KuklaInput()
        ..crouching = true
        ..bend = 1.0 - 0.65 * standPhase
        ..light = i.light,
      dt,
    );
    final standGround = _ground(
      KuklaInput()
        ..crouching = false
        ..bend = 0.25 * (1 - standPhase)
        ..light = i.light,
      dt,
    );
    final up = crouchGround.lerp(standGround, standPhase);

    final bodyBlend = sm((c - 0.14) / 0.56);
    final pose = hang.lerp(up, bodyBlend);
    // Çıkışın ortasında ağırlık ön dizin üstüne aktarılır, kalkarken doğrulur.
    final mantleLean = 0.34 * math.sin(math.pow(c, 0.85) * math.pi);
    pose.lean += mantleLean;
    pose.headA = -0.20 * (1 - standPhase) - 0.04 * standPhase;

    // Ön ayak (fF) erken yükselip taş setin üstüne basar; arka ayak (fB)
    // aşağıdan itip ardından sete gelir.
    final ledgeFoot = i.grip + const V(1.6, 0.0);
    final fFStep = V.lerp(hang.fF, ledgeFoot, kneePhase)!;
    pose.fF = V.lerp(fFStep, up.fF, sm((c - 0.36) / 0.48))!;
    pose.pF = 0.38 * (1 - kneePhase);

    final backLift = sm((c - 0.38) / 0.44);
    pose.fB = V.lerp(hang.fB, up.fB, backLift)!;
    pose.pB = 0.55 * (1 - backLift);

    // Dirsek yönü keskin sıçrama yapmaz (-0.85'ten +0.75'e yumuşak geçiş);
    // gövde dizin üstüne çıkınca eller seti bırakıp doğal duruşa geçer.
    final elbowDir = i.exactArms ? -1.0 : -0.85 + 1.60 * sm((c - 0.16) / 0.32);
    final (sf, ef) = _armTo(
      _shoulder(pose.hip, pose.lean, V.zero),
      handGrip,
      pose.lean,
      elbowDir,
    );
    final (sb, eb) = _armTo(
      _shoulder(pose.hip, pose.lean, _backArm),
      handGrip - const V(0.7, 0),
      pose.lean,
      elbowDir,
    );
    final let = sm((c - 0.42) / 0.32);
    pose
      ..sf = sf + (pose.sf - sf) * let
      ..ef = ef + (pose.ef - ef) * let
      ..sb = sb + (pose.sb - sb) * let
      ..eb = eb + (pose.eb - eb) * let;
    return pose;
  }

  _Pose _vine(KuklaInput i) {
    // Zincirde el el üstüne: tutan el zincirle birlikte aşağı iner, öteki
    // yukarı uzanıp yeniden tutar; ayaklar da yarım adım geriden.
    const reach = 4.6;
    final s = _climbed / reach;
    double grip(double ph, double top) {
      final u = ph % 2;
      return u < 1 ? top + u * reach : top + reach - sm(u - 1) * reach;
    }

    const lean = -0.04;
    final hip = V(-4.8, _standY - 2.4);
    final hA = V(0.2, grip(s, -32));
    final hB = V(-0.4, grip(s + 1, -32));
    final (sf, ef) = _armTo(_shoulder(hip, lean, V.zero), hA, lean, -1);
    final (sb, eb) = _armTo(_shoulder(hip, lean, _backArm), hB, lean, -1);
    return _Pose(
      hip: hip,
      lean: lean,
      headA: -0.08,
      fF: _onToe(0.6, grip(s + 0.5, -6.5), 0.35),
      pF: 0.35,
      fB: _onToe(-0.2, grip(s + 1.5, -6.5), 0.45),
      pB: 0.45,
      sf: sf,
      ef: ef,
      sb: sb,
      eb: eb,
    );
  }

  _Pose _chainClimb(KuklaInput i) {
    // Bir el tutarken yukarı çıkan gövdeye göre aşağı gelir, diğer el
    // zincirden ayrılıp bir üst halkaya uzanır. Evre zamana değil yola bağlı.
    const step = 11.6;
    final phase = _climbed / step;
    double lineX(double y) =>
        (i.chainRail +
            i.chainWave * math.sin((i.worldY + y * i.chainScale) / 9)) /
        i.chainScale;
    (double, double) contact(double offset, double top, double span) {
      final cycle = (phase + offset) % 2;
      if (cycle < 1.05) {
        final y = top + cycle * step;
        return (lineX(y), y);
      }
      final travel = (cycle - 1.05) / 0.95;
      final y = top + step * 1.05 * (1 - sm(travel));
      return (lineX(y) + span * math.sin(math.pi * travel), y);
    }

    final load = math.sin(2 * math.pi * (phase - 0.18));
    final hip = V(
      i.chainRail / i.chainScale - 5.79 + 0.68 * load,
      _standY - 2.0 + 0.62 * load,
    );
    final lean = 0.12 + 0.045 * load;
    final (hx, hy) = contact(0, -33.8, 3.4);
    final (bx, by) = contact(1, -33.8, 2.6);
    final (fx, fy) = contact(0.53, -13.3, 3.1);
    final (rx, ry) = contact(1.53, -13.3, 2.4);
    final shF = _shoulder(hip, lean, V.zero);
    final shB = _shoulder(hip, lean, _backArm);
    final (sf, ef) = _armTo(shF, _reachable(shF, V(hx + 0.48, hy)), lean, 1);
    final (sb, eb) = _armTo(shB, _reachable(shB, V(bx - 0.36, by)), lean, 1);
    return _Pose(
      hip: hip,
      lean: lean,
      headA: -0.21 - 0.05 * load,
      fF: _onToe(fx + 0.2, fy, 0.24),
      pF: 0.24,
      fB: _onToe(rx - 0.45, ry, 0.32),
      pB: 0.32,
      sf: sf,
      ef: ef,
      sb: sb,
      eb: eb,
    );
  }

  _Pose _swing(KuklaInput i) {
    final pump = i.ropePump.clamp(-1.0, 1.0);
    final lean = -0.08 + 0.07 * pump;
    final reach = (_upper + _fore) * k;
    final shoulder = i.grip + V(-2.0, reach * 0.91);
    final hip = shoulder - rot(_sF - _hip0, lean) * k;
    return _Pose(
      hip: hip,
      lean: lean,
      headA: -0.17,
      fF: hip + V(2.8 + 3.2 * pump, _legLen * (0.76 - 0.12 * pump)),
      pF: 0.22 - 0.13 * pump,
      fB: hip + V(-0.9 + 2.1 * pump, _legLen * 0.91),
      pB: 0.36 - 0.09 * pump,
    );
  }

  _Pose _glide(KuklaInput i) {
    final wind = (i.forward / 205).clamp(-0.45, 1.0);
    final settle = 0.55 * math.sin(_time * 3.8);
    final hip = V(_hipX, _standY);
    return _Pose(
      hip: hip,
      lean: 0.11 + 0.08 * wind,
      headA: -0.24,
      fF: hip + V(-1.8 - 3.4 * wind, _legLen * 0.76 + settle),
      pF: 0.34,
      fB: hip + V(-3.7 - 2.2 * wind, _legLen * 0.88 - settle),
      pB: 0.46,
      sf: -0.15,
      ef: 0.23,
      sb: 1.18 + 0.12 * wind,
      eb: -0.10,
    );
  }

  _Pose _strokePose(KuklaInput i) {
    final pace = (_swimSpeed / 130).clamp(0.0, 1.0);
    final swim = sm(pace * 1.7);
    final phase = (i.stroke ?? (_time * (0.75 + 0.55 * pace))) % 1.0;
    final pull = sm(phase / 0.24) * (1 - sm((phase - 0.25) / 0.27));
    final gather = sm((phase - 0.13) / 0.25) * (1 - sm((phase - 0.40) / 0.22));
    final kick = sm((phase - 0.38) / 0.18) * (1 - sm((phase - 0.58) / 0.23));
    final hip = V(_hipX, _standY + 0.7 * pull);
    final lean = 0.035 + 0.045 * pull;
    final near = _shoulder(hip, lean, V.zero);
    final far = _shoulder(hip, lean, _backArm);
    final armLen = (_upper + _fore) * k;
    final (sf, ef) = _armTo(
      near,
      near + V(1.1 + 4.1 * pull, -armLen * (0.96 - 0.91 * pull)),
      lean,
      1,
    );
    final (sb, eb) = _armTo(
      far,
      far + V(0.4 + 3.5 * pull, -armLen * (0.94 - 0.77 * pull)),
      lean,
      1,
    );
    final stroke = _Pose(
      hip: hip,
      lean: lean,
      headA: -0.69 - 0.14 * pull,
      fF:
          hip +
          V(1.0 + 3.8 * gather, _legLen * (0.93 - 0.46 * gather + 0.05 * kick)),
      pF: 0.56 + 0.29 * kick - 0.40 * gather,
      fB:
          hip +
          V(
            -1.7 + 1.9 * gather,
            _legLen * (0.97 - 0.36 * gather + 0.025 * kick),
          ),
      pB: 0.65 + 0.21 * kick - 0.32 * gather,
      sf: sf,
      ef: ef,
      sb: sb,
      eb: eb,
    );
    final pose = _swim(i).lerp(stroke, swim);
    return i.ledgeAhead == null || i.reach <= 0
        ? pose
        : pose.lerp(_ledgeHang(i), sm((i.reach - 0.18) / 0.82));
  }

  _Pose _swim(KuklaInput i) {
    // Poz dik gövdeye göre (gövde yüzüş yönüne yatar: yukarısı ileri).
    // Kurbağalama / makas yüzüşü: kollar suyun altından ileri uzanıp göğse
    // doğru suyu çekerken dizler karına çekilip geriye güçlüce teper.
    // Yerinde dururken su çiğner: kollar aşağıda yanlara kürek çeker,
    // bacaklar ağır ağır pedal çevirir, baş dik.
    final pace = (_swimSpeed / 145).clamp(0.0, 1.0);
    final tread = 1 - sm((pace * 1.6).clamp(0.0, 1.0));
    final ph = (i.stroke ?? (_time * (1.15 + 0.85 * pace))) % 1.0;
    final rad = 2 * math.pi * ph;
    final row = math.sin(rad);
    final glide = math.cos(rad);
    final tw = _time * 2.6;
    // Diz çekişi: kollar suyu çekerken dizler toplanır, kollar ileri uzanırken
    // bacaklar geriye tam açılır ve makas vuruşu yapar.
    final tuckF = 0.5 - 0.5 * math.cos(rad - 0.4);
    final tuckB = 0.5 - 0.5 * math.cos(rad - 1.1);
    final scissor = math.sin(rad * 2) * (1.8 + 1.4 * pace);
    final pedalF = 0.5 + 0.5 * math.sin(tw);
    final pedalB = 0.5 - 0.5 * math.sin(tw);
    double mix(double t, double s) => t * tread + s * (1 - tread);

    final hip = V(_hipX, _standY + mix(math.sin(tw) * 0.5, row * 0.7));
    final hx = hip.dx + (_legH.dx - _hip0.dx) * k;
    final dropF =
        hip.dy + _legLen * mix(0.9 - 0.3 * pedalF, 0.94 - 0.32 * tuckF);
    final dropB =
        hip.dy + _legLen * mix(0.9 - 0.3 * pedalB, 0.94 - 0.28 * tuckB);
    return _Pose(
      hip: hip,
      lean: mix(0.04, 0.06 * glide),
      // Yüzerken gövde yatık, baş yukarı/ileri bakar (yüzü karşıda).
      headA: mix(-0.06 + 0.04 * math.sin(tw * 0.5), -0.66 - 0.08 * row),
      fF: V(hx + mix(2 + 3 * pedalF, 1.6 + 3.2 * tuckF + scissor), dropF),
      pF: mix(0.35, 0.55 + 0.35 * (1 - tuckF)),
      fB: V(hx + mix(-1 + 3 * pedalB, -1.2 + 2.4 * tuckB - scissor), dropB),
      pB: mix(0.4, 0.60 + 0.30 * (1 - tuckB)),
      // Kollar suyun içinden ileri uzanır ve göğse doğru suyu çeker.
      sf: mix(0.3 + 0.32 * math.sin(tw), -0.85 + 0.8 * row),
      ef: mix(
        0.3 + 0.2 * math.cos(tw),
        0.22 - 0.35 * math.max(0.0, row) + 0.32 * math.max(0.0, -row),
      ),
      sb: mix(0.95 - 0.32 * math.sin(tw), -0.6 - 0.75 * glide),
      eb: mix(
        0.4 + 0.2 * math.cos(tw),
        0.25 + 0.30 * math.max(0.0, glide) - 0.30 * math.max(0.0, -glide),
      ),
    );
  }

  // İki kemik bacak (diz öne; kalça etek altında adımla doğal esner).
  (Af, Af, Af) _leg(Af torsoM, V shift, V ankle, double pitch) {
    final h0 = torsoM(_legH + shift);
    final pelvisDx = ((ankle.dx - h0.dx) * 0.24).clamp(-1.8, 1.8);
    final h = V(h0.dx + pelvisDx, h0.dy);
    final l1 = _lt * k, l2 = _ls * k;
    var d = ankle - h;
    final dist = d.distance.clamp((l1 - l2).abs() + 0.01, l1 + l2 - 0.01);
    d = d / d.distance * dist;
    final alpha = math.acos(
      ((l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)).clamp(-1.0, 1.0),
    );
    final th = ang(d) - alpha;
    final knee = h + V(math.cos(th), math.sin(th)) * l1;
    final sh = ang(h + d - knee);
    return (
      Af.bone(h, th - ang(_legK - _legH), k, _legH + shift),
      Af.bone(knee, sh - ang(_legA - _legK), k, _legK + shift),
      Af.bone(h + d, pitch, k, _legA + shift),
    );
  }

  /// Bir kare ilerler: pozu seçer, hâl değişince eskisinden yumuşakça geçer,
  /// yaylı parçaları oynatır.
  void step(double dt, KuklaInput i) {
    if (!ready || dt <= 0) return;
    _time += dt;
    _mainIn = i;
    _plantF = _plantB = false;
    if (i.mode == KuklaMode.vine &&
        i.naturalMotion &&
        _mode != KuklaMode.vine) {
      _climbed = 0;
    } else if (_prevWorldY != null && i.mode == KuklaMode.vine) {
      _climbed += (_prevWorldY! - i.worldY) / i.chainScale;
    }
    _prevWorldY = i.worldY;
    // Yüzüş pozu hızla süzülüşe karışır; hız kıyıya çarpınca tek karede
    // sıfırlansa da poz kısa sürede döner.
    _swimSpeed = _approach(_swimSpeed, i.forward.abs(), dt, 0.12);
    // Havadaki poz dikey hızı kısa bir gecikmeyle izler: zıplama tuşu
    // bırakılınca hız tek karede kesilse de kollar düşmez. Havaya çıkışta
    // gerçek hızdan başlar.
    _airVy = i.mode == KuklaMode.air ? _approach(_airVy, i.vy, dt, 0.07) : i.vy;
    final target = switch (i.mode) {
      KuklaMode.ground => _ground(i, dt),
      KuklaMode.air => _air(i),
      KuklaMode.hang => i.ledgeContact ? _ledgeHang(i) : _hang(i),
      KuklaMode.climbUp =>
        i.ledgeContact ? _ledgeClimb(i, dt) : _climbUp(i, dt),
      KuklaMode.vine => i.naturalMotion ? _chainClimb(i) : _vine(i),
      KuklaMode.swim => i.naturalMotion ? _strokePose(i) : _swim(i),
      KuklaMode.swing => _swing(i),
      KuklaMode.glide => _glide(i),
    };
    if (i.mode != _mode) {
      _landing = i.mode == KuklaMode.ground;
      if (_shown != null) {
        _from = _shown;
        _blendT = 0;
        _blendDur = switch (i.mode) {
          KuklaMode.hang => 0.08,
          KuklaMode.climbUp => 0.05,
          KuklaMode.air => 0.1,
          KuklaMode.vine => 0.12,
          KuklaMode.swim => 0.25,
          KuklaMode.swing => 0.10,
          KuklaMode.glide => 0.17,
          KuklaMode.ground => _mode == KuklaMode.climbUp ? 0.12 : 0.07,
        };
      }
      _mode = i.mode;
    }
    // Kulaç evresi tek karede atlarsa (yeni kulaç çırpışın ortasında ya da
    // önceki kulacın sonunda başlar) poz son çizilenden kısa bir geçişle
    // yeni evreye varır.
    final stroke = i.mode == KuklaMode.swim ? i.stroke : null;
    final lastStroke = _lastStroke;
    if (stroke != null && lastStroke != null && _shown != null) {
      final d = (stroke - lastStroke).abs();
      // Kulaç ve çırpış saniyede en çok ~2 tur döner; bundan büyük adım
      // bir atlamadır.
      if (math.min(d, 1 - d) > dt * 3 + 0.03) {
        _from = _shown;
        _blendT = 0;
        _blendDur = 0.16;
      }
    }
    _lastStroke = stroke;
    _blendT += dt;
    final pose = _from == null || _blendT >= _blendDur
        ? target
        : _from!.lerp(target, sm(_blendT / _blendDur));
    _lockFeet(pose, i, dt);
    final ahead = i.ledgeAhead;
    final pushTarget = i.pushTarget;
    if (pushTarget != null && i.mode == KuklaMode.ground) {
      final (sf, ef) = _armTo(
        _shoulder(pose.hip, pose.lean, V.zero),
        pushTarget,
        pose.lean,
        1,
      );
      final (sb, eb) = _armTo(
        _shoulder(pose.hip, pose.lean, _backArm),
        pushTarget + const V(0, 2.25),
        pose.lean,
        1,
      );
      pose
        ..sf = sf
        ..ef = ef
        ..sb = sb
        ..eb = eb;
    } else if (i.ledgeContact) {
      final phase = i.mode == KuklaMode.climbUp ? i.climb : 0.0;
      final hold = 1 - sm((phase - 0.62) / 0.24);
      // Tutunduğu karede kollar havadaki yerinden kenara karışımla varır.
      final grab = i.mode == KuklaMode.hang && _from != null
          ? sm(_blendT / _blendDur)
          : 1.0;
      _ledgeArms(pose, i.grip, hold * grab, -1 + 2 * sm((phase - 0.08) / 0.70));
    } else if (i.mode == KuklaMode.swing) {
      final (sf, ef) = _armTo(
        _shoulder(pose.hip, pose.lean, V.zero),
        i.grip,
        pose.lean,
        -1,
      );
      final (sb, eb) = _armTo(
        _shoulder(pose.hip, pose.lean, _backArm),
        i.grip + rot(const V(0, -2.1), i.ropeTilt),
        pose.lean,
        -1,
      );
      pose
        ..sf = sf
        ..ef = ef
        ..sb = sb
        ..eb = eb;
    } else if (ahead != null && i.mode == KuklaMode.air) {
      final reach = 0.85 * sm((27 - ahead.dx) / 16);
      _ledgeArms(pose, ahead, reach, 1);
    } else if (ahead != null && i.mode == KuklaMode.swim) {
      _ledgeArms(pose, ahead, i.reach, -1);
    }
    _shown = pose;

    // Fizik: ileri hız ve ivme (dünyada; kukla yerinde durur, dünya akar).
    final vel = V(i.forward, i.vy);
    final acc = _fresh ? 0.0 : (i.forward - _prevForward) / dt;
    _prevForward = i.forward;
    _walked += i.forward * dt;
    final torsoM = Af.bone(pose.hip, pose.lean, k, _hip0);
    _breathEffort = _approach(_breathEffort, i.breathEffort, dt, 0.15);
    _breathPhase =
        (_breathPhase + dt * (2.6 + 3.0 * _breathEffort)) % (2 * math.pi);
    final breathing =
        i.naturalMotion &&
        !i.ski &&
        pushTarget == null &&
        (i.mode == KuklaMode.ground || i.surfaceBreath);
    final quiet = i.surfaceBreath ? 1 - sm(i.forward.abs() / 110) : 1 - _amp;
    final breath = breathing
        ? (0.024 + 0.010 * _idle + 0.024 * _breathEffort) *
              math.sin(_breathPhase) *
              quiet *
              (1 - 0.7 * _crouch)
        : 0.0;
    final upperM =
        torsoM * Af.t(_hip0) * Af(1, 0, 0, 1 + breath, 0, 0) * Af.t(-_hip0);
    // Etek: ivmeye geç tepki verir, gövdenin ardında salınır; düşerken ve
    // yüzerken hafifçe dalgalanır.
    final stepSway = i.mode == KuklaMode.ground
        ? (math.sin(2 * math.pi * _q) * 0.055 +
                      math.sin(4 * math.pi * _q) * 0.03) *
                  _amp -
              0.28 * _crouch -
              // Öne kapanınca etek dizlerin üstüne düşer, arkaya savrulmaz.
              (i.naturalMotion ? 0.34 * sm((_crouch - 0.35) / 0.65) : 0.0)
        : 0.0;
    final flutter = i.mode == KuklaMode.air
        ? math.sin(_time * 8.5) * 0.06 * (i.vy.abs() / 500).clamp(0.0, 1.0)
        : (i.mode == KuklaMode.swim ? math.sin(_time * 4.5) * 0.05 : stepSway);
    final skirtTarget = (-acc * 0.00008 - vel.dx * 0.0003 + flutter).clamp(
      -0.32 - 0.36 * _crouch,
      0.25,
    );
    _skirtV += ((skirtTarget - _skirtA) * 140 - _skirtV * 9) * dt;
    _skirtA += _skirtV * dt;
    // Takladan kalkarken etek kalçayı açıkta bırakacak kadar savrulmaz.
    if (i.roll >= 0) {
      _skirtA = math.max(_skirtA, -0.45);
      _skirtV = 0;
    }
    // Taklada etek dizlerin üstüne kıvrılır: gövde top gibi kapanır.
    final kivrim = i.roll < 0 ? 0.0 : _taklaTop(i.roll);
    final skirtM = Af.bone(
      torsoM(_waist),
      pose.lean + _skirtA * (1 - kivrim) - 1.05 * kivrim,
      k,
      _waist,
    );
    final headM = Af.bone(upperM(_neck), pose.lean + pose.headA, k, _neck);
    final uF = Af.bone(upperM(_sF), pose.lean + pose.sf, k, _sF);
    final fFm = Af.bone(uF(_eF), pose.lean + pose.sf + pose.ef, k, _eF);
    final uB = Af.bone(
      upperM(_sF + _backArm),
      pose.lean + pose.sb,
      k,
      _sF + _backArm,
    );
    final fBm = Af.bone(
      uB(_eF + _backArm),
      pose.lean + pose.sb + pose.eb,
      k,
      _eF + _backArm,
    );
    final (tF, s2F, ftFm) = _leg(torsoM, _nearLeg, pose.fF, pose.pF);
    final (tB, s2B, ftBm) = _leg(torsoM, _backLeg, pose.fB, pose.pB);
    // Saç ve atkı: yerçekimi, koşunca ve düşerken karşıdan gelen rüzgâr,
    // yüzerken suyun kaldırma kuvveti ve dalgalanması, yürürken adım salınımı.
    _braid ??= Chain(_braidLine, [0, 0.5, 0.32, 0.22, 0.16, 0.12]);
    _scarf ??= Chain(_scarfLine, [0, 0.35, 0.22, 0.14]);
    final isSwim = i.mode == KuklaMode.swim;
    final stepWave = i.mode == KuklaMode.ground
        ? math.sin(4 * math.pi * _q) * 24 * _amp
        : 0.0;
    final airWave = i.mode == KuklaMode.air || i.mode == KuklaMode.glide
        ? math.sin(_time * 9.0) * 18
        : 0.0;
    final swimWave = isSwim ? math.sin(_time * 4.2) * 14 : 0.0;
    final wind = V(
      ((isSwim && i.naturalMotion
                  ? -12.0
                  : -vel.dx * 0.85 - (isSwim ? 28 : 0)) +
              airWave +
              swimWave -
              stepWave * 0.5)
          .clamp(-140.0, 140.0),
      (isSwim && i.naturalMotion
              ? 75 + vel.dx * 0.28
              : -vel.dy * 0.22 + stepWave)
          .clamp(-130.0, isSwim && i.naturalMotion ? 130.0 : 90.0),
    );
    final gravBraid = isSwim ? const V(-12, 160 * _px) : const V(0, 900 * _px);
    final gravScarf = isSwim ? const V(-14, 120 * _px) : const V(0, 700 * _px);
    _braid!.step(headM, k, dt, gravBraid, wind);
    _scarf!.step(upperM, k, dt, gravScarf, wind * 1.3);
    _bones = [
      upperM,
      skirtM,
      headM,
      uF,
      fFm,
      uB,
      fBm,
      tF,
      s2F,
      ftFm,
      tB,
      s2B,
      ftBm,
      ..._braid!.bones(k),
      ..._scarf!.bones(k),
    ];
    // Kavanoz: yüzerken bel kuşağına bağlıdır (iki el serbestçe kulaç atar);
    // diğer hâllerde elden sarkan ipte, yumuşak sarkaç fiziğiyle salınır.
    final jolt = i.naturalMotion ? sm(i.landDip / 0.19) : 0.0;
    _jarJolt = math.max(jolt, _jarJolt * math.exp(-dt * 8));
    _jarBelt = _approach(_jarBelt, i.jarOnBelt ? 1 : 0, dt, 0.070);
    final belt = torsoM(_waist + const V(-65, 95));
    final hand = isSwim
        ? belt
        : V.lerp(fFm(_hF + const V(-10, 10)), belt, _jarBelt)!;
    final handW = hand + V(_walked, 0);
    final rawHv = _fresh ? V.zero : (handW - _prevHand) / dt;
    // El hızını sönümle: kareler arası ani sıçramalar kavanozu titretmesin.
    final hv = V.lerp(_handVel, rawHv, (dt * 18).clamp(0.0, 1.0))!;
    final ha = _fresh ? V.zero : (hv - _handVel) / dt;
    _prevHand = handW;
    _handVel = hv;
    _jarV +=
        (-math.sin(_jarA) * 55 -
            (ha.dx * 0.045 + acc * 0.025).clamp(-65.0, 65.0) * math.cos(_jarA) -
            _jarV * 5.5) *
        dt;
    _jarA = (_jarA + _jarV * dt).clamp(-0.85, 0.85);
    _hide = i.shield;
    _light = i.light;
    final len =
        28 * _px * (1 - 0.7 * _hide) * (isSwim ? 0.45 : 1 - 0.55 * _jarBelt);
    _jar = hand + V(math.sin(_jarA), math.cos(_jarA)) * len + V(0, 22 * _px);
    _hand = hand;
    _fresh = false;
  }

  V _hand = V.zero;

  /// Elin ayak merkezine göre yeri (bakış yönünde +x).
  V get hand => _hand;

  /// Gözün ayak merkezine göre yeri (bakış yönünde +x): başın suyun
  /// üstünde kaldığını denetlemek için.
  static final eyeRest = V(_hipX, _standY) + (const V(940, 465) - _hip0) * k;
  V get eye => _bones.isEmpty ? V.zero : _bones[_head](const V(940, 465));

  /// Konsept denemesi (Yerebatan): bir ton açık, sıcak gövde, daha güçlü
  /// kenar ışığı ve iri göz. Oyuncu çizmeden hemen önce açar.
  static bool konseptLook = false;

  /// Ayak merkezinde, sağa bakan kukla: kenar ışığı, gövde, göz, kavanoz.
  /// [rim] kavanozun ılık ışığının siluetin kenarını yalaması.
  void paint(ui.Canvas c, {double rim = 0.4, bool jar = true}) {
    if (_bones.isEmpty) return;
    final kon = konseptLook;
    final glow = _light * (1 - 0.85 * _hide);
    // 1) Kavanoz ve Sâye'nin arkasındaki sıcak altın arka-ışık (backlight):
    // Sâye'nin simsiyah siluetinden ÖNCE çizilir ki Sâye'nin siyah elbisesini
    // bozmasın; tam tersine koyu sarnıç duvarını arkadan aydınlatarak Sâye'nin
    // yüz profilini, saç örgüsünü ve elbisesini tıpkı A1 konseptindeki gibi
    // net ve keskin biçimde öne çıkarsın.
    if (jar && glow > 0) {
      // Sâye'nin başı, örgüsü ve gövdesinin arkasında yumuşak altın arka-ışık.
      const bodyBack = V(-1.5, -18.5);
      _halo(
        c,
        bodyBack,
        30,
        ui.Paint()
          ..shader = ui.Gradient.radial(
            bodyBack,
            30,
            [
              ui.Color.fromRGBO(255, 216, 134, 0.36 * glow),
              ui.Color.fromRGBO(255, 188, 96, 0.16 * glow),
              const ui.Color(0x00FFB048),
            ],
            const [0, 0.52, 1],
          ),
      );
      // Kavanozdan çevreye yayılan belirgin sıcak kehribar-altın ışık halesi.
      _halo(
        c,
        _jar,
        42,
        ui.Paint()
          ..shader = ui.Gradient.radial(
            _jar,
            42,
            [
              ui.Color.fromRGBO(255, 224, 136, 0.56 * glow),
              ui.Color.fromRGBO(255, 192, 92, 0.24 * glow),
              const ui.Color(0x00FFB048),
            ],
            const [0, 0.42, 1],
          ),
      );
      _halo(
        c,
        _jar,
        18,
        ui.Paint()
          ..shader = ui.Gradient.radial(
            _jar,
            18,
            [
              ui.Color.fromRGBO(255, 242, 176, 0.78 * glow),
              ui.Color.fromRGBO(255, 206, 108, 0.34 * glow),
              const ui.Color(0x00FFC46B),
            ],
            const [0, 0.48, 1],
          ),
      );
    }
    final paths = {
      for (final n in _order)
        n: _layers[n]!.path(_bones)..fillType = ui.PathFillType.nonZero,
    };
    if (rim > 0) {
      // İnce sıcak altın kontur: yüz profilini, burnu, çeneyi ve örgüyü
      // çıkartma gibi kalınlaştırmadan zarifçe ayırır.
      final all = ui.Path();
      for (final p in paths.values) {
        all.addPath(p, V.zero);
      }
      final backRim = ui.Paint()
        ..color = const ui.Color(0xFFFFD280)
            .withValues(alpha: (rim * (kon ? 0.6 : 0.42)).clamp(0.0, 0.32));
      final rk = kon ? 1.7 : 1.0;
      for (final o in const [V(-0.32, -0.28), V(-0.28, 0.22)]) {
        c.save();
        c.translate(o.dx * rk, o.dy * rk);
        c.drawPath(all, backRim);
        c.restore();
      }
      final frontRim = ui.Paint()
        ..color = const ui.Color(0xFFFFE49C).withValues(
          alpha: (rim * (kon ? 1.4 : 0.85)).clamp(0.0, kon ? 0.9 : 0.62),
        );
      for (final o in const [V(0.42, -0.20), V(0.35, 0.20)]) {
        c.save();
        c.translate(o.dx * rk, o.dy * rk);
        c.drawPath(all, frontRim);
        c.restore();
      }
    }
    for (final n in _order) {
      final debug = debugLimbs ? _debugLimb[n] : null;
      if (debug != null) {
        c.drawPath(paths[n]!, ui.Paint()..color = debug);
        continue;
      }
      if (n == 'govde' ||
          n == 'bas' ||
          n == 'kolF' ||
          n == 'bacakF' ||
          n == 'orgu') {
        // Gölge ama kapkara değil: is kahvesi beden, kavanoza bakan yanı
        // sıcak. Sarnıç gibi loş yerlerde ([konseptLook]) bir ton açık.
        final baseMatte = ui.Color.lerp(
          switch (n) {
            'govde' => const ui.Color(0xFF2E2120),
            'kolF' || 'bacakF' => const ui.Color(0xFF362725),
            _ => const ui.Color(0xFF241A1A),
          },
          const ui.Color(0xFF3A2A27),
          kon ? 0.4 : 0,
        )!;
        final litMatte = ui.Color.lerp(
          switch (n) {
            'govde' => const ui.Color(0xFF5A3C32),
            'kolF' || 'bacakF' => const ui.Color(0xFF6E4A3A),
            _ => const ui.Color(0xFF4A322C),
          },
          const ui.Color(0xFF80563F),
          kon ? 0.4 : 0,
        )!;
        c.drawPath(
          paths[n]!,
          ui.Paint()
            ..shader = ui.Gradient.linear(const V(-8, -32), const V(10, -4), [
              baseMatte,
              ui.Color.lerp(baseMatte, litMatte, (1 - 0.65 * _hide))!,
            ]),
        );
      } else if (n == 'kolB' || n == 'bacakB') {
        // Uzaktaki kol ve bacak yakındakiyle aynı renkte, hafif gölgeli.
        c.drawPath(
          paths[n]!,
          ui.Paint()
            ..shader = ui.Gradient.linear(const V(-8, -32), const V(10, -4), [
              const ui.Color(0xFF2E2120),
              ui.Color.lerp(
                const ui.Color(0xFF2E2120),
                const ui.Color(0xFF573A2F),
                1 - 0.65 * _hide,
              )!,
            ]),
        );
      } else {
        c.drawPath(paths[n]!, ui.Paint()..color = _layers[n]!.color);
      }
      if (n == 'govde') {
        // Elbisenin göğsündeki ve etek ucundaki çiçek oymaları A1 çizimindeki
        // gibi sıcak fildişi-altın renginde ışıldar.
        final motif = _layers['govde']!.innerPath(_bones);
        c.drawPath(
          motif,
          ui.Paint()
            ..color = ui.Color.fromRGBO(
              255,
              236,
              184,
              0.82 * (1 - 0.65 * _hide),
            ),
        );
      } else if (n == 'atki' || n == 'dugum' || n == 'kurdele') {
        c.save();
        c.clipPath(paths[n]!);
        c.translate(0.3, -0.3);
        c.drawPath(
          paths[n]!,
          ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = 0.45
            ..color = const ui.Color(0xFFFF8A6A)
                .withValues(alpha: 0.45 * (1 - 0.6 * _hide)),
        );
        c.restore();
      } else if (n == 'bas') {
        _paintFace(c, paths[n]!);
      } else if (n == 'kolF' || n == 'bacakF' || n == 'orgu') {
        // Çizgi film cel-shading: ön kol, ön bacak/çizme ve saç örgüsü
        // gövdenin içinde kaybolmasın diye kavanoz ışığıyla ince altın kontur alır.
        c.save();
        c.clipPath(paths[n]!);
        c.translate(0.28, -0.25);
        c.drawPath(
          paths[n]!,
          ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = 0.42
            ..color = const ui.Color(0xFFFFD88A).withValues(
              // Kol göğse kapanınca dirsekteki kontur kendi üstüne
              // katlanıp üçgen gibi görünüyordu.
              alpha: 0.42 * (1 - (n == 'kolF' ? 1.0 : 0.7) * _hide),
            ),
        );
        c.restore();
      }
    }
    _paintEye(c);
    if (jar) _paintJar(c);
  }

  /// Yüz: saçın altından çıkan alın, yanak ve burun kavanozun ışığında bir
  /// ton açık; yanakta hafif bir allık.
  void _paintFace(ui.Canvas c, ui.Path head) {
    final m = _bones[_head];
    final at = m(const V(975, 500));
    final r = 36 * _px;
    final a = 1 - 0.45 * _hide;
    c.save();
    c.clipPath(head);
    c.drawCircle(
      at,
      r,
      ui.Paint()
        ..shader = ui.Gradient.radial(
          at,
          r,
          [
            ui.Color.fromRGBO(176, 120, 88, 0.86 * a),
            ui.Color.fromRGBO(158, 104, 76, 0.78 * a),
            const ui.Color(0x00805040),
          ],
          const [0, 0.66, 1],
        ),
    );
    final cheek = m(const V(925, 535));
    final cr = r * 0.62;
    c.drawCircle(
      cheek,
      cr,
      ui.Paint()
        ..shader = ui.Gradient.radial(cheek, cr, [
          ui.Color.fromRGBO(222, 100, 72, 0.50 * a),
          const ui.Color(0x00DE6448),
        ]),
    );
    // Küçük bir gülümseme.
    final a0 = m(const V(950, 556)), a1 = m(const V(992, 548));
    final mid = m(const V(968, 568));
    c.drawPath(
      ui.Path()
        ..moveTo(a0.dx, a0.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, a1.dx, a1.dy),
      ui.Paint()
        ..color = const ui.Color(0xFF4A2018)
        ..style = ui.PaintingStyle.stroke
        ..strokeCap = ui.StrokeCap.round
        ..strokeWidth = 1.5 * _px,
    );
    c.restore();
  }

  /// Göz: iri, yuvarlak ve canlı; ara sıra kırpar. Kirpikleri yukarı kıvrık.
  void _paintEye(ui.Canvas c) {
    final m = _bones[_head];
    final at = m(const V(930, 468));
    // Baş kemiğinin yönü.
    final turn = ang(m(const V(1038, 464)) - at);
    const u = _px * 1.5;
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(turn);
    c.scale(u);
    final glow = 1 - 0.6 * _hide;
    c.drawCircle(
      V.zero,
      17,
      ui.Paint()
        ..shader = ui.Gradient.radial(V.zero, 17, [
          ui.Color.fromRGBO(255, 224, 152, 0.34 * glow),
          const ui.Color(0x00FFD98A),
        ]),
    );
    // Kırpma: birkaç saniyede bir, bir anlığına.
    final b = _time % 4.3;
    final open = b < 0.16 ? (math.cos(b / 0.16 * 2 * math.pi) + 1) / 2 : 1.0;
    final h = 8.4 * math.max(0.08, open);
    final eye = ui.Path()
      ..moveTo(-6.4, 1)
      ..cubicTo(-6.2, -h * 0.9, 3.6, -h * 1.25, 6.4, -h * 0.25)
      ..cubicTo(7.2, h * 0.55, 1.6, h * 1.12, -2.6, h * 0.86)
      ..cubicTo(-5.2, h * 0.7, -6.5, h * 0.3, -6.4, 1)
      ..close();
    c.drawPath(eye, ui.Paint()..color = const ui.Color(0xFFFFF6E2));
    c.save();
    c.clipPath(eye);
    c.drawOval(
      ui.Rect.fromCenter(center: const V(2.3, 0), width: 8.2, height: 12.6),
      ui.Paint()
        ..shader = ui.Gradient.linear(const V(0, -6), const V(0, 6), const [
          ui.Color(0xFF1C100C),
          ui.Color(0xFF6A3A1E),
        ]),
    );
    c.restore();
    if (open > 0.4) {
      c.drawCircle(
        const V(4.0, -2.9),
        1.75,
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      );
      c.drawCircle(
        const V(0.9, 3.0),
        0.9,
        ui.Paint()..color = const ui.Color(0xB3FFE8C0),
      );
    }
    final lash = ui.Paint()
      ..color = const ui.Color(0xFF120B0A)
      ..style = ui.PaintingStyle.stroke
      ..strokeCap = ui.StrokeCap.round
      ..strokeWidth = 1.7;
    c.drawPath(
      ui.Path()
        ..moveTo(-7.0, 0.8)
        ..cubicTo(-6.2, -h * 0.98, 3.6, -h * 1.33, 6.9, -h * 0.3),
      lash,
    );
    c.drawPath(
      ui.Path()
        ..moveTo(-6.6, -1)
        ..quadraticBezierTo(-8.6, -2.6, -10.2, -5.0)
        ..moveTo(-5.0, -h * 0.55)
        ..quadraticBezierTo(-6.4, -h * 0.9, -7.2, -h * 1.25),
      lash..strokeWidth = 1.2,
    );
    c.restore();
  }

  /// Perdede dönerken Sâye'nin eni daralır; ışığının halesi daralmaz.
  double _narrow = 1;
  void _halo(ui.Canvas c, V at, double r, ui.Paint p) {
    if (_narrow == 1) {
      c.drawCircle(at, r, p);
      return;
    }
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(1 / _narrow, 1);
    c.translate(-at.dx, -at.dy);
    c.drawCircle(at, r, p);
    c.restore();
  }

  /// Düz tek renk siluet (duvardaki gölge).
  void paintSolid(ui.Canvas c, ui.Color color) {
    if (_bones.isEmpty) return;
    final paint = ui.Paint()..color = color;
    for (final n in _order) {
      final p = _layers[n]!.path(_bones)..fillType = ui.PathFillType.nonZero;
      c.drawPath(p, paint);
    }
  }

  void _paintJar(ui.Canvas c) {
    final glow = _light * (1 - 0.85 * _hide);
    final jar = _jar;
    if (glow > 0) {
      // Kavanozun hemen çevresindeki sıcak altın parıltı.
      _halo(
        c,
        jar,
        9.5,
        ui.Paint()
          ..shader = ui.Gradient.radial(
            jar,
            9.5,
            [
              ui.Color.fromRGBO(255, 240, 175, 0.65 * glow),
              ui.Color.fromRGBO(255, 200, 100, 0.25 * glow),
              const ui.Color(0x00FFC46B),
            ],
            const [0, 0.48, 1],
          ),
      );
    }
    const jarScale = 1.92;
    c.drawLine(
      _hand,
      jar - V(0, 15 * _px * jarScale),
      ui.Paint()
        ..color = const ui.Color(0xFF4A2C18)
        ..strokeWidth = 0.48,
    );
    c.save();
    c.translate(jar.dx, jar.dy);
    c.rotate(_jarA * 0.6);
    // Işığı bitmek üzereyken kavanoz küçülerek kaybolur (pat diye değil).
    c.scale(jarScale * _px * (_light / 0.2).clamp(0.0, 1.0));
    final body = ui.RRect.fromRectAndRadius(
      const ui.Rect.fromLTWH(-11, -12, 22, 26),
      const ui.Radius.circular(6.5),
    );
    c.drawRRect(
      body,
      ui.Paint()
        ..shader = ui.Gradient.radial(V.zero, 18, [
          ui.Color.lerp(
            const ui.Color(0xFFFFF2B2),
            const ui.Color(0xFF6A4A20),
            _hide,
          )!,
          ui.Color.lerp(
            const ui.Color(0xFFE68E28),
            const ui.Color(0xFF3A2410),
            _hide,
          )!,
        ]),
    );
    // Cam kavanozun sol kenarında parlak cam yansıması.
    c.drawLine(
      const V(-7.2, -7.5),
      const V(-7.2, 8.5),
      ui.Paint()
        ..color = ui.Color.fromRGBO(255, 255, 240, 0.55 * (1 - 0.8 * _hide))
        ..strokeWidth = 2.0
        ..strokeCap = ui.StrokeCap.round,
    );
    c.drawRRect(
      body,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const ui.Color(0xFF4E280C),
    );
    c.drawRRect(
      ui.RRect.fromRectAndRadius(
        const ui.Rect.fromLTWH(-9.5, -16.5, 19, 5.5),
        const ui.Radius.circular(2.0),
      ),
      ui.Paint()..color = const ui.Color(0xFF3E220E),
    );
    final bright = 1 - 0.85 * _hide;
    for (var j = 0; j < 3; j++) {
      final t = _time * (1.6 + j * 0.55) + j * 2.1;
      final scattered = 1 + _jarJolt * 0.44;
      final fx = V(
        math.sin(t) * 5.2 * scattered,
        math.cos(t * 1.3) * 6.2 * scattered,
      );
      c.drawCircle(
        fx,
        4.6,
        ui.Paint()..color = ui.Color.fromRGBO(255, 220, 110, 0.55 * bright),
      );
      c.drawCircle(
        fx,
        2.5,
        ui.Paint()..color = ui.Color.fromRGBO(255, 252, 232, bright),
      );
    }
    // Kavanozun çevresinde süzülen canlı ateşböceği kıvılcımları (çizgi film büyüsü).
    if (_hide < 0.4) {
      for (var s = 0; s < 3; s++) {
        final a = _time * (1.8 + s * 0.45) + s * 2.09;
        final pulse = 0.55 + 0.45 * math.sin(_time * 5.2 + s * 1.7);
        final orbit = V(
          math.cos(a) * (16.5 + s * 4.0),
          math.sin(a * 1.3) * (14.0 + s * 3.0) - 2.0,
        );
        c.drawCircle(
          orbit,
          3.8 * pulse,
          ui.Paint()
            ..color = ui.Color.fromRGBO(255, 212, 102, 0.38 * bright * pulse),
        );
        c.drawCircle(
          orbit,
          1.45 * pulse,
          ui.Paint()
            ..color = ui.Color.fromRGBO(255, 250, 224, 0.88 * bright * pulse),
        );
      }
    }
    c.restore();
  }
}

/// Perdedeki Sâye: oyundaki kuklanın kendisi, perdenin zamanıyla oynar
/// (duruş ve nefes, yürüyüş, çömelip kavanozu saklama). Bir perdede tek
/// Sâye olur; aynı karede bir daha çizilirse (gölgesi, ışıyan kopyası) aynı
/// poz kullanılır.
abstract final class PerdeSaye {
  static var _k = SayeKukla();
  static final _in = KuklaInput();
  static double? _last;

  // Perdedeki gerçek ilerleyiş: ayak noktasının ekrandaki yeri ve hızı
  // (birim/sn; kukla yürütülünce adımı bu hıza göre atar, ayak kaymaz).
  static double _lastX = 0;
  static double _lastY = 0;
  static double _vx = 0;
  static double _vy = 0;

  // Perde Sâye'yi çoğu yerde oyundaki en yavaş yürüyüşünden kat kat yavaş
  // kaydırır; o hızda adım kısacık kalır, kayıyor gibi görünür. Kukla
  // perdenin istediği yerin biraz ardında kalır, sonra gerçek bir
  // yürüyüşle yetişir, durur (birkaç adım, bir soluk). [_off]: çizildiği
  // yerin istenen yerden farkı (ekran pikseli), [_gx]: kendi hızı.
  static double _off = 0;
  static double _gx = 0;
  static bool _going = false;

  /// Perdede taşınırken (sal, kızak, at, kaplumbağa, kanatla uçuş) Sâye
  /// yürümez; çizimden önce açılıp sonra kapatılır.
  static bool riding = false;

  // Çömelince ışığını örtmesi ve ışığının gücü: oyundaki gibi yumuşak.
  // (Perdede bir anda örtülüyor, ışık tek karede sönüp yanıyordu.)
  static double _shield = 0, _light = 1;

  /// Kanatla uçarken: havada süzülür (bacaklar yürümez).
  static bool flying = false;

  /// Sırtındaki kâğıt kanatlar (oyundaki gibi omza takılı): null ise yok,
  /// 0 katlı, 1 açık. [wingFlap]: çırpışın genliği.
  static double? wings;
  static double wingFlap = 0.14;

  // Oyundaki kâğıt kanadın aynısı (player.dart), kukla biriminde.
  static void _wing(
    ui.Canvas c,
    V root,
    double open,
    double time, {
    required bool near,
    ui.Color? tint,
  }) {
    final flap = math.sin(time * 6 + (near ? 0 : 0.5)) * wingFlap * open;
    final a =
        (near ? 1.15 : 0.95) +
        ((near ? -0.38 : -0.72) - (near ? 1.15 : 0.95)) * open +
        flap;
    final len = 11.0 + ((near ? 17.0 : 15.0) - 11.0) * open;
    final wide = 3.2 + (6.5 - 3.2) * open;
    c.save();
    c.translate(root.dx, root.dy);
    c.rotate(-a);
    final wing = ui.Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-len * 0.45, -wide * 1.1, -len, -wide * 0.35)
      ..quadraticBezierTo(-len * 0.92, wide * 0.25, -len * 0.78, wide * 0.5)
      ..quadraticBezierTo(-len * 0.6, wide * 0.25, -len * 0.5, wide * 0.7)
      ..quadraticBezierTo(-len * 0.3, wide * 0.45, -len * 0.18, wide * 0.6)
      ..quadraticBezierTo(-len * 0.08, wide * 0.3, 0, 0)
      ..close();
    if (tint != null) {
      c.drawPath(wing, ui.Paint()..color = tint);
      c.restore();
      return;
    }
    c.drawPath(
      wing,
      ui.Paint()
        ..color =
            (near ? const ui.Color(0xFFE8D8BC) : const ui.Color(0xFFB8A488))
                .withValues(alpha: near ? 0.9 : 0.85),
    );
    final rib = ui.Paint()
      ..color = kInk.withValues(alpha: 0.55)
      ..strokeWidth = 0.4;
    for (final (x, y) in const [(1.0, -0.35), (0.78, 0.5), (0.5, 0.7)]) {
      c.drawLine(
        ui.Offset.zero,
        ui.Offset(-len * x * 0.96, wide * y * 0.9),
        rib,
      );
    }
    c.drawPath(
      wing,
      ui.Paint()
        ..color = kInk
        ..strokeWidth = 0.55
        ..style = ui.PaintingStyle.stroke,
    );
    c.restore();
  }

  static bool get ready => SayeKukla.ready;

  // Bakışı ([_facing], ekranda) ve dönüşü: [_turn] -1 iken hâlâ eski yanına
  // bakar, 1'de dönmüştür.
  static double _facing = 1, _turn = 1;

  // Perdedeki sıçrayış: süresi, tepedeki durgunluğu, en hızlı düşüşü.
  static bool _hop = false;
  static double _airT = 0, _hopStill = 0, _hopFall = 0;

  /// Sahnenin zemini: perdenin (ve kameranın) o anki dönüşümü. Boşsa ekran.
  static Float64List? stage;

  /// Titreme gibi yer değiştirmeyen kıpırtı ([d] ekran pikseli): zemin de
  /// onunla kıpırdamış sayılır, Sâye adım atmaya kalkmaz.
  static void shaken(ui.Offset d, void Function() draw) {
    final kept = stage;
    stage =
        Float64List.fromList(
            kept ??
                (Float64List(16)
                  ..[0] = 1
                  ..[5] = 1
                  ..[10] = 1
                  ..[15] = 1),
          )
          ..[12] += d.dx
          ..[13] += d.dy;
    draw();
    stage = kept;
  }

  static Float64List _onStage(Float64List m) {
    final s = stage;
    if (s == null) return m;
    final det = s[0] * s[5] - s[1] * s[4];
    if (det.abs() < 1e-9) return m;
    final ia = s[5] / det, ib = -s[1] / det, ic = -s[4] / det, id = s[0] / det;
    final x = m[12] - s[12], y = m[13] - s[13];
    return Float64List.fromList(m)
      ..[0] = ia * m[0] + ic * m[1]
      ..[1] = ib * m[0] + id * m[1]
      ..[4] = ia * m[4] + ic * m[5]
      ..[5] = ib * m[4] + id * m[5]
      ..[12] = ia * x + ic * y
      ..[13] = ib * x + id * y;
  }

  /// Ölçüm testleri: her çizimin zemindeki yeri, ölçeği, bakışı ve kuklası.
  static void Function(
    double x,
    double y,
    double unit,
    double facing,
    SayeKukla k,
    KuklaInput i,
    double time,
  )?
  probe;

  static ui.Offset _unrotate(ui.Offset g, double rot, bool faceLeft) {
    final c = math.cos(rot), s = math.sin(rot);
    final x = g.dx * c + g.dy * s, y = -g.dx * s + g.dy * c;
    return ui.Offset(faceLeft ? -x : x, y);
  }

  // Menünün perdesindeki Sâye'nin kendi kuklası: menü, üstünde açılan
  // Hikâye perdesiyle aynı karede kendi saatiyle çizilir. Ortak kukla her
  // karede iki ayrı zaman görüp baştan kuruluyordu; Hikâye'de Sâye hiç
  // yürümüyor, yüzmüyordu.
  static final _menuK = SayeKukla();
  static final _menuIn = KuklaInput();
  static double? _menuLast;

  // Perdede aynı anda birden çok Sâye olabilir (sahne geçişi, aynadaki
  // gölge): her birinin kendi kuklası ve adımı vardır. Tek kukla
  // paylaşılırken ikincisi belirince ilki yana sıçrıyor, ışığı sönüyordu.
  // [_pick] bu çizime en yakın duran kuklayı (yoksa yenisini) öne alır.
  static final _others = <_SayeState>[];
  static double _unit = 0;

  static _SayeState _store() => _SayeState(
    k: _k,
    last: _last,
    x: _lastX,
    y: _lastY,
    unit: _unit,
    vx: _vx,
    vy: _vy,
    off: _off,
    gx: _gx,
    going: _going,
    facing: _facing,
    turn: _turn,
    hop: (_hop, _airT, _hopStill, _hopFall),
    shield: _shield,
    light: _light,
  );

  static void _load(_SayeState s) {
    _k = s.k;
    _last = s.last;
    _lastX = s.x;
    _lastY = s.y;
    _unit = s.unit;
    _vx = s.vx;
    _vy = s.vy;
    _off = s.off;
    _gx = s.gx;
    _going = s.going;
    _facing = s.facing;
    _turn = s.turn;
    _hop = s.hop.$1;
    _airT = s.hop.$2;
    _hopStill = s.hop.$3;
    _hopFall = s.hop.$4;
    _shield = s.shield;
    _light = s.light;
  }

  static void _pick(double time, double x, double y, double unit) {
    // Zaman geri giderse ya da perde değişirse hepsi baştan.
    bool stale(double? t) => t == null || time < t - 0.001 || time - t > 0.5;
    _others.removeWhere((s) => stale(s.last));
    // Uygunluk: aynı boyda, yakında ve bu karede başka yerde çizilmemiş.
    double miss(double? t, double sx, double sy, double u) {
      if (stale(t) || u <= 0 || (u / unit - 1).abs() > 0.12) {
        return double.infinity;
      }
      final d = math.sqrt((x - sx) * (x - sx) + (y - sy) * (y - sy)) / unit;
      if ((time - t!).abs() < 1e-9) return d < 0.5 ? d : double.infinity;
      return d < 40 ? d : double.infinity;
    }

    var best = miss(_last, _lastX, _lastY, _unit);
    var at = -1;
    for (var i = 0; i < _others.length; i++) {
      final s = _others[i];
      final d = miss(s.last, s.x, s.y, s.unit);
      if (d < best) {
        best = d;
        at = i;
      }
    }
    if (at >= 0) {
      final next = _others[at];
      _others[at] = _store();
      _load(next);
    } else if (best == double.infinity) {
      if (!stale(_last)) _others.add(_store());
      _last = null;
    }
    _unit = unit;
  }

  static double _approachTo(double v, double to, double dt, double tau) =>
      to + (v - to) * math.exp(-dt / tau);

  /// Menünün perdesinde yerinde duran Sâye (ayak noktası orijinde).
  static void drawMenu(ui.Canvas c, double scale, double time) {
    if (!ready) return;
    final last = _menuLast;
    final dt = last == null ? 0.5 : (time - last).clamp(0.0, 0.25);
    _menuLast = time;
    final steps = (dt / (1 / 60)).ceil().clamp(1, 30);
    for (var i = 0; i < steps; i++) {
      _menuK.step(dt / steps, _menuIn);
    }
    c.save();
    c.scale(scale, scale);
    _menuK.paint(c, rim: 0.35, jar: true);
    c.restore();
  }

  /// Son çizilen kuklanın gözünün duruştaki yerinden farkı (oyun birimi).
  static ui.Offset get headShift => _k.eye - SayeKukla.eyeRest;

  /// Son çizilen kuklanın elinde tuttuğu kavanozun perde koordinatındaki yeri.
  static ui.Offset jarAt(
    ui.Offset feet,
    double scale, {
    bool faceLeft = false,
    double rot = 0,
  }) {
    final j = _k.jar;
    final p = ui.Offset((faceLeft ? -j.dx : j.dx) * scale, j.dy * scale);
    return feet +
        (rot == 0
            ? p
            : V(
                p.dx * math.cos(rot) - p.dy * math.sin(rot),
                p.dx * math.sin(rot) + p.dy * math.cos(rot),
              ));
  }

  /// Ayakları [feet]'te, [scale] perde pikseli = 1 oyun birimi (Sâye ~36
  /// birim boyunda). [walk] perde pikseli/sn ile yürür; [crouch] çömelir,
  /// kavanozu saklar; [jar] 0 ise kavanozsuz, arada ışığı kısık. [tint]
  /// verilirse o renkte düz siluet (ışıyan gölge, soluk anı).
  static void draw(
    ui.Canvas c,
    ui.Offset feet,
    double scale,
    double time, {
    double walk = 0,
    bool crouch = false,
    bool swim = false,
    KuklaMode? mode,
    double vy = 0,
    ui.Offset grip = ui.Offset.zero,
    double climb = 0,
    double pull = 0,
    double reach = 0,
    double? stroke,
    bool naturalMotion = false,
    double? swimSpeed,
    double jar = 1,
    bool faceLeft = false,
    double rot = 0,
    double a = 1,
    ui.Color? tint,
    bool driven = false,
    double kneel = 0,
  }) {
    if (!ready || a <= 0) return;
    // Yer, perdenin kendi zemininde ölçülür: kamera yaklaşırken ya da
    // kayarken Sâye yürüyor sanılmaz.
    final m = _onStage(c.getTransform());
    // Dikey ölçek: yan dönerken incelen tasvirde boy değişmez.
    final sx = math.sqrt(m[4] * m[4] + m[5] * m[5]);
    final screenX = m[0] * feet.dx + m[4] * feet.dy + m[12];
    final screenY = m[1] * feet.dx + m[5] * feet.dy + m[13];
    final unit = scale * (sx > 0 ? sx : 1); // ekran pikseli / oyun birimi
    // Ekranda yüzü hangi yana: perdenin aynalaması ile [faceLeft].
    final facing =
        (m[0] * m[5] - m[1] * m[4] < 0 ? -1.0 : 1.0) * (faceLeft ? -1 : 1);
    _pick(time, screenX, screenY, unit);
    final last = _last;
    // Aynı karenin aynı yerdeki ikinci çizimi (ışıyan gölgesi).
    final copy = last != null && (time - last).abs() < 1e-9;
    if (last == null || time < last - 0.001 || time - last > 2) {
      // Yeni perde: kukla baştan (yaylı parçalar yerine otursun).
      _k = SayeKukla();
      _last = time;
      _lastX = screenX;
      _lastY = screenY;
      _vx = 0;
      _vy = 0;
      _off = 0;
      _gx = 0;
      _going = false;
      _facing = facing;
      _turn = 1;
      _hop = false;
      _in
        ..landDip = 0
        ..mode = KuklaMode.ground
        ..steps = driven
        ..kneel = kneel
        ..forward = 0
        ..naturalMotion = naturalMotion
        ..ledgeContact = false
        ..crouching = crouch
        ..reach = reach;
      _shield = crouch && reach < 0.05 ? 1 : 0;
      _light = jar.clamp(0.0, 1.0);
      _in
        ..shield = _shield
        ..light = _light;
      for (var i = 0; i < 30; i++) {
        _k.step(1 / 60, _in);
      }
    } else if (time > last) {
      // [mode] verilirse oyundaki hâller: havada düşüş ([vy] perde
      // pikseli/sn), kenara tutunma ve çıkış ([grip]: tutunulan köşe, ayağa
      // göre perde pikseli; [climb] çıkışın ilerlemesi), yüzüş ([stroke]).
      final dt0 = time - last;
      final movedX = (screenX - _lastX) / unit;
      final movedY = (screenY - _lastY) / unit;
      _lastX = screenX;
      _lastY = screenY;
      // Perde atladı (satır geçildi): Sâye yeni yerine geçer. Atlayışın
      // hızı yürüyüşe sayılmaz (sayılınca yeni yerinde önce ileri, sonra
      // geri yürüyordu).
      final jumped = (movedX / dt0).abs() > 400 || (movedY / dt0).abs() > 400;
      if (jumped) {
        _vx = 0;
        _vy = 0;
      } else {
        final ease = 1 - math.exp(-dt0 / 0.08);
        _vx += (movedX / dt0 - _vx) * ease;
        _vy += (movedY / dt0 - _vy) * ease;
      }
      // Kendi başına mı: perde bir hâl vermemiş, taşınmıyor, yatık değil.
      final free =
          mode == null &&
          !swim &&
          walk == 0 &&
          !riding &&
          !flying &&
          rot.abs() < 0.25;
      // Havada (sıçrayış, düşüş, uçuş): dikey hız belirgin biçimde yataydan
      // büyükse. Yönetilen perdede sıçrayış tepe noktasında bölünmez: yere
      // inene (düşüş birden kesilene) kadar sürer, inince dizleri esner.
      final vyNow = movedY / dt0, vxNow = movedX / dt0;
      var landed = false;
      if (driven && free && !jumped) {
        _airT += dt0;
        if (!_hop) {
          if (vyNow.abs() > 26 && vyNow.abs() > vxNow.abs() * 0.8) {
            _hop = true;
            _airT = 0;
            _hopStill = 0;
            _hopFall = 0;
          }
        } else {
          _hopStill = vyNow.abs() < 8 ? _hopStill + dt0 : 0;
          if ((_hopFall > 22 && vyNow < _hopFall * 0.35) ||
              _hopStill > 0.14 ||
              _airT > 1.6) {
            _hop = false;
            landed = _hopFall > 22;
          }
          _hopFall = math.max(_hopFall, vyNow);
        }
      } else {
        _hop = false;
      }
      final airborne = driven
          ? (free && _hop) || (flying && mode == null)
          : (free && _vy.abs() > 42 && _vy.abs() > _vx.abs() * 1.35) ||
                (flying && mode == null);
      // Yüzünü döndü: kâğıt gibi incelip döner, ayakları yerinde kalır.
      if (facing != _facing) {
        _facing = facing;
        if (driven && !jumped) {
          _turn = -_turn;
          _k.turned();
        } else {
          _turn = 1;
        }
      }
      _turn = math.min(1, _turn + dt0 / 0.13);
      if (jumped) {
        _off = 0;
        _gx = 0;
        _going = false;
      } else if (driven && free && !airborne) {
        // Yönetilen perde: perde Sâye'yi nereye götürürse gövde tam oradadır;
        // ayaklar yere tek tek basar, basan ayak kaymaz ([KuklaInput.steps]).
        // Perde bir anda yürütüp bir anda durdurur; gövdenin ağırlığı var:
        // kalkarken ivmelenir, dururken yavaşlayıp yerine oturur.
        final v = movedX / dt0;
        final e = -_off / unit;
        final off0 = _off;
        if (v.abs() > 90) {
          _gx = v;
          _off *= math.exp(-dt0 / 0.15);
        } else {
          // Geride kaldıysa biraz sıkı yürüyüp yetişir, koşmaz.
          final more = 5 + 0.2 * v.abs();
          final want = v + (e * 7).clamp(-more, more);
          final most = (150 + 2.2 * v.abs() + 16 * e * e) * dt0;
          _gx += (want - _gx).clamp(-most, most);
          if (v.abs() < 0.2 && e.abs() < 0.06 && _gx.abs() < 1) _gx = 0;
          _off += (_gx * dt0 - movedX) * unit;
          _off = _off.clamp(-7 * unit, 7 * unit);
        }
        // Çizilen gövdenin gerçek hızı: adım buna göre atılır.
        _gx = v + (_off - off0) / unit / dt0;
        _going = false;
      } else if (free && !airborne && !crouch) {
        // Yavaşsa ardında kalır, birkaç gerçek adımla yetişir, durur;
        // hızlıysa onunla yürür. Çizildiği yer adımın hızıyla ilerler
        // ([_gx]), bacak da o hızla adım atar: ayak yerde kaymaz. (Bacaklar
        // en az bir hızla adım atıp gövde perdenin yavaş hızında kalırsa
        // ayaklar geri geri kayar.)
        const pace = 24.0, gap = 3.0, follow = 16.0;
        final e = -_off / unit; // istenen yer - çizildiği yer (birim)
        var want = 0.0;
        if ((movedX / dt0).abs() < 1.8) {
          // Perde durunca kalan yetişme adımını kes.
          _vx = 0;
          _off = 0;
          _gx = 0;
          _going = false;
        } else {
          if (_vx.abs() >= follow) {
            want = _vx + e * 3;
            _going = true;
          } else {
            if (!_going && e.abs() > gap) _going = true;
            if (_going && e.abs() < 1) _going = false;
            if (_going) {
              want = e.sign * math.min(pace, math.sqrt(2 * 90 * e.abs()));
            }
          }
          _gx += (want - _gx).clamp(-180 * dt0, 180 * dt0);
          final nextOff = _off + (_gx * dt0 - movedX) * unit;
          if (_gx != 0 && _off != 0 && nextOff.sign != _off.sign) {
            _off = 0;
            _gx = 0;
            _going = false;
          } else {
            _off = nextOff;
          }
        }
      } else {
        // Perde bir hâl verdi: istenen yere yumuşakça oturur.
        _off *= math.exp(-dt0 / 0.15);
        _gx = 0;
        _going = false;
      }
      final ahead =
          facing *
          (driven && free && !airborne
              ? _gx
              : (free && !airborne && !crouch ? _gx : (riding ? 0.0 : _vx)));
      _in
        ..mode =
            mode ??
            (swim
                ? KuklaMode.swim
                : (airborne ? KuklaMode.air : KuklaMode.ground))
        ..forward = swim || mode == KuklaMode.swim
            ? (swimSpeed ?? 70)
            : (flying && mode == null
                  ? 233
                  : (walk != 0 ? walk / scale : ahead))
        // Kanatla uçuş oyundaki süzülme gibi: ağır iniş, tam ileri.
        ..vy = airborne ? (flying ? 75 : _vy) : vy / scale
        // Tutunma noktası perdede eğimsiz verilir; kukla [rot] kadar yatık
        // çizildiğinden kendi eksenine çevrilir (yoksa eller kenara oturmaz).
        ..grip = _unrotate(grip, rot, faceLeft) / scale
        ..climb = climb
        ..pull = pull
        ..reach = reach
        ..stroke = stroke
        ..naturalMotion = naturalMotion
        ..ledgeContact =
            naturalMotion &&
            (mode == KuklaMode.hang || mode == KuklaMode.climbUp)
        ..ledgeAhead = naturalMotion && mode == KuklaMode.swim && reach > 0
            ? _unrotate(grip, rot, faceLeft) / scale
            : null
        ..crouching = crouch
        ..shield = _shield = _approachTo(
          _shield,
          crouch && reach < 0.05 ? 1 : 0,
          dt0,
          0.12,
        )
        ..exactArms = driven
        ..steps = driven && mode == null && !swim && !airborne
        ..slopeV = driven && free && !airborne
            ? vyNow.clamp(-0.85 * _gx.abs(), 0.85 * _gx.abs()).toDouble()
            : 0
        ..landDip = landed ? 0.13 : math.max(0, _in.landDip - dt0)
        ..kneel = kneel
        ..longStride = driven && !naturalMotion
        ..light = _light = _approachTo(_light, jar.clamp(0.0, 1.0), dt0, 0.10);
      final dtTotal = (time - last).clamp(0.0, 0.25);
      final steps = (dtTotal / (1 / 60)).ceil().clamp(1, 15);
      final subDt = dtTotal / steps;
      for (var s = 0; s < steps; s++) {
        _k.step(subDt, _in);
      }
      _last = time;
    }
    c.save();
    // Yürüyerek yetişirken istenen yerin biraz ardında çizilir.
    c.translate(feet.dx + (m[0].abs() > 1e-6 ? _off / m[0] : 0), feet.dy);
    if (rot != 0) c.rotate(rot);
    // Dönüşün ortasında bile kâğıdın eni kalır.
    final wide = _turn >= 1
        ? 1.0
        : (_turn < 0 ? -1 : 1) * (0.12 + 0.88 * sm(_turn.abs()));
    c.scale((faceLeft ? -scale : scale) * wide, scale);
    if (flying && mode == null) {
      // Süzülürken gövde gidiş yönüne yatar (oyundaki gibi, kalçadan).
      c.translate(0, -14);
      c.rotate(0.16);
      c.translate(0, 14);
    }
    if (tint == null) {
      probe?.call(screenX + _off, screenY, unit, facing * wide, _k, _in, time);
    }
    final layer = a < 1;
    if (layer) {
      c.saveLayer(
        null,
        ui.Paint()..color = ui.Color.fromRGBO(255, 255, 255, a.clamp(0, 1)),
      );
    }
    final w = wings;
    // Kanatlar sırtta, kürek kemiğinin hizasında (oyundaki yer).
    final back = _k.shoulder + const V(-3.4, 1.2);
    if (w != null) _wing(c, back, w, time, near: false, tint: tint);
    if (tint != null) {
      _k.paintSolid(c, tint);
    } else {
      final shown = copy ? jar.clamp(0.0, 1.0) : _light;
      final kept = _k._light;
      _k._light = shown;
      _k._narrow = wide.abs();
      _k.paint(c, rim: 0.35, jar: shown > 0.02);
      _k
        .._light = kept
        .._narrow = 1;
    }
    if (w != null) _wing(c, back, w, time, near: true, tint: tint);
    if (layer) c.restore();
    c.restore();
  }
}

/// Perdedeki bir Sâye'nin süren hâli (kuklası, adımı, ışığı).
class _SayeState {
  const _SayeState({
    required this.k,
    required this.last,
    required this.x,
    required this.y,
    required this.unit,
    required this.vx,
    required this.vy,
    required this.off,
    required this.gx,
    required this.going,
    required this.facing,
    required this.turn,
    required this.hop,
    required this.shield,
    required this.light,
  });

  final SayeKukla k;
  final double? last;
  final double x, y, unit, vx, vy, off, gx;
  final bool going;
  final double facing, turn, shield, light;
  final (bool, double, double, double) hop;
}
