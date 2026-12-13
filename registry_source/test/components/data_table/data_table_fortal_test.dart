import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';
import 'package:registry_source/src/fortal/theme/computed.dart'
    show mixOklabPremultiplied;
import 'package:remix_ui_icons/remix_ui_icons.dart';
import '../../helpers/test_helpers.dart';

/// Geometry, states, and composition owned by Fortal's specification.
void main() {
  test('public contract has the specified enum order and Fortal defaults', () {
    expect(FortalDataTableSize.values, [
      FortalDataTableSize.size1,
      FortalDataTableSize.size2,
      FortalDataTableSize.size3,
    ]);
    expect(FortalDataTableVariant.values, [
      FortalDataTableVariant.surface,
      FortalDataTableVariant.ghost,
    ]);

    const table = FortalDataTable<int>(rows: [], columns: []);
    expect(table.size, FortalDataTableSize.size2);
    expect(table.variant, FortalDataTableVariant.surface);
    // One arrow for every state, so a flipped sort turns it.
    expect(table.sortableIcon, RemixIcons.arrowUp);
    expect(table.sortAscendingIcon, RemixIcons.arrowUp);
    expect(table.sortDescendingIcon, RemixIcons.arrowUp);
    expect(
      const FortalDataTable<int>.surface(rows: [], columns: []).variant,
      FortalDataTableVariant.surface,
    );
    expect(
      const FortalDataTable<int>.ghost(rows: [], columns: []).variant,
      FortalDataTableVariant.ghost,
    );
  });

  group('sizes', () {
    for (final (size, padding, headerHeight, rowHeight, fontSize) in const [
      (FortalDataTableSize.size1, 12.0, 40.0, 44.0, 12.0),
      (FortalDataTableSize.size2, 16.0, 44.0, 52.0, 13.0),
      (FortalDataTableSize.size3, 20.0, 48.0, 60.0, 15.0),
    ]) {
      testWidgets('${size.name} matches the specified Fortal metrics', (
        tester,
      ) async {
        final spec = await _resolve(
          tester,
          fortalDataTableStyle(size: size, variant: .surface),
        );

        for (final cell in [spec.headerCell, spec.bodyCell]) {
          expect(
            cell.spec.padding!.resolve(TextDirection.ltr),
            EdgeInsets.symmetric(horizontal: padding),
          );
        }
        expect(spec.headerMinHeight, headerHeight);
        expect(spec.rowMinHeight, rowHeight);
        expect(spec.headerLabel.spec.style?.fontSize, fontSize);
        expect(spec.cellText.spec.style?.fontSize, fontSize);
        expect(_radius(spec.container.spec), 14);
      });
    }

    testWidgets('metrics scale with the theme', (tester) async {
      final spec = await _resolve(
        tester,
        fortalDataTableStyle(size: .size2, variant: .surface),
        scaling: .percent110,
      );

      expect(spec.rowMinHeight, closeTo(57.2, 1e-9));
      expect(
        spec.bodyCell.spec.padding!.resolve(TextDirection.ltr).left,
        closeTo(17.6, 1e-9),
      );
      expect(_radius(spec.container.spec), closeTo(15.4, 1e-9));
    });
  });

  group('shared typography and dividers', () {
    testWidgets('column headers are medium gray-10 and darken under the '
        'pointer', (tester) async {
      final tokens = await _tokens(tester);
      final spec = await _resolve(tester, fortalDataTableStyle());
      final hovered = await _resolve(
        tester,
        fortalDataTableStyle(),
        states: {WidgetState.hovered},
      );

      expect(spec.headerLabel.spec.style?.color, tokens.gray10);
      expect(spec.headerLabel.spec.style?.fontWeight, FontWeight.w500);
      expect(hovered.headerLabel.spec.style?.color, tokens.gray12);
      expect(spec.cellText.spec.style?.color, tokens.gray12);
    });

    testWidgets('rules are gray-7 under the header and gray-6 between rows, '
        'without insetting content', (tester) async {
      final tokens = await _tokens(tester);
      final spec = await _resolve(tester, fortalDataTableStyle());

      for (final (row, color) in [
        (spec.headerRow, tokens.gray7),
        (spec.bodyRow, tokens.gray6),
      ]) {
        final decoration = row.spec.foregroundDecoration! as BoxDecoration;
        final border = decoration.border! as Border;
        expect(border.bottom.color, color);
        expect(border.bottom.width, 1);
        // The divider is a foreground border, so it reserves no layout space.
        expect((row.spec.decoration as BoxDecoration?)?.border, isNull);
      }
    });
  });

  group('variants', () {
    testWidgets('surface uses a foreground frame above the panel and rows', (
      tester,
    ) async {
      final tokens = await _tokens(tester);
      final spec = await _resolve(
        tester,
        fortalDataTableStyle(variant: .surface),
      );
      final container = spec.container.spec.decoration! as BoxDecoration;
      final foreground =
          spec.container.spec.foregroundDecoration! as BoxDecoration;
      final border = foreground.border! as Border;

      expect(container.color, tokens.surface);
      expect(container.border, isNull);
      expect(border.top.color, tokens.gray7);
      expect(border.top.width, 1);
      expect(spec.container.spec.padding, const EdgeInsets.all(1));
      expect(foreground.borderRadius, container.borderRadius);
      expect(spec.container.spec.clipBehavior, Clip.antiAlias);
      expect(_color(spec.headerRow), isNull);
    });

    testWidgets('surface drops the divider under the final body row', (
      tester,
    ) async {
      final spec = await _resolve(
        tester,
        fortalDataTableStyle(variant: .surface),
      );
      final last =
          spec.lastBodyRow!.spec.foregroundDecoration! as BoxDecoration;

      expect((last.border! as Border).bottom.style, BorderStyle.none);
    });

    testWidgets('ghost keeps a transparent surface and every divider', (
      tester,
    ) async {
      final spec = await _resolve(
        tester,
        fortalDataTableStyle(variant: .ghost),
      );

      expect(_color(spec.container), Colors.transparent);
      expect(spec.lastBodyRow, isNull);
      expect(spec.bodyRow.spec.foregroundDecoration, isNotNull);
    });

    testWidgets('resolves in dark mode without losing its panel', (
      tester,
    ) async {
      final spec = await _resolve(
        tester,
        fortalDataTableStyle(variant: .surface),
        brightness: Brightness.dark,
      );
      final light = await _resolve(
        tester,
        fortalDataTableStyle(variant: .surface),
      );

      expect(_color(spec.container), isNotNull);
      expect(_color(spec.container), isNot(_color(light.container)));
    });
  });

  group('Fortal extensions', () {
    testWidgets('hover and selection are pure color layers on the row', (
      tester,
    ) async {
      final tokens = await _tokens(tester);
      final idle = await _resolve(tester, fortalDataTableStyle());
      final hovered = await _resolve(
        tester,
        fortalDataTableStyle(),
        states: {WidgetState.hovered},
      );
      final selected = await _resolve(
        tester,
        fortalDataTableStyle(),
        states: {WidgetState.selected},
      );
      final both = await _resolve(
        tester,
        fortalDataTableStyle(),
        states: {WidgetState.selected, WidgetState.hovered},
      );

      expect(_color(idle.bodyRow), isClearColour);
      expect(
        _color(hovered.bodyRow),
        mixOklabPremultiplied(tokens.surface, tokens.gray12, .03),
      );
      expect(
        _color(selected.bodyRow),
        mixOklabPremultiplied(tokens.surface, tokens.accent9, .08),
      );
      expect(
        _color(both.bodyRow),
        mixOklabPremultiplied(tokens.surface, tokens.accent9, .11),
      );
      // No geometry moves between states.
      expect(hovered.bodyCell.spec.padding, idle.bodyCell.spec.padding);
      expect(selected.rowMinHeight, idle.rowMinHeight);
    });

    testWidgets(
      'sort, selection, and pagination controls carry Fortal styles',
      (tester) async {
        final tokens = await _tokens(tester);
        final spec = await _resolve(tester, fortalDataTableStyle());

        // The arrow hides until its header is hovered or sorted.
        expect(spec.sortIcon.spec.color, isClearColour);
        expect(spec.sortIconSpacing, 6.0);
        expect(spec.sortIconPlacement, RemixDataTableSortIconPlacement.inward);
        expect(spec.selectionColumnWidth, 44.0);
        expect(spec.selectionCheckbox, isA<CheckboxStyler>());
        expect(spec.pageButton, isA<IconButtonStyler>());
        expect(spec.pageSizeSelect, isA<SelectStyler>());
        expect(spec.footerLabel.spec.style?.color, tokens.gray10);
      },
    );

    testWidgets('composed controls receive an unresolved inherited style', (
      tester,
    ) async {
      // A pre-resolved spec would freeze each control in the table's widget
      // state — a checked checkbox would lose its `onSelected` appearance — so
      // the table hands them unresolved styles through Mix inheritance and
      // each control resolves against its own states.
      await tester.pumpWidget(
        FortalTheme(
          accent: .mar,
          child: WidgetsApp(
            color: Colors.black,
            builder: (context, child) => Align(
              child: SizedBox(
                width: 500,
                child: FortalDataTable<String>(
                  rows: const ['one'],
                  columns: [
                    RemixDataTableColumn<String>(
                      id: 'value',
                      label: 'Value',
                      cellBuilder: (context, row) => Text(row),
                    ),
                  ],
                  rowId: (row) => row,
                  onSelectionChanged: (_) {},
                  totalRows: 42,
                  onPageChanged: (_) {},
                  onPageSizeChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      final checkboxElement = tester.element(find.byType(RemixCheckbox).first);
      final checkboxStyle = Style.maybeOf<CheckboxSpec>(checkboxElement);
      expect(checkboxStyle, isA<CheckboxStyler>());
      expect(
        checkboxStyle!
            .build(checkboxElement)
            .spec
            .container
            .spec
            .constraints
            ?.maxWidth,
        MixScope.tokenOf(FortalTokens.checkboxSize1, checkboxElement),
      );

      expect(
        Style.maybeOf<IconButtonSpec>(
          tester.element(find.byType(RemixIconButton).first),
        ),
        isA<IconButtonStyler>(),
      );
      expect(
        Style.maybeOf<SelectSpec>(
          tester.element(find.byType(RemixSelect<int>)),
        ),
        isA<SelectStyler>(),
      );
    });
  });

  group('rendered Fortal table', () {
    testWidgets('renders a surface table with the specified row height', (
      tester,
    ) async {
      await tester.pumpWidget(
        FortalTheme(
          accent: .mar,
          child: WidgetsApp(
            color: Colors.black,
            builder: (context, child) => Align(
              child: SizedBox(
                width: 400,
                child: FortalDataTable<String>.surface(
                  rows: const ['one', 'two'],
                  columns: [
                    RemixDataTableColumn<String>(
                      id: 'value',
                      label: 'Value',
                      cellBuilder: (context, row) => Text(row),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final table = find.byWidgetPredicate((widget) => widget is Table);
      // A 44px header over its 1px rule, plus two 52px body rows.
      expect(tester.getSize(table).height, 45 + 52 * 2);
      expect(
        tester.getCenter(find.text('Value')).dy - tester.getTopLeft(table).dy,
        22,
      );
      expect(tester.takeException(), isNull);

      // The surface variant's last row merges lastBodyRow over bodyRow, so
      // exactly one of the three rendered dividers is suppressed.
      final dividers = tester
          .widgetList<Box>(
            find.descendant(of: table, matching: find.byType(Box)),
          )
          .map(
            (box) =>
                (box.styleSpec?.spec.foregroundDecoration as BoxDecoration?)
                    ?.border,
          )
          .whereType<Border>()
          .map((border) => border.bottom.style)
          .toList();
      expect(dividers, hasLength(3));
      expect(
        dividers.where((style) => style == BorderStyle.none),
        hasLength(1),
      );
      expect(dividers.last, BorderStyle.none);
    });

    for (final (size, rowHeight) in const [
      (FortalDataTableSize.size1, 40.0 + 1 + 44.0),
      (FortalDataTableSize.size2, 44.0 + 1 + 52.0),
      (FortalDataTableSize.size3, 48.0 + 1 + 60.0),
    ]) {
      testWidgets(
        '${size.name} keeps its specified row height with selection',
        (tester) async {
          await _pumpSelectableTable(tester, size: size);

          final table = find.byWidgetPredicate((widget) => widget is Table);
          expect(tester.getSize(table).height, rowHeight);
        },
      );
    }

    testWidgets('the selection target tracks the column at any scaling', (
      tester,
    ) async {
      await _pumpSelectableTable(tester, scaling: .percent90);

      // Flutter's Table lays every cell out at a tight width, so a target
      // wider than the column would be silently clamped instead of honored.
      // At 90% the 44px column stops at the 40px touch target.
      expect(
        tester.getSize(find.byType(RemixCheckbox).first),
        const Size(40, 40),
      );
    });

    testWidgets('compact sortable headers retain a 40px target when scaled', (
      tester,
    ) async {
      RemixDataTableSort? sort;
      await tester.pumpWidget(
        FortalTheme(
          accent: .mar,
          scaling: .percent90,
          child: WidgetsApp(
            color: Colors.black,
            builder: (context, child) => Align(
              child: SizedBox(
                width: 400,
                child: FortalDataTable<String>(
                  size: .size1,
                  rows: const ['one'],
                  columns: [
                    RemixDataTableColumn<String>(
                      id: 'value',
                      label: 'Value',
                      sortable: true,
                      cellBuilder: (context, row) => Text(row),
                    ),
                  ],
                  onSortChanged: (value) => sort = value,
                ),
              ),
            ),
          ),
        ),
      );

      final header = tester.getRect(find.byType(Pressable));
      await tester.tapAt(header.center + const Offset(0, 19));
      expect(
        sort,
        const RemixDataTableSort(columnId: 'value', direction: .ascending),
      );
      expect(header.height, greaterThanOrEqualTo(40));
    });

    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      for (final variant in FortalDataTableVariant.values) {
        testWidgets(
          '${mode.name} ${variant.name} headers show an unclipped keyboard ring',
          (tester) async {
            final previous = FocusManager.instance.highlightStrategy;
            FocusManager.instance.highlightStrategy =
                FocusHighlightStrategy.automatic;
            addTearDown(
              () => FocusManager.instance.highlightStrategy = previous,
            );
            RemixDataTableSort? sort;
            await tester.pumpWidget(
              FortalTheme(
                accent: .mar,
                mode: mode,
                scaling: .percent90,
                child: WidgetsApp(
                  color: Colors.black,
                  pageRouteBuilder: <T>(settings, builder) =>
                      PageRouteBuilder<T>(
                        settings: settings,
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            builder(context),
                      ),
                  home: Align(
                    child: SizedBox(
                      width: 400,
                      child: FortalDataTable<String>(
                        size: .size1,
                        variant: variant,
                        rows: const ['one'],
                        columns: [
                          RemixDataTableColumn<String>(
                            id: 'value',
                            label: 'Value',
                            sortable: true,
                            cellBuilder: (context, row) => Text(row),
                          ),
                        ],
                        onSortChanged: (value) => sort = value,
                      ),
                    ),
                  ),
                ),
              ),
            );

            final header = find.byType(Pressable);
            final ring = find.descendant(
              of: header,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is CustomPaint && widget.foregroundPainter != null,
              ),
            );
            final before = tester.getRect(header);
            expect(ring, findsOneWidget);
            final idlePaint = tester.renderObject<RenderCustomPaint>(ring);
            expect(
              (Canvas canvas) =>
                  idlePaint.foregroundPainter!.paint(canvas, idlePaint.size),
              paintsNothing,
            );
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pumpAndSettle();
            expect(
              WidgetStateProvider.of(
                tester.element(find.text('Value')),
              )!.states,
              contains(WidgetState.focused),
            );
            expect(ring, findsOneWidget);
            expect(tester.getRect(header), before);

            final paint = tester.renderObject<RenderCustomPaint>(ring);
            expect(identical(paint, idlePaint), isTrue);
            final context = tester.element(header);
            final inset = FortalTokens.space2.resolve(context);
            final bounds = Offset.zero & paint.size;
            final content = RRect.fromRectAndRadius(
              bounds.deflate(inset),
              FortalTokens.radius2.resolve(context),
            );
            final outer = content.inflate(4);
            expect(bounds.contains(outer.outerRect.topLeft), isTrue);
            expect(bounds.contains(outer.outerRect.bottomRight), isTrue);
            expect(
              paint,
              paints..drrect(
                outer: outer,
                inner: content.inflate(2),
                color: FortalTokens.focus8.resolve(context),
              ),
            );

            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            expect(
              sort,
              const RemixDataTableSort(
                columnId: 'value',
                direction: .ascending,
              ),
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('cell content inherits the gray-12 body typography', (
      tester,
    ) async {
      late Color? inherited;
      late Color gray12;
      await tester.pumpWidget(
        FortalTheme(
          accent: .mar,
          child: WidgetsApp(
            color: Colors.black,
            builder: (context, child) {
              gray12 = MixScope.tokenOf(FortalTokens.gray12, context);

              return Align(
                child: SizedBox(
                  width: 400,
                  child: FortalDataTable<String>(
                    rows: const ['one'],
                    columns: [
                      RemixDataTableColumn<String>(
                        id: 'value',
                        label: 'Value',
                        cellBuilder: (context, row) => Builder(
                          builder: (context) {
                            inherited = DefaultTextStyle.of(
                              context,
                            ).style.color;

                            return Text(row);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      expect(inherited, gray12);
    });
  });
}

Future<void> _pumpSelectableTable(
  WidgetTester tester, {
  FortalDataTableSize size = .size2,
  FortalScaling scaling = .percent100,
}) async {
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      scaling: scaling,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) => Align(
          child: SizedBox(
            width: 400,
            child: FortalDataTable<String>.surface(
              size: size,
              rows: const ['one'],
              columns: [
                RemixDataTableColumn<String>(
                  id: 'value',
                  label: 'Value',
                  cellBuilder: (context, row) => Text(row),
                ),
              ],
              rowId: (row) => row,
              onSelectionChanged: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
}

Future<DataTableSpec> _resolve(
  WidgetTester tester,
  DataTableStyler style, {
  FortalScaling scaling = .percent100,
  Brightness brightness = Brightness.light,
  Set<WidgetState> states = const {},
}) async {
  late DataTableSpec result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: brightness == Brightness.dark ? .dark : .light,
      scaling: scaling,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) => WidgetStateProvider(
          states: states,
          child: Builder(
            builder: (context) {
              result = style.build(context).spec;

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    ),
  );

  return result;
}

typedef _Tokens = ({
  Color surface,
  Color gray6,
  Color gray7,
  Color gray10,
  Color gray12,
  Color accent9,
});

Future<_Tokens> _tokens(WidgetTester tester) async {
  late _Tokens result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: .light,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) {
          Color token(ColorToken value) => MixScope.tokenOf(value, context);
          result = (
            surface: token(FortalTokens.colorSurface),
            gray6: token(FortalTokens.gray6),
            gray7: token(FortalTokens.gray7),
            gray10: token(FortalTokens.gray10),
            gray12: token(FortalTokens.gray12),
            accent9: token(FortalTokens.accent9),
          );

          return const SizedBox.shrink();
        },
      ),
    ),
  );

  return result;
}

double _radius(BoxSpec box) => (box.decoration! as BoxDecoration).borderRadius!
    .resolve(TextDirection.ltr)
    .topLeft
    .x;

Color? _color(StyleSpec<BoxSpec> style) =>
    (style.spec.decoration as BoxDecoration?)?.color;
