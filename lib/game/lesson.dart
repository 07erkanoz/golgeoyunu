import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../settings.dart';
import 'audio.dart';
import 'creatures.dart';
import 'entities.dart';
import 'gizlilik.dart' show saklar;
import 'golge_game.dart';
import 'hints.dart';
import 'legends.dart';
import 'level.dart';
import 'mechanics.dart';
import 'palette.dart';
import 'player.dart';
import 'puzzles.dart';
import 'rig.dart' show approach;
import 'shadow_decoy.dart';
import 'strings.dart';
import 'umay.dart';
import 'yetenekler.dart';

// ============================================================ Öğretmen
//
// İlk bölüm oyunu oynatarak öğretir. Her durakta tek bir iş istenir:
//  1. Üstte bir kart: ne yapacağı (başlık), nasıl yapacağı (bu cihazın
//     kontrolüyle tam bir cümle) ve neden.
//  2. Ekranda parmak hareketi gösterilir (touch_controls.dart; düğme
//     modunda o düğme ışır).
//  3. Dünyada, dokunulacak şeyin üstünde bir ok sallanır.
//  4. Oyuncu işi yapınca kart onaylar, sıradaki işe geçer.
// Yapılmadan geçilen iş kendiliğinden kapanır; hiçbir şey zorla durdurulmaz.
// İpuçları kapalıysa öğretmen de susar. Metinler dersler_metin olarak bu
// dosyanın sonundadır; perde ve fısıltılar gibi seslendirilmez.

/// Kartta o an yazacak ders metninin anahtarı ve gösterilecek hareket
/// (Hints.tarif anahtarı; null: hareket gösterilmez).
typedef DersHali = (String metin, String? el);

class Ders {
  const Ders(
    this.key,
    this.from,
    this.to, {
    required this.bitti,
    this.el,
    this.minRow,
    this.maxRow,
    this.hal,
    this.hedef,
    this.okuma,
    this.acil = false,
  });

  final String key;

  /// Dersin geçerli olduğu sütunlar [from, to) ve satırlar.
  final int from, to;
  final int? minRow, maxRow;

  /// Öğretilen hareket.
  final String? el;

  /// Oyuncu işi yaptı mı.
  final bool Function(GolgeGame) bitti;

  /// Dersin içinde durum değişince kart da değişir (ör. saklandı).
  final DersHali? Function(GolgeGame)? hal;

  /// Dünyada okla gösterilen yer.
  final Vector2? Function(GolgeGame)? hedef;

  /// Yalnız okunacak kart: bu kadar saniye görününce biter.
  final double? okuma;

  /// Tehlike: efsane adı ekrandayken de görünür.
  final bool acil;
}

// ------------------------------------------------------- yardımcılar

T? _yakin<T extends PositionComponent>(
  GolgeGame g,
  double sutun, [
  double pay = 4,
]) {
  T? en;
  var enD = pay * kTile;
  for (final c in g.world.children.whereType<T>()) {
    final d = (c.toRect().center.dx - (sutun + 0.5) * kTile).abs();
    if (d < enD) {
      enD = d;
      en = c;
    }
  }
  return en;
}

double _sutun(GolgeGame g) => g.player!.center.x / kTile;
double _satir(GolgeGame g) => g.player!.center.y / kTile;
Vector2 _hucre(double c, double r) => Vector2((c + 0.5) * kTile, r * kTile);
Vector2 _ustu(PositionComponent c) {
  final r = c.toRect();
  return Vector2(r.center.dx, r.top);
}

bool _kolCekildi(GolgeGame g, double c) => _yakin<Lever>(g, c)?.pulled ?? false;
Vector2 _kolUstu(double c, double r) => _hucre(c, r);

bool _bocekVar(GolgeGame g, double c, double pay) =>
    _yakin<FireflySwarm>(g, c, pay)?.taken == false;

WaterBasin? _hazne(GolgeGame g) =>
    g.world.children.whereType<WaterBasin>().firstOrNull;

GiantPerde? _perde(GolgeGame g) =>
    g.world.children.whereType<GiantPerde>().where((p) => p.puzzle).firstOrNull;

/// Öndeki en yakın sütun gölgesi (Fener Dersi'nin sütunları).
Vector2? _ondekiSutun(GolgeGame g) {
  final c0 = _sutun(g).floor();
  for (var c = c0; c < c0 + 9; c++) {
    if (saklar(g.level.cell(c, 13))) return _hucre(c.toDouble(), 11.4);
  }
  return null;
}

/// Bölüm sırasıyla dersler (bölüm numarası → dersler).
final dersler = <int, List<Ders>>{
  0: [
    // ------------------------------------------------- Sütunlar Ormanı
    Ders('yuru', 0, 6, el: 'sag', bitti: (g) => _sutun(g) > 4.6),
    Ders(
      'bocek',
      5,
      10,
      bitti: (g) => !_bocekVar(g, 7, 2),
      hedef: (g) => _hucre(7, 12.6),
    ),
    Ders(
      'zipla',
      9,
      18,
      el: 'zipla',
      bitti: (g) => _sutun(g) > 16 && g.player!.onGround,
      hedef: (g) => _hucre(14.5, 12.6),
    ),
    Ders(
      'tirman',
      16,
      20,
      minRow: 7,
      el: 'yukari',
      bitti: (g) => _satir(g) < 7 && g.player!.onGround,
      hedef: (g) => _hucre(17, 11.6),
    ),
    Ders(
      'umay',
      17,
      25,
      maxRow: 7,
      bitti: (g) => _yakin<UmayTree>(g, 19)?.awake ?? false,
      hedef: (g) => _hucre(19, 4),
    ),
    // ------------------------------------------------------ Eski Depo
    Ders(
      'sandik',
      24,
      35,
      minRow: 10,
      el: 'sag',
      bitti: (g) =>
          (_yakin<Crate>(g, 31, 6)?.position.x ?? 0) > 33.6 * kTile ||
          _satir(g) < 11,
      // Sandığın önüne geçmiş: ardına dönmesi gerekir.
      hal: (g) {
        final s = _yakin<Crate>(g, 31, 6);
        return s != null && g.player!.center.x > s.position.x + Crate.side
            ? ('sandikArkasi', null)
            : null;
      },
      hedef: (g) {
        final s = _yakin<Crate>(g, 31, 6);
        return s == null ? null : _ustu(s);
      },
    ),
    Ders(
      'kenar',
      28,
      36,
      minRow: 7,
      el: 'zipla',
      bitti: (g) => _satir(g) < 11 && _sutun(g) > 34.6 && g.player!.onGround,
      hal: (g) =>
          g.player!.state == PlayerState.hang ? ('kenarda', 'yukari') : null,
      hedef: (g) => _hucre(35, 10.6),
    ),
    Ders(
      'kol',
      47,
      57,
      el: 'yukari',
      bitti: (g) => _kolCekildi(g, 50),
      hedef: (g) => _kolUstu(50, 12.8),
    ),
    // ----------------------------------------------------- Fener Dersi
    Ders('kandilci', 60, 69, okuma: 7, bitti: (g) => _sutun(g) >= 69),
    Ders(
      'saklan',
      66,
      105,
      bitti: (g) => _sutun(g) >= 104,
      hal: (g) => g.player!.hidden ? ('saklandin', null) : null,
      hedef: (g) => g.player!.hidden ? null : _ondekiSutun(g),
    ),
    Ders(
      'sal',
      104,
      122,
      el: 'bocek',
      bitti: (g) => _sutun(g) >= 121.5,
      hal: (g) {
        if (_yakin<Guard>(g, 115, 9)?.distracted ?? false) {
          return ('salindi', 'sag');
        }
        if (g.fireflies == 0) return ('bocekYok', null);
        return null;
      },
      hedef: (g) => g.fireflies == 0 && _bocekVar(g, 106.5, 2)
          ? _hucre(106.5, 12.6)
          : null,
    ),
    Ders('ampul', 122, 136, okuma: 7, bitti: (g) => _sutun(g) >= 136),
    // ------------------------------------------------------ Paslı Kapı
    Ders(
      'yuksekKol',
      157,
      171,
      minRow: 11,
      bitti: (g) => _kolCekildi(g, 165),
      hedef: (g) {
        final s = _yakin<Crate>(g, 160, 5);
        if (_sutun(g) < 163 && s != null && s.position.x < 161.6 * kTile) {
          return _ustu(s);
        }
        return _kolUstu(165, 8.8);
      },
    ),
    Ders(
      'yuksekKolda',
      162,
      168,
      maxRow: 10,
      el: 'yukari',
      bitti: (g) => _kolCekildi(g, 165),
      hedef: (g) => _kolUstu(165, 8.8),
    ),
    // -------------------------------------------------- Yarasa Galerisi
    Ders(
      'yarasa',
      174,
      200,
      el: 'usulca',
      bitti: (g) => _sutun(g) >= 199,
      hal: (g) => g.controls.sneak ? ('yarasada', 'sag') : null,
    ),
    Ders(
      'gozcu',
      199,
      207,
      bitti: (g) => _sutun(g) >= 207,
      hedef: (g) {
        final w = _yakin<Watcher>(g, 205);
        return w == null ? null : _hucre(205, 10.2);
      },
    ),
    // ------------------------------------------------------------ Terazi
    Ders(
      'terazi',
      206,
      219,
      maxRow: 10,
      el: 'sag',
      bitti: (g) => _sutun(g) >= 218 && g.player!.onGround,
      hal: (g) => _yakin<Crate>(g, 212, 3)?.riding is LiftPan
          ? ('kefe', 'zipla')
          : null,
      hedef: (g) {
        final s = _yakin<Crate>(g, 210, 6);
        if (s == null) return null;
        if (s.riding is! LiftPan) return _ustu(s);
        final kefe = _yakin<LiftPan>(g, 215.5, 1.5);
        return kefe == null ? null : _ustu(kefe);
      },
    ),
    // ------------------------------------------------------ Yırtık Perde
    Ders(
      'perde',
      221,
      236,
      el: 'yukari',
      bitti: (g) => _perde(g)?.solved ?? false,
      hal: (g) {
        final p = _perde(g);
        return p != null && p.goodStop != null && p.stop == p.goodStop
            ? ('perdede', null)
            : null;
      },
      hedef: (g) {
        final p = _perde(g);
        if (p == null || p.solved) return null;
        if (p.goodStop != null && p.stop == p.goodStop) {
          return Vector2(
            p.position.x + p.size.x * GiantPerde.markAt,
            p.position.y - 104,
          );
        }
        final ip = g.world.children.whereType<PerdeCord>().firstOrNull;
        return ip == null ? null : ip.position - Vector2(0, 3.2 * kTile);
      },
    ),
    // --------------------------------------- Işıkla Gölgenin Köprüsü
    Ders('isikKopru', 236, 245, el: 'sag', bitti: (g) => _sutun(g) >= 244),
    Ders(
      'golgeKopru',
      244,
      253,
      el: 'comel',
      bitti: (g) => _sutun(g) >= 252,
      hal: (g) => g.player!.crouching ? ('golgeKopruda', 'comelSag') : null,
    ),
    // -------------------------------------------------------- Dar Geçit
    Ders(
      'curuk',
      252,
      263,
      el: 'bocek',
      bitti: (g) => _sutun(g) >= 262,
      hal: (g) {
        if (_yakin<Guard>(g, 262, 12) == null) return ('curukBos', 'zipla');
        return g.fireflies == 0 ? ('curukBoceksiz', null) : null;
      },
      hedef: (g) => _hucre(259, 9.4),
    ),
    // ------------------------------------------------------- Su Haznesi
    Ders(
      'vana',
      265,
      280,
      el: 'yukari',
      bitti: (g) => _sutun(g) >= 279 && _satir(g) < 11,
      hal: (g) {
        final h = _hazne(g);
        if (h == null) return null;
        if (g.player!.riding is FloatPlank) return ('tahtada', null);
        final asagi = _satir(g) > 11;
        if (h.target >= h.low - 1) {
          return asagi ? ('doldur', 'yukari') : ('dibeIn', 'sag');
        }
        return asagi ? ('tahtayaBin', 'zipla') : null;
      },
      hedef: (g) {
        final h = _hazne(g);
        if (h == null || g.player!.riding is FloatPlank) return null;
        final asagi = _satir(g) > 11;
        if (h.target >= h.low - 1) return _hucre(273, 17);
        if (!asagi) return _hucre(269, 8.6);
        final t = _yakin<FloatPlank>(g, 276.5, 3);
        return t == null ? null : _ustu(t);
      },
    ),
    // ---------------------------------------------------- Medusa Salonu
    Ders(
      'medusa',
      287,
      312,
      minRow: 11,
      bitti: (g) => _sutun(g) >= 311,
      hal: _medusaHali,
    ),
    Ders(
      'kalkan',
      311,
      334,
      el: 'sag',
      bitti: (g) =>
          (_yakin<MedusaHead>(g, 332)?.sealed ?? false) || _sutun(g) >= 333.5,
      hal: _medusaHali,
      hedef: (g) {
        final k = g.world.children.whereType<ShieldCrate>().firstOrNull;
        return k == null || k.toRect().center.dx < g.player!.center.x
            ? null
            : _ustu(k);
      },
    ),
    // ------------------------------------------------------- Sal Kanalı
    Ders(
      'sal_bin',
      335,
      373,
      minRow: 11,
      bitti: (g) => _sutun(g) >= 372 && g.player!.riding is! Raft,
      hal: (g) {
        if (g.player!.riding is! Raft) return null;
        return _sutun(g) > 368 ? ('salIn', 'zipla') : ('salda', 'sag');
      },
      hedef: (g) {
        if (g.player!.riding is Raft) return null;
        final s = g.world.children.whereType<Raft>().firstOrNull;
        return s == null ? null : _ustu(s);
      },
    ),
    // ------------------------------------------------------ Gölge Kapısı
    Ders(
      'golge',
      374,
      386,
      el: 'yukari',
      bitti: (g) => _kolCekildi(g, 392),
      hal: (g) => g.player!.steeringShadow ? ('golgede', 'sag') : null,
      hedef: (g) => g.player!.steeringShadow
          ? _kolUstu(392, 12.8)
          : _yakin<ShadowStone>(g, 380) == null
          ? null
          : _hucre(380, 12.6),
    ),
    // --------------------------------------------------------- Karabasan
    // --------------------------------------------------- Alçak Geçitler
    Ders(
      'yuvarlan',
      400,
      411,
      el: 'yuvarlan',
      bitti: (g) => _sutun(g) >= 410,
      hedef: (g) => _hucre(408, 12.6),
    ),
    Ders('yuvarlan2', 412, 419, el: 'yuvarlan', bitti: (g) => _sutun(g) >= 418),
    Ders(
      'siyril',
      418,
      440,
      el: 'yuvarlan',
      bitti: (g) => _sutun(g) >= 439,
      hal: (g) {
        final p = g.player!;
        final k = _yakin<Guard>(g, 429, 16);
        if (k == null) return null;
        final d = k.center.x - p.center.x;
        // Kandilci geçildi: önünde yalnız geçit var.
        if (d < -10) return ('siyrildin', 'yuvarlan');
        if (p.hidden && d > 3 * kTile) return ('siyrilBekle', null);
        return null;
      },
    ),
    // --------------------------------------------------- Tasvir Odaları
    Ders(
      'tasvir',
      441,
      452,
      el: 'yukari',
      bitti: (g) => _agirKapi(g, 451)?.opening ?? true,
      hal: _tasvirHali,
      hedef: (g) => _tasvirHedefi(g, 443, 464),
    ),
    Ders('tasvirGec', 441, 471, el: 'yuvarlan', bitti: (g) => _sutun(g) >= 469),
    Ders(
      'sureli',
      471,
      486,
      el: 'yukari',
      bitti: (g) => _agirKapi(g, 485)?.opening ?? true,
      hal: (g) {
        final k = _agirKapi(g, 485);
        if (k != null && !g.player!.steeringShadow && k.araligi > 20) {
          return ('sureliKos', 'yuvarlan');
        }
        return _tasvirHali(g);
      },
      hedef: (g) => _tasvirHedefi(g, 476, 498),
    ),
    Ders('yetenekler', 487, 512, okuma: 9, bitti: (g) => _sutun(g) >= 510),
    Ders(
      'karabasan',
      511,
      529,
      acil: true,
      el: 'sag',
      bitti: (g) =>
          !g.world.children.whereType<Karabasan>().any((k) => k.awake),
    ),
  ],
};

AgirKapi? _agirKapi(GolgeGame g, int c) => g.world.children
    .whereType<AgirKapi>()
    .where((k) => (k.position.x / kTile).floor() == c)
    .firstOrNull;

/// Tasvir odasında ne yapılıyor: taşta, gölgede ya da Kandilci'nin içinde.
DersHali? _tasvirHali(GolgeGame g) {
  final p = g.player!;
  if (p.tutulan != null) return ('tasvirde', 'sag');
  if (p.steeringShadow) return ('tasvirAra', 'sag');
  return null;
}

Vector2? _tasvirHedefi(GolgeGame g, double tas, double kol) {
  final p = g.player!;
  if (p.tutulan != null) return _hucre(kol, 11.6);
  if (p.steeringShadow) {
    final k = _yakin<Guard>(g, kol - 3, 16);
    return k == null ? null : _ustu(k);
  }
  return _hucre(tas, 12);
}

DersHali? _medusaHali(GolgeGame g) {
  final p = g.player!;
  for (final m in g.world.children.whereType<MedusaHead>()) {
    if (m.eyes > 0 && !m.sealed && m.inGaze(p.center)) {
      return ('medusaDur', null);
    }
  }
  return null;
}

// ================================================================ kart

class LessonSigns extends Component with HasGameReference<GolgeGame> {
  LessonSigns(this.lessons) : super(priority: 60);

  final List<Ders> lessons;

  Ders? _ders;
  String? _metin;
  String? _el;
  double _alpha = 0;
  double _okundu = 0;

  /// Yapıldı onayı: kalan süre (kart yeşermez, yanında bir tik çizilir).
  double _onay = 0;
  Vector2? _hedef;
  double _t = 0;
  final _kartlar = <String, (ui.Picture, Size)>{};

  /// Bölüm numarasını da taşır: bölüm Bölümler'den baştan açılınca
  /// (startChapter) o bölümün dersleri de baştan başlar.
  String _anahtar(String key) => 'ders:${game.levelIndex}:$key';

  /// Şu an görünen kartın anahtarı (testler için).
  String? get activeKey => _alpha > 0.05 ? _metin : null;

  /// Onay gösteriliyor mu (testler için).
  bool get approving => _onay > 0;

  Vector2? get target => _hedef;

  bool _yapildi(Ders d) => game.eventSeen(_anahtar(d.key));

  Ders? _siradaki() {
    final p = game.player!;
    final c = (p.center.x / kTile).floor();
    final r = (p.center.y / kTile).floor();
    for (final d in lessons) {
      if (c < d.from || c >= d.to || _yapildi(d)) continue;
      if (d.minRow != null && r < d.minRow!) continue;
      if (d.maxRow != null && r > d.maxRow!) continue;
      if (!identical(d, _ders) && d.bitti(game)) {
        // Kart görünmeden yapılmış: sessizce bitti sayılır.
        game.markEvent(_anahtar(d.key));
        continue;
      }
      return d;
    }
    return null;
  }

  void _goster(String? metin) {
    if (metin == _metin) return;
    // Önce eskisi söner, sonra yenisi belirir.
    if (_alpha > 0.03) return;
    _metin = metin;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final p = game.player;
    final sus =
        p == null ||
        p.isDead ||
        !Settings.hints ||
        game.cinematic ||
        // Efsane adı ya da okunan ipucu aynı yerde: ikisi üst üste binmez.
        (game.narration.debugMyth != null && _ders?.acil != true) ||
        game.narration.debugHint != null;
    // Kart daha belirmeden de: ampul bir kare önce aynı şeyi söylemesin.
    game.ogretiliyor =
        !sus && (_alpha > 0.05 || _onay > 0 || _siradaki() != null);
    if (sus) {
      _alpha = approach(_alpha, 0, dt, 0.08);
      _elGoster(null);
      return;
    }
    if (_onay > 0) {
      _onay -= dt;
      _alpha = approach(_alpha, _onay > 0.25 ? 1 : 0, dt, 0.1);
      _elGoster(null);
      if (_onay <= 0) {
        _ders = null;
        _metin = null;
        _alpha = 0;
      }
      return;
    }

    // Görünen iş yapıldı: onayla. Başka yerden geçip gittiyse sessizce kapan.
    final su = _ders;
    if (su != null && !_yapildi(su)) {
      final okundu = su.okuma != null && _okundu > su.okuma!;
      if (okundu || su.bitti(game)) {
        game.markEvent(_anahtar(su.key));
        final oldu = _metinler['${su.key}!'];
        if (su.okuma == null && oldu != null && _okundu > 0) {
          _metin = '${su.key}!';
          _onay = 1.0 + _yazi(_metin!).toplam * 0.045;
          _alpha = math.max(_alpha, 0.6);
          _hedef = null;
          GameAudio.instance.play('firefly', volume: 0.45);
          return;
        }
      }
    }

    final d = _siradaki();
    if (!identical(d, _ders)) {
      _ders = d;
      _okundu = 0;
    }
    final hal = d?.hal?.call(game);
    final metin = d == null ? null : hal?.$1 ?? d.key;
    _goster(metin);
    final ayni = metin != null && metin == _metin;
    _alpha = approach(_alpha, ayni ? 1 : 0, dt, ayni ? 0.15 : 0.08);
    if (ayni) {
      _okundu += dt;
      _el = hal == null ? d!.el : hal.$2;
      _hedef = d!.hedef?.call(game);
    }
    _elGoster(ayni ? _el : null);
  }

  void _elGoster(String? el) {
    if (game.controls.ogret.value != el) game.controls.ogret.value = el;
  }

  // ------------------------------------------------------------ çizim

  static _Yazi _yazi(String key) {
    final m = _metinler[key];
    if (m == null) return _Yazi(key, '', '');
    final (b, n, s) = S.en ? m.$2 : m.$1;
    // Hareketi anlatan cümle sığmazsa alt satıra bütün olarak iner.
    return _Yazi(b, Hints.fill(n.replaceAll(' {', '\n{')), Hints.fill(s));
  }

  TextPainter _nasil(String s, double en) {
    TextPainter ciz(String s) =>
        _dizi(s, 16, const Color(0xFFFFF1DA), FontWeight.w500, en);
    final tek = ciz(s.replaceAll('\n', ' '));
    if (tek.height < 16 * 2 || !s.contains('\n')) return tek;
    tek.dispose();
    return ciz(s);
  }

  TextPainter _dizi(String s, double boy, Color renk, FontWeight w, double en) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: boy,
          height: 1.3,
          fontWeight: w,
          color: renk,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: en);
    // Satırlar dengeli bölünsün: son satırda tek kelime kalmaz.
    final boyu = tp.height;
    if (boyu > boy * 2) {
      var dar = en;
      while (dar > en * 0.5) {
        tp.layout(maxWidth: dar - 12);
        if (tp.height > boyu) break;
        dar -= 12;
      }
      tp.layout(maxWidth: dar);
    }
    return tp;
  }

  /// Kart bir kez çizilip saklanır (her karede metin dizilmez).
  (ui.Picture, Size) _kart(String key, double en) {
    final onay = key.endsWith('!');
    final id =
        '${S.en}:${Hints.touch}:${Settings.touchGestures}:'
        '${Settings.leftHanded}:${en.round()}:$key';
    final hit = _kartlar[id];
    if (hit != null) return hit;
    final y = _yazi(key);
    const px = 18.0, py = 11.0;
    final ic = en - 2 * px;
    final satirlar = [
      _dizi(
        y.baslik,
        19,
        const Color(0xFFFFE0AE),
        FontWeight.w600,
        ic - (onay ? 30 : 0),
      ),
      if (y.nasil.isNotEmpty) _nasil(y.nasil, ic),
      if (y.neden.isNotEmpty)
        _dizi(y.neden, 14.5, const Color(0xFFD9C3A2), FontWeight.w400, ic),
    ];
    const ara = 4.0;
    var w = 0.0, h = 2 * py - ara;
    for (final (i, tp) in satirlar.indexed) {
      w = math.max(w, tp.width + (i == 0 && onay ? 30 : 0));
      h += tp.height + ara;
    }
    final boy = Size(w + 2 * px, h);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    // İpucu balonuyla aynı dil: koyu deri, ince ılık kenar.
    final kutu = RRect.fromRectAndRadius(
      Rect.fromLTWH(-boy.width / 2, 0, boy.width, boy.height),
      const Radius.circular(12),
    );
    c.drawRRect(kutu, Paint()..color = const Color(0xD9140C09));
    c.drawRRect(
      kutu,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Color(onay ? 0xCCE0A15F : 0x73E0A15F),
    );
    var yy = py;
    for (final (i, tp) in satirlar.indexed) {
      final kay = i == 0 && onay ? 15.0 : 0.0;
      tp.paint(c, Offset(-tp.width / 2 + kay, yy));
      if (i == 0 && onay) {
        // Yapıldı: başlığın solunda bir tik.
        final o = Offset(-tp.width / 2 - 13, yy + tp.height / 2);
        c.drawPath(
          Path()
            ..moveTo(o.dx - 7, o.dy)
            ..lineTo(o.dx - 2, o.dy + 5.5)
            ..lineTo(o.dx + 8, o.dy - 6.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.8
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = const Color(0xFFFFD79A),
        );
      }
      yy += tp.height + ara;
      tp.dispose();
    }
    return _kartlar[id] = (rec.endRecording(), boy);
  }

  @override
  void render(Canvas canvas) {
    if (_metin == null || _alpha < 0.02 || _onay > 0) return;
    _ok(canvas, game.camera.visibleWorldRect, 1 / game.camera.viewfinder.zoom);
  }

  /// Kart ekranın yazı katmanında çizilir (narration.dart): dünyanın üstüne
  /// binen karartmalar (gölgede saklanınca) onu soldurmaz. Üstte ortada, köşe
  /// simgelerinin altında.
  void kartiCiz(Canvas canvas, double w, double h) {
    final m = _metin;
    if (m == null || _alpha < 0.02) return;
    final k = (h / 720).clamp(0.85, 1.3) * Settings.textScale;
    final (pic, boy) = _kart(m, math.min(500.0, (w - 40) / k));
    canvas.save();
    canvas.translate(w / 2, math.max(62.0, h * 0.1));
    canvas.scale(k);
    canvas.saveLayer(
      Rect.fromLTWH(-boy.width / 2, 0, boy.width, boy.height).inflate(4),
      Paint()..color = Color.fromRGBO(0, 0, 0, _alpha.clamp(0.0, 1.0)),
    );
    canvas.drawPicture(pic);
    canvas.restore();
    canvas.restore();
  }

  /// Hedefin üstünde sallanan ok; hedef ekranın dışındaysa kenarda, o yöne
  /// bakar.
  void _ok(Canvas canvas, Rect view, double birim) {
    final h = _hedef;
    if (h == null) return;
    final ic = view.deflate(46 * birim);
    final at = Offset(h.x, h.y);
    final disarda = at.dx < ic.left || at.dx > ic.right;
    final sallan = math.sin(_t * 4.2) * 4;
    canvas.save();
    if (disarda) {
      final sag = at.dx > ic.right;
      canvas.translate(
        sag ? ic.right : ic.left,
        at.dy.clamp(ic.top, ic.bottom),
      );
      canvas.rotate(sag ? -math.pi / 2 : math.pi / 2);
    } else {
      canvas.translate(at.dx, at.dy);
    }
    canvas.scale(birim);
    canvas.translate(0, -12 + sallan);
    final a = _alpha.clamp(0.0, 1.0);
    glowDot(canvas, const Offset(0, -6), 26, kWarmLight, 0.32 * a);
    final ok = Path()
      ..moveTo(0, 6)
      ..lineTo(-10, -6)
      ..lineTo(-3.4, -6)
      ..lineTo(-3.4, -18)
      ..lineTo(3.4, -18)
      ..lineTo(3.4, -6)
      ..lineTo(10, -6)
      ..close();
    canvas.drawPath(
      ok,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF140C09).withValues(alpha: 0.8 * a),
    );
    canvas.drawPath(
      ok,
      Paint()..color = const Color(0xFFFFC98A).withValues(alpha: a),
    );
    canvas.restore();
  }

  @override
  void onRemove() {
    _elGoster(null);
    game.ogretiliyor = false;
    for (final (p, _) in _kartlar.values) {
      p.dispose();
    }
    _kartlar.clear();
    super.onRemove();
  }
}

class _Yazi {
  const _Yazi(this.baslik, this.nasil, this.neden);
  final String baslik, nasil, neden;
  int get toplam => baslik.length + nasil.length + neden.length;
}

// ============================================================= metinler
//
// (başlık: ne yapacak, nasıl, neden) Türkçe ve İngilizce. `{Yukari}` gibi
// büyük harfli yer tutucular bu cihazın kontrolünü anlatan tam cümledir
// (Hints.tarif). Sonunda `!` olan anahtar, iş yapılınca çıkan onaydır.

typedef _Uclu = (String, String, String);

const _metinler = <String, (_Uclu, _Uclu)>{
  'yuru': (
    ('Yürü', '{SagTut}', 'Bırakınca Sâye durur.'),
    ('Walk', '{SagTut}', 'Let go and Saye stops.'),
  ),
  'yuru!': (('Güzel, yürüyorsun', '', ''), ('Good, you are walking', '', '')),
  'bocek': (
    (
      'Ateşböceklerini topla',
      'Üstlerinden yürü, kavanozuna girerler.',
      'Kaç tane olduğunu sol üstteki ışıklardan görürsün.',
    ),
    (
      'Gather the fireflies',
      'Walk over them and they fly into your jar.',
      'The lights at the top left show how many you have.',
    ),
  ),
  'bocek!': (
    ('Ateşböceği kavanozunda', 'Birazdan işine yarayacak.', ''),
    ('The firefly is in your jar', 'You will need it soon.', ''),
  ),
  'zipla': (
    (
      'Boşluğun üstünden atla',
      'Sağa yürürken zıpla. {Zipla}',
      'Uzun basarsan daha yükseğe zıplarsın.',
    ),
    (
      'Jump over the gap',
      'Jump while walking right. {Zipla}',
      'Hold longer to jump higher.',
    ),
  ),
  'zipla!': (('Geçtin', '', ''), ('You made it', '', '')),
  'tirman': (
    (
      'Zincire tırman',
      'Zincirin önünde dur. {YukariTut}',
      'Yukarıda seni koruyacak bir ağaç var.',
    ),
    (
      'Climb the chain',
      'Stand in front of the chain. {YukariTut}',
      'Above you waits a tree that will protect you.',
    ),
  ),
  'umay': (
    ('Umay ağacına dokun', 'Ağacın yanına yürü, dalları uyansın.', ''),
    ('Touch the Umay tree', 'Walk up to it and its branches will wake.', ''),
  ),
  'umay!': (
    (
      'Ağaç uyandı',
      'Düşersen ya da yakalanırsan buradan yeniden başlarsın.',
      'Yolda gördüğün her Umay ağacına dokun.',
    ),
    (
      'The tree is awake',
      'If you fall or get caught, you start again from here.',
      'Touch every Umay tree you see on the way.',
    ),
  ),
  'sandik': (
    (
      'Sandığı duvara kadar it',
      'Sandığa doğru yürü, Sâye onu iter. {SagTut}',
      'Duvar çok yüksek, sandık sana basamak olacak.',
    ),
    (
      'Push the crate to the wall',
      'Walk into the crate and Saye pushes it. {SagTut}',
      'The wall is too high; the crate will be your step.',
    ),
  ),
  'sandikArkasi': (
    (
      'Sandığın soluna geç',
      'Üstünden geri atla, sonra sandığı sağa doğru it.',
      'Duvar çok yüksek, sandık sana basamak olacak.',
    ),
    (
      'Go to the left of the crate',
      'Jump back over it, then push it to the right.',
      'The wall is too high; the crate will be your step.',
    ),
  ),
  'sandik!': (('Sandık yerinde', '', ''), ('The crate is in place', '', '')),
  'kenar': (
    (
      'Sandıktan duvara çık',
      'Önce sandığın üstüne, oradan duvarın üstüne zıpla.',
      '{Zipla}',
    ),
    (
      'Climb the wall from the crate',
      'Jump onto the crate, then from there onto the wall.',
      '{Zipla}',
    ),
  ),
  'kenarda': (
    ('Kenara tutundun', 'Kendini yukarı çek. {Yukari}', ''),
    ('You caught the edge', 'Pull yourself up. {Yukari}', ''),
  ),
  'kenar!': (
    ('Duvarın üstündesin', 'Yetişemediğin her yere böyle çıkabilirsin.', ''),
    ('You are on the wall', 'You can reach any high place this way.', ''),
  ),
  'kol': (
    (
      'Kolu çek',
      'Kolun önünde dur. {Yukari}',
      'İlerideki demir kapı bu kolla açılır.',
    ),
    (
      'Pull the lever',
      'Stand in front of the lever. {Yukari}',
      'It opens the iron gate ahead.',
    ),
  ),
  'kol!': (
    (
      'Kapı açıldı',
      'Kapalı bir kapı görürsen yakınında onun kolunu ara.',
      'Sarnıçtan çıkmak için üç kol çekmen gerek.',
    ),
    (
      'The gate is open',
      'When you meet a closed gate, look for its lever nearby.',
      'You must pull three levers to leave the cistern.',
    ),
  ),
  'kandilci': (
    (
      'İleride bir Kandilci var',
      'Fenerinin ışığında kalırsan seni görür ve kovalar.',
      'Arkası dönükken seni göremez.',
    ),
    (
      'A Lamplighter is ahead',
      'If you stay in his lantern light, he sees you and gives chase.',
      'He cannot see behind him.',
    ),
  ),
  'saklan': (
    (
      'Sütunların gölgesinde saklan',
      'Kandilci sana dönünce bir sütunun önünde dur, kıpırdama.',
      'Arkasını dönünce sıradaki sütuna yürü.',
    ),
    (
      'Hide in the shadow of the columns',
      'When he turns to you, stop at a column and stay still.',
      'When he turns away, walk to the next one.',
    ),
  ),
  'saklandin': (
    (
      'Saklandın',
      'Kıpırdamadıkça Kandilci seni göremez.',
      'Arkasını dönünce sıradaki sütuna yürü.',
    ),
    (
      'You are hidden',
      'While you stay still, he cannot see you.',
      'When he turns away, walk to the next column.',
    ),
  ),
  'saklan!': (
    ('Kandilci\'yi geçtin', '', ''),
    ('You slipped past him', '', ''),
  ),
  'sal': (
    (
      'Kandilci\'nin dikkatini dağıt',
      'Duvarın üstüne çık, ona doğru bir ateşböceği sal. {Bocek}',
      'Burada saklanacak sütun yok. Ama Kandilci ışığa dayanamaz.',
    ),
    (
      'Distract the Lamplighter',
      'Climb the wall and release a firefly toward him. {Bocek}',
      'There is no column to hide behind, but he cannot resist a light.',
    ),
  ),
  'salindi': (
    (
      'Şimdi geç',
      'Kandilci ışığa bakıyor, seni görmüyor. Yanından yürü.',
      'Ateşböceği birkaç saniye sonra söner.',
    ),
    (
      'Go now',
      'He is staring at the light and cannot see you. Walk past him.',
      'The firefly fades after a few seconds.',
    ),
  ),
  'bocekYok': (
    (
      'Önce ateşböceği bul',
      'Kavanozun boş. Yakındaki ateşböceklerinin üstünden yürü.',
      '',
    ),
    (
      'Find a firefly first',
      'Your jar is empty. Walk over the fireflies nearby.',
      '',
    ),
  ),
  'sal!': (
    ('Bunu unutma', 'Işık Kandilci\'yi oyalar, sütunlar seni saklar.', ''),
    (
      'Remember this',
      'Light distracts the Lamplighters, columns hide you.',
      '',
    ),
  ),
  'ampul': (
    (
      'Takılırsan ampule bak',
      'Üstteki ampul yanınca o yerin ipucu hazırdır. {Ipucu}',
      '',
    ),
    (
      'Stuck? Look at the bulb',
      'When the bulb above lights up, a hint is ready. {Ipucu}',
      '',
    ),
  ),
  'yuksekKol': (
    (
      'Kapının kolu yukarıda',
      'Sandığı yüksek duvarın dibine it, üstüne çıkıp zıpla.',
      'Kenara tutununca kendini yukarı çek.',
    ),
    (
      'The lever is up there',
      'Push the crate to the high wall, stand on it and jump.',
      'When you catch the edge, pull yourself up.',
    ),
  ),
  'yuksekKolda': (
    ('Kolu çek', 'Kolun önünde dur. {Yukari}', 'Aşağıdaki kapı açılacak.'),
    (
      'Pull the lever',
      'Stand in front of it. {Yukari}',
      'The gate below will open.',
    ),
  ),
  'yuksekKolda!': (
    ('Kapı açıldı', 'Aşağı in ve sağa devam et.', ''),
    ('The gate is open', 'Go down and carry on to the right.', ''),
  ),
  'yarasa': (
    (
      'Yarasaları uyandırma',
      'Parmak ucunda yürü. {Usulca}',
      'Koşarsan yarasalar uyanır, Kandilci sesi duyar.',
    ),
    (
      'Do not wake the bats',
      'Walk on tiptoe. {Usulca}',
      'If you run, the bats wake and the Lamplighter hears them.',
    ),
  ),
  'yarasada': (
    (
      'Böyle sessizce yürü',
      'Galerinin sonuna kadar parmak ucunda kal.',
      'Kandilci sana dönerse bir sütunun önünde dur.',
    ),
    (
      'Keep walking quietly',
      'Stay on tiptoe until the end of the gallery.',
      'If the Lamplighter turns to you, stop at a column.',
    ),
  ),
  'yarasa!': (
    ('Galeriyi geçtin', '{UsulcaBirak}', ''),
    ('You are past the gallery', '{UsulcaBirak}', ''),
  ),
  'gozcu': (
    (
      'Gözcü\'nün ışığına girme',
      'Işık öbür yana dönünce koş ve yukarı çık.',
      'İstersen ateşböceği sal: Gözcü ışığını ona çevirir.',
    ),
    (
      'Keep out of the Watcher\'s light',
      'When the light swings away, run and climb up.',
      'Or release a firefly: the Watcher turns its light to it.',
    ),
  ),
  'terazi': (
    (
      'Sandığı teraziye düşür',
      'Sandığı sağa doğru it, kefenin üstüne düşsün. {SagTut}',
      'Bir kefe inince öbürü yükselir.',
    ),
    (
      'Drop the crate on the scales',
      'Push the crate right until it falls onto the pan. {SagTut}',
      'When one pan sinks, the other rises.',
    ),
  ),
  'kefe': (
    (
      'Yükselen kefeye atla',
      'Kefe durunca üstüne zıpla, oradan karşıya geç. {Zipla}',
      '',
    ),
    (
      'Jump onto the raised pan',
      'When it stops, jump on it and from there to the other side. {Zipla}',
      '',
    ),
  ),
  'terazi!': (('Karşıya geçtin', '', ''), ('You are across', '', '')),
  'perde': (
    (
      'Kandili kaydır',
      'Asılı ipin önünde dur ve çek. {Yukari}',
      'Perdenin ardındaki kandil kayar, gölgen de onunla yer değiştirir.',
    ),
    (
      'Move the lamp',
      'Stand by the hanging cord and pull it. {Yukari}',
      'The lamp behind the screen slides, and your shadow moves with it.',
    ),
  ),
  'perdede': (
    (
      'Gölgenin başını göze değdir',
      'Perdenin önünde yavaşça yürü. Gölgenin başı perdedeki göze gelince dur.',
      'Perdedeki göz ve taştaki göz birlikte yanınca kapı açılır.',
    ),
    (
      'Touch the eye with your shadow\'s head',
      'Walk slowly before the screen. Stop when the shadow\'s head meets the eye.',
      'When the eye in the screen and the eye in the stone both glow, the gate opens.',
    ),
  ),
  'perde!': (
    ('İki göz de yandı, kapı açıldı', '', ''),
    ('Both eyes glow, the gate is open', '', ''),
  ),
  'isikKopru': (
    (
      'Işık köprüsünden yürü',
      'Çekinmeden ilerle. Tahtalar kavanozunun ışığıyla belirir.',
      'Üstündeyken çömelme: ışığın kısılır, tahta kaybolur.',
    ),
    (
      'Walk the bridge of light',
      'Step out without fear. Your jar\'s light makes the planks appear.',
      'Do not crouch on it: your light dims and the planks vanish.',
    ),
  ),
  'isikKopru!': (
    ('Işık yolunu açtı', '', ''),
    ('Your light opened the way', '', ''),
  ),
  'golgeKopru': (
    (
      'Işığını ört',
      'Köprüye basmadan önce çömel. {AsagiTut}',
      'Bu köprü tam tersi: tahtaları ışıkta erir.',
    ),
    (
      'Cover your light',
      'Crouch before you step on the bridge. {AsagiTut}',
      'This bridge is the opposite: its planks melt in light.',
    ),
  ),
  'golgeKopruda': (
    (
      'Çömelmiş hâlde yürü',
      'Köprünün sonuna kadar ayağa kalkma.',
      'Kalkarsan ışığın açılır, tahta erir.',
    ),
    (
      'Walk while crouching',
      'Do not stand up until the end of the bridge.',
      'If you stand, your light opens and the planks melt.',
    ),
  ),
  'golgeKopru!': (
    ('Karanlık da yol açar', 'Artık ayağa kalkabilirsin.', ''),
    ('Darkness opens ways too', 'You can stand up now.', ''),
  ),
  'curuk': (
    (
      'Kandilci\'yi çürük köprüye çek',
      'Köprünün üstüne bir ateşböceği sal ve bekle. {Bocek}',
      'Çürük tahta seni taşır. Kandilci ağırdır, onu taşımaz.',
    ),
    (
      'Lure the Lamplighter onto the rotten bridge',
      'Release a firefly over the bridge and wait. {Bocek}',
      'Rotten planks can hold you. He is heavy; they will not hold him.',
    ),
  ),
  'curukBoceksiz': (
    (
      'Çürük köprüden geç',
      'Tahta seni taşır. Kandilci arkasını dönünce koş.',
      'Ateşböceğin olsaydı onu köprüye çekebilirdin.',
    ),
    (
      'Cross the rotten bridge',
      'It can hold you. Run when the Lamplighter turns away.',
      'With a firefly you could have lured him onto it.',
    ),
  ),
  'curukBos': (
    ('Yol boşaldı', 'Karşıya zıpla. {Zipla}', ''),
    ('The way is clear', 'Jump across. {Zipla}', ''),
  ),
  'vana': (
    (
      'Vanayı çevir, suyu boşalt',
      'Vananın önünde dur. {Yukari}',
      'Karşıya geçmek için önce haznenin dibine inmen gerek.',
    ),
    (
      'Turn the valve to drain the water',
      'Stand in front of the valve. {Yukari}',
      'To get across, you must first go down to the bottom.',
    ),
  ),
  'dibeIn': (
    (
      'Haznenin dibine in',
      'Su çekilince sağa yürü ve aşağı atla.',
      'Dipte ikinci bir vana var.',
    ),
    (
      'Go down into the basin',
      'When the water is gone, walk right and drop down.',
      'There is a second valve at the bottom.',
    ),
  ),
  'doldur': (
    (
      'Dipteki vanayı çevir',
      'Vananın önünde dur. {Yukari}',
      'Su yeniden dolacak. Çevirir çevirmez sağdaki tahtaya bin.',
    ),
    (
      'Turn the valve at the bottom',
      'Stand in front of it. {Yukari}',
      'The water will return. As soon as you turn it, get on the plank to the right.',
    ),
  ),
  'tahtayaBin': (
    ('Çabuk, tahtaya bin', 'Su yükseliyor. Yüzen tahtanın üstüne zıpla.', ''),
    ('Quick, onto the plank', 'The water is rising. Jump onto the plank.', ''),
  ),
  'tahtada': (
    (
      'Tahtanın üstünde bekle',
      'Su seni yukarı taşıyacak. Durunca sağdaki kıyıya atla.',
      '',
    ),
    (
      'Stay on the plank',
      'The water lifts you. When it stops, jump to the right bank.',
      '',
    ),
  ),
  'vana!': (
    ('Su seni yukarı taşıdı', '', ''),
    ('The water carried you up', '', ''),
  ),
  'medusa': (
    (
      'Medusa\'nın gözlerine dikkat et',
      'Gözleri kapalıyken yürü, açılınca olduğun yerde dur.',
      'Bakarken kıpırdayanı taşa çevirir.',
    ),
    (
      'Watch Medusa\'s eyes',
      'Walk while they are closed; stop where you are when they open.',
      'Whoever moves under her gaze turns to stone.',
    ),
  ),
  'medusaDur': (
    ('Dur, kıpırdama!', 'Gözleri kapanana kadar bekle.', ''),
    ('Stop, do not move!', 'Wait until her eyes close.', ''),
  ),
  'medusa!': (
    ('Birinci Medusa\'yı geçtin', '', ''),
    ('You passed the first Medusa', '', ''),
  ),
  'kalkan': (
    (
      'Kalkanı Medusa\'ya doğru it',
      'Kalkanın arkasında kal, sağa yürü. {SagTut}',
      'Medusa cilalı kalkanda kendini görürse kendisi taşa döner.',
    ),
    (
      'Push the shield toward Medusa',
      'Stay behind it and walk right. {SagTut}',
      'If she sees herself in the polished shield, she turns to stone.',
    ),
  ),
  'kalkan!': (
    ('Medusa taş kesildi', 'Artık yanından geçebilirsin.', ''),
    ('Medusa has turned to stone', 'You can walk past her now.', ''),
  ),
  'sal_bin': (
    ('Sala bin', 'Kıyıdaki salın üstüne çık.', 'Suya düşersen boğulursun.'),
    (
      'Board the raft',
      'Step onto the raft at the bank.',
      'If you fall in, you drown.',
    ),
  ),
  'salda': (
    (
      'Salı sür',
      'Yürür gibi yap, Sâye salı sırıkla iter. {SagTut}',
      'Yukarıdaki Kandilci\'nin ışığı yaklaşırsa bir sütunun önünde dur.',
    ),
    (
      'Steer the raft',
      'Move as if walking and Saye poles it along. {SagTut}',
      'If the light from above comes near, stop at a column.',
    ),
  ),
  'salIn': (
    ('Kıyıya atla', 'Sal kıyıya yaklaşınca zıpla. {Zipla}', ''),
    ('Jump ashore', 'When the raft nears the bank, jump. {Zipla}', ''),
  ),
  'golge': (
    (
      'Gölgeni gönder',
      'Işıyan taşın önünde dur. {Yukari}',
      'Bu kapının kolu parmaklığın ardında. Oradan ancak gölgen geçer.',
    ),
    (
      'Send your shadow',
      'Stand in front of the glowing stone. {Yukari}',
      'The lever is behind the bars. Only your shadow can pass.',
    ),
  ),
  'yuvarlan': (
    (
      'Yuvarlanarak geç',
      'Sağa doğru koş. {Yuvarlan}',
      'Bu geçit çok alçak. Sâye ancak takla atarak altından geçer.',
    ),
    (
      'Roll through',
      'Run to the right. {Yuvarlan}',
      'This passage is too low. Saye can only pass by rolling under it.',
    ),
  ),
  'yuvarlan!': (
    ('Yuvarlanmayı öğrendin', '', ''),
    ('You can roll now', '', ''),
  ),
  'yuvarlan2': (
    (
      'Bir kez daha yuvarlan',
      'Hızını al, taşa varınca yuvarlan. {Yuvarlan}',
      '',
    ),
    ('Roll once more', 'Pick up speed and roll at the stone. {Yuvarlan}', ''),
  ),
  'siyril': (
    (
      'Kandilci\'nin yanından sıyrıl',
      'Kovukta saklan. O dibine gelince içinden yuvarlan. {Yuvarlan}',
      'Yuvarlanırken seni yakalayamaz.',
    ),
    (
      'Slip past the Lamplighter',
      'Hide in the niche. When he comes close, roll past him. {Yuvarlan}',
      'He cannot catch you while you roll.',
    ),
  ),
  'siyrilBekle': (
    (
      'Şimdi bekle',
      'Kıpırdama. Kandilci dibine gelene kadar burada kal.',
      'Saklanırken seni göremez.',
    ),
    (
      'Now wait',
      'Stay still until the Lamplighter comes close.',
      'He cannot see you while you hide.',
    ),
  ),
  'siyrildin': (
    ('Koş, geçide yuvarlan', 'Arkana bakma. {Yuvarlan}', ''),
    ('Run and roll through the passage', 'Do not look back. {Yuvarlan}', ''),
  ),
  'siyril!': (('Ondan sıyrıldın', '', ''), ('You slipped past him', '', '')),
  'tasvir': (
    (
      'Kandilci\'nin gölgesine gir',
      'Işıyan taşta dur ve gölgeni gönder. {Yukari}',
      'Kapının kolu çok ağır. Onu ancak Kandilci indirebilir.',
    ),
    (
      'Enter the Lamplighter\'s shadow',
      'Stand on the glowing stone and send your shadow. {Yukari}',
      'The lever is too heavy for you. Only the Lamplighter can push it down.',
    ),
  ),
  'tasvirAra': (
    (
      'Gölgeni Kandilci\'ye değdir',
      'Gölgeni parmaklıktan geçir, ona doğru yürüt. {SagTut}',
      'Sâye bu sırada olduğu yerde bekler.',
    ),
    (
      'Touch him with your shadow',
      'Walk your shadow through the bars, toward him. {SagTut}',
      'Saye waits where she is.',
    ),
  ),
  'tasvirde': (
    (
      'Kandilci artık senin tasvirin',
      'Onu ağır kola kadar yürüt. {SagTut}',
      'Başının üstündeki halka bitince elinden çıkar.',
    ),
    (
      'The Lamplighter is your puppet now',
      'Walk him to the heavy lever. {SagTut}',
      'When the ring above his head runs out, you lose him.',
    ),
  ),
  'tasvir!': (
    ('Kapıyı ona açtırdın', '', ''),
    ('You made him open the gate', '', ''),
  ),
  'tasvirGec': (
    (
      'Şimdi geç',
      'Kandilci şaşkın, seni görmüyor. Yanından koş, geçide yuvarlan. {Yuvarlan}',
      '',
    ),
    (
      'Now go',
      'He is dazed and cannot see you. Run past him and roll through the passage. {Yuvarlan}',
      '',
    ),
  ),
  'sureli': (
    (
      'Bu kapı açık kalmıyor',
      'Gölgeni yine Kandilci\'ye gönder. {Yukari}',
      'Kolu indirince kapı ağır ağır kapanır. Yetişemezsen yeniden dene.',
    ),
    (
      'This gate does not stay open',
      'Send your shadow to the Lamplighter again. {Yukari}',
      'After he pushes the lever, the gate slowly comes down. If you miss it, try again.',
    ),
  ),
  'sureliKos': (
    ('Kapı kapanıyor, koş!', 'Çok indiyse altından yuvarlan. {Yuvarlan}', ''),
    (
      'The gate is closing, run!',
      'If it is too low, roll under it. {Yuvarlan}',
      '',
    ),
  ),
  'sureli!': (('Tam vaktinde', '', ''), ('Just in time', '', '')),
  'yetenekler': (
    (
      'İki yeteneğin de her bölümde seninle',
      'Taş olmadan da gölgeni gönderebilirsin. {Golge}',
      'Gölge hakkın biterse Umay ağacına uğra, sana bir tane verir.',
    ),
    (
      'Both skills stay with you',
      'You can send your shadow without a stone too. {Golge}',
      'If you run out of shadows, visit an Umay tree. It gives you one.',
    ),
  ),
  'golgede': (
    (
      'Şimdi gölgeni yürütüyorsun',
      'Gölgeni parmaklıktan geçir, kola kadar götür. {SagTut}',
      'Sâye bu sırada olduğu yerde bekler.',
    ),
    (
      'Now you are moving your shadow',
      'Walk it through the bars to the lever. {SagTut}',
      'Saye waits where she is.',
    ),
  ),
  'golge!': (
    ('Son kapı da açıldı', 'Sarnıcın çıkışı ileride.', ''),
    ('The last gate is open', 'The way out is ahead.', ''),
  ),
  'karabasan': (
    ('Koş, durma!', 'Karabasan arkanda. Sağa koş, çıkışa ulaş.', ''),
    ('Run, do not stop!', 'The Karabasan is behind you. Run right.', ''),
  ),
};

/// Bütün ders metinlerinin anahtarları (testler için).
Iterable<String> get dersAnahtarlari => _metinler.keys;

/// Dersin bu cihazda okunan bütün yazısı (testler için).
String dersYazisi(String key) {
  final y = LessonSigns._yazi(key);
  return [y.baslik, y.nasil, y.neden].where((s) => s.isNotEmpty).join('\n');
}
