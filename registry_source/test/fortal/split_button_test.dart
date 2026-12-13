import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

Finder get _main => find.byType(RemixButton);
Finder get _trigger => find.byType(RemixIconButton);

Widget _split({
  FortalSplitButtonVariant variant = .solid,
  ValueChanged<String>? onSelected,
  VoidCallback? onPressed,
  bool enabled = true,
}) => FortalSplitButton<String>(
  variant: variant,
  label: 'Deploy',
  enabled: enabled,
  onPressed: onPressed ?? () {},
  onSelected: onSelected,
  items: const [
    RemixMenuItem(value: 'preview', label: 'Deploy preview'),
    RemixMenuItem(value: 'schedule', label: 'Schedule deploy'),
  ],
);

double _pillScale(WidgetTester tester) => tester
    .widget<FortalAnimatedVisual>(find.byType(FortalAnimatedVisual).first)
    .visual
    .scale;

Color? _boxFill(StyleSpec<BoxSpec>? box) =>
    (box?.spec.decoration as BoxDecoration?)?.color;

Future<(StyleSpec<ButtonSpec>, StyleSpec<IconButtonSpec>)> _resolve(
  WidgetTester tester, {
  FortalSplitButtonVariant variant = .solid,
  bool open = false,
  bool highContrast = false,
  FortalThemeMode mode = .light,
  Set<WidgetState> states = const {},
}) => resolveInFortalTheme(
  tester,
  (context) => (
    fortalSplitButtonMainStyle(variant: variant).build(context),
    fortalSplitButtonTriggerStyle(variant: variant, open: open).build(context),
  ),
  accent: .orla,
  mode: mode,
  highContrast: highContrast,
  states: states,
);

Future<List<Color>> _tokens(WidgetTester tester) => resolveInFortalTheme(
  tester,
  (context) => [
    FortalTokens.gray1.resolve(context),
    FortalTokens.gray12.resolve(context),
  ],
  accent: .orla,
);

void main() {
  group('FortalSplitButton layout', () {
    testWidgets('solid: a 42px pill of a 40px main half and a 38px chevron', (
      tester,
    ) async {
      await tester.pumpRemixApp(_split());
      final pill = tester.getRect(find.byType(FortalSplitButton<String>));
      final main = tester.getRect(_main);
      final trigger = tester.getRect(_trigger);
      final label = tester.getRect(find.text('Deploy'));

      expect(pill.height, 42);
      expect(main.height, 40);
      expect(trigger.size, const Size(38, 40));
      expect(label.left - main.left, 16);
      expect(trigger.right, pill.right - 1);
      expect(main.right, trigger.left);
    });

    testWidgets('surface: a 34px pill with a 142px main half', (tester) async {
      await tester.pumpRemixApp(_split(variant: .surface));
      final pill = tester.getRect(find.byType(FortalSplitButton<String>));

      expect(pill.height, 34);
      expect(tester.getSize(_main).width, 142);
      expect(tester.getSize(_trigger), const Size(32, 32));
      expect(
        tester.getCenter(find.text('Deploy')).dx,
        closeTo(tester.getCenter(_main).dx, 0.5),
      );
    });
  });

  group('FortalSplitButton behavior', () {
    testWidgets('the label resizes on the morph spring', (tester) async {
      await tester.pumpRemixApp(_split());
      final morph = tester.widget<FortalSizeMorph>(
        find.descendant(
          of: find.byType(FortalSplitButton<String>),
          matching: find.byType(FortalSizeMorph),
        ),
      );
      expect(morph.widthTiming, FortalTiming.morph);
      expect(morph.heightTiming, FortalTiming.morph);
    });

    testWidgets('the whole pill presses with the main half only', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpRemixApp(_split(onPressed: () => pressed++));

      final main = await tester.startGesture(tester.getCenter(_main));
      await tester.pump();
      expect(_pillScale(tester), 0.97);
      await main.up();
      await tester.pump();
      expect(_pillScale(tester), 1);
      expect(pressed, 1);

      final trigger = await tester.startGesture(tester.getCenter(_trigger));
      await tester.pump();
      expect(_pillScale(tester), 1, reason: 'The chevron half never scales.');
      await trigger.up();
      await tester.pumpAndSettle();
    });

    testWidgets('the chevron opens the menu, turns over, and picks', (
      tester,
    ) async {
      String? picked;
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_split(onSelected: (value) => picked = value));

      expect(find.bySemanticsLabel('Deploy more actions'), findsOneWidget);
      expect(
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
        0,
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(find.text('Schedule deploy'), findsOneWidget);
      expect(
        tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
        0.5,
      );
      // The panel opens 4px below the pill's chevron half, aligned to its end.
      final panelRow = tester.getRect(find.text('Deploy preview'));
      expect(panelRow.top, greaterThan(tester.getRect(_trigger).bottom + 4));

      await tester.tap(find.text('Schedule deploy'));
      await tester.pumpAndSettle();
      expect(picked, 'schedule');
      semantics.dispose();
    });

    testWidgets('the main half is a button named by its label', (tester) async {
      final semantics = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpRemixApp(_split(onPressed: () => pressed++));

      final main = tester.getSemantics(find.bySemanticsLabel('Deploy'));
      expect(main.flagsCollection.isButton, isTrue);
      expect(
        main.label,
        'Deploy',
        reason: 'The chevron half is a node of its own.',
      );
      tester.semantics.tap(find.semantics.byLabel('Deploy'));
      await tester.pump();
      expect(pressed, 1);

      tester.semantics.tap(find.semantics.byLabel('Deploy more actions'));
      await tester.pumpAndSettle();
      expect(find.text('Schedule deploy'), findsOneWidget);
      expect(pressed, 1);
      semantics.dispose();
    });

    testWidgets('the keyboard runs the main half and opens the menu from '
        'the chevron', (tester) async {
      var pressed = 0;
      await tester.pumpRemixApp(_split(onPressed: () => pressed++));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, 2);
      expect(find.text('Schedule deploy'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Schedule deploy'), findsOneWidget);
      expect(pressed, 2);
    });

    testWidgets('a main half without an action does not press the pill', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const FortalSplitButton<String>.solid(
          label: 'Deploy',
          items: [RemixMenuItem(value: 'preview', label: 'Deploy preview')],
        ),
      );

      final main = await tester.startGesture(tester.getCenter(_main));
      await tester.pump();
      expect(_pillScale(tester), 1);
      await main.up();
      await tester.pump();
    });

    testWidgets('disabling closes an open menu before a pending press can '
        'select a row', (tester) async {
      final picked = <String>[];
      await tester.pumpRemixApp(_split(onSelected: picked.add));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      final row = find.text('Deploy preview');
      final press = await tester.startGesture(tester.getCenter(row));
      await tester.pumpRemixApp(_split(enabled: false, onSelected: picked.add));
      expect(row, findsNothing);
      await press.up();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, isEmpty);

      await tester.pumpRemixApp(_split(onSelected: picked.add));
      expect(row, findsNothing);
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(picked, ['preview']);
    });

    testWidgets('disabled turns off both halves', (tester) async {
      await tester.pumpRemixApp(_split(enabled: false));

      expect(tester.widget<RemixButton>(_main).enabled, isFalse);
      expect(tester.widget<RemixIconButton>(_trigger).enabled, isFalse);
    });
  });

  group('FortalSplitButton look', () {
    testWidgets('solid halves tint toward the page under the pointer and '
        'deeper while pressed or open', (tester) async {
      final [page, ink] = await _tokens(tester);
      final (rest, restTrigger) = await _resolve(tester);
      final (hovered, hoveredTrigger) = await _resolve(
        tester,
        states: {WidgetState.hovered},
      );
      final (pressed, _) = await _resolve(
        tester,
        states: {WidgetState.pressed},
      );
      final (_, openTrigger) = await _resolve(
        tester,
        open: true,
        states: {WidgetState.hovered},
      );

      expect(_boxFill(rest.spec.container.spec.box), ink);
      expect(rest.spec.label.spec.style?.color, page);
      expect(_boxFill(restTrigger.spec.container), ink);
      expect(
        _boxFill(hovered.spec.container.spec.box),
        mixOklabPremultiplied(ink, page, 0.12),
      );
      expect(
        _boxFill(hoveredTrigger.spec.container),
        mixOklabPremultiplied(ink, page, 0.12),
      );
      expect(
        _boxFill(pressed.spec.container.spec.box),
        mixOklabPremultiplied(ink, page, 0.2),
      );
      expect(
        _boxFill(openTrigger.spec.container),
        mixOklabPremultiplied(ink, page, 0.2),
        reason: 'Open holds the deep fill under the pointer.',
      );
    });

    testWidgets('keyboard focus rings each half', (tester) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      final focus8 = await resolveInFortalTheme(
        tester,
        FortalTokens.focus8.resolve,
        accent: .orla,
      );
      final (main, trigger) = await _resolve(
        tester,
        states: {WidgetState.focused},
      );

      for (final ring in [
        main.spec.containerEffects!,
        trigger.spec.containerEffects!,
      ]) {
        expect(ring.outline.color, focus8);
        expect(ring.outline.width, 2);
        expect(ring.outlineOffset, 2);
      }
    });

    testWidgets('disabled halves show at 52%', (tester) async {
      final (main, trigger) = await _resolve(
        tester,
        states: {WidgetState.disabled},
      );

      for (final modifiers in [main.widgetModifiers, trigger.widgetModifiers]) {
        expect(modifiers?.whereType<OpacityModifier>().last.opacity, 0.52);
      }
    });

    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the surface pill border to 3:1 '
          'in ${mode.name}', (tester) async {
        Future<Color> borderColor({required bool highContrast}) async {
          await tester.pumpRemixApp(
            _split(variant: .surface),
            accent: .orla,
            mode: mode,
            highContrast: highContrast,
          );
          final box = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(FortalSplitButton<String>),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );

          return ((box.decoration as BoxDecoration).border! as Border)
              .top
              .color;
        }

        final page = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        ).colorBackground;

        expect(
          contrastRatio(await borderColor(highContrast: false), page),
          lessThan(3),
        );
        expect(
          contrastRatio(await borderColor(highContrast: true), page),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}
