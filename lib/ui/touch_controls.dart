import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/golge_game.dart';
import '../game/strings.dart';
import '../settings.dart';
import 'touch_layout.dart';

/// Telefon ve tablet için ekran üstü kontroller.
///
/// Sol başparmak: ◀ ▶. Sağ başparmak: büyük zıplama; üstünde ↑ (tırman,
/// kol çek), solunda ↓ (çömel). Küçük düğmeler: ateşböceği ve parmak ucu
/// (mobilde basılı tutulmaz, açılıp kapanır).
class TouchControls extends StatefulWidget {
  const TouchControls({
    super.key,
    required this.controls,
    this.hideHelp = false,
  });

  final Controls controls;

  /// Alt köşelerdeki "sürükle: yürü / dokun: zıpla" açıklamaları gizli
  /// (perde oynarken: perdenin yazısı ve "Atla" düğmesiyle çakışmasın).
  final bool hideHelp;

  @override
  State<TouchControls> createState() => _TouchControlsState();
}

class _TouchControlsState extends State<TouchControls> {
  // Parmak ucu durumu tek yerde, oyunun girdisinde tutulur.
  bool get _sneak => widget.controls.touch.sneak;

  @override
  void dispose() {
    // Kontroller kaldırılırken basılı kalan bir düğme oyuncuyu yürütmesin.
    widget.controls.touch.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Settings.touchGestures) {
      return _GestureControls(
        controls: widget.controls,
        hideHelp: widget.hideHelp,
      );
    }
    return Opacity(opacity: Settings.touchOpacity, child: _buttons(context));
  }

  Widget _buttons(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final layout = TouchLayout.of(context, box.biggest);
      return Stack(
        children: [
          for (final b in TouchLayout.buttons)
            _placed(
              layout,
              b,
              // Yazı daireden geniş olabilir: ortalı kalsın diye pay.
              extra: 24,
              child: _Pad(
                icon: b.icon,
                label: b.label,
                size: layout.diameter(b),
                active: b == TouchButton.sneak && _sneak,
                onChanged: (v) => _press(b, v),
              ),
            ),
          Positioned.fill(
            child: OgretenEl(controls: widget.controls, layout: layout),
          ),
        ],
      );
    },
  );

  void _press(TouchButton b, bool v) {
    final t = widget.controls.touch;
    switch (b) {
      case TouchButton.left:
        t.left = v;
      case TouchButton.right:
        t.right = v;
      case TouchButton.jump:
        t.jump = v;
      case TouchButton.up:
        t.up = v;
      case TouchButton.down:
        t.down = v;
      case TouchButton.sneak:
        if (v) setState(() => t.sneak = !t.sneak);
      case TouchButton.lure:
        if (v) widget.controls.queueLure();
      case TouchButton.shadow:
        if (v) widget.controls.queueShadow();
    }
  }
}

/// Düğmeyi [TouchLayout]'un söylediği yere koyar.
Widget _placed(
  TouchLayout layout,
  TouchButton b, {
  required Widget child,
  double extra = 0,
}) {
  final d = layout.diameter(b);
  final at = layout.center(b);
  return Positioned(
    key: ValueKey(b),
    left: at.dx - d / 2 - extra,
    top: at.dy - d / 2,
    width: d + 2 * extra,
    child: Center(heightFactor: 1, child: child),
  );
}

class _Pad extends StatefulWidget {
  const _Pad({
    required this.icon,
    required this.onChanged,
    this.size = 70,
    this.label,
    this.active = false,
  });

  final IconData icon;
  final double size;
  final String? label;
  final bool active;
  final ValueChanged<bool> onChanged;

  @override
  State<_Pad> createState() => _PadState();
}

class _PadState extends State<_Pad> {
  bool _down = false;

  void _set(bool v) {
    if (_down == v) return;
    setState(() => _down = v);
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    const warm = Color(0xFFE0A15F);
    final lit = _down || widget.active;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: lit
                  ? warm.withValues(alpha: 0.28)
                  : Colors.white.withValues(alpha: 0.06),
              border: Border.all(
                color: lit
                    ? warm.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.22),
                width: 1.5,
              ),
            ),
            child: Icon(
              widget.icon,
              color: lit ? warm : Colors.white.withValues(alpha: 0.5),
              size: widget.size * 0.48,
            ),
          ),
          if (widget.label != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                widget.label!,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 10,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================ Hareket modu

/// Düğmesiz kontrol (Limbo'nun mobil sürümü gibi): sol yarıda parmağı
/// sürükleyerek yürü (yukarı: tırman/kol, aşağı: çömel), sağ yarıya dokunarak
/// zıpla (basılı tut: yüksek zıplama, kanatla süzülme). Ateşböceği
/// ✨ simgesiyle salınır. Ekranda yalnızca üç küçük silik simge kalır.
class _GestureControls extends StatefulWidget {
  const _GestureControls({required this.controls, this.hideHelp = false});

  final Controls controls;
  final bool hideHelp;

  @override
  State<_GestureControls> createState() => _GestureControlsState();
}

class _GestureControlsState extends State<_GestureControls> {
  static const _dead = 16.0;
  static const _vertical = 34.0;

  int? _stickPointer;
  Offset _origin = Offset.zero;
  Offset _knob = Offset.zero;
  final _jumpPointers = <int>{};
  double _hintAlpha = 1;

  Buttons get _t => widget.controls.touch;
  bool get _sneak => _t.sneak;

  @override
  void dispose() {
    _t.release();
    super.dispose();
  }

  void _down(PointerDownEvent e, double width) {
    // Sol elle oynamada yürüme sağ yarıda, zıplama sol yarıda.
    final left = (e.localPosition.dx < width / 2) != Settings.leftHanded;
    if (left && _stickPointer == null) {
      _stickPointer = e.pointer;
      _origin = _knob = e.localPosition;
    } else if (!left) {
      // Ateşböceği köşedeki simgeyle salınır: ikinci parmak (yürürken sağa
      // dokunmak gibi) yanlışlıkla ateşböceği harcamasın.
      _jumpPointers.add(e.pointer);
      _t.jump = true;
    }
    _fadeHints();
    setState(() {});
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _stickPointer) return;
    var d = e.localPosition - _origin;
    // Halka parmağı izler: çok uzaklaşınca merkez de kayar.
    const reach = 70.0;
    if (d.distance > reach) {
      _origin = e.localPosition - d / d.distance * reach;
      d = e.localPosition - _origin;
    }
    _knob = e.localPosition;
    _t
      ..left = d.dx < -_dead
      ..right = d.dx > _dead
      ..up = d.dy < -_vertical
      ..down = d.dy > _vertical
      ..stick = d.distance > _dead ? d / reach : Offset.zero;
    setState(() {});
  }

  void _up(PointerEvent e) {
    if (e.pointer == _stickPointer) {
      _stickPointer = null;
      _t
        ..left = false
        ..right = false
        ..up = false
        ..down = false
        ..stick = Offset.zero;
    }
    _jumpPointers.remove(e.pointer);
    if (_jumpPointers.isEmpty) _t.jump = false;
    setState(() {});
  }

  void _fadeHints() {
    if (_hintAlpha > 0) _hintAlpha = 0;
  }

  @override
  Widget build(BuildContext context) {
    final alpha = Settings.touchOpacity;
    return LayoutBuilder(
      builder: (context, box) {
        final layout = TouchLayout.of(context, box.biggest);
        return Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (e) => _down(e, box.maxWidth),
                onPointerMove: _move,
                onPointerUp: _up,
                onPointerCancel: _up,
                child: CustomPaint(
                  painter: _StickPainter(
                    active: _stickPointer != null,
                    origin: _origin,
                    knob: _knob,
                    alpha: alpha,
                  ),
                ),
              ),
            ),
            // İlk dokunuşa kadar görünen küçük ipuçları.
            Positioned(
              left: Settings.leftHanded ? null : 28,
              right: Settings.leftHanded ? 28 : null,
              bottom: 22,
              child: AnimatedOpacity(
                opacity: widget.hideHelp ? 0 : _hintAlpha * alpha,
                duration: const Duration(seconds: 2),
                child: _hint(Icons.swipe, S.of('hintMove')),
              ),
            ),
            Positioned(
              right: Settings.leftHanded ? null : 28,
              left: Settings.leftHanded ? 28 : null,
              bottom: 22,
              child: AnimatedOpacity(
                opacity: widget.hideHelp ? 0 : _hintAlpha * alpha,
                duration: const Duration(seconds: 2),
                child: _hint(Icons.touch_app_outlined, S.of('hintJump')),
              ),
            ),
            // Küçük simgeler: parmak ucu, ateşböceği, gölge. Telefonda
            // köşelerde, geniş ekranda başparmağın yanında; oyuncu
            // ayarlardan taşıyabilir.
            for (final b in TouchLayout.buttons)
              _placed(
                layout,
                b,
                child: _CornerButton(
                  icon: b.icon,
                  size: layout.diameter(b),
                  active: b == TouchButton.sneak && _sneak,
                  alpha: alpha,
                  onTap: switch (b) {
                    TouchButton.lure => widget.controls.queueLure,
                    TouchButton.shadow => widget.controls.queueShadow,
                    _ => () => setState(() => _t.sneak = !_t.sneak),
                  },
                ),
              ),
            Positioned.fill(
              child: OgretenEl(controls: widget.controls, layout: layout),
            ),
          ],
        );
      },
    );
  }

  Widget _hint(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.5)),
      const SizedBox(width: 6),
      Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: 12,
        ),
      ),
    ],
  );
}

class _StickPainter extends CustomPainter {
  _StickPainter({
    required this.active,
    required this.origin,
    required this.knob,
    required this.alpha,
  });

  final bool active;
  final Offset origin;
  final Offset knob;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;
    canvas.drawCircle(
      origin,
      52,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.25 * alpha),
    );
    canvas.drawCircle(
      knob,
      20,
      Paint()..color = const Color(0xFFE0A15F).withValues(alpha: 0.35 * alpha),
    );
  }

  @override
  bool shouldRepaint(_StickPainter old) =>
      old.active != active ||
      old.origin != origin ||
      old.knob != knob ||
      old.alpha != alpha;
}

class _CornerButton extends StatelessWidget {
  const _CornerButton({
    required this.icon,
    required this.onTap,
    required this.alpha,
    required this.size,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double alpha;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    const warm = Color(0xFFE0A15F);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => onTap(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active
              ? warm.withValues(alpha: 0.25 * alpha)
              : Colors.transparent,
          border: Border.all(
            color: (active ? warm : Colors.white).withValues(
              alpha: 0.3 * alpha,
            ),
          ),
        ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: (active ? warm : Colors.white).withValues(alpha: 0.55 * alpha),
        ),
      ),
    );
  }
}

// =========================================================== öğreten el

/// Öğretmenin gösterdiği hareket ([Controls.ogret], lesson.dart): hareket
/// modunda ekranın doğru yarısında parmak hareketi canlanır (sürükle, dokun),
/// düğme modunda ve köşe simgelerinde o düğmenin çevresinde halka yayılır.
/// Oyuncu hareketi yaparken söner; dokunuşları hiç engellemez.
class OgretenEl extends StatefulWidget {
  const OgretenEl({super.key, required this.controls, required this.layout});

  final Controls controls;
  final TouchLayout layout;

  @override
  State<OgretenEl> createState() => _OgretenElState();
}

class _OgretenElState extends State<OgretenEl>
    with SingleTickerProviderStateMixin {
  late final _dongu = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void initState() {
    super.initState();
    widget.controls.ogret.addListener(_degisti);
    _degisti();
  }

  @override
  void dispose() {
    widget.controls.ogret.removeListener(_degisti);
    _dongu.dispose();
    super.dispose();
  }

  void _degisti() {
    if (widget.controls.ogret.value == null) {
      _dongu.stop();
    } else if (!_dongu.isAnimating) {
      _dongu.repeat();
    }
    if (mounted) setState(() {});
  }

  /// Oyuncu gösterilen hareketi şu an yapıyor mu.
  bool _yapiyor(String el) {
    final t = widget.controls.touch;
    return switch (el) {
      'sag' => t.right,
      'yukari' => t.up,
      'comel' => t.down,
      'comelSag' || 'yuvarlan' => t.down && t.right,
      'zipla' => t.jump,
      'usulca' => t.sneak,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    final el = widget.controls.ogret.value;
    if (el == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _dongu,
        builder: (context, _) => _yapiyor(el)
            ? const SizedBox.shrink()
            : CustomPaint(
                size: Size.infinite,
                painter: _ElPainter(el, _dongu.value, widget.layout),
              ),
      ),
    );
  }
}

class _ElPainter extends CustomPainter {
  _ElPainter(this.el, this.t, this.layout);

  final String el;
  final double t;
  final TouchLayout layout;

  static const _ilik = Color(0xFFFFC98A);

  @override
  void paint(Canvas canvas, Size size) {
    final dugme = switch (el) {
      'bocek' => TouchButton.lure,
      'usulca' => TouchButton.sneak,
      'golge' => TouchButton.shadow,
      _ when Settings.touchGestures => null,
      'sag' => TouchButton.right,
      'yukari' => TouchButton.up,
      'comel' || 'comelSag' || 'yuvarlan' => TouchButton.down,
      'zipla' => TouchButton.jump,
      _ => null,
    };
    if (dugme != null) {
      _halka(canvas, layout.center(dugme), layout.diameter(dugme) / 2);
      if (el == 'comelSag' || el == 'yuvarlan') {
        _halka(
          canvas,
          layout.center(TouchButton.right),
          layout.diameter(TouchButton.right) / 2,
        );
      }
      return;
    }
    _hareket(canvas, size);
  }

  /// Düğmenin çevresinde yayılan iki halka ve sabit ılık bir çember.
  void _halka(Canvas canvas, Offset o, double r) {
    final nabiz = 0.5 + 0.5 * math.sin(t * math.pi * 4);
    canvas.drawCircle(
      o,
      r,
      Paint()..color = _ilik.withValues(alpha: 0.12 + 0.12 * nabiz),
    );
    canvas.drawCircle(
      o,
      r + 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _ilik.withValues(alpha: 0.9),
    );
    for (final kay in const [0.0, 0.5]) {
      final k = (t * 2 + kay) % 1;
      canvas.drawCircle(
        o,
        r + 22 * k,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _ilik.withValues(alpha: 0.7 * (1 - k)),
      );
    }
  }

  void _hareket(Canvas canvas, Size size) {
    // Sol elle oynamada yarılar yer değiştirir.
    final sagda = (el == 'zipla') != Settings.leftHanded;
    final x0 = sagda ? size.width / 2 : 0.0;
    final yari = Rect.fromLTWH(x0, 0, size.width / 2, size.height);
    // Dokunulacak yarının ortası hafifçe aydınlanır: ışık kenarlara varmadan
    // söner, ekranın ortasında kesik bir çizgi kalmaz.
    final isik = Offset(yari.center.dx, size.height * 0.74);
    final r = yari.width / 2;
    canvas.drawCircle(
      isik,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _ilik.withValues(alpha: 0.15),
            _ilik.withValues(alpha: 0.05),
            _ilik.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: isik, radius: r)),
    );
    final orta = Offset(yari.center.dx, size.height * 0.74);
    if (el == 'zipla') {
      // Dokun: parmak iner, halka yayılır.
      final bas = t < 0.35 ? t / 0.35 : (t < 0.5 ? 1.0 : 1 - (t - 0.5) / 0.5);
      if (t > 0.3) {
        final k = ((t - 0.3) / 0.6).clamp(0.0, 1.0);
        canvas.drawCircle(
          orta,
          14 + 42 * k,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = _ilik.withValues(alpha: 0.8 * (1 - k)),
        );
      }
      _parmak(canvas, orta + Offset(0, 16 * (1 - bas)), 0.55 + 0.45 * bas);
      return;
    }
    if (el == 'yuvarlan') {
      _yuvarlan(canvas, orta, math.min(80.0, size.height * 0.14));
      return;
    }
    // Sürükle: parmak basar, yöne kayar, orada bekler, söner.
    final yon = switch (el) {
      'yukari' => const Offset(0, -1),
      'comel' => const Offset(0, 1),
      'comelSag' => const Offset(0.8, 0.6),
      _ => const Offset(1, 0),
    };
    final boy = math.min(92.0, size.height * 0.16);
    final bas = orta - yon * (boy / 2);
    final yol = Curves.easeInOut.transform(((t - 0.12) / 0.4).clamp(0.0, 1.0));
    final a = t < 0.12
        ? t / 0.12
        : t > 0.85
        ? (1 - t) / 0.15
        : 1.0;
    final uc = bas + yon * (boy * yol);
    canvas.drawCircle(
      bas,
      24,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.35 * a),
    );
    // Gidilecek yön: soluk bir ok.
    final son = bas + yon * (boy + 30);
    final dik = Offset(-yon.dy, yon.dx);
    final ok = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _ilik.withValues(alpha: 0.75 * a);
    canvas.drawPath(
      Path()
        ..moveTo((son - yon * 11 + dik * 10).dx, (son - yon * 11 + dik * 10).dy)
        ..lineTo(son.dx, son.dy)
        ..lineTo(
          (son - yon * 11 - dik * 10).dx,
          (son - yon * 11 - dik * 10).dy,
        ),
      ok,
    );
    canvas.drawLine(
      bas,
      uc,
      Paint()
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = _ilik.withValues(alpha: 0.35 * a),
    );
    _parmak(canvas, uc, a);
  }

  /// Yuvarlanma: parmak önce sağa kayar (koşu), kaldırılmadan aşağı çekilir.
  void _yuvarlan(Canvas canvas, Offset orta, double boy) {
    final bas = orta - Offset(boy * 0.6, boy * 0.4);
    final kose = bas + Offset(boy, 0);
    final son = kose + Offset(0, boy);
    final a = t < 0.1
        ? t / 0.1
        : t > 0.88
        ? (1 - t) / 0.12
        : 1.0;
    final k1 = Curves.easeOut.transform(((t - 0.1) / 0.25).clamp(0.0, 1.0));
    final k2 = Curves.easeIn.transform(((t - 0.5) / 0.18).clamp(0.0, 1.0));
    final uc = k2 > 0
        ? Offset.lerp(kose, son, k2)!
        : Offset.lerp(bas, kose, k1)!;
    canvas.drawCircle(
      bas,
      24,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.35 * a),
    );
    final iz = Path()
      ..moveTo(bas.dx, bas.dy)
      ..lineTo(k2 > 0 ? kose.dx : uc.dx, bas.dy);
    if (k2 > 0) iz.lineTo(uc.dx, uc.dy);
    canvas.drawPath(
      iz,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = _ilik.withValues(alpha: 0.35 * a),
    );
    // Aşağı ok: işin püf noktası burası.
    final uc2 = son + const Offset(0, 34);
    canvas.drawPath(
      Path()
        ..moveTo(uc2.dx - 11, uc2.dy - 12)
        ..lineTo(uc2.dx, uc2.dy)
        ..lineTo(uc2.dx + 11, uc2.dy - 12),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = _ilik.withValues(alpha: 0.85 * a),
    );
    _parmak(canvas, uc, a);
  }

  /// Parmak ucu ve el (Material'ın dokunan eli).
  void _parmak(Canvas canvas, Offset uc, double a) {
    canvas.drawCircle(
      uc,
      13,
      Paint()..color = _ilik.withValues(alpha: 0.5 * a),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.touch_app.codePoint),
        style: TextStyle(
          fontFamily: Icons.touch_app.fontFamily,
          fontSize: 46,
          color: const Color(0xFFFFF1DA).withValues(alpha: 0.95 * a),
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: 0.7 * a),
              blurRadius: 6,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Simgede parmak ucu üstte, ortanın biraz solunda.
    tp.paint(canvas, uc - const Offset(19, 14));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_ElPainter old) =>
      old.t != t || old.el != el || old.layout.size != layout.size;
}
