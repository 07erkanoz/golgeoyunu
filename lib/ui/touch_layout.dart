import 'package:flutter/material.dart';

import '../game/strings.dart';
import '../settings.dart';

/// Ekrandaki dokunmatik düğmeler. Hareket modunda yalnız son üçü görünür
/// (yürüme ve zıplama ekranın iki yarısıdır).
enum TouchButton {
  left(Icons.chevron_left_rounded),
  right(Icons.chevron_right_rounded),
  jump(Icons.arrow_upward_rounded),
  up(Icons.keyboard_double_arrow_up_rounded),
  down(Icons.keyboard_double_arrow_down_rounded),
  sneak(Icons.do_not_step),
  lure(Icons.auto_awesome),
  shadow(Icons.accessibility_new);

  const TouchButton(this.icon);
  final IconData icon;

  String? get label => switch (this) {
    left || right => null,
    jump => S.en ? 'jump' : 'zıpla',
    up => S.en ? 'climb' : 'tırman',
    down => S.en ? 'crouch' : 'çömel',
    sneak => S.en ? 'tiptoe' : 'parmak ucu',
    lure => S.en ? 'firefly' : 'ateşböceği',
    shadow => S.en ? 'shadow' : 'gölge',
  };
}

/// Düğmelerin yeri ve boyutu: oyuncunun sürükleyip bıraktığı yer
/// ([Settings.touchPlaces]), yoksa ekrana göre varsayılan.
///
/// Oyuncunun seçtiği yer en yakın iki kenara uzaklık olarak saklanır ve
/// telefon ile geniş ekran (tablet, açılmış katlanır telefon) için ayrıdır:
/// katlanır telefon açılıp kapanınca her ekran kendi yerleşimini bulur.
class TouchLayout {
  TouchLayout(this.size, this.padding);

  factory TouchLayout.of(BuildContext context, Size size) =>
      TouchLayout(size, MediaQuery.paddingOf(context));

  final Size size;

  /// Çentik ve sistem çubuklarının payı.
  final EdgeInsets padding;

  static const _gestureButtons = [
    TouchButton.sneak,
    TouchButton.lure,
    TouchButton.shadow,
  ];

  /// Geçerli moddaki düğmeler.
  static List<TouchButton> get buttons =>
      Settings.touchGestures ? _gestureButtons : TouchButton.values;

  /// Tablet, iPad, açılmış katlanır telefon: köşelere başparmak yetişmez.
  bool get wide =>
      size.shortestSide >= 560 ||
      (size.shortestSide >= 480 && size.longestSide < size.shortestSide * 1.5);

  String get _group =>
      '${wide ? 'wide' : 'phone'}.${Settings.touchGestures ? 'g' : 'b'}';

  String keyOf(TouchButton b) => '$_group.${b.name}';

  /// Bu ekranda ve bu modda oyuncunun taşıdığı düğme var mı.
  bool get customized =>
      Settings.touchPlaces.keys.any((k) => k.startsWith('$_group.'));

  void reset() =>
      Settings.touchPlaces.removeWhere((k, _) => k.startsWith('$_group.'));

  double diameter(TouchButton b) {
    final k = Settings.touchScale;
    if (Settings.touchGestures) return (wide ? 56 : 44) * k;
    return k *
        switch (b) {
          TouchButton.left || TouchButton.right => 84,
          TouchButton.jump => 96,
          TouchButton.sneak => 52,
          _ => 56,
        };
  }

  double _mirror(double x) => Settings.leftHanded ? size.width - x : x;

  Offset center(TouchButton b) {
    final p = Settings.touchPlaces[keyOf(b)];
    if (p == null) return clamp(b, _default(b));
    return clamp(
      b,
      Offset(
        _mirror(p.fromRight ? size.width - p.x : p.x),
        p.fromBottom ? size.height - p.y : p.y,
      ),
    );
  }

  void place(TouchButton b, Offset at) {
    // Sağ elle oynanır gibi saklanır; sol elle oynamada yerleşim aynalanır.
    final x = _mirror(at.dx);
    final right = x > size.width / 2, bottom = at.dy > size.height / 2;
    Settings.touchPlaces[keyOf(b)] = TouchPlace(
      fromRight: right,
      x: right ? size.width - x : x,
      fromBottom: bottom,
      y: bottom ? size.height - at.dy : at.dy,
    );
  }

  /// Düğme ekranın (ve çentiğin) dışına taşmaz.
  Offset clamp(TouchButton b, Offset at) {
    final r = diameter(b) / 2 + 6;
    double fit(double v, double lo, double hi) =>
        hi < lo ? (lo + hi) / 2 : v.clamp(lo, hi);
    return Offset(
      fit(at.dx, padding.left + r, size.width - padding.right - r),
      fit(at.dy, padding.top + r, size.height - padding.bottom - r),
    );
  }

  /// Yeri değişmeyen köşe simgeleri: ayarlar, "i" ve ipucu.
  List<Rect> get fixed => [
    for (final right in const [8.0, 116.0, 164.0])
      Rect.fromLTWH(
        size.width - padding.right - right - 48,
        padding.top + 8,
        48,
        48,
      ),
  ];

  /// [b] buraya konabilir mi: başka bir düğmenin ya da köşe simgesinin
  /// üstüne binmez.
  bool free(TouchButton b, Offset at) {
    final r = diameter(b) / 2;
    for (final o in buttons) {
      if (o == b) continue;
      if ((center(o) - at).distance < r + diameter(o) / 2 + 2) return false;
    }
    for (final z in fixed) {
      final near = Offset(
        at.dx.clamp(z.left, z.right),
        at.dy.clamp(z.top, z.bottom),
      );
      if ((near - at).distance < r) return false;
    }
    return true;
  }

  Offset _default(TouchButton b) {
    final k = Settings.touchScale;
    final r = diameter(b) / 2;
    final w = size.width - padding.right, h = size.height - padding.bottom;
    if (Settings.touchGestures) {
      if (wide) {
        // Başparmağın yanında, kenara yakın: zıplama ve yürüme parmağının
        // durduğu yerin hemen üstünde.
        final right = w - 14 - r, left = padding.left + 14 + r;
        final base = h - 230;
        return switch (b) {
          TouchButton.sneak => Offset(_side(left), base),
          TouchButton.lure => Offset(_side(right), base),
          _ => Offset(_side(right), base - 2 * r - 20),
        };
      }
      return switch (b) {
        TouchButton.sneak => Offset(
          padding.left + 18 + r,
          padding.top + 62 + r,
        ),
        TouchButton.lure => Offset(w - 64 - r, padding.top + 10 + r),
        _ => Offset(w - 64 - r, padding.top + 62 + r),
      };
    }
    // Düğme modu: solda yönler, sağda eylemler.
    final l = padding.left + 22, rt = w - 22, bt = h - 18;
    // Yazılı düğmelerin yazısı dairenin altındadır.
    const label = 17.0;
    return switch (b) {
      TouchButton.left => Offset(_side(l + r), bt - r),
      TouchButton.right => Offset(_side(l + 100 * k + r), bt - r),
      TouchButton.sneak => Offset(
        _side(l + 4 * k + r),
        bt - 104 * k - label - r,
      ),
      TouchButton.jump => Offset(_side(rt - r), bt - label - r),
      TouchButton.up => Offset(
        _side(rt - 22 * k - r),
        bt - 118 * k - label - r,
      ),
      TouchButton.down => Offset(
        _side(rt - 112 * k - r),
        bt - 8 * k - label - r,
      ),
      TouchButton.lure => Offset(
        _side(rt - 112 * k - r),
        bt - 100 * k - label - r,
      ),
      TouchButton.shadow => Offset(
        _side(rt - 112 * k - r),
        bt - 192 * k - label - r,
      ),
    };
  }

  /// Sol elle oynamada yanlar yer değiştirir.
  double _side(double x) => _mirror(x);
}
