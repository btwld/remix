import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';
import 'package:registry_source/src/fortal/theme/computed.dart'
    show mixOklabPremultiplied;

import '../../helpers/contrast.dart';

void main() {
  test('defaults to size2, soft and the neutral tone', () {
    const badge = FortalBadge(child: Text('New'));

    expect(badge.size, FortalBadgeSize.size2);
    expect(badge.variant, FortalBadgeVariant.soft);
    expect(badge.tone, FortalBadgeTone.neutral);
    expect(badge.pill, isFalse);
  });

  group('Fortal Badge geometry', () {
    for (final (size, padding, height, radius, fontSize) in const [
      (
        FortalBadgeSize.size1,
        EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        20.0,
        5.0,
        11.0,
      ),
      (
        FortalBadgeSize.size2,
        EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        24.0,
        6.0,
        12.0,
      ),
      (
        FortalBadgeSize.size3,
        EdgeInsets.symmetric(horizontal: 12, vertical: 6.5),
        28.0,
        7.0,
        13.0,
      ),
    ]) {
      testWidgets('${size.name} matches specified metrics', (tester) async {
        final spec = await _resolve(tester, fortalBadgeStyle(size: size));
        final box = spec.container.spec;
        final label = spec.label.spec.style!;

        expect(box.padding, padding);
        expect(box.constraints!.minHeight, height);
        expect(_radius(box), radius);
        expect(label.fontSize, fontSize);
        expect(label.height, 1);
        expect(label.letterSpacing, closeTo(fontSize * -0.005, 1e-9));
        expect(label.fontFeatures, const [FontFeature.tabularFigures()]);
        expect(label.fontWeight, FontWeight.w500);
      });

      testWidgets('${size.name} draws a ${height}px box', (tester) async {
        await tester.pumpWidget(
          FortalTheme(
            mode: .light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: FortalBadge(size: size, label: 'Badge'),
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byType(DecoratedBox)).height, height);
      });
    }

    testWidgets('scaling applies to metrics and full radius makes a pill', (
      tester,
    ) async {
      final scaled = await _resolve(
        tester,
        fortalBadgeStyle(size: .size3),
        scaling: .percent110,
      );
      final full = await _resolve(tester, fortalBadgeStyle(), radius: .full);
      final pill = await _resolve(tester, fortalBadgeStyle(pill: true));

      final padding = scaled.container.spec.padding!.resolve(TextDirection.ltr);
      expect(padding.left, closeTo(13.2, 1e-9));
      expect(scaled.container.spec.constraints!.minHeight, closeTo(30.8, 1e-9));
      expect(scaled.label.spec.style!.fontSize, closeTo(14.3, 1e-9));
      expect(_radius(full.container.spec), 9999);
      expect(_radius(pill.container.spec), 9999);
    });

    testWidgets('shrink-wraps its surface inside a bounded parent', (
      tester,
    ) async {
      const slotWidth = 110.0;
      const slotHeight = 48.0;
      await tester.pumpWidget(
        const FortalTheme(
          accent: .mar,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: slotWidth,
                height: slotHeight,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FortalBadge(child: Text('Active')),
                ),
              ),
            ),
          ),
        ),
      );

      final badgeSize = tester.getSize(find.byType(DecoratedBox));
      expect(badgeSize.width, lessThan(slotWidth));
      expect(badgeSize.height, lessThan(slotHeight));
    });
  });

  group('Fortal Badge tones', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';

      testWidgets('$mode: neutral is gray under every accent', (tester) async {
        for (final accent in FortalAccentColor.values) {
          final tokens = await _tokens(tester, accent: accent, dark: dark);
          final spec = await _resolve(
            tester,
            fortalBadgeStyle(),
            accent: accent,
            dark: dark,
          );

          expect(
            _color(spec.container.spec),
            mixOklabPremultiplied(
              tokens.surface,
              tokens.gray11,
              dark ? .12 : .10,
            ),
            reason: accent.name,
          );
          expect(
            spec.label.spec.style!.color,
            mixOklabPremultiplied(
              tokens.gray12,
              tokens.gray11,
              dark ? .94 : .84,
            ),
            reason: accent.name,
          );
        }
      });

      testWidgets('$mode: variants paint the tone formula', (tester) async {
        final tokens = await _tokens(tester, dark: dark);
        Future<BadgeSpec> resolve(FortalBadgeVariant variant) => _resolve(
          tester,
          fortalBadgeStyle(variant: variant, tone: .success),
          dark: dark,
        );
        final tint = mixOklabPremultiplied(
          tokens.surface,
          tokens.success,
          dark ? .12 : .10,
        );
        final hairline = mixOklabPremultiplied(
          tokens.gray7,
          tokens.success,
          dark ? .22 : .14,
        );

        final soft = await resolve(.soft);
        final surface = await resolve(.surface);
        final outline = await resolve(.outline);
        final solid = await resolve(.solid);

        expect(_color(soft.container.spec), tint);
        expect(_border(soft.container.spec), const Color(0x00000000));
        expect(_color(surface.container.spec), tint);
        expect(_border(surface.container.spec), hairline);
        expect(_color(outline.container.spec), const Color(0x00000000));
        expect(_border(outline.container.spec), hairline);
        expect(_color(solid.container.spec), tokens.success);
        expect(solid.label.spec.style!.color, tokens.background);
      });
    }

    testWidgets('neutral solid is ink and accent keeps the accent roles', (
      tester,
    ) async {
      final tokens = await _tokens(tester);
      final neutral = await _resolve(tester, fortalBadgeStyle(variant: .solid));
      final accent = await _resolve(
        tester,
        fortalBadgeStyle(variant: .solid, tone: .accent),
      );
      final accentHigh = await _resolve(
        tester,
        fortalBadgeStyle(variant: .solid, tone: .accent, highContrast: true),
      );

      expect(_color(neutral.container.spec), tokens.gray12);
      expect(neutral.label.spec.style!.color, tokens.background);
      expect(_color(accent.container.spec), tokens.accentSolid);
      expect(accent.label.spec.style!.color, tokens.accentContrast);
      expect(_color(accentHigh.container.spec), tokens.accent12);
      expect(accentHigh.label.spec.style!.color, tokens.accent1);
    });

    testWidgets('colors ease over 200ms on the standard curve', (tester) async {
      final style = fortalBadgeStyle();
      final animation = style.$animation! as CurveAnimationConfig;

      expect(animation.duration, FortalMotion.standard);
      expect(animation.curve, FortalMotion.easeStandard);
    });
  });

  group('Fortal Badge high contrast', () {
    // Tinted labels reach 7:1 on their fill, solid labels 4.5:1, and hairlines
    // 3:1 on the page, for every tone, variant and accent, through the family
    // flag and through the theme switch.
    for (final dark in [false, true]) {
      for (final themeSwitch in [false, true]) {
        final how = themeSwitch ? 'theme high contrast' : 'highContrast flag';
        testWidgets(
          '${dark ? 'dark' : 'light'}: $how lifts labels and hairlines',
          (tester) async {
            var worstLabel = double.infinity;
            var worstSolidLabel = double.infinity;
            var worstHairline = double.infinity;
            for (final accent in FortalAccentColor.values) {
              final tokens = await _tokens(tester, accent: accent, dark: dark);
              for (final tone in FortalBadgeTone.values) {
                for (final variant in FortalBadgeVariant.values) {
                  final spec = await _resolve(
                    tester,
                    fortalBadgeStyle(
                      variant: variant,
                      tone: tone,
                      highContrast: !themeSwitch,
                    ),
                    accent: accent,
                    dark: dark,
                    highContrast: themeSwitch,
                  );
                  final fill = Color.alphaBlend(
                    _color(spec.container.spec) ?? const Color(0x00000000),
                    tokens.background,
                  );
                  final label = contrastRatio(
                    spec.label.spec.style!.color!,
                    fill,
                  );
                  if (variant == .solid) {
                    worstSolidLabel = math.min(worstSolidLabel, label);
                  } else {
                    worstLabel = math.min(worstLabel, label);
                  }
                  if (variant == .surface || variant == .outline) {
                    worstHairline = math.min(
                      worstHairline,
                      contrastRatio(
                        _border(spec.container.spec)!,
                        tokens.background,
                      ),
                    );
                  }
                }
              }
            }

            expect(worstLabel, greaterThanOrEqualTo(7));
            expect(worstSolidLabel, greaterThanOrEqualTo(4.5));
            expect(worstHairline, greaterThanOrEqualTo(3));
          },
        );
      }
    }
  });
}

Future<BadgeSpec> _resolve(
  WidgetTester tester,
  BadgeStyler style, {
  FortalScaling scaling = .percent100,
  FortalRadius radius = .medium,
  FortalAccentColor accent = .mar,
  bool dark = false,
  bool highContrast = false,
}) async {
  late BadgeSpec result;
  await tester.pumpWidget(
    FortalTheme(
      accent: accent,
      mode: dark ? .dark : .light,
      scaling: scaling,
      radius: radius,
      highContrast: highContrast,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) {
          result = style.build(context).spec;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return result;
}

typedef _Tokens = ({
  Color accent1,
  Color accent12,
  Color accentSolid,
  Color accentContrast,
  Color background,
  Color surface,
  Color gray7,
  Color gray11,
  Color gray12,
  Color success,
});

Future<_Tokens> _tokens(
  WidgetTester tester, {
  FortalAccentColor accent = .mar,
  bool dark = false,
}) async {
  late _Tokens result;
  await tester.pumpWidget(
    FortalTheme(
      accent: accent,
      mode: dark ? .dark : .light,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) {
          Color token(ColorToken value) => MixScope.tokenOf(value, context);
          result = (
            accent1: token(FortalTokens.accent1),
            accent12: token(FortalTokens.accent12),
            accentSolid: token(FortalTokens.accentSolid),
            accentContrast: token(FortalTokens.accentContrast),
            background: token(FortalTokens.colorBackground),
            surface: token(FortalTokens.colorSurface),
            gray7: token(FortalTokens.gray7),
            gray11: token(FortalTokens.gray11),
            gray12: token(FortalTokens.gray12),
            success: token(FortalTokens.success),
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return result;
}

double _radius(BoxSpec box) => (box.decoration as BoxDecoration).borderRadius!
    .resolve(TextDirection.ltr)
    .topLeft
    .x;

Color? _color(BoxSpec box) => (box.decoration as BoxDecoration?)?.color;

Color? _border(BoxSpec box) =>
    ((box.decoration as BoxDecoration?)?.border as Border?)?.top.color;
