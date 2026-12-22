part of 'perde.dart';

// Köprüler: Hikâye tiyatrosunda bölüm perdesinden sonra, Sâye'nin o
// bölümde yürüdüğü yol. Her bölümün kendi zemini; satır satır o bölümün
// karşılaşmaları; Sâye perdeyi soldan sağa geçer.

const _gb = PerdePainter._ground;

Paint _stroke(Paint p, double w) => p
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

void _bridgeStage(Canvas c, int level, double time, double u, int n) {
  _P._c = c;
  _rKoprule(c, level, time, u);
}

// ------------------------------------------------------------- Yerebatan

/// Kanatlı Sâye: kanatlar sırtında, [spread] açıklığında; [flap] kanatları
/// çırptırır (ya da titretir); [size] kanadın boyu (katlıyken küçük).
void _wingedSaye(
  Canvas c,
  Offset feet,
  double s,
  double time,
  double a, {
  double spread = 0.4,
  double flap = 0.15,
  double rot = 0,
  double size = 1,
  bool? fly,
}) {
  if (a <= 0) return;
  c.save();
  c.translate(feet.dx, feet.dy);
  c.rotate(rot);
  // Yerin (ya da bulutun) epey üstündeyse uçuyordur: yürümez, süzülür.
  final flying = fly ?? feet.dy < _gb - 60;
  if (PerdeSaye.ready) {
    // Oyundaki kâğıt kanatlar, omzuna takılı ve boyuna göre; katlıyken
    // ([size] < 0,9) sırtında toplu.
    PerdeSaye.wings = size < 0.9 ? 0 : 1;
    PerdeSaye.wingFlap = flap;
  } else {
    _wings(
      c,
      Offset(-3 * s, -46 * s),
      56 * s * size,
      spread + math.sin(time * 4) * flap,
      a,
    );
  }
  PerdeSaye.flying = flying;
  _tasvirSaye(c, Offset.zero, s, time, a);
  PerdeSaye.flying = false;
  PerdeSaye.wings = null;
  c.restore();
}

// ------------------------------------------------------------- Kule

// ------------------------------------------------------------- Gökyolu

// ------------------------------------------------------------- Kaf

// ------------------------------------------------------------- Ağrı

// ------------------------------------------------------------- Gemi

// ------------------------------------------------------------- Nemrut

// ------------------------------------------------------------- Gün doğumu

// ------------------------------------------------------------- Kar Yolu

// ------------------------------------------------------------- Palandöken

// ------------------------------------------------------------- Çığ

// ------------------------------------------------------------- Peri bacaları

// ------------------------------------------------------------- Derinkuyu

// ------------------------------------------------------------- Konya

// ------------------------------------------------------------- Erlik

// ------------------------------------------------------------- Ergenekon

// ---------------------------------------------------------------- Ötüken

// ------------------------------------------------------------- Ak Ana'nın Denizi
