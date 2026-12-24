import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/animation.dart' show Curves;
import 'package:flame/components.dart';

import 'entities.dart';
import 'erlik.dart';
import 'feedback.dart';
import 'audio.dart';
import 'deniz.dart' show seaColor;
import 'gizlilik.dart' show saklar;
import 'golge_game.dart';
import 'kizak.dart';
import 'level.dart';
import 'levels.dart';
import 'mechanics.dart';
import 'myth_shapes.dart';
import 'palette.dart';
import 'konya.dart';
import 'kukla.dart';
import 'legends.dart';
import 'ski.dart';
import 'strings.dart';
import 'puzzles.dart';
import 'yetenekler.dart';
import 'rig.dart';
import 'shadow_decoy.dart' show InkPlank, ShadowPlate;
import '../settings.dart';

enum PlayerState { normal, hang, climbUp, vine, swing, dead }

/// Ölümün nasıl anlatılacağı.
enum DeathCause {
  /// Diken, düşüş.
  hazard,

  /// Suya düşüş.
  water,

  /// Kandilci ya da Gözcü yakaladı: fener ışığı taşar, kavanoz kırılır.
  light,

  /// Karabasan ya da karanlık bölge: karanlık yutar.
  dark,

  /// Medusa'nın bakışı: taşa döner.
  stone,
}

class Player extends PositionComponent with HasGameReference<GolgeGame> {
  Player(Vector2 start)
    : super(position: start, size: Vector2(w, h), priority: 20);

  static const double w = 14;
  static const double h = 28;
  static const double runSpeed = 160;
  static const double sneakSpeed = 58;
  static const double crouchSpeed = 42;
  static const double pushSpeed = 55;
  static const double jumpVelocity = 580;
  static const double gravity = 1900;
  static const double maxFall = 900;
  static const double climbSpeed = 95;

  final velocity = Vector2.zero();
  PlayerState state = PlayerState.normal;
  int facing = 1;
  bool onGround = false;
  bool crouching = false;

  /// Bölüme girişte belirirken saydamlık (Ötüken: gölgeden çıkar).
  double entranceAlpha = 1;

  /// Yel Ana'nın soluğu (px/sn, + sağa): her karede rüzgâr alanı yazar,
  /// oyuncu kullanıp sıfırlar. Yerde çömelen etkilenmez; süzülen en çok
  /// etkilenir.
  double windX = 0;
  bool inShadow = false;
  bool hidden = false;

  /// Uyanık bir Umay ağacının dibinde: Kandilciler ve Gözcüler onu göremez.
  bool sheltered = false;

  /// Parmak uçlarında yürüyor: yavaş ve sessiz, ışığı kısık.
  bool sneaking = false;

  /// Yuvarlanma: koşarken ↓. Gövde küçülür (alçak geçitten geçer), kavanoz
  /// örtülür, Kandilci'nin yanından sıyrılır.
  static const double yuvarSure = 0.52;
  static const double yuvarHiz = 270;
  static const double yuvarBoy = 14;
  double _yuvarT = 0;
  double _yuvarAra = 0;
  int _yuvarYon = 1;
  bool _prevDown = false;
  bool get yuvarlaniyor => _yuvarT > 0;

  /// Toplam yuvarlanma (dersin "yaptı mı" denetimi için).
  int yuvarlanma = 0;

  /// Bir sandığı itiyor.
  bool pushing = false;
  Crate? _pushCrate;

  /// Üstünde durduğu hareketli zemin (kaya, asansör kefesi).
  Deck? riding;

  /// Kanatlarla süzülüyor.
  bool gliding = false;
  double _wingOpen = 0;
  bool _inWind = false;

  bool get hasWings =>
      (game.level.def.wings || game.wingsCollected) &&
      // Yerin altında gök yok: kanatlar açılmaz.
      game.level.def.theme != LevelTheme.underworld &&
      !game.level.def.noWings &&
      !game.level.inRain(center);

  /// Uzaktan zor görülür (parmak ucu ya da çömelme).
  bool get covering => sneaking || crouching;

  double _coyote = 0;
  double _jumpBuffer = 0;
  double _grabCooldown = 0;
  double _dropThrough = 0;

  /// Kanat çırpışları arasındaki bekleme (Tulpar'ın sırtında).
  double _flapCd = 0;
  double _stateTime = 0;
  double _anim = 0;
  double _runPhase = 0;
  double _gait = 0;
  int _lastHalfStep = 0;
  double _landDip = 0;

  /// Tutunurken fizik konumu kenara/sarmaşığa tek karede oturur; çizim
  /// eski yerden başlayıp kısa sürede yetişir (yalnız görüntü).
  final _snapOff = Vector2.zero();

  // Çizim için ikincil hareket (oynanışı etkilemez): havaya geçiş, düşüşe
  // dönüş, gövde eğimi, kavanozun ve atkının gecikmeli salınımı.
  double _air = 0;
  double _fallBlend = 0;
  double _leanS = 0;
  double _prevVx = 0;
  final _jarSwing = Spring(stiffness: 70, damping: 6);
  final _scarf = Spring(stiffness: 30, damping: 5.5);

  /// Kavanozun dünyadaki son çizildiği yer (ışık oradan çıkar).
  Vector2? _jarWorld;

  // ------------------------------------------------------------ yüzüş
  // Ak Ana'nın Denizi: suyun altında serbest, ataletli yüzüş. Parmağın
  // (okların) yönüne hızlanır, bırakınca süzülür; atılış bir kurbağalama
  // kulacıdır: kollar çekilir, bacaklar toplanıp itilir, itiş bacakların
  // açıldığı anda gelir (anında fırlama yok).

  /// Suyun altında mı (bölüm bunu açar).
  bool swimming = false;

  /// Onu taşıyan (su kaplumbağası): taşınırken kendi yüzmez.
  Object? carrier;

  static const double swimAccel = 640;
  static const double swimMax = 145;

  /// Bir kulacın toplam itişi (px/sn) ve süresi.
  static const double strokePush = 280;
  static const double strokeTime = 0.6;

  /// Hızlı yüzüş: kulaçtan sonra atılış basılı tutulursa Sâye hızını korur
  /// (nefesi de çabuk biter). Yunusların yanında bir süre daha da hızlanır.
  static const double boostMax = 235;
  bool boosting = false;
  double dolphinBoost = 0;

  /// Sudan hızla çıkınca havada atılan takla (çizim; radyan ve hız).
  double _flip = 0;
  double _flipRate = 0;

  /// Takla yarıda kesildi: dönüş durur, kalan açı (-π, π] aralığına alınır
  /// ve en kısa yoldan sıfıra söner.
  void _endFlip() {
    _flipRate = 0;
    _flip = math.atan2(math.sin(_flip), math.cos(_flip));
  }

  double _waterExitT = 0;
  double _iceGlide = 0;

  /// Sudan sıçrayış: hıza göre takla başlar.
  void breach(double speed, {bool roll = true}) {
    _waterExitT = 0.34;
    if (!roll || speed < 210 || _flipRate != 0) return;
    _flip = 0;
    _flipRate = facing * (speed > 300 ? 9.0 : 7.0);
  }

  /// Kulacın evresi (0-1; 1: kulaç yok, süzülüş).
  double _stroke = 1;
  Offset _strokeDir = const Offset(1, 0);

  /// Çırpışın evresi ve gövdenin açısı (çizim): 0 dik, π/2 yatay.
  double _kick = 0;
  double _swimPitch = 0;

  /// Kulaç yokken kolların ağır ağır çırpışının evresi (0-1). Kulaç bitince
  /// 0'dan (kulacın son pozu) sürer: çizim kulaçla çırpış arasında atlamaz.
  double _idleStroke = 0;

  /// Bu karede yüzeyden sudan çıkış hamlesi yapıldı: suda olma bilgisi
  /// ancak sonraki karede düşer; kukla bu karede yüzüş değil sıçrayış çizer.
  bool _leapFrame = false;

  /// Kukla yüzüş pozunda mı.
  bool get _swimPose => swimming && !isDead && !_leapFrame;

  /// Yüzüşün çizimdeki ağırlığı (0: suda dikey durup çırpınma, 1: süzülüş).
  double _swimGlide = 0;

  /// Ağızdan ve ayaklardan çıkan kabarcıklar (dünya konumu, yaş).
  final _bubbles = <(Vector2, double, double)>[];
  double _breathT = 0;

  /// Arkadan gelen bir ses: baş bir süre geriye döner (yalnızca çizim).
  double _lookBackT = 0;
  bool get lookingBack => _lookBackT > 0;
  void lookBack(double seconds) => _lookBackT = math.max(_lookBackT, seconds);

  /// Tetikte: kavanozu göğsüne çeker, eli hafifçe titrer. Güvenli yerde
  /// yavaşça gevşer.
  double _wary = 0;

  /// Zıplarken hafif dikey uzama (_stretchT); kavanozun hareket izi
  /// (_jarTrail).
  double _stretchT = 0;
  double _trailCd = 0;
  final _jarTrail = <(Vector2, double)>[];
  bool _jumpCut = true;
  bool _prevJump = false;
  bool _prevUp = false;
  bool _fell = false;
  bool _deathReported = false;
  int _hangDir = 1;
  int _hangCol = 0;
  int _hangRow = 0;
  final _climbFrom = Vector2.zero();
  final _climbTo = Vector2.zero();

  Level get level => game.level;
  bool get isDead => state == PlayerState.dead;

  void _setState(PlayerState s) {
    state = s;
    _stateTime = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    dt = math.min(dt, 1 / 30);
    _leapFrame = false;
    _anim += dt;
    _stateTime += dt;
    _shieldS = approach(_shieldS, hidden || crouching ? 1 : 0, dt, 0.06);
    _landDip = math.max(0, _landDip - dt);
    if (!_snapOff.isZero()) {
      _snapOff.scale(math.exp(-dt / 0.06));
      if (_snapOff.length2 < 0.01) _snapOff.setZero();
    }
    _waterExitT = math.max(0, _waterExitT - dt);
    _stretchT = math.max(0, _stretchT - dt);
    _updateJarTrail(dt);
    _updateShadow(dt);
    _updateMotion(dt);

    final c = game.controls;
    final active = !game.cinematic && !isDead;
    final left = active && c.left;
    final right = active && c.right;
    final up = active && c.up;
    final down = active && c.down;
    final jump = active && c.jump;
    final lurePressed = c.takeLure() && active;
    if (c.takeShadow() && active) {
      if (steeringShadow) {
        releaseShadow();
      } else if (shadowSent) {
        recallShadow();
      } else {
        game.sendShadowCharge();
      }
    }
    sneaking = active && c.sneak && state == PlayerState.normal;
    var dir = (right ? 1 : 0) - (left ? 1 : 0);
    if (dir == 0) _yonBirak = false;
    if (_yonBirak && !steeringShadow) dir = 0;
    final jumpPressed = jump && !_prevJump;
    final downPressed = down && !_prevDown;
    _prevDown = down;
    final upPressed = up && !_prevUp;
    _prevJump = jump;
    _prevUp = up;
    // Gölge yürütülürken girdi gölgeye gider, Sâye donar; ↑ gölgeyi bırakır.
    final steer = steeringShadow && state == PlayerState.normal;
    if (steer) {
      // Dokunmatikte sağa sola iterken parmak yukarı kayar: çubuk daha çok
      // yana yatıksa ↑ sayılmaz (gölge uçurumun ortasında kalmasın).
      final drift = c.stick.dx.abs() > c.stick.dy.abs();
      if (upPressed && !drift) {
        releaseShadow();
      } else if (_tutulan case final g?) {
        g.oynat(dt, dir);
      } else {
        _steerShadow(dt, dir, jumpPressed);
      }
    }
    _jumpBuffer = jumpPressed && !steer ? 0.12 : _jumpBuffer - dt;
    _grabCooldown -= dt;
    _lastRopeT -= dt;
    if (_lastRope != null && (onGround || _lastRopeT <= 0)) _lastRope = null;
    _dropThrough -= dt;

    // Kol çekmek ↑ ile: zincire/sarmaşığa tutunmadan önce bakılır.
    if (upPressed && !steer && state == PlayerState.normal && onGround) {
      for (final lever in game.world.children.whereType<Lever>()) {
        if (!lever.pulled && lever.near(center)) {
          lever.pull();
          game.guide.markUsed(lever);
          _prevUp = true;
        }
      }
      for (final u in game.world.children.whereType<Usable>().toList()) {
        if (u.canUse(center)) {
          u.use();
          game.guide.markUsed(u);
          _prevUp = true;
          break;
        }
      }
    }

    final deck = riding;
    if (state == PlayerState.normal &&
        deck != null &&
        deck.isMounted &&
        deck.active) {
      position.add(deck.delta);
    }

    switch (state) {
      case PlayerState.normal when swimming:
        _updateSwim(
          dt,
          dir,
          up,
          down,
          jumpPressed,
          jump,
          active ? c.stick : Offset.zero,
        );
      case PlayerState.normal when game.skiSurface != null:
        _updateSki(dt, dir, jump, jumpPressed, down);
      case PlayerState.normal when steer:
        _updateNormal(dt, 0, false, false, false);
      case PlayerState.normal:
        final b = binek;
        if (b == null) {
          _yuvarlanmaBak(dt, dir, downPressed && !steer);
          _updateNormal(dt, dir, up, down, jump);
        } else {
          // Binişte kendiliğinden gider: sağ hızlandırır, sol yavaşlatır.
          _binHiz = dir > 0
              ? Kizak.hizli
              : dir < 0
              ? Kizak.yavas
              : Kizak.yol;
          _updateNormal(dt, 1, false, false, jump);
        }
      case PlayerState.hang:
        _updateHang(dir, up, down, jumpPressed, upPressed);
      case PlayerState.climbUp:
        _updateClimbUp();
      case PlayerState.vine:
        _updateVine(dt, dir, up, down, jumpPressed);
      case PlayerState.swing:
        _updateSwing(dt, dir, up, down, jumpPressed);
      case PlayerState.dead:
        _updateDead(dt);
    }

    _stepKukla(dt);

    if (state != PlayerState.normal) riding = null;
    switch (riding) {
      case CrumbleRock rock:
        rock.stoodOn = true;
      case MovingRock rock:
        rock.stoodOn = true;
      default:
    }

    if (lurePressed && state != PlayerState.climbUp) {
      game.releaseFirefly(light.$1, facing);
    }
    // Sudan sıçrayışın taklası: bir tur döner. Yere ya da suya erken
    // değerse kalan açı tek karede sıfırlanmaz, en kısa yoldan kapanır.
    if (_flipRate != 0) {
      _flip += _flipRate * dt;
      if (_flip.abs() >= 2 * math.pi) {
        _flip = 0;
        _flipRate = 0;
      } else if (onGround || isDead || swimming) {
        _endFlip();
      }
    } else if (_flip != 0) {
      _flip *= math.exp(-dt / 0.07);
      if (_flip.abs() < 0.003) _flip = 0;
    }
    // Sudan çıkınca yüzüşün yatıklığı da tek karede değil, kısa sürede
    // dikleşir; suya yeniden girişte eski açıdan değil dikten başlar.
    if (!swimming && _swimPitch != 0) {
      _swimPitch *= math.exp(-dt / 0.08);
      if (_swimPitch.abs() < 0.003) _swimPitch = 0;
    }
    if (!isDead && game.skiSurface == null && !swimming) _checkHazards();
    inShadow = level.rectHits(
      position.x + 2,
      position.y + 6,
      position.x + w - 2,
      position.y + h - 1,
      saklar,
    );
    if (!inShadow && level.semazenCells.isNotEmpty) {
      final r = toRect();
      inShadow = game.world.children.whereType<Semazen>().any(
        (s) => s.shades(r),
      );
    }
    hidden =
        (skiing && crouching) ||
        (inShadow &&
            state == PlayerState.normal &&
            onGround &&
            (crouching || sneaking || velocity.x.abs() < 20)) ||
        // Suyun altında yosun ve mürekkep saklar.
        (swimming && game.seaCover(center));
    sheltered = onGround && !isDead && game.underUmay(this);
  }

  /// Oyuncunun taşıdığı ışık: konumu ve yarıçapı (aydınlatma katmanı için).
  (Vector2, double) get light {
    final radius =
        (crouching ? 55.0 : (sneaking ? 120.0 : 200.0)) *
        game.jarStrength *
        game.jarBoost;
    if (jarStyle) {
      return (position + Vector2(w / 2 + facing * 5, 17), radius);
    }
    return (position + Vector2(w / 2 + facing * 3, 6), radius * 0.6);
  }

  /// Zıpzıp fırlattı: [vy] hızıyla yukarı (zıplamayı bırakmak kesmez).
  void bounce(double vy) {
    if (state != PlayerState.normal) return;
    velocity.y = -vy;
    onGround = false;
    _coyote = 0;
    _jumpBuffer = 0;
    _jumpCut = true;
    _jarSwing.kick(3);
  }

  // ------------------------------------------------------------- yuvarlanma

  /// Gövdenin üstünde yuvarlanırken geçilen bir taş ya da kapı var mı
  /// (doğrulunamaz).
  bool get _altinda {
    final me = Rect.fromLTWH(position.x, position.y + 1, w, h - 2);
    return _movingSolids.any((o) => o is! Crate && o.toRect().overlaps(me));
  }

  /// Yuvarlanınca gidilecek yer baştan sona sağlam zemin mi (duvar da olur).
  bool _onuDuz(int yon) {
    final c0 = (center.x / kTile).floor();
    final r = ((position.y + h + 4) / kTile).floor();
    for (var i = 0; i <= 5; i++) {
      final c = c0 + yon * i;
      if (level.solid(c, r - 1)) return true;
      if (!'#=-'.contains(level.cell(c, r))) return false;
      if (level.cell(c, r - 1) == '^') return false;
    }
    return true;
  }

  void _yuvarlanmaBak(double dt, int dir, bool basti) {
    _yuvarAra = math.max(0, _yuvarAra - dt);
    if (yuvarlaniyor) {
      _yuvarT -= dt;
      // Altında doğrulacak yer yoksa sürer; önü kapandıysa geri döner.
      if (_yuvarT <= 0 && _altinda) {
        _yuvarT = 0.05;
        if (velocity.x.abs() < 5) _yuvarYon = -_yuvarYon;
      } else if (!onGround ||
          state != PlayerState.normal ||
          // Saklanma yerine yuvarlanan orada durur.
          (inShadow && _yuvarT < yuvarSure - 0.16 && !_altinda)) {
        _yuvarT = 0;
      }
      if (!yuvarlaniyor) {
        _yuvarAra = 0.4;
        velocity.x = velocity.x.clamp(-runSpeed, runSpeed);
      }
      return;
    }
    if (!basti || !onGround || _yuvarAra > 0 || pushing || game.onHorse) return;
    // Koşarken; ya da alçak geçidin dibine dayanmışken.
    final dayandi =
        dir != 0 &&
        game.world.children.whereType<AlcakGecit>().any(
          (g) => g.toRect().overlaps(
            Rect.fromLTWH(position.x + dir * 8, position.y, w, h),
          ),
        );
    if (velocity.x.abs() < 100 && !dayandi) return;
    final yon = dayandi ? dir : velocity.x.sign.toInt();
    // Rüzgârda, tahtada ve uçurumun önünde ↓ çömelmektir.
    if (windX.abs() > 1 || riding != null || !_onuDuz(yon)) return;
    _yuvarYon = yon;
    facing = _yuvarYon;
    _yuvarT = yuvarSure;
    yuvarlanma++;
    velocity.x = _yuvarYon * yuvarHiz;
    GameAudio.instance.play('land', volume: 0.35);
    game.dust(Vector2(center.x, position.y + h), count: 4);
  }

  /// Çizimdeki dönüş: bir tam takla.
  double get _taklaAcisi =>
      yuvarlaniyor ? 2 * math.pi * (1 - _yuvarT / yuvarSure).clamp(0, 1) : 0;

  // ---------------------------------------------------------------- hareket

  /// Üstünde gidilen kızak, fıçı (kizak.dart); yoksa null.
  Kizak? binek;
  double _binHiz = 0;

  void _updateNormal(double dt, int dir, bool up, bool down, bool jump) {
    final wasOnGround = onGround;
    final impact = velocity.y;
    // Çalkuyruk'un sırtında çömelinmez; at daha hızlı koşar.
    crouching = onGround && down && !game.onHorse;
    if (yuvarlaniyor) {
      crouching = true;
      dir = _yuvarYon;
    }
    if (crouching) sneaking = false;
    final maxSpeed = binek != null
        ? _binHiz
        : game.onHorse
        ? runSpeed * 1.4
        : yuvarlaniyor
        ? yuvarHiz
        : crouching
        ? crouchSpeed
        : (pushing ? pushSpeed : (sneaking ? sneakSpeed : runSpeed));
    // Salın üstünde yürümez; sal onu sırıkla taşır.
    final target = riding is Raft ? 0.0 : dir * maxSpeed;
    // Ağırlıklı hareket: yavaş hızlanır, ters yöne dönüşte daha sert frenler.
    final reversing =
        dir != 0 && velocity.x.sign == -dir && velocity.x.abs() > 10;
    var accel = onGround
        ? (dir == 0 ? 1300.0 : (reversing ? 1700.0 : 900.0))
        : 650.0;
    if (yuvarlaniyor) accel = 3000;
    // Buzda ayak tutmaz: hem hızlanmak hem durmak zordur.
    if (onGround && _onIce) accel *= 0.18;
    velocity.x = _approach(velocity.x, target, accel * dt);
    if (dir != 0 && dir != facing) {
      // Dönerken gövde bir an eski yöne yaslı kalır (ağırlık hissi).
      _leanS = -_leanS;
      _jarSwing.kick(2.5);
      if (onGround && velocity.x.abs() > 95 && !sneaking && !crouching) {
        final theme = game.level.def.theme;
        game.dust(
          Vector2(center.x, position.y + h),
          color: theme.snowy && !_icerde
              ? const Color(0xFFE8EEF4)
              : theme == LevelTheme.cistern && !_onWalkway
              ? const Color(0xFF9FC4C8)
              : null,
          count: 3,
        );
      }
    }
    if (dir != 0) facing = dir;
    _runPhase += velocity.x.abs() * dt * 0.075;
    // Adım döngüsü kat edilen yola bağlı: ayaklar yerde kaymaz.
    final speedFactor = (velocity.x.abs() / runSpeed).clamp(0.0, 1.0);
    // Koşarken adım daha uzun (biraz kayarak), ritim doğal kalır.
    if (onGround) _gait += velocity.x.abs() * dt / (16 + 26 * speedFactor);

    _coyote = onGround ? 0.1 : _coyote - dt;
    _flapCd -= dt;
    // Tulpar'ın sırtında: havada zıplamak kanat çırpmaktır.
    if (game.flying &&
        _jumpBuffer > 0 &&
        _coyote <= 0 &&
        _flapCd <= 0 &&
        !onGround) {
      _jumpBuffer = 0;
      _flapCd = 0.22;
      velocity.y = -jumpVelocity * 0.85;
      _stretchT = 0.13;
      _jumpCut = true;
      GameAudio.instance.play('glide', volume: 0.5, minGapMs: 120);
    }
    if (_jumpBuffer > 0 && _coyote > 0) {
      _jumpBuffer = 0;
      _coyote = 0;
      if (down && _standingOnOneWay()) {
        _dropThrough = 0.25;
        position.y += 2;
      } else {
        // Atın sıçrayışı çok daha yüksektir (yaklaşık iki katı).
        velocity.y = -jumpVelocity * (game.onHorse ? 1.42 : 1);
        _stretchT = 0.14;
        _jumpCut = false;
        if (!sneaking) {
          final theme = game.level.def.theme;
          game.dust(
            Vector2(center.x, position.y + h),
            color: theme.snowy && !_icerde
                ? const Color(0xFFE8EEF4)
                : theme == LevelTheme.cistern && !_onWalkway
                ? const Color(0xFF9FC4C8)
                : null,
            count: 3,
          );
        }
        GameAudio.instance.play('jump', volume: sneaking ? 0.3 : 0.6);
      }
      onGround = false;
    }
    if (!_jumpCut && !jump && velocity.y < 0) {
      velocity.y *= 0.45;
      _jumpCut = true;
    }
    if (velocity.y >= 0) _jumpCut = true;

    final vyBefore = velocity.y;
    // Kanatlar: havada zıplamayı basılı tutunca süzülür.
    final wasGliding = gliding;
    final inWind = level.windAt(center.x, center.y);
    // Rüzgâr akımında açık kanat kapanmaz: akım onu yukarı taşır.
    gliding =
        hasWings &&
        binek == null &&
        !onGround &&
        jump &&
        (velocity.y > -40 || inWind);
    if (gliding && !wasGliding) GameAudio.instance.play('glide', volume: 0.7);
    if (gliding) {
      velocity.y = math.min(velocity.y + gravity * 0.3 * dt, 75);
      velocity.x = _approach(
        velocity.x,
        dir * 205.0 -
            level.def.headwind * (1 + 0.8 * game.blizzard) * game.ruzgarPayi,
        500 * dt,
      );
    } else {
      velocity.y = math.min(velocity.y + gravity * dt, maxFall);
    }
    // Rüzgâr akımı yukarı iter; açık kanatları çok daha güçlü.
    if (inWind && !_inWind) {
      GameAudio.instance.play('gust', volume: 0.55, minGapMs: 2500);
      // Kar Yolu: Erzurum damlarında bacanın sıcak dumanı.
      if (level.def.theme.snowy) game.hint('chimney');
    }
    _inWind = inWind;
    if (inWind) {
      velocity.y = gliding
          ? math.max(velocity.y - 2600 * dt, -260)
          : velocity.y - 1100 * dt;
    }
    final wasPushing = pushing;
    pushing = false;
    _pushCrate = null;
    final wind = windX == 0
        ? 0.0
        : (crouching ? 0.0 : windX * (gliding ? 1.5 : (onGround ? 0.85 : 1.0)));
    windX = 0;
    _moveX((velocity.x + wind) * dt, dir);
    if (!wasPushing && pushing && _pushCrate != null) {
      final crate = _pushCrate!;
      final edge = facing > 0
          ? crate.position.x
          : crate.position.x + Crate.side;
      game.dust(Vector2(edge, crate.position.y + Crate.side), count: 4);
    }
    // Kare hızından bağımsız yörünge: yerçekimi/süzülme/rüzgâr ivmesi için
    // küçük bir düzeltme, her kare hızında 60 FPS'teki eğrinin aynısını
    // çizdirir (30 FPS'te zıplayış alçalmaz, 144'te yükselmez).
    final ay = dt > 0 ? (velocity.y - vyBefore) / dt : 0.0;
    _moveY(
      velocity.y * dt + ay * dt * (1 / 60 - dt) / 2,
      allowOneWay: _dropThrough <= 0,
    );

    // Sesler: koşarken adımlar, sert inişler. Tahta iskele daha çok gıcırdar.
    final quiet = sneaking || crouching;
    if (onGround && !wasOnGround) {
      // Her inişte hıza orantılı diz esnemesi; yüksekten inişte daha derin çöker.
      if (impact > 140) {
        _landDip = (impact / 720).clamp(0.08, 0.22);
      }
      // İnişte zeminden toz/su damlası kalkar.
      if (impact > 240) {
        // Taşta toz, karda kar tozu, sarnıcın ıslak taşında su damlası.
        final theme = game.level.def.theme;
        game.dust(
          Vector2(center.x, position.y + h),
          color: theme.snowy && !_icerde
              ? const Color(0xFFE8EEF4)
              : theme == LevelTheme.cistern && !_onWalkway
              ? const Color(0xFF9FC4C8)
              : null,
          count: (impact / 115).clamp(3, 7).round(),
        );
      }
      if (impact > 420 && !quiet) _noise(220);
      if (impact > 250) {
        GameAudio.instance.play(
          'land',
          volume: quiet ? 0.25 : (impact / 900).clamp(0.3, 1.0),
        );
      }
    }
    // Adımlar: ayak yere bastığı anda (yürüyüş döngüsünün her yarısında)
    // tek bir ses. Koşarken yüksek ve çevreye duyulur; parmak ucunda kısık
    // ve sessizdir.
    final halfStep = (_gait * 2).floor();
    if (onGround && halfStep != _lastHalfStep && velocity.x.abs() > 30) {
      final loud = !quiet && velocity.x.abs() > 105;
      final speedVol = (velocity.x.abs() / runSpeed).clamp(0.25, 1.0);
      GameAudio.instance.play(
        _onWalkway
            ? 'step_wood'
            : (level.def.theme.snowy && !_icerde ? 'step_snow' : 'step'),
        volume: quiet ? 0.12 : 0.55 * speedVol,
        minGapMs: 90,
      );
      if (loud && halfStep.isEven) _noise(_onWalkway ? 210 : 140);
      // Karda ayak izi: bir süre kalır, sonra kar örter.
      if (level.def.theme.snowy && !_icerde && !_onWalkway && !skiing) {
        game.world.add(
          Footprint(
            Vector2(center.x + facing * 3, position.y + h),
            halfStep.isEven,
          ),
        );
      }
    }
    _lastHalfStep = halfStep;

    if (!onGround && _grabCooldown <= 0 && _tryRope()) return;
    if (_grabCooldown <= 0 &&
        _vineAt(center.x, center.y) &&
        (up || (!onGround && velocity.y > -150))) {
      _enterVine();
      return;
    }
    if (!onGround &&
        velocity.y > -60 &&
        _grabCooldown <= 0 &&
        !down &&
        (dir == facing || up)) {
      _tryLedgeGrab();
    }
  }

  /// Karlı bölümde kapalı bir mekânın içinde.
  bool get _icerde => level.icMekanda(center.x, center.y);
  bool get _onWalkway => level.cellAt(center.x, position.y + h + 2) == '=';

  bool get _onIce {
    final r = ((position.y + h + 2) / kTile).floor();
    return level.isIce(((position.x + 2) / kTile).floor(), r) ||
        level.isIce(((position.x + w - 2) / kTile).floor(), r);
  }

  void _noise(double radius) {
    final feet = Vector2(center.x, position.y + h);
    game.makeNoise(feet, radius);
  }

  /// Hareketli katı nesneler: sandıklar ve kapalı kapılar.
  Iterable<PositionComponent> get _movingSolids sync* {
    for (final c in game.world.children) {
      if (c is Crate) yield c;
      if (c is Gate && c.solid) yield c;
      if (c is AlcakGecit) yield c;
    }
  }

  void _updateSwim(
    double dt,
    int dir,
    bool up,
    bool down,
    bool stroke,
    bool held,
    Offset stick,
  ) {
    var ix = dir.toDouble();
    var iy = ((down ? 1 : 0) - (up ? 1 : 0)).toDouble();
    // Dokunmatik çubuk: parmağın açısı olduğu gibi (sekiz yöne yuvarlanmaz);
    // hafif itişte yavaş yüzer.
    var power = 1.0;
    if (stick.distance > 0.15) {
      ix = stick.dx;
      iy = stick.dy;
      power = math.min(1.0, stick.distance * 1.4);
    }
    final len = math.sqrt(ix * ix + iy * iy);
    if (len > 0) {
      ix /= len;
      iy /= len;
      if (ix.abs() > 0.2) facing = ix.sign.toInt();
    }
    if (_flipRate != 0) _endFlip();
    dolphinBoost = math.max(0, dolphinBoost - dt);
    // Su yüzünde: başı dışarıda süzülür (nefes alır); yukarı basmak onu
    // sudan çıkarmaz, kulaç burada sudan çıkış hamlesidir. Aşağı basan
    // yeniden dalar.
    final line = level.surfaceAbove(center.x, center.y);
    final float = line == null ? 0.0 : line + 5 + math.sin(_anim * 2.4) * 1.2;
    // Hızla yükselen yüzeyde tutulmaz: sudan fırlar (yunus gibi).
    final atSurface =
        line != null &&
        iy <= 0 &&
        carrier == null &&
        center.y < float + 10 &&
        velocity.y < 30 &&
        velocity.y > -150;
    final accel = swimAccel * power * (dolphinBoost > 0 ? 1.5 : 1);
    velocity.x += ix * accel * dt;
    velocity.y += (atSurface ? 0 : iy) * accel * dt;
    if (atSurface) {
      {
        velocity.y +=
            ((float - center.y) * 6 - velocity.y) * math.min(1, dt * 8);
        if (stroke) {
          velocity.y = -560;
          _leapFrame = true;
          if (_stroke < 1) _idleStroke = 0;
          _stroke = 1;
          stroke = false;
          GameAudio.instance.play('splash', volume: 0.4, minGapMs: 300);
        }
      }
    }
    // Kulaç: bir öncekinin bacakları açılınca yenisi başlayabilir.
    if (stroke && _stroke > 0.5) {
      _stroke = 0;
      final sp = velocity.length;
      _strokeDir = len > 0
          ? Offset(ix, iy)
          : (sp > 20
                ? Offset(velocity.x / sp, velocity.y / sp)
                : Offset(facing.toDouble(), 0));
      if (_strokeDir.dx.abs() > 0.2) facing = _strokeDir.dx.sign.toInt();
    }
    if (_stroke < 1) {
      final before = _stroke;
      _stroke = math.min(1, _stroke + dt / strokeTime);
      if (_stroke >= 1) _idleStroke = 0;
      // İtiş: kolların çekişinde az, bacakların açılışında çok.
      double push(double t) =>
          0.2 * _ramp(t, 0.02, 0.36) + 0.8 * _ramp(t, 0.38, 0.62);
      final dv = (push(_stroke) - push(before)) * strokePush;
      velocity.x += _strokeDir.dx * dv;
      velocity.y += _strokeDir.dy * dv;
    }
    // Su direnci: kulaçtan sonra süzülüş uzun sürer, yavaşça söner.
    final drag = len > 0 ? 2.2 : 1.1;
    final k = math.exp(-drag * dt);
    velocity.scale(k);
    // Kendi itişiyle en çok bu hıza varır; dışarıdan gelen (sokma,
    // akıntı, kabarcık) itişleri yalnız su direnci söndürür.
    final sp = velocity.length;
    // Hızlı yüzüş: kulaçtan sonra atılış basılı tutuldukça.
    boosting = held && len > 0 && !atSurface && carrier == null;
    var cap = _stroke < 1 ? swimMax + strokePush * 0.8 : swimMax;
    if (boosting) {
      cap = math.max(cap, boostMax);
      if (sp < boostMax) {
        final d = len > 0 ? Offset(ix, iy) : _strokeDir;
        velocity.x += d.dx * swimAccel * 0.6 * dt;
        velocity.y += d.dy * swimAccel * 0.6 * dt;
      }
    }
    if (dolphinBoost > 0) cap += 110;
    if (len > 0 && sp > cap) {
      velocity.scale(1 - (1 - cap / sp) * math.min(1, dt * 6));
    }
    // Su hafifçe yukarı iter.
    if (len == 0) velocity.y -= 12 * dt;
    if (carrier == null) {
      _moveX(velocity.x * dt, 0);
      _moveY(velocity.y * dt, allowOneWay: false);
    }
    onGround = false;
    // Çizim: hızlandıkça gövde gidiş yönüne yatar; dururken dikleşir.
    final v = velocity.length;
    _kick += dt * (2.2 + v / 35);
    if (_stroke >= 1) {
      _idleStroke = (_idleStroke + dt * (2.2 + v / 35) * 0.18) % 1.0;
    }
    _swimGlide = approach(
      _swimGlide,
      ((v - 18) / 55).clamp(0.0, 1.0),
      dt,
      0.25,
    );
    final lx = velocity.x * facing;
    final target = v < 8 ? 0.2 : math.atan2(velocity.y, lx.abs()) + math.pi / 2;
    final aim = 0.2 + (target - 0.2) * _swimGlide;
    _swimPitch += (aim - _swimPitch) * (1 - math.exp(-dt * 5));
    _updateBubbles(dt);
  }

  static double _ramp(double t, double a, double b) {
    final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// Yüzerken: ağızdan ara ara nefes kabarcıkları, kulaçta ayaklardan iz.
  void _updateBubbles(double dt) {
    _breathT -= dt;
    final up = Offset(math.sin(_swimPitch) * facing, -math.cos(_swimPitch));
    final mouth = center + Vector2(up.dx, up.dy) * 11;
    if (_breathT <= 0) {
      _breathT = 1.6 + math.sin(_anim * 7) * 0.5;
      for (var i = 0; i < 6; i++) {
        _bubbles.add((
          mouth + Vector2((i % 3) * 1.6 - 1, -i * 2.0),
          -i * 0.10,
          0.7 + (i * 5 % 7) * 0.28,
        ));
      }
    }
    if (_stroke > 0.5 && _stroke < 0.75) {
      final feet = center - Vector2(up.dx, up.dy) * 14;
      if ((_anim * 30).floor() % 2 == 0) {
        _bubbles.add((feet + Vector2(math.sin(_anim * 40) * 3, 0), 0, 0.6));
      }
    }
    for (var i = _bubbles.length - 1; i >= 0; i--) {
      final (pos, age, size) = _bubbles[i];
      final a = age + dt;
      if (a > 2.4) {
        _bubbles.removeAt(i);
        continue;
      }
      if (a > 0) {
        pos.y -= (26 + size * 14) * dt;
        pos.x += math.sin(a * 5 + size * 3) * 6 * dt;
      }
      _bubbles[i] = (pos, a, size);
    }
  }

  /// Nefes: Sâye'nin çevresinde ince bir halka (dolu ve hiç azalmamışsa
  /// görünmez); azaldıkça kısalır, sona doğru kızarır ve atar.
  double _breathShown = 0;

  void _drawBreath(Canvas canvas) {
    final b = game.breath;
    final want = b < 0.98 || game.drowning > 0 ? 1.0 : 0.0;
    _breathShown += (want - _breathShown) * 0.08;
    if (_breathShown < 0.02) return;
    final c = Offset(w / 2, h / 2);
    final low = (1 - b / 0.3).clamp(0.0, 1.0);
    final pulse = low > 0 ? 0.5 + 0.5 * math.sin(_anim * 9) : 1.0;
    final r = 25.0 + low * pulse * 1.5;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = const Color(0xFF0A1A1C).withValues(alpha: 0.35 * _breathShown);
    canvas.drawCircle(c, r, base);
    final col = game.akNefes
        ? const Color(0xFFFFFFFF)
        : Color.lerp(const Color(0xFFCFF4EC), const Color(0xFFFF9A7A), low)!;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * b.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.2
        ..color = col.withValues(alpha: 0.8 * _breathShown),
    );
  }

  void _drawBubbles(Canvas canvas) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final shine = Paint();
    for (final (pos, age, size) in _bubbles) {
      if (age < 0) continue;
      final fade = (1 - age / 2.4).clamp(0.0, 1.0);
      final r = 0.9 + size * 1.1 + age * 0.25;
      final c = Offset(pos.x - position.x, pos.y - position.y);
      ring.color = const Color(0xFFDDF2F2).withValues(alpha: 0.55 * fade);
      canvas.drawCircle(c, r, ring);
      shine.color = const Color(0xFFFFFFFF).withValues(alpha: 0.5 * fade);
      canvas.drawCircle(c.translate(-r * 0.35, -r * 0.35), r * 0.28, shine);
    }
  }

  void _moveX(double dx, int dir) {
    if (dx == 0) return;
    position.x += dx;
    final r0 = ((position.y + 1) / kTile).floor();
    // Ayak hizasındaki birkaç piksellik basamak engel sayılmaz (çukura
    // oturmuş sandığın üstünden zemine çıkarken).
    final r1 = ((position.y + h - 4) / kTile).floor();
    final c = dx > 0
        ? ((position.x + w - 0.001) / kTile).floor()
        : (position.x / kTile).floor();
    for (var r = r0; r <= r1; r++) {
      if (!level.solid(c, r)) continue;
      position.x = dx > 0 ? c * kTile - w : (c + 1) * kTile;
      velocity.x = 0;
      return;
    }
    final ust = yuvarlaniyor ? h - yuvarBoy : 1.0;
    final me = Rect.fromLTWH(position.x, position.y + ust, w, h - 1 - ust);
    for (final o in _movingSolids) {
      final r = o.toRect();
      if (!r.overlaps(me)) continue;
      if (o is Crate && onGround && dir == dx.sign.toInt()) {
        _pushCrate ??= o;
        final overlap = dx > 0 ? me.right - r.left : me.left - r.right;
        if (o.push(overlap) != 0) {
          pushing = true;
          continue;
        }
      }
      position.x = dx > 0 ? r.left - w : r.right;
      velocity.x = 0;
      return;
    }
  }

  void _moveY(double dy, {bool allowOneWay = true}) {
    final prevBottom = position.y + h;
    position.y += dy;
    onGround = false;
    riding = null;
    final c0 = ((position.x + 1) / kTile).floor();
    final c1 = ((position.x + w - 1) / kTile).floor();
    if (dy > 0) {
      // Bu karede değilen yüzeylerden en yüksekteki (ilk değilen) seçilir:
      // büyük bir adımda (düşük FPS) hem bir hareketli tahtayı hem altındaki
      // zemini geçen ayak, tahtanın içine değil üstüne konar.
      double? best;
      Deck? bestDeck;
      final r = ((position.y + h - 0.001) / kTile).floor();
      final top = r * kTile;
      for (var c = c0; c <= c1; c++) {
        final ch = level.cell(c, r);
        if (ch == '#' ||
            (allowOneWay && ch == '=' && prevBottom <= top + 0.5)) {
          best = top.toDouble();
          break;
        }
      }
      // Hareketli kayalar ve asansör kefeleri: yalnızca üstten basılır.
      if (allowOneWay) {
        for (final d in game.world.children.whereType<Deck>()) {
          if (!d.active) continue;
          final rect = d.toRect();
          if (position.x + w - 2 <= rect.left || position.x + 2 >= rect.right) {
            continue;
          }
          if (d.catches(prevBottom, position.y + h) &&
              (best == null || rect.top < best)) {
            best = rect.top;
            bestDeck = d;
          }
        }
      }
      // Sandığın üstüne basar.
      for (final o in _movingSolids) {
        final rect = o.toRect();
        if (position.x + w - 1 <= rect.left || position.x + 1 >= rect.right) {
          continue;
        }
        if (prevBottom <= rect.top + 0.5 &&
            position.y + h >= rect.top &&
            (best == null || rect.top < best)) {
          best = rect.top;
          bestDeck = null;
        }
      }
      if (best != null) {
        position.y = best - h;
        velocity.y = 0;
        onGround = true;
        riding = bestDeck;
        return;
      }
    } else if (dy < 0) {
      final r = (position.y / kTile).floor();
      for (var c = c0; c <= c1; c++) {
        if (!level.solid(c, r)) continue;
        position.y = (r + 1) * kTile;
        velocity.y = 0;
        return;
      }
    }
  }

  bool _standingOnOneWay() {
    final r = ((position.y + h + 1) / kTile).floor();
    final c0 = ((position.x + 1) / kTile).floor();
    final c1 = ((position.x + w - 1) / kTile).floor();
    var oneWay = false;
    for (var c = c0; c <= c1; c++) {
      final ch = level.cell(c, r);
      if (ch == '#') return false;
      if (ch == '=') oneWay = true;
    }
    return oneWay;
  }

  // ------------------------------------------------------------- tutunma

  bool _free(int c, int r) {
    final ch = level.cell(c, r);
    return ch != '#' && ch != '=' && !_crumbleAt(c, r);
  }

  /// Yerinde duran kayan kaya bu hücrede mi: kenarına da tutunulur (kısa
  /// kalan sıçrayış kayayı kaçırıp uzun bir düşüşe dönmesin). Tutunmak
  /// kayayı sallamaz; üstüne çıkınca sallanır.
  bool _crumbleAt(int c, int r) {
    for (final d in game.world.children.whereType<CrumbleRock>()) {
      if (!d.active || !d.atRest) continue;
      final rc = (d.position.x / kTile).round();
      final rr = (d.position.y / kTile).round();
      if (rr == r && (c == rc || c == rc + 1)) return true;
    }
    return false;
  }

  // Görsel uzanış için kısa bir ileri bakış. Fizik, kenarı kendi
  // mevcut yakınlık kontrolüyle yakalamaya devam eder.
  Offset? _ledgeAhead() {
    if (state != PlayerState.normal ||
        onGround ||
        swimming ||
        skiing ||
        game.onHorse ||
        _grabCooldown > 0 ||
        velocity.x * facing < 25 ||
        velocity.y < -180 ||
        game.controls.down ||
        !(facing > 0 ? game.controls.right : game.controls.left)) {
      return null;
    }
    final edge = position.x + (facing > 0 ? w : 0);
    final probe = edge + facing * 18;
    final col = (probe / kTile).floor();
    final cx = (facing > 0 ? col : col + 1) * kTile;
    final dx = (cx - edge) * facing;
    if (dx < -0.1 || dx > 18) return null;
    final row = (position.y / kTile).round();
    final cy = row * kTile;
    if ((cy - position.y).abs() > 14 ||
        _free(col, row) ||
        !_free(col, row - 1) ||
        !_free(col, row - 2) ||
        !_free(col - facing, row))
      return null;
    return Offset(
      (cx - (position.x + w / 2)) * facing / _kuklaVisScale,
      (cy - (position.y + h)) / _kuklaVisScale,
    );
  }

  void _tryLedgeGrab() {
    // Atın sırtında kenara tutunulmaz.
    if (game.onHorse) return;
    final d = facing;
    final probeX = d > 0 ? position.x + w + 3 : position.x - 3;
    final c = (probeX / kTile).floor();
    final ownC0 = ((position.x + 1) / kTile).floor();
    final ownC1 = ((position.x + w - 1) / kTile).floor();
    final hand = position.y;
    for (var r = ((hand - 8) / kTile).ceil(); r * kTile <= hand + 16; r++) {
      if (_free(c, r) || !_free(c, r - 1) || !_free(c, r - 2)) continue;
      var clear = true;
      for (var oc = ownC0; oc <= ownC1; oc++) {
        if (!_free(oc, r) || !_free(oc, r - 1) || !_free(oc, r - 2)) {
          clear = false;
        }
      }
      if (!clear) continue;
      _setState(PlayerState.hang);
      _hangDir = d;
      _hangCol = c;
      _hangRow = r;
      _hangSway
        ..reset()
        ..kick((velocity.x * d * 0.03 + velocity.y * 0.012).clamp(-4.0, 6.0));
      velocity.setZero();
      onGround = false;
      final old = position.clone();
      position.setValues(
        d > 0 ? c * kTile - w : (c + 1) * kTile,
        r * kTile + 3,
      );
      _snapOff.add(old - position);
      return;
    }
  }

  void _updateHang(
    int dir,
    bool up,
    bool down,
    bool jumpPressed,
    bool upPressed,
  ) {
    // Tutunulan kayan kaya düştüyse eller boşta kalır.
    if (_free(_hangCol, _hangRow)) {
      _setState(PlayerState.normal);
      velocity.setZero();
      _grabCooldown = 0.35;
      return;
    }
    if (jumpPressed && dir == -_hangDir) {
      _setState(PlayerState.normal);
      facing = -_hangDir;
      velocity.setValues(-_hangDir * runSpeed, -jumpVelocity * 0.8);
      _jumpCut = false;
      _grabCooldown = 0.25;
      return;
    }
    if (down) {
      _setState(PlayerState.normal);
      velocity.setZero();
      _grabCooldown = 0.35;
      return;
    }
    final wantsUp =
        jumpPressed ||
        upPressed ||
        (up && _stateTime > 0.2) ||
        (dir == _hangDir && _stateTime > 0.35);
    if (!wantsUp) return;
    final tx = _hangDir > 0
        ? _hangCol * kTile + 2
        : (_hangCol + 1) * kTile - w - 2;
    final ty = _hangRow * kTile - h;
    if (level.rectSolid(tx, ty, tx + w, ty + h)) return;
    _climbFrom.setFrom(position);
    _climbTo.setValues(tx, ty);
    _setState(PlayerState.climbUp);
  }

  void _updateClimbUp() {
    const duration = 0.42;
    final t = (_stateTime / duration).clamp(0.0, 1.0);
    // Önce kollarla çekinir (hızlı başlar, kenara yaklaşınca yavaşlar),
    // yükselişin sonuna doğru beden kenarın üstüne kayar: iki hareket
    // birbirine karışır, köşe kırılmaz.
    double ease(double x) => x * x * (3 - 2 * x);
    final v = ease((t / 0.64).clamp(0.0, 1.0));
    final hx = ease(((t - 0.24) / 0.68).clamp(0.0, 1.0));
    position.setValues(
      _climbFrom.x + (_climbTo.x - _climbFrom.x) * hx,
      _climbFrom.y + (_climbTo.y - _climbFrom.y) * v,
    );
    if (t >= 1) {
      position.setFrom(_climbTo);
      velocity.setZero();
      onGround = true;
      _landDip = 0.10;
      _jumpBuffer = 0;
      _setState(PlayerState.normal);
    }
  }

  // ------------------------------------------------------------ sarmaşık

  bool _vineAt(double x, double y) => level.cellAt(x, y) == '|';

  void _enterVine() {
    final col = (center.x / kTile).floor();
    final oldX = position.x;
    position.x = col * kTile + kTile / 2 - w / 2;
    _snapOff.x += oldX - position.x;
    velocity.setZero();
    crouching = false;
    _setState(PlayerState.vine);
  }

  void _updateVine(double dt, int dir, bool up, bool down, bool jumpPressed) {
    if (dir != 0) facing = dir;
    if (jumpPressed) {
      _setState(PlayerState.normal);
      velocity.setValues(dir * runSpeed, -jumpVelocity * 0.85);
      _jumpCut = false;
      _grabCooldown = 0.3;
      return;
    }
    final vy = up ? -climbSpeed : (down ? climbSpeed : 0.0);
    _runPhase += vy.abs() * dt * 0.09;
    _climbPhase -= vy * dt * 0.18;
    final prevY = position.y;
    _moveY(vy * dt, allowOneWay: false);
    velocity.setZero();
    if (!_vineAt(center.x, position.y + h * 0.5)) {
      if (vy < 0) {
        position.y = prevY;
      } else {
        _setState(PlayerState.normal);
        _grabCooldown = 0.3;
        return;
      }
    }
    if (onGround && vy > 0) _setState(PlayerState.normal);
  }

  // -------------------------------------------------------------- kayak

  /// Kayarken gövdenin (ve tahtanın) açısı.
  double skiAngle = 0;
  double _skiSpeed = 0;

  /// Havada geçen süre (takla adı için).
  double _airTime = 0;

  /// Havadaki dönüş (radyan, takla sayımı için).
  double get skiAirSpin => _airSpin;

  /// Kayarken hız. Ak Kurt'un izi ve taklalar dışarıdan iter.
  double get skiSpeed => _skiSpeed;

  /// Takladan sonraki kut hızının üst sınırı: takla uçurumları ancak bu
  /// hızla aşılır (olağan en yüksek hız 640).
  static const double kutSpeed = 800;

  /// Kayakta zıplayış hızı (yukarı). Pist üreteci de aynısını kullanır
  /// (tools/generate_maps.py SKI_JUMP).
  static const double skiJump = 560;

  /// Zıplarken yamacın aşağı akışından kalan pay.
  static double _jumpBase(double vy) => vy < 0 ? vy : vy * 0.35;

  /// Takla dönüş hızı (radyan/sn): bir tam takla ~0,83 sn; takla
  /// rampasındaki uçuşa (en az 1,2 sn) rahatça sığar.
  static const double flipRate = 7.6;

  /// İnişte bedenle yamaç arasındaki açı bundan büyükse düşülür.
  static const double landTolerance = 1.35;

  /// Kayak bölümü başlarken ya da yeniden doğunca ilk hız: kayıt noktasından
  /// sıfırdan başlayan, ilerideki takla rampasında hızlanamıyordu.
  static const double skiStartSpeed = 380;
  bool _skiStarted = false;

  /// Kayan Sâye'ye ileri itiş (Ak Kurt'un izi, takla ödülü).
  void skiKick(double dv) {
    if (game.skiSurface == null) return;
    _skiSpeed = math.min(_skiSpeed + dv, kutSpeed);
  }

  bool _skiAir = false;
  double _airSpin = 0;
  SkiRail? _grind;

  /// Zıplama tamponu: sırtta bir anlığına havalanırken ya da inmeden hemen
  /// önce basılan zıplama yutulmasın (sırttaki kayanın üstünden atlanabilsin).
  double _skiJumpBuf = 0;

  /// Bu havalanışta zıplandı mı (sırttan havalanınca bir kez hakkı var).
  bool _skiJumped = false;

  void _skiJump(double th) {
    final vy = _skiSpeed * math.sin(th);
    _skiAir = true;
    onGround = false;
    _skiJumped = true;
    _skiJumpBuf = 0;
    _airSpin = 0;
    _airTime = 0;
    velocity.setValues(
      _skiSpeed * math.cos(th) + math.sin(th) * 60,
      // Yokuş aşağı akışın çoğu bırakılır: kayakçı ekranda da gerçekten
      // havalanır (Alto gibi yüksek, süzülür bir zıplayış).
      _jumpBase(math.min(vy, velocity.y)) - skiJump * (crouching ? 0.8 : 1),
    );
    GameAudio.instance.play('jump', volume: 0.6);
  }

  bool get skiing => game.skiSurface != null;

  static double _wrap(double a) {
    while (a > math.pi) {
      a -= 2 * math.pi;
    }
    while (a < -math.pi) {
      a += 2 * math.pi;
    }
    return a;
  }

  /// Sırttan havalanma: yamacın kırık çizgisinde bir köşe geçilirken,
  /// zemin 1/60 sn'lik bir uçuşun düşeceğinden 1,5 pikselden fazla aşağı
  /// kaçıyorsa kayakçı havalanır. Karar yalnızca köşelerde ve sabit bir
  /// zaman penceresiyle verilir; böylece 60, 120 ya da 144 Hz'de aynı sırtta,
  /// aynı hızda aynı sonuç çıkar.
  static bool _skiLiftsOff(
    SkiSurface s,
    double x,
    double nx,
    double vx,
    double g,
  ) {
    if (nx <= x) return false;
    // Köşeler sütun ortalarında: (i + 0.5) * kTile.
    final k = ((nx / kTile) - 0.5).floor();
    final vk = (k + 0.5) * kTile;
    if (!(vk > x && vk <= nx)) return false;
    const look = 1 / 60;
    final half = vx * look / 2;
    final before = s.at(vk - half);
    final atV = s.at(vk);
    final ahead = s.at(vk + half);
    if (before == null || atV == null || ahead == null) return false;
    final rate = (atV - before) / math.max(half, 0.001);
    final ballistic = before + rate * 2 * half + 0.5 * g * look * look;
    // Küçük tümsekler kaldırmaz (kayakçı kara yapışık kalır, zıplama boşa
    // gitmez); yalnız belirgin sırtlar ve rampa uçları havalandırır.
    return ahead > ballistic + 4.0;
  }

  /// Dağın soluğu: karşıdan eser ([guc] 0-1). Ayaktakini yavaşlatır,
  /// çömelen yarıp geçer. Büsbütün durdurmaz.
  void skiWind(double guc, double dt) {
    if (_skiAir) {
      velocity.x = math.max(150, velocity.x - 330 * guc * dt);
    } else if (!crouching && _skiSpeed > 170) {
      _skiSpeed = math.max(170, _skiSpeed - 620 * guc * dt);
    }
  }

  void _updateSki(double dt, int dir, bool jump, bool jumpPressed, bool down) {
    final s = game.skiSurface!;
    const g = 1500.0;
    if (!_skiStarted) {
      _skiStarted = true;
      _skiSpeed = math.max(_skiSpeed, skiStartSpeed);
      // Kayıt noktası karo hizasında: kayakçı karın üstüne oturtulur (yoksa
      // havada doğup düşüyordu).
      final y0 = s.at(center.x);
      if (y0 != null) {
        position.y = y0 - h;
        skiAngle = s.slope(center.x);
        _skiAir = false;
      }
    }
    _skiJumpBuf = jumpPressed ? 0.22 : math.max(0, _skiJumpBuf - dt);
    facing = 1;
    // Aşağı: kayağın üstünde toparlanır; hava az tutar, ışığı örtülür,
    // başı alçalır (fenerli ipin altından geçer) ama sıçrayışı kısalır.
    crouching =
        down && !_skiAir && (level.def.skiRun?.ropes.isNotEmpty ?? false);
    sneaking = false;
    onGround = false;
    final rail = _grind;
    if (rail != null) {
      // Kütüğün üstünde kayar: sürtünme yok.
      position.x += _skiSpeed * dt;
      position.y = rail.top - h;
      skiAngle += (0 - skiAngle) * math.min(1, dt * 12);
      onGround = true;
      velocity.setValues(_skiSpeed, 0);
      if (jumpPressed) {
        _grind = null;
        _skiAir = true;
        _airTime = 0;
        game.skiFx?.trick(S.of('trickRail'));
        velocity.setValues(_skiSpeed, -skiJump);
        GameAudio.instance.play('jump', volume: 0.6);
      } else if (center.x > rail.position.x + rail.size.x) {
        _grind = null;
        _skiAir = true;
        _airTime = 0;
        game.skiFx?.trick(S.of('trickRail'));
      }
      _gait += _skiSpeed * dt / 40;
      return;
    }
    if (!_skiAir) {
      final x = center.x;
      final ground = s.at(x);
      if (ground == null) {
        _skiAir = true;
        velocity.setValues(
          _skiSpeed * math.cos(skiAngle),
          _skiSpeed * math.sin(skiAngle),
        );
      } else {
        final th = s.slope(x);
        // Takladan sonra kut: altın hız, rüzgâr direnci tutmaz.
        final kut = (game.skiFx?.kut ?? 0) > 0;
        var a = g * 0.55 * math.sin(th) * (game.inMagnet(x) ? -1.4 : 1.0);
        a -=
            _skiSpeed * (crouching ? 0.05 : 0.12) +
            (kut
                ? 0
                : (crouching ? 0.00019 : 0.00035) *
                      _skiSpeed *
                      _skiSpeed.abs());
        // Yavaşken sopalarla güçlü itiş: en dik yokuşa da ağır ağır
        // tırmanılır, hiçbir vadide sıkışıp kalınmaz.
        if (dir > 0 && _skiSpeed < 300) a += _skiSpeed < 140 ? 760 : 280;
        if (dir < 0) a -= 460 * (_skiSpeed >= 0 ? 1 : -1);
        if (game.inMagnet(x)) a -= 180;
        if (kut) a += 260;
        _skiSpeed = (_skiSpeed + a * dt).clamp(
          -180.0,
          kut ? kutSpeed : (crouching ? 730.0 : 640.0),
        );
        final nx = x + _skiSpeed * math.cos(th) * dt;
        // Kar hizasındaki kütüğe kayarak çıkar.
        for (final r in game.world.children.whereType<SkiRail>()) {
          if (nx > r.position.x &&
              nx < r.position.x + r.size.x &&
              (r.top - ground).abs() < 10) {
            _grind = r;
            _skiSpeed = math.max(_skiSpeed, 160);
            position.y = r.top - h;
            return;
          }
        }
        final ny = s.at(nx);
        final vy = _skiSpeed * math.sin(th);
        if (ny == null || _skiLiftsOff(s, x, nx, _skiSpeed * math.cos(th), g)) {
          // Sırttan havalanır.
          _skiAir = true;
          _skiJumped = false;
          _airSpin = 0;
          _airTime = 0;
          velocity.setValues(_skiSpeed * math.cos(th), vy);
        } else {
          position.setValues(nx - w / 2, ny - h);
          skiAngle += (th - skiAngle) * math.min(1, dt * 18);
          onGround = true;
          velocity.setValues(_skiSpeed * math.cos(th), vy);
          _gait += _skiSpeed.abs() * dt / 40;
          if (_skiJumpBuf > 0) {
            velocity.y = vy;
            _skiJump(th);
          }
        }
      }
    }
    if (_skiAir) {
      // Sırttan yeni havalanmış, kar hâlâ ayağının dibinde: zıplama sayılır.
      if (_skiJumpBuf > 0 && !_skiJumped && _airTime < 0.2) {
        // Uçurumun dudağından yeni ayrıldıysa (altı boş) da sayılır: kenara
        // geç kalan zıplama yutulmasın.
        final under = s.at(center.x);
        if ((under == null && _airTime < 0.12) ||
            (under != null && under - (position.y + h) < 16)) {
          _skiSpeed = velocity.x.abs() > 0 ? velocity.length : _skiSpeed;
          _skiJump(s.slope(center.x));
        }
      }
      _airTime += dt;
      velocity.y = math.min(velocity.y + g * dt, 900);
      position.add(velocity * dt);
      // Bırakılan taklanın kaçta kaçı dönüldü: dörtte üçü geçtiyse kendi
      // tamamlanır (tuşu biraz erken bırakan ters inmesin).
      final turn = (_airSpin / (2 * math.pi)) % 1.0;
      final finishing = !jump && _airSpin > 0 && turn > 0.62;
      if (jump || finishing) {
        // Basılı tutunca geriye takla.
        final step = flipRate * dt;
        final left = (1 - turn) * 2 * math.pi;
        final d = finishing ? math.min(step, left + 1e-4) : step;
        skiAngle -= d;
        _airSpin += d;
      } else {
        // Takla atmıyorsa beden, ineceği yamaca kendiliğinden hizalanır.
        skiAngle = _wrap(skiAngle);
        final below = s.at(center.x + velocity.x * 0.15);
        final target = below == null
            ? math.atan2(velocity.y, velocity.x) * 0.5
            : s.slope(center.x + velocity.x * 0.15);
        skiAngle += (target - skiAngle) * math.min(1, dt * 5);
      }
      // Kütüğe konar.
      for (final r in game.world.children.whereType<SkiRail>()) {
        final feet = position.y + h;
        if (velocity.y > 0 &&
            center.x > r.position.x &&
            center.x < r.position.x + r.size.x &&
            feet >= r.top &&
            feet - velocity.y * dt <= r.top + 2) {
          _grind = r;
          _skiSpeed = math.max(velocity.x, 160);
          _skiAir = false;
          position.y = r.top - h;
          GameAudio.instance.play('creak', volume: 0.6);
          return;
        }
      }
      final ground = s.at(center.x);
      // Uçurumun karşı duvarına çarpma: bir önceki karede boşluğun
      // üstündeydi ve ayakları kenarın epey altında: kenara çıkamaz, geri
      // seker ve düşer.
      if (ground != null &&
          position.y + h > ground + 14 &&
          s.at(center.x - velocity.x * dt) == null) {
        position.x -= velocity.x * dt + 2;
        velocity.setValues(
          -math.min(80.0, velocity.x.abs() * 0.15),
          velocity.y,
        );
        _airSpin = 0;
        GameAudio.instance.play('land', volume: 0.6);
      } else if (ground != null && position.y + h >= ground) {
        final th = s.slope(center.x);
        final diff = _wrap(skiAngle - th);
        if (diff.abs() < landTolerance) {
          // İnişte hız büyük ölçüde korunur (yokuşa inen durmasın).
          _skiSpeed = math.max(
            velocity.x * math.cos(th) + velocity.y * math.sin(th),
            velocity.x * 0.9,
          );
          final flips = (_airSpin / (2 * math.pi) + 0.15).floor();
          final fx = game.skiFx;
          if (flips > 0) {
            _skiSpeed += 60.0 * flips;
            fx?.trick(
              flips == 1
                  ? S.of('trickFlip')
                  : flips == 2
                  ? S.of('trickFlip2')
                  : S.of('trickFlipN').replaceAll('{n}', '$flips'),
              weight: flips,
              flip: true,
            );
          } else if (_airTime > 1.1) {
            fx?.trick(S.of('trickAir'));
          }
          _airTime = 0;
          _airSpin = 0;
          _skiAir = false;
          skiAngle = th;
          position.y = ground - h;
          GameAudio.instance.play('land', volume: 0.7);
        } else {
          die();
          return;
        }
      }
      if (position.y > level.pixelHeight + 80) die(fell: true);
      // Uçurumun dibine düştü: kenarların epey altına inince karanlık
      // yutar (dipsiz boşlukta uzun uzun düşmesin).
      if (ground == null) {
        double? edge;
        for (var k = 1; k < 30 && edge == null; k++) {
          edge = s.at(center.x + k * kTile) ?? s.at(center.x - k * kTile);
        }
        if (edge != null && position.y > edge + 260) die(fell: true);
      }
    }
    for (final r in game.world.children.whereType<SkiRock>()) {
      // Kayanın sert çekirdeği: yanına ya da tepesine sürtünmek affedilir
      // (zıplama penceresi telefonda da yakalanabilsin).
      final rr = r.toRect();
      final core = Rect.fromLTRB(
        rr.left + 7,
        rr.top + 8,
        rr.right - 7,
        rr.bottom,
      );
      if (core.overlaps(toRect().deflate(2))) {
        die();
        return;
      }
    }
  }

  // ---------------------------------------------------------------- ip

  /// Tutunulan ip ve sarkaç durumu: açı (dikeyden), açısal hız, ipteki yer.
  SwingRope? rope;
  double ropeAngle = 0;
  double _ropeOmega = 0;
  double _ropeD = 0;

  /// İpteki açısal hız (sağa salınım artı).
  double get ropeOmega => _ropeOmega;

  /// Kenara tutununca beden gelen hızla bir kez savrulur, sonra durulur.
  final _hangSway = Spring(stiffness: 30, damping: 3.2);

  /// Sarmaşıkta tırmanma evresi: yukarı artar, aşağı azalır (eller ve
  /// ayaklar sırayla tutar).
  double _climbPhase = 0;

  /// Bağlantıdan ellere uzaklık (ipin hangi boğumunda tutunulduğu).
  double get ropeDistance => _ropeD;

  /// İpte beden ellerin altında asılı: ipin açısına bir yayla, geç uyar
  /// (yön değişiminde bacaklar bir an geride kalır).
  final _swingBody = Spring(stiffness: 55, damping: 6.5);

  /// Ellerin dünyadaki yeri (ipe tutunurken).
  Vector2 get hand => Vector2(center.x, position.y + 6);

  /// Az önce bırakılan ip: bırakınca zincir elin hızıyla aynı yöne savrulur,
  /// yanından geçerken yeniden yakalanmasın. Yere basınca ya da başka ipe
  /// tutununca (veya bir süre geçince) yine tutulabilir.
  SwingRope? _lastRope;
  double _lastRopeT = 0;

  bool _tryRope() {
    for (final r in game.world.children.whereType<SwingRope>()) {
      if (r.holder != null) continue;
      if (r == _lastRope) continue;
      final d = hand - r.anchor;
      final len = d.length;
      if (len < 30 || len > r.length + 6 || d.y < 0) continue;
      // İpin o anki biçimine (boğumlarına) uzaklık.
      final along = r.grabAt(hand);
      if (along == null || along < 26) continue;
      rope = r;
      r.holder = this;
      _lastRope = null;
      ropeAngle = math.atan2(d.x, d.y);
      _swingBody.reset(ropeAngle);
      _ropeD = len.clamp(36.0, r.length);
      final tangent = Vector2(math.cos(ropeAngle), -math.sin(ropeAngle));
      _ropeOmega = velocity.dot(tangent) / _ropeD;
      velocity.setZero();
      gliding = false;
      _setState(PlayerState.swing);
      GameAudio.instance.play('creak', volume: 0.5);
      return true;
    }
    return false;
  }

  void _updateSwing(double dt, int dir, bool up, bool down, bool jumpPressed) {
    final r = rope;
    if (r == null || !r.isMounted) {
      _setState(PlayerState.normal);
      return;
    }
    // Sarkaç: yerçekimi, salınıma güç katan girdi, hafif sönüm. Küçük, sabit
    // adımlarla hesaplanır: salınım kare hızından bağımsız aynı kalır.
    final g = gravity * 0.55;
    final prevAngle = ropeAngle;
    final steps = math.max(1, (dt * 120).ceil());
    final h = dt / steps;
    for (var i = 0; i < steps; i++) {
      var alpha = -(g / _ropeD) * math.sin(ropeAngle);
      // Sallanmayı büyütmek: bacaklarla pompalamak gibi. Aşağıda ve gidiş
      // yönünde etkili, uçlarda etkisiz (ip uçta kendiliğinden hızlanmaz).
      if (dir != 0) {
        final along = dir * _ropeOmega >= -0.05 ? 1.0 : 0.35;
        alpha += dir * 2.9 * math.max(0.0, math.cos(ropeAngle * 1.25)) * along;
      }
      _ropeOmega += alpha * h;
      _ropeOmega *= 1 - 0.18 * h;
      if (up) {
        _ropeD = math.max(36, _ropeD - 80 * h);
      } else if (down) {
        _ropeD = math.min(r.length, _ropeD + 80 * h);
      } else if (_ropeD < r.length * 0.65) {
        // Yukarıdan yakalayan ipte biraz aşağı kayar: salınım uzar.
        _ropeD = math.min(r.length * 0.65, _ropeD + 110 * h);
      }
      ropeAngle += _ropeOmega * h;
      // Tepede ip gevşer: salınım orada yumuşakça durup geri döner.
      if (ropeAngle.abs() > 1.3 && ropeAngle * _ropeOmega > 0) {
        _ropeOmega *= 1 - math.min(1.0, (ropeAngle.abs() - 1.3) * 40 * h * 60);
      }
      ropeAngle = ropeAngle.clamp(-1.45, 1.45);
    }
    _placeOnRope(r);
    // Kayaya çarparsa geri sekip durur.
    if (_hitsSolid()) {
      ropeAngle = prevAngle;
      _ropeOmega *= -0.3;
      _placeOnRope(r);
    }
    // Yalnızca oyuncu yön verince döner (her salınım ucunda titremesin).
    if (dir != 0) facing = dir;
    _runPhase += _ropeOmega.abs() * dt;
    if (jumpPressed) {
      // Bırakış: ipin hızıyla savrulur, biraz da yukarı.
      final tangent = Vector2(math.cos(ropeAngle), -math.sin(ropeAngle));
      velocity
        ..setFrom(tangent * (_ropeOmega * _ropeD * 1.08))
        ..y -= 260;
      r.release(ropeAngle, _ropeOmega);
      _lastRope = r;
      _lastRopeT = 1.2;
      rope = null;
      _grabCooldown = 0.35;
      _jumpCut = false;
      GameAudio.instance.play('jump', volume: 0.5);
      _setState(PlayerState.normal);
    }
  }

  void _placeOnRope(SwingRope r) {
    final h0 =
        r.anchor + Vector2(math.sin(ropeAngle), math.cos(ropeAngle)) * _ropeD;
    position.setValues(h0.x - w / 2, h0.y - 6);
  }

  bool _hitsSolid() {
    final c0 = ((position.x + 1) / kTile).floor();
    final c1 = ((position.x + w - 1) / kTile).floor();
    final r0 = ((position.y + 1) / kTile).floor();
    final r1 = ((position.y + h - 1) / kTile).floor();
    for (var c = c0; c <= c1; c++) {
      for (var r = r0; r <= r1; r++) {
        if (level.solid(c, r)) return true;
      }
    }
    return false;
  }

  // --------------------------------------------------------------- ölüm

  void _checkHazards() {
    final bottom = position.y + h;
    final r = ((bottom - 1) / kTile).floor();
    final c0 = ((position.x + 3) / kTile).floor();
    final c1 = ((position.x + w - 3) / kTile).floor();
    for (var c = c0; c <= c1; c++) {
      final ch = level.cell(c, r);
      if (ch == '^' && bottom > r * kTile + 14) {
        die();
        return;
      }
      if (ch == 'w' && bottom > r * kTile + 12) {
        die(fell: true);
        return;
      }
    }
    if (position.y > level.pixelHeight + 80) die(fell: true);
  }

  /// Son ölümün nedeni: yakalanma ışıkla, Karabasan karanlıkla anlatılır.
  DeathCause deathCause = DeathCause.hazard;

  void die({bool fell = false, DeathCause cause = DeathCause.hazard}) {
    if (isDead) return;
    deathCause = cause;
    if (cause == DeathCause.light) game.fenereYakalandi();
    _golgesindenCik();
    final water = level.cellAt(center.x, position.y + h + 4) == 'w';
    if (water) deathCause = DeathCause.water;
    // Her ölümde aynı hüzünlü ney cümlesi; nedenin kendi sesi de üstüne
    // (ışıkla yakalanmada cam sesi, fener ışığı taşınca gelir).
    GameAudio.instance.play('death');
    final own = switch (deathCause) {
      DeathCause.water => 'splash',
      DeathCause.dark => 'breath',
      DeathCause.stone => 'grind',
      _ => null,
    };
    if (own != null) GameAudio.instance.play(own, volume: 0.7);
    _fell = fell;
    crouching = false;
    velocity.x = 0;
    _setState(PlayerState.dead);
  }

  void _updateDead(double dt) {
    if (_fell) {
      velocity.y = math.min(velocity.y + gravity * dt, maxFall);
      position.y += velocity.y * dt;
    } else {
      velocity.y = math.min(velocity.y + gravity * dt, maxFall);
      _moveY(velocity.y * dt);
    }
    final report = _fell ? 0.1 : (deathCause == DeathCause.light ? 0.12 : 0.6);
    if (!_deathReported && _stateTime > report) {
      _deathReported = true;
      game.onPlayerDied();
    }
  }

  static double _approach(double v, double target, double delta) =>
      v < target ? math.min(v + delta, target) : math.max(v - delta, target);

  // -------------------------------------------------------------- çizim
  //
  // Geçici karakter: koyu silüetli bir çocuk, ışığı gözlerinde. Profesyonel
  // çizimle değiştirilecek.

  static final _body = Paint()
    ..color = kInk
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  static final _fill = Paint()..color = kInk;

  /// Geliştirici modunda V ile değişir: gözleri parlayan çocuk ya da
  /// ateşböceği kavanozlu çocuk.
  static bool jarStyle = true;

  /// Kavanozsuz çizim (yalnız önizleme aracı: açılış perdesindeki Sâye
  /// tasviri, kavanozu henüz edinmemiş Sâye).
  static bool debugNoJar = false;

  /// Ayak ışığısız çizim (yalnız önizleme aracı: perdeye taşınan kareler).
  static bool debugBare = false;

  /// Kenar ışığı geçişi: yalnızca siluet çizilir; ışıklar, kavanoz ve
  /// kanatlar atlanır.
  static bool _rimPass = false;

  // Hâller arası geçiş: her hâl (duruş, çömelme, itme, tutunma, sarkma...)
  // kendi pozunu hesaplar; hâl değişince poz bir karede atlamasın diye son
  // çizilen duruş dünyadaki yeriyle saklanır, yeni hâlin pozuna kısa bir
  // sürede yumuşakça geçilir (geçiş bitince poz tam yenisidir: basan ayak
  // kaymaz).
  int _poseMode = -1;
  double _blendStart = 0;
  double _blendDur = 0.15;
  _Pose? _blendFrom;
  _Pose? _lastPose;

  /// Kavanozun örtülmesi (çömelince, saklanınca) yavaşça.
  double _shieldS = 0;

  /// Pozu belirleyen hâl: değişince geçiş başlar (yürüyüş, havaya kalkış
  /// kendi içinde zaten yumuşak).
  int get _poseKey =>
      state.index * 32 +
      (crouching ? 1 : 0) +
      (pushing ? 2 : 0) +
      (sneaking ? 4 : 0) +
      (swimming ? 8 : 0) +
      (skiing ? 16 : 0);

  /// Geçişin süresi: tutunurken kavrayış çabuk, çömelip kalkmak, suya
  /// girmek daha yavaş.
  double _blendFor(int from, int to) {
    final a = from ~/ 32, b = to ~/ 32;
    if (b == PlayerState.hang.index) return 0.08;
    if (a == PlayerState.hang.index && b == PlayerState.climbUp.index) {
      return 0.06;
    }
    if (b == PlayerState.dead.index) return 0.08;
    if ((from ^ to) & 8 != 0) return 0.25;
    if ((from ^ to) & 1 != 0) return to & 1 != 0 ? 0.16 : 0.14;
    return 0.15;
  }

  // Çizimler 18x40'lık bir gövde için yapıldı; küçük çocuğa ölçeklenir.
  static const double _artW = 18;
  static const double _artH = 40;
  static const double _artScale = h / _artH;

  /// Sâye'nin gölgeleri: ayağının dibinde yere düşen yumuşak leke (havadayken
  /// iniş yerini gösterir, yere yaklaştıkça koyulaşır) ve kavanozun ışığıyla
  /// arkasındaki duvara uzanan silueti.
  void _drawShadows(Canvas canvas) {
    // Zemin: ayağın altındaki ilk dolu kare ya da iskele (en çok 6 kare).
    double? ground;
    if (onGround) {
      ground = h;
    } else {
      final feet = position.y + h;
      final r0 = (feet / kTile).floor();
      for (var r = r0; r <= r0 + 6; r++) {
        final ch = level.cell((center.x / kTile).floor(), r);
        if (ch == '#' || ch == '=' || ch == 'w' || ch == '-') {
          final top = r * kTile.toDouble();
          if (top >= feet - 1) ground = top - position.y;
          break;
        }
      }
    }
    if (ground != null) {
      final drop = (ground - h).clamp(0.0, 6 * kTile);
      final k = 1 - drop / (6 * kTile);
      final width = (18 + 8 * k) * (crouching ? 1.2 : 1);
      // Bulanıklaştırma yerine yumuşak geçişli elips (telefonda ucuz).
      final c = Offset(w / 2, ground + 0.5);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1, (4.5 * k + 1.5) / width);
      canvas.drawCircle(
        Offset.zero,
        width / 2,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            width / 2,
            [
              const Color(0xFF000000).withValues(alpha: 0.62 * k),
              const Color(0xFF000000).withValues(alpha: 0.3 * k),
              const Color(0x00000000),
            ],
            const [0, 0.55, 1],
          ),
      );
      canvas.restore();
    }
    _wallShadow(canvas);
  }

  // ------------------------------------------------------- duvardaki gölge
  //
  // Kavanoz önde, Sâye'nin gölgesi arkasındaki duvara iri ve dağınık düşer:
  // perdeye vuran bir izdüşüm. Korku anlarında gölge kendi aklıyla davranır:
  // geriden gelir ya da Sâye'den ayrılıp gider, durup döner, geri koşar.

  _ShadowMood _mood = _ShadowMood.follow;
  double _moodT = 0;
  // Gölgenin dünyadaki ayak noktası (ayrıldığında) ve yönü.
  double _shadowX = 0;
  double _shadowY = 0;
  int _shadowFacing = 1;
  double _shadowGait = 0;
  double _shadowFade = 1;
  // Geriden gelme için son konumlar (zaman, x, y).
  final _trail = <(double, double, double)>[];

  // ------------------------------------------------- gönderilen gölge
  // Gölge taşında ↑ ya da gölge hakkıyla: gölge Sâye'den ayrılır ve oyuncu
  // onu yürütür; Sâye olduğu yerde donar, savunmasızdır. Gölge yürür,
  // zıplar; duvarda durur, parmaklıktan ve gölge yarığından geçer; Sâye'den
  // en çok [_ip] uzaklaşır (ip gerildikçe solar). Kandilci feneri
  // değerse ya da uçuruma, dikene düşerse dağılıp döner. Değdiği kolu çeker.
  // ↑ ya da gölge düğmesi gölgeyi olduğu yerde bırakır: birkaç saniye
  // oyalanır (Kandilciyi oyalar, eşiği basılı tutar), denetim Sâye'ye döner.

  static const double _steerSpeed = 130;
  static const double _steerJump = 500;
  static const double _tether = 12 * kTile;

  /// Gölgenin ipi; tasvir odasında odanın sonuna dek uzanır (Kandilci
  /// nerede olursa olsun yetişilsin).
  double get _ip =>
      level.def.gizlilik.agirKollar.any((k) {
        final d = (k.$1 + 3) * kTile - center.x;
        return d > 0 && d < 28 * kTile && (k.$2 * kTile - center.y).abs() < 96;
      })
      ? 28 * kTile
      : _tether;
  static const double _steerMax = 12;
  static const double _sentLinger = 5.5;
  // 0 oyuncu yürütür, 1 bırakıldı (oyalanır), 2 döner, 3 Kandilci'nin
  // gölgesinde (oyuncu Kandilci'yi yürütür)
  int _sentPhase = 0;

  /// Gölge kendiliğinden döndü: oyuncu yönü bir an bırakana dek Sâye
  /// yürümez (gölgeyi yürüten parmak onu Kandilci'nin önüne sürmesin).
  bool _yonBirak = false;

  /// Gölgesine girilen Kandilci ve kalan süre.
  Guard? _tutulan;
  Guard? get tutulan => _tutulan;
  static const double tasvirSure = 9;
  double _tutT = 0;
  double _isBitti = -1;
  double get tasvirKalan =>
      _tutulan == null ? 0 : (1 - _tutT / tasvirSure).clamp(0.0, 1.0);

  void _golgesineGir(Guard g) {
    _tutulan = g;
    _tutT = 0;
    _isBitti = -1;
    _sentPhase = 3;
    _shadowFade = 0;
    g.tut();
    game.markEvent('tasvir');
    GameAudio.instance.play('murmur', volume: 0.6);
    game.dust(
      Vector2(_shadowX, _shadowY - 24),
      color: const Color(0xFF1A1420),
      count: 10,
    );
  }

  /// Ağır kol indi: iş bitti, denetim az sonra kendiliğinden Sâye'ye döner.
  void tasvirIsiBitti() => _isBitti = _tutT + 0.35;

  void _golgesindenCik() {
    final g = _tutulan;
    if (g == null) return;
    _tutulan = null;
    g.birak();
    _shadowX = g.center.x;
    _shadowY = g.position.y + Guard.gh;
    _sentPhase = 2;
    _sentHold = _moodT;
    GameAudio.instance.play('glide', volume: 0.4);
  }

  double _sentHold = 0;
  double _sentLook = 0;
  double _shVy = 0;
  bool _shGround = true;
  bool _steerMoving = false;
  double _returnAt = -1;

  /// Gölge gönderildi (dönene dek).
  bool get shadowSent => _mood == _ShadowMood.sent;

  /// Oyuncu gölgeyi yürütüyor (Sâye donuk).
  bool get steeringShadow => shadowSent && (_sentPhase == 0 || _sentPhase == 3);

  /// Gölge Kandilciyi oyalayabilir mi (yürürken ve dururken; dönerken değil).
  bool get shadowLures => shadowSent && _sentPhase < 2;

  /// Gönderilen gölgenin ayak noktası (dünya).
  Vector2 get shadowFeet => Vector2(_shadowX, _shadowY);

  void sendShadow() {
    if (isDead || shadowSent) return;
    _mood = _ShadowMood.sent;
    _moodT = 0;
    _sentPhase = 0;
    _sentSeen = false;
    _sentHold = 0;
    _shVy = 0;
    _shGround = true;
    _steerMoving = false;
    _returnAt = -1;
    _shadowX = center.x + facing * 12;
    _shadowY = position.y + h;
    _shadowFacing = facing;
    _shadowFade = 1;
  }

  /// Yürütülen gölgeyi olduğu yerde bırakır: oyalanır, sonra döner.
  void releaseShadow() {
    if (!steeringShadow) return;
    if (_tutulan != null) {
      _golgesindenCik();
      return;
    }
    _sentPhase = 1;
    _sentLook = 0;
    final onPlate = game.world.children.whereType<ShadowPlate>().any(
      (k) => k.pressed,
    );
    _sentHold =
        _moodT +
        (onPlate ? ShadowPlate.hold : _sentLinger) +
        (_sentSeen ? 1.5 : 0);
    GameAudio.instance.play('glide', volume: 0.3);
  }

  /// Bırakılan gölgeyi hemen geri çağırır (gölge düğmesi).
  void recallShadow() {
    if (!shadowSent || _sentPhase != 1) return;
    _sentPhase = 2;
    _sentHold = _moodT;
  }

  /// Gölge dağılır (ışık değdi, düştü): hemen Sâye'ye akar.
  void _shatterShadow() {
    _sentPhase = 2;
    _sentHold = _moodT;
    _yonBirak = true;
    GameAudio.instance.play('fizzle', volume: 0.5);
    game.dust(
      Vector2(_shadowX, _shadowY - 24),
      color: const Color(0xFF1A1420),
      count: 8,
    );
  }

  bool _shadowSolid(double x, double y) =>
      level.cellAt(x, y) == '#' && !level.shadowCrackAt(x, y);

  bool _shadowFloor(double x, double y) {
    final c = level.cellAt(x, y);
    return c == '#' || c == '=' || c == '-' || level.shadowBridgeAt(x, y);
  }

  /// Oyuncunun girdisiyle gölgeyi yürütür.
  void _steerShadow(double dt, int dir, bool jumpPressed) {
    _steerMoving = false;
    if (dir != 0) {
      _shadowFacing = dir;
      final step = dir * _steerSpeed * dt;
      final nx = _shadowX + step + dir * 7;
      if (!_shadowSolid(nx, _shadowY - 12) &&
          !_shadowSolid(nx, _shadowY - 40)) {
        final want = _shadowX + step;
        // İp: Sâye'den en çok [_ip]; geri gelmek her zaman serbest.
        if ((want - center.x).abs() <= _ip ||
            (want - center.x).abs() < (_shadowX - center.x).abs()) {
          _shadowX = want;
          _steerMoving = true;
          if (_shGround) _shadowGait += step.abs() / 30;
        }
      }
    }
    if (jumpPressed && _shGround) {
      _shVy = -_steerJump;
      _shGround = false;
      GameAudio.instance.play('glide', volume: 0.22, minGapMs: 200);
    }
    if (_shGround && !_shadowFloor(_shadowX, _shadowY + 4)) _shGround = false;
    if (!_shGround) {
      _shVy = math.min(900, _shVy + 1900 * dt);
      final ny = _shadowY + _shVy * dt;
      if (_shVy < 0) {
        if (_shadowSolid(_shadowX, ny - 44)) {
          _shVy = 0;
        } else {
          _shadowY = ny;
        }
      } else {
        final top = (ny / kTile).floor() * kTile.toDouble();
        if (_shadowY <= top + 0.5 &&
            ny >= top &&
            _shadowFloor(_shadowX, top + 4)) {
          _shadowY = top;
          _shVy = 0;
          _shGround = true;
        } else {
          _shadowY = ny;
        }
      }
    }
    // Kandilci'nin gölgesine değdi: içine girer.
    for (final g in game.world.children.whereType<Guard>()) {
      if (g.gireBilir(_shadowX, _shadowY)) {
        _golgesineGir(g);
        return;
      }
    }
    // Işık siler; uçurum ve diken dağıtır.
    if (game.lanternTouches(Vector2(_shadowX, _shadowY - 30)) ||
        _shadowY > level.pixelHeight ||
        level.cellAt(_shadowX, _shadowY - 4) == '^') {
      _shatterShadow();
      return;
    }
    // Değdiği kolu çeker.
    for (final lv in game.world.children.whereType<Lever>()) {
      if (!lv.pulled &&
          (lv.position.x - _shadowX).abs() < 12 &&
          (lv.position.y - _shadowY).abs() < 24) {
        lv.pull();
        game.guide.markUsed(lv);
        // İşi bitti: kolu çekince kısa bir an bekler, kendiliğinden döner
        // (oyuncu bırakmayı bilmese de Sâye'nin denetimi geri gelir).
        _returnAt = _moodT + 0.8;
      }
    }
    // Köprü tamam, gölge öte yakada: gölge orada bekler, denetim Sâye'ye
    // döner (oyuncu ↑ ile bırakmayı bilmese de yoluna koşar).
    if (_shGround &&
        !level.shadowBridgeAt(_shadowX, _shadowY + 4) &&
        _bridgeBehind()) {
      releaseShadow();
      return;
    }
    // Çok uzun yürütülen gölge yorulur, kendiliğinden döner.
    if (_moodT > _steerMax || (_returnAt >= 0 && _moodT > _returnAt)) {
      _yonBirak = true;
      _sentPhase = 2;
      _sentHold = _moodT;
    }
  }

  /// Sâye ile gölgesinin arasında baştan sona kurulmuş bir köprü var mı.
  bool _bridgeBehind() {
    final a = math.min(center.x, _shadowX), b = math.max(center.x, _shadowX);
    for (final (c0, c1, r) in level.def.shadowBridges) {
      if (a > c0 * kTile || b < (c1 + 1) * kTile) continue;
      if ((r * kTile - _shadowY).abs() > kTile) continue;
      final planks = game.world.children.whereType<InkPlank>().where(
        (k) => k.position.x >= c0 * kTile && k.position.x <= c1 * kTile,
      );
      if (planks.isNotEmpty && planks.every((k) => k.laid)) return true;
    }
    return false;
  }

  // ------------------------------------------------- yol gösteren gölge
  // Takılan oyuncuya gölge sıradaki adımı gösterir (guide.dart): Sâye'den
  // ayrılır, o yere yürür (gerekirse duvarda yukarı süzülür), orada iki kez
  // zıplar, sonra hızla döner.

  Vector2 _guideTo = Vector2.zero();
  int _guidePhase = 0; // 0 gider, 1 gösterir, 2 döner

  /// Gölge yol gösteriyor mu.
  bool get shadowGuiding => _mood == _ShadowMood.guide;

  /// Yol gösteren gölgenin göğsü (dünya): karanlıkta ışık katmanı için.
  Vector2 get guideGlow => Vector2(_shadowX, _shadowY - h * 1.2);

  /// Gölgeyi [stand] noktasına (ayak) gönderir; gölge serbest değilse false.
  bool guideShadow(Vector2 stand) {
    // Oynayan gölge oyunu bırakıp yol göstermeye gider (yol göstermek
    // önce gelir).
    if (isDead ||
        (_mood != _ShadowMood.follow &&
            _mood != _ShadowMood.lag &&
            _mood != _ShadowMood.play)) {
      return false;
    }
    _mood = _ShadowMood.guide;
    _moodT = 0;
    _guidePhase = 0;
    _guideTo = stand.clone();
    _shadowX = center.x - facing * 16;
    _shadowY = position.y + h;
    _shadowFacing = stand.x >= center.x ? 1 : -1;
    _shadowFade = 1;
    return true;
  }

  /// Gölgenin zıplayışı (gösterirken): ayak noktasının yukarı kalkışı.
  double _guideHop = 0;

  void _updateGuide(double dt) {
    switch (_guidePhase) {
      case 0:
        // Yürür; hedef yukarıdaysa duvarda süzülerek çıkar.
        final d = _guideTo - Vector2(_shadowX, _shadowY);
        final dist = d.length;
        final step = 150 * dt;
        if (dist <= step || _moodT > 9) {
          _shadowX = _guideTo.x;
          _shadowY = _guideTo.y;
          _guidePhase = 1;
          _moodT = 0;
          game.focus(_guideTo - Vector2(0, h), hold: 2.2);
        } else {
          _shadowX += d.x / dist * step;
          _shadowY += d.y / dist * step;
          if (d.x.abs() > 2) _shadowFacing = d.x > 0 ? 1 : -1;
          _shadowGait += step / 30;
        }
      case 1:
        // Gösterir: iki kez zıplar ("burası"), sonra Sâye'ye döner.
        final t = _moodT;
        final hop = t < 1.6 ? (t % 0.8) / 0.8 : 0.0;
        _guideHop = math.sin(hop * math.pi) * 22;
        _shadowFacing = center.x >= _shadowX ? 1 : -1;
        if (t > 2.2) {
          _guideHop = 0;
          _guidePhase = 2;
          _moodT = 0;
        }
      default:
        final tx = center.x - facing * 20;
        final ty = position.y + h;
        final d = Vector2(tx - _shadowX, ty - _shadowY);
        final dist = d.length;
        final step = 320 * dt;
        if (dist <= step || _moodT > 6) {
          _mood = _ShadowMood.follow;
          _moodT = 0;
        } else {
          _shadowX += d.x / dist * step;
          _shadowY += d.y / dist * step;
          _shadowFacing = d.x >= 0 ? 1 : -1;
          _shadowGait += step / 30;
        }
    }
  }

  /// Kandilci gölgeyi gördü: gölge yürümeyi sürdürür (Kandilciyi peşinden
  /// yoldan çeker), durduğu yerde daha uzun oyalanır.
  bool _sentSeen = false;

  void shadowNoticed() {
    if (!shadowSent || _sentPhase == 2) return;
    _sentSeen = true;
    if (_sentPhase == 1) {
      _sentHold = math.max(_sentHold, _moodT + _sentLinger);
    }
  }

  void _updateSent(double dt) {
    switch (_sentPhase) {
      case 0:
        // Oyuncu yürütür (update içinde, girdiyle). İp gerildikçe solar.
        final k = ((_shadowX - center.x).abs() / _ip).clamp(0.0, 1.0);
        _shadowFade = 1 - 0.45 * k * k;
      case 1:
        // Bırakıldı: oyalanır, arada bir döner, bakınır.
        _sentLook += dt;
        if (_sentLook > 1.7) {
          _sentLook = 0;
          _shadowFacing = -_shadowFacing;
        }
        if (_moodT > _sentHold) _sentPhase = 2;
      case 3:
        final g = _tutulan;
        _tutT += dt;
        if (g == null || !g.isMounted || g.falling) {
          _tutulan = null;
          _sentPhase = 2;
          _sentHold = _moodT;
          return;
        }
        _shadowX = g.center.x;
        _shadowY = g.position.y + Guard.gh;
        _shadowFade = 0;
        if (_tutT > tasvirSure || (_isBitti >= 0 && _tutT > _isBitti)) {
          _golgesindenCik();
        }
      default:
        // Döner: hızla Sâye'ye akar, yaklaşınca birleşir.
        _shadowFade = math.min(1, _shadowFade + dt);
        final dx = center.x - facing * 20 - _shadowX;
        final step = 300 * dt;
        _shadowFacing = dx >= 0 ? 1 : -1;
        _shadowX += dx.abs() < step ? dx : dx.sign * step;
        _shadowY += (position.y + h - _shadowY) * math.min(1, dt * 6);
        _shadowGait += step / 22;
        if (dx.abs() < 2 || _moodT > _sentHold + 6) _mood = _ShadowMood.follow;
    }
  }

  // ------------------------------------------------- utangaç gölge
  // Sürpriz: Sâye koşarken birden durunca gölgesi iki adım daha gider, durur,
  // dönüp ona bakar, utangaçça geri koşup yerine girer.

  /// Koşma süresi (durunca sürpriz için).
  double _runFor = 0;

  /// Sâye koşarken az önce durdu mu (sürprizi tetiklemek için).
  bool get justStoppedRunning => _stoppedT > 0;
  double _stoppedT = 0;

  /// Testler için: ayrılan gölgenin yeri ve hâli.
  String get debugShadow =>
      '${_mood.name} x=${_shadowX.toStringAsFixed(0)} t=${_moodT.toStringAsFixed(2)}';

  /// Gölge utangaç sürprizi oynar; gölge serbest değilse (korkudan geride
  /// kalıyor, gönderilmiş…) oynamaz ve false döner.
  bool shadowShy() {
    // Hafif korkuda geriden gelen gölge de (sarnıçta karanlıktaki gözler
    // yakınken hep öyle) oynar; ayrılıp gitmiş ya da gönderilmiş gölge değil.
    if (isDead || (_mood != _ShadowMood.follow && _mood != _ShadowMood.lag)) {
      return false;
    }
    _mood = _ShadowMood.shy;
    _moodT = 0;
    _shadowX = center.x - facing * 20;
    _shadowY = position.y + h;
    _shadowFacing = facing;
    _shadowFade = 1;
    return true;
  }

  void _updateShy(double dt) {
    final home = center.x - facing * 20;
    if (_moodT < 0.6) {
      // Durmayı kaçırır: iki adım daha (yaklaşık 60 piksel), yavaşlayarak.
      final v = _moodT < 0.35 ? 130.0 : 130.0 * (1 - (_moodT - 0.35) / 0.25);
      final step = math.max(0.0, v) * dt;
      _shadowX += _shadowFacing * step;
      _shadowGait += step / 26;
    } else if (_moodT > 1.0 && _moodT < 1.7) {
      // Fark eder, döner, Sâye'ye bakar.
      _shadowFacing = home >= _shadowX ? 1 : -1;
    } else if (_moodT >= 1.7) {
      // Utangaçça koşup yerine girer.
      final dx = home - _shadowX;
      final step = 190 * dt;
      _shadowFacing = dx >= 0 ? 1 : -1;
      _shadowX += dx.abs() < step ? dx : dx.sign * step;
      _shadowGait += step / 20;
      if (dx.abs() < 2 || _moodT > 4) _mood = _ShadowMood.follow;
    }
  }

  // ------------------------------------------------- gölge oyunları
  // Sâye sakin bir yerde bir süre kıpırdamadan durunca gölgesinin canı
  // sıkılır: kendi kendine bir hayvana dönüşür (tavşan zıplar, tilki koşup
  // dönüp bakar, geyik otlar, kurt ulur, aslan kükrer, at şaha kalkar, kuş
  // uçup döner), sonra yine Sâye olur. Sâye kıpırdarsa oyun hemen biter.

  static const double _playIn = 0.6;
  static const double _playAct = 4.8;
  static const double _playOut = 0.6;

  ShadowAnimal _playKind = ShadowAnimal.rabbit;
  double _playHome = 0;
  double _playLift = 0;
  double _playTilt = 0;
  double _playPulse = 1;
  Path? _playPath;
  bool _playCalled = false;

  /// Gölge oyun oynuyor mu.
  bool get shadowPlaying => _mood == _ShadowMood.play;

  /// Gölgenin şu an dönüştüğü hayvan (testler için).
  ShadowAnimal get playKind => _playKind;

  /// Gölgeyi [kind] hayvanına dönüştürüp oynatır; gölge serbest değilse false.
  bool shadowPlay(ShadowAnimal kind) {
    if (isDead || skiing || _mood != _ShadowMood.follow) return false;
    _mood = _ShadowMood.play;
    _moodT = 0;
    _playKind = kind;
    _playHome = center.x - facing * 20;
    _shadowX = _playHome;
    _shadowY = position.y + h;
    _shadowFacing = facing;
    _shadowFade = 1;
    _playLift = 0;
    _playTilt = 0;
    _playPulse = 1;
    _playCalled = false;
    return true;
  }

  /// Dönüşüm: 0 Sâye, 1 hayvan.
  double get _playMorph {
    final t = _moodT;
    if (t < _playIn) return Curves.easeOutBack.transform(t / _playIn);
    if (t < _playIn + _playAct) return 1;
    return 1 - ((t - _playIn - _playAct) / _playOut).clamp(0.0, 1.0);
  }

  void _updatePlay(double dt) {
    // Sâye kıpırdadı ya da tehlike: oyun biter, gölge yerine döner.
    final moving = velocity.x.abs() > 20 || !onGround || crouching || hidden;
    if ((moving || game.threat > 0.2) && _moodT < _playIn + _playAct) {
      _moodT = _playIn + _playAct;
    }
    final a = _moodT - _playIn;
    _playLift = 0;
    _playTilt = 0;
    _playPulse = 1;
    if (a >= 0 && a < _playAct) {
      final back = a > _playAct / 2;
      var speed = 0.0;
      switch (_playKind) {
        case ShadowAnimal.rabbit:
          // Zıp zıp: havadayken ilerler, inince bir an çömelir.
          final c = a % 0.55;
          if (c < 0.4) {
            _playLift = math.sin(c / 0.4 * math.pi) * 18;
            speed = 70;
          } else {
            _playPulse = 0.9;
          }
        case ShadowAnimal.fox:
          // Koşar, durup omzunun üstünden bakar, geri koşar.
          final stop = a > 1.3 && a < 2.4;
          speed = stop ? 0 : 95;
          if (!stop) _playLift = (math.sin(a * 18)).abs() * 3;
          if (a > 1.6 && a < 2.1) _playTilt = -0.12;
        case ShadowAnimal.deer:
          // Ağır ağır yürür, başını eğip otlar, sıçrayarak döner.
          if (a < 1.0) {
            speed = 35;
          } else if (a < 2.4) {
            _playTilt = 0.22 * math.sin(((a - 1.0) / 1.4) * math.pi);
          } else if (a < 3.2) {
            speed = 110;
            _playLift = math.sin((a - 2.4) / 0.8 * math.pi) * 26;
            _playTilt = -0.15 * math.cos((a - 2.4) / 0.8 * math.pi);
          } else {
            speed = 40;
          }
        case ShadowAnimal.wolf:
          // Yürür, durur, başını kaldırıp ulur (kurdun öbür duruşu).
          if (a < 1.3 || a > 3.3) {
            speed = 55;
            _playLift = (math.sin(a * 12)).abs() * 2;
          }
        case ShadowAnimal.lion:
          // Gururla yürür, durup kükrer (gövdesi kabarır).
          if (a < 1.4 || a > 2.6) {
            speed = 45;
            _playLift = (math.sin(a * 9)).abs() * 2;
          } else {
            final k = math.sin(((a - 1.4) / 1.2) * math.pi);
            _playPulse = 1 + 0.12 * k;
            _playTilt = -0.1 * k;
          }
        case ShadowAnimal.horse:
          // Dörtnala, dönüşte şaha kalkar.
          if (a > 1.7 && a < 2.7) {
            _playTilt = -0.45 * math.sin(((a - 1.7) / 1.0) * math.pi);
          } else {
            speed = 95;
            _playLift = (math.sin(a * 11)).abs() * 7;
            _playTilt = 0.05 * math.sin(a * 11);
          }
        case ShadowAnimal.bird:
          // Havalanır, bir yay çizip yerine konar.
          speed = 85;
          _playLift = math.sin(a / _playAct * math.pi) * 95;
      }
      // Ses: hayvanın kendi sesi, tek ve kısık.
      if (!_playCalled) {
        final (sound, at) = switch (_playKind) {
          ShadowAnimal.wolf => ('howl', 1.5),
          ShadowAnimal.lion => ('growl', 1.5),
          ShadowAnimal.bird => ('bird', 0.1),
          ShadowAnimal.horse => ('drum', 1.8),
          _ => ('', 99.0),
        };
        if (a > at) {
          _playCalled = true;
          GameAudio.instance.play(sound, volume: 0.22);
        }
      }
      // Gidiş: önü kapalıysa döner. Dönüş: eve doğru.
      final step = speed * dt;
      if (!back) {
        final f = _shadowFacing.toDouble();
        final nx = _shadowX + f * (step + 10);
        final wall =
            level.cellAt(nx, _shadowY - 12) == '#' ||
            level.cellAt(nx, _shadowY - 40) == '#';
        final below = level.cellAt(nx, _shadowY + 4);
        final floor =
            _playKind == ShadowAnimal.bird ||
            below == '#' ||
            below == '=' ||
            below == '-';
        if (wall || !floor || (_shadowX - _playHome).abs() > 6 * kTile) {
          _shadowFacing = -_shadowFacing;
        } else {
          _shadowX += f * step;
        }
      } else {
        final dx = _playHome - _shadowX;
        final left = _playAct - a;
        // Vaktinde eve varsın: gerekirse hızlanır.
        final v = math.max(speed, dx.abs() / math.max(0.3, left) * 1.1);
        final st = v * dt;
        if (dx.abs() > 1) _shadowFacing = dx > 0 ? 1 : -1;
        _shadowX += dx.abs() < st ? dx : dx.sign * st;
      }
    } else if (a >= _playAct) {
      // Yine Sâye: ev yerine akar.
      final home = center.x - facing * 20;
      _shadowX += (home - _shadowX) * math.min(1, dt * 10);
      _shadowFacing = facing;
      if (_moodT > _playIn + _playAct + _playOut) _mood = _ShadowMood.follow;
    }
    _playPath = switch (_playKind) {
      ShadowAnimal.rabbit => MythShapes.rabbit,
      ShadowAnimal.fox => MythShapes.fox,
      ShadowAnimal.deer => MythShapes.deer,
      ShadowAnimal.wolf =>
        a > 1.5 && a < 3.2 ? MythShapes.wolfHowl : MythShapes.wolfWalk,
      ShadowAnimal.lion => MythShapes.lion,
      ShadowAnimal.horse => MythShapes.horse,
      ShadowAnimal.bird =>
        (_anim * 8).floor().isEven || _playLift > 70
            ? MythShapes.birdGlide
            : MythShapes.birdFlap,
    };
  }

  /// Hayvanın duvardaki boyu (Sâye'nin boyuna göre).
  double get _playHeight => switch (_playKind) {
    ShadowAnimal.rabbit => 0.9,
    ShadowAnimal.fox => 0.95,
    ShadowAnimal.deer => 1.9,
    ShadowAnimal.wolf => 1.3,
    ShadowAnimal.lion => 1.35,
    ShadowAnimal.horse => 1.75,
    ShadowAnimal.bird => 1.1,
  };

  /// Oynayan hayvanı çizer (gölge katmanının içinde, [foot] ayak noktası).
  void _drawPlayAnimal(Canvas canvas, Offset foot, double m) {
    final path = _playPath;
    if (path == null || m <= 0) return;
    final s = h * 1.45 * _playHeight / 100 * m;
    canvas.save();
    canvas.translate(foot.dx, foot.dy - _playLift);
    canvas.rotate(_playTilt * _shadowFacing);
    canvas.scale(_shadowFacing * s * _playPulse, s * _playPulse);
    canvas.drawPath(path, _fill);
    canvas.restore();
  }

  /// Korku anında gölgenin tepkisi: güçlü korkuda ayrılıp gider, hafifte
  /// geriden gelir.
  void shadowFright(double amount) {
    if (isDead || skiing || shadowSent) return;
    if (amount >= 0.8) {
      _mood = _ShadowMood.astray;
      _shadowX = center.x - facing * 20;
      _shadowY = position.y + h;
      _shadowFacing = -facing;
      _shadowFade = 1;
    } else if (amount >= 0.4 && _mood == _ShadowMood.follow) {
      _mood = _ShadowMood.lag;
    } else {
      return;
    }
    _moodT = 0;
  }

  /// Çizimin ikincil hareketi: kontrolü geciktirmez, yalnızca bedenin
  /// geçişlerini yumuşatır.
  void _updateMotion(double dt) {
    if (dt <= 0) return;
    _lookBackT = math.max(0, _lookBackT - dt);
    final tense = game.threat > 0.25 || _lookBackT > 0;
    _wary = approach(_wary, tense ? 1 : 0, dt, tense ? 0.15 : 0.9);
    _air = approach(_air, onGround ? 0 : 1, dt, onGround ? 0.045 : 0.08);
    _fallBlend = approach(
      _fallBlend,
      ((velocity.y + 120) / 300).clamp(0.0, 1.0),
      dt,
      0.07,
    );
    final run = onGround ? (velocity.x.abs() / runSpeed).clamp(0.0, 1.0) : 0.0;
    _leanS = approach(_leanS, run * 0.2, dt, 0.12);
    if (state == PlayerState.swing) _swingBody.update(ropeAngle, dt);
    final openWing = gliding && !swimming && !isDead;
    _wingOpen = _approach(
      _wingOpen,
      openWing ? 1 : 0,
      (openWing ? 4.5 : 5.5) * dt,
    );
    if (state == PlayerState.hang) _hangSway.update(0, dt);
    // İleri doğru ivme (+ hızlanma, - frenleme).
    final ax = (velocity.x - _prevVx) / dt * facing;
    _prevVx = velocity.x;
    // Kavanoz ipin ucunda: hızlanınca geride kalır, frenlenince öne savrulur.
    _jarSwing.update((-ax * 0.0011).clamp(-0.75, 0.75), dt);
    // Atkı hızla ve havada açılır; frenlemede ileri savrulur.
    final wind = velocity.x.abs() / runSpeed + (onGround ? 0 : 0.4);
    _scarf.update((wind - ax * 0.0005).clamp(-0.4, 1.6), dt);
  }

  /// Testler için: son çizimde ayakların dünyadaki yeri.
  final debugFeet = <Vector2>[];

  /// Testler için: kuklanın başlıca eklemlerinin son çizimdeki dünya yeri
  /// (gövde dönüşleri dahil). Yalnız [debugTrackJoints] açıkken doldurulur.
  final debugJoints = <String, Vector2>{};

  /// Testler için: gövdenin görünen merkezi (tutunma ofseti dahil).
  Vector2 get debugVisualCenter => center + _snapOff;

  /// Hareket ölçümü testleri açar; oyunda kapalı (kare başı ayırma olmasın).
  static bool debugTrackJoints = false;

  // ------------------------------------------------------- yeni Sâye (A1)
  // Deneme: Yerebatan'da Sâye A1 çiziminden yapılmış kukla olarak çizilir
  // (kukla.dart). Kuklanın pozu olmayan hâllerde (yüzme, kayak, ip, ölüm,
  // süzülme, at sırtı) eski çizime düşülür.

  /// Kukla hangi bölümlerde (boşsa hiçbirinde, null ise hepsinde).
  static Set<int>? kuklaLevels;

  /// Kukla bu karede çiziliyor mu (testler).
  bool get kuklaOn => _useKukla;

  final _kukla = SayeKukla();
  final _kuklaIn = KuklaInput();

  /// Duvardaki gölgenin kendi kuklası: Sâye'nin kuklasını ödünç alınca
  /// gölge geride kaldığında ya da ayrıldığında Sâye'nin o anki pozuyla
  /// kayıyordu (Sâye durunca gölge ayakta süzülür, Sâye zıplayınca geride
  /// yerinde zıplar). Kendi pozunu kendi yerine göre alır.
  final _shadowKukla = SayeKukla();

  /// Son 1,2 sn'nin kukla girişleri: geride kalan gölge onları tekrar eder.
  final _kuklaPast = <(double, KuklaInput)>[];

  bool get _useKukla =>
      SayeKukla.ready && (kuklaLevels?.contains(game.levelIndex) ?? true);

  void _stepKukla(double dt) {
    if (!_useKukla) return;
    final pushRect = state == PlayerState.normal && onGround && !swimming
        ? _pushCrate?.toRect()
        : null;
    final pushTarget = pushRect == null
        ? null
        : Offset(
            ((facing > 0 ? pushRect.left : pushRect.right) - center.x) *
                    facing /
                    _kuklaVisScale +
                0.78,
            (pushRect.top + (crouching ? 16 : 11) - (position.y + h)) /
                _kuklaVisScale,
          );
    final theme = level.def.theme;
    final i = _kuklaIn
      ..mode = switch (state) {
        _ when _swimPose => KuklaMode.swim,
        PlayerState.hang => KuklaMode.hang,
        PlayerState.swing => KuklaMode.swing,
        PlayerState.climbUp => KuklaMode.climbUp,
        PlayerState.vine => KuklaMode.vine,
        PlayerState.dead => KuklaMode.ground,
        _ when gliding => KuklaMode.glide,
        _ when skiing || game.onHorse => KuklaMode.ground,
        _ => onGround ? KuklaMode.ground : KuklaMode.air,
      }
      ..forward =
          (_swimPose
              ? velocity.length
              : (isDead || skiing || game.onHorse ? 0 : velocity.x * facing)) /
          _kuklaVisScale
      ..vy = isDead || skiing ? 0 : velocity.y
      // Kayakta dizler kırık, at sırtında oturur.
      ..crouching = crouching || game.onHorse
      ..roll = yuvarlaniyor ? (1 - _yuvarT / yuvarSure).clamp(0.0, 1.0) : -1
      ..sneaking = sneaking
      ..bend = skiing ? 0.9 : 0
      ..ski = skiing && !isDead
      // Tümsekte bir anlık havalanış dizleri toplatmaz.
      ..skiAir = skiing && _skiAir && _airTime > 0.1 ? 1 : 0
      ..pushing = pushTarget != null
      ..pushTarget = pushTarget
      ..shield = _shieldS
      ..landDip = _landDip
      ..climb = (_stateTime / 0.42).clamp(0.0, 1.0)
      // Kenarı yakalayınca kollar bir an bükülür, sonra dimdik asılır.
      ..pull = state == PlayerState.hang
          ? 0.25 * math.sin(math.pi * (_stateTime / 0.3).clamp(0.0, 1.0))
          : (state == PlayerState.climbUp ? 0.65 : 0.0)
      ..stroke = swimming ? (_stroke < 1 ? _stroke : _idleStroke) : null
      ..worldY = position.y + h
      ..naturalMotion = true
      ..ledgeContact = state == PlayerState.hang || state == PlayerState.climbUp
      ..ledgeSway = state == PlayerState.hang ? _hangSway.value : 0
      ..ledgeAhead = _ledgeAhead()
      ..chainScale = _kuklaVisScale
      ..chainRail = theme == LevelTheme.konya ? -8 : 0
      ..chainWave =
          theme == LevelTheme.konya ||
              (theme == LevelTheme.cliffs && Cartoon.on)
          ? 0
          : 3.0 * facing
      ..ropeTilt = (-ropeAngle + _swingBody.value) * facing
      ..ropePump = (_ropeOmega * facing * 0.35).clamp(-1.0, 1.0)
      ..jarOnBelt =
          state == PlayerState.hang ||
          state == PlayerState.climbUp ||
          state == PlayerState.swing ||
          state == PlayerState.vine ||
          pushTarget != null;
    final coasting =
        state == PlayerState.normal &&
        onGround &&
        !skiing &&
        !swimming &&
        pushTarget == null &&
        _onIce &&
        (!game.controls.left && !game.controls.right ||
            velocity.x * facing < 0);
    final coast = coasting ? (velocity.x.abs() / 94).clamp(0.0, 1.0) : 0.0;
    _iceGlide = _approach(_iceGlide, coast, dt * 6.5);
    i
      ..iceGlide = _iceGlide
      ..skiLoad = skiing ? (_skiSpeed.abs() / 580).clamp(0.0, 1.0) : 0
      ..waterExit = i.mode == KuklaMode.air ? _waterExitT / 0.34 : 0
      ..surfaceBreath =
          swimming && !isDead && !level.inWater(center.x, center.y - 9)
      ..breathEffort = !isDead && (!swimming || game.breath > 0.02)
          ? (1 - game.breath).clamp(0.0, 1.0)
          : 0;
    if (i.ledgeAhead != null) i.jarOnBelt = true;
    if (state == PlayerState.hang || state == PlayerState.climbUp) {
      final cx = _hangDir > 0 ? _hangCol * kTile : (_hangCol + 1) * kTile;
      final cy = _hangRow * kTile.toDouble();
      i.grip = Offset(
        (cx - (position.x + w / 2)) * facing / _kuklaVisScale,
        (cy - (position.y + h)) / _kuklaVisScale,
      );
    } else if (state == PlayerState.swing) {
      // İpte: eller başın üstünde, ipi tutar.
      i.grip = _ropeGrip;
    }
    _kukla.step(dt, i);
    _stepShadowKukla(dt, i);
  }

  /// Gölgenin geride kaldığı an (lag): kısa bir an önce, sona doğru
  /// yetişir.
  double get _lagWhen =>
      _anim - 0.3 * (1 - ((_moodT - 1.8) / 0.8).clamp(0.0, 1.0));

  /// Gölge kendi başına mı yürüyor (Sâye'den ayrılmış): yürüyor mu.
  bool? get _shadowWalking => switch (_mood) {
    _ShadowMood.astray => (_moodT > 0.6 && _moodT < 2.6) || _moodT >= 4.0,
    _ShadowMood.shy => _moodT < 0.6 || _moodT >= 1.7,
    _ShadowMood.sent => _sentPhase == 0 ? _steerMoving : _sentPhase == 2,
    _ShadowMood.guide => _guidePhase != 1,
    _ => null,
  };

  void _stepShadowKukla(double dt, KuklaInput i) {
    _kuklaPast.add((_anim, i.copy()));
    while (_kuklaPast.length > 2 && _anim - _kuklaPast.first.$1 > 1.2) {
      _kuklaPast.removeAt(0);
    }
    if (!jarStyle || !level.def.theme.indoor && _shadowWalking == null) {
      return;
    }
    // Gölge Sâye'den biraz büyük çizilir: adımı o ölçeğe göre.
    const k = _kuklaVisScale / 1.04;
    final walking = _shadowWalking;
    final KuklaInput s;
    if (walking != null) {
      s = KuklaInput()
        ..mode = KuklaMode.ground
        ..forward = walking ? 60 / 1.04 : 0
        ..light = 0;
    } else {
      var past = i;
      if (_mood == _ShadowMood.lag) {
        final when = _lagWhen;
        for (final (t, p) in _kuklaPast) {
          if (t <= when) past = p;
        }
      }
      s = past.copy()
        ..pushTarget = null
        ..forward = past.forward * k
        ..grip = past.grip * k;
    }
    _shadowKukla.step(dt, s);
  }

  void _updateJarTrail(double dt) {
    for (var i = _jarTrail.length - 1; i >= 0; i--) {
      final (pos, age) = _jarTrail[i];
      final next = age + dt;
      if (next >= 0.28) {
        _jarTrail.removeAt(i);
      } else {
        _jarTrail[i] = (pos, next);
      }
    }
    _trailCd -= dt;
    final jw = _jarWorld;
    if (jw != null &&
        jarStyle &&
        !isDead &&
        !crouching &&
        !hidden &&
        !swimming &&
        (velocity.length > 70 || !onGround) &&
        _trailCd <= 0) {
      _trailCd = 0.026;
      _jarTrail.add((jw.clone(), 0.0));
      if (_jarTrail.length > 12) _jarTrail.removeAt(0);
    }
  }

  void _drawJarTrail(Canvas canvas) {
    if (_jarTrail.isEmpty || Settings.lowGraphics || debugBare || !jarStyle) {
      return;
    }
    for (var i = 0; i < _jarTrail.length; i++) {
      final (pos, age) = _jarTrail[i];
      final u = (1 - age / 0.28).clamp(0.0, 1.0);
      final local = Offset(pos.x - position.x, pos.y - position.y - age * 6);
      final r = (1.6 + 2.8 * u);
      canvas.drawCircle(
        local,
        r * 2.4,
        Paint()
          ..blendMode = BlendMode.plus
          ..color = const Color(0xFFFFC468).withValues(alpha: 0.14 * u * u),
      );
      canvas.drawCircle(
        local,
        r * 0.55,
        Paint()
          ..blendMode = BlendMode.plus
          ..color = const Color(0xFFFFF0C8).withValues(alpha: 0.36 * u * u),
      );
    }
  }

  /// Kukla, çarpışma kutusunun yerel uzayında (ayaklar kutunun dibinde).
  /// Kukla bu ölçekle çizilir; ona verilen hız ve tutunma yeri de bu ölçeğe
  /// bölünür (yoksa basan ayak yerde kayar, eller kenarı ıskalar).
  static const double _kuklaVisScale = 0.88;
  static const Offset _ropeGrip = Offset(0, (6 - h) / _kuklaVisScale);

  /// Kuklanın çizim ölçeği (yatay, dikey): sıçrarken hafif uzar, inişte
  /// hafif basılır (kâğıt kukla lastik gibi esnemez).
  (double, double) get _kuklaScale {
    if (state == PlayerState.hang ||
        state == PlayerState.climbUp ||
        state == PlayerState.swing ||
        _kuklaIn.pushTarget != null) {
      return (_kuklaVisScale, _kuklaVisScale);
    }
    final squash = (_landDip / 0.22).clamp(0.0, 1.0);
    final stretch = (_stretchT / 0.14).clamp(0.0, 1.0);
    return (
      (1.0 - 0.03 * stretch + 0.04 * squash) * _kuklaVisScale,
      (1.0 + 0.05 * stretch - 0.06 * squash) * _kuklaVisScale,
    );
  }

  /// [kukla] verilirse o çizilir (gölgenin kendi kuklası); [own]: gölge
  /// Sâye'den ayrılmış, Sâye'nin dönüşleri (yüzüş, takla, süzülüş) ona
  /// uygulanmaz.
  void _paintKukla(
    Canvas canvas, {
    Color? solid,
    double rim = 0,
    SayeKukla? kukla,
    bool own = false,
  }) {
    final kk = kukla ?? _kukla;
    SayeKukla.konseptLook =
        Konsept.on &&
        Cartoon.on &&
        (game.level.def.theme == LevelTheme.cistern ||
            game.level.def.theme == LevelTheme.konya ||
            game.level.def.theme == LevelTheme.underworld);
    canvas.save();
    canvas.translate(w / 2, h);
    // Duvardaki gölge ([solid]) kendi ölçeğiyle büyür.
    final (sx, sy) = solid == null ? _kuklaScale : (1.0, 1.0);
    canvas.scale((facing < 0 ? -1.0 : 1.0) * sx, sy);
    void turn(Offset pivot, double a) {
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(a);
      canvas.translate(-pivot.dx, -pivot.dy);
    }

    if (!own) {
      for (final (pivot, angle) in _kuklaTurns(kk)) {
        turn(pivot, angle);
      }
    }
    // Kanatlar sırtta, kürek kemiğinin hizasında: ikisi de bedenin ardında
    // arkaya ve yukarı açılır (yandan bakışta öne, yüzün önüne uzanmaz).
    final wings = hasWings && solid == null;
    final back = kk.shoulder + const Offset(-3.4, 1.2);
    if (wings) _drawKuklaWing(canvas, back, near: false);
    if (solid != null) {
      kk.paintSolid(canvas, solid);
    } else {
      kk.paint(canvas, rim: rim);
    }
    if (wings) _drawKuklaWing(canvas, back, near: true);
    canvas.restore();
    SayeKukla.konseptLook = false;
  }

  Iterable<(Offset, double)> _kuklaTurns(SayeKukla kk) sync* {
    if (skiing && kk.skiAir > 0.01) {
      yield (Offset(0, -kk.skiLift), -skiAngle * 0.65 * kk.skiAir);
    }
    if (state == PlayerState.swing) {
      yield (_ropeGrip, -_swingBody.value * facing);
    }
    if (!isDead && (swimming || _swimPitch != 0)) {
      yield (const Offset(0, -14), _swimPitch);
    }
    if (_flip != 0) {
      yield (const Offset(0, -14), _flip);
    } else if (!swimming && _wingOpen > 0.01 && !isDead && !onGround) {
      final forward = (velocity.x * facing / 205.0).clamp(0.0, 1.0);
      yield (const Offset(0, -14), (0.13 + 0.23 * forward) * _wingOpen);
    }
    if (isDead && !_fell) {
      yield (Offset.zero, math.min(_stateTime * 5, 1) * math.pi / 2);
    }
  }

  /// Hayal perdesine düşen gölge: Sâye'nin o anki gerçek duruşuyla (dururken
  /// durur, yürürken yürür, çömelirken çömelir) ayak noktası orijinde, sağa
  /// bakar biçimde boyu ~84 birim, [color] renginde düz siluet.
  bool paintScreenShadow(Canvas canvas, Color color) {
    if (!_useKukla) return false;
    canvas.save();
    const s = 84 / 36;
    canvas.scale(s, s);
    final a = color.a.clamp(0.0, 1.0);
    if (a < 1) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(255, 255, 255, a));
    }
    // Perdedeki gölge düz siluettir: işleme, kenar ışığı, göz görünmez.
    _kukla.paintSolid(canvas, color.withValues(alpha: 1));
    if (a < 1) canvas.restore();
    canvas.restore();
    return true;
  }

  /// Çizim uzayından (yöne çevrilmiş, ölçekli) dünyaya.
  Vector2 _toWorld(Offset a) => Vector2(
    position.x +
        (w - _artW * _artScale) / 2 +
        (facing < 0 ? _artW - a.dx : a.dx) * _artScale,
    position.y + a.dy * _artScale,
  );

  /// Işığın görünen merkezi: kavanozun çizildiği yer. Oynanış (tahtaların
  /// yanması, görülme) [light]ı kullanır; o sabit kalır.
  Vector2 get lightVisual => _jarWorld ?? light.$1;

  void _updateShadow(double dt) {
    // Koşup birden durmayı algıla (utangaç gölge sürprizi için).
    final speed = velocity.x.abs();
    _stoppedT = math.max(0, _stoppedT - dt);
    if (onGround && state == PlayerState.normal && speed > runSpeed * 0.75) {
      _runFor += dt;
    } else if (speed < 8) {
      if (_runFor > 0.35 && onGround) _stoppedT = 0.3;
      _runFor = 0;
    }
    _trail.add((_anim, center.x, position.y + h));
    while (_trail.length > 2 && _anim - _trail.first.$1 > 1.2) {
      _trail.removeAt(0);
    }
    _moodT += dt;
    switch (_mood) {
      case _ShadowMood.follow:
        break;
      case _ShadowMood.lag:
        if (_moodT > 2.6) _mood = _ShadowMood.follow;
      case _ShadowMood.sent:
        _updateSent(dt);
      case _ShadowMood.guide:
        _updateGuide(dt);
      case _ShadowMood.shy:
        _updateShy(dt);
      case _ShadowMood.play:
        _updatePlay(dt);
      case _ShadowMood.astray:
        // 0–0.6 sn donar; sonra ters yöne yürüyüp solar; 2.6'da durur,
        // 3.2'de döner ve bakar; 4.0'dan sonra hızla geri gelir.
        if (_moodT > 0.6 && _moodT < 2.6) {
          _shadowX += _shadowFacing * 46 * dt;
          _shadowGait += 46 * dt / 30;
          _shadowFade = math.max(0.6, _shadowFade - dt * 0.2);
        } else if (_moodT > 3.2 && _moodT < 4.0) {
          _shadowFacing = (center.x - _shadowX).sign.toInt();
          if (_shadowFacing == 0) _shadowFacing = 1;
        } else if (_moodT >= 4.0) {
          final dx = center.x - facing * 20 - _shadowX;
          final step = 260 * dt;
          _shadowFacing = dx >= 0 ? 1 : -1;
          _shadowX += dx.abs() < step ? dx : dx.sign * step;
          _shadowY += (position.y + h - _shadowY) * math.min(1, dt * 8);
          _shadowGait += step / 22;
          _shadowFade = math.min(1, _shadowFade + dt);
          if (dx.abs() < 2 || _moodT > 7) _mood = _ShadowMood.follow;
        }
    }
  }

  void _wallShadow(Canvas canvas, {bool plain = false}) {
    final mood = _mood;
    // Duvara düşen gölge kapalı mekânlarda; gönderilen gölge her yerde.
    if (!jarStyle ||
        (!level.def.theme.indoor &&
            mood != _ShadowMood.sent &&
            mood != _ShadowMood.guide &&
            mood != _ShadowMood.play)) {
      return;
    }
    // Saklanırken gölge yok; ama korku anında gölge kendi başına kalabilir.
    if ((hidden || crouching) && mood == _ShadowMood.follow) return;
    final flicker = 0.85 + 0.15 * math.sin(_anim * 11) * math.sin(_anim * 3.7);
    var alpha = 0.24 * flicker;
    // Gölgenin ayak noktası (yerel koordinat) ve yönü.
    var foot = Offset(w / 2 - facing * (19 + math.sin(_anim * 1.3)), h);
    var dirFacing = facing;
    var walking = false;
    switch (mood) {
      case _ShadowMood.follow:
        break;
      case _ShadowMood.lag:
        // Yarım saniye önceki yerinde: Sâye'nin peşinden geç gelir.
        final when = _lagWhen;
        var past = _trail.first;
        for (final t in _trail) {
          if (t.$1 <= when) past = t;
        }
        foot = Offset(past.$2 - position.x - facing * 20, past.$3 - position.y);
      case _ShadowMood.astray:
        foot = Offset(_shadowX - position.x, _shadowY - position.y);
        dirFacing = _shadowFacing;
        walking = (_moodT > 0.6 && _moodT < 2.6) || _moodT >= 4.0;
        alpha *= _shadowFade * 1.5;
      case _ShadowMood.shy:
        // Utangaç gölge: şaka okunsun diye koyu ve seçik.
        foot = Offset(_shadowX - position.x, _shadowY - position.y);
        dirFacing = _shadowFacing;
        walking = _moodT < 0.6 || _moodT >= 1.7;
        alpha *= 1.7;
      case _ShadowMood.sent:
        // Gönderilen gölge: koyu ve seçik (Kandilci onu görecek).
        foot = Offset(_shadowX - position.x, _shadowY - position.y);
        dirFacing = _shadowFacing;
        walking = _sentPhase == 0 ? _steerMoving : _sentPhase == 2;
        alpha *= 1.7;
      case _ShadowMood.guide:
        // Yol gösteren gölge: seçik; gösterirken zıplar.
        foot = Offset(_shadowX - position.x, _shadowY - position.y - _guideHop);
        dirFacing = _shadowFacing;
        walking = _guidePhase != 1;
        alpha *= 1.9;
      case _ShadowMood.play:
        foot = Offset(_shadowX - position.x, _shadowY - position.y);
        dirFacing = _shadowFacing;
        alpha *= 1.7;
    }
    // Gölgenin kendi duruşu: ayrıldığında yürür, Sâye dursa bile.
    final saved = (facing, velocity.x, _gait, onGround, state);
    if (mood == _ShadowMood.astray ||
        mood == _ShadowMood.sent ||
        mood == _ShadowMood.shy ||
        mood == _ShadowMood.guide) {
      facing = dirFacing;
      state = PlayerState.normal;
      onGround = true;
      velocity.x = walking ? dirFacing * 60.0 : 0;
      _gait = _shadowGait;
    }
    // Gölge tek parça çizilir, küçük bir katmanda tek seferde bulanıklaşır
    // (her uzvu ayrı bulanıklaştırmak telefonda pahalıydı).
    _fill.color = const Color(0xFF000000);
    _limb.color = _fill.color;
    _rimPass = true;
    final bounds = Rect.fromCenter(
      center: foot.translate(0, -h * 0.85),
      width: w * 3.4 + 40,
      height: h * 1.9 + 28,
    );
    // Gönderilen gölge seçik ve Sâye boyuna yakın: Kandilci de oyuncu da
    // onu bir çocuk sanmalı.
    final sent =
        mood == _ShadowMood.sent ||
        mood == _ShadowMood.shy ||
        mood == _ShadowMood.guide ||
        mood == _ShadowMood.play;
    // Bulanıklık filtresi yok: her karede ara katmanı bulanıklaştırmak
    // telefonda (Skia) sürekli yüktü. Yumuşaklık ucuz yoldan: önce biraz
    // büyütülmüş, yarı saydam bir kopya (kenarda yarı gölge), üstüne asıl
    // siluet; sonra gölge yukarı doğru söner (ışık aşağıda).
    canvas.saveLayer(
      bounds,
      Paint()..color = Color.fromRGBO(0, 0, 0, (alpha * 1.7).clamp(0.0, 0.85)),
    );
    void figure(double grow) {
      canvas.save();
      // Işık yakında ve aşağıda: gölge ayaklardan büyüyerek yukarı uzanır.
      canvas.translate(foot.dx, foot.dy);
      canvas.scale(
        (sent ? 0.96 : 1.04) * (1 + grow),
        (sent ? 1.05 : 1.14) * (1 + grow * 0.6),
      );
      canvas.translate(-w / 2, -h);
      if (_useKukla) {
        _paintKukla(
          canvas,
          solid: _fill.color,
          kukla: _shadowKukla,
          own: _shadowWalking != null,
        );
        canvas.restore();
        return;
      }
      canvas.translate((w - _artW * _artScale) / 2, 0);
      canvas.scale(_artScale);
      _renderJar(canvas);
      canvas.restore();
    }

    // Yol gösteren gölge karanlıkta da seçilsin: kenarında ılık bir hâle
    // (biraz büyük, ışık renginde bir kopya; üstüne koyu siluet).
    if (mood == _ShadowMood.guide) {
      final pulse = 0.75 + 0.25 * math.sin(_moodT * 5);
      _fill.color = kWarmLight.withValues(alpha: pulse);
      _limb.color = _fill.color;
      canvas.save();
      canvas.translate(0, 1.5);
      figure(0.16);
      canvas.restore();
      _fill.color = const Color(0xFF000000);
      _limb.color = _fill.color;
    }
    if (!sent && !plain) {
      _fill.color = const Color(0x50000000);
      _limb.color = _fill.color;
      figure(0.09);
      _fill.color = const Color(0xFF000000);
      _limb.color = _fill.color;
    }
    if (mood == _ShadowMood.play) {
      // Dönüşüm: Sâye'nin gölgesi ayaklarına doğru büzülür, yerinden hayvan
      // büyür (ya da tersi).
      final m = _playMorph;
      if (m < 1) {
        canvas.save();
        canvas.translate(foot.dx, foot.dy);
        canvas.scale(1 - 0.3 * m.clamp(0.0, 1.0), 1 - m.clamp(0.0, 1.0));
        canvas.translate(-foot.dx, -foot.dy);
        figure(0);
        canvas.restore();
      }
      _drawPlayAnimal(canvas, foot, m);
    } else {
      figure(0);
    }
    if (!sent && !plain) {
      canvas.drawRect(
        bounds,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            Offset(0, foot.dy),
            Offset(0, bounds.top),
            const [Color(0xFF000000), Color(0x8C000000)],
          ),
      );
    }
    canvas.restore();
    _rimPass = false;
    facing = saved.$1;
    velocity.x = saved.$2;
    _gait = saved.$3;
    onGround = saved.$4;
    state = saved.$5;
    _fill.color = kInk;
    _limb.color = kInk;
  }

  /// Bu karede çizilen Sâye: suya düşen aksi baştan çizilmesin diye saklanır
  /// (gövdenin çizimi pahalıdır).
  ui.Picture? kareResmi;

  @override
  void renderTree(Canvas canvas) {
    final r = ui.PictureRecorder();
    super.renderTree(Canvas(r));
    kareResmi?.dispose();
    canvas.drawPicture(kareResmi = r.endRecording());
  }

  @override
  void render(Canvas canvas) {
    // Çalkuyruk'un sırtında: atın sırtına oturur (çömelik duruş), yere
    // gölge düşmez; at kendi çizilir.
    if (game.onHorse && !isDead) {
      final was = crouching;
      crouching = true;
      canvas.save();
      canvas.translate(0, -Calkuyruk.saddle + 4);
      _renderBody(canvas, riding: true);
      canvas.restore();
      crouching = was;
      return;
    }
    if (swimming) {
      _drawBubbles(canvas);
      _drawBreath(canvas);
    }
    // Ayak altında ılık ışık: koyu sahnede durduğu yer seçilir.
    if (onGround && !isDead && entranceAlpha > 0.5 && !debugBare) {
      drawFootGlow(canvas, const Offset(w / 2, h), 1);
    }
    if (entranceAlpha < 1) {
      canvas.saveLayer(
        null,
        Paint()..color = Color.fromRGBO(0, 0, 0, entranceAlpha.clamp(0, 1)),
      );
      _renderBody(canvas);
      canvas.restore();
      return;
    }
    if (swimming && !isDead && level.seaTop != null) {
      _renderInWater(canvas);
      return;
    }
    _renderBody(canvas);
  }

  /// Suyun içinde: gövdenin üstüne suyun rengi çöker, yukarıdan gelen ışık
  /// sırtında dalgalanır; ardında ince su izleri kalır. Çizim aynı Sâye.
  void _renderInWater(Canvas canvas) {
    final derin = math.max(0.0, center.y - level.seaTop!);
    final isik = math.exp(-derin / 700);
    _drawWake(canvas);
    final alan = Rect.fromCenter(
      center: const Offset(w / 2, h / 2),
      width: 92,
      height: 92,
    );
    canvas.saveLayer(alan, Paint());
    _renderBody(canvas);
    final su = seaColor(derin);
    canvas.drawRect(
      alan,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = ui.Gradient.linear(
          const Offset(0, -6),
          const Offset(0, h + 8),
          [
            Color.lerp(
              su,
              const Color(0xFFCFF4EA),
              0.45 * isik,
            )!.withValues(alpha: 0.30 + 0.16 * isik),
            su.withValues(alpha: 0.30),
          ],
        ),
    );
    // Dalgaların topladığı ışık: gövdede gezinen kırık şeritler.
    if (!Settings.lowGraphics) {
      final p = Paint()
        ..blendMode = BlendMode.srcATop
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final yol = Path();
        final y0 = -8 + i * 13.0 + 5 * math.sin(_anim * 0.9 + i * 2.1);
        for (var x = -10.0; x <= w + 10; x += 4) {
          final y =
              y0 +
              3.4 * math.sin(x * 0.16 + _anim * 1.7 + i * 1.9) +
              2.2 * math.sin(x * 0.31 - _anim * 1.2 + i);
          x == -10 ? yol.moveTo(x, y) : yol.lineTo(x, y);
        }
        p
          ..strokeWidth = 1.3 + 0.7 * math.sin(_anim * 1.4 + i * 1.3)
          ..color = const Color(0xFFD2FFF2)
              .withValues(alpha: (0.50 - 0.07 * i) * isik);
        canvas.drawPath(yol, p);
      }
    }
    canvas.restore();
    // Önünden geçen ince su: Sâye suyun önünde değil, içinde durur.
    final o = const Offset(w / 2, h / 2);
    canvas.drawCircle(
      o,
      46,
      Paint()
        ..shader = ui.Gradient.radial(
          o,
          46,
          [
            su.withValues(alpha: 0.13),
            su.withValues(alpha: 0.09),
            su.withValues(alpha: 0),
          ],
          const [0, 0.6, 1],
        ),
    );
  }

  /// Yüzerken yarılan suyun izi: gövdenin iki yanından geriye akan,
  /// kıvrılıp sönen ince çizgiler.
  void _drawWake(Canvas canvas) {
    final v = velocity.length;
    final k = ((v - 30) / 110).clamp(0.0, 1.0);
    if (k <= 0) return;
    final d = Offset(velocity.x / v, velocity.y / v);
    final n = Offset(-d.dy, d.dx);
    const o = Offset(w / 2, h / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final s in const [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final yol = Path();
        for (var j = 0; j <= 8; j++) {
          final u = j / 8;
          final geri = -4 + (34 + 16 * i) * u;
          final acik =
              s * (7 + i * 4 + 9 * u) +
              2.6 * u * math.sin(u * 7 - _anim * 6 + i * 2 + s);
          final q = o - d * geri + n * acik;
          j == 0 ? yol.moveTo(q.dx, q.dy) : yol.lineTo(q.dx, q.dy);
        }
        final uc = o - d * (30 + 16.0 * i);
        p
          ..strokeWidth = 1.2 - i * 0.2
          ..shader = ui.Gradient.linear(o, uc, [
            const Color(0xFFD8F6EE).withValues(alpha: (0.36 - i * 0.08) * k),
            const Color(0x00D8F6EE),
          ]);
        canvas.drawPath(yol, p);
      }
    }
  }

  /// Karikatürize oranlar ve renk (iri baş, pabuç ve kavanoz, kırmızı
  /// atkı): bütün bölümlerde.
  bool get _toon => Cartoon.saye;

  void _renderBody(Canvas canvas, {bool riding = false}) {
    if (_snapOff.isZero()) {
      _renderBody0(canvas, riding: riding);
      return;
    }
    canvas.save();
    canvas.translate(_snapOff.x, _snapOff.y);
    _renderBody0(canvas, riding: riding);
    canvas.restore();
  }

  void _renderBody0(Canvas canvas, {bool riding = false}) {
    final ski = skiing && !isDead;
    if (ski) {
      canvas.save();
      canvas.translate(w / 2, h);
      canvas.rotate(skiAngle);
      canvas.translate(-w / 2, -h);
      drawSpray(canvas, Offset(w / 2 - 12, h), onGround ? _skiSpeed : 0, _anim);
    }
    if (!ski && !isDead && !riding && !swimming) {
      if (!Settings.lowGraphics) {
        _drawShadows(canvas);
      } else if (_mood == _ShadowMood.sent ||
          _mood == _ShadowMood.shy ||
          _mood == _ShadowMood.guide ||
          _mood == _ShadowMood.play) {
        // Düşük grafikte süs gölgeleri yok; ama gönderilen gölge oynanışın
        // parçası (utangaç gölge de bir sır): bulanıklıksız düz siluet.
        _wallShadow(canvas, plain: true);
      }
    }
    if (_useKukla) {
      _drawJarTrail(canvas);
      final flicker =
          0.85 + 0.15 * math.sin(_anim * 11) * math.sin(_anim * 3.7);
      _kuklaIn.light = flicker;
      _paintKukla(
        canvas,
        rim: Settings.lowGraphics ? 0 : 0.62 * flicker * (1 - _shieldS),
      );
      var j = _kukla.jar;
      for (final (pivot, angle) in _kuklaTurns(_kukla).toList().reversed) {
        j = pivot + rot(j - pivot, angle);
      }
      final (ksx, ksy) = _kuklaScale;
      final ox = position.x + _snapOff.x, oy = position.y + _snapOff.y;
      _jarWorld = Vector2(
        ox + w / 2 + j.dx * ksx * facing,
        oy + h + j.dy * ksy,
      );
      debugFeet
        ..clear()
        ..addAll([
          for (final s in _kukla.soles)
            Vector2(ox + w / 2 + s.dx * ksx * facing, oy + h + s.dy * ksy),
        ]);
      if (debugTrackJoints) {
        final turns = _kuklaTurns(_kukla).toList().reversed.toList();
        debugJoints
          ..clear()
          ..addAll({
            for (final MapEntry(:key, :value) in _kukla.joints.entries)
              key: () {
                var q = value;
                for (final (pivot, angle) in turns) {
                  q = pivot + rot(q - pivot, angle);
                }
                return Vector2(
                  ox + w / 2 + q.dx * ksx * facing,
                  oy + h + q.dy * ksy,
                );
              }(),
          });
      }
      if (ski) {
        // Havada kayaklar ayaklarla birlikte kalkar (dizler karna toplanır).
        drawSkis(canvas, Offset(w / 2, h - _kukla.skiLift * ksy), 34);
        canvas.restore();
      }
      return;
    }
    if (jarStyle && !hidden && !crouching && !isDead && !Settings.lowGraphics) {
      // Kenar ışığı: kavanozun sıcak ışığı siluetin önünü ve tepesini yalar.
      // Aynı figür ışık renginde, ışığa doğru biraz kaydırılarak önce çizilir;
      // mürekkep figür üstüne gelince geriye yalnızca ince parlak bir kenar kalır.
      final flicker =
          0.85 + 0.15 * math.sin(_anim * 11) * math.sin(_anim * 3.7);
      _fill.color = _jarLight.withValues(alpha: 0.42 * flicker);
      _limb.color = _fill.color;
      _rimPass = true;
      canvas.save();
      canvas.translate((w - _artW * _artScale) / 2 + facing * 0.6, -0.5);
      canvas.scale(_artScale);
      _renderJar(canvas);
      canvas.restore();
      _rimPass = false;
      _fill.color = kInk;
      _limb.color = kInk;
    }
    final toon = _toon;
    if (toon) {
      _fill.color = Cartoon.char;
      _limb.color = Cartoon.char;
    }
    canvas.save();
    canvas.translate((w - _artW * _artScale) / 2, 0);
    canvas.scale(_artScale);
    jarStyle ? _renderJar(canvas) : _renderEyes(canvas);
    canvas.restore();
    if (toon) {
      _fill.color = kInk;
      _limb.color = kInk;
    }
    if (ski) {
      drawSkis(canvas, Offset(w / 2, h), 34);
      canvas.restore();
    }
  }

  void _renderEyes(Canvas canvas) {
    canvas.save();
    const cx = _artW / 2;
    if (facing < 0) {
      canvas.translate(_artW, 0);
      canvas.scale(-1, 1);
    }
    if (isDead && !_fell) {
      canvas.translate(cx, _artH);
      canvas.rotate(math.min(_stateTime * 5, 1) * math.pi / 2);
      canvas.translate(-cx, -_artH);
    }

    var headY = 8.0 + math.sin(_anim * 3) * 0.5;
    var hipY = 28.0;
    var legLen = 12.0;
    double leg1;
    double leg2;
    Offset hand1;
    Offset hand2;
    const shoulder = Offset(cx, 17);

    Offset armTo(double angle, [double len = 11]) =>
        shoulder + Offset(math.sin(angle) * len, math.cos(angle) * len);

    switch (state) {
      case PlayerState.hang:
      case PlayerState.climbUp:
        final sway = math.sin(_anim * 2.5) * 0.12;
        hand1 = const Offset(cx + 5, -4);
        hand2 = const Offset(cx + 2, -4);
        leg1 = sway + 0.1;
        leg2 = sway - 0.15;
      case PlayerState.vine || PlayerState.swing:
        final p = math.sin(_runPhase * 2);
        hand1 = Offset(cx + 2, -1 + p * 4);
        hand2 = Offset(cx - 1, 3 - p * 4);
        leg1 = 0.25 + p * 0.3;
        leg2 = 0.25 - p * 0.3;
      case PlayerState.dead:
        hand1 = armTo(0.3);
        hand2 = armTo(-0.2);
        leg1 = 0.1;
        leg2 = -0.1;
      case PlayerState.normal:
        if (!onGround) {
          final rising = velocity.y < 0;
          leg1 = rising ? 0.7 : 0.35;
          leg2 = rising ? -0.25 : -0.35;
          hand1 = armTo(rising ? 2.3 : 1.6);
          hand2 = armTo(rising ? -0.9 : -1.2);
        } else if (crouching) {
          headY += 8;
          hipY = 32;
          legLen = 9;
          final s =
              math.sin(_runPhase) * 0.5 * math.min(1, velocity.x.abs() / 40);
          leg1 = 0.9 + s;
          leg2 = -0.3 - s;
          hand1 = const Offset(cx + 6, 26);
          hand2 = const Offset(cx + 2, 27);
        } else {
          final amount = math.min(1.0, velocity.x.abs() / 80);
          final s = math.sin(_runPhase) * 0.6 * amount;
          leg1 = s;
          leg2 = -s;
          hand1 = armTo(-s * 0.9 + 0.05);
          hand2 = armTo(s * 0.9 - 0.05);
        }
    }

    final hip = Offset(cx, hipY);
    final bodyTop = Offset(cx + (crouching ? 2 : 0), headY + 7);

    _body.strokeWidth = 3.2;
    canvas.drawLine(shoulder.translate(0, headY - 8), hand2, _body);
    _body.strokeWidth = 4;
    canvas.drawLine(
      hip,
      hip + Offset(math.sin(leg2) * legLen, math.cos(leg2) * legLen),
      _body,
    );
    _body.strokeWidth = 9;
    canvas.drawLine(bodyTop, hip.translate(0, -2), _body);
    _body.strokeWidth = 4;
    canvas.drawLine(
      hip,
      hip + Offset(math.sin(leg1) * legLen, math.cos(leg1) * legLen),
      _body,
    );
    _body.strokeWidth = 3.2;
    canvas.drawLine(shoulder.translate(0, headY - 8), hand1, _body);

    final head = Offset(cx + 1, headY);
    canvas.drawCircle(head, 7.5, _fill);
    canvas.drawPath(
      Path()
        ..moveTo(head.dx - 6, head.dy - 3)
        ..lineTo(head.dx - 9, head.dy - 9)
        ..lineTo(head.dx - 2, head.dy - 6)
        ..lineTo(head.dx, head.dy - 12)
        ..lineTo(head.dx + 3, head.dy - 6)
        ..lineTo(head.dx + 8, head.dy - 9)
        ..lineTo(head.dx + 6, head.dy - 2)
        ..close(),
      _fill,
    );

    if (!isDead) {
      final blink = (_anim % 4.3) < 0.12;
      final alpha = hidden ? 0.22 : 1.0;
      final e1 = head + const Offset(3.5, -0.5);
      final e2 = head + const Offset(6.6, 0);
      if (!hidden && !blink) {
        glowDot(canvas, e1, 5, kLight, 0.6);
        glowDot(canvas, e2, 4.5, kLight, 0.6);
      }
      final eye = Paint()..color = kLight.withValues(alpha: alpha);
      if (blink) {
        eye.strokeWidth = 1;
        canvas.drawLine(
          e1 - const Offset(1.4, 0),
          e1 + const Offset(1.4, 0),
          eye,
        );
        canvas.drawLine(
          e2 - const Offset(1.2, 0),
          e2 + const Offset(1.2, 0),
          eye,
        );
      } else {
        canvas.drawCircle(e1, 1.6, eye);
        canvas.drawCircle(e2, 1.3, eye);
      }
    }
    canvas.restore();
  }

  // ------------------------------------------------- kavanozlu çocuk stili

  static const _jarLight = Color(0xFFFFC46B);
  static final _limb = Paint()
    ..color = kInk
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  void _renderJar(Canvas canvas) {
    if (!_rimPass) debugFeet.clear();
    canvas.save();
    const cx = _artW / 2;
    if (facing < 0) {
      canvas.translate(_artW, 0);
      canvas.scale(-1, 1);
    }
    if (state == PlayerState.swing) {
      // Beden ellerin altında asılı; ipin açısına geç uyar.
      const pivot = Offset(cx, 2);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(-_swingBody.value * facing);
      canvas.translate(-pivot.dx, -pivot.dy);
    }
    final swim = swimming && !isDead;
    if (swim) {
      // Suyun altında gövde gidiş yönüne yatar: baş önde, ayaklar geride.
      const pivot = Offset(cx, 20);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(_swimPitch);
      canvas.translate(-pivot.dx, -pivot.dy);
    } else if (_flip != 0) {
      const pivot = Offset(cx, 20);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(_flip);
      canvas.translate(-pivot.dx, -pivot.dy);
    } else if (yuvarlaniyor) {
      const pivot = Offset(cx, 25);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(_taklaAcisi);
      canvas.translate(-pivot.dx, -pivot.dy);
    }
    if (isDead && !_fell) {
      canvas.translate(cx, _artH);
      canvas.rotate(math.min(_stateTime * 5, 1) * math.pi / 2);
      canvas.translate(-cx, -_artH);
    }

    const thigh = 7.5;
    const shin = 7.5;
    final shielded = hidden || crouching;
    // Havadayken adım pozu kalkış anındaki hâlinde donar (adım döngüsü
    // yalnızca yerde ilerler); hava pozu onun üstüne karışır.
    final walking = state == PlayerState.normal && !skiing;
    final amount = walking ? math.min(1.0, velocity.x.abs() / 70) : 0.0;
    final run = walking ? (velocity.x.abs() / runSpeed).clamp(0.0, 1.0) : 0.0;
    final cycle = (_gait % 1.0) * 2 * math.pi;
    final dip = _landDip / 0.16;
    final stride = (5 + 4 * run) * amount;
    // Ayağın yerde kaldığı pay: yerdeki ayak gövdeyle tam aynı hızda geriye
    // gitmeli (kaymasın). Bir döngü 16+26·hız piksel; ayak yerdeyken 2·adım
    // kadar geri gider. Koşuda pay küçülür: iki ayağın da yerden kesildiği
    // bir an olur (gerçek koşu gibi).
    final stance = amount < 0.05
        ? 0.5
        : (2 * stride * _artScale / (16 + 26 * run)).clamp(0.25, 0.7);

    /// Ayak bu evrede yerde mi: yerdeyse basışın ne kadar ortasında (0..1).
    double planted(double phase) {
      final p = (phase % (2 * math.pi)) / (2 * math.pi);
      return p < stance ? math.sin(p / stance * math.pi) : 0;
    }

    // Kalça: yürürken basan ayağın üstünde hafifçe yükselir; koşarken basışta
    // çöker, havadayken kalkar. Sert inişte dizler bükülür.
    final load = math.max(planted(cycle), planted(cycle + math.pi));
    var hipY =
        27.0 +
        amount * ((1 - run) * -0.7 * load + run * (1.3 * load - 0.6)) +
        (amount == 0 ? math.sin(_anim * 2.2) * 0.3 : 0) +
        dip * 3.5;
    // Koşarken öne eğilir; dönüşte bir an eski yöne yaslı kalır.
    var lean = _leanS;
    var lift = 2.4 + 3.2 * run;
    Offset foot1;
    Offset foot2;
    double arm2;
    var jarAtHip = false;
    var jarHand = const Offset(0, 0);
    // Ellerin sabitlendiği yerler (kenar, zincir); boşsa kol açısından bulunur.
    Offset? backHand;
    Offset? frontHand;
    var onRope = false;

    // Dünya koordinatını bu çizimin (ölçekli, yöne çevrilmiş) uzayına çevirir.
    Offset toArt(double wx, double wy) {
      var ax = (wx - position.x - (w - _artW * _artScale) / 2) / _artScale;
      if (facing < 0) ax = _artW - ax;
      return Offset(ax, (wy - position.y) / _artScale);
    }

    Offset stepFoot(double phase) {
      // Yerdeyken gövdenin altından geriye gider, sonra havada öne savrulur.
      final p = (phase % (2 * math.pi)) / (2 * math.pi);
      if (p < stance) {
        final t = p / stance;
        return Offset(cx + stride - 2 * stride * t, _artH - 0.5);
      }
      final t = (p - stance) / (1 - stance);
      final eased = 0.5 - math.cos(t * math.pi) / 2;
      return Offset(
        cx - stride + 2 * stride * eased,
        _artH - 0.5 - math.sin(t * math.pi) * lift * amount,
      );
    }

    switch (state) {
      case PlayerState.hang:
      case PlayerState.climbUp:
        // Eller kenarı kavrar: kenarın gerçek yerine sabitlenir.
        final edgeX = _hangDir > 0 ? _hangCol * kTile : (_hangCol + 1) * kTile;
        final edge = toArt(edgeX.toDouble(), _hangRow * kTile.toDouble());
        frontHand = edge.translate(1.8, 0.6);
        backHand = edge.translate(-0.6, 1.2);
        arm2 = math.pi;
        jarAtHip = true;
        final t = state == PlayerState.climbUp
            ? (_stateTime / 0.32).clamp(0.0, 1.0)
            : 0.0;
        if (t == 0) {
          // Asılı: tutunma anındaki hızla savrulur, sonra durulur; bacaklar
          // boşlukta hafifçe sallanır.
          final sway = _hangSway.value + math.sin(_anim * 1.3) * 0.35;
          final dangle = math.sin(_anim * 2.1) * 0.8;
          hipY = 22;
          foot1 = Offset(cx + 1.5 + sway * 1.4 + dangle, 35.5);
          foot2 = Offset(
            cx - 1.5 + sway * 1.2 - dangle,
            35 - dangle.abs() * 0.6,
          );
          lean = -sway * 0.03;
        } else {
          // Kollarla çekinir, dizler toplanır; öndeki diz kenara atılır,
          // arkadaki ayak iter; beden doğrulurken ağırlık öne geçer.
          double ease(double x) => x * x * (3 - 2 * x);
          final pull = ease((t / 0.55).clamp(0.0, 1.0));
          final rise = ease(((t - 0.45) / 0.55).clamp(0.0, 1.0));
          hipY = 22 + 5 * rise;
          foot1 = Offset(
            cx + 1.5 + 2.5 * pull,
            35.5 - 8 * pull + 12 * rise - 4 * pull * (1 - rise),
          );
          foot2 = Offset(cx - 1.5 - 1.5 * rise, 35 - 3 * pull + 4.5 * rise);
          lean = 0.22 * pull * (1 - rise) + 0.12 * math.sin(rise * math.pi);
        }
      case PlayerState.swing:
        // İpte: eller başın üstünde, bacaklar salınımla savrulur.
        // İleri salınımda bacaklar öne uzanır, geri salınımda dizler toplanır
        // (salıncakta pompalamak gibi).
        final kick = (_ropeOmega * facing * 0.3).clamp(-0.7, 0.7);
        final fwd = math.max(0.0, kick);
        final tuck = math.max(0.0, -kick);
        foot1 = Offset(
          cx + 2 + fwd * 8 - tuck * 2,
          _artH - 2 - fwd * 4 - tuck * 5,
        );
        foot2 = Offset(
          cx - 1 + fwd * 6 - tuck * 3,
          _artH - 1 - fwd * 2 - tuck * 6,
        );
        arm2 = math.pi - 0.15;
        jarAtHip = true;
        onRope = true;
      case PlayerState.vine:
        // Ayaklar sırayla basar: basan ayak sarmaşıkta durur (beden yükselir),
        // öbürü bir üst tutamağa uzanır.
        double grip(double ph, double lo, double hi) {
          final q = (ph % 1 + 1) % 1;
          if (q < 0.5) return hi + (lo - hi) * (q / 0.5);
          final e = (q - 0.5) / 0.5;
          return lo + (hi - lo) * (e * e * (3 - 2 * e));
        }
        final q = _climbPhase / (2 * math.pi);
        foot1 = Offset(cx + 1.5, grip(q + 0.5, _artH, _artH - 6));
        foot2 = Offset(cx - 0.5, grip(q, _artH, _artH - 6));
        final p = math.sin(_climbPhase);
        arm2 = math.pi - 0.3 - p * 0.3;
        jarAtHip = true;
        onRope = true;
      case PlayerState.dead:
        foot1 = Offset(cx + 2, _artH);
        foot2 = Offset(cx - 2, _artH);
        arm2 = -0.3;
      case PlayerState.normal when swim:
        // Poz dik gövdeye göre kurulur (gövde sonra döner): yukarısı ileri,
        // aşağısı geri, +x karın yanı. Kavanoz taşıyan biri yan kulaç atar:
        // süzülürken alttaki kol ileri uzanır, üstteki kol uyluğa dayanır,
        // ayaklar hafifçe çırpar. Kulaçta kollar göğüste buluşur, bacaklar
        // makas gibi açılır; sonra bacaklar birden kapanır (itiş), alttaki
        // kol yeniden uzanır, üstteki geriye iter. Dururken suda dik durur,
        // bacaklar yavaşça çevrilir, kollar yanlarda kürek çeker.
        final g = _swimGlide;
        final k = _kick;
        final st = _stroke;
        hipY = 27;
        lean = 0;
        final open = st < 1 ? _ramp(st, 0.02, 0.36) : 0.0;
        final snap = st < 1 ? _ramp(st, 0.38, 0.6) : 1.0;
        final scissor = open * (1 - snap);
        final tread1 = Offset(
          cx + 2.5 + math.cos(k) * 2.2,
          _artH - 2.5 + math.sin(k) * 1.4,
        );
        final tread2 = Offset(
          cx - 2 - math.cos(k) * 2.2,
          _artH - 2.5 - math.sin(k) * 1.4,
        );
        final flutter = math.sin(k * 1.7) * 2.6 * (st < 1 ? 0 : 1);
        final glide1 = blendPose(
          Offset(cx + 1.6 + flutter, hipY + 14.2),
          Offset(cx + 7, hipY + 8),
          scissor,
        );
        final glide2 = blendPose(
          Offset(cx - 0.8 - flutter, hipY + 14.4),
          Offset(cx - 6, hipY + 11.5),
          scissor,
        );
        foot1 = blendPose(tread1, glide1, g);
        foot2 = blendPose(tread2, glide2, g);
        final sh = Offset(cx, hipY - 10);
        final scull = math.sin(k * 1.3) * 1.6;
        final chest1 = sh + Offset(4.5, 3);
        final chest2 = sh + Offset(3, 2.5);
        // Alttaki (öndeki) kol ileri ve aşağı uzanır: iri başın önünde
        // kalmasın, çenenin altından dışarı çıksın.
        final reach = sh + Offset(9.6, -3.4);
        final onThigh = Offset(cx + 2.6, hipY + 4.5);
        final lower = blendPose(blendPose(reach, chest1, open), reach, snap);
        final upper = blendPose(
          blendPose(onThigh, chest2, open),
          onThigh,
          snap,
        );
        frontHand = blendPose(sh + Offset(6.5 + scull, 3.5), lower, g);
        backHand = blendPose(sh + Offset(-5.5 - scull, 4), upper, g);
        arm2 = 0;
        jarAtHip = true;
      case PlayerState.normal when skiing:
        // Kayak duruşu: dizler kırık, gövde öne eğik, ayaklar tahtada.
        hipY = 30;
        lean = 0.28;
        foot1 = Offset(cx + 3, _artH - 0.5);
        foot2 = Offset(cx - 3, _artH - 0.5);
        arm2 = -0.7 + math.sin(_anim * 3) * 0.1;
      case PlayerState.normal:
        if (crouching) {
          hipY = 32;
          foot1 = stepFoot(cycle).translate(1.5, 0);
          foot2 = stepFoot(cycle + math.pi).translate(-1.5, 0);
          arm2 = 0.4;
          lean = 0.35;
        } else if (pushing) {
          // Sandığı iterken: gövde öne yaslanır, kollar ileri uzanır.
          lean = 0.45;
          hipY += 1.5;
          foot1 = stepFoot(cycle).translate(-2, 0);
          foot2 = stepFoot(cycle + math.pi).translate(-3, 0);
          arm2 = 1.45;
          jarAtHip = true;
          // Avuçlar sandığın yüzüne dayanır; dirsekler zorlanırken bükülür.
          frontHand = Offset(cx + 11.5, hipY - 9);
          backHand = Offset(cx + 11, hipY - 6);
        } else if (sneaking) {
          // Parmak uçlarında: hafif çömelik, dizler yüksek kalkar, kol dengede.
          lean = 0.22;
          hipY += 1.5;
          lift = 5;
          foot1 = stepFoot(cycle);
          foot2 = stepFoot(cycle + math.pi);
          arm2 = 1.1 + math.sin(cycle) * 0.15;
        } else if (amount < 0.05) {
          foot1 = Offset(cx + 2, _artH - 0.5);
          foot2 = Offset(cx - 2, _artH - 0.5);
          arm2 = 0.05;
        } else {
          foot1 = stepFoot(cycle);
          foot2 = stepFoot(cycle + math.pi);
          // Arka kol öndeki bacağın tersine sallanır; koşuda daha geniş.
          arm2 = -math.sin(cycle) * (0.45 + 0.6 * run) * amount;
        }
        // Havaya geçiş: kalkışta adım pozundan yumuşakça toplanır; tepe
        // noktasında dizler yükselmeden düşüşe doğru açılır.
        if (_air > 0.01) {
          final rise = 1 - _fallBlend;
          final a1 = blendPose(
            Offset(cx + 3, _artH - 2),
            Offset(cx + 5, _artH - 5),
            rise,
          );
          final a2 = blendPose(
            Offset(cx - 4, _artH),
            Offset(cx - 3, _artH - 1),
            rise,
          );
          foot1 = blendPose(foot1, a1, _air);
          foot2 = blendPose(foot2, a2, _air);
          arm2 += (-1.2 + 0.3 * rise - arm2) * _air;
          lean += (0.06 - lean) * _air;
        }
        // Bacak boyu yetmiyorsa kalça iner: basan ayak yerinden kaymaz,
        // kemik uzamaz.
        if (!onGround || _air > 0.5) break;
        for (final f in [foot1, foot2]) {
          if (f.dy >= _artH - 1) {
            hipY = lowerToReach(cx, hipY, f, (thigh + shin) * 0.985);
          }
        }
    }

    // Hâl değiştiyse önceki duruştan yenisine geçiş (yalnız asıl çizimde
    // başlar; kenar ışığı ve gölge aynı geçişi kullanır).
    if (!_rimPass) {
      final key = _poseKey;
      if (key != _poseMode) {
        if (_poseMode >= 0 && _lastPose != null) {
          _blendFrom = _lastPose;
          _blendStart = _anim;
          _blendDur = _blendFor(_poseMode, key);
        }
        _poseMode = key;
      }
    }
    final from = _blendFrom;
    var mix = 1.0;
    if (from != null) {
      final k = ((_anim - _blendStart) / _blendDur).clamp(0.0, 1.0);
      mix = k * k * (3 - 2 * k);
      if (k >= 1 && !_rimPass) _blendFrom = null;
    }
    Offset fromArt(Offset world) => toArt(world.dx, world.dy);
    if (mix < 1) {
      hipY =
          (from!.hipY - position.y) / _artScale +
          (hipY - (from.hipY - position.y) / _artScale) * mix;
      lean = from.lean + (lean - from.lean) * mix;
      foot1 = Offset.lerp(fromArt(from.foot1), foot1, mix)!;
      foot2 = Offset.lerp(fromArt(from.foot2), foot2, mix)!;
    }

    // Yürürken ağırlık ayaktan ayağa geçer: omuz adımla hafifçe öne arkaya
    // salınır, baş bir parça geriden gelir (adımın iki katı sıklıkta iner
    // kalkar).
    final gaitSway = walking && !crouching && !pushing ? amount : 0.0;
    final hip = Offset(cx, hipY);
    final headY = hipY - 18.5 + math.sin(cycle * 2 + 0.9) * 0.45 * gaitSway;
    final shoulder = Offset(
      cx + lean * 6 + math.sin(cycle) * 0.35 * gaitSway,
      hipY - 10,
    );
    final head = Offset(cx + 1 + lean * 9, headY);

    // Kavanozu tutan kol öne uzanır; yürürken hafifçe sallanır.
    // Tetikteyken (dururken) kavanoz göğse çekilir, el hafifçe titrer.
    final still = (1 - amount).clamp(0.0, 1.0) * _wary;
    final jarArm = shielded
        ? 1.9
        : (jarAtHip
              ? (pushing ? 1.4 : math.pi - 0.15)
              : (sneaking ? 1.5 : 0.55 + math.sin(cycle) * 0.22 * amount) +
                    still * (0.75 + math.sin(_anim * 37) * 0.03));
    Offset limbEnd(Offset from, double angle, double len) =>
        from + Offset(math.sin(angle) * len, math.cos(angle) * len);
    jarHand = limbEnd(shoulder, jarArm, 9.5);
    if (onRope) {
      // El ele, ipe tutunarak tırmanır; sallanırken eller kıpırdamaz.
      if (state == PlayerState.swing) {
        frontHand = Offset(cx + 0.8, shoulder.dy - 7);
        backHand = Offset(cx - 0.6, shoulder.dy - 3);
      } else {
        // El el üstüne: tutan el sarmaşıkta durur (bedene göre aşağı
        // kayar), öbürü yukarı uzanıp yeni tutamağı kavrar.
        double grip(double ph) {
          final q = (ph % 1 + 1) % 1;
          const hi = -10.0;
          const lo = 5.0;
          if (q < 0.5) return hi + (lo - hi) * (q / 0.5);
          final e = (q - 0.5) / 0.5;
          return lo + (hi - lo) * (e * e * (3 - 2 * e));
        }

        final q = _climbPhase / (2 * math.pi);
        frontHand = Offset(cx + 0.8, shoulder.dy + grip(q));
        backHand = Offset(cx - 0.6, shoulder.dy + grip(q + 0.5));
      }
    }
    // Kavanoz ipin ucunda bir yay: ivmeye gecikmeli tepki verir; adımla
    // hafifçe sekip dururken neredeyse kıpırdamaz.
    final swing =
        _jarSwing.value +
        math.sin(cycle * 2) * 0.06 * amount * (1 - _air) +
        math.sin(_anim * 1.7) * 0.03;
    var jar = swim
        ? hip.translate(
            7.5 + math.sin(_anim * 1.5) * 0.8,
            2 + _swimGlide * 2 + math.cos(_anim * 1.3) * 0.6,
          )
        : jarAtHip
        ? hip.translate(5, -1)
        : (shielded
              ? jarHand.translate(-1.5, 1.5)
              : jarHand + Offset(math.sin(swing) * 4.5, math.cos(swing) * 4.5));
    // Eller ve kavanoz da önceki duruştan geçer.
    var back = backHand ?? limbEnd(shoulder, arm2, 9.5);
    var front = frontHand ?? jarHand;
    if (mix < 1) {
      back = Offset.lerp(fromArt(from!.back), back, mix)!;
      front = Offset.lerp(fromArt(from.front), front, mix)!;
      jar = Offset.lerp(fromArt(from.jar), jar, mix)!;
    }
    if (!_rimPass) {
      Offset world(Offset a) {
        final v = _toWorld(a);
        return Offset(v.x, v.y);
      }

      _lastPose = _Pose(
        hipY: position.y + hipY * _artScale,
        lean: lean,
        foot1: world(foot1),
        foot2: world(foot2),
        back: world(back),
        front: world(front),
        jar: world(jar),
      );
    }

    final flicker = 0.85 + 0.15 * math.sin(_anim * 11) * math.sin(_anim * 3.7);
    final lightAmount = isDead ? 0.0 : (1 - 0.88 * _shieldS) * flicker;

    if (lightAmount > 0 && !_rimPass) {
      canvas.drawCircle(
        jar,
        64,
        Paint()
          ..shader = ui.Gradient.radial(
            jar,
            64,
            [
              _jarLight.withValues(alpha: 0.26 * lightAmount),
              _jarLight.withValues(alpha: 0.08 * lightAmount),
              _jarLight.withValues(alpha: 0),
            ],
            const [0, 0.4, 1],
          ),
      );
    }

    // Arkadaki kol ve bacak bir ton açık: iki bacak birbirine karışmaz,
    // derinlik okunur (kenar ışığı ve gölge geçişlerinde tek renk).
    final ink = _limb.color;
    final toon = _toon;
    final far = _rimPass
        ? ink
        : (toon
              ? Cartoon.charLit
              : Color.lerp(kInk, const Color(0xFF5A3A26), 0.32)!);

    // Topuktan parmağa: basışın sonunda topuk kalkar (burun yere iner),
    // havada burun yukarı döner, topuk yere değince ayak düzleşir.
    final rollK = walking && !swim ? amount * (1 - _air) : 0.0;
    double roll(double phase) {
      if (rollK <= 0) return 0;
      final p = (phase % (2 * math.pi)) / (2 * math.pi);
      double sm(double x) {
        final c = x.clamp(0.0, 1.0);
        return c * c * (3 - 2 * c);
      }

      if (p < stance) {
        final q = p / stance;
        return rollK *
            (q < 0.12
                ? -0.25 * (1 - sm(q / 0.12))
                : 0.45 * sm((q - 0.78) / 0.22));
      }
      final q = (p - stance) / (1 - stance);
      return rollK * (0.45 + (-0.25 - 0.45) * sm(q));
    }

    void leg(Offset target, {bool back = false, double pitch = 0}) {
      final (knee, foot) = solveLimb(hip, target, thigh, shin);
      if (!_rimPass) debugFeet.add(_toWorld(foot));
      _limb
        ..color = back ? far : ink
        ..strokeWidth = 4.4;
      _fill.color = _limb.color;
      // Uyluk kalın, baldır incelir.
      canvas.drawLine(hip, knee, _limb..strokeJoin = StrokeJoin.round);
      _limb.strokeWidth = 3.6;
      canvas.drawLine(knee, foot, _limb);
      if (swim) {
        // Yüzerken ayak ucu gergin: pabuç baldırın doğrultusunda uzanır.
        final d = foot - knee;
        canvas.save();
        canvas.translate(foot.dx, foot.dy);
        canvas.rotate(math.atan2(d.dy, d.dx));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(toon ? 2.6 : 1.8, toon ? 0.8 : 0.5),
            width: toon ? 8.4 : 6.2,
            height: toon ? 4 : 2.8,
          ),
          _fill,
        );
        canvas.restore();
        _limb.color = ink;
        _fill.color = ink;
        return;
      }
      // Küçük bot (denemede iri, karikatür pabuç); bilekten döner.
      if (pitch != 0) {
        canvas.save();
        canvas.translate(foot.dx, foot.dy);
        canvas.rotate(pitch);
        canvas.translate(-foot.dx, -foot.dy);
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: foot.translate(toon ? 2.4 : 1.6, toon ? -1 : -0.6),
          width: toon ? 8.8 : 6.4,
          height: toon ? 4.4 : 3,
        ),
        _fill,
      );
      if (pitch != 0) canvas.restore();
      _limb.color = ink;
      _fill.color = ink;
    }

    /// Kol: omuzdan dirseğe kalın, bileğe incelir; dirsek geriye kırılır.
    void arm(Offset target, {bool back = false}) {
      final (elbow, hand) = solveLimb(shoulder, target, 5, 5, bend: -1);
      _limb
        ..color = back ? far : ink
        ..strokeWidth = 3.4;
      canvas.drawLine(shoulder, elbow, _limb);
      _limb.strokeWidth = 2.6;
      canvas.drawLine(elbow, hand, _limb);
      _fill.color = _limb.color;
      canvas.drawCircle(hand, 1.7, _fill);
      _limb.color = ink;
      _fill.color = ink;
    }

    // Arka kol ve arka bacak.
    arm(back, back: true);
    leg(foot2, back: true, pitch: roll(cycle + math.pi));

    // İnce gövde; dizlere inen, arkası rüzgârla açılan uzun bir hırka.
    // Atkı, saç ve hırka bir yaya bağlı: hızlanınca açılır, frenlenince bir
    // an öne savrulur, dururken yavaşça sarkar.
    final wind = math.max(0.0, _scarf.value);
    final fling = math.max(0.0, -_scarf.value);
    _limb.strokeWidth = 8;
    canvas.drawLine(
      Offset(head.dx - 0.5, headY + 7),
      hip.translate(0, -1.5),
      _limb,
    );
    final flare = 1.5 + wind * 2.5 + math.sin(_anim * 4) * 0.4 * (0.3 + wind);
    canvas.drawPath(
      Path()
        ..moveTo(cx - 4.2, hipY - 8)
        ..lineTo(cx + 4.2 + lean * 4, hipY - 8)
        ..quadraticBezierTo(cx + 5.5, hipY + 1, cx + 4.6, hipY + 6)
        ..lineTo(cx - 4.5 - flare, hipY + 6.5 - flare * 0.5)
        ..quadraticBezierTo(cx - 5, hipY, cx - 4.2, hipY - 8)
        ..close(),
      _fill,
    );

    if (hasWings && !_rimPass) {
      _drawWings(canvas, Offset(cx - 1 + lean * 6, hipY - 10));
    }

    leg(foot1, pitch: roll(cycle));

    // Arkadan bir ses: baş geriye döner (beden yerinde kalır).
    final looking = _lookBackT > 0;
    if (looking) {
      canvas.save();
      canvas.translate(head.dx, 0);
      canvas.scale(-1, 1);
      canvas.translate(-head.dx, 0);
    }
    // Yüzerken baş gidiş yönüne bakar (boyun geriye kıvrılır).
    if (swim) {
      final neckPivot = Offset(head.dx - 1, headY + 6);
      canvas.save();
      canvas.translate(neckPivot.dx, neckPivot.dy);
      canvas.rotate(-0.55 * _swimGlide);
      canvas.translate(-neckPivot.dx, -neckPivot.dy);
    }
    // Denemede baş ve saç boyundan büyütülür (karikatür oranı).
    final bigHead = toon;
    if (bigHead) {
      final pivot = Offset(head.dx - 1, headY + 6);
      canvas.save();
      canvas.translate(pivot.dx, pivot.dy);
      canvas.scale(1.3);
      canvas.translate(-pivot.dx, -pivot.dy);
    }
    // Baş: yuvarlak kafatası, öne çıkan alın ve küçük burun, geriye çekilen
    // çene; dağınık saçlar rüzgârla arkaya yatar.
    canvas.drawCircle(head.translate(-0.3, -0.2), 6.0, _fill);
    canvas.drawPath(
      Path()
        ..moveTo(head.dx + 4.4, head.dy - 2.4)
        ..quadraticBezierTo(
          head.dx + 6.4,
          head.dy - 0.8,
          head.dx + 7.1,
          head.dy + 1.2,
        )
        ..lineTo(head.dx + 5.4, head.dy + 2.0)
        ..quadraticBezierTo(
          head.dx + 5.6,
          head.dy + 4.4,
          head.dx + 2.8,
          head.dy + 5.6,
        )
        ..lineTo(head.dx - 1.2, head.dy + 5.0)
        ..close(),
      _fill,
    );
    // Saç tek parça: alnın üstünden tepeye, ardından arkaya yatan üç tutam.
    final b = wind * 2.4;
    // Dururken saç kıpırdamaz; rüzgârda dalgalanır; düşerken havalanır,
    // yükselirken sarkar.
    final float = (_fallBlend - 0.5) * 2 * _air;
    double sw(int i) =>
        math.sin(_anim * 5 + i * 1.4) * (0.06 + wind * 0.55) -
        float * (1.4 + i * 0.5);
    Offset h(double x, double y) => head + Offset(x, y);
    // Suyun içinde saç süzülür: dururken yukarı kabarır, yüzerken ardında
    // akar.
    Offset tip(int i, double x, double y) {
      if (!swim) return h(x, y);
      final wv = math.sin(_anim * 2.6 + i * 1.3);
      const up = [Offset(-8, -10), Offset(-10.5, -6), Offset(-9.5, -1.5)];
      const trail = [Offset(-7.5, 3.5), Offset(-9.5, 7), Offset(-6.5, 9.5)];
      final o =
          Offset.lerp(up[i], trail[i], _swimGlide)! +
          Offset(wv * 0.9, wv * 0.7 * (1 - _swimGlide));
      return h(o.dx, o.dy);
    }

    final hair = Path()
      ..moveTo(h(5.8, -1.5).dx, h(5.8, -1.5).dy)
      ..quadraticBezierTo(
        h(7.2, -5).dx,
        h(7.2, -5).dy,
        h(4, -6.6).dx,
        h(4, -6.6).dy,
      )
      ..quadraticBezierTo(
        h(0.5, -8.6).dx,
        h(0.5, -8.6).dy,
        h(-4, -7.4).dx,
        h(-4, -7.4).dy,
      )
      ..lineTo(tip(0, -9.5 - b, -7 + sw(0)).dx, tip(0, -9.5 - b, -7 + sw(0)).dy)
      ..lineTo(h(-6.4, -4.6).dx, h(-6.4, -4.6).dy)
      ..lineTo(
        tip(1, -10.5 - b, -3 + sw(1)).dx,
        tip(1, -10.5 - b, -3 + sw(1)).dy,
      )
      ..lineTo(h(-6.8, -0.8).dx, h(-6.8, -0.8).dy)
      ..lineTo(
        tip(2, -9 - b * 0.8, 2 + sw(2)).dx,
        tip(2, -9 - b * 0.8, 2 + sw(2)).dy,
      )
      ..lineTo(h(-5.2, 3).dx, h(-5.2, 3).dy)
      ..lineTo(h(-2, -1).dx, h(-2, -1).dy)
      ..close();
    canvas.drawPath(hair, _fill);
    if (bigHead) canvas.restore();
    if (swim) canvas.restore();

    if (looking) canvas.restore();

    // Uzun atkı: boyuna dolanır, iki ucu ardında dalgalanır.
    final neck = Offset(head.dx - 1.5, headY + 7);
    final scarfPaint = toon && !_rimPass
        ? (Paint()..color = Cartoon.scarf)
        : _fill;
    canvas.drawOval(
      Rect.fromCenter(center: neck.translate(0.5, 0), width: 9, height: 4),
      scarfPaint,
    );
    for (final tail in const [0.0, 1.0]) {
      final len = 13.0 - tail * 4 + wind * 5;
      final top = <Offset>[];
      final bottom = <Offset>[];
      const n = 7;
      for (var i = 0; i <= n; i++) {
        final k = i / n;
        // Dururken aşağı sarkar, koşarken ve havada yatayda savrulur.
        // Suyun içinde ardında yavaşça dalgalanır.
        final sweep = swim ? 0.05 : (0.25 + wind * 0.75).clamp(0.0, 1.0);
        final wave = swim
            ? math.sin(_anim * (2.4 + tail) - k * 4 + tail) * k * 1.6
            : math.sin(_anim * (7 + tail * 2) - k * 5 + tail) *
                  k *
                  (0.6 + wind);
        final x =
            neck.dx -
            1 -
            k * len * (0.25 + sweep * 0.75) +
            tail +
            k * len * fling * 1.4;
        final y = neck.dy + 0.5 + k * len * (1 - sweep) * 0.9 + wave + tail;
        final half = 1.3 * (1 - k * 0.45);
        top.add(Offset(x, y - half));
        bottom.add(Offset(x, y + half));
      }
      final ribbon = Path()..addPolygon([...top, ...bottom.reversed], true);
      canvas.drawPath(ribbon, scarfPaint);
    }

    // Kavanozu tutan ön kol ve ip.
    arm(front);
    if (_rimPass || debugNoJar) {
      canvas.restore();
      return;
    }
    if (swim) {
      // Kavanoz kuşağa bağlı: ipinin ucunda suda süzülür.
      canvas.drawLine(
        hip.translate(2.5, -1),
        jar.translate(0, -5.4),
        Paint()
          ..color = kInk
          ..strokeWidth = 0.9,
      );
    } else if (!jarAtHip && !shielded) {
      canvas.drawLine(
        front,
        jar.translate(0, -5.4),
        Paint()
          ..color = kInk
          ..strokeWidth = 0.9,
      );
    }

    if (toon) {
      // İri kavanoz: uzaktan da okunur (yüzerken kolları örtmesin).
      canvas.save();
      canvas.translate(jar.dx, jar.dy);
      canvas.scale(swim ? 1.0 : 1.35);
      canvas.translate(-jar.dx, -jar.dy);
      _drawJar(canvas, jar, lightAmount);
      canvas.restore();
    } else {
      _drawJar(canvas, jar, lightAmount);
    }
    {
      // Işığın görünen merkezi: kavanozun bu karedeki gerçek yeri (kenar ışığı
      // ve duvar gölgesi geçişleri buraya gelmeden döner).
      _jarWorld = state == PlayerState.normal && !skiing && !isDead && !jarAtHip
          ? _toWorld(jar)
          : null;
    }

    if (lightAmount > 0.2) {
      canvas.drawCircle(
        jar,
        22,
        Paint()
          ..shader = ui.Gradient.radial(jar, 22, [
            _jarLight.withValues(alpha: 0.16 * lightAmount),
            _jarLight.withValues(alpha: 0),
          ]),
      );
    }
    canvas.restore();
  }

  void _drawJar(Canvas canvas, Offset c, double light) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: 6.4, height: 7.6),
      const Radius.circular(2.2),
    );
    canvas.drawRRect(
      body,
      Paint()..color = Color.lerp(kInk, _jarLight, 0.15 + 0.75 * light)!,
    );
    if (light > 0.2) {
      glowDot(canvas, c, 8, _jarLight, 0.55 * light);
      // Uçuşan ateşböcekleri.
      final fly = Paint()
        ..color = const Color(0xFFFFF6D8).withValues(alpha: light);
      for (var i = 0; i < 3; i++) {
        final t = _anim * (1.6 + i * 0.7) + i * 2.1;
        canvas.drawCircle(
          c + Offset(math.sin(t) * 1.8, math.cos(t * 1.3) * 2.2),
          0.7,
          fly,
        );
      }
    }
    canvas.drawRRect(
      body,
      Paint()
        ..color = kInk.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    // Camın yan yüzündeki ince parıltı: kavanoz olduğu uzaktan da seçilir.
    canvas.drawLine(
      c.translate(-1.9, -2.3),
      c.translate(-1.9, 1.4),
      Paint()
        ..color = const Color(0xFFFFF8E8).withValues(alpha: 0.25 + 0.35 * light)
        ..strokeWidth = 0.7
        ..strokeCap = StrokeCap.round,
    );
    // Kapak ve ip.
    canvas.drawRect(
      Rect.fromCenter(center: c.translate(0, -4.4), width: 5.4, height: 1.8),
      _fill,
    );
    canvas.drawArc(
      Rect.fromCenter(center: c.translate(0, -5.4), width: 4.4, height: 3.6),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = kInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }

  /// Hezarfen'in kanatları: süzülürken açılır, yoksa sırtta katlıdır.
  /// Kuklanın bir kanadı, sırttaki [root]tan (kukla birimi, yüz +x yönünde).
  /// Süzülürken açık, arkaya ve yukarı uzanır, ağır ağır çırpar; yerde sırta
  /// katlıdır. Uzaktaki kanat bedenin ardında, daha dik ve koyu; yakın kanat
  /// sırtın üstünden görünür, daha yatık.
  void _drawKuklaWing(Canvas canvas, Offset root, {required bool near}) {
    final open = _wingOpen;
    final flap = math.sin(_anim * 4.5 + (near ? 0 : 0.62)) * 0.10 * open;
    // Katlı kanat açılırken kamış uçları da arkaya doğru kademeli uzanır.
    final a = (near ? 1.15 - 1.53 * open : 0.95 - 1.67 * open) + flap;
    final len = 11.0 + (near ? 6.0 : 4.0) * open;
    final wide = 3.2 + 3.3 * open;
    canvas.save();
    canvas.translate(root.dx, root.dy);
    // Kanat arkaya (-x) uzanır, [a] kadar döner.
    canvas.rotate(-a);
    final wing = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-len * 0.45, -wide * 1.1, -len, -wide * 0.35)
      ..quadraticBezierTo(-len * 0.92, wide * 0.25, -len * 0.78, wide * 0.5)
      ..quadraticBezierTo(-len * 0.6, wide * 0.25, -len * 0.5, wide * 0.7)
      ..quadraticBezierTo(-len * 0.3, wide * 0.45, -len * 0.18, wide * 0.6)
      ..quadraticBezierTo(-len * 0.08, wide * 0.3, 0, 0)
      ..close();
    final cloth = Paint()
      ..color = (near ? const Color(0xFFE8D8BC) : const Color(0xFFB8A488))
          .withValues(alpha: near ? 0.9 : 0.85);
    final frame = Paint()
      ..color = kInk
      ..strokeWidth = 0.55
      ..style = PaintingStyle.stroke;
    canvas.drawPath(wing, cloth);
    // Kâğıt kanadın kamış iskeleti: kökten uca üç ince çubuk.
    final rib = Paint()
      ..color = kInk.withValues(alpha: 0.55)
      ..strokeWidth = 0.4;
    for (final (x, y) in const [(1.0, -0.35), (0.78, 0.5), (0.5, 0.7)]) {
      canvas.drawLine(
        Offset.zero,
        Offset(-len * x * 0.96, wide * y * 0.9),
        rib,
      );
    }
    canvas.drawPath(wing, frame);
    canvas.restore();
  }

  void _drawWings(Canvas canvas, Offset shoulder) {
    final cloth = Paint()
      ..color = const Color(0xFFE2D2B6).withValues(alpha: 0.88);
    final frame = Paint()
      ..color = kInk
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    if (gliding) {
      final flap = math.sin(_anim * 6) * 1.5;
      for (final s in [-1.0, 1.0]) {
        final wing = Path()
          ..moveTo(shoulder.dx, shoulder.dy)
          ..quadraticBezierTo(
            shoulder.dx + s * 12,
            shoulder.dy - 14 + flap,
            shoulder.dx + s * 26,
            shoulder.dy - 8 + flap,
          )
          ..lineTo(shoulder.dx + s * 22, shoulder.dy - 3)
          ..lineTo(shoulder.dx + s * 17, shoulder.dy - 1)
          ..lineTo(shoulder.dx + s * 10, shoulder.dy + 2)
          ..close();
        canvas.drawPath(wing, cloth);
        canvas.drawPath(wing, frame);
      }
    } else {
      final folded = Path()
        ..moveTo(shoulder.dx - 1, shoulder.dy - 2)
        ..lineTo(shoulder.dx - 7, shoulder.dy - 6)
        ..lineTo(shoulder.dx - 6, shoulder.dy + 9)
        ..lineTo(shoulder.dx - 1, shoulder.dy + 6)
        ..close();
      canvas.drawPath(folded, cloth);
      canvas.drawPath(folded, frame);
    }
  }
}

enum _ShadowMood { follow, lag, astray, sent, shy, guide, play }

/// Gölgenin oyunda dönüştüğü hayvanlar.
enum ShadowAnimal { rabbit, fox, deer, wolf, lion, horse, bird }

/// Bir karede çizilen duruş, dünyadaki yerleriyle (hâller arası geçiş için).
class _Pose {
  const _Pose({
    required this.hipY,
    required this.lean,
    required this.foot1,
    required this.foot2,
    required this.back,
    required this.front,
    required this.jar,
  });

  final double hipY;
  final double lean;
  final Offset foot1;
  final Offset foot2;
  final Offset back;
  final Offset front;
  final Offset jar;
}
