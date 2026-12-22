// Kandilci'nin huzmesi: fenerle birlikte akar (basamak basamak gelmez),
// kayada tam kesilir, fark edince ve dönünce tek karede sıçramaz.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/entities.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/level.dart';
import 'package:golge/game/lighting.dart';

const _hz = 120;

Future<List<Guard>> _start(GolgeGame game) async {
  game.onGameResize(Vector2(760, 686));
  game.debugLoadLevel(0);
  await game.ready();
  game.cinematic = false;
  return game.world.children.whereType<Guard>().toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<GolgeGame>('ışın ilk kaya yüzünde durur', GolgeGame.new, (
    game,
  ) async {
    final g = (await _start(game)).first;
    final lv = game.level;
    final c = g.lanternWorld.toOffset();
    for (var i = 0; i < 90; i++) {
      final a = i * 2 * math.pi / 90 + 0.01;
      final dx = math.cos(a), dy = math.sin(a);
      final d = lv.rayToRock(c, dx, dy, 400);
      bool rock(double r) => lv.cellAt(c.dx + dx * r, c.dy + dy * r) == '#';
      for (var r = 0.0; r < d - 0.05; r += 0.5) {
        expect(rock(r), isFalse, reason: 'açı $a, uzaklık $r / $d');
      }
      if (d < 400) expect(rock(d + 0.05), isTrue, reason: 'açı $a');
    }
  });

  testWithGame<GolgeGame>('huzme fenerle akar', GolgeGame.new, (game) async {
    for (final g in (await _start(game)).take(4)) {
      Offset? last;
      double? edge;
      var moved = 0;
      for (var f = 0; f < _hz * 5; f++) {
        game.update(1 / _hz);
        final l = g.lanternWorld.toOffset();
        final b = g.litBeams.first.getBounds();
        // Huzme fenerden çıkar.
        final e = g.beamFacing > 0 ? b.left : b.right;
        expect((e - l.dx).abs(), lessThan(0.01));
        if (last != null && (l.dx - last.dx).abs() > 0.05) {
          moved++;
          expect((e - edge!) - (l.dx - last.dx), closeTo(0, 0.01));
        }
        last = l;
        edge = e;
      }
      expect(moved, greaterThan(50));
    }
  });

  testWithGame<GolgeGame>(
    'fark edince menzil, dönünce ışık sıçramaz',
    GolgeGame.new,
    (game) async {
      final g = (await _start(game)).first;
      var range = g.beamRange, side = g.beamFacing, level = g.beamLevel;
      var turns = 0, maxStep = 0.0, reached = 0.0;
      for (var f = 0; f < _hz * 12; f++) {
        // Birkaç saniye sonra Sâye önünde belirir.
        final p = game.player!;
        if (f > _hz * 6 && !p.isDead) {
          p.position.setValues(
            g.position.x + g.facing * 150,
            g.position.y + 20,
          );
          p.velocity.setZero();
        }
        game.update(1 / _hz);
        maxStep = math.max(maxStep, (g.beamRange - range).abs());
        range = g.beamRange;
        reached = math.max(reached, range);
        if (g.beamFacing != side) {
          turns++;
          // Yön değişirken ışık kısıktır.
          expect(math.min(level, g.beamLevel), lessThan(0.25));
        }
        side = g.beamFacing;
        level = g.beamLevel;
      }
      expect(turns, greaterThan(0));
      expect(maxStep, lessThan(8));
      expect(reached, greaterThan(Guard.viewDistance * 1.2));
    },
  );

  testWithGame<GolgeGame>('boşlukta huzme tam açılır', GolgeGame.new, (
    game,
  ) async {
    await _start(game);
    final lv = game.level;
    // Kayaya değmeyen bir yer.
    Offset? free;
    for (var r = 10; r < lv.height && free == null; r++) {
      for (var c = 2; c < lv.width - 14 && free == null; c++) {
        var ok = true;
        for (var y = r - 6; y <= r + 6 && ok; y++) {
          for (var x = c; x <= c + 9 && ok; x++) {
            ok = !lv.solid(x, y);
          }
        }
        if (ok) free = Offset((c + 0.5) * kTile, (r + 0.5) * kTile);
      }
    }
    final b = lv.lanternBeams(free!, 1, 240, [154]).single.getBounds();
    expect(b.width, closeTo(240, 0.5));
    expect(b.height, closeTo(308, 0.5));
  });

  testWithGame<GolgeGame>(
    'Sâye\'nin ışığı duvara değince çember birden değişmez',
    GolgeGame.new,
    (game) async {
      game.onGameResize(Vector2(760, 686));
      // Gökyolu: bol boşluk.
      game.debugLoadLevel(2);
      await game.ready();
      final layer = game.descendants().whereType<LightingLayer>().first;
      final lv = game.level;
      const r = 200.0;
      // Işığın kayaya yeni değdiği yer: 6 birim önce hiç değmiyordu.
      Offset? open;
      for (var y = 250.0; y < lv.pixelHeight - 250 && open == null; y += 32) {
        for (var x = 250.0; x < 6000 && open == null; x += 6) {
          final o = Offset(x, y);
          if (lv.visibility(o, r) == null &&
              lv.visibility(o + const Offset(6, 0), r) != null) {
            open = o;
          }
        }
      }
      expect(open, isNotNull);
      Future<List<int>> cut(Offset o) async {
        final rec = PictureRecorder();
        final canvas = Canvas(rec)
          ..drawPaint(Paint()..color = const Color(0xFF000000))
          ..translate(200 - o.dx, 200 - o.dy);
        layer.debugOccluded(canvas, o, r);
        final img = await rec.endRecording().toImage(400, 400);
        final b = (await img.toByteData())!;
        // Merkezden sola: kayadan uzaktaki yarı.
        return [
          for (final x in const [30, 60, 90, 120, 150, 180, 200])
            b.getUint8((200 * 400 + x) * 4 + 3),
        ];
      }

      final a = await cut(open!), b = await cut(open + const Offset(6, 0));
      for (var i = 0; i < a.length; i++) {
        expect((a[i] - b[i]).abs(), lessThan(14), reason: '$a\n$b');
      }
    },
  );
}
