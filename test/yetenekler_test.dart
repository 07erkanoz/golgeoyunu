// Sâye'nin yetenekleri (yetenekler.dart, player.dart): yuvarlanmak ve
// Kandilci'nin gölgesine girmek; Yerebatan'daki öğretme alanı baştan sona.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/player.dart';
import 'package:golge/game/yetenekler.dart';

const _dt = 1 / 60;

Future<Player> _koy(GolgeGame g, double col, {bool ac = true}) async {
  if (ac) {
    g.onGameResize(Vector2(901, 1000));
    g.debugLoadLevel(0);
    await g.ready();
    g.cinematic = false;
  }
  final p = g.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, 13.0 * kTile), Player.w, Player.h),
  );
  p.velocity.setZero();
  _calis(g, 0.2);
  return p;
}

void _calis(GolgeGame g, double sn, [bool Function()? dur]) {
  for (var i = 0; i < sn * 60; i++) {
    if (dur?.call() ?? false) return;
    g.update(_dt);
  }
}

void _tus(GolgeGame g, {int yon = 0, bool asagi = false, bool yukari = false}) {
  g.controls.keyboard
    ..left = yon < 0
    ..right = yon > 0
    ..down = asagi
    ..up = yukari;
}

double _s(Player p) => p.center.x / kTile;

/// [hedef] sütununa dek koşar; takılırsa ↓ ile yuvarlanır.
void _kosYuvarlan(GolgeGame g, double hedef, double sn) {
  final p = g.player!;
  var t = 0.0;
  while (_s(p) < hedef && t < sn && !p.isDead) {
    _tus(g, yon: 1, asagi: !p.yuvarlaniyor && p.velocity.x.abs() < 30);
    g.update(_dt);
    t += _dt;
  }
  _tus(g);
}

Guard _bekci(GolgeGame g, double col) => g.world.children
    .whereType<Guard>()
    .firstWhere((k) => (k.center.x / kTile - col).abs() < 15);

void main() {
  testWithGame<GolgeGame>(
    'alçak geçitten yürünmez, koşarken ↓ ile yuvarlanılır',
    GolgeGame.new,
    (game) async {
      final p = await _koy(game, 403);
      _tus(game, yon: 1);
      _calis(game, 3);
      expect(_s(p), lessThan(408), reason: 'ayakta geçilmez');
      await _koy(game, 403, ac: false);
      _tus(game, yon: 1);
      _calis(game, 3, () => _s(p) > 406);
      _tus(game, yon: 1, asagi: true);
      _calis(game, 0.1);
      expect(p.yuvarlaniyor, isTrue);
      _calis(game, 1.2);
      expect(_s(p), greaterThan(410));
      expect(p.yuvarlaniyor, isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'geçidin dibine dayanan da ↓ ile geçer, içinde sıkışmaz',
    GolgeGame.new,
    (game) async {
      final p = await _koy(game, 414);
      _tus(game, yon: 1);
      _calis(game, 1);
      _tus(game, yon: 1, asagi: true);
      _calis(game, 0.1);
      _tus(game);
      _calis(game, 2);
      expect(_s(p), greaterThan(418));
    },
  );

  testWithGame<GolgeGame>('dururken ↓ çömeltir, yuvarlamaz', GolgeGame.new, (
    game,
  ) async {
    final p = await _koy(game, 403);
    _tus(game, yon: 1, asagi: true);
    _calis(game, 0.5);
    expect(p.crouching, isTrue);
    expect(p.yuvarlanma, 0);
  });

  testWithGame<GolgeGame>(
    'Kandilci\'nin yanından yuvarlanarak sıyrılır',
    GolgeGame.new,
    (game) async {
      final p = await _koy(game, 421);
      final g = _bekci(game, 429);
      // Saklanır; Kandilci yaklaşıp dibine gelince içinden yuvarlanır.
      _calis(game, 30, () => g.facing < 0 && g.center.x - p.center.x < 90);
      expect(p.isDead, isFalse);
      _tus(game, yon: 1);
      _calis(game, 1, () => p.velocity.x > 100);
      _tus(game, yon: 1, asagi: true);
      _calis(game, 0.6);
      expect(p.isDead, isFalse);
      expect(p.center.x, greaterThan(g.center.x));
      _kosYuvarlan(game, 441, 10);
      expect(p.isDead, isFalse);
      expect(_s(p), greaterThan(440));
    },
  );

  testWithGame<GolgeGame>(
    'uçurumun önünde ↓ yuvarlamaz, çömeltir',
    GolgeGame.new,
    (game) async {
      final p = await _koy(game, 403);
      // Yarasa Galerisi'nden önceki iskele: ötesi su.
      p.position.setFrom(
        Level.standOn(Vector2(4 * kTile, 13.0 * kTile), Player.w, Player.h),
      );
      _calis(game, 0.2);
      final kenar = [
        for (var c = 5; c < 40; c++)
          if (!'#='.contains(game.level.cell(c, 14))) c,
      ].first;
      _tus(game, yon: 1);
      _calis(game, 6, () => p.center.x > (kenar - 2) * kTile);
      _tus(game, yon: 1, asagi: true);
      _calis(game, 0.2);
      expect(p.yuvarlanma, 0);
      expect(p.crouching, isTrue);
    },
  );

  for (final (ad, tas, kapi, son) in [
    ('birinci', 443.0, 451, 470.0),
    ('süreli', 476.0, 485, 504.0),
  ]) {
    testWithGame<GolgeGame>(
      'Tasvir odası ($ad): gölgesine girilen Kandilci ağır kolu indirir',
      GolgeGame.new,
      (game) async {
        final p = await _koy(game, tas);
        final k = game.world.children.whereType<AgirKapi>().firstWhere(
          (k) => (k.position.x / kTile).floor() == kapi,
        );
        // Süreli kapı kapanırsa oyuncu yeniden dener: en çok üç kez.
        var deneme = 0;
        while (!k.opening && deneme < 3 && !p.isDead) {
          deneme++;
          _calis(game, 6, () => !p.shadowSent);
          if ((_s(p) - tas - 0.5).abs() > 0.4) await _koy(game, tas, ac: false);
          _tus(game, yukari: true);
          _calis(game, 0.05);
          _tus(game);
          expect(p.steeringShadow, isTrue);
          // Gölgeyi sağa yürüt: parmaklıktan geçer, Kandilci'ye değer.
          _tus(game, yon: 1);
          _calis(game, 11, () => p.tutulan != null || !p.steeringShadow);
          if (p.tutulan == null) continue;
          _calis(game, 1.2);
          if (p.tutulan case final g?) {
            expect(
              game.camera.visibleWorldRect.deflate(kTile).left < g.center.x &&
                  game.camera.visibleWorldRect.deflate(kTile).right >
                      g.center.x,
              isTrue,
              reason: 'yürütülen Kandilci ekranda',
            );
          }
          _calis(game, 9, () => p.tutulan == null);
          _tus(game);
          _kosYuvarlan(game, kapi + 2, 6);
        }
        // ignore: avoid_print
        print('$ad: $deneme deneme');
        expect(p.isDead, isFalse);
        expect(k.opening, isTrue, reason: 'kapı açık kalır');
        _kosYuvarlan(game, son, 14);
        expect(p.isDead, isFalse, reason: 'şaşkın Kandilci\'nin yanından');
        expect(_s(p), greaterThan(son - 0.1));
      },
    );
  }

  testWithGame<GolgeGame>(
    'Kandilci odanın neresinde, hangi yöne bakarsa baksın gölge girer',
    GolgeGame.new,
    (game) async {
      final p = await _koy(game, 443);
      final g = _bekci(game, 459);
      for (final (x, yon) in [
        (453.0, -1),
        (453.0, 1),
        (456.0, -1),
        (460.0, -1),
        (460.0, 1),
        (465.0, -1),
        (457.0, 1),
        (465.5, 1),
      ]) {
        await _koy(game, 443, ac: false);
        _calis(game, 9, () => !p.shadowSent && !g.saskin);
        g
          ..position.x = x * kTile
          ..facing = yon
          ..state = GuardState.patrol
          ..suspicion = 0;
        _tus(game, yukari: true);
        _calis(game, 0.05);
        _tus(game, yon: 1);
        _calis(game, 11.5, () => p.tutulan != null || !p.steeringShadow);
        expect(p.tutulan, g, reason: 'Kandilci $x, yön $yon');
        _tus(game);
        p.releaseShadow();
        _calis(game, 0.2);
        expect(p.isDead, isFalse);
      }
    },
  );

  testWithGame<GolgeGame>(
    'süreli kapı iner, kol yeniden işler; süre dolunca Kandilci serbest kalır',
    GolgeGame.new,
    (game) async {
      final p = await _koy(game, 476);
      final k = game.world.children.whereType<AgirKapi>().firstWhere(
        (k) => k.sureli,
      );
      final g = _bekci(game, 493);
      void gir() {
        _tus(game, yukari: true);
        _calis(game, 0.05);
        _tus(game);
        _tus(game, yon: 1);
        _calis(game, 11, () => p.tutulan != null || !p.steeringShadow);
        _tus(game);
      }

      gir();
      expect(p.tutulan, g);
      expect(g.tutuldu, isTrue);
      _calis(game, Player.tasvirSure + 1);
      expect(g.tutuldu, isFalse);
      expect(p.steeringShadow, isFalse);
      expect(k.solid, isTrue);
      k.ac(p.position);
      _calis(game, 2);
      expect(k.solid, isFalse);
      _calis(game, 12);
      expect(k.solid, isTrue, reason: 'indi');
      expect(k.opening, isFalse);
      k.ac(p.position);
      _calis(game, 2);
      expect(k.solid, isFalse, reason: 'yeniden kalkar');
    },
  );

  testWithGame<GolgeGame>(
    'kolu indirecek Kandilci yoksa kapı kilitli kalmaz',
    GolgeGame.new,
    (game) async {
      await _koy(game, 443);
      for (final g in game.world.children.whereType<Guard>().toList()) {
        g.removeFromParent();
      }
      _calis(game, 2);
      expect(
        game.world.children.whereType<AgirKapi>().every((k) => k.opening),
        isTrue,
      );
    },
  );
}
