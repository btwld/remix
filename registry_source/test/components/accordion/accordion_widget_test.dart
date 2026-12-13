import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../../helpers/contrast.dart';
import '../../helpers/test_helpers.dart';

// A Fortal accordion is a flush list: each item carries a bottom rule and the
// group the one above the first item. These tests pin that anatomy, the
// metrics per size, the turning chevron, the panel motion and high contrast.
void main() {
  group('flush list', () {
    for (final (size, height, title, content) in const [
      (FortalAccordionSize.size1, 40.0, 12.0, 12.0),
      (FortalAccordionSize.size2, 44.0, 13.0, 13.0),
      (FortalAccordionSize.size3, 76.0, 17.0, 15.0),
    ]) {
      testWidgets('${size.name} trigger and text metrics are pinned', (
        tester,
      ) async {
        final spec = await _resolve(tester, fortalAccordionStyle(size: size));

        expect(spec.trigger.spec.box?.spec.constraints?.minHeight, height);
        expect(spec.title.spec.style?.fontSize, title);
        expect(spec.title.spec.style?.fontWeight, FontWeight.w500);
        expect(_defaultTextStyleModifier(spec.content).style.fontSize, content);
      });
    }

    testWidgets('items carry a gray-7 bottom rule and no fill or corner', (
      tester,
    ) async {
      for (final variant in FortalAccordionVariant.values) {
        final tokens = await _tokens(tester);
        final spec = await _resolve(
          tester,
          fortalAccordionStyle(variant: variant),
        );
        final decoration = spec.container.spec.decoration as BoxDecoration;
        final border = decoration.border! as Border;

        expect(border.bottom.color, tokens.gray7, reason: variant.name);
        expect(border.bottom.width, 1);
        expect(border.top, BorderSide.none);
        expect(decoration.color, isNull);
        expect(decoration.borderRadius, isNull);
        expect(spec.trigger.spec.box?.spec.decoration, isNull);
      }
    });

    testWidgets('the group draws the rule above the first item', (
      tester,
    ) async {
      final tokens = await _tokens(tester);
      await tester.pumpRemixApp(
        FortalAccordionGroup<String>(
          controller: RemixAccordionController<String>(),
          child: const FortalAccordion<String>(
            value: 'item',
            title: 'Panel title',
            child: Text('Panel body'),
          ),
        ),
      );

      final rules = tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text('Panel title'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => (box.decoration as BoxDecoration).border)
          .whereType<Border>();

      expect(rules.map((border) => border.top.color), contains(tokens.gray7));
      expect(
        rules.map((border) => border.bottom.color),
        contains(tokens.gray7),
      );
    });

    testWidgets('the chevron is muted, then turns over in the strong ink', (
      tester,
    ) async {
      final tokens = await _tokens(tester);
      final closed = await _resolve(tester, fortalAccordionStyle());
      final open = await _expanded(
        tester,
        const FortalAccordion<String>(
          value: 'item',
          title: 'Panel title',
          child: Text('Panel body'),
        ),
      );
      final softOpen = await _expanded(
        tester,
        const FortalAccordion<String>.soft(
          value: 'item',
          title: 'Panel title',
          child: Text('Panel body'),
        ),
      );

      expect(closed.trailingIcon.spec.icon, RemixIcons.chevronDown);
      expect(closed.trailingIcon.spec.size, 17);
      expect(closed.trailingIcon.spec.color, tokens.gray10);
      expect(_turn(closed.trailingIcon), 0);
      expect(open.trailingIcon.spec.color, isSameColorAs(tokens.gray12));
      expect(_turn(open.trailingIcon), closeTo(math.pi, 1e-9));
      expect(softOpen.trailingIcon.spec.color, isSameColorAs(tokens.accent11));
      expect(softOpen.title.spec.style?.color, isSameColorAs(tokens.accent11));
    });

    testWidgets('titles turn secondary under the pointer', (tester) async {
      final tokens = await _tokens(tester);
      final rest = await _resolve(tester, fortalAccordionStyle());
      final hovered = await _resolve(
        tester,
        fortalAccordionStyle(),
        states: {WidgetState.hovered},
      );

      expect(rest.title.spec.style?.color, tokens.gray12);
      expect(hovered.title.spec.style?.color, tokens.gray11);
      expect(hovered.trailingIcon.spec.color, tokens.gray12);
      expect(
        _defaultTextStyleModifier(rest.content).style.color,
        tokens.gray11,
      );
    });

    testWidgets('panel height runs on the smooth spring in both directions', (
      tester,
    ) async {
      final spec = await _resolve(tester, fortalAccordionStyle());

      expect(
        spec.contentMotion,
        const SpringAnimationConfig(spring: FortalMotion.springSmooth),
      );
      expect(AnimationConfig.reverseOf(spec.contentMotion!), isNull);
    });

    testWidgets(
      'opening: height and rise on the smooth spring, fade over 200ms',
      (tester) async {
        final body = await _pumpPanel(tester);

        await tester.tap(find.text('Panel title'));
        await tester.pump();
        expect(_shownOpacity(tester, body), 0);
        expect(_rise(tester, body), -6);
        expect(_heightFactor(tester, body), 0);
        expect(
          tester.getSemantics(body),
          matchesSemantics(label: 'Panel body'),
        );

        await tester.pump(const Duration(milliseconds: 100));
        final spring = _smooth(0.1);
        expect(spring, closeTo(0.521, 0.001));
        expect(_heightFactor(tester, body), closeTo(spring, 1e-6));
        expect(_rise(tester, body), closeTo(-6 * (1 - spring), 1e-6));
        expect(
          _shownOpacity(tester, body),
          closeTo(FortalMotion.easeEnter.transform(0.5), 1e-6),
        );
        expect(_blur(tester, body), isTrue);

        await tester.pump(const Duration(milliseconds: 100));
        expect(_shownOpacity(tester, body), 1);
        expect(_heightFactor(tester, body), closeTo(_smooth(0.2), 1e-6));

        await tester.pumpAndSettle();
        expect(_heightFactor(tester, body), 1);
        expect(_rise(tester, body), 0);
        expect(_blur(tester, body), isFalse);
      },
    );

    testWidgets(
      'closing: height on the smooth spring, content leaves over 150ms',
      (tester) async {
        final body = await _pumpPanel(tester);
        await tester.tap(find.text('Panel title'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Panel title'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 75));
        final left = FortalMotion.easeStandard.transform(0.5);
        expect(_heightFactor(tester, body), closeTo(1 - _smooth(0.075), 1e-6));
        expect(_shownOpacity(tester, body), closeTo(1 - left, 1e-6));
        expect(_rise(tester, body), closeTo(-6 * left, 1e-6));

        await tester.pump(const Duration(milliseconds: 75));
        expect(_shownOpacity(tester, body), 0);
        expect(_rise(tester, body), -6);
        expect(_heightFactor(tester, body), closeTo(1 - _smooth(0.15), 1e-6));
      },
    );

    testWidgets('reduced motion opens and closes the panel in one frame', (
      tester,
    ) async {
      final body = await _pumpPanel(tester, reduceMotion: true);

      await tester.tap(find.text('Panel title'));
      await tester.pump();
      expect(body, findsOneWidget);
      expect(_shownOpacity(tester, body), 1);
      expect(_rise(tester, body), 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.tap(find.text('Panel title'));
      await tester.pump();
      expect(body, findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a disabled item shows at 50% with no ring', (tester) async {
      final disabled = await _resolve(
        tester,
        fortalAccordionStyle(),
        states: {WidgetState.disabled, WidgetState.focused},
      );
      await tester.pumpRemixApp(
        FortalAccordionGroup<String>(
          controller: RemixAccordionController<String>(),
          child: const FortalAccordion<String>(
            value: 'item',
            title: 'Panel title',
            enabled: false,
            child: Text('Panel body'),
          ),
        ),
      );

      expect(disabled.triggerEffects?.outline.style, BorderStyle.none);
      expect(_shownOpacity(tester, find.text('Panel title')), 0.5);
    });

    testWidgets('high contrast lifts the rules to 3:1 on the page', (
      tester,
    ) async {
      for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
        final rule = await resolveInFortalTheme(
          tester,
          (context) =>
              ((fortalAccordionStyle()
                                  .build(context)
                                  .spec
                                  .container
                                  .spec
                                  .decoration
                              as BoxDecoration)
                          .border!
                      as Border)
                  .bottom
                  .color,
          mode: mode,
          highContrast: true,
        );
        final page = await resolveInFortalTheme(
          tester,
          FortalTokens.gray1.resolve,
          mode: mode,
        );

        expect(
          contrastRatio(rule, page),
          greaterThanOrEqualTo(3),
          reason: mode.name,
        );
      }
    });

    testWidgets('content font size scales with the theme', (tester) async {
      final spec = await _resolve(
        tester,
        fortalAccordionStyle(),
        scaling: .percent110,
      );

      expect(
        _defaultTextStyleModifier(spec.content).style.fontSize,
        closeTo(14.3, 1e-9),
      );
    });
  });
}

Future<AccordionSpec> _expanded(
  WidgetTester tester,
  FortalAccordion<String> item,
) async {
  await tester.pumpRemixApp(
    FortalAccordionGroup<String>(
      controller: RemixAccordionController<String>(),
      initialExpandedValues: const ['item'],
      child: item,
    ),
    accent: .mar,
  );
  await tester.pumpAndSettle();

  return tester.resolvedSpecOf<AccordionSpec>(find.text('Panel title'));
}

double _turn(StyleSpec<IconSpec> icon) => (icon.widgetModifiers ?? const [])
    .whereType<RotateModifier>()
    .single
    .radians;

Future<Finder> _pumpPanel(
  WidgetTester tester, {
  bool reduceMotion = false,
}) async {
  final panel = FortalAccordionGroup<String>(
    controller: RemixAccordionController<String>(),
    child: const FortalAccordion<String>(
      value: 'item',
      title: 'Panel title',
      child: Text('Panel body'),
    ),
  );
  await tester.pumpRemixApp(
    reduceMotion
        ? MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: panel,
          )
        : panel,
  );

  return find.text('Panel body', skipOffstage: false);
}

double _smooth(double seconds) =>
    SpringSimulation(FortalMotion.springSmooth, 0, 1, 0).x(seconds);

double _heightFactor(WidgetTester tester, Finder finder) => tester
    .widget<Align>(
      find.ancestor(
        of: finder,
        matching: find.byWidgetPredicate(
          (widget) => widget is Align && widget.heightFactor != null,
        ),
      ),
    )
    .heightFactor!;

bool _blur(WidgetTester tester, Finder finder) => tester
    .widgetList<ImageFiltered>(
      find.ancestor(of: finder, matching: find.byType(ImageFiltered)),
    )
    .any((filter) => filter.enabled);

double _shownOpacity(WidgetTester tester, Finder finder) => tester
    .widgetList<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)),
    )
    .fold(1.0, (product, opacity) => product * opacity.opacity);

double _rise(WidgetTester tester, Finder finder) => tester
    .widgetList<Transform>(
      find.ancestor(of: finder, matching: find.byType(Transform)),
    )
    .fold(
      0.0,
      (sum, transform) => sum + transform.transform.getTranslation().y,
    );

DefaultTextStyleModifier _defaultTextStyleModifier(StyleSpec<BoxSpec> box) {
  return (box.widgetModifiers ?? const [])
      .whereType<DefaultTextStyleModifier>()
      .single;
}

Future<AccordionSpec> _resolve(
  WidgetTester tester,
  AccordionStyler style, {
  FortalScaling scaling = .percent100,
  Set<WidgetState> states = const {},
}) async {
  late AccordionSpec result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: .light,
      scaling: scaling,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) => WidgetStateStyleOverride(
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

Future<
  ({Color gray7, Color gray10, Color gray11, Color gray12, Color accent11})
>
_tokens(WidgetTester tester) async {
  late ({Color gray7, Color gray10, Color gray11, Color gray12, Color accent11})
  result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: .light,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) {
          Color token(ColorToken value) => MixScope.tokenOf(value, context);
          result = (
            gray7: token(FortalTokens.gray7),
            gray10: token(FortalTokens.gray10),
            gray11: token(FortalTokens.gray11),
            gray12: token(FortalTokens.gray12),
            accent11: token(FortalTokens.accent11),
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return result;
}
