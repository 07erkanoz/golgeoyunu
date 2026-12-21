import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';

import '../game/strings.dart';
import '../settings.dart';
import 'touch_layout.dart';

/// Düğmeleri sürükleyip yerleştirme ekranı: oyun arkada durur, düğmeler
/// oyundaki yerlerinde görünür. Bırakınca kaydedilir; başka bir düğmenin
/// ya da köşe simgesinin üstüne bırakılırsa eski yerine döner.
class TouchLayoutEditor extends StatefulWidget {
  const TouchLayoutEditor({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<TouchLayoutEditor> createState() => _TouchLayoutEditorState();
}

class _TouchLayoutEditorState extends State<TouchLayoutEditor> {
  static const _text = Color(0xFFEBDDCB);
  static const _accent = Color(0xFFE0A15F);
  static const _bad = Color(0xFFD8503A);

  TouchButton? _held;
  Offset _at = Offset.zero;

  void _drop(TouchLayout layout) {
    final b = _held;
    if (b == null) return;
    final at = layout.clamp(b, _at);
    if (layout.free(b, at)) {
      layout.place(b, at);
      Settings.save();
    }
    setState(() => _held = null);
  }

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xB8070403),
    child: LayoutBuilder(
      builder: (context, box) {
        final layout = TouchLayout.of(context, box.biggest);
        return Stack(
          children: [
            // Yeri değişmeyen köşe simgeleri.
            for (final (i, z) in layout.fixed.indexed)
              Positioned.fromRect(
                rect: z,
                child: Icon(
                  const [
                    Icons.settings_outlined,
                    Icons.info_outline,
                    Icons.lightbulb_outline,
                  ][i],
                  color: Colors.white.withValues(alpha: 0.22),
                ),
              ),
            Center(child: _panel(layout)),
            for (final b in TouchLayout.buttons)
              if (b != _held) _button(layout, b),
            // Sürüklenen düğme en üstte.
            if (_held case final b?) _button(layout, b),
          ],
        );
      },
    ),
  );

  Widget _panel(TouchLayout layout) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: layout.size.width * 0.5),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            S.of('touchLayoutHelp'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _text, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 6),
          Text(
            S.of(layout.wide ? 'touchLayoutWide' : 'touchLayoutPhone'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _text.withValues(alpha: 0.6),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                S.of('touchScale'),
                style: const TextStyle(color: _text, fontSize: 13),
              ),
              Flexible(
                child: Slider(
                  value: Settings.touchScale.clamp(0.75, 1.4),
                  min: 0.75,
                  max: 1.4,
                  activeColor: _accent,
                  inactiveColor: const Color(0x33E0A15F),
                  onChanged: (v) => setState(() => Settings.touchScale = v),
                  onChangeEnd: (_) => Settings.save(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton(
                onPressed: layout.customized || Settings.touchScale != 1
                    ? () {
                        layout.reset();
                        Settings.touchScale = 1;
                        Settings.save();
                        setState(() {});
                      }
                    : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _text,
                  side: const BorderSide(color: Color(0x55EBDDCB)),
                ),
                child: Text(S.of('touchLayoutReset')),
              ),
              FilledButton(
                onPressed: widget.onDone,
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: const Color(0xFF140C09),
                ),
                child: Text(S.of('touchLayoutDone')),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _button(TouchLayout layout, TouchButton b) {
    final held = b == _held;
    final d = layout.diameter(b);
    final at = held ? layout.clamp(b, _at) : layout.center(b);
    final color = !held
        ? _text
        : layout.free(b, at)
        ? _accent
        : _bad;
    return Positioned(
      key: ValueKey(b),
      left: at.dx - d / 2,
      top: at.dy - d / 2,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Düğme parmağın altında kalır (sürükleme eşiği kadar geri kalmaz).
        dragStartBehavior: DragStartBehavior.down,
        onPanStart: (_) => setState(() {
          // İkinci parmak sürükleneni değiştirmez.
          if (_held != null) return;
          _at = layout.center(b);
          _held = b;
        }),
        onPanUpdate: (e) {
          if (_held == b) setState(() => _at += e.delta);
        },
        onPanEnd: (_) {
          if (_held == b) _drop(layout);
        },
        onPanCancel: () {
          if (_held == b) setState(() => _held = null);
        },
        child: Container(
          width: d,
          height: d,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: held ? 0.3 : 0.12),
            border: Border.all(
              color: color.withValues(alpha: 0.85),
              width: held ? 2.5 : 1.5,
            ),
          ),
          child: Icon(b.icon, size: d * 0.46, color: color),
        ),
      ),
    );
  }
}
