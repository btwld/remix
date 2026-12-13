import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/test_helpers.dart';
import '../vanilla/support.dart' show contrastRatio;

const _nodes = [
  RemixTreeNode(
    value: 'src',
    label: 'src',
    children: [
      RemixTreeNode(
        value: 'components',
        label: 'components',
        children: [RemixTreeNode(value: 'button', label: 'button.dart')],
      ),
      RemixTreeNode(value: 'app', label: 'app.dart'),
    ],
  ),
  RemixTreeNode(value: 'readme', label: 'README'),
];

class _Host extends StatefulWidget {
  const _Host({super.key, this.expanded = const {}, this.highContrast = false});

  final Set<String> expanded;
  final bool highContrast;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late Set<String> expanded = widget.expanded;
  String? selected;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    child: FortalTreeView<String>(
      semanticLabel: 'Files',
      highContrast: widget.highContrast,
      nodes: _nodes,
      expanded: expanded,
      onExpandedChanged: (next) => setState(() => expanded = next),
      selected: selected,
      onSelected: (value) => setState(() => selected = value),
    ),
  );
}

final _growing = find.byWidgetPredicate(
  (widget) => widget is Align && widget.heightFactor != null,
);

Color _token(WidgetTester tester, ColorToken token) =>
    token.resolve(tester.element(find.byType(_Host)));

TreeViewItemSpec _row(WidgetTester tester, String label) =>
    tester.resolvedSpecOf<TreeViewItemSpec>(find.text(label));

BoxDecoration _frame(WidgetTester tester) =>
    tester
            .widgetList<Box>(
              find.ancestor(of: find.text('src'), matching: find.byType(Box)),
            )
            .last
            .styleSpec!
            .spec
            .decoration!
        as BoxDecoration;

TreeViewSpec _treeSpec(WidgetTester tester, {bool highContrast = false}) =>
    fortalTreeViewStyle(
      highContrast: highContrast,
    ).build(tester.element(find.byType(_Host))).spec;

void main() {
  testWidgets('the default cell: 36px rows, 18px steps, a 16px frame', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      const _Host(expanded: {'src', 'components'}),
      accent: .orla,
    );
    await tester.pumpAndSettle();

    final frame = tester.getRect(find.byType(FortalTreeView<String>));
    final rows = [
      for (final label in ['src', 'components', 'button.dart', 'README'])
        tester.getRect(
          find.ancestor(of: find.text(label), matching: find.byType(Box)).first,
        ),
    ];
    // A 38px slot per row: 2px gap, 36px row. 1px edge and 6px padding above,
    // 8px padding and 1px edge below.
    expect(rows.first.top - frame.top, 7);
    expect(rows.first.left - frame.left, 9);
    expect(rows.first.height, 38);
    expect(rows[1].top, rows[0].bottom);
    expect(frame.bottom - rows.last.bottom, 9);
    final container = _row(tester, 'README').container.spec;
    expect(container.margin, const EdgeInsets.only(top: 2));
    expect(container.constraints?.maxHeight, 36);
    final src = tester.getTopLeft(find.text('src')).dx;
    expect(tester.getTopLeft(find.text('components')).dx - src, 18);
    expect(tester.getTopLeft(find.text('button.dart')).dx - src, 36);
    // 10px padding, 14px chevron, 8px, 16px icon, 8px.
    expect(src - rows.first.left, 56);

    final decoration = _frame(tester);
    expect(
      (decoration.border! as Border).top.color,
      _token(tester, FortalTokens.gray7),
    );
    expect(decoration.color, _token(tester, FortalTokens.gray2));
    expect(decoration.borderRadius, BorderRadius.circular(16));

    final rest = _row(tester, 'README');
    expect(rest.label.spec.style?.color, _token(tester, FortalTokens.gray11));
    expect(rest.label.spec.style?.fontSize, 13);
    expect(rest.icon.spec.icon, RemixIcons.file);
    expect(rest.icon.spec.color, _token(tester, FortalTokens.gray10));
    expect(rest.disclosure.spec.color, _token(tester, FortalTokens.gray10));
    expect(rest.guide.spec.decoration, isA<BoxDecoration>());
    expect(
      (rest.guide.spec.decoration! as BoxDecoration).color,
      _token(tester, FortalTokens.gray7),
    );

    final open = _row(tester, 'src');
    expect(open.icon.spec.icon, RemixIcons.folder);
    expect(open.icon.spec.color, _token(tester, FortalTokens.gray12));
    expect(
      _row(tester, 'components').icon.spec.color,
      _token(tester, FortalTokens.gray12),
    );

    await tester.pumpRemixApp(
      const _Host(key: ValueKey('collapsed')),
      accent: .orla,
    );
    await tester.pumpAndSettle();
    expect(
      _row(tester, 'src').icon.spec.color,
      _token(tester, FortalTokens.gray11),
    );
  });

  testWidgets('hover fills the row; selection lifts the label and glides', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(expanded: {'src'}), accent: .orla);
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('README')));
    await tester.pumpAndSettle();
    final hovered = _row(tester, 'README');
    expect(
      (hovered.container.spec.decoration! as BoxDecoration).color,
      _token(tester, FortalTokens.gray3),
    );
    expect(
      hovered.label.spec.style?.color,
      _token(tester, FortalTokens.gray12),
    );
    await mouse.removePointer();

    await tester.tap(find.text('app.dart'));
    await tester.pumpAndSettle();
    final selected = _row(tester, 'app.dart');
    expect(
      selected.label.spec.style?.color,
      _token(tester, FortalTokens.gray12),
    );
    expect(selected.icon.spec.color, _token(tester, FortalTokens.gray10));
    expect(
      (selected.container.spec.decoration as BoxDecoration?)?.color,
      isNull,
      reason: 'the shared fill draws the selection',
    );

    final fill = _treeSpec(tester).selection!.spec;
    expect(
      (fill.decoration! as BoxDecoration).color,
      _token(tester, FortalTokens.gray3),
    );
    expect(fill.margin, const EdgeInsets.only(top: 2));
    expect(
      (fill.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(10),
    );
  });

  testWidgets('focus-visible draws the Fortal focus ring', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    expect(_row(tester, 'src').containerEffects?.outline, isNull);

    Focus.of(tester.element(find.text('src'))).requestFocus();
    await tester.pumpAndSettle();
    final outline = _row(tester, 'src').containerEffects!.outline;
    expect(outline.color, _token(tester, FortalTokens.focus8));
    expect(outline.width, 2);
    expect(_row(tester, 'README').containerEffects?.outline, isNull);
  });

  for (final dark in [false, true]) {
    final name = dark ? 'dark' : 'light';
    testWidgets('$name: resting text and marks hold their contrast', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const _Host(expanded: {'src'}),
        accent: .orla,
        mode: dark ? .dark : .light,
      );
      await tester.pumpAndSettle();
      final surface = _token(tester, FortalTokens.gray2);
      final row = _row(tester, 'app.dart');
      expect(
        contrastRatio(row.label.spec.style!.color!, surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(row.disclosure.spec.color!, surface),
        greaterThanOrEqualTo(3),
      );
      expect(
        contrastRatio(row.icon.spec.color!, surface),
        greaterThanOrEqualTo(3),
      );
      expect(
        contrastRatio(_token(tester, FortalTokens.focus8), surface),
        greaterThanOrEqualTo(3),
      );
    });

    testWidgets('$name: high contrast lifts guides, frame and selection', (
      tester,
    ) async {
      for (final viaTheme in [false, true]) {
        await tester.pumpRemixApp(
          _Host(
            key: ValueKey(viaTheme),
            expanded: const {'src'},
            highContrast: !viaTheme,
          ),
          accent: .orla,
          mode: dark ? .dark : .light,
          highContrast: viaTheme ? true : null,
        );
        await tester.pumpAndSettle();
        final surface = _token(tester, FortalTokens.gray2);
        final guide =
            (_row(tester, 'app.dart').guide.spec.decoration! as BoxDecoration)
                .color!;
        expect(
          contrastRatio(guide, surface),
          greaterThanOrEqualTo(3),
          reason: viaTheme ? 'theme switch' : 'family flag',
        );
        final edge = (_frame(tester).border! as Border).top.color;
        expect(edge, _token(tester, FortalTokens.gray10));
        final context = tester.element(find.byType(_Host));
        final fill = fortalTreeViewStyle(
          highContrast: !viaTheme,
        ).build(context).spec.selection!.spec;
        final outline =
            ((fill.decoration! as BoxDecoration).border! as Border).top.color;
        expect(
          contrastRatio(outline, surface),
          greaterThanOrEqualTo(3),
          reason: 'the selected row is marked by more than a faint fill',
        );
      }
    });
  }

  testWidgets('rows enter on the spring with semantics from the first frame', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    await tester.tap(find.text('src'));
    await tester.pump();
    expect(find.semantics.byLabel('app.dart'), findsOne);
    final first = tester
        .getSize(
          find.ancestor(of: find.text('app.dart'), matching: _growing).first,
        )
        .height;
    expect(first, lessThan(0.1));

    await tester.pump(const Duration(milliseconds: 100));
    final grown = tester
        .getSize(
          find.ancestor(of: find.text('app.dart'), matching: _growing).first,
        )
        .height;
    // 38px slot; the smooth spring covers 0.521 of the way by 100ms.
    expect(grown, closeTo(38 * 0.521, 2));
    await tester.pumpAndSettle();
    expect(_growing, findsNothing);

    final spec = _treeSpec(tester);
    expect(
      spec.selectionMotion,
      const SpringAnimationConfig(spring: FortalMotion.springMorph),
    );
    expect(
      spec.disclosureMotion,
      const SpringAnimationConfig(spring: FortalMotion.springSnappy),
    );
    final motion = spec.rowMotion!;
    expect(
      motion.size,
      const SpringAnimationConfig(spring: FortalMotion.springSmooth),
    );
    expect(motion.enterOffset, -6);
    expect(motion.exitOffset, -4);
    expect(motion.stagger, const Duration(milliseconds: 35));
    expect(motion.maxStaggerSteps, 7);
    expect(motion.enter!.duration, const Duration(milliseconds: 150));
    expect(motion.exit!.duration, const Duration(milliseconds: 100));
    handle.dispose();
  });

  testWidgets('reduced motion shows rows at once, with semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpRemixApp(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: _Host(),
      ),
      accent: .orla,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('src'));
    await tester.pump();
    expect(find.semantics.byLabel('app.dart'), findsOne);
    expect(_growing, findsNothing);
    handle.dispose();
  });

  testWidgets('indentation mirrors under right-to-left text', (tester) async {
    await tester.pumpRemixApp(
      const _Host(expanded: {'src', 'components'}),
      accent: .orla,
      textDirection: TextDirection.rtl,
    );
    await tester.pumpAndSettle();
    final frame = tester.getRect(find.byType(FortalTreeView<String>));
    final src = tester.getTopRight(find.text('src')).dx;
    expect(frame.right - src, 9 + 56);
    expect(src - tester.getTopRight(find.text('button.dart')).dx, 36);
  });
}
