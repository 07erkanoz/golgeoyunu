import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'creatures.dart';
import 'deniz.dart';
import 'entities.dart';
import 'konya.dart';
import 'legends.dart';
import 'mechanics.dart';
import 'nemrut.dart';
import 'palette.dart';
import 'puzzles.dart';
import 'realism.dart' show realismHere;
import 'joy.dart';
import 'kaf_vadi.dart';
import 'umay.dart';
import 'gokboru.dart';
import 'golgehane.dart';
import 'cameos.dart';
import 'erlik.dart';
import 'ergenekon.dart';
import 'heavens.dart';
import '../settings.dart';
import 'golge_game.dart';
import 'level.dart';
import 'levels.dart';
import 'light_fog.dart';
import 'yetenekler.dart';

/// Dünyanın üstüne serilen karanlık. Işık kaynakları (kavanoz, fener, çıkış,
/// hatıralar, ateşböcekleri) bu örtüde delik açar; gerisi karanlıkta kalır.
class LightingLayer extends Component with HasGameReference<GolgeGame> {
  LightingLayer() : super(priority: 40);

  /// Temanın karanlığı, parlaklık ayarına göre biraz açılır ya da koyulaşır.
  static double darknessFor(LevelTheme theme) =>
      (_baseDarkness(theme) * (1 - (Settings.brightness - 1) * 0.9)).clamp(
        0.03,
        0.92,
      );

  /// Karanlığın rengi: ormanda serin yeşil, öbür yerlerde is kahvesi.
  static Color shadowInk(LevelTheme theme) => theme == LevelTheme.forest
      ? const Color(0xFF020805)
      : const Color(0xFF040201);

  static double _baseDarkness(LevelTheme theme) => switch (theme) {
    // Sarnıç loştur: gizemini karanlık verir; yolu kandiller, Sâye'nin
    // kavanozu ve taşın ışıklı kenarı gösterir.
    LevelTheme.cistern => Cartoon.on ? 0.44 : 0.48,
    LevelTheme.cave => 0.45,
    LevelTheme.cliffs => 0.3,
    LevelTheme.sky => 0.16,
    LevelTheme.kaf => 0.3,
    LevelTheme.snow => 0.3,
    LevelTheme.ark => 0.34,
    LevelTheme.nemrut => 0.24,
    LevelTheme.peri => 0.26,
    LevelTheme.konya => Konsept.on && Cartoon.on ? 0.3 : 0.38,
    LevelTheme.underworld => Konsept.on && Cartoon.on ? 0.36 : 0.42,
    LevelTheme.ergenekon => 0.2,
    LevelTheme.heavens => 0.12,
    // Ötüken Ormanı: oyunun aydınlık, yeşil yeri.
    LevelTheme.forest => 0.16,
    // Deniz: yüzeye yakın aydınlık; derinin karanlığını su kendi çizer.
    LevelTheme.sea => 0.22,
  };

  final _cut = Paint()..blendMode = BlendMode.dstOut;

  Rect _view = Rect.zero;

  /// Bu karede karanlığı yaran ışıklar: renk halesi sonra bunlara çizilir.
  final _lit = <(Offset, double, double, _Tint)>[];

  /// Şu an ışığı çizilen bileşenin rengi (ışık döngüsünde atanır).
  _Tint _tint = _Tint.none;

  /// [_occluded] kendi taramalarını kaydetmesin diye.
  bool _inOccluded = false;

  /// Işık bileşenleri için saat (titreme).
  double _clock = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
  }

  /// Alevin titremesi (ortalama ~1): iki katlı değer gürültüsü; her ışık
  /// yerine göre ayrı evrede.
  double _flicker(Offset c) {
    final seed = c.dx * 0.0131 + c.dy * 0.0071;
    return 0.93 +
        0.09 * _noise1(_clock * 6.1 + seed * 17) +
        0.05 * _noise1(_clock * 15.3 + seed * 29 + 4.2);
  }

  static double _noise1(double x) {
    final i = x.floorToDouble();
    final f = x - i;
    double h(double n) {
      final v = math.sin(n * 127.1 + 311.7) * 43758.5453;
      return v - v.floorToDouble();
    }

    final t = f * f * (3 - 2 * f);
    return h(i) * (1 - t) + h(i + 1) * t;
  }

  void _light(
    Canvas canvas,
    Offset c,
    double radius, [
    double strength = 1,
    Path? shape,
  ]) {
    if (radius <= 0 || strength <= 0) return;
    // Ekran dışındaki ışıklar hiç çizilmez.
    if (!_view.overlaps(Rect.fromCircle(center: c, radius: radius))) return;
    if (_tint.flame && shape == null) {
      // Alev ışığı nefes alır: yarıçap ve güç gürültüyle titrer.
      final f = _flicker(c);
      radius *= f;
      strength *= 0.6 + 0.4 * f;
    }
    if (!_inOccluded && _tint != _Tint.none) {
      _lit.add((c, radius, strength, _tint));
    }
    _cut.shader = ui.Gradient.radial(
      c,
      radius,
      [
        Color.fromRGBO(0, 0, 0, strength.clamp(0.0, 1.0)),
        Color.fromRGBO(0, 0, 0, strength.clamp(0.0, 1.0) * 0.55),
        const Color(0x00000000),
      ],
      const [0, 0.45, 1],
    );
    // Kayada kesilmiş ışık: kırpma yerine görünür bölgenin yolu doğrudan
    // boyanır (telefonda her karede kırpma maskesi pahalı; degrade kenarda
    // sıfıra indiği için çokgenin köşeleri görünmez).
    if (shape != null) {
      canvas.drawPath(shape, _cut);
    } else {
      canvas.drawCircle(c, radius, _cut);
    }
  }

  /// Kaya duvarda kesilen ışık: ışık merkezden ışınlarla taranır, ilk kaya
  /// hücresinde durur; karanlık yalnızca görünen bölgede yarılır. Oynanıştaki
  /// ışık sorgusu da duvarda kesilir: tahtanın yanıp yanmadığı ekranda
  /// görülenle aynıdır.
  void _occluded(Canvas canvas, Offset c, double radius, [double s = 1]) {
    if (radius <= 0 || s <= 0) return;
    if (!_view.overlaps(Rect.fromCircle(center: c, radius: radius))) return;
    if (_tint != _Tint.none) _lit.add((c, radius, s, _tint));
    _inOccluded = true;
    try {
      _occludedCut(canvas, c, radius, s);
    } finally {
      _inOccluded = false;
    }
  }

  void _occludedCut(Canvas canvas, Offset c, double radius, double s) {
    final shape = _visible(c, radius);
    if (shape == null) {
      // Hiçbir yerde kaya yok: düz daire (daha ucuz). Yumuşak kenarda yedi
      // katmanın toplamıyla aynı parlaklıkta: ışık duvara değdiği an bütün
      // çember birden açılıp koyulaşmasın.
      if (SoftEdge.on) {
        _openLight(canvas, c, radius, s);
      } else {
        _light(canvas, c, radius, s);
      }
      return;
    }
    if (!SoftEdge.on) {
      _light(canvas, c, radius, s, shape);
      return;
    }
    // Kayanın gölgesi keskin bir çizgiyle değil, yarı gölgeyle başlar:
    // ışık birkaç komşu noktadan gelir, her biri kendi gölgesini düşürür;
    // gölge kenarı uzaklaştıkça genişleyen yumuşak bir geçiş olur.
    final spread = (radius * 0.05).clamp(6.0, 12.0);
    // Merkezde karanlık örtü tamamen kalkar (Sâye ve kavanozu kararmaz);
    // kenarlarda 6 komşu tarama yumuşak yarı-gölge geçişi sağlar.
    _light(canvas, c, radius * 0.72, (s * 0.92).clamp(0.0, 1.0), shape);
    const n = 6;
    final each = math.min(1.0, s * 1.35 / n);
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n + 0.3;
      final o = c + Offset(math.cos(a), math.sin(a)) * spread;
      final sh = _visible(o, radius);
      if (sh == null) {
        _light(canvas, o, radius, each);
        continue;
      }
      _light(canvas, o, radius, each, sh);
    }
  }

  /// Testler: tek bir ışığı karanlıktan keser.
  void debugOccluded(Canvas canvas, Offset c, double radius) {
    _view = Rect.fromCircle(center: c, radius: radius * 2);
    _occludedCut(canvas, c, radius, 1);
  }

  static const _openStops = [
    0.0, 0.08, 0.16, 0.24, 0.324, 0.4, 0.45, 0.55, 0.64, 0.72, 0.86, 1.0, //
  ];

  /// [_occludedCut]'ın katmanlarının tek degradede toplamı.
  void _openLight(Canvas canvas, Offset c, double radius, double s) {
    double g(double t) => t >= 1
        ? 0
        : t < 0.45
        ? 1 - t
        : 0.55 * (1 - t) / 0.55;
    final core = (s * 0.92).clamp(0.0, 1.0);
    final each = math.min(1.0, s * 1.35 / 6);
    _cut.shader = ui.Gradient.radial(c, radius, [
      for (final t in _openStops)
        Color.fromRGBO(
          0,
          0,
          0,
          1 -
              (1 - core * g(t / 0.72)) *
                  math.pow(1 - each * g(t), 6).toDouble(),
        ),
    ], _openStops);
    canvas.drawCircle(c, radius, _cut);
  }

  /// Görsel ışığın kayada kesilmiş şekilleri: duran ışık (yumuşak kenar
  /// için yedi tarama) her karede yeniden taranmaz. Kıpırdayan ışığın şekli
  /// tam yerinden kurulur; yuvarlanınca duvardaki gölge kenarı ışığın
  /// ardından zıplayarak geliyordu.
  final _shapes = <(double, double, double), Path?>{};
  Level? _shapesOf;

  Path? _visible(Offset c, double radius) {
    final lv = game.level;
    if (!identical(_shapesOf, lv)) {
      _shapes.clear();
      _shapesOf = lv;
    }
    final key = (c.dx, c.dy, radius);
    if (_shapes.containsKey(key)) return _shapes[key];
    if (_shapes.length > 40) _shapes.clear();
    return _shapes[key] = lv.visibility(c, radius);
  }

  /// Karanlık bölgeler örtünün altında daha da kararır; kenarları yumuşak.
  void _darkZones(Canvas canvas, Rect view) {
    for (final z in game.level.darkZones) {
      if (!z.overlaps(view)) continue;
      const edge = 96.0;
      final paint = Paint()
        ..color = shadowInk(game.level.def.theme).withValues(alpha: 0.5);
      canvas.drawRect(z.deflate(edge / 2), paint);
      // Kenarlarda yumuşak geçiş: iç içe birkaç saydam kuşak.
      for (var i = 1; i <= 4; i++) {
        canvas.drawRect(
          z.deflate(edge / 2 - i * edge / 8),
          Paint()
            ..color = shadowInk(game.level.def.theme).withValues(alpha: 0.1),
        );
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (Realism.debugNoShade) return;
    final rect = game.camera.visibleWorldRect.inflate(80);
    _view = rect;
    SoftEdge.on = SoftEdge.force ?? !Settings.lowGraphics;
    if (Settings.lowGraphics) {
      _renderCheap(canvas, rect);
      return;
    }
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(
      rect,
      Paint()
        ..color = shadowInk(game.level.def.theme).withValues(
          alpha: darknessFor(game.level.def.theme) * (1 - game.lightning),
        ),
    );
    _darkZones(canvas, rect);

    _lit.clear();
    final colored = !realismHere(game);
    for (final c in game.world.children) {
      _tint = _tintFor(c, colored);
      switch (c) {
        case SeaLight s:
          _light(canvas, s.glowCenter, s.glowRadius, s.glowStrength);
        case Guard g when _view.overlaps(g.drawnArea):
          final lantern = g.lanternWorld;
          // Dönerken fener bir yandan öbürüne geçer: ışığı arada kısılır.
          _light(canvas, lantern.toOffset(), 90, 0.15 + 0.75 * g.beamLevel);
          // Fenerin konisi de karanlığı yarar: kayada kesilir (fener duvarın
          // ardını aydınlatmaz), ucu düz değil, uzaklıkla söner; kenarı
          // yumuşak.
          final range = g.beamRange;
          final lit = g.beamLevel;
          _cut.shader = ui.Gradient.radial(
            lantern.toOffset(),
            range * 1.12,
            [
              Color.fromRGBO(0, 0, 0, 0.69 * lit),
              Color.fromRGBO(0, 0, 0, 0.376 * lit),
              const Color(0x00000000),
            ],
            const [0, 0.45, 1],
          );
          SoftEdge.paths(canvas, g.litBeams, _cut, antiAlias: false);
        case ExitPortal e:
          _light(
            canvas,
            (e.position + Vector2(kTile / 2, kTile)).toOffset(),
            230,
          );
        case MemoryShard m:
          _light(canvas, m.position.toOffset(), 80, 0.8);
        case IronVein v when v.lit || v.melt > 0:
          _light(canvas, v.forge, 90 + 60 * v.melt, 0.7);
        case TulparMount t:
          _light(canvas, t.glowCenter, 80, 0.6);
        case KutCage k when !k.freed:
          _light(canvas, k.glowCenter, 70, 0.6);
        case Calkuyruk c:
          _light(canvas, c.glowCenter, 60, 0.45);
        case Apparition a:
          _light(canvas, a.glowCenter, a.glowRadius, 0.7 * a.alpha);
        case Anvil a:
          _light(canvas, a.glowCenter, 70, 0.55);
        case AkAnaRise a:
          _light(canvas, a.glowCenter, 150, 0.85 * a.alpha);
        case SkiGuide s when s.alpha > 0:
          _light(
            canvas,
            Offset(s.position.x, s.position.y - 20),
            90,
            0.7 * s.alpha,
          );
        case GokboruSpirit g:
          _light(canvas, g.glowCenter, 90, 0.75 * g.alpha);
        case UmayTree u:
          _light(canvas, u.glowCenter, u.glowRadius, 0.45 + 0.4 * u.lit);
        case Bird b:
          _light(canvas, b.position.toOffset().translate(0, -6), 60, 0.6);
        case AlcakGecit a:
          _light(canvas, a.toRect().bottomCenter, 58, 0.55);
        case AgirKol k:
          _light(canvas, k.glowCenter, 56, 0.5);
        case Guard g when g.tutuldu:
          _light(canvas, g.center.toOffset(), 90, 0.75);
        case Guard g when g.tutsakVar:
          _light(canvas, g.sirtIsigi.toOffset(), 78, 0.85);
        case Gate g:
          for (final at in g.litLamps) {
            _light(canvas, at, 64, 0.55);
          }
        case Lever l when !l.pulled:
          _light(canvas, l.position.toOffset().translate(0, -14), 46, 0.5);
        case Watcher w:
          // Kamaşınca projektör söner (tek karede değil).
          final lit = ((w.beamLevel - 0.12) / 0.88).clamp(0.0, 1.0);
          _light(canvas, w.lamp.toOffset(), 40 + 30 * lit, 0.5 + 0.3 * lit);
          if (lit <= 0.01) break;
          _cut.shader = ui.Gradient.radial(
            w.lamp.toOffset(),
            Watcher.beamLength,
            [Color.fromRGBO(0, 0, 0, 0.753 * lit), const Color(0x00000000)],
          );
          SoftEdge.beam(canvas, (k) => w.beamPath(k), _cut);
        case WingsPickup k:
          _light(canvas, k.position.toOffset().translate(0, -10), 110, 0.9);
        case FireVent v when v.burning:
          _light(
            canvas,
            v.position.toOffset().translate(0, -40),
            90 + 30 * v.glow,
            0.9 * v.glow,
          );
        case LanternBalloon b:
          _light(canvas, b.lanternAt.toOffset(), 60, 0.8);
        case MedusaHead m when m.eyes > 0.2:
          _light(canvas, m.position.toOffset(), 50, 0.6 * m.eyes);
        case SimurgFeather f when !f.taken:
          _light(canvas, f.position.toOffset(), 50, 0.6);
        case StoneGiant g when !g.fallen:
          _light(canvas, g.ear.toOffset(), 40, 0.5);
        case StarStone s when s.correct:
          _light(canvas, s.position.toOffset().translate(0, -24), 50, 0.6);
        case GiantPerde g:
          _light(canvas, g.glowCenter, g.glowRadius, 0.75);
        case GolgehaneSahne s when s.lit:
          _light(canvas, s.lampAt, 190, 0.9);
        // Yüzen tahta karanlıkta da seçilsin: suyun parıltısı onu yalar.
        // Aynalı gölün yüzü ve basamakların yansıması karanlıkta da seçilsin.
        case MirrorStep m when m.lake != null:
          _light(canvas, m.reflectionCenter, 34, 0.35);
        case BirdDeck b:
          _light(canvas, b.center.toOffset(), 30, 0.25);
        case FloatPlank f:
          _light(canvas, f.center.toOffset(), 58, 0.4);
        case Bouncer z:
          _light(canvas, z.glowCenter, 44, 0.4);
        case KaragozSahne k:
          _light(canvas, k.glowCenter, 120, 0.55);
        case JoyLights j:
          for (final at in j.points) {
            _light(canvas, at.toOffset(), 26, 0.22);
          }
        case GolgehaneKapi k:
          _light(canvas, k.glowCenter, 46, 0.45);
        case SunBeam b:
          for (final (a, z) in b.segments) {
            final len = (z - a).distance;
            for (var d = 0.0; d <= len; d += 36) {
              _light(
                canvas,
                Offset.lerp(a, z, len == 0 ? 0 : d / len)!,
                46,
                0.55,
              );
            }
          }
        case SunLock l when l.open || l.charge > 0:
          _light(canvas, l.position.toOffset(), 60, 0.6);
        case CandleTray t:
          _light(canvas, (t.position + Vector2(kTile, -8)).toOffset(), 70, 0.8);
        case Chandelier c:
          _light(canvas, c.position.toOffset(), 60, 0.5);
        case Semazen s when s.inFront:
          _light(canvas, (s.position - Vector2(0, 30)).toOffset(), 46, 0.35);
        case GreatLamp g:
          _light(canvas, g.position.toOffset(), 90, 0.9);
          canvas.save();
          canvas.translate(g.position.x, g.position.y);
          _cut.shader = ui.Gradient.radial(
            Offset.zero,
            GreatLamp.reach,
            const [Color(0xA0000000), Color(0x80000000), Color(0x00000000)],
            const [0, 0.6, 1],
          );
          canvas.drawPath(g.beamPath(), _cut);
          canvas.restore();
        case LightFlood f when f.awake && !f.dark:
          final top = f.surface - 60;
          if (top < _view.bottom) {
            _cut.shader = ui.Gradient.linear(
              Offset(0, top),
              Offset(0, top + 120),
              const [Color(0x00000000), Color(0xFF000000)],
            );
            canvas.drawRect(
              Rect.fromLTRB(_view.left, top, _view.right, _view.bottom),
              _cut,
            );
          }
        case FireflySwarm f:
          _light(canvas, f.position.toOffset(), 70, 0.7 * f.strength);
        case FireflyLure l:
          _occluded(
            canvas,
            l.position.toOffset(),
            130 * math.max(0.3, l.strength),
            l.strength,
          );
      }
    }
    _tint = _Tint.none;
    // Ön plandaki sütunlar ve direkler ışığın önünde durur: üstlerine düşen
    // fener ve kandil ışığı geri örtülür, ışık arkalarından geçiyormuş gibi.
    final shade = Paint()
      ..color = shadowInk(game.level.def.theme).withValues(
        alpha: darknessFor(game.level.def.theme) * 0.85 * (1 - game.lightning),
      );
    for (final col in game.level.frontColumns) {
      if (col.overlaps(rect)) canvas.drawRect(col, shade);
    }
    // Sâye'nin kendi ışığı en son: yanındaki sütunu o aydınlatır.
    final p = game.player;
    _playerLight = null;
    if (p != null && p.isMounted && !p.isDead) {
      // Görünen ışık kavanozun çizildiği yerden çıkar (sallanırken de).
      final (_, radius) = p.light;
      _occluded(canvas, p.lightVisual.toOffset(), radius);
      _playerLight = (p.lightVisual.toOffset(), radius);
      // Yol gösteren gölge karanlıkta da seçilsin.
      if (p.shadowGuiding) _light(canvas, p.guideGlow.toOffset(), 80, 0.6);
    }
    canvas.restore();
    _halos(canvas);
    _fog(canvas);
  }

  /// Sâye'nin ışığı (sis için; renk halesi listesine girmez).
  (Offset, double)? _playerLight;

  final _fogLights = <(Offset, double, double, Color)>[];

  /// Işığın içinde sis.
  void _fog(Canvas canvas) {
    _fogLights.clear();
    final pl = _playerLight;
    if (pl != null) {
      _fogLights.add((pl.$1, pl.$2, 0.9, const Color(0xFFFFD9A0)));
    }
    for (final (c, r, s, t) in _lit) {
      _fogLights.add((c, r, s, t.color));
    }
    final lv = game.level;
    LightFog.paint(
      canvas,
      _fogLights,
      _clock,
      _view,
      (o) => lv.solid((o.dx / kTile).floor(), (o.dy / kTile).floor()),
      k: 1 - game.lightning,
    );
  }

  /// Işığın rengi: karanlığı yaran her ışık üstüne kendi renginde yumuşak bir
  /// hale bırakır (alev ılık turuncu, fener soğuk, ateşböceği altın).
  /// Karanlık örtü yalnız siler; renk buradan gelir.
  void _halos(Canvas canvas) {
    if (_lit.isEmpty) return;
    final k = 1 - game.lightning;
    for (final (c, r, s, t) in _lit) {
      final a = (t.alpha * s * k).clamp(0.0, 0.5);
      if (a <= 0.005) continue;
      final hr = r * 0.7;
      _halo.shader = ui.Gradient.radial(
        c,
        hr,
        [
          t.color.withValues(alpha: a),
          t.color.withValues(alpha: a * 0.35),
          t.color.withValues(alpha: 0),
        ],
        const [0, 0.35, 1],
      );
      canvas.drawCircle(c, hr, _halo);
      if (t.flame) {
        // Alevin çekirdeği: kaynağın hemen çevresinde sıcak bir parlama.
        final cr = r * 0.16;
        _halo.shader = ui.Gradient.radial(c, cr, [
          const Color(0xFFFFE2B0).withValues(alpha: (a * 1.6).clamp(0, 0.6)),
          const Color(0xFFFFB060).withValues(alpha: 0),
        ]);
        canvas.drawCircle(c, cr, _halo);
      }
    }
  }

  final _halo = Paint()..blendMode = BlendMode.plus;

  /// Bileşenin ışık rengi. [colored] false ise (RealismLayer'ın fener ve
  /// gözcü renklendirmesi olan sahneler) o ikisi atlanır.
  static _Tint _tintFor(Component c, bool colored) => switch (c) {
    Guard() => colored ? _Tint.lantern : _Tint.none,
    Watcher() => colored ? _Tint.watch : _Tint.none,
    FireVent() ||
    CandleTray() ||
    Chandelier() ||
    GreatLamp() ||
    LanternBalloon() ||
    IronVein() ||
    Anvil() ||
    GolgehaneSahne() ||
    KaragozSahne() ||
    Gate() => _Tint.flame_,
    FireflySwarm() ||
    FireflyLure() ||
    MemoryShard() ||
    ExitPortal() => _Tint.firefly,
    _ => _Tint.none,
  };

  /// Düşük grafik: ara katman olmadan tek geçişte karanlık. Işık yalnızca
  /// oyuncunun çevresinden gelir.
  void _renderCheap(Canvas canvas, Rect rect) {
    final dark = shadowInk(game.level.def.theme)
        .withValues(alpha: darknessFor(game.level.def.theme));
    final p = game.player;
    if (p == null || !p.isMounted || p.isDead) {
      canvas.drawRect(rect, Paint()..color = dark);
      return;
    }
    for (final z in game.level.darkZones) {
      if (z.overlaps(rect)) {
        canvas.drawRect(
          z,
          Paint()
            ..color = shadowInk(game.level.def.theme).withValues(alpha: 0.45),
        );
      }
    }
    final (_, radius) = p.light;
    final c = p.lightVisual.toOffset();
    final r = radius * 1.4;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          r,
          [
            dark.withValues(alpha: 0),
            dark.withValues(alpha: dark.a * 0.5),
            dark,
          ],
          const [0, 0.45, 1],
        ),
    );
    _cheapSignals(canvas);
  }

  /// Düşük grafikte de oynanışı taşıyan ışıklar görünür kalır: Kandilci'nin
  /// konisi, gözcü ve fener huzmeleri, çıkış, ateşböcekleri, güneş huzmesi,
  /// kandil tablaları. Ara katman yerine karanlığın üstüne eklenen (plus)
  /// yumuşak parıltı: ucuz, ama ışığın nereye vurduğu okunur.
  void _cheapSignals(Canvas canvas) {
    void glow(Offset c, double r, Color color, double a) {
      if (a <= 0 || !_view.overlaps(Rect.fromCircle(center: c, radius: r))) {
        return;
      }
      _glow.shader = ui.Gradient.radial(c, r, [
        color.withValues(alpha: a),
        color.withValues(alpha: 0),
      ]);
      canvas.drawCircle(c, r, _glow);
    }

    void beam(Path path, Offset from, Offset to, Color color, double a) {
      if (!_view.overlaps(path.getBounds())) return;
      _glow.shader = ui.Gradient.linear(from, to, [
        color.withValues(alpha: a),
        color.withValues(alpha: 0),
      ]);
      canvas.drawPath(path, _glow);
    }

    const cold = Color(0xFFBFEFE8);
    for (final c in game.world.children) {
      switch (c) {
        case Guard g when !g.falling:
          final l = g.lanternWorld.toOffset();
          final range = g.beamRange;
          final f = g.beamFacing.toDouble();
          glow(l, 70, cold, 0.22);
          beam(
            Path()
              ..moveTo(l.dx, l.dy - 3)
              ..lineTo(l.dx + f * range, l.dy - range * 0.5 - 34)
              ..lineTo(l.dx + f * range, l.dy + range * 0.5 + 34)
              ..lineTo(l.dx, l.dy + 3)
              ..close(),
            l,
            l.translate(f * range, 0),
            cold,
            0.16 * g.beamLevel,
          );
        case Watcher w when w.dazzled <= 0:
          final o = w.lamp.toOffset();
          glow(o, 50, kWatch, 0.2);
          final path = w.beamPath();
          final b = path.getBounds();
          beam(path, o, b.center, kWatch, 0.14);
        case LanternBalloon b:
          final o = b.lanternAt.toOffset().translate(0, -10);
          glow(o, 50, kWarmLight, 0.2);
          const len = LanternBalloon.beamLength;
          beam(
            Path()
              ..moveTo(o.dx - 10, o.dy + 10)
              ..lineTo(o.dx + 10, o.dy + 10)
              ..lineTo(o.dx + 10 + len * 0.32, o.dy + len)
              ..lineTo(o.dx - 10 - len * 0.32, o.dy + len)
              ..close(),
            o,
            o.translate(0, len),
            kWarmLight,
            0.14,
          );
        case GreatLamp g:
          final o = g.position.toOffset();
          glow(o, 70, kWarmLight, 0.22);
          beam(
            g.beamPath().shift(o),
            o,
            o.translate(0, GreatLamp.reach * 0.6),
            kWarmLight,
            0.12,
          );
        case ExitPortal e:
          glow(
            (e.position + Vector2(kTile / 2, kTile)).toOffset(),
            150,
            kWarmLight,
            0.22,
          );
        case FireflyLure l:
          glow(
            l.position.toOffset(),
            110 * math.max(0.3, l.strength),
            kWarmLight,
            0.26 * l.strength,
          );
        case FireflySwarm f:
          glow(f.position.toOffset(), 50, kWarmLight, 0.16 * f.strength);
        case MemoryShard m:
          glow(m.position.toOffset(), 56, kWarmLight, 0.16);
        case FireVent v when v.burning:
          glow(
            v.position.toOffset().translate(0, -40),
            90,
            kWarmLight,
            0.2 * v.glow,
          );
        case CandleTray t:
          glow(
            (t.position + Vector2(kTile, -8)).toOffset(),
            56,
            kWarmLight,
            0.16,
          );
        case SunBeam b:
          for (final (a, z) in b.segments) {
            _glowLine
              ..color = kWarmLight.withValues(alpha: 0.12)
              ..strokeWidth = 40;
            canvas.drawLine(a, z, _glowLine);
          }
        case GiantPerde g:
          glow(g.glowCenter, g.glowRadius, kWarmLight, 0.18);
        case GolgehaneSahne s when s.lit:
          glow(s.lampAt, 120, kWarmLight, 0.16);
      }
    }
  }

  final _glow = Paint()..blendMode = BlendMode.plus;
  final _glowLine = Paint()
    ..blendMode = BlendMode.plus
    ..strokeCap = StrokeCap.round;
}

/// Işığın rengi ve titremesi.
enum _Tint {
  none(Color(0x00000000), 0, false),
  flame_(Color(0xFFFF9A48), 0.16, true),
  lantern(Color(0xFF9FE3DA), 0.10, false),
  watch(kWatch, 0.10, false),
  firefly(Color(0xFFFFD27A), 0.08, false);

  const _Tint(this.color, this.alpha, this.flame);
  final Color color;
  final double alpha;
  final bool flame;
}
