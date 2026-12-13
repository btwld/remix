import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';
import '../vanilla/support.dart' show contrastRatio;

Key _paneKey(int index) => ValueKey('pane-$index');

class _Host extends StatelessWidget {
  const _Host({
    super.key,
    this.initialSizes,
    this.highContrast = false,
    this.reduceMotion = false,
    this.direction = Axis.horizontal,
    this.style = const ResizablePanelsStyler.create(),
  });

  final List<double>? initialSizes;
  final bool highContrast;
  final bool reduceMotion;
  final Axis direction;
  final ResizablePanelsStyler style;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: SizedBox(
      width: direction == Axis.horizontal ? 481 : 200,
      height: direction == Axis.horizontal ? 240 : 481,
      child: FortalResizablePanels(
        semanticLabel: 'Mail',
        highContrast: highContrast,
        initialSizes: initialSizes,
        direction: direction,
        style: style,
        panels: [
          RemixResizablePanel(
            semanticLabel: 'Folders',
            minSize: 80,
            collapsible: true,
            child: Semantics(
              key: _paneKey(0),
              label: 'Inbox',
              child: const SizedBox.expand(),
            ),
          ),
          RemixResizablePanel(
            semanticLabel: 'Messages',
            minSize: 80,
            child: SizedBox.expand(key: _paneKey(1)),
          ),
        ],
      ),
    ),
  );
}

final _handle = find.byType(StyleBuilder<ResizableHandleSpec>);
final _inHandle = find.descendant(of: _handle, matching: find.byType(Stack));
final _target = find.ancestor(of: _handle, matching: find.byType(MouseRegion));

Color _token(WidgetTester tester, ColorToken token) =>
    token.resolve(tester.element(find.byType(_Host)));

ResizableHandleSpec _spec(WidgetTester tester) =>
    tester.resolvedSpecOf<ResizableHandleSpec>(_inHandle);

Color? _fill(StyleSpec<BoxSpec> box) =>
    (box.spec.decoration as BoxDecoration?)?.color;

double _opacity(StyleSpec<BoxSpec> box) =>
    box.widgetModifiers!.whereType<OpacityModifier>().single.opacity;

double _scaleY(StyleSpec<BoxSpec> box) => box.widgetModifiers!
    .whereType<TransformModifier>()
    .single
    .transform
    .storage[5];

double _paneExtent(WidgetTester tester, int index, {bool vertical = false}) {
  final size = tester
      .renderObject<RenderBox>(
        find
            .ancestor(
              of: find.byKey(_paneKey(index)),
              matching: find.byType(ClipRect),
            )
            .first,
      )
      .size;

  return vertical ? size.height : size.width;
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);

  return gesture;
}

/// Focuses the handle the way a keyboard user reaches it.
Future<void> _focusByKey(
  WidgetTester tester, {
  LogicalKeyboardKey acrossAxis = LogicalKeyboardKey.arrowUp,
}) async {
  Focus.of(tester.element(_inHandle)).requestFocus();
  await tester.pump();
  // An arrow across the axis is not the handle's; it only marks the
  // keyboard as the last input.
  await tester.sendKeyEvent(acrossAxis);
  await tester.pumpAndSettle();
}

double _critical(SpringDescription spring, double from, double to, double s) =>
    SpringSimulation(spring, from, to, 0).x(s);

void main() {
  testWidgets('the default cell: a 1px gray7 line in a 24px target, with the '
      'grip hidden', (tester) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(_Host));
    final built = fortalResizablePanelsStyle().build(context);
    final group = built.spec;
    expect(
      [
        ...?built.widgetModifiers,
        ...?group.container.widgetModifiers,
      ].whereType<ClipRectModifier>(),
      hasLength(1),
    );
    expect(group.handleExtent, 1);
    expect(group.handleHitExtent, 24);
    expect(
      group.resizeMotion,
      const SpringAnimationConfig(spring: FortalMotion.springSnappy),
    );
    expect(
      group.collapseMotion,
      const SpringAnimationConfig(spring: FortalMotion.springSmooth),
    );

    expect(_paneExtent(tester, 0), 240);
    expect(_paneExtent(tester, 1), 240);
    expect(tester.getSize(_target), const Size(24, 240));
    expect(tester.getSize(_target).width, greaterThanOrEqualTo(24));

    final spec = _spec(tester);
    expect(_fill(spec.container), _token(tester, FortalTokens.gray7));
    expect(spec.containerEffects?.outline, isNull);
    expect(spec.grip.spec.constraints, BoxConstraints.tight(const Size(4, 32)));
    expect(
      (spec.grip.spec.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(2),
    );
    expect(_fill(spec.grip), _token(tester, FortalTokens.gray8));
    expect(_opacity(spec.grip), 0);
    expect(_scaleY(spec.grip), 0.6);
  });

  testWidgets('hover turns the line gray8 and brings the grip in over 150ms', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(_target));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));

    final gray7 = _token(tester, FortalTokens.gray7);
    final gray8 = _token(tester, FortalTokens.gray8);
    final half = FortalMotion.easeStandard.transform(0.5);
    final midway = _spec(tester);
    expect(_fill(midway.container), Color.lerp(gray7, gray8, half));
    expect(_opacity(midway.grip), moreOrLessEquals(half, epsilon: 0.001));
    expect(
      _scaleY(midway.grip),
      moreOrLessEquals(0.6 + 0.4 * half, epsilon: 0.001),
    );

    await tester.pump(const Duration(milliseconds: 75));
    final shown = _spec(tester);
    expect(_fill(shown.container), gray8);
    expect(_fill(shown.grip), gray8);
    expect(_opacity(shown.grip), 1);
    expect(_scaleY(shown.grip), 1);
    // Four wide over a one pixel line: half a pixel toward the right, on
    // whole pixels.
    final grip = tester.getRect(
      find
          .descendant(
            of: _handle,
            matching: find.byWidgetPredicate(
              (widget) => widget is DecoratedBox || widget is ColoredBox,
            ),
          )
          .last,
    );
    final line = tester.getRect(_target).center.dx;
    expect(grip.left, line - 1.5);
    expect(grip.width, 4);
  });

  testWidgets('a drag turns the grip gray12 and follows the pointer', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(_target));
    await mouse.down(tester.getCenter(_target));
    await tester.pumpAndSettle();
    expect(_fill(_spec(tester).grip), _token(tester, FortalTokens.gray8));

    await mouse.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(_paneExtent(tester, 0), 280);
    await tester.pumpAndSettle();
    final dragged = _spec(tester);
    expect(_fill(dragged.container), _token(tester, FortalTokens.gray8));
    expect(_fill(dragged.grip), _token(tester, FortalTokens.gray12));
    expect(_opacity(dragged.grip), 1);
    await mouse.up();
  });

  testWidgets('keyboard focus draws the Fortal focus ring and shows the grip; '
      'a click does not', (tester) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    await _focusByKey(tester);

    final focused = _spec(tester);
    final outline = focused.containerEffects!.outline;
    expect(outline.color, _token(tester, FortalTokens.focus8));
    expect(outline.width, 2);
    expect(focused.containerEffects!.outlineOffset, 2);
    expect(_opacity(focused.grip), 1);
    expect(_scaleY(focused.grip), 1);

    await tester.tapAt(tester.getCenter(_target));
    await tester.pumpAndSettle();
    expect(_spec(tester).containerEffects?.outline, isNull);
  });

  testWidgets('a hidden pane clears the line and shows the restore tab inside '
      'the target', (tester) async {
    await tester.pumpRemixApp(const _Host(initialSizes: [0, 1]), accent: .orla);
    await tester.pumpAndSettle();
    final spec = _spec(tester);
    expect(_fill(spec.container), const Color(0x00000000));

    final tab = spec.restore.spec;
    final decoration = tab.decoration! as BoxDecoration;
    expect(tab.constraints, BoxConstraints.tight(const Size(18, 40)));
    expect(decoration.color, _token(tester, FortalTokens.gray2));
    expect(decoration.borderRadius, BorderRadius.circular(9));
    expect(
      (decoration.border! as Border).top.color,
      _token(tester, FortalTokens.gray7),
    );
    expect((decoration.border! as Border).top.width, 1);
    expect(
      decoration.boxShadow,
      FortalTokens.shadow1.resolve(tester.element(find.byType(_Host))),
    );
    expect(spec.restoreGap, 5);
    expect(spec.restoreGap! + tab.constraints!.maxWidth, lessThanOrEqualTo(24));
    expect(spec.restoreIcon.spec.size, 14);
    expect(spec.restoreIcon.spec.color, _token(tester, FortalTokens.gray11));

    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(_target));
    await tester.pumpAndSettle();
    final hovered = _spec(tester);
    expect(_fill(hovered.container), const Color(0x00000000));
    expect(
      ((hovered.restore.spec.decoration! as BoxDecoration).border! as Border)
          .top
          .color,
      _token(tester, FortalTokens.gray8),
    );
    expect(hovered.restoreIcon.spec.color, _token(tester, FortalTokens.gray12));

    await tester.tapAt(tester.getCenter(_target));
    await tester.pumpAndSettle();
    expect(_paneExtent(tester, 0), 80);
  });

  for (final dark in [false, true]) {
    final name = dark ? 'dark' : 'light';
    testWidgets('$name: the focus ring and the restore chevron hold their '
        'contrast', (tester) async {
      await tester.pumpRemixApp(
        const _Host(initialSizes: [0, 1]),
        accent: .orla,
        mode: dark ? .dark : .light,
      );
      await tester.pumpAndSettle();
      for (final surface in [FortalTokens.gray1, FortalTokens.gray2]) {
        expect(
          contrastRatio(
            _token(tester, FortalTokens.focus8),
            _token(tester, surface),
          ),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio(
            _spec(tester).restoreIcon.spec.color!,
            _token(tester, surface),
          ),
          greaterThanOrEqualTo(3),
        );
      }
    });

    testWidgets('$name: high contrast lifts the line, the grip and the tab '
        'edge to 3:1', (tester) async {
      for (final viaTheme in [false, true]) {
        for (final collapsed in [false, true]) {
          await tester.pumpRemixApp(
            _Host(
              key: ValueKey((viaTheme, collapsed)),
              initialSizes: collapsed ? const [0, 1] : null,
              highContrast: !viaTheme,
            ),
            accent: .orla,
            mode: dark ? .dark : .light,
            highContrast: viaTheme ? true : null,
          );
          await tester.pumpAndSettle();
          final reason = viaTheme ? 'theme switch' : 'family flag';
          final mouse = await _mouse(tester);
          for (final surface in [FortalTokens.gray1, FortalTokens.gray2]) {
            final under = _token(tester, surface);
            final rest = _spec(tester);
            if (collapsed) {
              final edge =
                  ((rest.restore.spec.decoration! as BoxDecoration).border!
                          as Border)
                      .top
                      .color;
              expect(
                contrastRatio(edge, under),
                greaterThanOrEqualTo(3),
                reason: reason,
              );
              expect(
                contrastRatio(rest.restoreIcon.spec.color!, under),
                greaterThanOrEqualTo(3),
                reason: reason,
              );
            } else {
              expect(
                contrastRatio(_fill(rest.container)!, under),
                greaterThanOrEqualTo(3),
                reason: reason,
              );
            }
          }
          if (!collapsed) {
            await mouse.moveTo(tester.getCenter(_target));
            await tester.pumpAndSettle();
            final hovered = _spec(tester);
            await mouse.down(tester.getCenter(_target));
            await mouse.moveBy(const Offset(8, 0));
            await tester.pumpAndSettle();
            final dragged = _spec(tester);
            await mouse.up();
            for (final surface in [FortalTokens.gray1, FortalTokens.gray2]) {
              final under = _token(tester, surface);
              for (final color in [
                _fill(hovered.container)!,
                _fill(hovered.grip)!,
                _fill(dragged.container)!,
                _fill(dragged.grip)!,
              ]) {
                expect(
                  contrastRatio(color, under),
                  greaterThanOrEqualTo(3),
                  reason: reason,
                );
              }
            }
          }
          await mouse.removePointer();
        }
      }
    });
  }

  testWidgets('an arrow key glides the panes on the snappy spring', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    await _focusByKey(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();

    const lead = 1 / 60;
    for (final ms in [32, 64, 96]) {
      await tester.pump(const Duration(milliseconds: 32));
      expect(
        _paneExtent(tester, 0),
        moreOrLessEquals(
          _critical(FortalMotion.springSnappy, 240, 256, lead + ms / 1000),
          epsilon: 0.02,
        ),
        reason: '$ms ms',
      );
    }
    await tester.pumpAndSettle();
    expect(_paneExtent(tester, 0), moreOrLessEquals(256, epsilon: 0.01));
  });

  testWidgets('Enter hides the pane on the smooth spring; it comes back with '
      'semantics from the first frame', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    await _focusByKey(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    const lead = 1 / 60;
    for (final ms in [48, 96, 144]) {
      await tester.pump(const Duration(milliseconds: 48));
      expect(
        _paneExtent(tester, 0),
        moreOrLessEquals(
          _critical(FortalMotion.springSmooth, 240, 0, lead + ms / 1000),
          epsilon: 0.02,
        ),
        reason: '$ms ms',
      );
    }
    await tester.pumpAndSettle();
    expect(_paneExtent(tester, 0), 0);
    expect(find.semantics.byLabel('Inbox'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.semantics.byLabel('Inbox'), findsOne);
    expect(_paneExtent(tester, 0), lessThan(20));
    await tester.pumpAndSettle();
    expect(_paneExtent(tester, 0), moreOrLessEquals(240, epsilon: 0.01));
    semantics.dispose();
  });

  testWidgets('reduced motion moves the panes at once, with semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpRemixApp(
      const _Host(initialSizes: [0, 1], reduceMotion: true),
      accent: .orla,
    );
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Inbox'), findsNothing);

    tester.semantics.performAction(
      find.semantics.byLabel('Folders'),
      SemanticsAction.expand,
    );
    await tester.pump();
    expect(_paneExtent(tester, 0), 80);
    expect(find.semantics.byLabel('Inbox'), findsOne);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    Focus.of(tester.element(_inHandle)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_paneExtent(tester, 0), 96);
    semantics.dispose();
  });

  testWidgets('the handle is one adjustable node named after its pane', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();

    expect(find.semantics.byLabel('Mail'), findsOne);
    final node = find.semantics.byLabel('Folders').evaluate().single;
    expect(
      node,
      matchesSemantics(
        isSlider: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasExpandedState: true,
        isExpanded: true,
        label: 'Folders',
        value: '50%',
        increasedValue: '53%',
        decreasedValue: '47%',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('right-to-left mirrors the panes, the arrows and the restore '
      'tab', (tester) async {
    await tester.pumpRemixApp(
      const _Host(initialSizes: [1, 3]),
      accent: .orla,
      textDirection: TextDirection.rtl,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(_paneKey(0))).dx,
      greaterThan(tester.getTopLeft(find.byKey(_paneKey(1))).dx),
    );

    await _focusByKey(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_paneExtent(tester, 0), moreOrLessEquals(136, epsilon: 0.01));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final group = tester.getRect(find.byType(_Host));
    final tab = tester.getRect(
      find.descendant(
        of: _handle,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Box &&
              widget.styleSpec?.spec.constraints?.maxWidth == 18,
        ),
      ),
    );
    expect(tab.right, group.right - 5);
  });

  testWidgets('a vertical group turns the handle', (tester) async {
    await tester.pumpRemixApp(
      const _Host(direction: Axis.vertical),
      accent: .orla,
    );
    await tester.pumpAndSettle();
    expect(_paneExtent(tester, 0, vertical: true), 240);
    expect(tester.getSize(_target), const Size(200, 24));

    await _focusByKey(tester, acrossAxis: LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(
      _paneExtent(tester, 0, vertical: true),
      moreOrLessEquals(256, epsilon: 0.01),
    );
  });

  testWidgets('a caller can merge plain insets onto the frame and the grip', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      _Host(
        style: ResizablePanelsStyler()
            .padding(.all(4))
            .handle(
              ResizableHandleStyler().grip(BoxStyler().wrap(.padding(.all(1)))),
            ),
      ),
      accent: .orla,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_paneExtent(tester, 0), 236);
  });

  testWidgets('removing the group mid-glide leaves no ticker', (tester) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    await _focusByKey(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(tester.hasRunningAnimations, isFalse);
  });
}
