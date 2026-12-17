import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
// `RemixBoxAdapter` is `@internal` to `remix`; it is the control square whose
// rect the ring is measured against.
// ignore: implementation_imports
import 'package:remix/src/rendering/remix_box_effects.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';

/// Where the keyboard focus ring lands on labeled checkboxes and radios,
/// measured from painted pixels.
void main() {
  late FocusHighlightStrategy previousStrategy;

  setUp(() {
    previousStrategy = FocusManager.instance.highlightStrategy;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });

  tearDown(() => FocusManager.instance.highlightStrategy = previousStrategy);

  for (final textScale in [1.0, 2.0]) {
    final at = '${(textScale * 100).round()}% text';

    group('labeled checkbox group item at $at', () {
      for (final size in FortalCheckboxSize.values) {
        testWidgets('rings the ${size.name} square, clear of the label', (
          tester,
        ) async {
          final focus = FocusNode();
          addTearDown(focus.dispose);
          await _pump(
            tester,
            textScale: textScale,
            RemixCheckboxGroup<String>(
              values: const {},
              onChanged: (_) {},
              semanticLabel: 'Interests',
              child: FortalCheckboxGroupItem(
                value: 'Design',
                label: 'Design',
                size: size,
                focusNode: focus,
              ),
            ),
          );
          expect(await _ringBounds(tester), isNull, reason: 'at rest');

          focus.requestFocus();
          await tester.pumpAndSettle();

          _expectRingAroundControl(
            tester,
            await _ringBounds(tester),
            control: find.byType(FortalCheckboxGroupItem<String>),
            label: find.text('Design'),
          );
        });
      }
    });

    group('labeled radio at $at', () {
      for (final variant in [
        FortalRadioVariant.surface,
        FortalRadioVariant.soft,
      ]) {
        testWidgets('rings the ${variant.name} circle, clear of the label', (
          tester,
        ) async {
          final focus = FocusNode();
          addTearDown(focus.dispose);
          await _pump(
            tester,
            textScale: textScale,
            RemixRadioGroup<String>(
              groupValue: 'email',
              onChanged: (_) {},
              child: FortalRadio<String>(
                value: 'sms',
                label: 'Text message',
                variant: variant,
                focusNode: focus,
              ),
            ),
          );
          expect(await _ringBounds(tester), isNull, reason: 'at rest');

          focus.requestFocus();
          await tester.pumpAndSettle();

          _expectRingAroundControl(
            tester,
            await _ringBounds(tester),
            control: find.byType(FortalRadio<String>),
            label: find.text('Text message'),
          );
        });
      }
    });

    testWidgets('an unlabeled checkbox keeps the ring on its 48px target '
        'at $at', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        textScale: textScale,
        FortalCheckbox(selected: false, onChanged: (_) {}, focusNode: focus),
      );
      expect(await _ringBounds(tester), isNull, reason: 'at rest');

      focus.requestFocus();
      await tester.pumpAndSettle();

      final target = tester.getRect(find.byType(FortalCheckbox));
      expect(target.size, const Size.square(48));
      _expectRectNear(await _ringBounds(tester), target);
    });
  }
}

/// A focus colour no Fortal control paints otherwise, so its pixels are the
/// ring alone.
const _ringInk = Color(0xFFFF00FF);

final _boundary = GlobalKey();

/// Pumps [child] on white with room around it for a ring that reaches
/// outside its bounds.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required double textScale,
}) => tester.pumpRemixApp(
  MixScope.inherit(
    colors: {FortalTokens.focus8: _ringInk},
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: RepaintBoundary(
          key: _boundary,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    ),
  ),
);

/// The global rect of the pixels at least half covered by [_ringInk], or
/// null when none are.
Future<Rect?> _ringBounds(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final (bytes, width) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    return (data!, image.width);
  }))!;

  int? left, top, right, bottom;
  for (var i = 0; i < bytes.lengthInBytes; i += 4) {
    final (r, g, b) = (
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
    if (r < 200 || b < 200 || g > 127) continue;
    final x = (i ~/ 4) % width;
    final y = (i ~/ 4) ~/ width;
    left = left == null || x < left ? x : left;
    right = right == null || x > right ? x : right;
    top ??= y;
    bottom = y;
  }
  if (left == null) return null;

  return Rect.fromLTRB(
    left.toDouble(),
    top!.toDouble(),
    right! + 1.0,
    bottom! + 1.0,
  ).shift(tester.getTopLeft(find.byKey(_boundary)));
}

/// The ring sits `offset + width` outside the control's square or circle and
/// never reaches the label.
void _expectRingAroundControl(
  WidgetTester tester,
  Rect? ring, {
  required Finder control,
  required Finder label,
}) {
  final outline = fortalFocusOutline().resolve(tester.element(control));
  final square = tester.getRect(
    find.descendant(
      of: control,
      // ignore: invalid_use_of_internal_member
      matching: find.byType(RemixBoxAdapter),
    ),
  );
  final labelRect = tester.getRect(label);

  expect(ring, isNotNull, reason: 'focused');
  expect(
    ring!.overlaps(labelRect),
    isFalse,
    reason: 'ring $ring crosses label $labelRect',
  );
  _expectRectNear(
    ring,
    square.inflate(outline.outlineOffset + outline.outline.width),
  );
}

/// Each edge within a pixel, the antialiasing of a ring on a fractional
/// coordinate.
void _expectRectNear(Rect? actual, Rect expected) {
  expect(actual, isNotNull);
  for (final (edge, a, e) in [
    ('left', actual!.left, expected.left),
    ('top', actual.top, expected.top),
    ('right', actual.right, expected.right),
    ('bottom', actual.bottom, expected.bottom),
  ]) {
    expect(a, closeTo(e, 1), reason: '$edge of $actual, expected $expected');
  }
}
