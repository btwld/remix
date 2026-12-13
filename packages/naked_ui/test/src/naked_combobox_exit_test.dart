import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart';
import 'package:naked_ui/src/utilities/web_semantics.dart';

import '../test_helpers.dart';

final class _Exit {
  VoidCallback? dismiss;
  int built = 0;
  Widget? view;
}

Future<void> _pump(
  WidgetTester tester,
  _Exit exit, {
  bool withExit = true,
  bool enabled = true,
  bool reduceMotion = false,
  Key? panelKey,
  GlobalKey? sceneKey,
  NakedComboboxExitBuilder? exitBuilder,
  Widget Function(Widget child)? transform,
  VoidCallback? onOpen,
  VoidCallback? onClose,
  ValueChanged<String>? onSelected,
}) {
  final combobox = NakedCombobox<String>(
    enabled: enabled,
    onOpen: onOpen,
    onClose: onClose,
    onSelected: onSelected,
    optionsBuilder: (value) => switch (value.text) {
      '' => const <String>[],
      'apr' => ['apricot'],
      _ => ['apple', 'apricot'],
    },
    exitBuilder: !withExit
        ? null
        : (context, view, dismiss) {
            exit.built++;
            exit.dismiss = dismiss;
            exit.view = view;
            return exitBuilder?.call(context, view, dismiss) ??
                Opacity(opacity: .5, child: view);
          },
    fieldBuilder: (context, state, controller, focusNode, submit) => SizedBox(
      width: 200,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onSubmitted: (_) => submit(),
      ),
    ),
    overlayBuilder: (context, options) => Material(
      key: panelKey,
      color: sceneKey == null ? null : const Color(0xFFFF0000),
      child: SizedBox(
        width: sceneKey == null ? null : 180,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              NakedComboboxOption<String>(
                value: option,
                semanticLabel: option,
                builder: (context, state, _) => Text(
                  state.isHighlighted ? 'hi:$option' : option,
                  key: ValueKey('option-$option'),
                ),
              ),
          ],
        ),
      ),
    ),
  );
  final body = Align(
    alignment: Alignment.topLeft,
    child: transform?.call(combobox) ?? combobox,
  );
  if (sceneKey == null) return tester.pumpMaterialWidget(body);
  return tester.pumpWidget(
    RepaintBoundary(
      key: sceneKey,
      child: MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: Scaffold(backgroundColor: Colors.white, body: body),
      ),
    ),
  );
}

Widget _markExit(BuildContext context, Widget view, VoidCallback dismiss) =>
    ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0xFF00FF00), BlendMode.srcIn),
      child: view,
    );

Offset _samplePoint(WidgetTester tester, Finder panel) =>
    tester.getBottomRight(panel) - const Offset(8, 4);

Future<int> _paintedPixel(
  WidgetTester tester,
  GlobalKey key,
  Offset point,
) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      return bytes.getUint32(
        (point.dy.floor() * image.width + point.dx.floor()) * 4,
      );
    } finally {
      image.dispose();
    }
  }))!;
}

Future<void> _open(WidgetTester tester, {bool settle = true}) async {
  await tester.tap(find.byType(TextField));
  await tester.enterText(find.byType(TextField), 'ap');
  if (settle) await tester.pump();
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pump();
}

/// Semantics nodes of shown overlay portal children, which the web keeps as
/// siblings of the page's node.
int _overlayNodes(WidgetTester tester) {
  var count = 0;
  bool visit(SemanticsNode node) {
    if (node.getSemanticsData().traversalChildIdentifier != null) count++;
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}

void main() {
  group('NakedCombobox exitBuilder on the web', () {
    setUp(() => debugNakedIsWeb = true);
    tearDown(() => debugNakedIsWeb = kIsWeb);

    testWidgets('with semantics, typing keeps the text and opens the list '
        'beside one overlay node, and closing holds no exit', (tester) async {
      final exit = _Exit();
      await _pump(tester, exit);
      await tester.tap(find.byType(TextField));
      for (final text in ['a', 'ap', 'apr']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.pump();
        await tester.pump();
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          text,
        );
        expect(find.byKey(const ValueKey('option-apricot')), findsOneWidget);
        // A second page-sized overlay sibling is what lets the web sort
        // reorder the page's node and take focus from the editor.
        expect(_overlayNodes(tester), 1);
      }
      expect(FocusManager.instance.primaryFocus, isNotNull);

      await _close(tester);
      expect(find.byKey(const ValueKey('option-apricot')), findsNothing);
      expect(exit.built, 0);
      expect(_overlayNodes(tester), 0);
    }, semanticsEnabled: true);

    testWidgets('without semantics the exit is held', (tester) async {
      final exit = _Exit();
      await _pump(tester, exit);
      await _open(tester);
      await _close(tester);
      expect(exit.built, greaterThan(0));
      expect(find.byKey(const ValueKey('option-apple')), findsOneWidget);
      exit.dismiss!();
      await tester.pump();
    }, semanticsEnabled: false);
  });

  group('NakedCombobox exitBuilder on native platforms', () {
    // These cases exercise the retained panel, including its semantics.
    // The web cases above cover immediate removal with semantics enabled.
    setUp(() => debugNakedIsWeb = false);
    tearDown(() => debugNakedIsWeb = kIsWeb);

    for (final reason in [
      'Escape',
      'selection',
      'empty results',
      'blur',
      'disable',
    ]) {
      testWidgets(
        '$reason paints the inert exit in the first dismissal frame',
        (tester) async {
          final exit = _Exit();
          final sceneKey = GlobalKey();
          final panelKey = GlobalKey();
          final option = find.byKey(const ValueKey('option-apple'));
          final editorFinder = find.byType(EditableText);
          Future<void> rebuild({required bool enabled}) => _pump(
            tester,
            exit,
            enabled: enabled,
            panelKey: panelKey,
            sceneKey: sceneKey,
            exitBuilder: _markExit,
          );
          await rebuild(enabled: true);
          await _open(tester, settle: false);
          final editor = tester.state<EditableTextState>(editorFinder);
          final before = editor.widget.controller.value;
          final focus = editor.widget.focusNode;
          final point = _samplePoint(tester, find.byKey(panelKey));
          expect(await _paintedPixel(tester, sceneKey, point), 0xFF0000FF);
          expect(exit.built, 0);
          expect(
            tester.semantics.simulatedAccessibilityTraversal().where(
              (node) => node.getSemanticsData().label == 'apple',
            ),
            hasLength(1),
          );

          switch (reason) {
            case 'Escape':
              await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            case 'selection':
              await tester.tap(option);
            case 'empty results':
              await tester.enterText(find.byType(TextField), '');
            case 'blur':
              FocusManager.instance.primaryFocus!.unfocus();
            case 'disable':
              await rebuild(enabled: false);
          }
          if (reason != 'disable') await tester.pump();

          expect(await _paintedPixel(tester, sceneKey, point), 0x00FF00FF);
          expect(find.byKey(panelKey), findsOneWidget);
          expect(
            tester.semantics.simulatedAccessibilityTraversal().where(
              (node) => node.getSemanticsData().label == 'apple',
            ),
            isEmpty,
          );
          expect(tester.state<EditableTextState>(editorFinder), same(editor));
          expect(editor.widget.focusNode, same(focus));
          expect(focus.hasFocus, reason != 'blur');
          expect(editor.widget.controller.value, switch (reason) {
            'selection' => const TextEditingValue(
              text: 'apple',
              selection: TextSelection.collapsed(offset: 5),
            ),
            'empty results' => const TextEditingValue(
              selection: TextSelection.collapsed(offset: 0),
            ),
            _ => before,
          });
          expect(tester.takeException(), isNull);
        },
        semanticsEnabled: true,
      );
    }

    testWidgets('rebuilds the last options view in the hiding frame, '
        'in the same place, until dismissed', (tester) async {
      final exit = _Exit();
      var closes = 0;
      await _pump(tester, exit, onClose: () => closes++);
      await _open(tester);
      final before = tester.getRect(find.byKey(const ValueKey('option-apple')));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(find.byKey(const ValueKey('option-apple')), findsOneWidget);
      expect(exit.built, greaterThan(0));
      expect(closes, 1);
      expect(
        tester.getRect(find.byKey(const ValueKey('option-apple'))),
        before,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('option-apple')), findsOneWidget);
      expect(closes, 1, reason: 'onClose reports the unmount, not the exit');

      exit.dismiss!();
      await tester.pump();
      expect(find.byKey(const ValueKey('option-apple')), findsNothing);
      exit.dismiss!();
      await tester.pump();
    });

    testWidgets('the entire exit result takes no pointer, focus or semantics', (
      tester,
    ) async {
      final exit = _Exit();
      final selected = <String>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await _pump(
        tester,
        exit,
        onSelected: selected.add,
        exitBuilder: (context, view, dismiss) => Focus(
          focusNode: focus,
          child: Semantics(
            label: 'exit wrapper',
            onTap: () => taps++,
            child: GestureDetector(onTap: () => taps++, child: view),
          ),
        ),
      );
      await _open(tester);
      await _close(tester);

      focus.requestFocus();
      await tester.tap(
        find.byKey(const ValueKey('option-apple')),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(selected, isEmpty);
      expect(taps, 0);
      expect(focus.hasFocus, isFalse);
      expect(find.bySemanticsLabel('apple'), findsNothing);
      expect(find.bySemanticsLabel('exit wrapper'), findsNothing);
      semantics.dispose();
    });

    testWidgets('reopen replaces the keyed exit without overlapping panels', (
      tester,
    ) async {
      final exit = _Exit();
      final panelKey = GlobalKey();
      var opened = 0;
      await _pump(tester, exit, panelKey: panelKey, onOpen: () => opened++);
      await _open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(find.text('hi:apricot'), findsOneWidget);
      await _close(tester);
      expect(find.text('hi:apricot'), findsOneWidget);
      expect(opened, 1);

      await tester.enterText(find.byType(TextField), 'apr');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(opened, 1);
      expect(find.byKey(panelKey), findsOneWidget);
      expect(find.byKey(const ValueKey('option-apple')), findsOneWidget);
      expect(find.text('hi:apricot'), findsOneWidget);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(opened, 2);
      expect(find.byKey(panelKey), findsOneWidget);
      expect(find.byKey(const ValueKey('option-apple')), findsNothing);
      expect(find.text('hi:apricot'), findsOneWidget);
    });

    testWidgets('dismiss cannot affect a later exit', (tester) async {
      final exit = _Exit();
      await _pump(tester, exit);
      await _open(tester);
      await _close(tester);
      final oldDismiss = exit.dismiss!;

      await tester.enterText(find.byType(TextField), 'apr');
      await tester.pump();
      await tester.pump();
      await _close(tester);
      final currentDismiss = exit.dismiss!;

      oldDismiss();
      oldDismiss();
      await tester.pump();
      expect(find.byKey(const ValueKey('option-apricot')), findsOneWidget);
      currentDismiss();
      currentDismiss();
      await tester.pump();
      expect(find.byKey(const ValueKey('option-apricot')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('synchronous reduced-motion dismiss never paints an exit', (
      tester,
    ) async {
      for (final disable in [false, true]) {
        final exit = _Exit();
        final sceneKey = GlobalKey();
        final panelKey = GlobalKey();
        Widget skip(BuildContext context, Widget view, VoidCallback dismiss) {
          if (MediaQuery.disableAnimationsOf(context)) {
            dismiss();
            dismiss();
          }
          return _markExit(context, view, dismiss);
        }

        Future<void> rebuild({required bool enabled}) => _pump(
          tester,
          exit,
          enabled: enabled,
          reduceMotion: true,
          sceneKey: sceneKey,
          panelKey: panelKey,
          exitBuilder: skip,
        );
        await rebuild(enabled: true);
        await _open(tester);
        final point = _samplePoint(tester, find.byKey(panelKey));
        expect(await _paintedPixel(tester, sceneKey, point), 0xFF0000FF);
        if (disable) {
          await rebuild(enabled: false);
        } else {
          await _close(tester);
        }
        expect(exit.built, 1);
        expect(await _paintedPixel(tester, sceneKey, point), 0xFFFFFFFF);
        expect(find.byKey(const ValueKey('option-apple')), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pump();
        if (!disable) {
          await tester.enterText(find.byType(TextField), 'apr');
          await tester.pump();
          expect(find.byKey(const ValueKey('option-apricot')), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('exit keeps signed and transformed panel geometry', (
      tester,
    ) async {
      for (final scale in [1.0, .75]) {
        final exit = _Exit();
        final sceneKey = GlobalKey();
        final panelKey = GlobalKey();
        await _pump(
          tester,
          exit,
          sceneKey: sceneKey,
          panelKey: panelKey,
          exitBuilder: _markExit,
          transform: (child) => Transform.translate(
            offset: Offset(-25, -60 * scale),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topLeft,
              child: child,
            ),
          ),
        );
        final field = find.byType(TextField);
        await tester.enterText(field, 'ap');
        await tester.pump();
        await tester.pump();
        final panel = find.byKey(panelKey);
        final bounds = tester.getRect(panel);
        expect(bounds.left, lessThan(0));
        expect(bounds.top, lessThan(0));
        final point = _samplePoint(tester, panel);
        expect(await _paintedPixel(tester, sceneKey, point), 0xFF0000FF);
        await _close(tester);
        expect(tester.getRect(panel), bounds);
        expect(await _paintedPixel(tester, sceneKey, point), 0x00FF00FF);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('without an exitBuilder the view leaves at once', (
      tester,
    ) async {
      final exit = _Exit();
      final sceneKey = GlobalKey();
      final panelKey = GlobalKey();
      await _pump(
        tester,
        exit,
        withExit: false,
        sceneKey: sceneKey,
        panelKey: panelKey,
      );
      await _open(tester);
      final point = _samplePoint(tester, find.byKey(panelKey));
      expect(await _paintedPixel(tester, sceneKey, point), 0xFF0000FF);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(await _paintedPixel(tester, sceneKey, point), 0xFFFFFFFF);
      expect(find.byKey(const ValueKey('option-apple')), findsNothing);
      expect(exit.built, 0);
    });

    testWidgets('toggling exitBuilder preserves the editor and live options', (
      tester,
    ) async {
      final exit = _Exit();
      var opens = 0;
      var closes = 0;
      Future<void> rebuild({required bool withExit}) => _pump(
        tester,
        exit,
        withExit: withExit,
        onOpen: () => opens++,
        onClose: () => closes++,
      );

      await rebuild(withExit: false);
      await _open(tester);
      final field = find.byType(EditableText);
      final editor = tester.state<EditableTextState>(field);
      final controller = editor.widget.controller;
      final focus = editor.widget.focusNode;
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 1,
      );
      await tester.pump();
      final value = controller.value;

      for (final withExit in [true, false, true]) {
        await rebuild(withExit: withExit);
        expect(tester.state<EditableTextState>(field), same(editor));
        expect(editor.widget.controller, same(controller));
        expect(editor.widget.focusNode, same(focus));
        expect(controller.value, value);
        expect(focus.hasFocus, isTrue);
        expect(find.byKey(const ValueKey('option-apple')), findsOneWidget);
        expect(opens, 1);
        expect(closes, 0);
      }

      await _close(tester);
      final dismiss = exit.dismiss!;
      await rebuild(withExit: false);
      dismiss();
      await tester.pump();
      expect(tester.state<EditableTextState>(field), same(editor));
      expect(controller.value, value);
      expect(focus.hasFocus, isTrue);
      expect(find.byKey(const ValueKey('option-apple')), findsNothing);
      expect(closes, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dismiss after disposal is harmless and leaves no layer', (
      tester,
    ) async {
      final exit = _Exit();
      await _pump(tester, exit);
      await _open(tester);
      await _close(tester);
      final dismiss = exit.dismiss!;

      await tester.pumpWidget(const SizedBox());
      dismiss();
      dismiss();
      await tester.pump();
      expect(find.byKey(const ValueKey('option-apple')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('disposing the open combobox does not start an exit', (
      tester,
    ) async {
      final exit = _Exit();
      await _pump(tester, exit);
      await _open(tester, settle: false);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(exit.built, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
