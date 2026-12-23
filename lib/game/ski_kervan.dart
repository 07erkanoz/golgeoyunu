import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'golge_game.dart';
import 'level.dart';
import 'palette.dart';
import 'player.dart';
import 'rig.dart' show approach;
import 'strings.dart';

// X · Palandöken: yalnız zıplanan iniş yerine üç cevap. Zıpla (uçurum, kaya,
// atılan fener), çömel (Kandilcilerin gerdiği fenerli ip, balonların ışığı,
// dağın soluğu) ve hızlan (karşı yamaçtaki kervana yetiş).

/// Bölümün kayak engelleri (levels.dart skiRun).
class SkiRun {
  const SkiRun({
    this.ropes = const [],
    this.lanterns = const [],
    this.breaths = const [],
    this.caravan,
    this.bells = const [],
  });

  /// Köy çanlarının sütunları (gorevler_gok.dart KoyCani).
  final List<int> bells;

  /// Fenerli iplerin sütunları.
  final List<int> ropes;

  /// Kervandan fener atılan sütunlar: önünde ve ardında uçurum, kaya, ip,
  /// keskin tümsek olmayan yerler (havalanan oyuncu inişini seçemez).
  final List<int> lanterns;

  /// Dağın soluduğu yerler: (ilk, son sütun).
  final List<(int, int)> breaths;

  /// Kervanın göründüğü yol: (ilk, son sütun).
  final (int, int)? caravan;
}

/// Kandilcilerin yolun iki yanına gerdiği ip: üç fener baş hizasında sallanır.
/// Ayakta geçen ışığa yakalanır; çömelen altından süzülür. Çok yüksekten
/// atlayan üstünden de aşar.
class FenerIpi extends PositionComponent with HasGameReference<GolgeGame> {
  FenerIpi(int col, double zemin)
    : super(position: Vector2((col + 0.5) * kTile, zemin), priority: 21);

  static const double yari = 46;
  double _t = 0;
  double _gecti = -1;
  bool _uyardi = false;

  @override
  void update(double dt) {
    _t += dt;
    if (_gecti >= 0) _gecti += dt;
    final p = game.player;
    if (p == null || p.isDead || game.cinematic) return;
    final dx = position.x - p.center.x;
    if (!_uyardi && dx > 0 && dx < 460) {
      _uyardi = true;
      GameAudio.instance.play('suspect', volume: 0.35, minGapMs: 900);
      game.introduceOnce('fenerIpi');
    }
    if (dx.abs() > 26 || _gecti >= 0) return;
    // Başın ve ayağın kardan yüksekliği.
    final ayak = position.y - (p.position.y + Player.h);
    if (ayak > 104) {
      _gecti = 0;
      return;
    }
    if (p.crouching && ayak < 16) {
      if (dx < -10) {
        _gecti = 0;
        GameAudio.instance.play('glide', volume: 0.5);
        game.skiFx?.trick(S.of('trickDuck'));
      }
      return;
    }
    if (dx.abs() < 15) p.die(cause: DeathCause.light);
  }

  @override
  void render(Canvas canvas) {
    final direk = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF17100E);
    for (final x in const [-yari, yari]) {
      canvas.drawLine(Offset(x, 16), Offset(x + x.sign * 4, -112), direk);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 2), width: 24, height: 9),
        Paint()..color = const Color(0xFFB8C4D4),
      );
    }
    final esinti =
        math.sin(_t * 1.7) * 3 +
        (_gecti >= 0 ? math.sin(_gecti * 9) * 9 * math.exp(-_gecti * 1.4) : 0);
    Offset ip(double u) => Offset(
      -yari - 4 + (2 * yari + 8) * u + esinti * math.sin(math.pi * u),
      -110 + 34 * math.sin(math.pi * u),
    );
    final hat = Path()..moveTo(ip(0).dx, ip(0).dy);
    for (var k = 1; k <= 14; k++) {
      hat.lineTo(ip(k / 14).dx, ip(k / 14).dy);
    }
    canvas.drawPath(
      hat,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFF2A1E1A),
    );
    for (final (u, boy) in const [(0.24, 38.0), (0.5, 40.0), (0.76, 38.0)]) {
      final o = ip(u);
      final alt = o + Offset(esinti * 0.5, boy);
      canvas.drawLine(o, alt, Paint()..color = const Color(0xFF2A1E1A));
      // Işık: aşağı ve yana yayılan soğuk hale.
      canvas.drawCircle(
        alt,
        40,
        Paint()
          ..shader = Gradient.radial(alt, 40, [
            kCold.withValues(alpha: 0.36 + 0.06 * math.sin(_t * 6 + u * 9)),
            kCold.withValues(alpha: 0),
          ]),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: alt, width: 11, height: 15),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF1A2226),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: alt, width: 7, height: 10),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFC8F4EE),
      );
    }
  }
}

/// Dağın soluğu: aralıklı, güçlü karşı rüzgâr. Önce kar yerden kalkar ve
/// uğultu gelir, sonra eser. Ayakta kayan yavaşlar; çömelen yarıp geçer.
class DagSolugu extends Component with HasGameReference<GolgeGame> {
  DagSolugu(this.x0, this.x1) : super(priority: 24);

  final double x0, x1;
  static const double uyari = 1.1, eser = 2.0, dinlen = 1.7;
  double _t = 0;
  bool _ses = false;

  bool covers(double x) => x >= x0 && x <= x1;

  double get _evre => _t % (uyari + eser + dinlen);

  /// 0-1: rüzgârın gücü.
  double get guc {
    final e = _evre;
    if (e < uyari || e > uyari + eser) return 0;
    return math.min(1, math.min(e - uyari, uyari + eser - e) / 0.35);
  }

  @override
  void update(double dt) {
    final p = game.player;
    if (p == null || !covers(p.center.x)) {
      _t = 0;
      _ses = false;
      return;
    }
    game.introduceOnce('dagSolugu');
    _t += dt;
    if (_evre < 0.1) _ses = false;
    if (!_ses && _evre > 0.15) {
      _ses = true;
      GameAudio.instance.play('gust', volume: 0.7, minGapMs: 1500);
    }
    if (guc > 0 && !p.isDead) p.skiWind(guc, dt);
  }

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (p == null || !covers(p.center.x)) return;
    final on = (_evre / uyari).clamp(0.0, 1.0) * (_evre > uyari + eser ? 0 : 1);
    final g = guc;
    if (on <= 0 && g <= 0) return;
    final view = game.camera.visibleWorldRect;
    final n = (26 + 50 * g).round();
    final cizgi = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < n; i++) {
      final hiz = 700 + (i % 7) * 120;
      final x = view.right - ((_t * hiz + i * 211.7) % (view.width + 200)) + 60;
      final y = view.top + (i * 97.3 % view.height);
      final boy = (26 + (i % 5) * 16) * (0.4 + g);
      cizgi
        ..strokeWidth = 1.2 + (i % 3) * 0.6
        ..color = const Color(0xFFE8F0FA)
            .withValues(alpha: (0.10 + 0.24 * g) * on);
      canvas.drawLine(
        Offset(x, y),
        Offset(x + boy, y - boy * 0.12 + math.sin(_t * 5 + i) * 3),
        cizgi,
      );
    }
  }
}

/// Karşı yamaçta giden Kandilci kervanı: kızaklar, fenerler. Sâye hızlandıkça
/// yaklaşır, yavaşladıkça uzaklaşır; yaklaşınca Kandilciler önüne fener atar.
/// Yetişen kervanı geçer: önünü kesip ışıklarından pay alır.
class KervanYarisi extends Component with HasGameReference<GolgeGame> {
  KervanYarisi(this.x0, this.x1, this.fenerler) : super(priority: 0);

  final double x0, x1;
  final List<int> fenerler;
  double _t = 0;

  /// Aradaki yol: 1 uzak, 0 yan yana.
  double ara = 1;
  double _gorun = 0;
  int _sira = 0;
  int _numara = 0;
  bool gecti = false;
  double _gectiT = 0;

  @override
  void update(double dt) {
    _t += dt;
    final p = game.player;
    if (p == null || p.isDead) return;
    final x = p.center.x;
    final burada = x > x0 && x < x1;
    _gorun = approach(_gorun, burada && _gectiT < 4 ? 1 : 0, dt, 0.8);
    if (gecti) {
      _gectiT += dt;
      return;
    }
    if (!burada) return;
    game.introduceOnce('kervan');
    // 400 piksel/sn'den hızlı olan yaklaşır.
    final v = p.skiSpeed;
    ara -= (v - 385) / 385 * dt * 0.012;
    // Her numara (ipin altından süzülmek, takla) bir adım yaklaştırır.
    final n = game.skiFx?.toplam ?? 0;
    if (n > _numara) ara -= 0.022 * (n - _numara);
    _numara = n;
    ara = ara.clamp(0.0, 1.0);
    if (ara <= 0) {
      gecti = true;
      GameAudio.instance.play('memory', volume: 0.6);
      game
        ..introduceOnce('kervanGecti')
        ..gainFirefly()
        ..gainFirefly();
      game.skiFx?.trick(S.of('trickCaravan'), weight: 2);
      return;
    }
    // Sıradaki fener, Sâye oraya bir buçuk saniye kala atılır.
    while (_sira < fenerler.length) {
      final hx = (fenerler[_sira] + 0.5) * kTile;
      if (hx < x + 200) {
        _sira++; // geçilmiş (bölüm ortasında yeniden doğuldu)
        continue;
      }
      if (hx > x + math.max(280, v) * 1.7) break;
      _sira++;
      _firlat(hx);
    }
  }

  void _firlat(double hx) {
    final y = game.skiSurface?.at(hx);
    if (y == null) return;
    final view = game.camera.visibleWorldRect;
    game.world.add(
      AtilanFener(
        Vector2(view.left + view.width * 0.78, view.top + view.height * 0.44),
        Vector2(hx, y),
      ),
    );
    game.introduceOnce('atilanFener');
  }

  @override
  void render(Canvas canvas) {
    if (_gorun < 0.01) return;
    final view = game.camera.visibleWorldRect;
    final w = view.width, h = view.height;
    // Karşı sırt: ekranın üst üçte birinde, alacakaranlıkta soluk.
    double sirt(double x) =>
        view.top +
        h * (0.47 + 0.14 * (1 - _gorun)) +
        math.sin((x + view.left * 0.25) * 0.0042) * 26 +
        math.sin((x + view.left * 0.25) * 0.011 + 1) * 9 +
        (x - w / 2) * 0.1;
    final lt = game.skiLight;
    final yol = Path()..moveTo(view.left - 10, sirt(0));
    final kenar = Path()..moveTo(view.left - 10, sirt(0));
    for (var x = 0.0; x <= w + 20; x += 20) {
      yol.lineTo(view.left + x, sirt(x));
      kenar.lineTo(view.left + x, sirt(x));
    }
    // İnce bir sırt: altı pusa karışır, ardındaki dağların rengi kalır.
    for (var x = w + 20; x >= -10; x -= 20) {
      yol.lineTo(view.left + x, sirt(x) + 170);
    }
    yol.close();
    final ton = Color.lerp(lt.snowShade, lt.deep, 0.62)!;
    canvas.drawPath(
      yol,
      Paint()
        ..shader = Gradient.linear(
          Offset(0, view.top + h * 0.45),
          Offset(0, view.top + h * 0.45 + 175),
          [
            Color.lerp(ton, lt.snowLit, 0.12)!.withValues(alpha: _gorun),
            ton.withValues(alpha: 0.7 * _gorun),
            ton.withValues(alpha: 0),
          ],
          const [0, 0.35, 1],
        ),
    );
    canvas.drawPath(
      kenar,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = lt.snowLit.withValues(alpha: 0.4 * _gorun),
    );
    // Kızaklar: uzakken ekranın sağ kenarında, yaklaşınca Sâye'nin hizasında.
    final bas = w * (0.36 + 0.5 * ara) - _gectiT * w * 0.3;
    for (var i = 3; i >= 0; i--) {
      final x = bas + i * 62;
      if (x > w + 60 || x < -60) continue;
      final o = Offset(view.left + x, sirt(x));
      final eg = math.atan2(sirt(x + 8) - sirt(x - 8), 16);
      canvas
        ..save()
        ..translate(o.dx, o.dy + 1)
        ..rotate(eg);
      _kizak(canvas, i);
      canvas.restore();
    }
  }

  /// Zincirli usta: soğuk fenerlerin arasında tek sıcak ışık onun kandili;
  /// Sâye geçerken bir an parlar.
  void _usta(Canvas c, double sal) {
    final parla = gecti ? math.exp(-math.pow(_gectiT - 1, 2) * 2) : 0.0;
    final o = Offset(15 + sal, -17);
    final r = 15 + 22 * parla;
    c
      ..drawCircle(
        o,
        r,
        Paint()
          ..shader = Gradient.radial(o, r, [
            kWarmLight.withValues(alpha: (0.6 + 0.3 * parla) * _gorun),
            kWarmLight.withValues(alpha: 0),
          ]),
      )
      ..drawCircle(
        o,
        2 + 1.4 * parla,
        Paint()..color = const Color(0xFFFFF0C8).withValues(alpha: _gorun),
      );
  }

  void _kizak(Canvas c, int i) {
    final kara = Paint()
      ..color = const Color(0xFF120D12).withValues(alpha: 0.92 * _gorun);
    // Kızak: kıvrık burunlu tahta.
    c.drawPath(
      Path()
        ..moveTo(-20, -3)
        ..lineTo(18, -3)
        ..quadraticBezierTo(27, -4, 25, -12)
        ..lineTo(21, -8)
        ..lineTo(-20, -8)
        ..close(),
      kara,
    );
    // Yük ve kukuletalı Kandilci.
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-19, -20, -3, -7),
        const Radius.circular(3),
      ),
      kara,
    );
    final sal = math.sin(_t * 5 + i * 1.3) * 1.2;
    c.drawPath(
      Path()
        ..moveTo(-2, -7)
        ..quadraticBezierTo(0, -24, 6 + sal, -31)
        ..quadraticBezierTo(13 + sal, -29, 12, -20)
        ..lineTo(14, -7)
        ..close(),
      kara,
    );
    if (i == 1) return _usta(c, sal);
    // Sırıkta fener.
    final f = Offset(20 + sal, -30 + sal);
    c.drawLine(
      const Offset(10, -14),
      const Offset(20, -36),
      Paint()
        ..strokeWidth = 1.6
        ..color = kara.color,
    );
    c.drawCircle(
      f,
      17,
      Paint()
        ..shader = Gradient.radial(f, 17, [
          kCold.withValues(alpha: 0.55 * _gorun),
          kCold.withValues(alpha: 0),
        ]),
    );
    c.drawCircle(
      f,
      2.6,
      Paint()..color = const Color(0xFFD6FAF4).withValues(alpha: 0.95 * _gorun),
    );
  }
}

/// Kervandan atılan fener: yayla gelir, karda kırılıp yanar. İneceği yer
/// baştan parlar; üstünden atlanır.
class AtilanFener extends PositionComponent with HasGameReference<GolgeGame> {
  AtilanFener(this.from, this.to) : super(position: to.clone(), priority: 22);

  final Vector2 from, to;
  static const double ucus = 1.25, yanar = 2.6;
  double _t = 0;
  bool _dustu = false;

  @override
  void update(double dt) {
    _t += dt;
    if (!_dustu && _t >= ucus) {
      _dustu = true;
      GameAudio.instance.play('shatter', volume: 0.4, minGapMs: 200);
    }
    if (_t > ucus + yanar) {
      removeFromParent();
      return;
    }
    final p = game.player;
    if (!_dustu || p == null || p.isDead) return;
    if (_t < ucus + yanar - 0.3 &&
        (p.center.x - to.x).abs() < 17 &&
        to.y - (p.position.y + Player.h) < 20) {
      p.die(cause: DeathCause.light);
    }
  }

  @override
  void render(Canvas canvas) {
    final k = (_t / ucus).clamp(0.0, 1.0);
    // İniş yeri.
    final sonuk = _dustu
        ? ((ucus + yanar - _t) / 0.5).clamp(0.0, 1.0)
        : k * (0.6 + 0.4 * math.sin(_t * 18));
    canvas.save();
    canvas.scale(1, 0.32);
    canvas.drawCircle(
      Offset.zero,
      46,
      Paint()
        ..shader = Gradient.radial(Offset.zero, 46, [
          kCold.withValues(alpha: 0.55 * sonuk),
          kCold.withValues(alpha: 0),
        ]),
    );
    canvas.restore();
    if (!_dustu) {
      final o = Offset(
        (from.x - to.x) * (1 - k),
        (from.y - to.y) * (1 - k) - 90 * math.sin(math.pi * k),
      );
      canvas.drawCircle(
        o,
        20,
        Paint()
          ..shader = Gradient.radial(o, 20, [
            kCold.withValues(alpha: 0.7),
            kCold.withValues(alpha: 0),
          ]),
      );
      canvas.drawCircle(o, 4, Paint()..color = const Color(0xFFD6FAF4));
      return;
    }
    // Soğuk alevler.
    for (var i = 0; i < 5; i++) {
      final x = (i - 2) * 7.5;
      final boy =
          (22 + 9 * math.sin(_t * 13 + i * 2)) *
          sonuk *
          (1 - (i - 2).abs() / 5);
      canvas.drawPath(
        Path()
          ..moveTo(x - 4.5, 2)
          ..quadraticBezierTo(
            x - 4,
            -boy * 0.5,
            x + math.sin(_t * 9 + i) * 3,
            -boy,
          )
          ..quadraticBezierTo(x + 5, -boy * 0.45, x + 4.5, 2)
          ..close(),
        Paint()
          ..color = Color.lerp(
            kCold,
            const Color(0xFFE8FFFB),
            i.isEven ? 0.2 : 0.6,
          )!.withValues(alpha: 0.75 * sonuk),
      );
    }
  }
}
