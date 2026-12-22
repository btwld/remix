import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/contrast.dart';
import '../helpers/pixels.dart';
import '../helpers/test_helpers.dart';

typedef _Group = FortalButtonGroup<String>;

Finder get _chevron => find.byIcon(RemixIcons.chevronDown);
Finder _segment(String label) => find.widgetWithText(RemixButton, label);

Finder get _highlight => find.byWidgetPredicate(
  (widget) => widget is AnimatedOpacity && widget.child is Padding,
);
Finder get _dividerBox =>
    find.descendant(of: _dividers, matching: find.byType(ColoredBox)).first;
Finder get _dividers => find.byWidgetPredicate(
  (widget) => widget is AnimatedOpacity && widget.child is ColoredBox,
);

Widget _group({
  FortalButtonGroupVariant variant = .outline,
  FortalButtonGroupSize size = .size2,
  bool enabled = true,
  bool menu = true,
  List<FortalButtonGroupItem>? items,
  void Function(String)? onPressed,
  ValueChanged<String>? onMenuSelected,
}) => Center(
  child: _Group(
    variant: variant,
    size: size,
    enabled: enabled,
    items:
        items ??
        [
          for (final label in ['Merge', 'Rebase', 'Squash'])
            FortalButtonGroupItem(
              label: label,
              onPressed: () => onPressed?.call(label),
            ),
        ],
    menuItems: menu
        ? const [
            RemixMenuItem(value: 'draft', label: 'Draft'),
            RemixMenuItem(value: 'close', label: 'Close'),
          ]
        : const [],
    onMenuSelected: onMenuSelected,
  ),
);

Widget _scaled(double scale, Widget child) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: child,
);

RenderParagraph _label(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

/// The width of [text]'s segment when nothing bounds it: the label between
/// its 14px sides.
double _natural(WidgetTester tester, String text) =>
    _label(tester, text).getMaxIntrinsicWidth(double.infinity) + 28;

/// The render object that clips and scrolls a group too narrow for its
/// segments.
Finder get _viewport => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == '_SegmentViewport',
);

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);

  return mouse;
}

double _highlightOpacity(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(_highlight).opacity;

Color? _highlightFill(WidgetTester tester) =>
    (tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: _highlight,
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration)
        .color;

List<double> _dividerOpacities(WidgetTester tester) => [
  for (final divider in tester.widgetList<AnimatedOpacity>(_dividers))
    divider.opacity,
];

/// The dip applied to the content of the segment holding [content].
double _dip(WidgetTester tester, Finder content) => tester
    .widget<FortalAnimatedVisual>(
      find
          .ancestor(of: content, matching: find.byType(FortalAnimatedVisual))
          .last,
    )
    .visual
    .scale;

BoxDecoration _frame(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(_Group),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

Color _textColor(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

Future<({Color page, Color surface, Color muted, Color ink, Color border})>
_tokens(WidgetTester tester, {FortalThemeMode mode = .light}) =>
    resolveInFortalTheme(
      tester,
      (context) => (
        page: FortalTokens.gray1.resolve(context),
        surface: FortalTokens.gray2.resolve(context),
        muted: FortalTokens.gray3.resolve(context),
        ink: FortalTokens.gray12.resolve(context),
        border: FortalTokens.gray8.resolve(context),
      ),
      accent: .orla,
      mode: mode,
    );

void main() {
  group('FortalButtonGroup layout', () {
    testWidgets('size 2: a 40px frame of 38px segments with 14px sides and a '
        '34px chevron', (tester) async {
      await tester.pumpRemixApp(_group());
      final frame = tester.getRect(find.byType(_Group));
      final merge = tester.getRect(_segment('Merge'));
      final label = tester.getRect(find.text('Merge'));
      final chevron = tester.getRect(find.byType(RemixIconButton));

      expect(frame.height, 40);
      expect(merge.height, 38);
      expect(merge.left, frame.left + 1);
      expect(label.left - merge.left, 14);
      expect(merge.right - label.right, 14);
      expect(tester.getRect(_segment('Rebase')).left, merge.right);
      expect(chevron.size, const Size(34, 38));
      expect(chevron.right, frame.right - 1);
      expect(_frame(tester).borderRadius, BorderRadius.circular(14));
    });

    testWidgets('size 1: a 32px frame with 12px sides and a 26px chevron', (
      tester,
    ) async {
      await tester.pumpRemixApp(_group(size: .size1));
      final merge = tester.getRect(_segment('Merge'));

      expect(tester.getSize(find.byType(_Group)).height, 32);
      expect(merge.height, 30);
      expect(tester.getRect(find.text('Merge')).left - merge.left, 12);
      expect(tester.getSize(find.byType(RemixIconButton)), const Size(26, 30));
    });

    testWidgets('a segment without a label is a square, and no menu rows '
        'leave the chevron out', (tester) async {
      await tester.pumpRemixApp(
        _group(
          menu: false,
          items: [
            FortalButtonGroupItem(
              icon: RemixIcons.copy,
              semanticLabel: 'Copy link',
              onPressed: () {},
            ),
            FortalButtonGroupItem(label: 'Share', onPressed: () {}),
          ],
        ),
      );

      expect(tester.getSize(find.byType(RemixIconButton)), const Size(38, 38));
      expect(_chevron, findsNothing);
      expect(_dividers, findsOneWidget);
    });

    testWidgets('a segment keeps the width of its widest reserved label', (
      tester,
    ) async {
      Future<double> width(String label, {List<String> reserve = const []}) {
        return tester
            .pumpRemixApp(
              _group(
                menu: false,
                items: [
                  FortalButtonGroupItem(
                    label: label,
                    reserve: reserve,
                    onPressed: () {},
                  ),
                ],
              ),
            )
            .then((_) => tester.pumpAndSettle())
            .then((_) => tester.getSize(find.byType(RemixButton)).width);
      }

      final wide = await width('Link copied');
      expect(await width('Share'), lessThan(wide));
      expect(await width('Share', reserve: ['Link copied']), wide);
    });
  });

  group('FortalButtonGroup shared width', () {
    testWidgets('a 280px box at 200% text shrinks the labelled segments under '
        'ellipsized labels, and the highlight follows', (tester) async {
      await tester.pumpRemixApp(
        _scaled(2, SizedBox(width: 280, child: _group())),
      );

      expect(tester.takeException(), isNull);
      final frame = tester.getRect(find.byType(_Group));
      expect(frame.width, 280);
      expect(tester.getSize(find.byType(RemixIconButton)).width, 34);
      for (final text in ['Merge', 'Rebase', 'Squash']) {
        final label = _label(tester, text);
        expect(label.maxLines, 1, reason: text);
        expect(label.overflow, TextOverflow.ellipsis, reason: text);
        expect(label.didExceedMaxLines, isTrue, reason: text);
        expect(
          tester.getRect(_segment(text)).right,
          lessThanOrEqualTo(frame.right - 1),
          reason: text,
        );
      }

      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(_segment('Rebase')));
      await tester.pump();
      await tester.pump();
      final segment = tester.getRect(_segment('Rebase'));
      expect(segment.width, lessThan(_natural(tester, 'Rebase')));
      // A third of the width is not a whole pixel, so the two rects differ
      // in the last float digits.
      expect(
        tester.getRect(_highlight),
        rectMoreOrLessEquals(segment, epsilon: 1e-3),
      );
    });

    for (final scale in const [1.0, 2.0]) {
      testWidgets('an unbounded group keeps its natural widths at '
          '${(scale * 100).round()}% text', (tester) async {
        await tester.pumpRemixApp(
          _scaled(scale, UnconstrainedBox(child: _group())),
        );

        expect(tester.takeException(), isNull);
        var width = 36.0;
        for (final text in ['Merge', 'Rebase', 'Squash']) {
          final segment = tester.getSize(_segment(text)).width;
          expect(_label(tester, text).didExceedMaxLines, isFalse, reason: text);
          expect(segment, _natural(tester, text), reason: text);
          width += segment;
        }
        expect(tester.getSize(find.byType(_Group)).width, width);
      });
    }

    // Even halves of the box, as flexible row children take, would cut the
    // long label of a group that fits.
    Widget uneven() => _group(
      menu: false,
      items: [
        FortalButtonGroupItem(label: 'OK', onPressed: () {}),
        FortalButtonGroupItem(label: 'Download report', onPressed: () {}),
      ],
    );

    testWidgets('a bounded group that fits keeps a long label whole beside a '
        'short one', (tester) async {
      await tester.pumpRemixApp(SizedBox(width: 300, child: uneven()));
      final long = _natural(tester, 'Download report');

      expect(long, greaterThan(150));
      expect(_label(tester, 'Download report').didExceedMaxLines, isFalse);
      expect(tester.getSize(_segment('Download report')).width, long);
      expect(
        tester.getSize(find.byType(_Group)).width,
        _natural(tester, 'OK') + long + 2,
      );
    });

    testWidgets(
      'a short label stays whole while the long ones share the rest',
      (tester) async {
        await tester.pumpRemixApp(
          SizedBox(
            width: 240,
            child: _group(
              menu: false,
              items: [
                for (final label in [
                  'OK',
                  'Download report',
                  'Archive the lot',
                ])
                  FortalButtonGroupItem(label: label, onPressed: () {}),
              ],
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(_Group)).width, 240);
        expect(_label(tester, 'OK').didExceedMaxLines, isFalse);
        expect(tester.getSize(_segment('OK')).width, _natural(tester, 'OK'));
        expect(_label(tester, 'Download report').didExceedMaxLines, isTrue);
        expect(_label(tester, 'Archive the lot').didExceedMaxLines, isTrue);
        expect(
          tester.getSize(_segment('Download report')).width,
          closeTo(tester.getSize(_segment('Archive the lot')).width, 1e-3),
        );
      },
    );

    testWidgets(
      'icons beside labels in a 150px box at 200% text throw nothing',
      (tester) async {
        await tester.pumpRemixApp(
          _scaled(
            2,
            SizedBox(
              width: 150,
              child: _group(
                items: [
                  for (final label in ['Merge', 'Rebase', 'Squash'])
                    FortalButtonGroupItem(
                      label: label,
                      icon: RemixIcons.copy,
                      onPressed: () {},
                    ),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(_Group)).width, 150);
        for (final label in ['Merge', 'Rebase', 'Squash']) {
          // The 14px sides around the 16px glyph and the 8px after it.
          expect(tester.getSize(_segment(label)).width, 52, reason: label);
        }
      },
    );

    testWidgets('shares that fill the row are not clipped', (tester) async {
      // A clip would cut the focus ring of the first and last segments.
      // Shares can add up to the last float digit over the row.
      for (var width = 240.0; width <= 300; width += 0.3) {
        await tester.pumpRemixApp(
          _scaled(2, SizedBox(width: width, child: _group())),
        );

        expect(
          tester.renderObject(_viewport),
          isNot(paints..clipRect(rect: Rect.fromLTWH(0, 0, width - 2, 38))),
          reason: '$width',
        );
      }
    });

    testWidgets('a segment at its least width leaves the others to share '
        'again', (tester) async {
      await tester.pumpRemixApp(
        SizedBox(
          width: 137,
          child: _group(
            menu: false,
            items: [
              FortalButtonGroupItem(
                label: 'Merge',
                icon: RemixIcons.copy,
                onPressed: () {},
              ),
              FortalButtonGroupItem(label: 'Download report', onPressed: () {}),
              FortalButtonGroupItem(label: 'Archive the lot', onPressed: () {}),
            ],
          ),
        ),
      );

      // Even thirds of the 135px inside the border are 45px, under the 52px
      // the icon's segment needs. It takes 52, and the labels halve the rest.
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(_Group)).width, 137);
      expect(tester.getSize(_segment('Merge')).width, 52);
      expect(tester.getSize(_segment('Download report')).width, 41.5);
      expect(tester.getSize(_segment('Archive the lot')).width, 41.5);
      // An ellipsized label clips itself; the row, which fits, does not.
      expect(
        tester.renderObject(_viewport),
        isNot(paints..clipRect(rect: const Rect.fromLTWH(0, 0, 135, 38))),
      );
    });

    testWidgets('a labelled segment never narrows under its height, and the '
        'group clips what its frame cannot hold', (tester) async {
      Widget group(double width) => SizedBox(
        width: width,
        child: _group(
          items: [
            FortalButtonGroupItem(label: 'Merge', onPressed: () {}),
            FortalButtonGroupItem(label: 'Rebase', onPressed: () {}),
            FortalButtonGroupItem(
              icon: RemixIcons.copy,
              semanticLabel: 'Copy link',
              onPressed: () {},
            ),
          ],
        ),
      );
      await tester.pumpRemixApp(group(400));
      expect(tester.renderObject(_viewport), isNot(paints..clipRect()));

      await tester.pumpRemixApp(group(120));
      expect(tester.takeException(), isNull);
      final frame = tester.getRect(find.byType(_Group));
      expect(frame.width, 120);
      expect(tester.getSize(_segment('Merge')), const Size(38, 38));
      expect(tester.getSize(_segment('Rebase')), const Size(38, 38));
      // Two labels, the square and the chevron need 148px of the 118px
      // inside the border.
      expect(
        tester.renderObject(_viewport),
        paints..clipRect(rect: const Rect.fromLTWH(0, 0, 118, 38)),
      );
    });

    testWidgets('a group of squares too narrow for them is clipped at its '
        'frame', (tester) async {
      await tester.pumpRemixApp(
        SizedBox(
          width: 100,
          child: _group(
            items: [
              for (final name in ['Copy', 'Share', 'Print'])
                FortalButtonGroupItem(
                  icon: RemixIcons.copy,
                  semanticLabel: name,
                  onPressed: () {},
                ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(_Group)).width, 100);
      expect(
        tester.renderObject(_viewport),
        paints..clipRect(rect: const Rect.fromLTWH(0, 0, 98, 38)),
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets('a group narrower than its squares keeps every action in '
          'the semantics tree, and focus scrolls one into view in '
          '${direction.name}', (tester) async {
        final semantics = tester.ensureSemantics();
        final pressed = <String>[];
        Future<void> pump(double width) => tester.pumpRemixApp(
          SizedBox(
            width: width,
            child: _group(
              menu: false,
              items: [
                for (final name in ['Copy', 'Share'])
                  FortalButtonGroupItem(
                    icon: RemixIcons.copy,
                    semanticLabel: name,
                    onPressed: () => pressed.add(name),
                  ),
              ],
            ),
          ),
          textDirection: direction,
        );
        Rect inside() => tester.getRect(find.byType(_Group)).deflate(1);
        Rect copy() => tester.getRect(find.byType(RemixIconButton).first);
        Rect share() => tester.getRect(find.byType(RemixIconButton).last);

        for (final width in [78.0, 40.0, 78.0]) {
          await pump(width);
          expect(
            find.semantics.byLabel('Share'),
            findsOne,
            reason: 'Share has a semantics node at ${width}px',
          );
        }

        await pump(40);
        expect(copy(), inside());
        expect(share().overlaps(inside()), isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          share(),
          inside(),
          reason: 'The focused segment scrolls into the frame.',
        );
        expect(
          tester.renderObject(_viewport),
          paints..clipRect(rect: const Rect.fromLTWH(0, 0, 38, 38)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(pressed, ['Share']);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();
        expect(copy(), inside(), reason: 'Focus moving back scrolls back.');

        tester.semantics.showOnScreen(find.semantics.byLabel('Share'));
        await tester.pump();
        expect(
          share(),
          inside(),
          reason: 'Assistive technology scrolls a clipped segment in.',
        );

        await pump(78);
        expect(
          copy().expandToInclude(share()),
          inside(),
          reason: 'A group that fits again shows both.',
        );
        expect(tester.renderObject(_viewport), isNot(paints..clipRect()));
        semantics.dispose();
      });
    }

    testWidgets('the segments paint their labels', (tester) async {
      final boundary = GlobalKey();
      await tester.pumpRemixApp(
        RepaintBoundary(key: boundary, child: _group()),
      );
      final pixels = await capturePixels(tester, boundary);
      final segment = tester
          .getRect(_segment('Merge'))
          .shift(-tester.getTopLeft(find.byKey(boundary)));

      expect(
        {
          for (var x = segment.left.ceil(); x < segment.right.floor(); x++)
            pixels.at(x * pixelScale, segment.center.dy.round() * pixelScale),
        },
        hasLength(greaterThan(1)),
        reason: 'The row through Merge crosses its sides and its ink.',
      );
    });

    testWidgets('a clipped group clips the highlight of a half-shown '
        'segment at its frame', (tester) async {
      final boundary = GlobalKey();
      await tester.pumpRemixApp(
        _scaled(
          2,
          RepaintBoundary(
            key: boundary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: 100,
                child: _group(
                  items: [
                    for (final label in ['Save', 'Rebase', 'Squash'])
                      FortalButtonGroupItem(
                        label: label,
                        onPressed: label == 'Squash' ? () {} : null,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final frame = tester.getRect(find.byType(_Group));
      final origin = tester.getRect(find.byKey(boundary)).topLeft;
      expect(frame.width, 100);
      final rest = await capturePixels(tester, boundary);

      final mouse = await _mouse(tester);
      await mouse.moveTo(frame.centerLeft + const Offset(82, 0));
      await tester.pumpAndSettle();
      expect(_highlightOpacity(tester), 1);
      final hovered = await capturePixels(tester, boundary);

      List<(int, int)> changed(Rect area) {
        final within =
            (area.shift(-origin).topLeft * pixelScale.toDouble()) &
            (area.size * pixelScale.toDouble());
        return [
          for (var y = within.top.ceil(); y < within.bottom.floor(); y++)
            for (var x = within.left.ceil(); x < within.right.floor(); x++)
              if (rest.at(x, y) != hovered.at(x, y)) (x, y),
        ];
      }

      expect(
        changed(frame.deflate(1)),
        isNotEmpty,
        reason: 'The highlight shows inside the frame.',
      );
      expect(
        changed(
          Rect.fromLTRB(frame.right, frame.top, frame.right + 20, frame.bottom),
        ),
        isEmpty,
        reason: 'The highlight paints nothing past the frame.',
      );
    });

    testWidgets('right to left shares a narrow box from the right', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _scaled(2, SizedBox(width: 280, child: _group())),
        textDirection: .rtl,
      );

      expect(tester.takeException(), isNull);
      var frame = tester.getRect(find.byType(_Group));
      expect(frame.width, 280);
      expect(tester.getRect(_segment('Merge')).right, frame.right - 1);
      expect(
        tester.getRect(_segment('Rebase')).right,
        closeTo(tester.getRect(_segment('Merge')).left, 1e-3),
      );
      expect(tester.getRect(find.byType(RemixIconButton)).left, frame.left + 1);
      expect(_label(tester, 'Merge').didExceedMaxLines, isTrue);

      // Too narrow even for the least widths, the group keeps its first
      // segment and clips the far end.
      await tester.pumpRemixApp(
        _scaled(2, SizedBox(width: 100, child: _group())),
        textDirection: .rtl,
      );
      expect(tester.takeException(), isNull);
      frame = tester.getRect(find.byType(_Group));
      expect(frame.width, 100);
      expect(tester.getRect(_segment('Merge')).right, frame.right - 1);
      expect(
        tester.getRect(find.byType(RemixIconButton)).left,
        lessThan(frame.left),
      );
      expect(
        tester.renderObject(_viewport),
        paints..clipRect(rect: const Rect.fromLTWH(0, 0, 98, 38)),
      );
    });

    testWidgets('a parent that measures the group gets its natural width', (
      tester,
    ) async {
      await tester.pumpRemixApp(IntrinsicWidth(child: uneven()));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(IntrinsicWidth)).width,
        _natural(tester, 'OK') + _natural(tester, 'Download report') + 2,
      );
    });
  });

  group('FortalButtonGroup behavior', () {
    test('each variant has a constructor of its name', () {
      expect(
        const FortalButtonGroup<String>.outline(items: []).variant,
        FortalButtonGroupVariant.outline,
      );
      expect(
        const FortalButtonGroup<String>.solid(items: []).variant,
        FortalButtonGroupVariant.solid,
      );
    });

    testWidgets('every segment is a button of its own, named and pressed '
        'alone', (tester) async {
      final semantics = tester.ensureSemantics();
      final pressed = <String>[];
      await tester.pumpRemixApp(_group(onPressed: pressed.add));

      for (final name in ['Merge', 'Rebase', 'Squash', 'More actions']) {
        final node = tester.getSemantics(find.bySemanticsLabel(name));
        expect(node.label, name);
        expect(node.flagsCollection.isButton, isTrue);
      }

      await tester.tap(_segment('Rebase'));
      await tester.pump();
      tester.semantics.tap(find.semantics.byLabel('Squash'));
      await tester.pump();
      expect(pressed, ['Rebase', 'Squash']);
      semantics.dispose();
    });

    testWidgets('the keyboard walks the segments and opens the menu', (
      tester,
    ) async {
      final pressed = <String>[];
      await tester.pumpRemixApp(_group(onPressed: pressed.add));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, ['Merge', 'Rebase']);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Draft'), findsOneWidget);
      expect(pressed, ['Merge', 'Rebase']);
    });

    testWidgets('focus follows an action across the first divider and '
        'returns to the previous action on removal', (tester) async {
      final pressed = <String>[];
      Future<void> pump(List<String> labels) async {
        await tester.pumpRemixApp(
          _group(
            items: [
              for (final label in labels)
                FortalButtonGroupItem(
                  label: label,
                  onPressed: () => pressed.add(label),
                ),
            ],
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump(['Merge', 'Rebase', 'Squash']);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final merge = FocusManager.instance.primaryFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final rebase = FocusManager.instance.primaryFocus;
      await pump(['Rebase', 'Squash', 'Merge']);
      expect(FocusManager.instance.primaryFocus, same(rebase));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, ['Rebase']);

      await pump(['Squash', 'Merge']);
      expect(FocusManager.instance.primaryFocus, same(merge));
      expect(pressed, ['Rebase']);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(pressed, ['Rebase', 'Merge']);
    });

    testWidgets('keys distinguish repeated labels while actions move '
        'and change names', (tester) async {
      final pressed = <int>[];
      Future<void> pump(List<int> ids, {String label = 'Copy'}) =>
          tester.pumpRemixApp(
            _group(
              items: [
                for (final id in ids)
                  FortalButtonGroupItem(
                    key: ValueKey(id),
                    label: label,
                    onPressed: () => pressed.add(id),
                  ),
              ],
            ),
          );

      await pump([1, 2]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await pump([2, 1], label: 'Copy again');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, [1]);
    });

    testWidgets('disabling closes the menu and clears its highlight', (
      tester,
    ) async {
      final picked = <String>[];
      await tester.pumpRemixApp(_group(onMenuSelected: picked.add));
      await tester.tap(_chevron);
      await tester.pumpAndSettle();
      expect(find.text('Draft'), findsOneWidget);

      await tester.pumpRemixApp(
        _group(enabled: false, onMenuSelected: picked.add),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Draft'), findsNothing);
      expect(picked, isEmpty);
      await tester.pumpRemixApp(_group(onMenuSelected: picked.add));
      expect(_highlightOpacity(tester), 0);
    });

    testWidgets('the chevron opens a 208px menu from the frame end, turns '
        'over, holds the highlight, and picks', (tester) async {
      String? picked;
      await tester.pumpRemixApp(_group(onMenuSelected: (v) => picked = v));
      expect(
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
        0,
      );

      await tester.tap(_chevron);
      await tester.pumpAndSettle();
      final frame = tester.getRect(find.byType(_Group));
      // The panel is the outermost box around a row that starts under the
      // frame.
      final panel = find
          .ancestor(
            of: find.text('Draft'),
            matching: find.byWidgetPredicate(
              (widget) => widget is RenderObjectWidget,
            ),
          )
          .evaluate()
          .map((element) => element.renderObject)
          .whereType<RenderBox>()
          .where((box) => box.hasSize && box.size.width == 208)
          .map((box) => box.localToGlobal(Offset.zero) & box.size)
          .last;
      expect(
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
        0.5,
      );
      expect(panel.right, frame.right);
      // 6px under the chevron, which sits inside the 1px edge.
      expect(panel.top, frame.bottom + 5);
      expect(_highlightOpacity(tester), 1);
      expect(
        tester.getRect(_highlight),
        tester.getRect(find.byType(RemixIconButton)),
      );
      expect(_dividerOpacities(tester), [1, 1, 0]);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(picked, 'close');
      expect(_highlightOpacity(tester), 0);
    });

    testWidgets('a disabled group turns off every segment and keeps their '
        'names on the first frame', (tester) async {
      final semantics = tester.ensureSemantics();
      final pressed = <String>[];
      await tester.pumpRemixApp(_group(enabled: false, onPressed: pressed.add));

      expect(find.bySemanticsLabel('Merge'), findsOneWidget);
      expect(find.bySemanticsLabel('More actions'), findsOneWidget);
      expect(
        tester
            .widget<Opacity>(
              // The group's own layer is the outermost; each segment's
              // visual adds one of its own beneath it.
              find
                  .descendant(
                    of: find.byType(_Group),
                    matching: find.byWidgetPredicate(
                      (widget) =>
                          widget is Opacity && widget.alwaysIncludeSemantics,
                    ),
                  )
                  .first,
            )
            .opacity,
        0.52,
      );

      await tester.tap(_segment('Merge'), warnIfMissed: false);
      await tester.tap(_chevron, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(pressed, isEmpty);
      expect(find.text('Draft'), findsNothing);
      expect(_highlightOpacity(tester), 0);
      semantics.dispose();
    });
  });

  group('FortalButtonGroup highlight', () {
    testWidgets('rests hidden, appears under the pointer 3px inside the '
        'segment, and hides the dividers beside it', (tester) async {
      await tester.pumpRemixApp(_group());
      expect(_highlightOpacity(tester), 0);
      expect(_dividerOpacities(tester), [1, 1, 1]);

      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(_segment('Rebase')));
      await tester.pump();
      await tester.pump();
      final segment = tester.getRect(_segment('Rebase'));
      expect(_highlightOpacity(tester), 1);
      expect(
        tester.getRect(_highlight),
        segment,
        reason: 'It appears in place.',
      );
      expect(
        tester.getRect(
          find.descendant(of: _highlight, matching: find.byType(DecoratedBox)),
        ),
        segment.deflate(3),
      );
      expect(_dividerOpacities(tester), [0, 0, 1]);
    });

    testWidgets('glides to the next segment and jumps back in after the '
        'pointer left', (tester) async {
      final boundary = GlobalKey();
      await tester.pumpRemixApp(
        Center(
          child: RepaintBoundary(key: boundary, child: _group()),
        ),
      );
      final merge = tester.getRect(_segment('Merge'));
      final rebase = tester.getRect(_segment('Rebase'));
      final squash = tester.getRect(_segment('Squash'));
      final mouse = await _mouse(tester);
      await mouse.moveTo(merge.center);
      await tester.pumpAndSettle();

      await mouse.moveTo(rebase.center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final travelling = tester.getRect(_highlight);
      expect(travelling.left, greaterThan(merge.left));
      expect(travelling.left, lessThan(rebase.left));
      expect(_highlightOpacity(tester), 1);
      await tester.pumpAndSettle();
      expect(tester.getRect(_highlight), rebase);

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final frame = tester.getRect(find.byKey(boundary));
      final pixels = await capturePixels(tester, boundary);
      Color inside(Rect segment) => pixels.at(
        ((segment.left - frame.left + 6) * pixelScale).round(),
        ((segment.top - frame.top + 6) * pixelScale).round(),
      );
      expect(
        inside(rebase),
        isNot(inside(merge)),
        reason: 'It is still drawn where it sat while it fades.',
      );
      await tester.pumpAndSettle();
      expect(_highlightOpacity(tester), 0);
      expect(
        tester.getRect(_highlight),
        rebase,
        reason: 'It fades where it sat.',
      );

      await mouse.moveTo(squash.center);
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(_highlight), squash);
    });

    testWidgets('jumps between segments under reduced motion', (tester) async {
      await tester.pumpRemixApp(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _group(),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(_segment('Merge')));
      await tester.pumpAndSettle();

      await mouse.moveTo(tester.getCenter(_segment('Squash')));
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(_highlight), tester.getRect(_segment('Squash')));
    });

    testWidgets('skips a segment that cannot be pressed', (tester) async {
      await tester.pumpRemixApp(
        _group(
          menu: false,
          items: [
            FortalButtonGroupItem(label: 'Merge', onPressed: () {}),
            const FortalButtonGroupItem(label: 'Rebase'),
            FortalButtonGroupItem(
              label: 'Squash',
              enabled: false,
              onPressed: () {},
            ),
          ],
        ),
      );
      final mouse = await _mouse(tester);
      for (final label in ['Rebase', 'Squash']) {
        await mouse.moveTo(tester.getCenter(_segment(label)));
        await tester.pumpAndSettle();
        expect(_highlightOpacity(tester), 0, reason: label);
      }

      final touch = await tester.startGesture(
        tester.getCenter(_segment('Squash')),
      );
      await tester.pump();
      expect(_highlightOpacity(tester), 0);
      expect(_dip(tester, find.text('Squash')), 1);
      await touch.up();
    });

    testWidgets('a press deepens it and dips the content, never the chevron', (
      tester,
    ) async {
      final tokens = await _tokens(tester);
      await tester.pumpRemixApp(
        _group(
          items: [
            FortalButtonGroupItem(label: 'Merge', onPressed: () {}),
            FortalButtonGroupItem(
              icon: RemixIcons.copy,
              semanticLabel: 'Copy link',
              onPressed: () {},
            ),
          ],
        ),
        accent: .orla,
      );

      final touch = await tester.startGesture(
        tester.getCenter(_segment('Merge')),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      expect(_highlightOpacity(tester), 1);
      expect(
        _highlightFill(tester),
        mixOklabPremultiplied(tokens.muted, tokens.border, 0.3),
      );
      expect(_dip(tester, find.text('Merge')), 0.97);
      await touch.up();
      await tester.pumpAndSettle();
      expect(_dip(tester, find.text('Merge')), 1);
      expect(_highlightOpacity(tester), 0);

      final square = await tester.startGesture(
        tester.getCenter(find.byIcon(RemixIcons.copy)),
      );
      await tester.pump();
      expect(_dip(tester, find.byIcon(RemixIcons.copy)), 0.9);
      await square.up();
      await tester.pumpAndSettle();

      final chevron = await tester.startGesture(tester.getCenter(_chevron));
      await tester.pump();
      expect(_dip(tester, _chevron), 1);
      await chevron.up();
      await tester.pumpAndSettle();
    });

    testWidgets('is the muted surface on outline and ink mixed 13% toward '
        'the page on solid', (tester) async {
      final tokens = await _tokens(tester);
      for (final (variant, fill, pressed) in [
        (
          FortalButtonGroupVariant.outline,
          tokens.muted,
          mixOklabPremultiplied(tokens.muted, tokens.border, 0.3),
        ),
        (
          FortalButtonGroupVariant.solid,
          mixOklabPremultiplied(tokens.ink, tokens.page, 0.13),
          mixOklabPremultiplied(tokens.ink, tokens.page, 0.22),
        ),
      ]) {
        await tester.pumpRemixApp(_group(variant: variant), accent: .orla);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(_segment('Merge')));
        await tester.pumpAndSettle();
        expect(_highlightFill(tester), fill, reason: variant.name);

        await mouse.down(tester.getCenter(_segment('Merge')));
        await tester.pumpAndSettle();
        expect(_highlightFill(tester), pressed, reason: variant.name);
        await mouse.up();
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }
    });
  });

  group('FortalButtonGroup look', () {
    testWidgets('solid is ink with page text, a muted chevron and mixed '
        'dividers', (tester) async {
      final tokens = await _tokens(tester);
      await tester.pumpRemixApp(_group(variant: .solid), accent: .orla);

      expect(_frame(tester).color, tokens.ink);
      expect(_textColor(tester, 'Merge'), tokens.page);
      expect(
        tester.widget<Icon>(_chevron).color,
        mixOklabPremultiplied(tokens.ink, tokens.page, 0.72),
      );
      expect(
        tester.widget<ColoredBox>(_dividerBox).color,
        mixOklabPremultiplied(tokens.ink, tokens.page, 0.2),
      );
    });

    testWidgets('keyboard focus rings a segment 2px out', (tester) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      final focus8 = await resolveInFortalTheme(
        tester,
        FortalTokens.focus8.resolve,
        accent: .orla,
      );
      final (segment, square) = await resolveInFortalTheme(
        tester,
        (context) => (
          fortalButtonGroupSegmentStyle().build(context),
          fortalButtonGroupIconStyle().build(context),
        ),
        accent: .orla,
        states: {WidgetState.focused},
      );

      for (final ring in [
        segment.spec.containerEffects!,
        square.spec.containerEffects!,
      ]) {
        expect(ring.outline.color, focus8);
        expect(ring.outline.width, 2);
        expect(ring.outlineOffset, 2);
      }
    });

    testWidgets('a disabled segment shows at 40%, and at full strength '
        'inside a disabled group', (tester) async {
      Future<List<double?>> opacities({required bool dimDisabled}) async {
        final (segment, square) = await resolveInFortalTheme(
          tester,
          (context) => (
            fortalButtonGroupSegmentStyle(
              dimDisabled: dimDisabled,
            ).build(context),
            fortalButtonGroupIconStyle(dimDisabled: dimDisabled).build(context),
          ),
          states: {WidgetState.disabled},
        );

        return [
          for (final modifiers in [
            segment.widgetModifiers,
            square.widgetModifiers,
          ])
            modifiers?.whereType<OpacityModifier>().last.opacity,
        ];
      }

      expect(await opacities(dimDisabled: true), [0.4, 0.4]);
      expect(await opacities(dimDisabled: false), [1, 1]);
    });

    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the frame and dividers to 3:1 '
          'and keeps text and chevron legible in ${mode.name}', (tester) async {
        final tokens = await _tokens(tester, mode: mode);
        Future<void> pump(
          FortalButtonGroupVariant variant, {
          required bool highContrast,
        }) async {
          await tester.pumpRemixApp(
            _group(variant: variant),
            accent: .orla,
            mode: mode,
            highContrast: highContrast,
          );
          // The chevron's color eases between pumps.
          await tester.pumpAndSettle();
        }

        Color border() => (_frame(tester).border! as Border).top.color;
        Color divider() => tester.widget<ColoredBox>(_dividerBox).color;

        await pump(.outline, highContrast: false);
        expect(contrastRatio(border(), tokens.page), lessThan(3));

        await pump(.outline, highContrast: true);
        final surface = _frame(tester).color!;
        expect(contrastRatio(border(), tokens.page), greaterThanOrEqualTo(3));
        expect(contrastRatio(divider(), surface), greaterThanOrEqualTo(3));
        expect(
          contrastRatio(_textColor(tester, 'Merge'), surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(tester.widget<Icon>(_chevron).color!, surface),
          greaterThanOrEqualTo(3),
        );

        await pump(.solid, highContrast: true);
        final ink = _frame(tester).color!;
        expect(contrastRatio(ink, tokens.page), greaterThanOrEqualTo(3));
        expect(
          contrastRatio(_textColor(tester, 'Merge'), ink),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(tester.widget<Icon>(_chevron).color!, ink),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}
