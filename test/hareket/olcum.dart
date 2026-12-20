// Hareket ölçümü: Sâye'nin kuklası kare kare izlenir; yere basan ayağın
// kayması ve eklemlerin tek karelik sıçramaları sayıya dökülür.
//
// Ölçüler piksel (dünya birimi, 1280x720 ekranda 1:1) ve 60 Hz'e göre:
// - kayma: iki karede de yerdeki ayak ucunun yatay yer değiştirmesi.
// - pozSicrama: eklemin gövdeye göre yerinin ikinci farkı
//   |r(t) - 2r(t-1) + r(t-2)|. Düzgün harekette küçüktür; poz tek karede
//   başka yere atlarsa atlama kadar büyür.
// - isinlanma: gövdenin yerinin ikinci farkı (eklem sıçramasından ayrı:
//   kenara yapışma, sarmaşığa geçiş gibi gövdenin kendisinin atlaması).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/player.dart';

/// Yerdeki ayak ucu sayılmak için zemine en çok bu kadar yakın olmalı.
const kZeminPayi = 0.6;

/// `--dart-define=TANI=true`: eşiği aşan her kare yazılır.
const _tani = bool.fromEnvironment('TANI');
const _taniEsik = int.fromEnvironment('TANI_ESIK', defaultValue: 4);
const _taniKayma = 0.5;

const kAyakUclari = ['topuk', 'parmak', 'arkaTopuk', 'arkaParmak'];

class Olay {
  Olay(this.kare, this.eklem, this.deger, this.durum);
  final int kare;
  final String eklem;
  final double deger;
  final String durum;
  @override
  String toString() =>
      'kare $kare $eklem ${deger.toStringAsFixed(2)} px ($durum)';
}

class Olcum {
  Olcum(this.ad, this.hz);
  final String ad;
  final int hz;

  final kaymalar = <double>[];
  Olay? enKotuKayma;
  Olay? enKotuPoz;
  Olay? enKotuGovde;
  int kare = 0;

  double get kaymaMaks => enKotuKayma?.deger ?? 0;
  double get kaymaP95 => _p95(kaymalar);
  double get pozSicrama => enKotuPoz?.deger ?? 0;
  double get isinlanma => enKotuGovde?.deger ?? 0;

  static double _p95(List<double> v) {
    if (v.isEmpty) return 0;
    final s = [...v]..sort();
    return s[(0.95 * s.length).ceil() - 1];
  }

  String satir() =>
      '| $ad | $hz | ${kaymaMaks.toStringAsFixed(2)} | '
      '${kaymaP95.toStringAsFixed(2)} | ${pozSicrama.toStringAsFixed(2)} | '
      '${isinlanma.toStringAsFixed(2)} | ${kaymalar.length} |';

  @override
  String toString() =>
      '$ad @$hz Hz: kayma maks ${kaymaMaks.toStringAsFixed(2)} '
      '(p95 ${kaymaP95.toStringAsFixed(2)}, ${kaymalar.length} örnek; '
      '$enKotuKayma), poz sıçraması ${pozSicrama.toStringAsFixed(2)} '
      '($enKotuPoz), gövde ${isinlanma.toStringAsFixed(2)} ($enKotuGovde)';
}

/// Oyunu sabit adımla sürer, her karede oyuncuyu çizip ölçer.
class Izleyici {
  Izleyici(this.game, this.olcum) : dt = 1 / olcum.hz;

  final GolgeGame game;
  final Olcum olcum;
  final double dt;

  final _r = <Map<String, Vector2>>[];
  final _govde = <Vector2>[];
  Map<String, Vector2>? _onceki;
  bool _oncekiYerde = false;

  /// Ölçmeden ilerler (hazırlık); geçmiş sıfırlanır.
  void bekle(double saniye) {
    for (var t = 0.0; t < saniye - 1e-9; t += dt) {
      game.update(dt);
    }
    _r.clear();
    _govde.clear();
    _onceki = null;
  }

  /// [saniye] boyunca ölçerek ilerler; [her] her kareden önce çağrılır.
  void olc(double saniye, {void Function(int kare)? her}) {
    final n = (saniye * olcum.hz).round();
    for (var i = 0; i < n; i++) {
      her?.call(i);
      game.update(dt);
      _kare();
    }
  }

  String get _durum {
    final p = game.player!;
    final s = p.swimming ? 'swim' : p.state.name;
    return '$s${p.onGround ? '/yer' : ''}';
  }

  void _kare() {
    final p = game.player!;
    final rec = ui.PictureRecorder();
    p.renderTree(ui.Canvas(rec));
    rec.endRecording().dispose();
    final j = {for (final e in p.debugJoints.entries) e.key: e.value.clone()};
    if (j.isEmpty) return;
    final k = olcum.kare++;
    final govde = p.debugVisualCenter;
    final yerde = p.onGround && p.state == PlayerState.normal && !p.swimming;
    // Kayma: iki karede de yerdeyken zemine değen ayak ucu yerinde kalmalı.
    final onceki = _onceki;
    if (onceki != null && yerde && _oncekiYerde) {
      final zemin = p.position.y + Player.h;
      for (final u in kAyakUclari) {
        final a = onceki[u], b = j[u];
        if (a == null || b == null) continue;
        if ((a.y - zemin).abs() > kZeminPayi ||
            (b.y - zemin).abs() > kZeminPayi) {
          continue;
        }
        final kayma = (b.x - a.x).abs();
        if (_tani && kayma > _taniKayma) {
          // ignore: avoid_print
          print(
            'TANI kayma kare $k $u ${kayma.toStringAsFixed(2)} $_durum '
            'x ${a.x.toStringAsFixed(1)}→${b.x.toStringAsFixed(1)} '
            'hız ${p.velocity.x.toStringAsFixed(0)}',
          );
        }
        olcum.kaymalar.add(kayma);
        if (kayma > olcum.kaymaMaks) {
          olcum.enKotuKayma = Olay(k, u, kayma, _durum);
        }
      }
    }
    // Poz sıçraması: eklemin gövdeye göre yerinin ikinci farkı.
    final r = {for (final e in j.entries) e.key: e.value - govde};
    _r.add(r);
    _govde.add(govde);
    if (_r.length > 3) _r.removeAt(0);
    if (_govde.length > 3) _govde.removeAt(0);
    if (_r.length == 3) {
      for (final ad in r.keys) {
        final a = _r[0][ad], b = _r[1][ad], c = _r[2][ad];
        if (a == null || b == null || c == null) continue;
        final d = (c - b * 2 + a).length;
        if (_tani && d > _taniEsik) {
          String f(Vector2 v) =>
              '(${v.x.toStringAsFixed(1)},${v.y.toStringAsFixed(1)})';
          // ignore: avoid_print
          print(
            'TANI kare $k $ad ${d.toStringAsFixed(2)} $_durum '
            '${f(a)} ${f(b)} ${f(c)} '
            'yön ${p.facing} hız ${p.velocity.x.toStringAsFixed(0)},'
            '${p.velocity.y.toStringAsFixed(0)}',
          );
        }
        if (d > olcum.pozSicrama) {
          olcum.enKotuPoz = Olay(k, ad, d, _durum);
        }
      }
      final g = (_govde[2] - _govde[1] * 2 + _govde[0]).length;
      if (g > olcum.isinlanma) {
        olcum.enKotuGovde = Olay(k, 'gövde', g, _durum);
      }
    }
    _onceki = j;
    _oncekiYerde = yerde;
  }
}

/// [hz]'te 60 Hz'e göre ölçek: ikinci fark dt² ile küçülür; sıçrama
/// (tek karelik atlama) küçülmez. Eşikler bu yüzden 60 Hz'te verilir ve
/// yüksek hızda aynı kalır.
double hzOrani(int hz) => math.pow(60 / hz, 2).toDouble();
