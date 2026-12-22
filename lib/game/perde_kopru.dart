part of 'perde.dart';

// Köprüler: Hikâye tiyatrosunda bölüm perdesinden sonra, Sâye'nin o
// bölümde yürüdüğü yol. Her bölümün kendi zemini; satır satır o bölümün
// karşılaşmaları; Sâye perdeyi soldan sağa geçer.

const _gb = PerdePainter._ground;

Paint _far(double a) => _ink(0.38 * a);

Paint _stroke(Paint p, double w) => p
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

/// Bezin kendi rengi: koyu bir zeminde oyulmuş aydınlık yer (tünel, oda).
Paint _cloth(double a) =>
    Paint()..color = const Color(0xFFF2B46A).withValues(alpha: a);

void _bridgeStage(Canvas c, int level, double time, double u, int n) {
  _P._c = c;
  if (_rKoprule(c, level, time, u)) return;
  // Yeni Yerebatan köprüsü (görseller yüklüyse); yoksa eski çizim.
  if (_ybReady) {
    _ybCistern(c, time, u);
  } else {
    _bCistern(c, time, u, n.toDouble());
  }
}

// ------------------------------------------------------------- Yerebatan

const _suIyesi = _Look(hat: _Hat.hair, garb: _Garb.dress, belt: false);

/// Medusa'nın taş başı: profilden bir kadın yüzü (alın, burun, dudak,
/// çene, kesik boyun), saçı kıvrılan yılanlar; gözü kapalı, taşta çatlaklar.
/// [rot] 0'da yüz sağa bakar, boyun aşağıdadır.
void _medusaHead(
  Canvas c,
  Offset at,
  double r,
  double rot,
  double time,
  double a,
) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(rot);
  final ink = _ink(a);
  // Yılan saçlar: kafatasının ardından ve tepesinden kıvrılarak çıkar.
  for (var i = 0; i < 7; i++) {
    final ang = math.pi * 0.95 + i * 0.27;
    final dir = Offset(math.cos(ang), math.sin(ang));
    final side = Offset(-dir.dy, dir.dx);
    final root = dir * r * 0.75;
    final len = r * (1.0 + (i % 3) * 0.18);
    final wig = math.sin(time * 2.2 + i * 1.3) * 0.25;
    final snake = Path()..moveTo(root.dx, root.dy);
    var tip = root;
    for (var k = 1; k <= 8; k++) {
      final t = k / 8;
      tip =
          root +
          dir * len * t +
          side * math.sin(t * math.pi * 2 + i + wig * 4) * r * 0.16;
      snake.lineTo(tip.dx, tip.dy);
    }
    c.drawPath(snake, _stroke(_ink(a), r * 0.13));
    // Yılanın başı ve çatal dili.
    c.drawOval(
      Rect.fromCenter(center: tip, width: r * 0.26, height: r * 0.18),
      ink,
    );
    c.drawLine(tip, tip + dir * r * 0.22, _stroke(_ink(a), 1.2));
  }
  // Baş: kafatası, alın, burun, dudak, çene; boyun taştan kesik.
  final head = Path()
    ..moveTo(-r * 0.35, r * 1.25)
    ..lineTo(-r * 0.4, r * 0.7)
    ..quadraticBezierTo(-r * 1.05, r * 0.25, -r * 0.9, -r * 0.35)
    ..quadraticBezierTo(-r * 0.6, -r * 1.05, r * 0.15, -r * 1.0)
    ..quadraticBezierTo(r * 0.75, -r * 0.9, r * 0.8, -r * 0.35)
    ..lineTo(r * 1.12, r * 0.05)
    ..lineTo(r * 0.86, r * 0.14)
    ..lineTo(r * 0.92, r * 0.3)
    ..lineTo(r * 0.82, r * 0.38)
    ..lineTo(r * 0.86, r * 0.48)
    ..quadraticBezierTo(r * 0.82, r * 0.72, r * 0.45, r * 0.78)
    ..lineTo(r * 0.4, r * 1.25)
    ..close();
  c.drawPath(head, ink);
  c.drawPath(head, _rim(a));
  // Kapalı göz (aşağı kıvrık kesik), kaş, taş çatlakları.
  final cut = _stroke(_hole(0.7 * a), 1.6);
  c.drawArc(
    Rect.fromCenter(
      center: Offset(r * 0.48, -r * 0.3),
      width: r * 0.34,
      height: r * 0.16,
    ),
    0.2,
    2.6,
    false,
    cut,
  );
  c.drawLine(Offset(r * 0.3, -r * 0.48), Offset(r * 0.66, -r * 0.5), cut);
  final crack = _stroke(_hole(0.35 * a), 1.1);
  c.drawPath(
    Path()
      ..moveTo(-r * 0.2, -r * 0.95)
      ..lineTo(-r * 0.05, -r * 0.55)
      ..lineTo(-r * 0.25, -r * 0.2)
      ..lineTo(-r * 0.1, r * 0.3),
    crack,
  );
  c.drawLine(
    Offset(-r * 0.4, r * 1.1),
    Offset(r * 0.4, r * 1.1),
    _stroke(_hole(0.5 * a), 1.4),
  );
  c.restore();
}

/// Karabasan'ın izi: karanlıkta bir an kıpırdayan kara bir buğu, iki soluk
/// göz.
void _karabasanHint(Canvas c, Offset at, double r, double time, double a) {
  if (a <= 0) return;
  final blob = Path();
  for (var i = 0; i <= 18; i++) {
    final t = i / 18 * math.pi * 2;
    final rr = r * (1 + 0.16 * math.sin(time * 3 + i * 1.9));
    final p = at + Offset(math.cos(t) * rr * 1.1, math.sin(t) * rr * 0.8);
    i == 0 ? blob.moveTo(p.dx, p.dy) : blob.lineTo(p.dx, p.dy);
  }
  c.drawPath(blob..close(), _ink(0.8 * a));
  for (final dx in [-0.3, 0.25]) {
    c.drawOval(
      Rect.fromCenter(
        center: at + Offset(dx * r, -r * 0.2),
        width: r * 0.22,
        height: r * 0.1,
      ),
      _hole(0.5 * a),
    );
  }
}

/// Sâye, isteğe bağlı olarak sola dönük (geriye bakar).
void _sayeFacing(
  Canvas c,
  Offset feet,
  double time, {
  double s = 1.5,
  double a = 1,
  bool left = false,
  double rot = 0,
}) {
  c.save();
  c.translate(feet.dx, feet.dy);
  c.rotate(rot);
  if (left) c.scale(-1, 1);
  _tasvirSaye(c, Offset.zero, s, time, a);
  c.restore();
}

void _bCistern(Canvas c, double time, double u, double n) {
  final water = _gb - 14.0;
  // Sarnıç karanlık: sütunlar ve kemerler soluk; kanallarda daha da kararır.
  final dark = 0.42 + 0.25 * _span(u, 2.0, 2.3);
  c.drawRect(const Rect.fromLTWH(0, 0, 780, 400), _ink(dark));
  final far = _far(1);
  for (var i = 0; i < 9; i++) {
    final x = 30 + i * 92.0;
    c.drawRect(Rect.fromLTWH(x - 9, 46, 18, water - 46), far);
    c.drawRect(Rect.fromLTWH(x - 15, 40, 30, 10), far);
    if (i < 8) {
      c.drawArc(
        Rect.fromLTWH(x, 4, 92, 74),
        math.pi,
        math.pi,
        false,
        _stroke(_far(1), 7),
      );
    }
  }
  c.drawRect(Rect.fromLTWH(0, water, 780, 70), _ink(0.6));
  final rip = _stroke(_hole(0.22), 1.2);
  for (var i = 0; i < 12; i++) {
    final x = (i * 71.0 + time * 12) % 800 - 10;
    c.drawLine(
      Offset(x, water + 8 + i % 3 * 9),
      Offset(x + 26, water + 8 + i % 3 * 9),
      rip,
    );
  }
  // Sâye'nin yolu: suyun üstünde, kazıklara oturmuş tahta iskele (sarnıçta
  // gezilen yol gibi); sal iskelenin ucunda bekler.
  final deck = water - 10;
  c.drawRect(Rect.fromLTRB(-10, deck, 470, deck + 5), _ink(0.95));
  for (var px = 14.0; px < 470; px += 46) {
    c.drawRect(Rect.fromLTWH(px - 2.5, deck + 5, 5, 30), _ink(0.85));
  }
  final plank = _stroke(_hole(0.2), 0.8);
  for (var px = 0.0; px < 470; px += 23) {
    c.drawLine(Offset(px, deck + 0.5), Offset(px, deck + 4.5), plank);
  }
  // 0'da suya bakar, 1'de başların arasından geçer, 2'de döner, sala
  // atlar, kanaldan kaçar.
  final hop = _span(u, 2.35, 2.47);
  // Sal 520'de bekler; Sâye atlayınca sağa, merdivene akar.
  final ride = _span(u, 2.47, 2.95);
  final x =
      150 +
      50 * _span(u, 0.05, 0.4) +
      70 * _span(u, 0.9, 1.15) +
      182 * _span(u, 1.15, 1.9) +
      68 * hop +
      130 * ride;
  // 0: su kıpırdar, su iyesi sudan yükselir, paslı vanayı gösterir.
  final a0 = _heroA(u, 0);
  if (a0 > 0) {
    final rise = _span(u, 0.05, 0.5);
    for (var k = 0; k < 3; k++) {
      final rr = 16 + ((time * 0.7 + k / 3) % 1) * 70;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(360, water + 4),
          width: rr * 2,
          height: rr * 0.3,
        ),
        _stroke(_hole(0.45 * a0 * (1 - rr / 90)), 1.4),
      );
    }
    // Vana: sütundaki boruda paslı bir çark.
    const valve = Offset(490, 190);
    c.drawRect(Rect.fromLTWH(482, 190, 16, water - 190), _ink(a0 * 0.9));
    c.save();
    c.translate(valve.dx, valve.dy);
    c.rotate(0.3);
    c.drawCircle(Offset.zero, 18, _stroke(_ink(a0), 4));
    for (var i = 0; i < 4; i++) {
      c.drawLine(
        Offset.zero,
        Offset(math.cos(i * math.pi / 2) * 18, math.sin(i * math.pi / 2) * 18),
        _stroke(_ink(a0), 3),
      );
    }
    c.restore();
    c.drawCircle(valve, 26, _hole(0.22 * a0 * _span(u, 0.5, 0.8)));
    _suIyesiRise(
      c,
      Offset(360, water + 120 - 112 * rise),
      190,
      time,
      a0,
      water,
    );
  }
  // 1: sütunların dibinde iki taş Medusa başı (biri baş aşağı, biri yan);
  // su iyesi kenarda fısıldar; Sâye gözlerini yumup aralarından geçer.
  final a1 = _heroA(u, 1);
  if (a1 > 0) {
    // Baş aşağı baş: boynu yukarıda, sütun boynuna oturur. Yan yatan
    // baş: yüzü yukarı bakar, sütun yanağına oturur.
    const r = 40.0;
    c.drawRect(Rect.fromLTWH(109, 0, 26, water - r * 2.95), _ink(a1 * 0.9));
    _medusaHead(c, Offset(122, water - r * 1.7), r, math.pi, time, a1);
    c.drawRect(Rect.fromLTWH(560, 0, 26, water - r * 1.95), _ink(a1 * 0.9));
    _medusaHead(c, Offset(582, water - r * 0.9), r, -math.pi / 2, time, a1);
    _suIyesiRise(c, Offset(700, water + 60), 150, time, a1 * 0.7, water);
  }
  // 2: ardında bir şey nefes alır (Karabasan'ın izi); Sâye döner, kimse
  // yok. Bir sala atlar, karanlık kanaldan kaçar; ilerde yukarıya, yanan
  // şehre çıkan merdiven.
  final a2 = _heroA(u, 2);
  if (a2 > 0) {
    // Kanalın tonozu: iki yanda kalın kemer ayakları.
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(780, 0)
        ..lineTo(780, 40)
        ..quadraticBezierTo(390, -30, 0, 40)
        ..close(),
      _ink(a2 * 0.8),
    );
    _karabasanHint(
      c,
      Offset(330, water - 70),
      46,
      time,
      a2 * _span(u, 2.02, 2.1) * (1 - _span(u, 2.16, 2.32)),
    );
    // Merdiven ve yukarıdaki ağız: yanan şehrin ışığı.
    final open = Rect.fromLTRB(690, 34, 772, 124);
    c.drawRect(open, _cloth(a2 * (0.75 + 0.15 * math.sin(time * 5))));
    for (var i = 0; i < 5; i++) {
      final ey = 120 - ((time * 30 + i * 22) % 86);
      c.drawCircle(
        Offset(700 + i * 16.0 + math.sin(time + i) * 4, ey),
        1.8,
        _hole(0.8 * a2),
      );
    }
    final steps = Path()..moveTo(640, water + 2);
    for (var i = 0; i < 9; i++) {
      steps
        ..lineTo(640 + i * 14.0, water - i * 24.0 - 24)
        ..lineTo(654 + i * 14.0, water - i * 24.0 - 24);
    }
    steps
      ..lineTo(780, water - 216)
      ..lineTo(780, water + 2)
      ..close();
    c.drawPath(steps, _ink(a2));
    // Sal: tahtalar suyun üstünde; ardında dalga izi.
    final rx = 520 + 130 * ride;
    c.drawRect(Rect.fromLTWH(rx - 44, water - 4, 88, 10), _ink(a2));
    for (var i = 0; i < 5; i++) {
      c.drawLine(
        Offset(rx - 38 + i * 19.0, water - 4),
        Offset(rx - 38 + i * 19.0, water + 6),
        _stroke(_hole(0.45 * a2), 1),
      );
    }
    if (ride > 0) {
      for (var k = 0; k < 3; k++) {
        c.drawLine(
          Offset(rx - 60 - k * 26.0, water + 6 + k * 5),
          Offset(rx - 48 - k * 18.0, water + 3 + k * 5),
          _stroke(_hole(0.5 * a2 * ride), 1.4),
        );
      }
    }
  }
  final turned = u > 2.08 && u < 2.33;
  // İskeleden (deck) salın tahtasına (water - 4) atlar.
  final y = deck + 6 * _span(u, 2.4, 2.47) - math.sin(hop * math.pi) * 30;
  PerdeSaye.riding = ride > 0;
  _sayeFacing(c, Offset(x, y), time, left: turned);
  PerdeSaye.riding = false;
}

/// Su iyesi: sudan yapılmış kız; yosun gibi dalgalanan ışık saçları, üstünden
/// damlalar süzülür. Suyun altı görünmez.
void _suIyesiRise(
  Canvas c,
  Offset feet,
  double h,
  double time,
  double a,
  double water,
) {
  if (a <= 0) return;
  c.save();
  c.clipRect(Rect.fromLTWH(0, 0, 780, water + 2));
  _person(c, feet, h, a * 0.75, _suIyesi, arm: -2.1, time: time);
  final s = h / 100;
  final head = feet + Offset(-1 * s, -96 * s);
  for (var i = 0; i < 5; i++) {
    final hair = Path()..moveTo(head.dx - 4 * s, head.dy + i * 3 * s);
    for (var k = 1; k <= 6; k++) {
      final t = k / 6;
      hair.lineTo(
        head.dx - 4 * s - t * 16 * s + math.sin(time * 2 + t * 5 + i) * 3 * s,
        head.dy + i * 3 * s + t * (30 + i * 8) * s,
      );
    }
    c.drawPath(hair, _stroke(_hole(0.5 * a), 1.3));
  }
  for (var i = 0; i < 4; i++) {
    final dy = (time * 40 + i * 37) % (90 * s);
    c.drawCircle(
      feet + Offset((i - 1.5) * 9 * s, -80 * s + dy),
      1.6,
      _hole(0.6 * a),
    );
  }
  c.restore();
}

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
