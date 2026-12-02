import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../../helpers/contrast.dart';
import '../../helpers/test_helpers.dart';

/// The sorted column, the hover hint, high contrast and the selection footer,
/// read from a rendered table.
void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('$mode: the sorted column is tinted from header to last row', (
      tester,
    ) async {
      await _pump(tester, dark: dark, sort: .ascending);
      final tokens = _tokens(tester);
      final tint = Color.alphaBlend(_cellFill(tester, 'Name')!, tokens.surface);

      expect(tint.r, closeTo(tokens.gray3.r, 1 / 255));
      expect(
        Color.alphaBlend(_cellFill(tester, 'Ada')!, tokens.surface).r,
        closeTo(tokens.gray3.r, 1 / 255),
      );
      expect(_cellFill(tester, 'Role'), isNull);
      expect(_labelColor(tester, 'Name'), tokens.gray12);
      expect(_labelColor(tester, 'Role'), tokens.gray10);
      expect(_arrows(tester).first.color, tokens.gray12);
      expect(_arrows(tester).last.color, isClearColour);
    });
  }

  testWidgets('a descending sort turns the arrow a half turn', (tester) async {
    await _pump(tester, sort: .descending);
    await tester.pumpAndSettle();

    final turned = find.ancestor(
      of: find.byIcon(RemixIcons.arrowUp).first,
      matching: find.byType(Transform),
    );
    final angle = math.atan2(
      tester.widget<Transform>(turned.first).transform.storage[1],
      tester.widget<Transform>(turned.first).transform.storage[0],
    );
    expect(angle.abs(), closeTo(math.pi, 1e-6));
  });

  testWidgets('a hovered header darkens and shows a faint arrow', (
    tester,
  ) async {
    await _pump(tester, sort: .ascending);
    final tokens = _tokens(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Role')));
    await tester.pumpAndSettle();

    expect(_labelColor(tester, 'Role'), tokens.gray12);
    expect(
      _arrows(tester)[1].color!.toARGB32(),
      tokens.gray10.withValues(alpha: .6).toARGB32(),
    );
    // Only the hovered header changes.
    expect(_labelColor(tester, 'Seats'), tokens.gray10);
  });

  for (final dark in [false, true]) {
    testWidgets(
      '${dark ? 'dark' : 'light'}: theme high contrast lifts the hovered '
      'header arrow to solid gray 11',
      (tester) async {
        Future<(Color, Color)> hover({required bool high}) async {
          await _pump(tester, dark: dark, highContrast: high);
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          addTearDown(mouse.removePointer);
          await mouse.moveTo(tester.getCenter(find.text('Role')));
          await tester.pumpAndSettle();
          final arrow = _arrows(tester)[1].color!;
          await mouse.removePointer();
          return (arrow, _tokens(tester).surface);
        }

        final (faint, surface) = await hover(high: false);
        final (lifted, _) = await hover(high: true);
        final context = tester.element(
          find.byType(RemixDataTable<(String, String, int)>),
        );
        final gray11 = MixScope.tokenOf(FortalTokens.gray11, context);

        expect(
          contrastRatio(Color.alphaBlend(faint, surface), surface),
          lessThan(3),
        );
        expect(lifted.toARGB32(), gray11.toARGB32());
        expect(contrastRatio(lifted, surface), greaterThanOrEqualTo(3));
      },
    );
  }

  for (final dark in [false, true]) {
    testWidgets(
      '${dark ? 'dark' : 'light'}: theme high contrast lifts labels to 4.5:1 '
      'and rules to 3:1',
      (tester) async {
        Future<(Color, Color, Color)> read({required bool high}) async {
          await _pump(tester, dark: dark, highContrast: high);
          return (
            _labelColor(tester, 'Role'),
            _rule(tester, 'Role'),
            _tokens(tester).surface,
          );
        }

        final (label, rule, surface) = await read(high: false);
        final (liftedLabel, liftedRule, _) = await read(high: true);
        expect(contrastRatio(rule, surface), lessThan(3));
        expect(contrastRatio(liftedLabel, surface), greaterThanOrEqualTo(4.5));
        expect(contrastRatio(liftedRule, surface), greaterThanOrEqualTo(3));
        expect(
          contrastRatio(liftedLabel, surface),
          greaterThan(contrastRatio(label, surface)),
        );
      },
    );
  }

  testWidgets('the selection footer counts, clears, and announces its count '
      'on the first frame', (tester) async {
    final semantics = tester.ensureSemantics();
    var selected = <Object>{};
    await tester.pumpWidget(
      FortalTheme(
        child: WidgetsApp(
          color: Colors.black,
          builder: (context, child) => StatefulBuilder(
            builder: (context, setState) => Align(
              child: SizedBox(
                width: 400,
                child: FortalDataTable<String>(
                  rows: const ['Ada', 'Grace'],
                  columns: [
                    RemixDataTableColumn<String>(
                      id: 'name',
                      label: 'Name',
                      cellBuilder: (context, row) => Text(row),
                    ),
                  ],
                  rowId: (row) => row,
                  selectedRowIds: selected,
                  onSelectionChanged: (next) => setState(() => selected = next),
                  footerBuilder: (_) => FortalDataTableSelectionFooter(
                    selected: selected.length,
                    total: 2,
                    onClear: () => setState(() => selected = {}),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('2 rows'), findsOneWidget);
    expect(find.text('Clear selection'), findsNothing);

    await tester.tap(find.byType(RemixCheckbox).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.bySemanticsLabel('1 selected'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear selection'));
    await tester.pumpAndSettle();
    expect(selected, isEmpty);
    expect(find.text('2 rows'), findsOneWidget);
    semantics.dispose();
  });
}

const _rows = [('Ada', 'Engineer', 12), ('Grace', 'Admiral', 4)];

Future<void> _pump(
  WidgetTester tester, {
  bool dark = false,
  bool highContrast = false,
  RemixDataTableSortDirection? sort,
}) async {
  await tester.pumpWidget(
    FortalTheme(
      mode: dark ? .dark : .light,
      highContrast: highContrast,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) => Align(
          child: SizedBox(
            width: 480,
            child: FortalDataTable<(String, String, int)>(
              rows: _rows,
              sort: sort == null
                  ? null
                  : RemixDataTableSort(columnId: 'name', direction: sort),
              onSortChanged: (_) {},
              columns: [
                for (final (id, label, cell)
                    in <
                      (String, String, String Function((String, String, int)))
                    >[
                      ('name', 'Name', (row) => row.$1),
                      ('role', 'Role', (row) => row.$2),
                      ('seats', 'Seats', (row) => '${row.$3}'),
                    ])
                  RemixDataTableColumn<(String, String, int)>(
                    id: id,
                    label: label,
                    sortable: true,
                    cellBuilder: (context, row) => Text(cell(row)),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

({Color surface, Color gray3, Color gray10, Color gray12}) _tokens(
  WidgetTester tester,
) {
  final context = tester.element(
    find.byType(RemixDataTable<(String, String, int)>),
  );
  Color token(ColorToken value) => MixScope.tokenOf(value, context);
  return (
    surface: token(FortalTokens.colorSurface),
    gray3: token(FortalTokens.gray3),
    gray10: token(FortalTokens.gray10),
    gray12: token(FortalTokens.gray12),
  );
}

/// The fill of the nearest decorated box around [text]: its cell.
Color? _cellFill(WidgetTester tester, String text) => tester
    .widgetList<DecoratedBox>(
      find.ancestor(of: find.text(text), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .first
    .color;

/// The bottom rule of the row holding [text].
Color _rule(WidgetTester tester, String text) => tester
    .widgetList<DecoratedBox>(
      find.ancestor(of: find.text(text), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .map((decoration) => decoration.border)
    .whereType<Border>()
    .first
    .bottom
    .color;

Color _labelColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

List<Icon> _arrows(WidgetTester tester) =>
    tester.widgetList<Icon>(find.byIcon(RemixIcons.arrowUp)).toList();
