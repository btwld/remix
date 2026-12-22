import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/pixels.dart';
import '../helpers/test_helpers.dart';

const _items = [RemixMenuItem(value: 'copy', label: 'Copy')];
const _target = Key('target');

/// The focus ring is 2px wide and starts 2px outside the box it surrounds.
const _inRing = 3.0;
const _inGap = 1.0;

/// 2px out on both axes is 2.8px from a corner. A square ring covers that
/// point and a ring that turns on a radius does not.
const _inSquareCorner = 2.0;

Future<void> _pump(WidgetTester tester, GlobalKey boundary, Widget subject) =>
    tester.pumpRemixApp(
      RepaintBoundary(
        key: boundary,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Padding(padding: const EdgeInsets.all(24), child: subject),
        ),
      ),
    );

/// The pixel [outside] the middle of each edge of the target.
Future<List<Color>> _edges(
  WidgetTester tester,
  GlobalKey boundary,
  double outside,
) => _sample(
  tester,
  boundary,
  (box) => [box.topCenter, box.bottomCenter, box.centerLeft, box.centerRight],
  outside,
);

/// The pixel [outside] each corner of the target's bounding box.
Future<List<Color>> _corners(
  WidgetTester tester,
  GlobalKey boundary,
  double outside,
) => _sample(
  tester,
  boundary,
  (box) => [box.topLeft, box.topRight, box.bottomLeft, box.bottomRight],
  outside,
);

Future<List<Color>> _sample(
  WidgetTester tester,
  GlobalKey boundary,
  List<Offset> Function(Rect box) points,
  double outside,
) async {
  final pixels = await capturePixels(tester, boundary);
  final origin = tester.getTopLeft(find.byKey(boundary));
  final box = tester.getRect(find.byKey(_target)).inflate(outside);
  return [
    for (final logical in points(box))
      pixels.at(
        ((logical.dx - origin.dx) * pixelScale).round(),
        ((logical.dy - origin.dy) * pixelScale).round(),
      ),
  ];
}

Color _ringColor(WidgetTester tester) =>
    MixScope.tokenOf(FortalTokens.focus8, tester.element(find.byKey(_target)));

void _expectRing(List<Color> actual, List<Color> idle, Color ring) {
  for (final (index, color) in actual.indexed) {
    expectNearColor(color, Color.alphaBlend(ring, idle[index]));
  }
}

Future<void> _useKeyboard(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
  await tester.pump();
}

void main() {
  testWidgets('keyboard focus draws a ring around the target', (tester) async {
    final boundary = GlobalKey();
    await _pump(
      tester,
      boundary,
      FortalContextMenu<String>(
        items: _items,
        child: const FortalCard(key: _target, child: Text('Q3 report.pdf')),
      ),
    );
    final idleRing = await _edges(tester, boundary, _inRing);
    final idleCorners = await _corners(tester, boundary, _inSquareCorner);
    final idleGap = await _edges(tester, boundary, _inGap);
    final rest = tester.getRect(find.byKey(_target));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    _expectRing(
      await _edges(tester, boundary, _inRing),
      idleRing,
      _ringColor(tester),
    );
    // The ring turns on a card's 20px corner.
    expect(await _corners(tester, boundary, _inSquareCorner), idleCorners);
    expect(await _edges(tester, boundary, _inGap), idleGap);
    expect(tester.getRect(find.byKey(_target)), rest);
  });

  testWidgets('targetRadius sets the corner the ring turns on', (tester) async {
    final boundary = GlobalKey();
    await _pump(
      tester,
      boundary,
      FortalContextMenu<String>(
        items: _items,
        targetRadius: Radius.zero,
        child: const SizedBox(key: _target, width: 120, height: 80),
      ),
    );
    final idle = await _corners(tester, boundary, _inSquareCorner);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    _expectRing(
      await _corners(tester, boundary, _inSquareCorner),
      idle,
      _ringColor(tester),
    );
  });

  testWidgets('cards inside one target hover one at a time', (tester) async {
    await _pump(
      tester,
      GlobalKey(),
      FortalContextMenu<String>(
        items: _items,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            FortalCard(child: Text('First')),
            FortalCard(child: Text('Second')),
          ],
        ),
      ),
    );
    final first = tester.getTopLeft(find.text('First'));
    final second = tester.getTopLeft(find.text('Second'));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('First')));
    await tester.pumpAndSettle();

    // A hovered surface card lifts 2px on a spring.
    expect(tester.getTopLeft(find.text('First')).dy, closeTo(first.dy - 2, .1));
    expect(tester.getTopLeft(find.text('Second')), second);
  });

  testWidgets('a focused button inside the target leaves the target ring off', (
    tester,
  ) async {
    final target = FocusNode();
    final button = FocusNode();
    addTearDown(target.dispose);
    addTearDown(button.dispose);
    final boundary = GlobalKey();
    await _pump(
      tester,
      boundary,
      FortalContextMenu<String>(
        focusNode: target,
        items: _items,
        child: Padding(
          key: _target,
          padding: const EdgeInsets.all(24),
          child: FortalButton(
            focusNode: button,
            label: 'Rename',
            onPressed: () {},
          ),
        ),
      ),
    );
    final idle = await _edges(tester, boundary, _inRing);
    await _useKeyboard(tester);

    target.requestFocus();
    await tester.pumpAndSettle();
    _expectRing(
      await _edges(tester, boundary, _inRing),
      idle,
      _ringColor(tester),
    );

    button.requestFocus();
    await tester.pumpAndSettle();
    expect(target.hasFocus, isTrue);
    expect(await _edges(tester, boundary, _inRing), idle);
  });

  testWidgets('focus a pointer returned to the target shows no ring until a '
      'key is pressed', (tester) async {
    final target = FocusNode();
    addTearDown(target.dispose);
    final boundary = GlobalKey();
    await _pump(
      tester,
      boundary,
      FortalContextMenu<String>(
        focusNode: target,
        items: _items,
        child: const FortalCard(key: _target, child: Text('Q3 report.pdf')),
      ),
    );
    final idle = await _edges(tester, boundary, _inRing);

    final mouse = await tester.startGesture(
      tester.getCenter(find.byKey(_target)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await mouse.removePointer();
    await tester.pumpAndSettle();

    expect(target.hasPrimaryFocus, isTrue);
    expect(await _edges(tester, boundary, _inRing), idle);

    await _useKeyboard(tester);
    _expectRing(
      await _edges(tester, boundary, _inRing),
      idle,
      _ringColor(tester),
    );
  });

  testWidgets('the ring follows the focus node in use', (tester) async {
    final caller = FocusNode();
    addTearDown(caller.dispose);
    final boundary = GlobalKey();
    Future<void> pump(FocusNode? node) => _pump(
      tester,
      boundary,
      FortalContextMenu<String>(
        focusNode: node,
        items: _items,
        child: const FortalCard(key: _target, child: Text('Q3 report.pdf')),
      ),
    );
    await pump(caller);
    final idle = await _edges(tester, boundary, _inRing);
    await _useKeyboard(tester);

    caller.requestFocus();
    await tester.pumpAndSettle();
    final ring = _ringColor(tester);
    _expectRing(await _edges(tester, boundary, _inRing), idle, ring);

    // Focus moves to the menu's own node when the caller withdraws theirs.
    await pump(null);
    await tester.pumpAndSettle();
    expect(caller.hasFocus, isFalse);
    _expectRing(await _edges(tester, boundary, _inRing), idle, ring);

    tester.binding.focusManager.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(await _edges(tester, boundary, _inRing), idle);
  });

  testWidgets('at rest the target paints and sits as it does without a menu', (
    tester,
  ) async {
    const card = FortalCard(key: _target, child: Text('Q3 report.pdf'));
    final boundary = GlobalKey();
    await _pump(tester, boundary, card);
    final bareRing = await _edges(tester, boundary, _inRing);
    final bareGap = await _edges(tester, boundary, _inGap);
    final bare = tester.getRect(find.byKey(_target));
    final bareExtent = tester.getSize(find.byKey(boundary));

    await _pump(
      tester,
      boundary,
      FortalContextMenu<String>(items: _items, child: card),
    );
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byKey(_target)), bare);
    expect(tester.getSize(find.byKey(boundary)), bareExtent);
    expect(await _edges(tester, boundary, _inRing), bareRing);
    expect(await _edges(tester, boundary, _inGap), bareGap);
  });

  group('a BoxSpec style inherited from an ancestor', () {
    const child = SizedBox(key: _target, width: 120, height: 80);

    Future<void> pumpTarget(
      WidgetTester tester, {
      BoxStyler? inherited,
      FocusNode? focusNode,
    }) {
      final menu = FortalContextMenu<String>(
        focusNode: focusNode,
        items: _items,
        child: child,
      );
      return _pump(
        tester,
        GlobalKey(),
        inherited == null
            ? menu
            : StyleProvider<BoxSpec>(style: inherited, child: menu),
      );
    }

    testWidgets('leaves the right click area the size of the target', (
      tester,
    ) async {
      await pumpTarget(tester, inherited: BoxStyler().padding(.all(8)));
      final target = tester.getRect(find.byKey(_target));
      expect(target.size, const Size(120, 80));

      Future<void> rightClick(Offset at) async {
        final mouse = await tester.startGesture(
          at,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await mouse.up();
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }

      await rightClick(target.centerLeft - const Offset(4, 0));
      expect(find.text('Copy'), findsNothing);

      await rightClick(target.centerLeft + const Offset(4, 0));
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('leaves the Shift+F10 menu where it opens without one', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);

      Future<Offset> openFromKeyboard(BoxStyler? inherited) async {
        await pumpTarget(tester, inherited: inherited, focusNode: focus);
        focus.requestFocus();
        await tester.pumpAndSettle();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
        await tester.pumpAndSettle();
        final fromTarget =
            tester.getTopLeft(find.text('Copy')) -
            tester.getRect(find.byKey(_target)).bottomLeft;
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Copy'), findsNothing);
        return fromTarget;
      }

      final plain = await openFromKeyboard(null);
      expect(await openFromKeyboard(BoxStyler().padding(.all(8))), plain);
    });

    testWidgets('with a hover rule leaves cards hovering one at a time', (
      tester,
    ) async {
      await _pump(
        tester,
        GlobalKey(),
        StyleProvider<BoxSpec>(
          style: BoxStyler().onHovered(
            BoxStyler().color(const Color(0xFFEEEEEE)),
          ),
          child: FortalContextMenu<String>(
            items: _items,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                FortalCard(child: Text('First')),
                FortalCard(child: Text('Second')),
              ],
            ),
          ),
        ),
      );
      final first = tester.getTopLeft(find.text('First'));
      final second = tester.getTopLeft(find.text('Second'));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('First')));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('First')).dy,
        closeTo(first.dy - 2, .1),
      );
      expect(tester.getTopLeft(find.text('Second')), second);
    });
  });
}
