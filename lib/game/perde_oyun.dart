part of 'perde.dart';

/// Perdedeki tasvirlerin oyundaki yüzü: aynı çizim kodu, oyunun ölçüsünde.
/// Ayaklar orijinde, yüz sağa, boy ~100 birim (MythFigures düzeni); böylece
/// perdede tanışılan karakter bölümde de aynı deriyle çıkar.
abstract final class Tasvir {
  /// Karanlık bölümde de seçilsin: figürün ardına düşen ışık, perdedeki
  /// bezin yerini tutar.
  static void _isik(
    Canvas c,
    Color r,
    double a, {
    double y = -52,
    double b = 92,
  }) {
    if (a <= 0.01) return;
    final m = Offset(0, y);
    c.drawCircle(
      m,
      b,
      Paint()
        ..shader = ui.Gradient.radial(
          m,
          b,
          [
            r.withValues(alpha: 0.62 * a),
            r.withValues(alpha: 0.26 * a),
            r.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
  }

  static void albasti(Canvas c, double t, {double uzan = 0}) {
    _isik(c, const Color(0xFFE0562E), 0.55);
    _zAlbasti(c, Offset.zero, 0.70, t, sol: false, uzan: uzan);
  }

  static void kormos(Canvas c, double t, {double uzan = 0}) {
    _isik(c, const Color(0xFFB07AE0), 0.8, b: 78);
    c.save();
    c.translate(0, -56);
    _vKormos(c, Offset.zero, 1.12, t, uzan: uzan);
    c.restore();
  }

  /// [adim] 0-1 adım döngüsü, [guc] 0 durur 1 dörtnala.
  static void calkuyruk(
    Canvas c,
    double t, {
    double? adim,
    double guc = 0,
    double a = 1,
  }) {
    _isik(c, const Color(0xFFE09A50), 0.75 * a, b: 100);
    _katman2(
      c,
      a,
      () => _kAt(
        c,
        Offset.zero,
        100,
        t * (guc > 0.3 ? 1 : 0.45),
        evre: adim,
        kos: guc,
        kanatli: false,
        don: _vYagiz,
        cul: _vYagizCul,
      ),
    );
  }

  static void tulpar(
    Canvas c,
    double t, {
    double? adim,
    double guc = 0,
    double cirpis = 0.4,
    double a = 1,
  }) {
    _isik(c, const Color(0xFFFFE2A0), 0.6 * a, b: 110);
    _katman2(
      c,
      a,
      () => _kAt(
        c,
        Offset.zero,
        100,
        t * (guc > 0.3 ? 1 : 0.45),
        evre: adim,
        kos: guc,
        kanat: cirpis,
        cirpis: t * 2,
        cul: _vTulparCul,
      ),
    );
  }

  /// Su çizgisi y = -30'da.
  static void akAna(Canvas c, double t) =>
      _wAkAna(c, const Offset(0, -30), 0.46, t, 0.4 + 0.25 * math.sin(t * 0.7));

  /// Çekiç t·0,9 tam sayıya dönünce iner.
  static void demirci(Canvas c, double t) {
    _isik(c, const Color(0xFFFF9A48), 0.7, b: 100);
    c.drawPath(_vOrs(const Offset(42, 0), 0.9), _zTas(-30, 0, koyu: 0.5));
    c.drawPath(_vOrs(const Offset(42, 0), 0.9), _aOyma(0.5, 1));
    _vDovenDeri(c, Offset.zero, 118, t);
  }

  /// Tokmak t·1,1 tam sayıya dönünce davula iner.
  static void kam(Canvas c, double t) {
    _isik(c, const Color(0xFFFF9A48), 0.65, b: 96);
    final f = (t * 1.1) % 1;
    _wKamOtur(
      c,
      Offset.zero,
      112,
      t,
      vur: f < 0.18 ? 1 - f / 0.18 : math.pow((f - 0.18) / 0.82, 6).toDouble(),
      soz: 0.4,
    );
  }

  static void gokboru(
    Canvas c,
    double t, {
    double? adim,
    double kos = 0,
    double guc = 0,
    double ulu = 0,
    double a = 1,
  }) {
    _isik(c, const Color(0xFF9CC4E4), 1.0 * a, y: -44, b: 110);
    _katman2(
      c,
      a,
      () => _yKurt(
        c,
        Offset.zero,
        96,
        t,
        evre: adim ?? 0,
        kos: kos,
        guc: guc,
        ulu: ulu,
        isikli: true,
      ),
    );
  }

  /// Gövdesinin ortası orijinde.
  static void karabasan(
    Canvas c,
    double t, {
    double uzan = 0.4,
    double a = 1,
  }) => _wKarabasan(
    c,
    const Offset(-10, 92),
    0.95,
    t,
    uzan: uzan,
    a: a,
    bulanik: false,
  );

  static void dev(Canvas c, double t) => _zDev(
    c,
    Offset.zero,
    125,
    t,
    on: (1.2 + 0.2 * math.sin(t * 1.4), 0.6),
    arka: (0.3, 0.6),
    adim: 4,
  );
  static void umay(Canvas c, double t, {double ac = 0.8}) =>
      _wUmay(c, Offset.zero, 1, t, ac: ac);
  static void peri(Canvas c, double t) =>
      _zPeri(c, const Offset(0, -56), 1, t, sol: false);
  static void erlik(Canvas c, double t, {double uyan = 1}) =>
      _zErlik(c, Offset.zero, 0.5, t, uyan: uyan);
}
