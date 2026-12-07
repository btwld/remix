import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:registry_source/src/fortal/theme/fortal_colors.dart'
    show fortalNeutral;
import 'package:registry_source/src/fortal/theme/theme_data.dart'
    show buildFortalScopeTokens;

void main() {
  testWidgets('calendar geometry follows the reviewed Fortal contract', (
    tester,
  ) async {
    await tester.pumpWidget(
      FortalTheme(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) {
              for (final style in [
                fortalCalendarStyle(),
                fortalRangeCalendarStyle(),
              ]) {
                final spec = style.build(context).spec;
                expect(spec.container.spec.padding, isNull);
                expect(spec.headerSpacing, 14);
                expect(spec.weekdaySpacing, 6);
                expect(spec.rowSpacing, 4);
                expect(spec.fixedWeeks, isTrue);
                expect(spec.monthTransition, fortalCalendarMonthTransition);
                expect(spec.selectionLayer, isNotNull);
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  });

  final specification =
      jsonDecode(File('specs/fortal_catalog.json').readAsStringSync())
          as Map<String, dynamic>;

  test(
    'the independent specification owns the seven palettes and defaults',
    () {
      final enums = specification['theme']['enums'] as Map;
      expect(
        FortalAccentColor.values.map((value) => value.name),
        enums['accent']['values'],
      );
      for (final theme in [
        const FortalThemeData.light(),
        const FortalThemeData.dark(),
      ]) {
        expect(theme.accent.name, enums['accent']['default']);
        expect(theme.panelBackground.name, 'solid');
        expect(theme.radius.name, 'medium');
        expect(theme.scaling.name, 'percent100');
        expect(buildFortalScopeTokens(theme)[FortalTokens.panelBlur], 0);
      }
    },
  );

  for (final dark in [false, true]) {
    final brightness = dark ? Brightness.dark : Brightness.light;
    test('${brightness.name}: page, panel, error and typography roles', () {
      final errors = dark ? fortalError.dark : fortalError.light;
      // Error roles ignore every named accent and a custom brand palette.
      for (final theme in [
        for (final accent in FortalAccentColor.values)
          FortalThemeData.light(accent: accent),
        const FortalThemeData.light(accentPalette: caju),
        const FortalThemeData.light(accentPalette: fortalError),
      ]) {
        final neutral = resolveFortalTokens(
          theme.copyWith(brightness: brightness),
        ).gray;
        final label = theme.accentPalette == null
            ? theme.accent.name
            : 'custom palette';
        final tokens = buildFortalScopeTokens(
          theme.copyWith(brightness: brightness),
        );
        // The raised surface is the panel: white in light and, in dark, a
        // step above the gray-2 surface.
        final panel = brightness == Brightness.dark
            ? const Color(0xff1f1f1f)
            : const Color(0xffffffff);
        expect(tokens[FortalTokens.colorBackground], neutral.scale.step(1));
        expect(tokens[FortalTokens.colorSurface], neutral.scale.step(2));
        expect(tokens[FortalTokens.colorPanelSolid], panel);
        expect(tokens[FortalTokens.colorPanel], panel);
        for (final (token, step) in [
          (FortalTokens.error3, 3),
          (FortalTokens.error7, 7),
          (FortalTokens.error8, 8),
          (FortalTokens.error9, 9),
          (FortalTokens.error11, 11),
          (FortalTokens.error12, 12),
        ]) {
          expect(
            tokens[token],
            errors.scale.step(step),
            reason: '$label error$step',
          );
        }
        expect(tokens[FortalTokens.errorA7], errors.scale.alphaStep(7));
        expect(
          tokens.keys.any((token) => token.name.contains('.classic.')),
          isFalse,
        );
        final text = tokens[FortalTokens.text8]! as TextStyle;
        expect(text.fontSize, 34);
        expect(text.fontSize! * text.height!, closeTo(37.4, 1e-9));
      }
    });

    testWidgets(
      '${brightness.name}: flat cards and opaque filled surface inputs',
      (tester) async {
        await tester.pumpWidget(
          FortalTheme(
            mode: dark ? .dark : .light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) {
                  final neutral = dark
                      ? fortalNeutral.dark
                      : fortalNeutral.light;
                  // A resting card is the page surface, not a raised panel.
                  final surface = dark
                      ? const Color(0xff191919)
                      : const Color(0xffffffff);
                  final card = fortalCardStyle().build(context).spec;
                  final decoration =
                      card.container.spec.decoration! as BoxDecoration;
                  expect(decoration.color, surface);
                  expect(decoration.boxShadow, isNull);
                  expect(
                    card.containerEffects?.behindContent?.shadows ?? [],
                    isEmpty,
                  );
                  expect(
                    card.containerEffects?.overContent?.shadows ?? [],
                    isEmpty,
                  );
                  // Surfaces speak through fill and contrast, never elevation.
                  for (final variant in FortalSurfaceVariant.values) {
                    final surface = fortalSurfaceStyle(
                      variant: variant,
                    ).build(context).spec;
                    final effects = surface.containerEffects;
                    expect(
                      (surface.container.spec.decoration! as BoxDecoration)
                          .boxShadow,
                      isNull,
                      reason: variant.name,
                    );
                    expect(
                      [
                        ...?effects?.behindContent?.shadows,
                        ...?effects?.overContent?.shadows,
                      ],
                      isEmpty,
                      reason: variant.name,
                    );
                  }
                  for (final style in [
                    fortalTextFieldStyle(),
                    fortalTextAreaStyle(),
                  ]) {
                    final spec = style.build(context).spec;
                    expect(
                      (spec.container.spec.decoration as BoxDecoration).color,
                      neutral.scale.step(2),
                    );
                    // Text inputs frame with the control border (3:1), so an
                    // unlabeled field can still be found; the select trigger
                    // below keeps gray 7, identified by its value and chevron.
                    final frame =
                        spec.containerEffects!.overContent!.shadows.single;
                    expect(
                      frame.color,
                      resolveFortalTokens(
                        FortalTheme.of(context),
                      ).controlBorder,
                    );
                    expect(frame.blurRadius, 0);
                    expect(frame.offset, Offset.zero);
                  }
                  final trigger = fortalSelectStyle()
                      .build(context)
                      .spec
                      .trigger
                      .spec;
                  expect(
                    (trigger.container.spec.box!.spec.decoration
                            as BoxDecoration)
                        .color,
                    neutral.scale.step(2),
                  );
                  expect(
                    trigger
                        .containerEffects!
                        .behindContent!
                        .shadows
                        .single
                        .color,
                    neutral.scale.step(7),
                  );
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
      },
    );
  }

  test('fixed role scales follow scaling and touch targets never shrink', () {
    for (final scaling in FortalScaling.values) {
      final tokens = buildFortalScopeTokens(
        FortalThemeData.light(scaling: scaling),
      );
      final spacing = {
        FortalTokens.space1: 4,
        FortalTokens.space2: 8,
        FortalTokens.space3: 12,
        FortalTokens.space4: 16,
        FortalTokens.space5: 24,
        FortalTokens.space6: 32,
        FortalTokens.space7: 40,
        FortalTokens.space8: 48,
        FortalTokens.space9: 64,
      };
      for (final MapEntry(key: token, value: size) in spacing.entries) {
        expect(tokens[token], size * scaling.factor);
      }
      expect(
        (tokens[FortalTokens.text8] as TextStyle).fontSize,
        closeTo(34 * scaling.factor, 1e-9),
      );
      expect(tokens[FortalTokens.focusRingWidth], 2);
      expect(tokens[FortalTokens.focusRingOffset], 2);
      expect(tokens[FortalTokens.touchTargetMin], greaterThanOrEqualTo(40));
    }
  });

  testWidgets(
    'custom brand palettes inherit, and explicit named accents reset them',
    (tester) async {
      final captured = <String, Color>{};
      Widget capture(String name) => Builder(
        builder: (context) {
          captured[name] = FortalTokens.accent9.resolve(context);
          return const SizedBox();
        },
      );
      Widget configured(
        String name, {
        FortalAccentColor? accent,
        FortalColorTheme? accentPalette,
      }) => FortalTheme(
        theme: const FortalThemeData.light(accentPalette: mar),
        darkTheme: const FortalThemeData.dark(accentPalette: sol),
        accent: accent,
        accentPalette: accentPalette,
        child: capture(name),
      );
      for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
        await tester.pumpWidget(
          FortalTheme(
            accentPalette: mar,
            mode: mode,
            child: Column(
              children: [
                capture('root'),
                FortalTheme(child: capture('inherited')),
                FortalTheme(accent: .caju, child: capture('named')),
                FortalTheme(accentPalette: ceu, child: capture('custom')),
                configured('configured'),
                configured('configured-named', accent: .caju),
                configured(
                  'configured-custom',
                  accent: .caju,
                  accentPalette: ceu,
                ),
              ],
            ),
          ),
        );
        final dark = mode == FortalThemeMode.dark;
        final inherited = dark ? mar.dark : mar.light;
        final named = dark ? caju.dark : caju.light;
        final custom = dark ? ceu.dark : ceu.light;
        expect(captured, {
          'root': inherited.scale.step(9),
          'inherited': inherited.scale.step(9),
          'named': named.scale.step(9),
          'custom': custom.scale.step(9),
          'configured': (dark ? sol.dark : mar.light).scale.step(9),
          'configured-named': named.scale.step(9),
          'configured-custom': custom.scale.step(9),
        });
      }
      expect(
        const FortalThemeData.light(
          accentPalette: mar,
        ).copyWith(accent: .caju).accentPalette,
        isNull,
      );
    },
  );
}
