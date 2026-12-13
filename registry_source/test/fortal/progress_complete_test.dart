import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

/// Every fill a [FortalProgress] paints: the track's and the indicator's.
Set<Color> _fills(WidgetTester tester) => {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(FortalProgress),
      matching: find.byType(DecoratedBox),
    ),
  ))
    if ((box.decoration as BoxDecoration).color case final color?) color,
};

void main() {
  for (final mode in FortalThemeMode.values) {
    testWidgets('a full bar fills in the success color (${mode.name})', (
      tester,
    ) async {
      late Color success;
      late Color accent;
      late Color track;
      Widget bar(double value, {bool highContrast = false}) => Builder(
        builder: (context) {
          success = FortalTokens.success.resolve(context);
          // Mar's raw step 9 needs the stronger step only in light mode.
          accent =
              (FortalTheme.of(context).isDark
                      ? FortalTokens.accent9
                      : FortalTokens.accent10)
                  .resolve(context);
          track = FortalTokens.gray3.resolve(context);
          return FortalProgress(value: value, highContrast: highContrast);
        },
      );

      await tester.pumpRemixApp(bar(0.99), mode: mode);
      expect(_fills(tester), contains(accent));
      expect(_fills(tester), isNot(contains(success)));

      await tester.pumpRemixApp(bar(1), mode: mode);
      expect(_fills(tester), contains(success));
      expect(_fills(tester), isNot(contains(accent)));
      expect(contrastRatio(success, track), greaterThanOrEqualTo(3));

      await tester.pumpRemixApp(bar(1, highContrast: true), mode: mode);
      expect(_fills(tester), contains(success));
    });
  }

  testWidgets('partial fills stand out from the remaining track', (
    tester,
  ) async {
    for (final accent in FortalAccentColor.values) {
      for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
        await resolveInFortalTheme(
          tester,
          (context) {
            for (final variant in FortalProgressVariant.values) {
              final spec = fortalProgressStyle(
                variant: variant,
              ).build(context).spec;
              final fill = spec.indicator.spec.decoration! as BoxDecoration;
              final track = spec.track.spec.decoration! as BoxDecoration;
              expect(
                contrastRatio(fill.color!, track.color!),
                greaterThanOrEqualTo(3),
                reason: '$accent/$mode/$variant',
              );
            }
          },
          accent: accent,
          mode: mode,
        );
      }
    }
  });

  testWidgets('a caller fill outlasts completion', (tester) async {
    const fill = Color(0xff123456);
    await tester.pumpRemixApp(
      FortalProgress(value: 1, style: ProgressStyler().indicatorColor(fill)),
    );

    expect(_fills(tester), contains(fill));
  });

  testWidgets('the recipe alone keeps the accent fill', (tester) async {
    late Color accent;
    final spec = await resolveInFortalTheme(tester, (context) {
      accent = FortalTokens.accent10.resolve(context);
      return fortalProgressStyle().build(context).spec;
    });

    expect((spec.indicator.spec.decoration! as BoxDecoration).color, accent);
  });
}
