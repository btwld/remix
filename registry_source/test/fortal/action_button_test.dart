import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

Finder get _button => find.byType(RemixButton);

Future<StyleSpec<ButtonSpec>> _resolve(
  WidgetTester tester, {
  bool pending = false,
  bool highContrast = false,
  bool themeHighContrast = false,
  FortalThemeMode mode = .light,
  Set<WidgetState> states = const {},
}) => resolveInFortalTheme(
  tester,
  (context) => fortalButtonStyle(highContrast: highContrast)
      .merge(
        fortalActionButtonStyle(pending: pending, highContrast: highContrast),
      )
      .build(context),
  accent: .orla,
  mode: mode,
  highContrast: themeHighContrast,
  states: states,
);

Color? _fill(StyleSpec<ButtonSpec> style) =>
    (style.spec.container.spec.box?.spec.decoration as BoxDecoration?)?.color;

double? _opacity(StyleSpec<ButtonSpec> style) =>
    style.widgetModifiers?.whereType<OpacityModifier>().lastOrNull?.opacity;

double? _scale(StyleSpec<ButtonSpec> style) =>
    style.spec.container.spec.box?.spec.transform?.storage[0];

void main() {
  group('FortalActionButton phases', () {
    testWidgets('runs pending, success, and back to idle after 2400ms', (
      tester,
    ) async {
      final done = Completer<void>();
      var runs = 0;
      await tester.pumpRemixApp(
        FortalActionButton(
          label: 'Save changes',
          onAction: () {
            runs++;

            return done.future;
          },
        ),
      );

      await tester.tap(_button);
      await tester.pump();
      expect(find.text('Saving'), findsOneWidget);
      expect(find.byType(RemixSpinner), findsOneWidget);

      await tester.tap(_button);
      await tester.pump();
      expect(runs, 1, reason: 'A press while pending starts nothing.');

      done.complete();
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      expect(find.byType(FortalDrawnStroke), findsOneWidget);
      expect(find.byType(RemixSpinner), findsNothing);

      await tester.pump(const Duration(milliseconds: 2399));
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('stays enabled while pending', (tester) async {
      await tester.pumpRemixApp(
        FortalActionButton(
          label: 'Save changes',
          onAction: () => Completer<void>().future,
        ),
      );
      await tester.tap(_button);
      await tester.pump();

      final button = tester.widget<RemixButton>(_button);
      expect(button.enabled, isTrue);
      expect(button.onPressed, isNotNull);
      expect(button.mouseCursor, SystemMouseCursors.progress);
    });

    testWidgets('a pending action keeps focus and its original error handler '
        'through a rebuild', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final done = Completer<void>();
      final runs = <String>[];
      final errors = <(String, Object)>[];
      Future<void> pump(String label) => tester.pumpRemixApp(
        FortalActionButton(
          label: label,
          focusNode: focus,
          onAction: () {
            runs.add(label);
            return done.future;
          },
          onActionError: (error, _) => errors.add((label, error)),
        ),
      );

      await pump('Save');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await pump('Publish');
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(runs, ['Save']);

      final failure = StateError('offline');
      done.completeError(failure);
      await tester.pumpAndSettle();
      expect(errors, [('Save', failure)]);
      expect(find.text('Publish'), findsOneWidget);
      expect(focus.hasPrimaryFocus, isTrue);
    });

    testWidgets('a pending save cannot report progress or success for its '
        'replacement', (tester) async {
      final save = Completer<void>();
      final runs = <String>[];
      Future<void> pump({bool publish = false}) => tester.pumpRemixApp(
        FortalActionButton(
          label: publish ? 'Publish' : 'Save',
          pendingLabel: publish ? 'Publishing' : 'Saving',
          successLabel: publish ? 'Published' : 'Saved',
          semanticLabel: publish ? 'Publish draft' : 'Save draft',
          onAction: () {
            runs.add(publish ? 'Publish' : 'Save');
            return publish ? Future.value() : save.future;
          },
        ),
      );

      await pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus;
      await pump(publish: true);
      final pending = tester.widget<RemixButton>(_button);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      save.complete();
      await tester.pumpAndSettle();

      expect(runs, ['Save']);
      expect(tester.takeAnnouncements().map((a) => a.message), ['Saving']);
      expect(pending.label, 'Saving');
      expect(pending.semanticLabel, 'Save draft');
      expect(find.text('Publish'), findsOneWidget);
      expect(find.byType(FortalDrawnStroke), findsNothing);
      expect(FocusManager.instance.primaryFocus, same(focus));

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(runs, ['Save', 'Publish']);
      expect(tester.takeAnnouncements().map((a) => a.message), [
        'Publishing',
        'Published',
      ]);
      await pump();
      expect(tester.widget<RemixButton>(_button).label, 'Save');
    });

    testWidgets('recreating callbacks preserves progress and the original '
        'success deadline', (tester) async {
      final done = Completer<void>();
      Future<void> pump() => tester.pumpRemixApp(
        FortalActionButton(label: 'Save', onAction: () => done.future),
      );
      await pump();
      await tester.tap(_button);
      await pump();
      expect(tester.widget<RemixButton>(_button).label, 'Saving');
      done.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2200));
      await pump();
      expect(tester.widget<RemixButton>(_button).label, 'Saved');
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.widget<RemixButton>(_button).label, 'Save');
      expect(tester.takeAnnouncements().map((a) => a.message), [
        'Saving',
        'Saved',
      ]);
    });

    testWidgets('disposal cancels a pending error callback', (tester) async {
      final done = Completer<void>();
      final errors = <Object>[];
      await tester.pumpRemixApp(
        FortalActionButton(
          label: 'Save',
          onAction: () => done.future,
          onActionError: (error, _) => errors.add(error),
        ),
      );
      await tester.tap(_button);
      await tester.pumpRemixApp(const SizedBox());
      done.completeError(StateError('offline'));
      await tester.pump();
      expect(errors, isEmpty);
    });

    testWidgets('a failed action returns to idle and reports the error', (
      tester,
    ) async {
      Object? reported;
      await tester.pumpRemixApp(
        FortalActionButton(
          label: 'Save changes',
          onAction: () async => throw StateError('offline'),
          onActionError: (error, _) => reported = error,
        ),
      );
      await tester.tap(_button);
      await tester.pumpAndSettle();

      expect(reported, isA<StateError>());
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('announces the pending and success labels politely', (
      tester,
    ) async {
      final done = Completer<void>();
      await tester.pumpRemixApp(
        FortalActionButton(label: 'Save changes', onAction: () => done.future),
      );
      tester.takeAnnouncements();

      await tester.tap(_button);
      await tester.pump();
      done.complete();
      await tester.pumpAndSettle();
      final announced = tester.takeAnnouncements();
      expect(announced.map((a) => a.message), ['Saving', 'Saved']);
      expect(
        announced.map((a) => a.assertiveness),
        everyElement(Assertiveness.polite),
      );

      await tester.pump(const Duration(milliseconds: 2400));
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), isEmpty);
    });

    testWidgets('a press during success is not cut short by the old reset', (
      tester,
    ) async {
      final second = Completer<void>();
      var runs = 0;
      await tester.pumpRemixApp(
        FortalActionButton(
          label: 'Save changes',
          onAction: () => runs++ == 0 ? Future<void>.value() : second.future,
        ),
      );
      await tester.tap(_button);
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1000));
      await tester.tap(_button);
      await tester.pump(const Duration(milliseconds: 1600));
      expect(
        find.text('Saving'),
        findsOneWidget,
        reason: 'The first success reset must not end the second run.',
      );

      second.complete();
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2400));
    });

    testWidgets('disposing while pending leaves no reset timer', (
      tester,
    ) async {
      final done = Completer<void>();
      await tester.pumpRemixApp(
        FortalActionButton(label: 'Save changes', onAction: () => done.future),
      );
      await tester.tap(_button);
      await tester.pump();

      await tester.pumpRemixApp(const SizedBox());
      done.complete();
      await tester.pump();
      // The binding fails the test while a timer is still pending here.
    });

    testWidgets('without an action the button is disabled', (tester) async {
      await tester.pumpRemixApp(const FortalActionButton(label: 'Save'));

      expect(tester.widget<RemixButton>(_button).onPressed, isNull);
    });

    testWidgets('the label width springs to the new label', (tester) async {
      await tester.pumpRemixApp(
        FortalActionButton(
          label: 'Save changes',
          onAction: () => Completer<void>().future,
        ),
      );
      final idle = tester.getSize(_button).width;
      await tester.tap(_button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final mid = tester.getSize(_button).width;
      await tester.pump(const Duration(milliseconds: 600));
      final settled = tester.getSize(_button).width;

      expect(settled, lessThan(idle));
      expect(mid, lessThan(idle));
      expect(mid, greaterThan(settled));
      // The morph spring has covered 0.521 of the way at 100 ms.
      expect((idle - mid) / (idle - settled), closeTo(0.521, 0.08));
    });

    testWidgets('the check draws from nothing, or at once under reduced '
        'motion', (tester) async {
      Future<RenderObject> checkAfterOneFrame({required bool reduce}) async {
        await tester.pumpRemixApp(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: FortalActionButton(
              key: UniqueKey(),
              label: 'Save changes',
              onAction: () async {},
            ),
          ),
        );
        await tester.tap(_button);
        await tester.pump();
        await tester.pump();

        return tester.renderObject(
          find.descendant(
            of: find.byType(FortalDrawnStroke),
            matching: find.byType(CustomPaint),
          ),
        );
      }

      expect(await checkAfterOneFrame(reduce: false), isNot(paints..path()));
      expect(await checkAfterOneFrame(reduce: true), paints..path());
    });
  });

  group('FortalActionButton look', () {
    testWidgets('is 40px tall with 18px sides around the label and icon', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        FortalActionButton(label: 'Save changes', onAction: () async {}),
      );
      final box = tester.getRect(_button);
      final label = tester.getRect(find.text('Save changes'));
      final icon = tester.getRect(find.byType(Icon));

      expect(box.height, 40);
      expect(label.left - box.left, 18);
      expect(box.right - icon.right, 18);
      expect(icon.size, const Size.square(17));
      expect(icon.left - label.right, 8);
    });

    testWidgets('hover lifts without thinning; press keeps the fill', (
      tester,
    ) async {
      final rest = await _resolve(tester);
      final hovered = await _resolve(tester, states: {WidgetState.hovered});
      final pressed = await _resolve(
        tester,
        states: {WidgetState.hovered, WidgetState.pressed},
      );

      expect(_fill(hovered), _fill(rest));
      expect(_opacity(hovered), 1);
      expect(_fill(pressed), _fill(rest));
      expect(_opacity(pressed), 1);
      expect(_scale(pressed), closeTo(0.97, 1e-9));
    });

    testWidgets('a pending press does not scale', (tester) async {
      final pressed = await _resolve(
        tester,
        pending: true,
        states: {WidgetState.pressed},
      );

      expect(_scale(pressed), 1);
    });

    testWidgets('keyboard focus draws the 2px ring 2px out', (tester) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      final focused = await _resolve(tester, states: {WidgetState.focused});
      final ring = focused.spec.containerEffects!;
      final focus8 = await resolveInFortalTheme(
        tester,
        FortalTokens.focus8.resolve,
        accent: .orla,
      );

      expect(ring.outline.color, focus8);
      expect(ring.outline.width, 2);
      expect(ring.outlineOffset, 2);
    });

    testWidgets('disabled shows at 70%', (tester) async {
      final disabled = await _resolve(tester, states: {WidgetState.disabled});

      expect(_opacity(disabled), 0.7);
    });

    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast keeps the label and the fill legible '
          'in ${mode.name}', (tester) async {
        final rest = await _resolve(
          tester,
          mode: mode,
          themeHighContrast: true,
        );
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final fill = _fill(rest)!;

        expect(
          contrastRatio(rest.spec.label.spec.style!.color!, fill),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(fill, colors.colorBackground),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}
