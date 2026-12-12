import 'dart:ui' show SemanticsRole, Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart';

const _nodes = [
  NakedTreeNode(
    value: 'src',
    semanticLabel: 'src',
    children: [
      NakedTreeNode(
        value: 'components',
        semanticLabel: 'components',
        children: [
          NakedTreeNode(value: 'button', semanticLabel: 'button.dart'),
          NakedTreeNode(value: 'dialog', semanticLabel: 'dialog.dart'),
        ],
      ),
      NakedTreeNode(value: 'app', semanticLabel: 'app.dart'),
    ],
  ),
  NakedTreeNode(value: 'readme', semanticLabel: 'README.md'),
  NakedTreeNode(value: 'secret', semanticLabel: 'secret.env', enabled: false),
  NakedTreeNode(value: 'pubspec', semanticLabel: 'pubspec.yaml'),
];

class _Harness extends StatefulWidget {
  const _Harness({
    this.nodes = _nodes,
    this.expanded = const {},
    this.selected,
    this.acceptExpansion = true,
    this.selectable = true,
    this.expandable = true,
    this.groupBuilder,
    this.direction = TextDirection.ltr,
  });

  final List<NakedTreeNode<String>> nodes;
  final Set<String> expanded;
  final String? selected;
  final bool acceptExpansion;
  final bool selectable;
  final bool expandable;
  final NakedTreeGroupBuilder<String>? groupBuilder;
  final TextDirection direction;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late Set<String> expanded = widget.expanded;
  late String? selected = widget.selected;
  final calls = <String>[];
  final states = <String, NakedTreeItemState<String>>{};

  void setExpanded(Set<String> next) => setState(() => expanded = next);

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => Directionality(
        textDirection: widget.direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 240,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Focus(child: Text('Before')),
                NakedTree<String>(
                  nodes: widget.nodes,
                  semanticLabel: 'Files',
                  expanded: expanded,
                  selected: selected,
                  groupBuilder: widget.groupBuilder,
                  onExpandedChanged: widget.expandable
                      ? (next) {
                          calls.add('expanded ${(next.toList()..sort())}');
                          if (widget.acceptExpansion) {
                            setState(() => expanded = next);
                          }
                        }
                      : null,
                  onSelected: widget.selectable
                      ? (value) {
                          calls.add('selected $value');
                          setState(() => selected = value);
                        }
                      : null,
                  itemBuilder: (context, state) {
                    states[state.value] = state;
                    return SizedBox(
                      height: 30,
                      child: Text('${state.node.semanticLabel} row'),
                    );
                  },
                ),
                const Focus(child: Text('After')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

_HarnessState _state(WidgetTester tester) =>
    tester.state<_HarnessState>(find.byType(_Harness));

String? _focusedLabel(WidgetTester tester) {
  final primary = FocusManager.instance.primaryFocus;
  for (final element in find.textContaining(' row').evaluate()) {
    if (identical(Focus.of(element), primary)) {
      return (element.widget as Text).data!.replaceAll(' row', '');
    }
  }
  return null;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

Future<void> _enter(WidgetTester tester) async {
  Focus.of(tester.element(find.text('Before'))).requestFocus();
  await tester.pump();
  await _key(tester, LogicalKeyboardKey.tab);
}

Future<void> _focusDialogFromReadme(WidgetTester tester) async {
  await tester.pumpWidget(
    const _Harness(expanded: {'src', 'components'}, selected: 'readme'),
  );
  await _enter(tester);
  expect(_focusedLabel(tester), 'README.md');
  await _key(tester, LogicalKeyboardKey.keyD);
  expect(_focusedLabel(tester), 'dialog.dart');
}

SemanticsNode _rowNode(WidgetTester tester, String label) =>
    tester.getSemantics(find.text('$label row'));

void main() {
  testWidgets('is one Tab stop entered at the first row', (tester) async {
    await tester.pumpWidget(const _Harness());
    await _enter(tester);
    expect(_focusedLabel(tester), 'src');

    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedLabel(tester), 'README.md');

    await _key(tester, LogicalKeyboardKey.tab);
    expect(
      FocusManager.instance.primaryFocus,
      Focus.of(tester.element(find.text('After'))),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await _key(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(_focusedLabel(tester), 'src', reason: 'nothing is selected');
    expect(_state(tester).calls, isEmpty);
  });

  testWidgets('enters at the selected row when it is visible', (tester) async {
    await tester.pumpWidget(const _Harness(expanded: {'src'}, selected: 'app'));
    await _enter(tester);
    expect(_focusedLabel(tester), 'app.dart');
  });

  testWidgets('Up, Down, Home and End skip disabled rows without selecting', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await _enter(tester);

    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedLabel(tester), 'pubspec.yaml');

    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedLabel(tester), 'pubspec.yaml', reason: 'no wrap');

    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focusedLabel(tester), 'README.md');

    await _key(tester, LogicalKeyboardKey.end);
    expect(_focusedLabel(tester), 'pubspec.yaml');

    await _key(tester, LogicalKeyboardKey.home);
    expect(_focusedLabel(tester), 'src');
    expect(_state(tester).calls, isEmpty);
  });

  testWidgets('Right expands, then enters; Left leaves, then collapses', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await _enter(tester);

    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_state(tester).calls, ['expanded [src]']);
    expect(_focusedLabel(tester), 'src');
    expect(find.text('app.dart row'), findsOneWidget);

    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedLabel(tester), 'components');
    expect(_state(tester).calls, hasLength(1));

    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedLabel(tester), 'button.dart');

    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedLabel(tester), 'button.dart', reason: 'a leaf stays');

    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focusedLabel(tester), 'components');

    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_state(tester).calls.last, 'expanded [src]');
    expect(_focusedLabel(tester), 'components');
    expect(find.text('button.dart row'), findsNothing);

    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focusedLabel(tester), 'src');

    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedLabel(tester), 'app.dart');

    await _key(tester, LogicalKeyboardKey.arrowLeft);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_state(tester).calls.last, 'expanded []');
    expect(_focusedLabel(tester), 'src');
    expect(_state(tester).calls, isNot(contains(startsWith('selected'))));
  });

  testWidgets('Right and Left swap under right-to-left text', (tester) async {
    await tester.pumpWidget(const _Harness(direction: TextDirection.rtl));
    await _enter(tester);

    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_state(tester).calls, isEmpty);

    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_state(tester).calls, ['expanded [src]']);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_focusedLabel(tester), 'components');
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_focusedLabel(tester), 'src');
  });

  testWidgets('Enter and Space select, then toggle a branch', (tester) async {
    await tester.pumpWidget(const _Harness());
    await _enter(tester);

    await _key(tester, LogicalKeyboardKey.enter);
    expect(_state(tester).calls, ['selected src', 'expanded [src]']);

    await _key(tester, LogicalKeyboardKey.space);
    expect(
      _state(tester).calls.sublist(2),
      ['expanded []'],
      reason: 'the selected value is not proposed again',
    );

    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.space);
    expect(_state(tester).calls.last, 'selected readme');
    expect(_state(tester).states['readme']!.isSelected, isTrue);
    expect(_state(tester).states['src']!.isSelected, isFalse);
  });

  testWidgets('a tap focuses, selects and toggles', (tester) async {
    await tester.pumpWidget(const _Harness());
    await tester.tap(find.text('src row'));
    await tester.pump();
    expect(_focusedLabel(tester), 'src');
    expect(_state(tester).calls, ['selected src', 'expanded [src]']);

    await tester.tap(find.text('secret.env row'));
    await tester.pump();
    expect(_state(tester).calls, hasLength(2), reason: 'disabled row');
    expect(_focusedLabel(tester), 'src');
  });

  testWidgets('a declined expansion keeps the branch and focus', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(acceptExpansion: false));
    await _enter(tester);

    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_state(tester).calls, ['expanded [src]', 'expanded [src]']);
    expect(_focusedLabel(tester), 'src');
    expect(find.text('app.dart row'), findsNothing);
    expect(_state(tester).states['src']!.isExpanded, isFalse);
  });

  testWidgets('without callbacks rows only move focus', (tester) async {
    await tester.pumpWidget(
      const _Harness(selectable: false, expandable: false),
    );
    await _enter(tester);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(find.text('app.dart row'), findsNothing);
    expect(_focusedLabel(tester), 'src');
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedLabel(tester), 'README.md');
  });

  testWidgets('focus moves to the nearest visible ancestor on collapse', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(expanded: {'src', 'components'}));
    await tester.tap(find.text('dialog.dart row'));
    await tester.pump();
    expect(_focusedLabel(tester), 'dialog.dart');

    _state(tester).setExpanded({'src'});
    await tester.pump();
    expect(_focusedLabel(tester), 'components');

    _state(tester).setExpanded({'components'});
    await tester.pump();
    expect(_focusedLabel(tester), 'src');
    expect(_state(tester).calls, ['selected dialog']);
  });

  testWidgets('collapsing a branch preserves selection outside it', (
    tester,
  ) async {
    await _focusDialogFromReadme(tester);

    _state(tester).setExpanded({'src'});
    await tester.pumpAndSettle();
    expect(find.text('dialog.dart row'), findsNothing);
    expect(_focusedLabel(tester), 'components');
    final branch = _rowNode(tester, 'components').getSemanticsData();
    expect(branch.flagsCollection.isExpanded, Tristate.isFalse);
    expect(branch.flagsCollection.isFocused, Tristate.isTrue);
    expect(_state(tester).states['readme']!.isSelected, isTrue);
    expect(_state(tester).calls, isEmpty);
  });

  for (final (parentEnabled, target) in [
    (true, 'components'),
    (false, 'src'),
  ]) {
    testWidgets('removing the focused leaf returns focus to $target', (
      tester,
    ) async {
      await _focusDialogFromReadme(tester);

      await tester.pumpWidget(
        _Harness(
          nodes: [
            NakedTreeNode(
              value: 'src',
              semanticLabel: 'src',
              children: [
                NakedTreeNode(
                  value: 'components',
                  semanticLabel: 'components',
                  enabled: parentEnabled,
                  children: const [
                    NakedTreeNode(
                      value: 'button',
                      semanticLabel: 'button.dart',
                    ),
                  ],
                ),
              ],
            ),
            ..._nodes.skip(1),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('dialog.dart row'), findsNothing);
      expect(_focusedLabel(tester), target);
      expect(
        _rowNode(tester, target).getSemanticsData().flagsCollection.isFocused,
        Tristate.isTrue,
      );
      expect(_state(tester).states['readme']!.isSelected, isTrue);

      // Only fall back to the selected row once the branch is gone.
      await tester.pumpWidget(_Harness(nodes: _nodes.skip(1).toList()));
      await tester.pumpAndSettle();
      expect(_focusedLabel(tester), 'README.md');
      expect(_state(tester).calls, isEmpty);
    });
  }

  testWidgets('type-ahead moves to the next row starting with the letter', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(expanded: {'src'}));
    await _enter(tester);

    await _key(tester, LogicalKeyboardKey.keyP);
    expect(_focusedLabel(tester), 'pubspec.yaml');
    await _key(tester, LogicalKeyboardKey.keyA);
    expect(_focusedLabel(tester), 'app.dart', reason: 'wraps around');
    await _key(tester, LogicalKeyboardKey.keyS);
    expect(_focusedLabel(tester), 'src', reason: 'skips disabled secret.env');
    await _key(tester, LogicalKeyboardKey.keyZ);
    expect(_focusedLabel(tester), 'src');
    expect(_state(tester).calls, isEmpty);
  });

  testWidgets('rows report depth, position, set size and parent', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(expanded: {'src', 'components'}));
    final states = _state(tester).states;

    expect(
      [
        for (final value in ['src', 'components', 'dialog', 'app', 'pubspec'])
          (
            states[value]!.depth,
            states[value]!.position,
            states[value]!.setSize,
            states[value]!.parent,
          ),
      ],
      [
        (1, 1, 4, null),
        (2, 1, 2, 'src'),
        (3, 2, 2, 'components'),
        (2, 2, 2, 'src'),
        (1, 4, 4, null),
      ],
    );
    expect(states['src']!.isExpanded, isTrue);
    expect(states['secret']!.isDisabled, isTrue);

    final scoped = NakedTreeItemState.maybeOf(
      tester.element(find.text('app.dart row')),
    );
    expect(scoped?.value, 'app');
    expect(
      NakedTreeItemState.maybeOf(tester.element(find.text('Before'))),
      isNull,
    );
  });

  testWidgets('a group builder wraps children that stay inert collapsed', (
    tester,
  ) async {
    final groups = <String, bool>{};
    await tester.pumpWidget(
      _Harness(
        groupBuilder: (context, state, children) {
          groups[state.parent] = state.isExpanded;
          return children;
        },
      ),
    );
    expect(groups, {'src': false, 'components': false});
    expect(find.text('app.dart row'), findsOneWidget);
    expect(find.text('app.dart row').hitTestable(), findsNothing);

    await tester.tap(find.text('app.dart row'), warnIfMissed: false);
    await tester.pump();
    expect(_state(tester).calls, isEmpty);

    await _enter(tester);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focusedLabel(tester), 'README.md', reason: 'hidden rows skipped');

    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('app.dart'), findsNothing);
    handle.dispose();

    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(groups['src'], isTrue);
    expect(groups['components'], isFalse);
    await tester.tap(find.text('app.dart row'));
    await tester.pump();
    expect(_state(tester).calls.last, 'selected app');
  });

  group('semantics', () {
    testWidgets('nest lists and expose row state and actions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(const _Harness(selected: 'readme'));

      final tree = tester.getSemantics(find.bySemanticsLabel('Files'));
      expect(tree.role, SemanticsRole.list);
      expect(tree.label, 'Files');

      final src = _rowNode(tester, 'src');
      final item = src.parent!;
      expect(item.role, SemanticsRole.listItem);
      expect(item.parent, tree);
      expect(src.label, 'src');
      final srcData = src.getSemanticsData();
      expect(srcData.flagsCollection.isExpanded, Tristate.isFalse);
      expect(srcData.flagsCollection.isSelected, Tristate.isFalse);
      expect(srcData.hasAction(SemanticsAction.tap), isTrue);
      expect(srcData.hasAction(SemanticsAction.expand), isTrue);
      expect(srcData.hasAction(SemanticsAction.collapse), isFalse);
      expect(item.childrenCount, 1, reason: 'no group while collapsed');

      final readme = _rowNode(tester, 'README.md').getSemanticsData();
      expect(readme.flagsCollection.isSelected, Tristate.isTrue);
      expect(readme.flagsCollection.isExpanded, Tristate.none);
      expect(readme.hasAction(SemanticsAction.expand), isFalse);

      final secret = _rowNode(tester, 'secret.env').getSemanticsData();
      expect(secret.flagsCollection.isEnabled, Tristate.isFalse);
      expect(secret.hasAction(SemanticsAction.tap), isFalse);

      tester.semantics.performAction(
        find.semantics.byLabel('src'),
        SemanticsAction.expand,
      );
      await tester.pump();
      expect(_state(tester).calls, ['expanded [src]']);

      final expandedSrc = _rowNode(tester, 'src');
      final expandedData = expandedSrc.getSemanticsData();
      expect(expandedData.flagsCollection.isExpanded, Tristate.isTrue);
      expect(expandedData.hasAction(SemanticsAction.collapse), isTrue);
      final group = _rowNode(tester, 'app.dart').parent!.parent!;
      expect(group.role, SemanticsRole.list);
      expect(group.parent, expandedSrc.parent);
      expect(group.childrenCount, 2);

      tester.semantics.tap(find.semantics.byLabel('app.dart'));
      await tester.pump();
      expect(_state(tester).calls.last, 'selected app');
      expect(_focusedLabel(tester), 'app.dart');
      handle.dispose();
    });

    testWidgets('omit the selected state when rows cannot be selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(const _Harness(selectable: false));
      final data = _rowNode(tester, 'README.md').getSemanticsData();
      expect(data.flagsCollection.isSelected, Tristate.none);
      handle.dispose();
    });
  });
}
