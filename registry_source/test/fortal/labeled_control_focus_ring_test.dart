import 'dart:typed_data';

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

    group('first in an overflowing, unpadded list at $at', () {
      for (final (name, alignment) in [
        ('centered', Alignment.center),
        ('start-aligned', AlignmentDirectional.centerStart),
      ]) {
        testWidgets('a $name checkbox group item keeps its whole ring', (
          tester,
        ) async {
          final focus = FocusNode();
          addTearDown(focus.dispose);
          await _pump(
            tester,
            textScale: textScale,
            _OverflowingList(
              first: Align(
                alignment: alignment,
                child: RemixCheckboxGroup<String>(
                  values: const {},
                  onChanged: (_) {},
                  semanticLabel: 'Interests',
                  child: FortalCheckboxGroupItem(
                    value: 'Design',
                    label: 'Design',
                    focusNode: focus,
                  ),
                ),
              ),
            ),
          );
          final control = find.byType(FortalCheckboxGroupItem<String>);
          final atRest = _controlRect(tester, control);
          final mounted = _controlState(tester, control);

          focus.requestFocus();
          await tester.pumpAndSettle();

          expect(_controlRect(tester, control), atRest);
          expect(
            _controlState(tester, control),
            same(mounted),
            reason: 'focus rebuilt the control under a new parent',
          );
          _expectRingAroundControl(
            tester,
            await _ringBounds(tester),
            control: control,
            label: find.text('Design'),
          );
        });
      }

      testWidgets('a start-aligned radio keeps its whole ring', (tester) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await _pump(
          tester,
          textScale: textScale,
          _OverflowingList(
            first: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RemixRadioGroup<String>(
                groupValue: 'email',
                onChanged: (_) {},
                child: FortalRadio<String>(
                  value: 'sms',
                  label: 'Text message',
                  description: 'Standard rates apply',
                  focusNode: focus,
                ),
              ),
            ),
          ),
        );
        final control = find.byType(FortalRadio<String>);
        final atRest = _controlRect(tester, control);
        final mounted = _controlState(tester, control);

        focus.requestFocus();
        await tester.pumpAndSettle();

        expect(_controlRect(tester, control), atRest);
        expect(
          _controlState(tester, control),
          same(mounted),
          reason: 'focus rebuilt the control under a new parent',
        );
        _expectRingAroundControl(
          tester,
          await _ringBounds(tester),
          control: control,
          label: find.text('Text message'),
        );
      });
    });

    group("a caller's focus ring modifier at $at", () {
      for (final visible in [true, false]) {
        final ring = fortalFocusRingModifier(
          radius: const Radius.circular(6),
          visible: visible,
        );
        final outcome = visible
            ? 'paints alone, around the row'
            : 'hides every ring';

        testWidgets('${visible ? 'visible' : 'hidden'} on a checkbox group '
            'item $outcome', (tester) async {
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
                focusNode: focus,
                style: CheckboxStyler().onFocusVisible(
                  CheckboxStyler().wrap(ring),
                ),
              ),
            ),
          );

          focus.requestFocus();
          await tester.pumpAndSettle();

          await _expectCallerRingAlone(
            tester,
            control: find.byType(FortalCheckboxGroupItem<String>),
            label: find.text('Design'),
            visible: visible,
          );
        });

        testWidgets('${visible ? 'visible' : 'hidden'} on a radio $outcome', (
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
                focusNode: focus,
                style: RadioStyler().onFocusVisible(RadioStyler().wrap(ring)),
              ),
            ),
          );

          focus.requestFocus();
          await tester.pumpAndSettle();

          await _expectCallerRingAlone(
            tester,
            control: find.byType(FortalRadio<String>),
            label: find.text('Text message'),
            visible: visible,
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

/// A list with no padding whose [first] child touches the top and both sides
/// of the viewport, and whose content overflows it.
class _OverflowingList extends StatelessWidget {
  const _OverflowingList({required this.first});

  final Widget first;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    height: 160,
    child: ListView(
      padding: EdgeInsets.zero,
      children: [first, const SizedBox(height: 400)],
    ),
  );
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

/// The pixels of [_boundary] at least half covered by [_ringInk].
class _Ink {
  const _Ink(this._bytes, this._width, this._origin);

  final ByteData _bytes;
  final int _width;
  final Offset _origin;

  bool _inked(int pixel) {
    final (r, g, b) = (
      _bytes.getUint8(pixel * 4),
      _bytes.getUint8(pixel * 4 + 1),
      _bytes.getUint8(pixel * 4 + 2),
    );
    return r >= 200 && b >= 200 && g <= 127;
  }

  /// Whether the pixel under the global [point] is ring.
  bool at(Offset point) {
    final local = point - _origin;
    return _inked(local.dy.floor() * _width + local.dx.floor());
  }

  /// The global rect of the ring pixels, or null when there are none.
  Rect? get bounds {
    int? left, top, right, bottom;
    for (var pixel = 0; pixel < _bytes.lengthInBytes ~/ 4; pixel++) {
      if (!_inked(pixel)) continue;
      final x = pixel % _width;
      final y = pixel ~/ _width;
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
    ).shift(_origin);
  }
}

Future<_Ink> _ink(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final (bytes, width) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final data = await image.toByteData();
      return (data!, image.width);
    } finally {
      image.dispose();
    }
  }))!;

  return _Ink(bytes, width, tester.getTopLeft(find.byKey(_boundary)));
}

Future<Rect?> _ringBounds(WidgetTester tester) async =>
    (await _ink(tester)).bounds;

/// The square or circle of [control]. The row is a box too; the control is
/// the one inside it.
Finder _controlBox(Finder control) => find
    .descendant(
      of: control,
      // ignore: invalid_use_of_internal_member
      matching: find.byType(RemixBoxAdapter),
    )
    .last;

Rect _controlRect(WidgetTester tester, Finder control) =>
    tester.getRect(_controlBox(control));

State _controlState(WidgetTester tester, Finder control) =>
    tester.state(_controlBox(control));

/// Whether the default ring is painted between the square or circle of
/// [control] and its label, where no ring around the row passes.
bool _ringsControl(WidgetTester tester, _Ink ink, Finder control) {
  final outline = fortalFocusOutline().resolve(tester.element(control));
  final square = _controlRect(tester, control);

  return ink.at(
    square.centerRight +
        Offset(outline.outlineOffset + outline.outline.width / 2, 0),
  );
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
  final square = _controlRect(tester, control);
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

/// A [visible] caller ring encloses the row and the default ring around the
/// square or circle is not painted; a hidden one leaves no ring at all.
Future<void> _expectCallerRingAlone(
  WidgetTester tester, {
  required Finder control,
  required Finder label,
  required bool visible,
}) async {
  final ink = await _ink(tester);

  expect(
    _ringsControl(tester, ink, control),
    isFalse,
    reason: 'the default ring is painted beside the caller\'s',
  );
  if (!visible) {
    expect(ink.bounds, isNull);
    return;
  }
  final row = _controlRect(
    tester,
    control,
  ).expandToInclude(tester.getRect(label));
  final ring = ink.bounds;
  expect(ring, isNotNull, reason: 'focused');
  expect(
    ring!.expandToInclude(row),
    ring,
    reason: 'ring $ring leaves row $row',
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
