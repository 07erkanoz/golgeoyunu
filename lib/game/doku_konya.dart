// Konya'nın renk ve doku katmanları (CARTOON açıkken): Kule ve kar
// bölümlerindeki kâğıt oyma dil. Karlı gecede üç kat şehir: uzakta düz
// damlı evler, ortada çıkmalı evler, önde kasnaklı kubbeli camiler ve
// şerefeli minareler. Ay sağda: kubbelerin, minarelerin ve damların sağ
// kenarı ay ışığını yakalar; damlarda ve kubbelerde kar, pencerelerde mum.
// Gece paleti korunur; bulanıklık yok.
import 'dart:math' as math;
import 'dart:ui';

import 'doku_kar.dart' show paintSnowBlanket;
import 'baski.dart';
import 'doku_konya_yerler.dart' show paintUfukYapisi;
import 'level.dart';
import 'palette.dart';

const _moonRim = Color(0xFF9AACD0);
const _snow = Color(0xFF6A7894);
const _candle = Color(0xFFFFC27A);
final _drop = Paint()..color = const Color(0x4D000000);

/// Konsept denemesi (Yerebatan'dan taşınan dil): daha çok yanan pencere,
/// pencerelerden taşan sıcak ışık, ufukta sıcak pus, aya hale, gece mavisi
/// kesme taş. Yalnız [Cartoon.on] ve [Konsept.on] iken.
bool get _kon => Konsept.on && Cartoon.on;

void _repeat(
  double w,
  double off,
  double spacing,
  int salt,
  void Function(double x, math.Random r) draw,
) {
  for (
    var i = ((off - spacing) / spacing).floor();
    i * spacing - off < w + spacing;
    i++
  ) {
    draw(i * spacing - off, math.Random(i * 92821 + salt));
  }
}

final _ufuk = <int, Baski>{};

/// [base]: ufuk çizgisi (ekranda); [camX]: kameranın dünya x'i.
void paintKonyaCity(Canvas c, double w, double h, double base, double camX) {
  if (_kon) {
    // Şehrin üstünde sıcak pus: binlerce pencerenin göğe vuran ışığı.
    c.drawRect(
      Rect.fromLTWH(0, base - h * 0.3, w, h * 0.3 + 20),
      Paint()
        ..shader = Gradient.linear(
          Offset(0, base - h * 0.3),
          Offset(0, base + 20),
          const [Color(0x00E8944A), Color(0x2AE8944A), Color(0x55E8944A)],
          const [0, 0.65, 1],
        ),
    );
  }
  // Uzak evler: alçak, sık, düz damlı; damlarında ince kar.
  _repeat(w, camX * 0.04, 70, 11, (x, r) {
    final hh = 10 + r.nextDouble() * 14;
    final ww = 40 + r.nextDouble() * 34;
    _house(c, x, base + 6, ww, hh, const Color(0xFF1A2236), r, far: true);
  });
  // Ortadaki evler: iki katlı, çıkmalı, kiremit yerine düz kar damlı.
  _repeat(w, camX * 0.07, 130, 7, (x, r) {
    final hh = 20 + r.nextDouble() * 24;
    final ww = 50 + r.nextDouble() * 46;
    _house(c, x, base + 14, ww, hh, const Color(0xFF111728), r);
  });
  // Önde kümbetler, medrese kubbeleri, tek minareli mescitler.
  _repeat(w, camX * 0.1, 210, 2, (x, r) {
    final tur = r.nextInt(5);
    final k = 0.9 + r.nextDouble() * 0.45;
    if (tur == 4) return;
    final b = _ufuk[tur == 3 ? 1 : tur] ??= Baski(
      const Rect.fromLTRB(-64, -128, 72, 8),
      (c) => paintUfukYapisi(c, 0, 0, 1, tur == 3 ? 1 : tur),
      olcek: 2.6,
    );
    c
      ..save()
      ..translate(x, base + 12)
      ..scale(k);
    b.draw(c);
    c.restore();
  });
}

void _house(
  Canvas c,
  double x,
  double base,
  double ww,
  double hh,
  Color body,
  math.Random r, {
  bool far = false,
}) {
  final rect = Rect.fromLTWH(x, base - hh, ww, hh + 30);
  final bay = !far && r.nextDouble() < 0.5;
  final bayR = Rect.fromLTWH(
    x + ww * (0.2 + r.nextDouble() * 0.3),
    base - hh - 2,
    ww * 0.4,
    hh * 0.42,
  );
  c.drawRect(rect.shift(const Offset(3, 4)), _drop);
  c.drawRect(rect, Paint()..color = body);
  if (bay) {
    // Ahşap çıkma: üst kat dışarı taşar, altında eğik payandalar.
    c.drawRect(bayR.inflate(3), Paint()..color = body);
    final strut = Paint()
      ..color = body
      ..strokeWidth = 2;
    c.drawLine(
      Offset(bayR.left - 2, bayR.bottom + 3),
      Offset(bayR.left + 5, bayR.bottom + 10),
      strut,
    );
    c.drawLine(
      Offset(bayR.right + 2, bayR.bottom + 3),
      Offset(bayR.right - 5, bayR.bottom + 10),
      strut,
    );
  }
  // Pencereler: kemerli, bazılarında mum.
  final n = (ww / 16).floor();
  for (var k = 0; k < n; k++) {
    final lit = r.nextDouble() < (far ? 0.25 : 0.35) * (_kon ? 1.8 : 1);
    final wx = x + 6 + k * (ww - 10) / n;
    final wy = base - hh + (far ? 4 : 8);
    final wr = RRect.fromRectAndCorners(
      Rect.fromLTWH(wx, wy, far ? 3 : 4, far ? 4 : 7),
      topLeft: const Radius.circular(2),
      topRight: const Radius.circular(2),
    );
    if (lit && _kon) {
      final g = Offset(wx + (far ? 1.5 : 2), wy + (far ? 2 : 3.5));
      final gr = far ? 9.0 : 16.0;
      c.drawCircle(
        g,
        gr,
        Paint()
          ..shader = Gradient.radial(g, gr, [
            _candle.withValues(alpha: far ? 0.22 : 0.32),
            _candle.withValues(alpha: 0),
          ]),
      );
    }
    c.drawRRect(
      wr,
      Paint()
        ..color = lit
            ? _candle.withValues(
                alpha: _kon ? (far ? 0.8 : 1) : (far ? 0.5 : 0.75),
              )
            : const Color(0xFF070A12),
    );
  }
  // Damda kar ve ay ışığı alan sağ kenar.
  final top = bay ? math.min(rect.top, bayR.top - 3) : rect.top;
  final snow = Path()
    ..moveTo(x - 2, rect.top + 1)
    ..lineTo(x - 1, rect.top - 2.5);
  for (var sx = x; sx <= x + ww; sx += 4) {
    snow.lineTo(sx, rect.top - 2.5 - math.sin(sx * 0.2) * 0.8);
  }
  snow
    ..lineTo(x + ww + 2, rect.top + 1)
    ..close();
  c.drawPath(snow, Paint()..color = far ? _snow.withValues(alpha: 0.6) : _snow);
  if (bay) {
    c.drawRect(
      Rect.fromLTWH(bayR.left - 4, bayR.top - 6, bayR.width + 8, 3),
      Paint()..color = _snow,
    );
  }
  c.drawLine(
    Offset(x + ww - 0.6, top),
    Offset(x + ww - 0.6, base),
    Paint()
      ..color = _moonRim.withValues(alpha: far ? 0.2 : 0.3)
      ..strokeWidth = 1,
  );
  // Baca ve dumanı.
  if (!far && r.nextDouble() < 0.5) {
    final cx = x + ww * (0.15 + r.nextDouble() * 0.6);
    c.drawRect(Rect.fromLTWH(cx, rect.top - 9, 5, 9), Paint()..color = body);
    c.drawRect(
      Rect.fromLTWH(cx - 1, rect.top - 11, 7, 2.5),
      Paint()..color = _snow,
    );
  }
}

/// Zemin: Selçuklu kesme taşı. Dünyada süren sıra sıra bloklar (her sıra
/// yarım kaydırılmış), derz çizgileri ve ay ışığı alan sağ kenarlar;
/// yüzeye yakın renk, derinde mürekkep. Üstü açıksa kalın kar örtüsü.
void paintKonyaTile(Canvas c, Level lv, int col, int row, double x, double y) {
  const t = kTile;
  var depth = 0;
  while (depth < 3 && row - depth - 1 >= 0 && lv.solid(col, row - depth - 1)) {
    depth++;
  }
  final top = row > 0 && !lv.solid(col, row - 1);
  final right = !lv.solid(col + 1, row);
  if (_kon) {
    // Ön zemin siluet olarak kalır (ışık perdenin arkasından gelir): kara
    // mavi, yalnız üst kenara yakın taşlarda derz seçilir.
    c.drawRect(
      Rect.fromLTWH(x - 0.5, y - 0.5, t + 1, t + 1),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF151A2A),
          const Color(0xFF080A12),
          depth / 3,
        )!,
    );
  }
  if (depth < 3) {
    final a = 1 - depth / 3;
    final tile = Rect.fromLTWH(x, y, t, t);
    c.save();
    c.clipRect(tile);
    c.drawRect(
      tile,
      Paint()..color = const Color(0xFF1A2032).withValues(alpha: 0.7 * a),
    );
    final joint = Paint()
      ..color = const Color(0xFF05070C).withValues(alpha: 0.8 * a)
      ..strokeWidth = 1.2;
    final lit = Paint()
      ..color = _moonRim.withValues(alpha: 0.12 * a)
      ..strokeWidth = 1;
    const bh = 16.0;
    const bw = 40.0;
    for (var n = (y / bh).floor(); n * bh < y + t; n++) {
      final yy = n * bh;
      c.drawLine(Offset(x, yy), Offset(x + t, yy), joint);
      c.drawLine(Offset(x, yy + 1.2), Offset(x + t, yy + 1.2), lit);
      final shift = n.isEven ? 0.0 : bw / 2;
      for (var m = ((x - shift) / bw).floor(); m * bw + shift < x + t; m++) {
        final jx = m * bw + shift;
        if (jx < x) continue;
        c.drawLine(Offset(jx, yy), Offset(jx, yy + bh), joint);
        c.drawLine(Offset(jx - 1.2, yy + 1), Offset(jx - 1.2, yy + bh), lit);
      }
    }
    c.restore();
  }
  if (right) {
    c.drawLine(
      Offset(x + t - 0.7, y + (top ? 5 : 0)),
      Offset(x + t - 0.7, y + t),
      Paint()
        ..color = _moonRim.withValues(alpha: 0.2)
        ..strokeWidth = 1,
    );
  }
  if (!top) return;
  if (!lv.icKaro(col, row - 1)) return paintSnowBlanket(c, lv, col, row, x, y);
  // İçeride kar yok: kandili yansıtan aşınmış ahşap döşeme.
  c
    ..drawRect(
      Rect.fromLTWH(x - 0.5, y - 1, t + 1, 7),
      Paint()..color = const Color(0xFF3A2A22),
    )
    ..drawLine(
      Offset(x - 0.5, y - 0.6),
      Offset(x + t + 0.5, y - 0.6),
      Paint()
        ..strokeWidth = 1.6
        ..color = _candle.withValues(alpha: 0.7),
    )
    ..drawLine(
      Offset(x + (col.isEven ? 0 : 14), y),
      Offset(x + (col.isEven ? 0 : 14), y + 6),
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0xFF14100E),
    );
}
