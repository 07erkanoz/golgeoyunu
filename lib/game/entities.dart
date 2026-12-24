import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'feedback.dart';
import 'shadow_decoy.dart';
import 'audio.dart';
import 'game_rng.dart';
import 'gizlilik.dart';
import 'golge_game.dart';
import 'levels.dart';
import 'legends.dart';
import 'level.dart';
import 'mechanics.dart';
import 'flame_art.dart';
import 'palette.dart';
import 'persist.dart';
import 'player.dart';
import 'rig.dart';
import 'shadow_art.dart';
import 'yetenekler.dart';
import 'kandilci_art.dart';
import '../settings.dart';

// ================================================================ Fenerci

enum GuardState { patrol, pause, alert, chase, investigate }

/// Elinde fenerle devriye gezen Kandilci.
///
/// Oyuncuyu ışık konisinde görünce hemen saldırmaz: önce şüphelenir ("?"),
/// durup bakar. Şüphe dolarsa "!" ile kovalar. Ses ve ateşböceği ışığı onu
/// o yöne çeker.
class Guard extends PositionComponent
    with HasGameReference<GolgeGame>, Persistent {
  Guard(Vector2 cell, {this.kapi})
    : _ev = cell.x + kTile / 2,
      super(
        position: Level.standOn(cell, gw, gh),
        size: Vector2(gw, gh),
        priority: 15,
      );

  static const double gw = 24;
  static const double gh = 50;
  static const double patrolSpeed = 45;
  static const double chaseSpeed = 130;
  static const double viewDistance = 240;

  /// Devriye, nöbet yerinden en çok bu kadar uzaklaşır: Kandilci bölüm
  /// boyu gezinmez, saklanma yerleriyle birlikte bir oda kurar.
  static const double tasma = 14.0 * kTile;
  final double _ev;

  /// Tasvir odasının nöbetçisi, kapısı açılsa da devriyede odadan çıkmaz.
  late final double _odaSol = level.def.gizlilik.agirKollar
      .where((k) => (k.$1 * kTile - _ev).abs() < 10 * kTile)
      .fold(-1e9, (_, k) => (k.$3 + 1) * kTile);

  /// Sırtında tutsak ışık taşıyorsa ışığın açtığı kapı.
  final IsikKapisi? kapi;
  late bool tutsakVar = kapi != null;

  /// Tutsak ışık kurtulunca parlar: odadaki Kandilcilerin gözü bu kadar süre
  /// kamaşır; oldukları yerde dururlar, görmez ve yakalamazlar. Sâye
  /// yanlarından geçip açılan kapıya gider.
  static const double saskinlik = 8;

  /// Işık taşıyan ağır yürür (kafes ağırdır) ve kafesin şıngırtısından ayak
  /// sesini duymaz: arkasından koşarak da yetişilir.
  static const double yukluHiz = 24;
  double get devriyeHizi => tutsakVar ? yukluHiz : patrolSpeed;

  void kamas([double sure = saskinlik]) {
    if (falling) return;
    _saskinT = sure;
    suspicion = 0;
    _lure = null;
    _setState(GuardState.pause);
  }

  double _saskinT = 0;
  bool get saskin => _saskinT > 0;

  /// Kısa arayla kaç kez ateşböceğine kandığı: ikincide çabuk toparlanır,
  /// sonrakilere bir süre hiç kanmaz.
  int _kanma = 0;
  double _kanmaT = 0;
  double _dalma = 0;
  static const double kanmaSuresi = 20;
  static const double ikinciDalma = 2.2;

  /// Artık ateşböceğine kanmıyor (testler ve ipucu için).
  bool get kanmaz => _kanma >= 2;

  /// Kandilci yolu bekçisi: soğuk köprü onun feneriyle yandığından ışığa
  /// her zaman dalar.
  late final bool _yolBekcisi = level.def.coldRuns.any(
    (k) => (k.$1 * kTile - _ev).abs() < 24 * kTile,
  );

  GuardState state = GuardState.patrol;
  int facing = -1;
  double suspicion = 0;
  double _t = 0;
  double _lost = 0;
  double _lastSeenX = 0;
  double? _investigateX;
  Lure? _lure;

  Level get level => game.level;

  @override
  String get persistKind => 'guard';

  /// Devriyedeki Kandilci baştan kurulur; suya düşen bir daha dönmez.
  @override
  Object? captureState() =>
      falling ? 'gone' : (kapi != null && !tutsakVar ? 'isiksiz' : null);

  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    if (!present || state == 'gone') return const [];
    if (state == 'isiksiz') tutsakVar = false;
    // Medusa'nın bakışıyla taşa dönmüş: yerinde heykel olarak durur.
    if (state is Map) {
      final s = numbers(state['stone'], 3);
      if (s != null) {
        return [
          StoneGuard(Vector2(s[0], s[1]), s[2] < 0 ? -1 : 1)
            ..persistId = persistId,
        ];
      }
    }
    return [this];
  }

  void _setState(GuardState s) {
    state = s;
    _t = 0;
  }

  /// Devriye Umay ağacına bundan çok yaklaşmaz: ağacın dibinden kalkan
  /// çocuk Kandilci'nin burnunun dibinde başlamasın.
  static const double treeGap = 4 * kTile;

  /// Bu Kandilci'nin zeminindeki Umay ağaçlarının yerleri (x).
  late final List<double> _trees = [
    for (final c in level.checkpointCells)
      if ((c.y + kTile - position.y - gh).abs() < 10) c.x + kTile / 2,
  ];

  @override
  void onMount() {
    super.onMount();
    // Nöbete yakındaki ağaca sırtı dönük başlar.
    double? near;
    for (final x in _trees) {
      final d = (x - center.x).abs();
      if (d < 12 * kTile && (near == null || d < (near - center.x).abs())) {
        near = x;
      }
    }
    if (near != null) facing = near < center.x ? 1 : -1;
    _drawnFacing = facing;
  }

  /// [dist] kadar yürürse bir ağacın payına mı girer.
  bool _towardTree(double dist) => _trees.any((x) {
    final d = x - center.x;
    return d * facing > 0 && d.abs() - dist < treeGap;
  });

  /// Oyuncu ne zamandır bekçinin önünde (üstünden atlayışta).
  double _frontT = 0;

  bool get _calmPatrol =>
      state == GuardState.patrol || state == GuardState.pause;

  bool get _calm =>
      state == GuardState.patrol ||
      state == GuardState.pause ||
      state == GuardState.investigate;

  /// Çöken tahtayla düşüyor: feneri suda söner, bir daha görünmez.
  bool falling = false;
  double _vy = 0;

  void fall() {
    if (falling) return;
    falling = true;
    _vy = -60;
    suspicion = 0;
    isigiBirak();
  }

  /// Tutsak ışık kurtulur ve kapısını açar: Sâye arkasından alınca ya da
  /// Kandilci düşünce, taş kesilince.
  void isigiBirak() {
    if (!tutsakVar) return;
    tutsakVar = false;
    final from = sirtIsigi;
    game.world.add(KurtulanIsik(from));
    GameAudio.instance.play('memory', volume: 0.7);
    kapi?.ac(from);
    if (!falling) game.kaliciYap(this);
  }

  /// Sırttaki kafesin dünyadaki yeri.
  Vector2 get sirtIsigi =>
      Vector2(position.x + gw / 2 - facing * 15, position.y + 22);

  /// Sâye tam arkasında ve Kandilci habersiz: ışık alınabilir. Saklandığı
  /// yerde beklemek yetmez; gölgeden çıkıp peşine düşmek gerekir.
  bool _arkasinda(Player p) {
    if (!tutsakVar || p.isDead || p.hidden) return false;
    if (state == GuardState.alert || state == GuardState.chase) return false;
    final geri = (center.x - p.center.x) * facing;
    return geri > 2 && geri < 56 && (p.center.y - center.y).abs() < 34;
  }

  void _updateFall(double dt) {
    _vy = math.min(_vy + 1100 * dt, 700);
    position.y += _vy * dt;
    final feet = position.y + gh;
    final ch = level.cellAt(center.x, feet);
    if (ch == 'w' || feet > level.pixelHeight + 60) {
      GameAudio.instance.play('splash');
      GameAudio.instance.play('fizzle', volume: 0.8);
      removeFromParent();
    }
  }

  // Bedenin çizimi için: yürünen yol, yumuşatılmış hız, gecikmeli fener,
  // palto eteği, eğilme ve dönüş.
  double _gaitDist = 0;
  double _illustratedPhase = 0;
  double _prevX = double.nan;
  double _speedS = 0;
  double _prevSpeed = 0;
  final _swingS = Spring(stiffness: 38, damping: 3.2);
  final _hemS = Spring(stiffness: 45, damping: 5);
  double _leanS = 0;
  double _turnT = 0;
  static const _turnLen = 0.26;

  /// Dönüş: kâğıt gibi incelip açılmaz. Beden ilk yarıda eski yönüne bakarak
  /// biraz daralır ve ağırlığını indirir, ortada yeni yöne geçer, sonra
  /// açılır. (genişlik, yükseklik) ölçeği; eksi genişlik eski yön.
  (double, double) get _turnScale {
    final left = _turnLeft;
    if (left <= 0) return (1, 1);
    final u = 1 - left / _turnLen;
    final mag = 0.82 + 0.18 * math.cos(math.pi * u).abs();
    final dip = 1 - 0.04 * math.sin(math.pi * u);
    return (u < 0.5 ? -mag : mag, dip);
  }

  /// Dönüşün kalan süresi. Yön bu karede değiştiyse dönüş şimdi başlamış
  /// sayılır: yoksa beden ve ışık bir kare yeni yöne atlayıp geri geliyordu.
  /// Dönüşün ortasında geri dönen kaldığı duruştan sürer.
  double get _turnLeft {
    if (facing == _drawnFacing) return _turnT;
    return _turnT > 0 ? _turnLen - _turnT : _turnLen;
  }

  int _drawnFacing = -1;
  double _life = 0;

  void _updateBody(double dt) {
    if (dt <= 0) return;
    if (_prevX.isNaN) _prevX = position.x;
    final speed = (position.x - _prevX) / dt * facing;
    _prevX = position.x;
    _speedS = approach(_speedS, speed.abs(), dt, 0.08);
    final accel = (speed - _prevSpeed) / dt;
    _prevSpeed = speed;
    if (facing != _drawnFacing) {
      // Döner: fener ve etek savrulur, beden bir an yan döner.
      _turnT = _turnLeft;
      _drawnFacing = facing;
      _swingS.kick(-28);
      _hemS.kick(-14);
    }
    _turnT = math.max(0, _turnT - dt);
    _life += dt;
    _updateBeam(dt);
    _probe = approach(
      _probe,
      state == GuardState.alert ||
              state == GuardState.pause ||
              (state == GuardState.investigate && !distracted) ||
              (_calm && suspicion > .22)
          ? 1
          : 0,
      dt,
      0.35,
    );
    final run = (_speedS / chaseSpeed).clamp(0.0, 1.0);
    // Fener asanın ucunda geride kalır, durunca öne sallanır.
    _swingS.update((-accel * 0.0016).clamp(-3.5, 3.5) - run * 1.2, dt);
    _hemS.update(run * 2.2 + (-accel * 0.001).clamp(-1.5, 1.5), dt);
    final chase = state == GuardState.chase;
    _leanS = approach(_leanS, chase ? 0.13 : (_calm ? 0 : 0.04), dt, 0.15);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _updateBody(dt);
    if (falling) {
      _updateFall(dt);
      return;
    }
    final p = game.player;
    if (p == null) return;
    if (_kanma > 0) {
      _kanmaT += dt;
      if (_kanmaT > kanmaSuresi) _kanma = 0;
    }
    if (distracted && _lure is FireflyLure) {
      _dalma += dt;
      // İkinci kez: ışığın oyun olduğunu çabuk anlar.
      if (_kanma >= 2 && _dalma > ikinciDalma) {
        _lure = null;
        _setState(GuardState.pause);
      }
    }
    if (_arkasinda(p)) {
      isigiBirak();
      for (final g in game.world.children.whereType<Guard>()) {
        if ((g.center.x - center.x).abs() < 28 * kTile &&
            (g.center.y - center.y).abs() < 3 * kTile) {
          g.kamas();
        }
      }
    }
    // Gölgesinden tutulmuş: kendi iradesi yok, [oynat] yürütür.
    if (tutuldu) {
      suspicion = 0;
      _frontT = 0;
      _t = 0;
      return;
    }
    if (saskin) {
      _saskinT -= dt;
      suspicion = 0;
      _frontT = 0;
      _t = 0;
      return;
    }
    // Ateşböceği ışığı her şeyden önce gelir: kovalarken bile dikkati dağılır.
    if (state != GuardState.alert && !distracted) _noticeLure();
    final sees = !game.cinematic && !distracted && _canSee(p);
    if (sees) _lastSeenX = p.center.x;

    // Şüphe: görünür kaldıkça dolar, gözden kaybolunca yavaşça söner.
    if (sees && suspicion == 0 && _calm) {
      GameAudio.instance.play('suspect', volume: 0.7, minGapMs: 1500);
    }
    if (sees) {
      final near = (p.center.x - center.x).abs() < 110;
      suspicion = math.min(
        1,
        suspicion + dt * (near ? 2.4 : 1.15) * game.fenerHosgorusu,
      );
    } else {
      suspicion = math.max(0, suspicion - dt * 0.55);
    }
    if (_calm && suspicion >= 1) {
      _setState(GuardState.alert);
      GameAudio.instance.play('alert', minGapMs: 1200);
      game.scare(0.3, sting: false);
    }

    // Şüphelenen Kandilci durur ve oyuncunun olduğu yere bakar.
    final staring = _calm && sees;
    if (staring) facing = _lastSeenX >= center.x ? 1 : -1;

    switch (state) {
      case GuardState.patrol:
        if (!staring) {
          if (!_walk(devriyeHizi * dt)) _setState(GuardState.pause);
        }
      case GuardState.pause:
        if (!staring && _t > (tutsakVar ? 2.6 : 1.4)) {
          facing = -facing;
          _setState(GuardState.patrol);
        }
      case GuardState.investigate:
        if (staring) break;
        final lure = _lure;
        final targetX = (lure != null && lure.isMounted)
            ? lure.position.x
            : _investigateX;
        if (targetX != null) {
          final dx = targetX - center.x;
          if (dx.abs() > 3) facing = dx > 0 ? 1 : -1;
          if (dx.abs() > (lure != null ? 40 : 12) &&
              _walk(math.min(patrolSpeed * 1.4 * dt, dx.abs()))) {
            _t = 0;
          } else if (lure == null || !lure.isMounted) {
            // Sesin geldiği yere vardı: bir süre bakınır.
            _investigateX = null;
            _t = 0;
          } else {
            _t = 0;
          }
        } else if (_t > 2.2) {
          _lure = null;
          _setState(GuardState.pause);
        } else {
          // Etrafa bakınır.
          if ((_t * 1.2).floor().isOdd != (facing > 0)) facing = -facing;
        }
      case GuardState.alert:
        facing = _lastSeenX >= center.x ? 1 : -1;
        if (_t > 0.4) {
          _lost = 0;
          _setState(GuardState.chase);
        }
      case GuardState.chase:
        if (p.isDead) {
          suspicion = 0;
          _setState(GuardState.pause);
          break;
        }
        // Gördüğü son yere koşar; saklanan oyuncunun yerini bilemez.
        final dx = _lastSeenX - center.x;
        if (dx.abs() > 4) facing = dx > 0 ? 1 : -1;
        if (dx.abs() > 6) {
          _walk(math.min(chaseSpeed * dt, dx.abs()));
        }
        _lost = sees ? 0 : _lost + dt;
        if (_lost > 1.6) {
          suspicion = 0.5;
          _investigateX = _lastSeenX;
          _setState(GuardState.investigate);
        }
    }

    // Saklanan oyuncunun önünden geçip gider; yalnızca onu az önce görmüşse
    // ya da oyuncu açıktaysa yakalar.
    final justSaw = state == GuardState.chase && _lost < 0.4;
    // Üstünden atlayıp geçmek yalnız habersiz bekçide işler: ona dönük ya da
    // şüphelenmiş Kandilci feneri ve asasıyla yukarıyı da yoklar (zıplayışın
    // tepesine dek uzanır). Arkasından, habersizken atlanabilir.
    // "Önünde": bekçinin gövdesinin önünde (tam üstünden geçen önde sayılmaz).
    final front = (p.center.x - center.x) * facing > gw / 2 + 6;
    // Önüne yeni inen hemen fark edilmez; bir an önünde kalan edilir.
    _frontT = front ? _frontT + dt : 0;
    final aware = !_calmPatrol || suspicion > 0.25 || _frontT > 0.2;
    final reach = toRect().deflate(4);
    final catchZone = aware
        ? Rect.fromLTRB(
            reach.left - 6,
            reach.top - 50,
            reach.right + 6,
            reach.bottom,
          )
        : reach;
    if (!p.isDead &&
        !distracted &&
        !p.yuvarlaniyor &&
        !p.sheltered &&
        (!p.hidden || justSaw) &&
        p.toRect().deflate(2).overlaps(catchZone)) {
      p.die(cause: DeathCause.light);
      suspicion = 0;
      _setState(GuardState.pause);
    }
  }

  /// Sâye'nin gölgesi onun gölgesine girdi (player.dart).
  bool tutuldu = false;
  static const double tasvirHizi = 95;

  /// Gölge buradan girebilir mi: hangi yandan olursa olsun dibine gelince.
  /// Önden pay daha uzundur; gölge fenere varıp dağılmadan içine girer.
  bool gireBilir(double x, double y) {
    if (falling || saskin || tutuldu) return false;
    if (state == GuardState.alert || state == GuardState.chase) return false;
    if ((position.y + gh - y).abs() > 20) return false;
    final geri = (center.x - x) * facing;
    return geri > -104 && geri < 66;
  }

  void tut() {
    tutuldu = true;
    suspicion = 0;
    _lure = null;
    _investigateX = null;
    // Devriye değil: ağaç payı, nöbet yeri ve çürük tahta onu durdurmaz.
    _setState(GuardState.investigate);
    game.world.add(TasvirIpi(this));
  }

  void birak() {
    if (!tutuldu) return;
    tutuldu = false;
    kamas();
  }

  /// Oyuncunun yürüttüğü tasvir.
  void oynat(double dt, int dir) {
    if (dir == 0 || falling) return;
    facing = dir;
    _walk(tasvirHizi * dt);
  }

  /// Oyuncunun çıkardığı sesler: yakındaysa Kandilci o yöne gider.
  void hear(Vector2 from, double radius) {
    if (!_calm || saskin || tutuldu || tutsakVar) return;
    // Tipide kar bütün sesleri yutar.
    if (game.blizzard > 0.5) return;
    final d = from - center;
    if (d.x.abs() > radius || d.y.abs() > 220) return;
    _lure = null;
    _investigateX = from.x;
    suspicion = math.max(suspicion, 0.35);
    _setState(GuardState.investigate);
  }

  /// Bir ateşböceğinin ışığına dalmış: bu sırada çocuğu görmez, ona değse
  /// bile yakalamaz; yanından geçilir.
  bool get distracted =>
      state == GuardState.investigate &&
      _lure != null &&
      _lure!.isMounted &&
      _lure!.glowing;

  /// Gönderilen gölgeye dalmış (ona bakıyor): feneri gölgeyi silmez.
  bool get staringAtShadow =>
      state == GuardState.investigate && _lure is ShadowDecoy;

  void _noticeLure() {
    final range = state == GuardState.chase ? 260.0 : 380.0;
    for (final lure in game.world.children.whereType<FireflyLure>()) {
      if (!lure.glowing || kanmaz) continue;
      final d = lure.position - center;
      if (d.length > range || d.y.abs() > 160) continue;
      // Duvarın, kayanın ardındaki ışık görülmez.
      if (!level.lineOfSight(_lantern, lure.position)) continue;
      _lure = lure;
      if (!_yolBekcisi) _kanma++;
      _kanmaT = 0;
      _dalma = 0;
      _investigateX = null;
      suspicion = 0;
      _setState(GuardState.investigate);
      // Kandilci ışığı fark etti: feneriyle ona bakar (kısa bir bakış çizgisi).
      game.world.add(GazeLine(_lantern.clone(), lure));
      return;
    }
    // Gönderilen gölge: yalnız fenerin baktığı yerde görülür.
    for (final d in game.world.children.whereType<ShadowDecoy>()) {
      if (!d.glowing || identical(_lure, d)) continue;
      final dx = d.position.x - center.x;
      final dy = d.position.y - _lantern.y;
      if (dx * facing < 0) continue;
      if (dx.abs() > viewDistance * 1.15) continue;
      if (dy.abs() > dx.abs() * 0.5 + 60) continue;
      if (!level.lineOfSight(_lantern, d.position)) continue;
      _lure = d;
      _investigateX = null;
      suspicion = 0;
      _setState(GuardState.investigate);
      game.world.add(GazeLine(_lantern.clone(), d));
      d.noticed(this);
      return;
    }
  }

  /// Yürüyebildiyse true; duvar ya da uçurum varsa false.
  bool _walk(double dist) {
    if (_calmPatrol && _towardTree(dist)) return false;
    if (_calmPatrol) {
      final uzak = center.x - _ev;
      if (uzak * facing > 0 && uzak.abs() + dist > tasma) return false;
      if (facing < 0 && position.x - dist < _odaSol) return false;
    }
    final front = facing > 0 ? position.x + gw + dist : position.x - dist;
    final c = (front / kTile).floor();
    final r0 = ((position.y + 1) / kTile).floor();
    final r1 = ((position.y + gh - 1) / kTile).floor();
    for (var r = r0; r <= r1; r++) {
      if (level.solid(c, r)) return false;
    }
    // Sandıklar, sürgü taşları ve kapalı kapılar geçişi keser. Kapı
    // parmaklıklıdır: ardındaki görülür ama geçilmez (oyuncu için de öyle).
    final ahead = Rect.fromLTWH(
      facing > 0 ? position.x + gw : position.x - dist,
      position.y + 4,
      dist,
      gh - 8,
    );
    if (game.world.children.whereType<Crate>().any(
          (k) => k.toRect().overlaps(ahead),
        ) ||
        game.closedGateAt(ahead)) {
      return false;
    }
    // Şafakta güneşe adım atmaz (gölgede kalır).
    final dawn = game.dawn;
    if (dawn != null && dawn.sunlit(front)) return false;
    final below = level.cell(c, ((position.y + gh + 1) / kTile).floor());
    // Çürük tahtaya devriyede basmaz; bir şeyin peşine düşünce basar.
    final rotten = below == 'u' && !_calmPatrol;
    if (below != '#' && below != '=' && !rotten) return false;
    position.x += facing * dist;
    _gaitDist += dist;
    if (KandilciArt.ready) {
      _illustratedPhase =
          (_illustratedPhase + dist / illustratedGuardStride(_run)) % 1;
    }
    return true;
  }

  Vector2 get lanternWorld => _lantern;
  double get coneRange =>
      state == GuardState.chase ? viewDistance * 1.4 : viewDistance;

  /// Asanın ucunda sallanan fener: ışık ve görüş, çizilen fenerin tam
  /// yerinden çıkar.
  Vector2 get _lantern {
    final l = _lanternLocal;
    return Vector2(
      position.x + gw / 2 + facing * (l.dx - gw / 2),
      position.y + l.dy,
    );
  }

  /// Fenerin yeri (yöne çevrilmiş yerel çizimde, ayaklar (gw/2, gh)):
  /// çizilen bedenin pozundan, asanın kancasında sallanarak.
  Offset get _lanternLocal {
    final a = guardLampArt(
      _phase,
      _amt,
      _run,
      _leanS,
      _lampAngle,
      staffAngle: _staffAngle,
      illustrated: ShadowArt.ready,
    );
    final (sx, sy) = ShadowArt.ready ? _turnScale : (1.0, 1.0);
    return Offset(
      gw / 2 + (a.dx - guardArtFeet.dx) * guardArtScale * sx,
      gh + (a.dy - guardArtFeet.dy) * guardArtScale * sy,
    );
  }

  double get _run => (_speedS / chaseSpeed).clamp(0.0, 1.0);
  double get _amt => (_speedS / patrolSpeed).clamp(0.0, 1.0);
  double get _phase => KandilciArt.ready
      ? _illustratedPhase
      : (_gaitDist / (25 + 21 * _run)) % 1.0;

  double get _lanternSway => _swingS.value + math.sin(_life * 1.9 + 1) * 0.6;

  /// Durunca fenerini kaldırıp karanlığı yoklar (yalnız çizim; görüş aynı).
  double _probe = 0;
  double get _staffAngle => -_probe * (0.14 + 0.065 * math.sin(_life * 2.1));
  double get _lampAngle =>
      -_lanternSway / 9.5 -
      _staffAngle * 0.70 +
      _probe * 0.07 * math.sin(_life * 2.1 - 0.48);

  // Işığın görünüşü: görüş kuralı ([coneRange], [facing]) bir anda değişir,
  // çizilen ışık ona yumuşakça varır.
  double _beamRange = viewDistance;
  double _doubtS = 0, _alertS = 0, _lureS = 0;

  /// Çizilen huzmenin menzili.
  double get beamRange => _beamRange;

  /// Çizilen huzmenin yönü: beden dönüşün ortasında yeni yöne geçer, ışık
  /// da onunla.
  int get beamFacing => _turnScale.$1 < 0 ? -facing : facing;

  /// Dönerken ışık kısılıp yeni yönde açılır (0-1).
  double get beamLevel {
    final left = _turnLeft;
    if (left <= 0) return 1;
    final u = 1 - left / _turnLen;
    return math.cos(math.pi * u).abs();
  }

  void _updateBeam(double dt) {
    final alert = state == GuardState.alert || state == GuardState.chase;
    final doubt = state == GuardState.investigate ? 0.6 : suspicion;
    _beamRange = approach(_beamRange, coneRange, dt, 0.16);
    _alertS = approach(_alertS, alert ? 1 : 0, dt, alert ? 0.09 : 0.3);
    _doubtS = approach(_doubtS, doubt, dt, 0.12);
    _lureS = approach(_lureS, distracted || saskin || tutuldu ? 1 : 0, dt, 0.2);
  }

  /// Kayada kesilmiş huzme katmanları ([SoftEdge.widths] sırasıyla, dünya
  /// koordinatı). Fenerin tam yerinden kurulur; yuvarlanınca huzme fenerin
  /// ardından basamak basamak geliyordu. Karanlık katmanı ve fenerin kendisi
  /// aynı karede bir kez kurulmuş şekli kullanır.
  List<Path> get litBeams {
    final l = _lantern.toOffset();
    final key = (l, beamFacing, _beamRange, SoftEdge.widths.length);
    if (key != _beamsKey) {
      _beamsKey = key;
      final spread = _beamRange * 0.5 + 34;
      _beams = level.lanternBeams(l, beamFacing, _beamRange, [
        for (final k in SoftEdge.widths) spread * k,
      ]);
    }
    return _beams;
  }

  List<Path> _beams = const [];
  Object? _beamsKey;

  /// Fenerin ve huzmesinin bütün çizim alanı (dünya): ekran dışındaysa
  /// Kandilci de ışığı da çizilmez (yürüyüşü ve görüşü sürer).
  Rect get drawnArea => Rect.fromCircle(
    center: _lantern.toOffset(),
    radius: math.max(coneRange, _beamRange) * 1.15,
  ).expandToInclude(toRect().inflate(24));

  bool _canSee(Player p) {
    if (p.isDead || p.hidden || p.sheltered) return false;
    // Şafakta güneşte duranı göremez: gözü kamaşır.
    if (game.dawn?.sunlit(p.center.x) ?? false) return false;
    final eye = _lantern;
    final target = p.center;
    final dx = target.x - eye.x;
    final dy = target.y - eye.y;
    var range = state == GuardState.chase ? viewDistance * 1.4 : viewDistance;
    // Çömelip kavanozunu örten ya da parmak ucunda yürüyen çocuk zor seçilir.
    if (state != GuardState.chase) {
      if (p.crouching) {
        range *= 0.5;
      } else if (p.sneaking) {
        range *= 0.7;
      }
    }
    // Yuvarlanan alçaktadır, kavanozu örtülüdür: ancak dibindeyken görülür.
    if (p.yuvarlaniyor) range *= 0.3;
    // Tipide fener ışığı karda boğulur.
    range *= 1 - 0.55 * game.blizzard;
    if (dx * facing < -8) return false;
    if (dx.abs() > range) return false;
    if (dy.abs() > dx.abs() * 0.5 + 34) return false;
    // Otların içinde ama hareket ediyorsa: sadece yakından fark edilir.
    if (p.inShadow && dx.abs() > range * 0.45) return false;
    return level.lineOfSight(eye, target);
  }

  static final _ink = Paint()..color = kInk;
  static final _stroke = Paint()
    ..color = kInk
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  /// Sırtta taşınan kafes ve içinde çırpınan ışık (sağa bakan yerel çizim).
  void _sirtKafesi(Canvas canvas) {
    final at = Offset(
      gw / 2 - 15,
      22 + math.sin(_life * 3.1) * 1.2 * (0.4 + _amt),
    );
    glowDot(
      canvas,
      at + Offset(math.sin(_life * 4.3) * 1.6, math.cos(_life * 5.1) * 1.8),
      22,
      const Color(0xFFFFC46B),
      0.75 + 0.2 * math.sin(_life * 6),
    );
    final tel = Paint()
      ..color = kInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final kafes = Rect.fromCenter(center: at, width: 15, height: 19);
    canvas
      ..drawCircle(at, 2.8, Paint()..color = const Color(0xFFFFF2C8))
      ..drawOval(kafes, tel)
      ..drawLine(at.translate(-3, -9), at.translate(-3, 9), tel)
      ..drawLine(at.translate(3, -9), at.translate(3, 9), tel)
      ..drawLine(at.translate(0, -9), Offset(gw / 2 - 2, 9), tel);
  }

  @override
  void render(Canvas canvas) {
    if (!game.camera.visibleWorldRect.overlaps(drawnArea)) return;
    final alert = state == GuardState.alert || state == GuardState.chase;
    canvas.save();
    if (facing < 0) {
      canvas.translate(gw, 0);
      canvas.scale(-1, 1);
    }
    final lantern = _lanternLocal;
    if (tutsakVar) _sirtKafesi(canvas);

    // Fener konuşur: şüphe arttıkça ışık beyazlaşır ve sertleşir; görünce
    // güçlenir. ("?" ve "!" işaretleri yok.)
    // Alarmda ışık çakmaz: güçlü yanar, hafifçe soluk alır.
    final doubt = _doubtS;
    final flicker = 1 - _alertS * (0.05 + 0.05 * math.sin(_life * 8.5));
    // Görsel deneme: tehlike ışığı daha doygun nane-camgöbeği, koni net.
    final toon = Cartoon.on && game.level.def.theme == LevelTheme.cistern;
    final beam = Color.lerp(
      toon ? Cartoon.danger : kCold,
      const Color(0xFFF2FFFC),
      lerpDouble(doubt * (toon ? 0.35 : 0.6), 0.8, _alertS)!,
    )!;
    final beamAlpha =
        lerpDouble(
          lerpDouble(0.14 + doubt * 0.16, 0.07, _lureS)!,
          0.42,
          _alertS,
        )! *
        flicker *
        beamLevel *
        (toon ? Cartoon.beam : 1);

    // Işık konisi: kayada kesilir; ucu düz bir çizgi değil, uzaklıkla
    // söner; kenarları yumuşak. Dünya koordinatında çizilir.
    {
      canvas.save();
      if (facing < 0) {
        canvas.scale(-1, 1);
        canvas.translate(-gw, 0);
      }
      canvas.translate(-position.x, -position.y);
      final range = _beamRange;
      final l = _lantern.toOffset();
      final beams = litBeams;
      // Tehlikeli ışık yalnız rengiyle değil desenle de seçilir: fenerden
      // dışa akan tarama halkaları (sıcak, güvenli ışıkta yok). Kırpma
      // kenar yumuşatmasız: ince halkalarda fark edilmez, telefonda ucuz.
      canvas.save();
      canvas.clipPath(beams.first, doAntiAlias: false);
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      for (var i = 0; i < 3; i++) {
        final k = (_life * 0.55 + i / 3) % 1.0;
        ring.color = beam.withValues(
          alpha: (beamAlpha * 1.4 * (1 - k) * math.min(1, k * 6)).clamp(
            0.0,
            1.0,
          ),
        );
        canvas.drawCircle(l, range * k, ring);
      }
      canvas.restore();
      SoftEdge.paths(
        canvas,
        beams,
        antiAlias: false,
        Paint()
          ..shader = ui.Gradient.radial(
            l,
            range * 1.12,
            [
              beam.withValues(alpha: beamAlpha),
              beam.withValues(alpha: beamAlpha * 0.5),
              beam.withValues(alpha: 0),
            ],
            const [0, 0.45, 1],
          ),
      );
      canvas.restore();
    }
    final halo = 30 + doubt * 14 + 22 * _alertS;
    canvas.drawCircle(
      lantern,
      halo,
      Paint()
        ..shader = ui.Gradient.radial(lantern, halo, [
          beam.withValues(alpha: 0.55 * flicker * beamLevel),
          beam.withValues(alpha: 0),
        ]),
    );

    if (ShadowArt.ready) {
      // Paketteki bekçi: karanlık siluet, kandil ışığıyla çizilen kenar.
      final (sx, sy) = _turnScale;
      canvas.save();
      canvas.translate(gw / 2, gh);
      canvas.scale(sx, sy);
      canvas.translate(-gw / 2, -gh);
      drawShadowGuard(
        canvas,
        feet: const Offset(gw / 2, gh),
        phase: _phase,
        weight: _amt,
        run: _run,
        lean: _leanS,
        lampAngle: _lampAngle,
        staffAngle: _staffAngle,
        flameTime: _life,
        doubt: doubt,
        ink: toon ? Cartoon.char : kInk,
        rim: beam.withValues(alpha: (toon ? 0.6 : 0.35) + 0.25 * doubt),
        eye: beam.withValues(
          alpha: alert
              ? flicker
              : (distracted || saskin ? 0.35 : 0.6 + doubt * 0.4),
        ),
        lampGlass: beam.withValues(alpha: 0.95 * flicker),
        konsept:
            (toon ||
                (Cartoon.on &&
                    (game.level.def.theme == LevelTheme.konya ||
                        game.level.def.theme == LevelTheme.underworld))) &&
            Konsept.on &&
            !Settings.lowGraphics,
        // Konya'da arkadan vuran ışık ay: soğuk mavi.
        konseptBack: switch (game.level.def.theme) {
          LevelTheme.konya => const Color(0xFF9AB4E8),
          // Erlik'te ışık ırmaktan: soğuk mor-mavi.
          LevelTheme.underworld => const Color(0xFF8A8AE8),
          _ => const Color(0xFFFFA65A),
        },
      );
      canvas.restore();
      canvas.restore();
      return;
    }
    // Dönerken beden bir an yan döner (ince görünür), sonra yeni yöne açılır.
    // Asa ve fener yerinde kalır (ışık oradan çıkar).
    final (tx, ty) = _turnScale;
    final squash = tx.abs();
    canvas.save();
    canvas.translate(gw / 2, gh);
    canvas.scale(tx, ty);
    canvas.translate(-gw / 2, -gh);

    // Bacaklar: adımlar yürünen yola bağlı; basan ayak yerde durur, kalkan
    // ayak paltonun altından öne savrulur. Kovalarken adım uzar, beden
    // öne eğilir.
    final run = (_speedS / chaseSpeed).clamp(0.0, 1.0);
    final amt = (_speedS / patrolSpeed).clamp(0.0, 1.0);
    final cycleLen = 25 + 21 * run;
    final strideH = (7 + 1.2 * run) * amt;
    final stance = amt < 0.05 ? 0.5 : (2 * strideH / cycleLen).clamp(0.3, 0.72);
    final ph = (_gaitDist / cycleLen) % 1.0;
    const footX = 11.5;
    Offset footAt(double p) {
      p %= 1;
      if (p < stance) {
        final t = p / stance;
        return Offset(footX + strideH - 2 * strideH * t, gh);
      }
      final t = (p - stance) / (1 - stance);
      final e = 0.5 - math.cos(t * math.pi) / 2;
      return Offset(
        footX - strideH + 2 * strideH * e,
        gh - math.sin(t * math.pi) * (2.5 + 3.5 * run) * amt,
      );
    }

    var f1 = footAt(ph);
    var f2 = footAt(ph + 0.5);
    if (amt < 0.05) {
      f1 = const Offset(footX + 3, gh);
      f2 = const Offset(footX - 3, gh);
    }
    double load(double p) {
      p %= 1;
      return p < stance ? math.sin(p / stance * math.pi) : 0;
    }

    // Ağır adım: basan ayağın üstünde gövde hafifçe çöker.
    var hipY = 34 + math.max(load(ph), load(ph + 0.5)) * (0.8 + run) * amt;
    for (final f in [f1, f2]) {
      if (f.dy >= gh - 0.5) hipY = lowerToReach(footX, hipY, f, 17.6);
    }
    final hip = Offset(footX, hipY);
    final farInk = Paint()..color = const Color(0xFF241A1C);
    void leg(Offset target, Paint paint) {
      final (knee, foot) = solveLimb(hip, target, 9, 9);
      _stroke
        ..color = paint.color
        ..strokeWidth = 3.4;
      canvas.drawLine(hip, knee, _stroke);
      _stroke.strokeWidth = 2.8;
      canvas.drawLine(knee, foot, _stroke);
      canvas.drawOval(
        Rect.fromCenter(center: foot.translate(1.6, -1), width: 6.4, height: 3),
        paint,
      );
      _stroke.color = kInk;
    }

    leg(f2, farInk);
    leg(f1, _ink);

    // Üst beden kalçadan öne eğilir (kovalarken); kalça adımla iner.
    final sink = hipY - 34;
    canvas.save();
    canvas.translate(footX, 34 + sink);
    canvas.rotate(_leanS);
    canvas.translate(-footX, -34);

    // Kambur sırtlı, etekleri yırtık uzun palto; etek uçları farklı
    // gecikmeyle savrulur.
    final hem = _hemS.value;
    double tail(int i) =>
        -hem * (0.5 + i * 0.25) + math.sin(ph * 4 * math.pi + i) * 0.5 * amt;
    canvas.drawPath(
      Path()
        ..moveTo(6, 17)
        ..quadraticBezierTo(-1, 20, 1.5, 31)
        ..lineTo(0.5 + tail(3), 44)
        ..lineTo(4, 41)
        ..lineTo(7 + tail(2), 45)
        ..lineTo(10, 41)
        ..lineTo(13 + tail(1), 45)
        ..lineTo(16, 41)
        ..lineTo(19 + tail(0), 45)
        ..lineTo(22, 42)
        ..lineTo(21, 27)
        ..quadraticBezierTo(22, 18, 16, 15)
        ..close(),
      _ink,
    );
    // Kemer ve sallanan anahtarlar.
    canvas.drawRect(
      const Rect.fromLTWH(2, 29, 19, 2),
      Paint()..color = const Color(0xFF1C1418),
    );
    final keys = Paint()..color = const Color(0xFF4A4A52);
    final jingle = math.sin(ph * 4 * math.pi) * amt - hem * 0.3;
    canvas.drawCircle(Offset(6 + jingle * 0.6, 33), 1.3, keys);
    canvas.drawCircle(Offset(8 + jingle * 0.4, 34.2), 1.1, keys);

    // Sivri, arkaya bükülen başlık; yüzün karanlığında iki soğuk göz.
    // Şüphelenince önce baş kalkar ve öne uzanır (bakar), beden sonra gelir.
    canvas.save();
    const neck = Offset(12, 17);
    canvas.translate(neck.dx, neck.dy);
    canvas.rotate(-0.22 * doubt - (alert ? 0.12 : 0));
    canvas.translate(-neck.dx + doubt * 1.2, -neck.dy);
    canvas.drawPath(
      Path()
        ..moveTo(8, 18)
        ..quadraticBezierTo(5, 7, -1, -4)
        ..quadraticBezierTo(11, -1, 18, 6)
        ..quadraticBezierTo(22, 12, 17, 17)
        ..close(),
      _ink,
    );
    final eye = Paint()
      ..color = beam.withValues(
        alpha: alert
            ? flicker
            : (distracted || saskin ? 0.35 : 0.6 + doubt * 0.4),
      );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(15.4, 9.6), width: 2.6, height: 1.2),
      eye,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(18.2, 10), width: 2.2, height: 1.1),
      eye,
    );
    canvas.restore();
    // Eğik gövdede omzun yeri (asayı tutan el sabit kalır).
    const shoulder = Offset(15, 19);
    canvas.restore();
    canvas.restore();
    final c = math.cos(_leanS), s = math.sin(_leanS);
    final sx = footX + (shoulder.dx - footX) * c - (shoulder.dy - 34) * s;
    final sh = Offset(
      gw / 2 + (sx - gw / 2) * squash,
      34 + sink + (shoulder.dx - footX) * s + (shoulder.dy - 34) * c,
    );

    // Asa: ucundaki kancada fener sallanır.
    _stroke.strokeWidth = 1.8;
    canvas.drawLine(const Offset(17, 46), const Offset(29, 2), _stroke);
    canvas.drawArc(
      const Rect.fromLTWH(28, 1, 5, 5),
      math.pi,
      math.pi * 0.9,
      false,
      _stroke..strokeWidth = 1.4,
    );
    // Kol: omuzdan dirseğe, elden asaya.
    const hand = Offset(23.5, 25);
    final (elbow, _) = solveLimb(sh, hand, 5.6, 5.6, bend: -1);
    _stroke.strokeWidth = 3.2;
    canvas.drawLine(sh, elbow, _stroke);
    _stroke.strokeWidth = 2.6;
    canvas.drawLine(elbow, hand, _stroke);
    canvas.drawCircle(hand, 2, _ink);
    canvas.drawLine(
      const Offset(32.5, 4),
      lantern.translate(0, -5),
      _stroke..strokeWidth = 1,
    );
    canvas.drawPath(
      Path()
        ..moveTo(lantern.dx - 4, lantern.dy - 4)
        ..lineTo(lantern.dx, lantern.dy - 7)
        ..lineTo(lantern.dx + 4, lantern.dy - 4)
        ..close(),
      _ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: lantern, width: 7, height: 9),
        const Radius.circular(2),
      ),
      Paint()..color = beam.withValues(alpha: 0.95 * flicker),
    );
    canvas.drawLine(
      lantern.translate(0, -4.5),
      lantern.translate(0, 4.5),
      _stroke..strokeWidth = 0.8,
    );
    canvas.restore();
  }
}

// ================================================================= Hüdhüd

/// Sâye'ye yol gösteren Hüdhüd (Attar'ın Mantıku't-Tayr'ındaki rehber kuş):
/// soluk tüyler, yelpaze tepelik, ince uzun gaga. Bölümdeki konaklarını sırayla dolaşır: bir
/// konakta oturup çocuğu bekler, yaklaşınca dönüp ona bakar ve bir sonraki
/// önemli yere (zincir, sandık, kol…) sakince uçar. Son konaktan sonra ışık
/// kapısına girip kaybolur.
class Bird extends PositionComponent with HasGameReference<GolgeGame> {
  Bird(this.stops, this.exit, {int start = 0})
    : _index = start,
      super(position: stops[start].clone(), priority: 18);

  static const double scaleArt = 0.7;
  static const double speed = 95;

  /// Konakların "ayak" noktaları, ilerleme sırasına göre.
  final List<Vector2> stops;
  final Vector2 exit;
  int _index;
  bool _flying = false;
  bool _leaving = false;
  final _from = Vector2.zero();
  final _to = Vector2.zero();
  double _flyT = 0;
  double _flyDur = 1;
  double _t = GameRng.nextDouble() * 5;
  double _alpha = 1;
  int _look = 1;

  /// Oyuncunun yeniden doğduğu yere göre ilk konağı seçer.
  static int startFor(
    List<Vector2> stops,
    Vector2 player,
    double Function(Vector2) progress,
  ) {
    final p = progress(player);
    for (var i = 0; i < stops.length; i++) {
      if (progress(stops[i]) >= p - 10) return i;
    }
    return stops.length - 1;
  }

  void _flyTo(Vector2 target) {
    _from.setFrom(position);
    _to.setFrom(target);
    _flyT = 0;
    _flyDur = ((target - position).length / speed).clamp(0.8, 4.5);
    _flying = true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final p = game.player;
    if (_flying) {
      _flyT += dt;
      final k = (_flyT / _flyDur).clamp(0.0, 1.0);
      final eased = k * k * (3 - 2 * k);
      final d = _to - _from;
      final arc = math.min(70.0, d.length * 0.3);
      position
        ..setFrom(_from + d * eased)
        ..y -= math.sin(k * math.pi) * arc;
      _look = d.x >= 0 ? 1 : -1;
      if (k >= 1) {
        _flying = false;
        if (_leaving) _alpha = 0.999;
      }
      return;
    }
    if (_leaving) {
      _alpha -= dt * 1.2;
      if (_alpha <= 0) removeFromParent();
      return;
    }
    if (p == null || p.isDead) return;
    // Konakta: çocuğa bakar, o yaklaşınca ya da geçince bir sonrakine uçar.
    _look = p.center.x >= position.x ? 1 : -1;
    final near = (p.center - position).length < 120;
    final passed =
        game.level.progressOf(p.center) > game.level.progressOf(position) + 24;
    if (near || passed) {
      if (_index + 1 < stops.length) {
        _index++;
        _flyTo(stops[_index]);
      } else {
        _leaving = true;
        _flyTo(exit);
      }
    }
  }

  /// Suyun içinde Hüdhüd kendi hava kabarcığında gider.
  void _bubble(Canvas canvas, double a) {
    final r = Rect.fromCenter(
      center: const Offset(0, -9),
      width: 45 + 1.6 * math.sin(_t * 2.3),
      height: 45 - 1.6 * math.sin(_t * 2.3),
    );
    canvas.drawOval(
      r,
      Paint()
        ..shader = Gradient.radial(
          r.center,
          23,
          [
            const Color(0xFFE6FFFA).withValues(alpha: 0.05 * a),
            const Color(0xFFE6FFFA).withValues(alpha: 0.10 * a),
            const Color(0xFFE6FFFA).withValues(alpha: 0.34 * a),
          ],
          const [0, 0.72, 1],
        ),
    );
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1
      ..color = const Color(0xFFE6FFFA).withValues(alpha: 0.55 * a);
    canvas.drawOval(r, edge);
    canvas.drawArc(r.deflate(4.5), -2.5, 0.8, false, edge..strokeWidth = 2.4);
  }

  @override
  void render(Canvas canvas) {
    final a = _alpha.clamp(0.0, 1.0);
    final pale = Paint()..color = _pale.withValues(alpha: a);
    final band = Paint()..color = _band.withValues(alpha: a);
    canvas.save();
    canvas.scale(scaleArt);
    glowDot(canvas, const Offset(0, -8), 24, kLight, 0.26 * a);
    if (game.level.seaTop != null &&
        game.level.inWater(position.x, position.y - 6)) {
      _bubble(canvas, a);
    }
    if (_look < 0) canvas.scale(-1, 1);
    final bob = _flying ? 0.0 : math.sin(_t * 2) * 0.6;
    canvas.translate(0, bob);

    // Kuyruk: uzun, ucunda koyu bir bant.
    canvas.drawPath(
      Path()
        ..moveTo(-5, -8)
        ..lineTo(-14, -6)
        ..lineTo(-13, -3)
        ..lineTo(-5, -5)
        ..close(),
      pale,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-11.5, -6.4)
        ..lineTo(-14, -6)
        ..lineTo(-13, -3)
        ..lineTo(-11, -3.6)
        ..close(),
      band,
    );
    // Gövde.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -6.5), width: 13, height: 8),
      pale,
    );

    // Baş: hafifçe eğilir; tepelik konakta yelpaze gibi açılıp kapanır.
    final nod = _flying ? 0.0 : math.max(0.0, math.sin(_t * 1.3)) * 1.4;
    final head = Offset(5.5, -10.5 + nod);
    final open = _flying
        ? 0.15
        : (0.35 + 0.65 * math.max(0.0, math.sin(_t * 0.7 + 1))).clamp(0.0, 1.0);
    for (var i = 0; i < 5; i++) {
      // Arkaya yatık (kapalı) ile dikilmiş (açık) arasında.
      final rest = math.pi * (1.05 + i * 0.04);
      final up = math.pi * (1.15 + i * 0.13);
      final ang = rest + (up - rest) * open;
      final len = 5.5 + (i == 2 ? 1.2 : 0) + open * 1.5;
      final tip = head + Offset(math.cos(ang), math.sin(ang)) * len;
      final side = Offset(-math.sin(ang), math.cos(ang)) * 0.9;
      canvas.drawPath(
        Path()
          ..moveTo(head.dx + side.dx, head.dy + side.dy - 1)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(head.dx - side.dx, head.dy - side.dy - 1)
          ..close(),
        pale,
      );
      canvas.drawCircle(tip, 0.8, band);
    }
    canvas.drawCircle(head, 3.2, pale);
    // İnce, uzun, hafif kıvrık gaga.
    canvas.drawPath(
      Path()
        ..moveTo(head.dx + 2.6, head.dy - 0.9)
        ..quadraticBezierTo(
          head.dx + 7,
          head.dy - 0.4,
          head.dx + 10,
          head.dy + 1.6,
        )
        ..quadraticBezierTo(
          head.dx + 6.5,
          head.dy + 0.7,
          head.dx + 2.6,
          head.dy + 0.8,
        )
        ..close(),
      pale,
    );
    canvas.drawCircle(head + const Offset(1.1, -0.6), 0.65, band);

    if (_flying) {
      // Kalkışta sık ve güçlü çırpar, yolun ortasında kanatlarını açık tutup
      // süzülür, inerken kanatlarını kaldırıp frenler ve ayaklarını uzatır.
      final k = (_flyT / _flyDur).clamp(0.0, 1.0);
      final takeoff = (1 - k / 0.18).clamp(0.0, 1.0);
      final landing = ((k - 0.82) / 0.18).clamp(0.0, 1.0);
      final glide = math.sin(k * math.pi) * (1 - takeoff) * (1 - landing);
      final rate = 12 + 6 * takeoff - 5 * glide;
      final amp = 9 * (1 - 0.65 * glide) * (1 - landing * 0.6);
      final phase = _t * rate;
      // Aşağı vuruşta kanat geniş açılır, yukarı kalkarken toplanır.
      final down = math.cos(phase) < 0;
      final chord = down ? 1.0 : 0.62;
      final flap = math.sin(phase) * amp - landing * 6;
      if (takeoff > 0 || landing > 0) {
        final legs = Paint()
          ..color = _pale.withValues(alpha: a * 0.8)
          ..strokeWidth = 0.9;
        final reach = 3 + 2.5 * math.max(takeoff, landing);
        canvas.drawLine(const Offset(-1, -3), Offset(-1.6, -3 + reach), legs);
        canvas.drawLine(const Offset(1, -3), Offset(0.8, -3 + reach), legs);
      }
      for (final sc in [1.0, 0.7]) {
        final wing = Path()
          ..moveTo(-4, -7)
          ..quadraticBezierTo(
            -6 * chord,
            -13 - flap * sc,
            -2 * chord,
            -18 - flap * sc,
          )
          ..quadraticBezierTo(4 * chord, -15 - flap * sc, 4, -7)
          ..close();
        canvas.drawPath(wing, pale);
        for (var k = 0; k < 3; k++) {
          final f = 0.45 + k * 0.18;
          canvas.drawLine(
            Offset(-4 + 2 * f, -7 - (11 + flap * sc) * f),
            Offset(4 - 1.5 * f, -7 - (8 + flap * sc) * f),
            band..strokeWidth = 1,
          );
        }
      }
    } else {
      // Kapalı kanat: sırtta zebra çizgileri.
      canvas.drawPath(
        Path()
          ..moveTo(-5, -8)
          ..quadraticBezierTo(0, -10.5, 3.5, -6.5)
          ..lineTo(-5, -5)
          ..close(),
        Paint()..color = _shade.withValues(alpha: a),
      );
      for (final x in [-3.6, -1.6, 0.4]) {
        canvas.drawLine(
          Offset(x, -8.6),
          Offset(x - 0.8, -5.4),
          band..strokeWidth = 1.1,
        );
      }
      final leg = Paint()
        ..color = _pale.withValues(alpha: a * 0.8)
        ..strokeWidth = 0.9;
      canvas.drawLine(const Offset(-1, -2.5), const Offset(-1.5, 1), leg);
      canvas.drawLine(const Offset(2, -2.5), const Offset(2, 1), leg);
    }
    canvas.restore();
  }

  static const _pale = Color(0xFFF1E6D2);
  static const _shade = Color(0xFFC9B9A0);
  static const _band = Color(0xFF3A2A20);
}

// ======================================================= Ateşböceği sürüsü

/// Karanlıkta dans eden küçük bir ateşböceği sürüsü: yanından geçen çocuk
/// kavanozuna bir tane alır.
class FireflySwarm extends PositionComponent with HasGameReference<GolgeGame> {
  FireflySwarm(Vector2 cell, {this.regrow})
    : super(position: cell + Vector2(kTile / 2, kTile / 2), priority: 19);

  /// Verilirse alındıktan bu kadar saniye sonra aynı yerde yeniden belirir
  /// (Ötüken: orman ateşböceğiyle dolu; geyiğin yolu hiç kilitlenmesin).
  final double? regrow;

  double _t = GameRng.nextDouble() * 9;
  bool _taken = false;
  double _gone = 0;

  /// Kavanoza girdi (söndü ya da yeniden belirmeyi bekliyor).
  bool get taken => _taken;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (_taken) {
      _gone += dt;
      final back = regrow;
      if (back == null) {
        if (_gone > 0.8) removeFromParent();
      } else if (_gone > 0.8 + back) {
        _taken = false;
        _gone = 0;
        _fadeIn = 0;
      }
      return;
    }
    _fadeIn = math.min(1, _fadeIn + dt);
    final p = game.player;
    if (p == null || p.isDead) return;
    if ((p.center - position).length < 26 &&
        game.fireflies < GolgeGame.maxFireflies) {
      _taken = true;
      game.gainFirefly();
    }
  }

  double _fadeIn = 1;

  double get strength => _taken ? (1 - _gone / 0.8).clamp(0.0, 1.0) : _fadeIn;

  @override
  void render(Canvas canvas) {
    final a = strength;
    for (var i = 0; i < 5; i++) {
      final ph = _t * (0.9 + i * 0.23) + i * 1.7;
      final o = _taken
          ? Offset(math.sin(ph) * 6, -_gone * 40 - i * 3)
          : Offset(math.sin(ph) * 9, math.cos(ph * 1.3) * 7);
      final blink = 0.5 + 0.5 * math.sin(_t * 6 + i * 2.3);
      glowDot(canvas, o, 5.5, const Color(0xFFFFC46B), 0.45 * blink * a);
      canvas.drawCircle(
        o,
        1,
        Paint()
          ..color = const Color(0xFFFFF2C8)
              .withValues(alpha: (0.4 + 0.6 * blink) * a),
      );
    }
  }
}

// ========================================================== Hatıra parçası

class MemoryShard extends PositionComponent with HasGameReference<GolgeGame> {
  MemoryShard(Vector2 cell, this.index)
    : super(position: cell + Vector2.all(kTile / 2), priority: 18);

  final int index;
  double _t = GameRng.nextDouble() * 6;
  bool _taken = false;
  double _burst = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (_taken) {
      _burst += dt;
      if (_burst > 0.9) removeFromParent();
      return;
    }
    final p = game.player;
    if (p != null && !p.isDead && (p.center - position).length < 24) {
      _taken = true;
      game.collectMemory(index);
    }
  }

  @override
  void render(Canvas canvas) {
    if (_taken) {
      final k = _burst / 0.9;
      canvas.drawCircle(
        Offset.zero,
        6 + k * 70,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * (1 - k) + 0.5
          ..color = kWarmLight.withValues(alpha: (1 - k) * 0.8),
      );
      return;
    }
    final y = math.sin(_t * 2) * 4;
    final c = Offset(0, y);
    final pulse = 0.75 + math.sin(_t * 3.3) * 0.25;
    canvas.drawCircle(
      c,
      22,
      Paint()
        ..shader = ui.Gradient.radial(c, 22, [
          kWarmLight.withValues(alpha: 0.45 * pulse),
          kWarmLight.withValues(alpha: 0),
        ]),
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(_t * 0.8);
    canvas.drawPath(
      Path()
        ..moveTo(0, -6)
        ..lineTo(4, 0)
        ..lineTo(0, 6)
        ..lineTo(-4, 0)
        ..close(),
      Paint()..color = kWarmLight,
    );
    canvas.restore();
  }
}

// ============================================================ Işık kapısı

class ExitPortal extends PositionComponent with HasGameReference<GolgeGame> {
  ExitPortal(Vector2 cell)
    : super(
        position: Vector2(cell.x, cell.y - kTile),
        size: Vector2(kTile, kTile * 2),
        priority: 5,
      );

  double _t = 0;
  bool _done = false;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final p = game.player;
    if (_done || p == null || p.isDead) return;
    final door = Rect.fromLTWH(
      position.x + 8,
      position.y,
      kTile - 16,
      kTile * 2,
    );
    if (door.overlaps(p.toRect())) {
      _done = true;
      game.onExitReached();
    }
  }

  @override
  void render(Canvas canvas) {
    const c = Offset(kTile / 2, kTile);
    final pulse = 0.85 + math.sin(_t * 1.7) * 0.15;
    canvas.drawCircle(
      c,
      130,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          130,
          [
            kWarmLight.withValues(alpha: 0.42 * pulse),
            kWarmLight.withValues(alpha: 0.10 * pulse),
            kWarmLight.withValues(alpha: 0),
          ],
          [0, 0.35, 1],
        ),
    );
    final door = RRect.fromLTRBAndCorners(
      3,
      0,
      kTile - 3,
      kTile * 2,
      topLeft: const Radius.circular(13),
      topRight: const Radius.circular(13),
    );
    canvas.drawRRect(
      door,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, kTile * 2), [
          kWarmLight,
          kWarmLight.withValues(alpha: 0.75),
        ]),
    );
    final mote = Paint()..color = kWarmLight.withValues(alpha: 0.8);
    for (var i = 0; i < 7; i++) {
      final k = ((_t * 0.25 + i / 7) % 1.0);
      final x = kTile / 2 + math.sin(i * 2.1 + _t) * 22;
      canvas.drawCircle(
        Offset(x, kTile * 2 - k * 110),
        1.4 * (1 - k) + 0.3,
        mote,
      );
    }
  }
}

// ======================================================== Ateşböceği yemi

/// Kavanozdan salınan ateşböceği: ileri uçar, bir süre havada süzülüp parlar.
/// Kandilciler ışığını görünce ona yönelir.
/// Kandilcinin dikkatini çeken şey (ateşböceği ışığı, gönderilen gölge):
/// parladığı sürece Kandilci ona dalar, çocuğu görmez.
mixin Lure on PositionComponent {
  bool get glowing;
}

class FireflyLure extends PositionComponent
    with HasGameReference<GolgeGame>, Lure {
  FireflyLure(Vector2 from, int direction)
    : _vel = Vector2(direction * 380.0, -80),
      super(position: from.clone(), priority: 22);

  static const double life = 5.5;
  final Vector2 _vel;
  double _t = 0;

  /// Bir şey onu kendine çekiyorsa (sönmüş ocak): oraya süzülür.
  Vector2? pull;

  /// Uçuş izi: son konumlar (dünya koordinatı).
  final _trail = <Vector2>[];

  /// Hedefe ulaştı (dev, ocak, fener...): ışığı hedefe akar, söner. Hangi
  /// ateşböceğinin neyi etkilediği görülsün.
  void absorb() {
    if (!isMounted) return;
    game.world.add(LightAbsorb(position.clone()));
    removeFromParent();
  }

  @override
  bool get glowing => _t < life - 0.6;

  /// Salındığından beri geçen süre.
  double get age => _t;
  double get strength =>
      (1 - ((_t - (life - 1.2)) / 1.2).clamp(0.0, 1.0)) *
      (0.85 + 0.15 * math.sin(_t * 13));

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _trail.insert(0, position.clone());
    if (_trail.length > 10) _trail.removeLast();
    final target = pull;
    if (target != null) {
      final d = target - position;
      final step = 240 * dt;
      if (d.length <= step) {
        position.setFrom(target);
      } else {
        position.add(d.normalized()..scale(step));
      }
      // Çekilirken sönmez.
      _t = math.min(_t, 1.0);
      return;
    }
    if (_t < 0.9) {
      final next = position + _vel * dt;
      if (game.level.cellAt(next.x, next.y) == '#') {
        _vel.setZero();
      } else {
        position.setFrom(next);
      }
      _vel.scale(math.pow(0.3, dt).toDouble());
    } else {
      position.y += math.sin(_t * 2.4) * 8 * dt;
      position.x += math.cos(_t * 1.7) * 6 * dt;
    }
    if (_t > life) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final a = strength.clamp(0.0, 1.0);
    // Uçuş izi: hızlıyken görünür, süzülürken kısalır.
    for (var i = 1; i < _trail.length; i++) {
      final p = _trail[i] - position;
      canvas.drawCircle(
        Offset(p.x, p.y),
        2.0 * (1 - i / _trail.length),
        Paint()
          ..color = const Color(0xFFFFE6A8)
              .withValues(alpha: 0.55 * a * (1 - i / _trail.length)),
      );
    }
    canvas.drawCircle(
      Offset.zero,
      26,
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, 26, [
          kWarmLight.withValues(alpha: 0.5 * a),
          kWarmLight.withValues(alpha: 0),
        ]),
    );
    canvas.drawCircle(
      Offset.zero,
      2.2,
      Paint()..color = const Color(0xFFFFF6D8).withValues(alpha: a),
    );
  }
}

// ================================================================== Sandık

/// İtilebilir ahşap sandık: üstüne çıkılır, yüksek yerlere basamak olur.
class Crate extends PositionComponent
    with HasGameReference<GolgeGame>, Persistent {
  Crate(Vector2 cell)
    : home = Vector2(cell.x + 1, cell.y + kTile - side),
      super(
        position: Vector2(cell.x + 1, cell.y + kTile - side),
        size: Vector2.all(side),
        priority: 17,
      );

  /// Başladığı yer (terazi boşaltılınca hayvanlar buraya döner).
  final Vector2 home;

  /// Sandığı başladığı yere geri koyar.
  void sendHome() {
    position.setFrom(home);
    _vy = 0;
    _riding = null;
  }

  static const double side = 30;
  double _vy = 0;
  Deck? _riding;

  /// Kefedeki ağırlığı (oyuncu 1).
  int get weight => 2;

  @override
  String get persistKind => 'crate';

  /// Yalnızca durağan sandığın yeri saklanır; düşmekte olan ya da haritadan
  /// çıkmış sandık başladığı yerde kurulur (sıkışma kalıcı olmasın).
  @override
  Object? captureState() =>
      _vy.abs() < 1 &&
          position.y < level.pixelHeight &&
          level.cellAt(center.x, position.y + side - 2) != 'w'
      ? [position.x, position.y]
      : null;

  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    final p = numbers(state, 2);
    if (p != null) position.setValues(p[0], p[1]);
    return [this];
  }

  /// Üstünde durduğu hareketli zemin (asansör ağırlığı için).
  Deck? get riding => _riding;

  Level get level => game.level;

  /// [dir] yönünde ilerlerken [r] alanı engelli mi? Geride kalan (ya da
  /// iç içe geçmiş ama uzaklaşılan) sandık engel sayılmaz: iki sandık bir
  /// kez değince bir daha hiç ayrılamıyordu.
  bool _blockedAt(Rect r, {double dir = 0}) {
    if (level.rectSolid(r.left, r.top, r.right, r.bottom)) return true;
    for (final g in game.world.children.whereType<Gate>().where(
      (k) => !k.ozel,
    )) {
      if (g.solid && g.toRect().overlaps(r)) return true;
    }
    for (final c in game.world.children.whereType<Crate>()) {
      if (c == this || !c.toRect().overlaps(r)) continue;
      if (dir != 0 && (c.center.x - center.x) * dir <= 0) continue;
      return true;
    }
    return false;
  }

  /// İtilmeye çalışılır; gerçekte ne kadar kaydığını döndürür. Önündeki
  /// sandığı da (en çok üç sandık) birlikte iter.
  double push(double dx, {int depth = 0}) {
    if (_vy.abs() > 1 || dx == 0) return 0;
    final target = toRect().shift(Offset(dx, 0)).deflate(0.5);
    if (depth < 3) {
      for (final c in game.world.children.whereType<Crate>().toList()) {
        if (c == this || !c.toRect().overlaps(target)) continue;
        if ((c.center.x - center.x) * dx <= 0) continue;
        // Öndeki sandık, bu sandığın varacağı yerin dışına kadar itilir
        // (iç içe geçmiş kalmasın).
        final r = c.toRect();
        final need = dx > 0 ? target.right - r.left : target.left - r.right;
        c.push(need, depth: depth + 1);
      }
    }
    if (_blockedAt(target, dir: dx)) {
      // Küçük bir basamağı (çukura oturmuş sandığın kenarı) aşar.
      final up = target.shift(const Offset(0, -3));
      if (_blockedAt(up, dir: dx)) return 0;
      position.y -= 3;
    }
    position.x += dx;
    return dx;
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Uzun bir kare (ör. yükleme) sandığı zeminin içinden geçirmesin.
    dt = math.min(dt, 1 / 30);
    final deck = _riding;
    if (deck != null && deck.isMounted && deck.active) position.add(deck.delta);
    _riding = null;
    final prevBottom = position.y + side;
    _vy = math.min(_vy + 1900 * dt, 900);
    position.y += _vy * dt;
    final bottom = position.y + side;
    // Değilen yüzeylerden en yüksekteki seçilir (büyük adımda hareketli
    // tahtayı geçip altındaki zemine gömülmesin).
    double? best;
    Deck? bestDeck;
    final r = ((bottom - 0.001) / kTile).floor();
    bool rests(int c) {
      final ch = level.cell(c, r);
      return ch == '#' || (ch == '=' && prevBottom <= r * kTile + 0.5);
    }

    // Kenardan taşan sandık devrilir: ağırlık merkezi boşluğa geçtiyse
    // kenardan kayıp düşer (birkaç piksellik dayanakta asılı kalmaz).
    var c0 = ((position.x + 1) / kTile).floor();
    var c1 = ((position.x + side - 1) / kTile).floor();
    final mid = ((position.x + side / 2) / kTile).floor();
    // Ortasının altında başka bir sandık ya da tahta varsa devrilmez
    // (çukuru dolduran sandık köprüdür).
    final cx = position.x + side / 2;
    bool held(Rect s) =>
        s.left <= cx && s.right >= cx && (s.top - bottom).abs() < 3;
    bool propped() =>
        game.world.children.whereType<Crate>().any(
          (c) => c != this && held(c.toRect()),
        ) ||
        game.world.children.whereType<Deck>().any(
          (d) => d.active && held(d.toRect()),
        );
    // Pahalı arama yalnızca sandık gerçekten kenardan taşıyorsa.
    if (c0 != c1 && !rests(mid) && (rests(c0) != rests(c1)) && !propped()) {
      final slide = 140 * dt;
      if (rests(c0) && !rests(c1)) {
        position.x = math.min(position.x + slide, (c0 + 1) * kTile + 0.5);
      } else if (rests(c1) && !rests(c0)) {
        position.x = math.max(position.x - slide, c1 * kTile - side - 0.5);
      }
      c0 = ((position.x + 1) / kTile).floor();
      c1 = ((position.x + side - 1) / kTile).floor();
    }
    for (var c = c0; c <= c1; c++) {
      final ch = level.cell(c, r);
      if (ch == '#' || (ch == '=' && prevBottom <= r * kTile + 0.5)) {
        best = r * kTile.toDouble();
        break;
      }
    }
    // Başka bir sandığın üstüne oturur (çukuru dolduran sandık köprü olur).
    for (final c in game.world.children.whereType<Crate>()) {
      if (c == this) continue;
      final rect = c.toRect();
      // Birazcık örtüşse de üstüne konar (yanından kayıp iç içe geçmesin).
      if (position.x + side - 1 <= rect.left || position.x + 1 >= rect.right) {
        continue;
      }
      if (prevBottom <= rect.top + 1 &&
          position.y + side >= rect.top &&
          (best == null || rect.top < best)) {
        best = rect.top;
        bestDeck = null;
      }
    }
    for (final d in game.world.children.whereType<Deck>()) {
      if (!d.active) continue;
      final rect = d.toRect();
      if (position.x + side - 2 <= rect.left || position.x + 2 >= rect.right) {
        continue;
      }
      if (d.catches(prevBottom, position.y + side) &&
          (best == null || rect.top < best)) {
        best = rect.top;
        bestDeck = d;
      }
    }
    if (best != null) {
      position.y = best - side;
      _vy = 0;
      _riding = bestDeck;
      if (bestDeck is CrumbleRock) bestDeck.stoodOn = true;
      return;
    }
    if (position.y > level.pixelHeight + 200) removeFromParent();
  }

  @override
  void render(Canvas canvas) => drawCrate(canvas, side);
}

/// Ahşap sandık: üç tahta, aralarında ince yarık; köşelerde demir köşebent
/// ve çiviler, ortadan geçen çapraz destek; üst kenarı ılık ışık yakalar.
void drawCrate(Canvas canvas, double side) {
  final box = Rect.fromLTWH(0, 0, side, side);
  // Gövde ve gölgeli iç.
  canvas.drawRect(box, Paint()..color = const Color(0xFF1A0E08));
  const boards = 3;
  final bh = side / boards;
  const tones = [Color(0xFF5A3620), Color(0xFF4A2C18), Color(0xFF543220)];
  for (var i = 0; i < boards; i++) {
    final r = Rect.fromLTWH(1.2, i * bh + 0.6, side - 2.4, bh - 1.4);
    canvas.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [
          Color.lerp(tones[i], const Color(0xFFB07A48), 0.25)!,
          tones[i],
        ]),
    );
    // Lifler.
    final grain = Paint()
      ..color = const Color(0xFF241408).withValues(alpha: 0.55)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;
    for (var g = 0; g < 2; g++) {
      final gy = r.top + r.height * (0.35 + g * 0.35);
      canvas.drawPath(
        Path()
          ..moveTo(r.left + 2, gy)
          ..quadraticBezierTo(
            r.center.dx,
            gy + (i.isEven ? 1.2 : -1.2),
            r.right - 2,
            gy,
          ),
        grain,
      );
    }
    // Budak.
    if (i == 1) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * 0.7, r.center.dy),
          width: 3.2,
          height: 1.8,
        ),
        Paint()..color = const Color(0xFF241408),
      );
    }
  }
  // Çapraz destek.
  final brace = Path()
    ..moveTo(3, side - 5)
    ..lineTo(side - 7, 3)
    ..lineTo(side - 3, 5)
    ..lineTo(7, side - 3)
    ..close();
  canvas.drawPath(brace, Paint()..color = const Color(0xFF6A4226));
  canvas.drawPath(
    brace,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = const Color(0xFF1A0E08),
  );
  // Demir köşebentler ve çiviler.
  final iron = Paint()..color = const Color(0xFF2A2624);
  final nail = Paint()..color = const Color(0xFF8A7A6A);
  for (final (x, y) in [
    (0.0, 0.0),
    (side - 6, 0.0),
    (0.0, side - 6),
    (side - 6, side - 6),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, 6, 6), iron);
    canvas.drawCircle(Offset(x + 3, y + 3), 0.9, nail);
  }
  // Işık: üst ve sol kenar; altında yere düşen gölge.
  canvas.drawLine(
    const Offset(0, 0.7),
    Offset(side, 0.7),
    Paint()
      ..color = const Color(0xFFE0A06A).withValues(alpha: 0.7)
      ..strokeWidth = 1.4,
  );
  canvas.drawLine(
    const Offset(0.7, 0),
    Offset(0.7, side),
    Paint()
      ..color = const Color(0xFFE0A06A).withValues(alpha: 0.35)
      ..strokeWidth = 1,
  );
  canvas.drawRect(
    box,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0xFF0E0704),
  );
}

// ==================================================================== Kapı

/// Demir parmaklıklı kapı: kol çekilince yukarı kalkar.
class Gate extends PositionComponent
    with HasGameReference<GolgeGame>, Persistent {
  Gate(int col, int top, int bottom)
    : _height = (bottom - top + 1) * kTile,
      super(
        position: Vector2(col * kTile + 8, top * kTile.toDouble()),
        size: Vector2(16, (bottom - top + 1) * kTile),
        priority: 16,
      );

  final double _height;
  bool opening = false;
  double _lift = 0;

  /// Bir bulmacaya bağlı kapı (ör. Yerebatan'ın dev perdesi): ortasında oyma
  /// bir göz levhası taşır; bulmaca ilerledikçe göz ışır ([emblemGlow] 0-1).
  bool emblem = false;
  double emblemGlow = 0;

  /// İkinci koşulun gözü (taştaki göz): iki koşullu bulmacada kapıda iki
  /// göz levhası olur, her biri kendi koşulu tutunca yanar.
  double emblemGlowStone = -1;

  bool get solid => _lift < _height * 0.75;

  /// Kendi düzeneği olan kapı (gizlilik.dart): kollar ve bulmacalar "en
  /// yakın kapı"yı ararken bunu saymaz.
  bool get ozel => false;

  /// Kalkış hızı ve bağlı kapının iniş hızı (piksel/sn).
  double get kalkis => 70;
  double get inis => 80;

  /// Gölge eşiğine bağlı kapı (shadow_decoy.dart): eşik basılıyken
  /// ([held]) kalkar, bırakılınca iner; Sâye altından geçip öbür yana
  /// varınca açık kalır ([opening]).
  bool tied = false;
  bool held = false;

  @override
  String get persistKind => 'gate';

  @override
  Object? captureState() => opening ? 1 : null;

  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    if (state == 1) sessizAc();
    return [this];
  }

  /// Duyurmadan, kamerayı çevirmeden açık hâle gelir.
  void sessizAc() {
    opening = true;
    _lift = _height;
    _announced = true;
    _strain = strainTime;
    _lampT = 9;
  }

  @override
  Rect toRect() =>
      Rect.fromLTWH(position.x, position.y - _lift, size.x, size.y);

  /// Açılış duyuruldu mu (kayıttan açık gelen kapı duyurulmaz).
  bool _announced = false;

  /// Kapıyı kaldıran zincir: lentodan yukarıdaki makaraya. Kol çekilince
  /// önce gerilir ve titrer ([strainTime]), lentodan toz dökülür; sonra
  /// kapı kalkarken zincir makaraya sarılır, makara döner.
  static const strainTime = 0.55;
  double _strain = 0;

  /// Kurtarılan ışık: kapı tam açılınca iki yanındaki kandiller sırayla
  /// tutuşur ve yanık kalır (kayıtla açık gelen kapıda da). Bulmacanın
  /// dünyada izi.
  double _lampT = -1;
  static const lampOffsets = [Offset(-15, 6), Offset(31, 6)];

  /// Yanan kandillerin dünyadaki yerleri (ışık katmanı için).
  Iterable<Offset> get litLamps sync* {
    for (var i = 0; i < 2; i++) {
      if (_lampT >= i * 0.4 + 0.3) {
        yield Offset(position.x, position.y) + lampOffsets[i];
      }
    }
  }

  double _t = 0;
  double _chainLen = 3 * kTile.toDouble();

  @override
  void onMount() {
    super.onMount();
    // Makara tavanda (yoksa üç kare yukarıda).
    final c = ((position.x + size.x / 2) / kTile).floor();
    final top = (position.y / kTile).floor();
    for (var r = top - 1; r >= math.max(0, top - 6); r--) {
      if (game.level.solid(c, r)) {
        _chainLen = math.max(kTile * 0.6, position.y - 11 - (r + 1) * kTile);
        return;
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (_lampT >= 0 && _lampT < 9) {
      final was = _lampT;
      _lampT += dt;
      for (var i = 0; i < 2; i++) {
        final at = i * 0.4 + 0.3;
        if (was < at && _lampT >= at) {
          game.world.add(
            LightAbsorb(
              (position + Vector2(lampOffsets[i].dx, lampOffsets[i].dy)),
            ),
          );
          GameAudio.instance.play('firefly', volume: 0.35);
        }
      }
    }
    if (tied && !opening) {
      _heldUpdate(dt);
      return;
    }
    if (opening && _lift == 0 && _strain < strainTime) {
      if (_strain == 0) {
        // Kamera kapıya odaklanır; açılış bitip yolda ışık akana dek kalır.
        game.focus(
          position + Vector2(size.x / 2, size.y / 2),
          hold: strainTime + _height / kalkis + 0.4,
        );
        GameAudio.instance.play('chain', volume: 0.5);
        game.dust(position + Vector2(size.x / 2, -11), falling: true, count: 6);
      }
      _strain += dt;
      return;
    }
    if (opening && _lift < _height) {
      _lift = math.min(_height, _lift + dt * kalkis);
      // Tam açıldı: tek, tanınır "çözüldü" sesi ve açılan yolda ilerleyen
      // ışık (ne değişti, nereye gidilir).
      if (_lift >= _height && !_announced) {
        _announced = true;
        _lampT = 0;
        GameAudio.instance.play('solve', volume: 0.8);
        final p = game.player;
        final dir = p == null || p.center.x < position.x + size.x / 2 ? 1 : -1;
        game.world.add(
          PathLight(
            position + Vector2(size.x / 2, size.y - 20),
            dir.toDouble(),
          ),
        );
      }
    }
  }

  void _heldUpdate(double dt) {
    final p = game.player;
    if (held) {
      if (_lift == 0) GameAudio.instance.play('chain', volume: 0.5);
      _lift = math.min(_height, _lift + dt * 110);
    } else if (_lift > 0) {
      // Altında Sâye varken inmez.
      final under =
          p != null &&
          !p.isDead &&
          p.toRect().overlaps(
            Rect.fromLTWH(position.x, position.y, size.x, size.y),
          );
      if (!under) _lift = math.max(0, _lift - dt * inis);
    }
    // Sâye açıkken öbür yana geçti: kapı artık açık kalır (çözüldü).
    if (p != null &&
        !p.isDead &&
        !solid &&
        p.position.x > position.x + size.x + 4) {
      opening = true;
      _strain = strainTime;
    }
  }

  /// Lentodan makaraya çıkan zincir. Boşken hafif salınır; gerilince
  /// dümdüz olur ve titrer; kapı kalkarken halkalar yukarı akar.
  void _chain(Canvas canvas) {
    const cx = 8.0;
    const bottom = -11.0;
    final top = bottom - _chainLen;
    final straining = opening && _lift == 0 && _strain < strainTime;
    final taut = opening || held || _lift > 0 ? 1.0 : 0.0;
    final shake = straining ? math.sin(_t * 70) * 0.7 : 0.0;
    final link = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..color = const Color(0xFF3A322C);
    final shine = Paint()
      ..strokeWidth = 0.7
      ..color = const Color(0xFFC89A72).withValues(alpha: 0.6);
    const step = 6.0;
    final scroll = _lift % (step * 2);
    var i = 0;
    for (var y = bottom - step + scroll; y > top + 4; y -= step, i++) {
      final k = (bottom - y) / _chainLen;
      final sway =
          (1 - taut) * 1.6 * math.sin(k * math.pi) * math.sin(_t * 1.3 + k * 3);
      final x = cx + sway + shake;
      if (i.isEven) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 4, height: 7.4),
          link,
        );
      } else {
        canvas.drawLine(Offset(x, y - 3.6), Offset(x, y + 3.6), link);
        canvas.drawLine(
          Offset(x - 0.7, y - 2.4),
          Offset(x - 0.7, y + 2.4),
          shine,
        );
      }
    }
    // Makara.
    final hub = Offset(cx + 4, top);
    canvas.drawCircle(hub, 5.5, Paint()..color = const Color(0xFF1E1814));
    canvas.drawCircle(
      hub,
      5.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF6A5444),
    );
    final turn = _lift / 5.5;
    final spoke = Paint()
      ..strokeWidth = 1
      ..color = const Color(0xFF6A5444);
    for (var k = 0; k < 3; k++) {
      final a = turn + k * math.pi / 1.5;
      canvas.drawLine(hub, hub + Offset(math.cos(a), math.sin(a)) * 4.6, spoke);
    }
  }

  /// Lentonun iki yanındaki asılı kandiller: sönükken kararmış pirinç,
  /// yanınca titreyen alev.
  void _lamps(Canvas canvas) {
    final brass = Paint()..color = const Color(0xFF5A4028);
    final hook = Paint()
      ..strokeWidth = 0.9
      ..color = const Color(0xFF2A2018);
    for (var i = 0; i < 2; i++) {
      final o = lampOffsets[i];
      final lit = (_lampT - i * 0.4 - 0.3).clamp(0.0, 1.0);
      canvas.drawLine(Offset(o.dx, -8), Offset(o.dx, o.dy - 3), hook);
      canvas.drawPath(
        Path()
          ..moveTo(o.dx - 4.5, o.dy - 2)
          ..quadraticBezierTo(o.dx, o.dy + 5, o.dx + 4.5, o.dy - 2)
          ..close(),
        brass,
      );
      if (lit > 0) {
        final f = 0.85 + 0.15 * math.sin(_t * 13 + i * 2) * math.sin(_t * 5.3);
        glowDot(canvas, Offset(o.dx, o.dy - 5), 16, kWarmLight, 0.6 * lit * f);
        FlameArt.candle(
          canvas,
          Offset(o.dx, o.dy - 2),
          _t,
          8,
          lit: lit,
          seed: i * 3.0,
        );
      }
    }
  }

  @override
  void render(Canvas canvas) {
    _chain(canvas);
    _lamps(canvas);
    // Taş lento: iki iri yonu taşı, kapı onun içine kalkar.
    for (final (x, w) in const [(-10.0, 18.0), (8.0, 18.0)]) {
      final r = Rect.fromLTWH(x, -11, w, 11);
      canvas.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [
            Color(0xFF4A3426),
            Color(0xFF1E140E),
          ]),
      );
      canvas.drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0xFF0E0806),
      );
    }
    canvas.drawRect(
      const Rect.fromLTWH(-10, -11, 36, 1.4),
      Paint()..color = const Color(0xFFC08458).withValues(alpha: 0.55),
    );
    canvas.save();
    // Zincir gerilirken kapı yerinde sarsılır.
    final jolt = opening && _lift == 0 && _strain < strainTime
        ? math.sin(_t * 55) * 0.8
        : 0.0;
    canvas.translate(jolt, -_lift);
    // Dövme demir parmaklıklar: yuvarlak çubuklar (bir yanı parlar), yatay
    // lamalarda perçin, uçları sivri; yer yer pas.
    const bars = [0.0, 4.6, 9.2, 13.8];
    for (final x in bars) {
      final r = Rect.fromLTWH(x, 0, 2.8, _height);
      canvas.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.linear(
            r.centerLeft,
            r.centerRight,
            const [Color(0xFF3A3432), Color(0xFF1A1614), Color(0xFF0A0806)],
            const [0, 0.4, 1],
          ),
      );
      canvas.drawLine(
        Offset(x + 0.6, 0),
        Offset(x + 0.6, _height),
        Paint()
          ..color = const Color(0xFFB08A6A).withValues(alpha: 0.35)
          ..strokeWidth = 0.6,
      );
      // Sivri uç.
      canvas.drawPath(
        Path()
          ..moveTo(x - 0.6, _height)
          ..lineTo(x + 1.4, _height + 6)
          ..lineTo(x + 3.4, _height)
          ..close(),
        Paint()..color = const Color(0xFF1A1614),
      );
    }
    final rust = Paint()
      ..color = const Color(0xFF6A3A1E).withValues(alpha: 0.45);
    for (var y = 6.0; y < _height - 4; y += 26) {
      final band = Rect.fromLTWH(-1.5, y, 19, 3.6);
      canvas.drawRect(
        band,
        Paint()
          ..shader = ui.Gradient.linear(
            band.topCenter,
            band.bottomCenter,
            const [Color(0xFF4A423E), Color(0xFF14100E)],
          ),
      );
      for (final x in bars) {
        canvas.drawCircle(
          Offset(x + 1.4, y + 1.8),
          1,
          Paint()..color = const Color(0xFF9A8A7A),
        );
      }
      canvas.drawRect(Rect.fromLTWH(2 + (y % 7), y + 3.6, 3, 4), rust);
    }
    if (emblem) {
      if (emblemGlowStone < 0) {
        _eyePlate(canvas, Offset(8, _height * 0.42), emblemGlow);
      } else {
        // Üstte perdenin gözü, altta taşın gözü.
        _eyePlate(canvas, Offset(8, _height * 0.32), emblemGlow);
        _eyePlate(
          canvas,
          Offset(8, _height * 0.56),
          emblemGlowStone,
          stone: true,
        );
      }
    }
    canvas.restore();
  }

  /// Kapının ortasındaki oyma göz: perdedeki gözün eşi. Bulmaca ilerledikçe
  /// kızarır, çözülünce yanar.
  void _eyePlate(Canvas canvas, Offset c, double glow, {bool stone = false}) {
    final g = glow.clamp(0.0, 1.0);
    if (g > 0) {
      canvas.drawCircle(
        c,
        26,
        Paint()
          ..shader = ui.Gradient.radial(c, 26, [
            const Color(0xFFFFC870).withValues(alpha: 0.55 * g),
            const Color(0x00FFC870),
          ]),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 24, height: 17),
        const Radius.circular(4),
      ),
      // Perdenin gözü bakır, taşın gözü taş levhada.
      Paint()
        ..color = stone ? const Color(0xFF3A3430) : const Color(0xFF2A1A12),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 24, height: 17),
        const Radius.circular(4),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = stone ? const Color(0xFF8A847C) : const Color(0xFF8A5A30),
    );
    final eye = Path()
      ..moveTo(c.dx - 9, c.dy)
      ..quadraticBezierTo(c.dx, c.dy - 7, c.dx + 9, c.dy)
      ..quadraticBezierTo(c.dx, c.dy + 7, c.dx - 9, c.dy)
      ..close();
    canvas.drawPath(
      eye,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF6A4A30),
          const Color(0xFFFFE0A0),
          g,
        )!,
    );
    canvas.drawCircle(c, 2.6, Paint()..color = const Color(0xFF1A0E08));
  }
}

// ===================================================================== Kol

/// Duvardaki kol: oyuncu yanındayken ↑ ile çekilir, bölümdeki kapıları açar.
class Lever extends PositionComponent
    with HasGameReference<GolgeGame>, Persistent {
  Lever(Vector2 cell)
    : super(
        position: Vector2(cell.x + kTile / 2, cell.y + kTile),
        priority: 18,
      );

  bool pulled = false;
  double _swing = 0;
  double _t = 0;

  @override
  String get persistKind => 'lever';

  @override
  Object? captureState() => pulled ? 1 : null;

  @override
  Iterable<Component> restoreState(Object? state, {required bool present}) {
    if (state == 1) {
      pulled = true;
      _swing = 1;
    }
    return [this];
  }

  bool near(Vector2 p) =>
      (p - position).x.abs() < 22 && (p - position).y.abs() < 40;

  void pull() {
    if (pulled) return;
    pulled = true;
    GameAudio.instance.play('lever');
    GameAudio.instance.play('gate', volume: 0.7);
    // En yakın kapı açılır (bir bölümde birden çok kol ve kapı olabilir).
    Gate? best;
    var bestD = double.infinity;
    for (final g in game.world.children.whereType<Gate>().where(
      (k) => !k.ozel,
    )) {
      final d = (g.position - position).length;
      if (d < bestD && !g.opening) {
        bestD = d;
        best = g;
      }
    }
    best?.opening = true;
    if (best != null) {
      // Hangi kolun hangi kapıyı açtığı görülsün: ışık akar, kamera bakar.
      final gate = best.position + Vector2(best.size.x / 2, best.size.y / 2);
      game.world.add(LinkPulse(position - Vector2(0, 18), gate));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (pulled) _swing = math.min(1, _swing + dt * 4);
  }

  @override
  void render(Canvas canvas) {
    // Duvara çakılı demir levha (iki perçin) ve yarıklı yuva.
    final plate = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-8, -24, 16, 24),
      const Radius.circular(2),
    );
    canvas.drawRRect(
      plate,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, -24), Offset.zero, const [
          Color(0xFF3E3632),
          Color(0xFF181412),
        ]),
    );
    canvas.drawRRect(
      plate,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFF0A0806),
    );
    for (final y in [-21.0, -3.0]) {
      canvas.drawCircle(
        Offset(-5, y),
        1.1,
        Paint()..color = const Color(0xFF9A8A7A),
      );
      canvas.drawCircle(
        Offset(5, y),
        1.1,
        Paint()..color = const Color(0xFF9A8A7A),
      );
    }
    // Yay biçimli yarık: kolun gittiği yol.
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, -6), radius: 9),
      -math.pi / 2 - 0.75,
      1.5,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF060403),
    );
    canvas.save();
    canvas.translate(0, -6);
    canvas.rotate(-0.7 + _swing * 1.4);
    // Demir kol ve ahşap tutamak.
    canvas.drawRect(
      const Rect.fromLTWH(-1.3, -16, 2.6, 16),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-1.3, 0),
          const Offset(1.3, 0),
          const [Color(0xFF5A504A), Color(0xFF1A1614)],
        ),
    );
    final grip = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-2.6, -25, 5.2, 10),
      const Radius.circular(2.4),
    );
    canvas.drawRRect(
      grip,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-2.6, 0),
          const Offset(2.6, 0),
          const [Color(0xFFB07A48), Color(0xFF4A2C18)],
        ),
    );
    canvas.drawLine(
      const Offset(-2.4, -21),
      const Offset(2.4, -21),
      Paint()
        ..color = const Color(0xFF241408)
        ..strokeWidth = 0.6,
    );
    canvas.restore();
    // Mil başı.
    canvas.drawCircle(
      const Offset(0, -6),
      2.6,
      Paint()..color = const Color(0xFF2A2624),
    );
    canvas.drawCircle(
      const Offset(-0.6, -6.6),
      1,
      Paint()..color = const Color(0xFFB0A090),
    );
    final p = game.player;
    if (!pulled && p != null && near(p.center)) {
      final a = 0.55 + 0.45 * math.sin(_t * 5);
      final arrow = Paint()
        ..color = kWarmLight.withValues(alpha: a)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(0, -26), const Offset(0, -38), arrow);
      canvas.drawLine(const Offset(-4, -33), const Offset(0, -38), arrow);
      canvas.drawLine(const Offset(4, -33), const Offset(0, -38), arrow);
    }
  }
}

// ============================================================ Ses halkası

/// Oyuncunun çıkardığı sesin görsel ipucu: ayakların altında açılan halka.
class NoiseRing extends PositionComponent {
  NoiseRing(Vector2 at, this.radius)
    : super(position: at.clone(), priority: 21);

  final double radius;
  double _t = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    if (_t > 0.5) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final k = _t / 0.5;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 0.5 * k,
        height: radius * 0.12 * k,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = kText.withValues(alpha: 0.35 * (1 - k)),
    );
  }
}
