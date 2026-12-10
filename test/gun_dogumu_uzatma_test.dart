// Gün Doğumu uzatması (tools/gun_dogumu_uzatma.py): Güneş Aynaları,
// Gözcülerin Yolu, Sarsılan Yamaç.
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/levels.dart';
import 'package:golge/game/maps.dart';
import 'package:golge/game/player.dart';

const _dt = 1 / 60;
const _at = 261;

int get _lv => levels.indexWhere((d) => identical(d.map, kMapGunDogumu));

Future<Player> _place(GolgeGame game, int col, int row) async {
  game.debugLoadLevel(_lv);
  await game.ready();
  game.cinematic = false;
  final p = game.player!;
  p.position.setFrom(
    Level.standOn(Vector2(col * kTile, row * kTile), Player.w, Player.h),
  );
  return p;
}

void _run(GolgeGame g, double s) {
  for (var t = 0.0; t < s; t += _dt) {
    g.update(_dt);
  }
}

T _near<T extends PositionComponent>(GolgeGame g, double x) {
  final all = g.world.children.whereType<T>().toList()
    ..sort(
      (a, b) => (a.position.x - x).abs().compareTo((b.position.x - x).abs()),
    );
  return all.first;
}

/// Sola yaslanmış duvara zıplayıp tutunmayı ve tırmanmayı dener; çıktıysa
/// true.
bool _climb(GolgeGame g, Player p, double topY) {
  final k = g.controls.keyboard
    ..jump = true
    ..right = true;
  var up = false;
  for (var i = 0; i < 180 && !up; i++) {
    k.up = p.state == PlayerState.hang;
    g.update(_dt);
    if (p.onGround && p.position.y + Player.h <= topY + 1) up = true;
    if (p.onGround && i > 20) k.jump = false;
  }
  k
    ..jump = false
    ..right = false
    ..up = false;
  return up;
}

Gate _gate(GolgeGame g, int col) => _near<Gate>(g, col * kTile.toDouble());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>(
    'Güneş Aynaları: ayna döndürülünce huzme kilide varır, kapı açılır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 18, 19);
      _run(game, 0.3);
      final gate = _gate(game, _at + 35);
      _run(game, 0.5);
      expect(gate.opening, isFalse, reason: 'ayna başta kilide bakmamalı');
      final k = game.controls.keyboard..right = true;
      for (var i = 0; i < 120 && p.center.x < (_at + 20.3) * kTile; i++) {
        game.update(_dt);
      }
      k
        ..right = false
        ..up = true;
      _run(game, 0.1);
      k.up = false;
      _run(game, 3);
      expect(gate.opening, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Güneş Aynaları: aynanın taşına yerden çıkılmaz',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 50, 19);
      _run(game, 0.3);
      expect(_climb(game, p, 16 * kTile.toDouble()), isFalse);
    },
  );

  testWithGame<GolgeGame>(
    'Güneş Aynaları: sandık taşa itilir, üstünden çıkılır, ayna kapıyı açar',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 42, 19);
      _run(game, 0.3);
      final crate = _near<Crate>(game, (_at + 44) * kTile.toDouble());
      final k = game.controls.keyboard..right = true;
      for (
        var i = 0;
        i < 600 && crate.position.x < (_at + 51) * kTile - 1;
        i++
      ) {
        game.update(_dt);
      }
      k.right = false;
      expect(crate.position.x, greaterThan((_at + 50.9) * kTile));
      _run(game, 0.2);
      // Sandığın üstüne.
      k
        ..jump = true
        ..right = true;
      for (
        var i = 0;
        i < 60 && !(p.onGround && p.position.y < 18.5 * kTile);
        i++
      ) {
        game.update(_dt);
        if (p.position.x > crate.position.x + 4) k.right = false;
      }
      k
        ..jump = false
        ..right = false;
      _run(game, 0.2);
      expect(p.position.y + Player.h, closeTo(crate.position.y, 2));
      expect(
        _climb(game, p, 16 * kTile.toDouble()),
        isTrue,
        reason: 'sandıktan taşa çıkılmalı',
      );
      // Korkuluğun üstünden zıplayıp aynaya yürü.
      for (var i = 0; i < 240 && p.center.x < (_at + 55.3) * kTile; i++) {
        k
          ..right = true
          ..jump = p.center.x < (_at + 54) * kTile && i % 30 < 15;
        game.update(_dt);
      }
      k
        ..jump = false
        ..right = false;
      _run(game, 0.3);
      // Atalet aynanın ötesine taşıdıysa geri dön.
      for (var i = 0; i < 120 && p.center.x > (_at + 55.8) * kTile; i++) {
        k.left = true;
        game.update(_dt);
      }
      k.left = false;
      _run(game, 0.3);
      k
        ..right = false
        ..up = true;
      _run(game, 0.1);
      k.up = false;
      _run(game, 3);
      expect(_gate(game, _at + 78).opening, isTrue);
    },
  );

  testWithGame<GolgeGame>(
    'Sarsılan Yamaç: basamaklardan sırta çıkılır',
    GolgeGame.new,
    (game) async {
      final p = await _place(game, _at + 176, 19);
      _run(game, 0.3);
      final k = game.controls.keyboard..right = true;
      var top = false;
      var held = 0;
      for (var i = 0; i < 60 * 12 && !top; i++) {
        // Yerdeyken zıplamayı bırakıp yeniden bas (her basamakta bir
        // sıçrayış); çıkıntıya tutunursa yukarı çık.
        held = p.onGround ? (held + 1) % 20 : held;
        k
          ..jump = !p.onGround || held > 2
          ..up = p.state == PlayerState.hang;
        game.update(_dt);
        top = p.onGround && p.position.y + Player.h <= 11 * kTile + 1;
      }
      k
        ..right = false
        ..jump = false
        ..up = false;
      expect(
        top,
        isTrue,
        reason:
            'sütun ${p.position.x ~/ kTile}, satır ${p.position.y ~/ kTile}',
      );
      expect(p.isDead, isFalse);
    },
  );

  // Gözcülerin Yolu: durmadan koşan kimi anda yakalanır, kimi anda geçer
  // (zamanlama ister; yarık süzülerek aşılır).
  final caught = <double, bool>{};
  for (final wait in [0.0, 0.7, 1.4, 2.1, 2.8, 3.5]) {
    testWithGame<GolgeGame>(
      'Gözcülerin Yolu: $wait sn bekleyip koş',
      GolgeGame.new,
      (game) async {
        final p = await _place(game, _at + 102, 19);
        _run(game, wait + 0.3);
        final k = game.controls.keyboard..right = true;
        for (
          var t = 0.0;
          t < 12 && p.position.x < (_at + 157) * kTile && !p.isDead;
          t += _dt
        ) {
          k.jump =
              p.position.x > (_at + 125) * kTile &&
              p.position.x < (_at + 134) * kTile;
          game.update(_dt);
        }
        expect(
          !p.isDead || p.deathCause == DeathCause.light,
          isTrue,
          reason: 'yalnız Gözcü yakalamalı',
        );
        caught[wait] = p.isDead;
      },
    );
  }
  test('Gözcülerin Yolu zamanlama ister', () {
    expect(caught.values.where((c) => c), isNotEmpty);
    expect(caught.values.where((c) => !c), isNotEmpty);
  });
}
