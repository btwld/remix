import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';

const _openerKey = Key('opener');
const _panelKey = Key('panel');
const _screen = Size(800, 600);

final _panelStyle = BottomSheetStyler()
    .maxWidth(400)
    .divider(BoxStyler().height(1).color(const Color(0x00000000)))
    .onScrolledUnder(
      BottomSheetStyler().divider(BoxStyler().color(const Color(0xFF00FF00))),
    );

/// Pumps an app whose opener shows [sheet] on tap, and returns its focus
/// node, focused.
Future<FocusNode> _pumpOpener(
  WidgetTester tester,
  WidgetBuilder sheet, {
  bool reduceMotion = false,
  bool barrierDismissible = true,
  Curve curve = Curves.linear,
  Duration? reverseTransitionDuration,
  EdgeInsets padding = EdgeInsets.zero,
  ValueChanged<Object?>? onResult,
}) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final opener = FocusNode(debugLabel: 'opener');
  addTearDown(opener.dispose);

  await tester.pumpWidget(
    MixScope.empty(
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion, padding: padding),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Focus(
            focusNode: opener,
            child: GestureDetector(
              key: _openerKey,
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final result = await showRemixBottomSheet<Object?>(
                  context: context,
                  barrierDismissible: barrierDismissible,
                  barrierLabel: barrierDismissible ? 'Dismiss' : null,
                  curve: curve,
                  reverseTransitionDuration: reverseTransitionDuration,
                  builder: sheet,
                );
                onResult?.call(result);
              },
              child: const SizedBox(width: 100, height: 40),
            ),
          ),
        ),
      ),
    ),
  );
  opener.requestFocus();
  await tester.pump();

  return opener;
}

Widget _sheet(
  BuildContext context, {
  Widget? child,
  VoidCallback? onClose,
  BottomSheetStyler? style,
}) => RemixBottomSheet(
  key: _panelKey,
  title: 'Share',
  description: 'Send a copy',
  onClose: onClose ?? () => Navigator.pop(context, 'closed'),
  closeLabel: 'Close',
  style: style ?? _panelStyle,
  child: child ?? const SizedBox(height: 100),
);

Rect _panel(WidgetTester tester) => tester.getRect(find.byKey(_panelKey));

SemanticsNode _dialogNode(WidgetTester tester) {
  final root = tester
      .binding
      .renderViews
      .single
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  SemanticsNode? found;
  bool visit(SemanticsNode node) {
    if (node.getSemanticsData().role == SemanticsRole.dialog) found = node;
    node.visitChildren(visit);
    return true;
  }

  visit(root);
  return found!;
}

void main() {
  group('showRemixBottomSheet placement and motion', () {
    testWidgets('rests on the bottom edge, centred under its width cap', (
      tester,
    ) async {
      await _pumpOpener(tester, _sheet);
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      final panel = _panel(tester);
      expect(panel.bottom, _screen.height);
      expect(panel.width, 400);
      expect(panel.center.dx, _screen.width / 2);
    });

    testWidgets('rises by its own height plus 40 on the curve', (tester) async {
      await _pumpOpener(tester, _sheet);
      await tester.tap(find.byKey(_openerKey));
      await tester.pump();
      final restHeight = tester.getSize(find.byKey(_panelKey)).height;

      expect(_panel(tester).top, _screen.height + 40);
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        _panel(tester).top,
        moreOrLessEquals(_screen.height - restHeight + (restHeight + 40) / 2),
      );
      final fades = tester.widgetList<FadeTransition>(
        find.ancestor(
          of: find.byKey(_panelKey),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fades.where((fade) => fade.opacity.value < 1), isEmpty);
      await tester.pumpAndSettle();
      expect(_panel(tester).top, _screen.height - restHeight);
    });

    testWidgets('leaves on the flipped curve over the reverse duration', (
      tester,
    ) async {
      await _pumpOpener(
        tester,
        _sheet,
        curve: Curves.easeIn,
        reverseTransitionDuration: const Duration(milliseconds: 100),
      );
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();
      final height = _panel(tester).height;

      Navigator.of(tester.element(find.byKey(_panelKey))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 25));
      // FlippedCurve(easeIn) at a quarter of the way out hides
      // 1 - flipped(0.75) = easeIn(0.25) of the travel.
      expect(
        _panel(tester).top,
        moreOrLessEquals(
          _screen.height -
              height +
              Curves.easeIn.transform(.25) * (height + 40),
          epsilon: 0.01,
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byKey(_panelKey), findsNothing);
    });

    for (final curve in [Curves.linear, Curves.easeOutCubic]) {
      testWidgets('closing halfway through $curve reverses in place', (
        tester,
      ) async {
        final results = <Object?>[];
        final opener = await _pumpOpener(
          tester,
          _sheet,
          curve: curve,
          onResult: results.add,
        );
        await tester.tap(find.byKey(_openerKey));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        final top = _panel(tester).top;

        Navigator.of(tester.element(find.byKey(_panelKey))).pop('closed');
        await tester.pump();
        expect(_panel(tester).top, closeTo(top, 1));
        await tester.pump(const Duration(milliseconds: 50));
        expect(_panel(tester).top, greaterThan(top));
        await tester.pumpAndSettle();
        expect(find.byKey(_panelKey), findsNothing);
        expect(results, ['closed']);
        expect(opener.hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('appears at rest, named, on its first reduced-motion frame', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpOpener(tester, _sheet, reduceMotion: true);
      await tester.tap(find.byKey(_openerKey));
      await tester.pump();

      expect(_panel(tester).bottom, _screen.height);
      expect(find.bySemanticsLabel('Share'), findsWidgets);
      semantics.dispose();
    });

    testWidgets('keeps its content above the keyboard and the bottom inset', (
      tester,
    ) async {
      await _pumpOpener(
        tester,
        _sheet,
        padding: const EdgeInsets.only(bottom: 30),
      );
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      final panel = _panel(tester);
      final body = tester.getRect(find.byType(SingleChildScrollView));
      expect(panel.bottom, _screen.height);
      expect(panel.bottom - body.bottom, 30);
    });
  });

  group('RemixBottomSheet height', () {
    testWidgets('short content grows to minHeightFactor', (tester) async {
      await _pumpOpener(
        tester,
        (context) => _sheet(context, style: _panelStyle.minHeightFactor(.45)),
      );
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      expect(_panel(tester).height, _screen.height * .45);
    });

    testWidgets('tall content stops at maxHeightFactor and scrolls', (
      tester,
    ) async {
      await _pumpOpener(
        tester,
        (context) => _sheet(
          context,
          style: _panelStyle.maxHeightFactor(.5),
          child: const SizedBox(height: 2000),
        ),
      );
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      expect(_panel(tester).height, _screen.height * .5);
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
    });

    testWidgets('scrolledUnder styles apply only once the body scrolls', (
      tester,
    ) async {
      await _pumpOpener(
        tester,
        (context) => _sheet(
          context,
          style: _panelStyle.maxHeightFactor(.5),
          child: const SizedBox(height: 2000),
        ),
      );
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      Color? dividerColor() {
        final boxes = tester.widgetList<Container>(
          find.descendant(
            of: find.byKey(_panelKey),
            matching: find.byType(Container),
          ),
        );
        for (final box in boxes) {
          final decoration = box.decoration;
          if (box.constraints?.maxHeight == 1 && decoration is BoxDecoration) {
            return decoration.color;
          }
        }
        return null;
      }

      expect(dividerColor(), const Color(0x00000000));
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      scrollable.position.jumpTo(1);
      await tester.pump();
      expect(dividerColor(), const Color(0x00000000));
      scrollable.position.jumpTo(20);
      await tester.pump();
      expect(dividerColor(), const Color(0xFF00FF00));
      scrollable.position.jumpTo(0);
      await tester.pump();
      expect(dividerColor(), const Color(0x00000000));
    });
  });

  group('RemixBottomSheet modal behavior', () {
    testWidgets('a named dialog that hides the page, with a labelled close '
        'and no handle node', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpOpener(tester, _sheet);
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      final data = _dialogNode(tester).getSemanticsData();
      expect(data.label, 'Share');
      expect(data.flagsCollection.scopesRoute, isTrue);
      expect(data.flagsCollection.namesRoute, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close')),
        matchesSemantics(
          label: 'Close',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      final labels = <String>[];
      _dialogNode(tester).visitChildren((child) {
        void walk(SemanticsNode node) {
          labels.add(node.label);
          node.visitChildren((c) {
            walk(c);
            return true;
          });
        }

        walk(child);
        return true;
      });
      expect(labels.where((l) => l.isNotEmpty).toSet(), {
        'Share',
        'Send a copy',
        'Close',
      });
      semantics.dispose();
    });

    testWidgets('a semantic tap on close calls onClose once and leaves the '
        'route open', (tester) async {
      final semantics = tester.ensureSemantics();
      var closes = 0;
      await _pumpOpener(
        tester,
        (context) => _sheet(
          context,
          onClose: () {
            closes++;
          },
        ),
      );
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      tester.semantics.tap(find.semantics.byLabel('Close'));
      await tester.pumpAndSettle();
      expect(closes, 1);
      expect(find.byKey(_panelKey), findsOneWidget);
      semantics.dispose();
    });

    for (final opening in [true, false]) {
      testWidgets('Close keeps keyboard focus when the keyboard '
          '${opening ? 'opens' : 'closes'}', (tester) async {
        var calls = 0;
        await _pumpOpener(
          tester,
          (context) => _sheet(
            context,
            onClose: () {
              calls++;
              Navigator.pop(context);
            },
          ),
        );
        if (!opening)
          tester.view.viewInsets = const FakeViewPadding(bottom: 100);
        await tester.tap(find.byKey(_openerKey));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final close = FocusManager.instance.primaryFocus!;
        expect(
          find.ancestor(
            of: find.byElementPredicate((e) => e == close.context),
            matching: find.byType(RemixIconButton),
          ),
          findsOneWidget,
        );
        tester.view.viewInsets = FakeViewPadding(bottom: opening ? 100 : 0);
        await tester.pumpAndSettle();
        expect(close.hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(calls, 1);
        expect(find.byKey(_panelKey), findsNothing);
      });
    }

    testWidgets('Tab stays inside the sheet and focus returns to the opener', (
      tester,
    ) async {
      Object? result = 'pending';
      final opener = await _pumpOpener(
        tester,
        (context) =>
            _sheet(context, child: const Focus(child: SizedBox(height: 40))),
        onResult: (value) => result = value,
      );
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();
      expect(opener.hasFocus, isFalse);

      for (var i = 0; i < 5; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(opener.hasFocus, isFalse);
        final focused = FocusManager.instance.primaryFocus!.context!;
        expect(
          find.ancestor(
            of: find.byElementPredicate((e) => e == focused),
            matching: find.byKey(_panelKey),
          ),
          findsOneWidget,
        );
      }

      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(result, 'closed');
      expect(find.byKey(_panelKey), findsNothing);
      expect(opener.hasFocus, isTrue);
    });

    testWidgets('Escape and a barrier tap dismiss when dismissible', (
      tester,
    ) async {
      final results = <Object?>[];
      await _pumpOpener(tester, _sheet, onResult: results.add);

      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(_panelKey), findsNothing);

      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(_panelKey), findsNothing);
      expect(results, [null, null]);
    });

    testWidgets('Escape and a barrier tap do nothing when not dismissible', (
      tester,
    ) async {
      await _pumpOpener(tester, _sheet, barrierDismissible: false);
      await tester.tap(find.byKey(_openerKey));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(_panelKey), findsOneWidget);
    });

    testWidgets('a dismissible sheet needs a barrier label', (tester) async {
      await _pumpOpener(tester, _sheet);
      final context = tester.element(find.byKey(_openerKey));
      expect(
        () => showRemixBottomSheet<void>(context: context, builder: _sheet),
        throwsArgumentError,
      );
    });

    testWidgets('a standalone sheet needs a name', (tester) async {
      await tester.pumpWidget(
        MixScope.empty(
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: RemixBottomSheet(child: SizedBox()),
          ),
        ),
      );
      expect(tester.takeException(), isArgumentError);
    });
  });

  group('RemixBottomSheet layout', () {
    testWidgets('draws the handle only when showHandle is set', (tester) async {
      Widget sheet(bool showHandle) => MixScope.empty(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RemixBottomSheet(
            title: 'Share',
            showHandle: showHandle,
            style: BottomSheetStyler().handle(BoxStyler().size(36, 5)),
          ),
        ),
      );
      final handle = find.byWidgetPredicate(
        (w) => w is Container && w.constraints?.maxWidth == 36,
      );

      await tester.pumpWidget(sheet(true));
      expect(handle, findsOneWidget);
      await tester.pumpWidget(sheet(false));
      expect(handle, findsNothing);
    });
  });
}
