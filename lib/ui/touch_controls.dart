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
