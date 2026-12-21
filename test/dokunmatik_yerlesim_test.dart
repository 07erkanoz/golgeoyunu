// Dokunmatik düğmelerin yeri: varsayılanlar her ekranda sığar ve üst üste
// binmez; oyuncu sürükleyip yerini değiştirir, yer kaydedilir ve katlanır
// telefonun iki ekranı için ayrı tutulur.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golge/game/golge_game.dart';
import 'package:golge/game/strings.dart';
import 'package:golge/settings.dart';
import 'package:golge/ui/settings_panel.dart';
import 'package:golge/ui/touch_controls.dart';
import 'package:golge/ui/touch_layout.dart';
import 'package:golge/ui/touch_layout_editor.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _phone = Size(800, 360);
const _fold = Size(760, 686);
const _ipad = Size(1180, 820);

void _reset() {
  S.lang = Lang.tr;
  Settings.debugReopen();
  SharedPreferences.setMockInitialValues({});
  Settings.touchPlaces.clear();
  Settings.touchScale = 1;
  Settings.touchGestures = true;
  Settings.leftHanded = false;
}

Future<void> _show(WidgetTester t, Size size, Widget child) async {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(home: child));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(_reset);
  tearDown(_reset);

  test('varsayılanlar sığar ve üst üste binmez', () {
    for (final size in const [_phone, _fold, _ipad, Size(640, 340)]) {
      for (final gestures in const [true, false]) {
        for (final left in const [true, false]) {
          Settings.touchGestures = gestures;
          Settings.leftHanded = left;
          final l = TouchLayout(size, const EdgeInsets.only(left: 30));
          for (final b in TouchLayout.buttons) {
            final at = l.center(b), r = l.diameter(b) / 2;
            final why = '$size hareket=$gestures sol=$left $b $at';
            expect(at.dx - r, greaterThanOrEqualTo(30), reason: why);
            expect(at.dx + r, lessThanOrEqualTo(size.width), reason: why);
            expect(at.dy - r, greaterThanOrEqualTo(0), reason: why);
            expect(at.dy + r, lessThanOrEqualTo(size.height), reason: why);
            expect(l.free(b, at), isTrue, reason: why);
          }
        }
      }
    }
  });

  test('telefonda köşede, geniş ekranda başparmağın yanında', () {
    final phone = TouchLayout(_phone, EdgeInsets.zero);
    expect(phone.wide, isFalse);
    expect(phone.center(TouchButton.lure), const Offset(714, 32));
    expect(phone.center(TouchButton.shadow), const Offset(714, 84));
    for (final size in const [_fold, _ipad]) {
      final l = TouchLayout(size, EdgeInsets.zero);
      expect(l.wide, isTrue);
      for (final b in const [TouchButton.lure, TouchButton.shadow]) {
        expect(l.center(b).dy, greaterThan(size.height * 0.5));
        expect(l.center(b).dx, greaterThan(size.width - 60));
      }
    }
  });

  testWidgets('sürüklenen düğme kaydedilir, oyunda orada çalışır', (t) async {
    await _show(t, _fold, TouchLayoutEditor(onDone: () {}));
    final before = TouchLayout(_fold, EdgeInsets.zero).center(TouchButton.lure);
    const to = Offset(600, 560);
    await t.dragFrom(before, to - before);
    await t.pump();
    expect(
      (TouchLayout(_fold, EdgeInsets.zero).center(TouchButton.lure) - to)
          .distance,
      lessThan(1),
    );
    // Yeniden açılışta yerinde; telefon ekranının yerleşimi değişmedi.
    await t.runAsync(() async {
      await Settings.save();
      Settings.touchPlaces.clear();
      await Settings.load();
    });
    expect(
      (TouchLayout(_fold, EdgeInsets.zero).center(TouchButton.lure) - to)
          .distance,
      lessThan(1),
    );
    expect(
      TouchLayout(_phone, EdgeInsets.zero).center(TouchButton.lure),
      const Offset(714, 32),
    );
    // Oyunda: yeni yere dokunmak ateşböceği salar, zıplatmaz.
    final controls = Controls();
    await _show(t, _fold, TouchControls(controls: controls));
    final g = await t.startGesture(to);
    await t.pump(const Duration(milliseconds: 200));
    expect(controls.touch.jump, isFalse);
    expect(controls.takeLure(), isTrue);
    await g.up();
    // Eski yeri artık zıplama alanı.
    final g2 = await t.startGesture(before);
    await t.pump();
    expect(controls.touch.jump, isTrue);
    await g2.up();
    await t.pumpAndSettle();
  });

  testWidgets('dolu yere bırakılan düğme eski yerine döner', (t) async {
    await _show(t, _fold, TouchLayoutEditor(onDone: () {}));
    final l = TouchLayout(_fold, EdgeInsets.zero);
    final lure = l.center(TouchButton.lure), sh = l.center(TouchButton.shadow);
    await t.dragFrom(lure, sh - lure);
    await t.pump();
    expect(l.center(TouchButton.lure), lure);
    // Ayarlar simgesinin üstüne de konmaz.
    await t.dragFrom(lure, l.fixed.first.center - lure);
    await t.pump();
    expect(l.center(TouchButton.lure), lure);
    expect(l.customized, isFalse);
  });

  test('sol elle oynamada yerleşim aynalanır', () {
    final l = TouchLayout(_fold, EdgeInsets.zero);
    l.place(TouchButton.lure, const Offset(700, 500));
    Settings.leftHanded = true;
    expect(l.center(TouchButton.lure), const Offset(60, 500));
  });

  test('bozuk yerleşim kaydı oyunu bozmaz', () async {
    SharedPreferences.setMockInitialValues({
      'touch_places': '{"wide.g.lure":[1,2],"wide.g.shadow":[true,60,true,90]}',
    });
    Settings.debugReopen();
    await Settings.load();
    expect(Settings.touchPlaces.keys, ['wide.g.shadow']);
  });

  testWidgets('ayarlardan açılır, varsayılana döner ve kapanır', (t) async {
    final game = GolgeGame();
    await _show(
      t,
      _fold,
      SettingsPanel(
        game: game,
        canFullscreen: false,
        onFullscreen: (_) {},
        onLanguage: () {},
        canTouch: true,
      ),
    );
    await t.tap(find.text('Kontroller'));
    await t.pumpAndSettle();
    await t.tap(find.text('Yerlerini ayarla'));
    await t.pumpAndSettle();
    expect(find.byType(TouchLayoutEditor), findsOneWidget);
    final l = TouchLayout(_fold, EdgeInsets.zero);
    final before = l.center(TouchButton.shadow);
    await t.dragFrom(before, const Offset(-200, 40));
    await t.pump();
    expect(l.customized, isTrue);
    await t.tap(find.text('Varsayılana dön'));
    await t.pump();
    expect(l.center(TouchButton.shadow), before);
    await t.tap(find.text('Bitti'));
    await t.pumpAndSettle();
    expect(find.byType(TouchLayoutEditor), findsNothing);
  });
}
