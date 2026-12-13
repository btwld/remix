import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../../helpers/contrast.dart';

void main() {
  group('Fortal disclosure styles', () {
    test('default style is surface size2', () {
      expect(
        fortalDisclosureStyle(),
        fortalDisclosureStyle(variant: .surface, size: .size2),
      );
    });

    testWidgets('all variant and size combinations produce complete styles', (
      tester,
    ) async {
      for (final variant in FortalDisclosureVariant.values) {
        for (final size in FortalDisclosureSize.values) {
          final spec = await _resolve(
            tester,
            fortalDisclosureStyle(variant: variant, size: size),
          );

          expect(spec.container.spec.decoration, isA<BoxDecoration>());
          expect(spec.trigger.spec.padding, isNotNull);
          expect(spec.trigger.widgetModifiers, isNotEmpty);
          expect(spec.content.spec.padding, isNotNull);
          expect(spec.content.widgetModifiers, isNotEmpty);
        }
      }
    });

    for (final (size, height, text) in const [
      (FortalDisclosureSize.size1, 40.0, 12.0),
      (FortalDisclosureSize.size2, 44.0, 13.0),
      (FortalDisclosureSize.size3, 76.0, 17.0),
    ]) {
      testWidgets('${size.name} trigger height and text are pinned', (
        tester,
      ) async {
        final spec = await _resolve(tester, fortalDisclosureStyle(size: size));
        final style = _textStyle(spec.trigger);

        expect(spec.trigger.spec.constraints?.minHeight, height);
        expect(style.fontSize, text);
        expect(style.fontWeight, FontWeight.w500);
        expect(_textStyle(spec.content).fontWeight, FontWeight.w400);
      });
    }

    testWidgets('a flush section between gray-7 rules', (tester) async {
      for (final variant in FortalDisclosureVariant.values) {
        final spec = await _resolve(
          tester,
          fortalDisclosureStyle(variant: variant),
        );
        final gray7 = await _token(tester, FortalTokens.gray7);
        final decoration = spec.container.spec.decoration! as BoxDecoration;
        final border = decoration.border! as Border;

        expect(border.top.color, gray7, reason: variant.name);
        expect(border.bottom.color, gray7, reason: variant.name);
        expect(border.top.width, 1);
        expect(decoration.color, isNull);
        expect(decoration.borderRadius, isNull);
        expect(_color(spec.trigger), isNull);
      }
    });

    testWidgets('hover turns the text secondary and the icons strong', (
      tester,
    ) async {
      final idle = await _resolve(tester, fortalDisclosureStyle());
      final hovered = await _resolve(
        tester,
        fortalDisclosureStyle(),
        states: {WidgetState.hovered},
      );
      final softHovered = await _resolve(
        tester,
        fortalDisclosureStyle(variant: .soft),
        states: {WidgetState.hovered},
      );
      final focused = await _resolve(
        tester,
        fortalDisclosureStyle(),
        states: {WidgetState.focused},
      );

      expect(
        _textStyle(idle.trigger).color,
        await _token(tester, FortalTokens.gray12),
      );
      expect(
        _iconColor(idle.trigger),
        await _token(tester, FortalTokens.gray10),
      );
      expect(
        _textStyle(idle.content).color,
        await _token(tester, FortalTokens.gray11),
      );
      expect(
        _textStyle(hovered.trigger).color,
        await _token(tester, FortalTokens.gray11),
      );
      expect(
        _iconColor(hovered.trigger),
        await _token(tester, FortalTokens.gray12),
      );
      expect(
        _iconColor(softHovered.trigger),
        await _token(tester, FortalTokens.accent11),
      );
      expect(idle.triggerEffects, isNull);
      expect(focused.triggerEffects?.outline.width, 2);
    });

    testWidgets('a disabled disclosure shows at 50%', (tester) async {
      await tester.pumpWidget(
        FortalTheme(
          child: WidgetsApp(
            color: Colors.black,
            builder: (context, child) => const Center(
              child: FortalDisclosure(
                enabled: false,
                trigger: Text('Details'),
                content: Text('Panel content'),
              ),
            ),
          ),
        ),
      );

      final opacity = tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.text('Details'),
              matching: find.byType(Opacity),
            ),
          )
          .fold(1.0, (product, widget) => product * widget.opacity);
      expect(opacity, 0.5);
    });

    testWidgets('high contrast lifts the rules to 3:1 on the page', (
      tester,
    ) async {
      for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
        late Color rule;
        late Color page;
        await tester.pumpWidget(
          FortalTheme(
            mode: mode,
            highContrast: true,
            child: WidgetsApp(
              color: Colors.black,
              builder: (context, child) {
                final decoration =
                    fortalDisclosureStyle()
                            .build(context)
                            .spec
                            .container
                            .spec
                            .decoration!
                        as BoxDecoration;
                rule = (decoration.border! as Border).top.color;
                page = FortalTokens.gray1.resolve(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(
          contrastRatio(rule, page),
          greaterThanOrEqualTo(3),
          reason: mode.name,
        );
      }
    });
  });
}

TextStyle _textStyle(StyleSpec<BoxSpec> box) =>
    (box.widgetModifiers ?? const [])
        .whereType<DefaultTextStyleModifier>()
        .single
        .style;

Color? _iconColor(StyleSpec<BoxSpec> box) => (box.widgetModifiers ?? const [])
    .whereType<IconThemeModifier>()
    .single
    .data
    .color;

Future<Color> _token(WidgetTester tester, ColorToken token) async {
  late Color result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: .light,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) {
          result = token.resolve(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return result;
}

Color? _color(StyleSpec<BoxSpec> box) {
  return (box.spec.decoration as BoxDecoration?)?.color;
}

Future<DisclosureSpec> _resolve(
  WidgetTester tester,
  DisclosureStyler style, {
  Set<WidgetState> states = const {},
}) async {
  late DisclosureSpec result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: .light,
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
