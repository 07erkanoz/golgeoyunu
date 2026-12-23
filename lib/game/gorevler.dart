import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'audio.dart';
import 'derinkuyu.dart';
import 'golge_game.dart';
import 'gorevler_gok.dart';
import 'level.dart';
import 'palette.dart';
import 'player.dart';

// Bölümlerin asıl işleri. Hepsi aynı elle yapılır (↑ basılı tut) ama her biri
// dünyayı başka türlü değiştirir: ateş fırtınayı dindirir, deve ardına takılır,
// baş güneşe dönünce gök açılır, saz çalınca semâ başlar.

/// Bölümün işi (levels.dart breathLids'in kılığı).
enum Gorev {
  kapak,
  guvercin,
  ates,
  deve,
  bas,
  saz,
  yelkovan,
  balon,
  davul,
  ayna,
}

NefesKapagi gorevKur(Gorev g, Vector2 at, int sira) => switch (g) {
  Gorev.ates => IsaretAtesi(at),
  Gorev.deve => KayipDeve(at, sira),
  Gorev.bas => DusmusBas(at, sira),
  Gorev.saz => SazKosesi(at, sira),
  Gorev.yelkovan => Yelkovan(at),
  Gorev.balon => TutsakBalon(at),
  Gorev.davul => KamDavulu(at, sira),
  Gorev.ayna => KamAynasi(at),
  _ => throw ArgumentError('$g kendi yerinde kurulur'),
};

/// Yapılan işin payı (0-1).
double gorevPayi(GolgeGame game) {
  final hepsi = NefesKapagi.all(game).toList();
  if (hepsi.isEmpty) return 0;
  return hepsi.where((k) => k.open).length / hepsi.length;
}

// ================================================================ Ağrı

/// İşaret ateşi: dağın eski çoban ateşlerinden biri. Kavanozun ışığıyla
/// tutuşur; tipi bastırdığında kıvılcım söner, dinmesi beklenir. Yanan her
/// ateşte fırtına biraz daha diner.
class IsaretAtesi extends NefesKapagi {
  IsaretAtesi(super.cell) : super(gateCol: -1, golgeyle: false);

  double _t = 0, _yan = 0;

  @override
  String get persistKind => 'isaretAtesi';
  @override
  double get turnTime => 1.6;
  @override
  String get amac => 'atesAmac';
  @override
  String get nasil => 'atesNasil';
  @override
  String acildi(int n) => 'ates$n';
  @override
  String get ses => 'match';

  @override
  void opened() => GameAudio.instance.play('fire', volume: 0.7);

  @override
  void update(double dt) {
    // Tipide kıvılcım tutmaz.
    if (!open && game.blizzard > 0.5) turn = math.max(0, turn - dt * 1.4);
    super.update(dt);
    _t += dt;
    _yan = open ? math.min(1, _yan + dt * 0.8) : 0;
  }

  @override
  void render(Canvas canvas) {
    // Taş ocak.
    for (var i = 0; i < 7; i++) {
      final x = -21.0 + i * 7;
      final r = 6.0 + (i * 37 % 5);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -3.0 - (i.isOdd ? 2 : 0)),
          width: r * 2,
          height: r * 1.35,
        ),
        Paint()
          ..color = Color.lerp(
            const Color(0xFF39404E),
            const Color(0xFF6A5A52),
            _yan * 0.7,
          )!,
      );
    }
    final odun = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2A1A12);
    canvas
      ..drawLine(const Offset(-14, -8), const Offset(9, -26), odun)
      ..drawLine(const Offset(14, -8), const Offset(-8, -27), odun)
      ..drawLine(const Offset(-4, -7), const Offset(1, -32), odun);
    // Kar örtüsü yanınca erir.
    if (_yan < 1) {
      canvas.drawOval(
        const Rect.fromLTRB(-12, -34, 13, -26),
        Paint()..color = const Color(0xFFD8E2EE).withValues(alpha: 1 - _yan),
      );
    }
    final guc = open ? _yan : turn * 0.35;
    if (guc > 0.02) {
      glowDot(canvas, const Offset(0, -34), 120 * guc, kWarmLight, 0.5 * guc);
      for (var i = 0; i < 6; i++) {
        final f = 0.75 + 0.25 * math.sin(_t * (9 + i) + i * 2);
        final x = (i - 2.5) * 5.4;
        final boy = (54 - (i - 2.5).abs() * 11) * guc * f;
        canvas.drawPath(
          Path()
            ..moveTo(x - 6, -12)
            ..quadraticBezierTo(
              x - 6,
              -12 - boy * 0.55,
              x + math.sin(_t * 7 + i) * 5,
              -12 - boy,
            )
            ..quadraticBezierTo(x + 7, -12 - boy * 0.5, x + 6, -12)
            ..close(),
          Paint()
            ..color = Color.lerp(
              const Color(0xFFE0642A),
              const Color(0xFFFFE0A0),
              i.isEven ? 0.35 : 0.8,
            )!.withValues(alpha: 0.85),
        );
      }
      for (var i = 0; i < 9; i++) {
        final k = (_t * 0.5 + i / 9) % 1.0;
        canvas.drawCircle(
          Offset(math.sin(i * 2.4 + _t) * 16 * (0.4 + k), -30 - 100 * k),
          1.6,
          Paint()
            ..color = const Color(0xFFFFC27A).withValues(alpha: (1 - k) * guc),
        );
      }
    }
    halka(canvas, const Offset(0, -34), 30);
  }
}

// ============================================================ Kar Yolu

/// Karda kalmış kervan devesi. Üstündeki kar süpürülünce kalkar, çanını
/// çalarak Sâye'nin ardına takılır. Her deve rüzgârın önünde bir siperdir.
class KayipDeve extends NefesKapagi {
  KayipDeve(super.cell, this.sira) : super(gateCol: -1, golgeyle: false);

  final int sira;
  double _t = 0, _kalk = 0, _yuru = 0;
  int _yon = 1;
  Vector2? _yer;

  /// Sâye'nin bastığı yerler: develer aynı izi sürer.
  static final _iz = <Vector2>[];
  static GolgeGame? _izOyun;

  @override
  String get persistKind => 'kayipDeve';
  @override
  double get turnTime => 1.5;
  @override
  String get amac => 'deveAmac';
  @override
  String get nasil => 'deveNasil';
  @override
  String acildi(int n) => 'deve$n';
  @override
  String get ses => 'step_snow';

  @override
  void opened() => GameAudio.instance.play('bell', volume: 0.7);

  /// Dizideki yeri: önce kurtulan öndedir (aynı anda kurulanlar sırayla).
  int get _dizi =>
      NefesKapagi.all(game)
          .whereType<KayipDeve>()
          .where((d) => d.open)
          .toList()
          .indexOf(this);

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final p = game.player;
    if (p == null) return;
    if (!identical(_izOyun, game)) {
      _iz.clear();
      _izOyun = game;
    }
    if (!open) return;
    _kalk = math.min(1, _kalk + dt * 0.9);
    // İzi yalnız öndeki deve tutar.
    final n = _dizi;
    if (n == 0 && p.onGround && !p.isDead) {
      final ayak = Vector2(p.center.x, p.position.y + Player.h);
      if (_iz.isEmpty || (_iz.last - ayak).length > 9) {
        if (_iz.isNotEmpty && (_iz.last - ayak).length > 12 * kTile) {
          _iz.clear();
        }
        _iz.add(ayak);
        if (_iz.length > 420) _iz.removeRange(0, 60);
      }
    }
    if (_kalk < 1 || _iz.isEmpty) return;
    final geri = 9 + n * 9;
    final hedef = _iz[math.max(0, _iz.length - 1 - geri)];
    final yer = _yer ??= position.clone();
    final d = hedef - yer;
    if (d.length > 26 * kTile) {
      // Çok geride kaldı (bölüm yeniden kuruldu): ekranın dışından yetişir.
      yer.setFrom(_iz.first);
    }
    final adim = math.min(d.length, (150 + d.length * 1.4) * dt);
    if (d.length > 3) {
      yer.add(d.normalized() * adim);
      if (d.x.abs() > 2) _yon = d.x > 0 ? 1 : -1;
      _yuru += adim / 13;
      if ((_yuru % 6) < adim / 13) {
        GameAudio.instance.play('bell', volume: 0.1, minGapMs: 420);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final yer = _yer;
    canvas.save();
    if (yer != null) {
      canvas.translate(yer.x - position.x, yer.y - position.y);
      if (_yon < 0) canvas.scale(-1, 1);
    }
    deveCiz(canvas, _kalk, _yuru, _t + sira, sira);
    // Üstündeki kar yığını.
    if (_kalk < 1) {
      final k = open ? 1 - _kalk : 1 - turn * 0.6;
      canvas.drawPath(
        Path()
          ..moveTo(-44, 2)
          ..quadraticBezierTo(-34, -30 * k, -8, -33 * k)
          ..quadraticBezierTo(18, -40 * k, 36, -14 * k)
          ..quadraticBezierTo(46, -4, 50, 2)
          ..close(),
        Paint()..color = const Color(0xFFC4D0E0).withValues(alpha: 0.92 * k),
      );
    }
    canvas.restore();
    if (!open) halka(canvas, const Offset(0, -52), 24);
  }
}

/// Anadolu'nun tek hörgüçlü kervan devesi, yandan: [kalk] 0 çökmüş, 1 ayakta;
/// [yuru] adım evresi. Sırtında semer, kilim ve çan.
void deveCiz(Canvas c, double kalk, double yuru, double t, int sira) {
  final ayak = 26.0 * kalk;
  final nefes = math.sin(t * 1.6) * 0.8;
  c.save();
  c.translate(0, -ayak - 6 + nefes + math.sin(yuru * 2).abs() * 1.6 * kalk);
  const kurk = Color(0xFF6E4C34);
  final koyu = Paint()..color = const Color(0xFF47301F);
  final govde = Paint()
    ..shader = Gradient.linear(const Offset(0, -34), const Offset(0, 6), const [
      Color(0xFF8A6244),
      Color(0xFF4A3222),
    ]);
  // Bacaklar.
  for (final (i, x) in const [-19.0, -12.0, 13.0, 20.0].indexed) {
    final s = math.sin(yuru + (i.isEven ? 0 : math.pi)) * 6 * kalk;
    final diz = Offset(x + s * 0.6, ayak * 0.5);
    c.drawPath(
      Path()
        ..moveTo(x, -2)
        ..quadraticBezierTo(diz.dx + 2, diz.dy, x + s, ayak + 6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4.4
        ..color = i.isEven ? koyu.color : kurk,
    );
  }
  c.drawPath(
    Path()
      ..moveTo(-26, 2)
      ..cubicTo(-31, -14, -22, -22, -12, -20)
      ..cubicTo(-6, -38, 8, -38, 12, -20)
      ..cubicTo(22, -20, 27, -14, 26, -4)
      ..cubicTo(24, 7, -18, 9, -26, 2)
      ..close(),
    govde,
  );
  // Boyun ve baş.
  final bas = Offset(43, -39 + math.sin(yuru * 2) * 1.6 + 9 * (1 - kalk));
  c.drawPath(
    Path()
      ..moveTo(21, -12)
      ..quadraticBezierTo(35, -4, 37, bas.dy + 8)
      ..lineTo(43, bas.dy + 7)
      ..quadraticBezierTo(44, 6, 20, 2)
      ..close(),
    govde,
  );
  c.drawPath(
    Path()
      ..moveTo(bas.dx - 8, bas.dy + 9)
      ..quadraticBezierTo(bas.dx - 7, bas.dy - 3, bas.dx + 2, bas.dy - 2)
      ..quadraticBezierTo(bas.dx + 14, bas.dy + 1, bas.dx + 14, bas.dy + 6)
      ..quadraticBezierTo(bas.dx + 8, bas.dy + 11, bas.dx - 8, bas.dy + 9)
      ..close(),
    govde,
  );
  c.drawOval(Rect.fromLTWH(bas.dx - 7, bas.dy - 6, 4, 6), koyu);
  c.drawCircle(bas + const Offset(3, 2.4), 1, Paint()..color = kInk);
  // Kuyruk.
  c.drawPath(
    Path()
      ..moveTo(-26, -8)
      ..quadraticBezierTo(-33, 0, -30 + math.sin(t * 2) * 2, 9),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = koyu.color,
  );
  // Semer ve kilim.
  final renk = const [
    Color(0xFF8A2E22),
    Color(0xFF2E4A66),
    Color(0xFF7A5A1E),
    Color(0xFF3E5A34),
  ][sira % 4];
  c.drawPath(
    Path()
      ..moveTo(-15, -20)
      ..quadraticBezierTo(0, -43, 14, -20)
      ..lineTo(16, -3)
      ..lineTo(-17, -3)
      ..close(),
    Paint()..color = renk,
  );
  for (var i = 0; i < 4; i++) {
    final x = -11.0 + i * 7.5;
    c.drawPath(
      Path()
        ..moveTo(x, -10)
        ..lineTo(x + 3, -14)
        ..lineTo(x + 6, -10)
        ..lineTo(x + 3, -6)
        ..close(),
      Paint()..color = const Color(0xFFD8B070),
    );
  }
  // Çan.
  final can = Offset(31 + math.sin(yuru * 2 + 1) * 1.6, 4);
  c.drawLine(const Offset(30, -8), can, koyu..strokeWidth = 1.4);
  c.drawPath(
    Path()
      ..moveTo(can.dx - 3.6, can.dy + 6)
      ..quadraticBezierTo(can.dx - 3, can.dy - 1, can.dx, can.dy - 1)
      ..quadraticBezierTo(can.dx + 3, can.dy - 1, can.dx + 3.6, can.dy + 6)
      ..close(),
    Paint()..color = const Color(0xFFE0B050),
  );
  c.restore();
}

// ========================================================== Gün Doğumu

/// Düşmüş dev baş: yüzü yere, geceye dönük. Çevrilip güneşe bakınca gözleri
/// ışır, gök bir perde daha ağarır.
class DusmusBas extends NefesKapagi {
  DusmusBas(super.cell, this.sira) : super(gateCol: -1, golgeyle: false);

  final int sira;
  double _isi = 0;

  @override
  String get persistKind => 'dusmusBas';
  @override
  double get turnTime => 1.9;
  @override
  String get amac => 'basAmac';
  @override
  String get nasil => 'basNasil';
  @override
  String acildi(int n) => 'bas$n';

  @override
  void opened() => GameAudio.instance.play('solve', volume: 0.6);

  @override
  void update(double dt) {
    super.update(dt);
    _isi = open ? math.min(1, _isi + dt * 0.7) : 0;
  }

  @override
  void render(Canvas canvas) {
    final k = turn * turn * (3 - 2 * turn);
    canvas.save();
    // Yan yatıktan dike, geceden (sol) güneşe (sağ) döner.
    canvas.translate(0, 4 - 3 * math.sin(k * math.pi));
    canvas.rotate(-0.62 * (1 - k));
    final yuzX = math.cos(math.pi * (1 - k));
    const g = Color(0xFF6A5E62);
    final govde = Path()
      ..moveTo(-34, 2)
      ..cubicTo(-42, -30, -38, -66, -30, -82)
      ..lineTo(30, -82)
      ..cubicTo(38, -64, 42, -30, 34, 2)
      ..close();
    canvas.drawPath(
      govde,
      Paint()
        ..shader = Gradient.linear(
          const Offset(-40, 0),
          const Offset(40, 0),
          [
            const Color(0xFF2E2830),
            g,
            Color.lerp(const Color(0xFF8A7C7C), const Color(0xFFE0A878), _isi)!,
          ],
          const [0, 0.55, 1],
        ),
    );
    // Başlık: üçü farklı tanrı (sivri külah, taç, düz bant).
    final baslik = Path();
    if (sira % 3 == 0) {
      baslik
        ..moveTo(-32, -80)
        ..quadraticBezierTo(-26, -118, 2, -140)
        ..quadraticBezierTo(28, -118, 32, -80)
        ..close();
    } else if (sira % 3 == 1) {
      baslik.moveTo(-33, -78);
      for (var i = 0; i < 5; i++) {
        baslik
          ..lineTo(-33 + i * 13.2 + 6.6, -108)
          ..lineTo(-33 + (i + 1) * 13.2, -88);
      }
      baslik
        ..lineTo(33, -78)
        ..close();
    } else {
      baslik
        ..moveTo(-35, -76)
        ..lineTo(-32, -98)
        ..quadraticBezierTo(0, -106, 32, -98)
        ..lineTo(35, -76)
        ..close();
    }
    canvas.drawPath(baslik, Paint()..color = const Color(0xFF4A4048));
    // Yüz: dönerken yana kayar.
    if (yuzX > -0.9) {
      final x = yuzX * 13;
      final a = ((yuzX + 0.9) / 0.9).clamp(0.0, 1.0);
      final iz = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3
        ..color = const Color(0xFF241E24).withValues(alpha: a);
      for (final s in const [-1.0, 1.0]) {
        final o = Offset(x + s * 13, -54);
        canvas.drawPath(
          Path()
            ..moveTo(o.dx - 8, o.dy - 6)
            ..quadraticBezierTo(o.dx, o.dy - 11, o.dx + 8, o.dy - 6),
          iz,
        );
        canvas.drawOval(
          Rect.fromCenter(center: o, width: 13, height: 7),
          Paint()
            ..color = Color.lerp(
              const Color(0xFF8A7E80),
              const Color(0xFFFFE8B0),
              _isi,
            )!.withValues(alpha: a),
        );
        if (_isi > 0) {
          glowDot(canvas, o, 26, kWarmLight, 0.5 * _isi);
        }
      }
      canvas.drawPath(
        Path()
          ..moveTo(x, -52)
          ..lineTo(x + 6 * yuzX.sign, -34)
          ..lineTo(x - 3, -33),
        iz,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 10, -20)
          ..quadraticBezierTo(x, -16, x + 10, -20),
        iz,
      );
      if (sira % 3 == 0) {
        // Sakal bukleleri.
        for (var i = 0; i < 6; i++) {
          canvas.drawCircle(
            Offset(x - 15 + i * 6, -7),
            3.6,
            iz..strokeWidth = 1.6,
          );
        }
      }
    }
    canvas.restore();
    halka(canvas, const Offset(0, -58), 52);
  }
}

/// Güneşe dönen her başla ağaran gök: ufuktan yükselen loş, ılık ışık.
class SafakIsigi extends Component with HasGameReference<GolgeGame> {
  SafakIsigi() : super(priority: -2);

  double _k = 0;

  @override
  void update(double dt) {
    final hedef = gorevPayi(game);
    _k += (hedef - _k) * math.min(1, dt * 0.8);
  }

  @override
  void render(Canvas canvas) {
    if (_k < 0.01) return;
    final v = game.camera.visibleWorldRect;
    final o = Offset(v.right - v.width * 0.12, v.top + v.height * 0.66);
    canvas.drawRect(
      v,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = Gradient.radial(
          o,
          v.width * 1.05,
          [
            const Color(0xFFFFB070).withValues(alpha: 0.34 * _k),
            const Color(0xFFC0603A).withValues(alpha: 0.14 * _k),
            const Color(0x00C0603A),
          ],
          const [0, 0.45, 1],
        ),
    );
  }
}

// ================================================================ Konya

/// Şeb-i Arûs'un üç sesi: ney, kudüm, rebap. Her biri kendi köşesinde
/// susmuş durur; çalınınca sesi geceye katılır.
class SazKosesi extends NefesKapagi {
  SazKosesi(super.cell, this.sira) : super(gateCol: -1, golgeyle: false);

  final int sira;
  double _t = 0, _vur = 0, _sus = 0;

  @override
  String get persistKind => 'saz';
  @override
  double get turnTime => 1.2;
  @override
  String get amac => 'sazAmac';
  @override
  String get nasil => 'sazNasil';
  @override
  String acildi(int n) => 'saz$n';
  @override
  String get ses => 'murmur';

  @override
  void opened() {
    _sus = 0;
    if (sira % 3 == 0) {
      GameAudio.instance.play('perde_ney', volume: 0.7);
    } else {
      GameAudio.instance.play('drum', volume: 0.8);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    _vur = math.max(0, _vur - dt * 2.4);
    if (!open) return;
    // Açılan kudüm semânın usulünü uzaktan vurur.
    _sus -= dt;
    final p = game.player;
    if (_sus <= 0 && p != null && (p.center - position).length < 700) {
      _sus = sira % 3 == 0 ? 11 : 1.5;
      _vur = 1;
      if (sira % 3 == 1) {
        GameAudio.instance.play('drum', volume: 0.22, minGapMs: 500);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Alçak rahle, üstünde saz.
    final ahsap = Paint()..color = const Color(0xFF3A2418);
    canvas
      ..drawRect(const Rect.fromLTRB(-24, -20, 24, -16), ahsap)
      ..drawLine(
        const Offset(-18, -16),
        const Offset(16, 0),
        ahsap..strokeWidth = 3.6,
      )
      ..drawLine(const Offset(18, -16), const Offset(-16, 0), ahsap);
    final isik = open ? 1.0 : 0.25 + 0.75 * turn;
    glowDot(canvas, const Offset(0, -30), 46, kWarmLight, 0.34 * isik);
    final acik = Color.lerp(
      const Color(0xFF7A5C40),
      const Color(0xFFE0B070),
      isik,
    )!;
    switch (sira % 3) {
      case 0: // Ney: eğik, perdeli kamış.
        canvas.save();
        canvas.translate(0, -27);
        canvas.rotate(-0.22);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(-34, -2.6, 34, 2.6),
            const Radius.circular(2.4),
          ),
          Paint()..color = acik,
        );
        for (var i = 0; i < 7; i++) {
          canvas.drawCircle(
            Offset(-10 + i * 5.6, -0.6),
            1.2,
            Paint()..color = kInk,
          );
        }
        for (final x in const [-24.0, 24.0]) {
          canvas.drawLine(
            Offset(x, -2.6),
            Offset(x, 2.6),
            Paint()
              ..strokeWidth = 1.6
              ..color = const Color(0xFF5A3A22),
          );
        }
        canvas.restore();
      case 1: // Kudüm: yan yana iki küçük bakır davul.
        for (final x in const [-12.0, 12.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(x - 12, -34)
              ..quadraticBezierTo(x - 10, -18, x, -19)
              ..quadraticBezierTo(x + 10, -18, x + 12, -34)
              ..close(),
            Paint()..color = const Color(0xFF7A3E22),
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(x, -34),
              width: 24,
              height: 7 - 2 * _vur,
            ),
            Paint()..color = acik,
          );
        }
      default: // Rebap: hindistancevizi gövde, uzun sap, yay.
        final sap = Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF5A3A22);
        canvas
          ..drawLine(const Offset(0, -20), const Offset(8, -78), sap)
          ..drawCircle(const Offset(0, -30), 11, Paint()..color = acik)
          ..drawLine(
            const Offset(-3, -36),
            const Offset(7, -74),
            Paint()
              ..strokeWidth = 0.9
              ..color = const Color(0xFFFFE8C0),
          )
          ..drawPath(
            Path()
              ..moveTo(-26, -24)
              ..quadraticBezierTo(-4, -50, 24, -44),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8
              ..color = const Color(0xFF8A5A36),
          );
    }
    // Ses halkaları.
    if (open) {
      for (var i = 0; i < 2; i++) {
        final k = (_t * 0.5 + i * 0.5) % 1.0;
        canvas.drawCircle(
          const Offset(0, -32),
          16 + 42 * k,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = const Color(0xFFFFD9A0).withValues(alpha: 0.4 * (1 - k)),
        );
      }
    }
    halka(canvas, const Offset(0, -32), 32);
  }
}
