import 'dart:ui';

/// Baskı: ağır bir çizim bir kez resme basılır, sonra her karede yalnız
/// kopyalanır (yüzlerce yolu her karede çizmek telefonda takılma yapıyordu).
class Baski {
  Baski(this.kutu, this.ciz, {this.olcek = 2});

  /// Çizimin kapladığı alan (kendi birimlerinde).
  final Rect kutu;
  final void Function(Canvas) ciz;

  /// Birim başına piksel.
  final double olcek;
  Image? _resim;

  static final _boya = Paint()..filterQuality = FilterQuality.medium;

  void draw(Canvas canvas) {
    final r = _resim ??= _bas();
    canvas.drawImageRect(
      r,
      Rect.fromLTWH(0, 0, r.width.toDouble(), r.height.toDouble()),
      kutu,
      _boya,
    );
  }

  Image _bas() {
    final rec = PictureRecorder();
    final c = Canvas(rec)
      ..scale(olcek)
      ..translate(-kutu.left, -kutu.top);
    ciz(c);
    final p = rec.endRecording();
    final r = p.toImageSync(
      (kutu.width * olcek).ceil(),
      (kutu.height * olcek).ceil(),
    );
    p.dispose();
    return r;
  }

  void dispose() {
    _resim?.dispose();
    _resim = null;
  }
}
