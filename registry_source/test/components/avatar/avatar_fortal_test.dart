import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../../helpers/contrast.dart';

void main() {
  test('defaults to size3 and soft', () {
    const avatar = FortalAvatar(label: 'LF');

    expect(avatar.size, FortalAvatarSize.size3);
    expect(avatar.variant, FortalAvatarVariant.soft);
  });

  group('Fortal Avatar geometry', () {
    // Every size is a circle; the label size is shared by one and two
    // initials.
    const metrics = [
      (FortalAvatarSize.size1, 24.0, 10.0),
      (FortalAvatarSize.size2, 28.0, 10.0),
      (FortalAvatarSize.size3, 36.0, 12.0),
      (FortalAvatarSize.size4, 48.0, 13.0),
      (FortalAvatarSize.size5, 64.0, 15.0),
      (FortalAvatarSize.size6, 88.0, 20.0),
      (FortalAvatarSize.size7, 96.0, 20 * 96 / 88),
      (FortalAvatarSize.size8, 128.0, 20 * 128 / 88),
      (FortalAvatarSize.size9, 160.0, 20 * 160 / 88),
    ];

    for (final (size, dimension, fontSize) in metrics) {
      testWidgets('${size.name} is a ${dimension}px circle', (tester) async {
        final spec = await _resolve(
          tester,
          fortalAvatarStyle(size: size, fallbackLength: 1),
        );
        final box = spec.container.spec;
        final decoration = box.decoration as BoxDecoration;

        expect(box.constraints!.minWidth, dimension);
        expect(box.constraints!.maxWidth, dimension);
        expect(box.constraints!.minHeight, dimension);
        expect(box.constraints!.maxHeight, dimension);
        expect(
          decoration.borderRadius!.resolve(TextDirection.ltr).topLeft.x,
          9999,
        );
        for (final length in [1, 2]) {
          final label = (await _resolve(
            tester,
            fortalAvatarStyle(size: size, fallbackLength: length),
          )).label.spec.style!;
          expect(label.fontSize, closeTo(fontSize, 1e-9));
          expect(label.letterSpacing, closeTo(fontSize * -0.01, 1e-9));
        }
        expect(spec.label.spec.style!.height, 1);
        expect(spec.label.spec.style!.fontWeight, FontWeight.w500);
      });
    }

    for (final (scaling, factor) in const [
      (FortalScaling.percent100, 1.0),
      (FortalScaling.percent110, 1.1),
    ]) {
      testWidgets('icon sizes resolve before ${scaling.name} scaling', (
        tester,
      ) async {
        for (final (size, dimension, _) in metrics) {
          final spec = await _resolve(
            tester,
            fortalAvatarStyle(size: size, fallbackLength: 1),
            scaling: scaling,
          );

          expect(
            spec.icon.spec.size,
            closeTo(dimension * factor * 0.5, 1e-9),
            reason: '${size.name} must resolve to half its avatar dimension',
          );
        }
      });
    }

    testWidgets('default and builder icon paths share valid geometry', (
      tester,
    ) async {
      for (final (size, dimension, _) in metrics) {
        await tester.pumpWidget(
          FortalTheme(
            accent: .mar,
            mode: .light,
            child: WidgetsApp(
              color: const Color(0xFFFFFFFF),
              pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
                settings: settings,
                pageBuilder: (context, _, _) => builder(context),
              ),
              home: FortalAvatar(size: size, icon: Icons.person),
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: size.name);
        expect(
          tester.widget<Icon>(find.byIcon(Icons.person)).size,
          dimension * 0.5,
        );

        double? builderSize;
        await tester.pumpWidget(
          FortalTheme(
            accent: .mar,
            mode: .light,
            child: WidgetsApp(
              color: const Color(0xFFFFFFFF),
              pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
                settings: settings,
                pageBuilder: (context, _, _) => builder(context),
              ),
              home: FortalAvatar(
                size: size,
                icon: Icons.person,
                iconBuilder: (context, spec, icon) {
                  builderSize = spec.size;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: size.name);
        expect(builderSize, dimension * 0.5, reason: size.name);
      }
    });

    testWidgets('explicit pixel sizes and type scale with the theme', (
      tester,
    ) async {
      final spec = await _resolve(
        tester,
        fortalAvatarStyle(size: .size6, fallbackLength: 1),
        scaling: .percent110,
      );

      expect(spec.container.spec.constraints!.minWidth, closeTo(96.8, 1e-9));
      expect(spec.label.spec.style!.fontSize, closeTo(22, 1e-9));
    });

    testWidgets('small theme radius keeps the circle', (tester) async {
      final spec = await _resolve(
        tester,
        fortalAvatarStyle(size: .size9, fallbackLength: 1),
        radius: .small,
      );
      final decoration = spec.container.spec.decoration as BoxDecoration;

      expect(
        decoration.borderRadius!.resolve(TextDirection.ltr).topLeft.x,
        9999,
      );
    });
  });

  group('Fortal Avatar variants', () {
    testWidgets('soft is neutral under a colored accent; solid keeps ink', (
      tester,
    ) async {
      final soft = await _resolve(tester, fortalAvatarStyle());
      final softHigh = await _resolve(
        tester,
        fortalAvatarStyle(highContrast: true),
      );
      final solid = await _resolve(tester, fortalAvatarStyle(variant: .solid));
      final solidHigh = await _resolve(
        tester,
        fortalAvatarStyle(variant: .solid, highContrast: true),
      );
      final tokens = await _tokens(tester);

      expect(_color(soft), tokens.gray3);
      expect(_border(soft), tokens.gray7);
      expect(soft.label.spec.style!.color, tokens.gray12);
      expect(_border(softHigh), tokens.gray10);
      expect(softHigh.label.spec.style!.color, tokens.gray12);
      expect(_color(solid), tokens.accentSolid);
      expect(solid.label.spec.style!.color, tokens.accentContrast);
      expect(_color(solidHigh), tokens.accent12);
      expect(solidHigh.label.spec.style!.color, tokens.accent1);
    });

    for (final dark in [false, true]) {
      testWidgets(
        '${dark ? 'dark' : 'light'}: theme high contrast lifts the hairline to 3:1',
        (tester) async {
          final normal = await _resolve(
            tester,
            fortalAvatarStyle(),
            dark: dark,
          );
          final lifted = await _resolve(
            tester,
            fortalAvatarStyle(),
            dark: dark,
            highContrast: true,
          );
          final tokens = await _tokens(tester, dark: dark);

          expect(
            contrastRatio(_border(normal)!, tokens.background),
            lessThan(3),
          );
          expect(
            contrastRatio(_border(lifted)!, tokens.background),
            greaterThanOrEqualTo(3),
          );
          expect(
            contrastRatio(lifted.label.spec.style!.color!, _color(lifted)!),
            greaterThanOrEqualTo(4.5),
          );
        },
      );
    }

    testWidgets('a photo fades in from a 4px blur over 200ms', (tester) async {
      final spec = await _resolve(tester, fortalAvatarStyle());

      expect(
        spec.imageTransition,
        const RemixAvatarImageTransition(
          duration: FortalMotion.standard,
          curve: FortalMotion.easeEnter,
          blurSigma: FortalMotion.blurSoft,
        ),
      );
    });
  });

  group('Fortal Avatar status dot', () {
    for (final (size, dot, ring) in const [
      (FortalAvatarSize.size2, 8.0, 1.5),
      (FortalAvatarSize.size3, 10.0, 2.0),
      (FortalAvatarSize.size4, 12.0, 2.0),
      (FortalAvatarSize.size6, 14.0, 2.0),
    ]) {
      testWidgets('${size.name} wears a ${dot}px dot in a ${ring}px ring', (
        tester,
      ) async {
        await _pumpStatus(tester, size: size, status: .online);
        final decoration = _dotDecoration(tester);

        expect(
          tester.getSize(find.byKey(const ValueKey(FortalAvatarStatus.online))),
          Size(dot, dot),
        );
        expect((decoration.border! as Border).top.width, ring);
      });
    }

    testWidgets('online is the success color and offline gray 10', (
      tester,
    ) async {
      final tokens = await _tokens(tester);
      await _pumpStatus(tester, status: .online);
      expect(_dotDecoration(tester).color, tokens.success);
      await _pumpStatus(tester, status: .offline);
      await tester.pumpAndSettle();
      expect(_dotDecoration(tester).color, tokens.gray10);
    });

    testWidgets('the dot sits inside the hairline at the bottom end corner', (
      tester,
    ) async {
      for (final (direction, corner) in const [
        (TextDirection.ltr, Offset(35, 35)),
        (TextDirection.rtl, Offset(1, 35)),
      ]) {
        await _pumpStatus(tester, status: .online, direction: direction);
        final avatar = tester.getTopLeft(find.byType(RemixAvatar));
        final dot = find.byKey(const ValueKey(FortalAvatarStatus.online));
        final end = direction == TextDirection.ltr
            ? tester.getBottomRight(dot)
            : tester.getBottomLeft(dot);

        expect(end - avatar, corner, reason: direction.name);
      }
    });

    testWidgets('a new status grows in while the old one shrinks away', (
      tester,
    ) async {
      await _pumpStatus(tester, status: null);
      await _pumpStatus(tester, status: .online);
      await tester.pump(const Duration(milliseconds: 16));

      final growing = find.ancestor(
        of: find.byKey(const ValueKey(FortalAvatarStatus.online)),
        matching: find.byType(Opacity),
      );
      expect(tester.widget<Opacity>(growing.first).opacity, lessThan(1));
      await tester.pumpAndSettle();
      expect(tester.widget<Opacity>(growing.first).opacity, 1);
    });
  });
}

Future<void> _pumpStatus(
  WidgetTester tester, {
  required FortalAvatarStatus? status,
  FortalAvatarSize size = .size3,
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  FortalTheme(
    mode: .light,
    child: Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: FortalAvatar(
          size: size,
          label: 'AL',
          badge: FortalAvatarStatusDot(status: status, size: size),
        ),
      ),
    ),
  ),
);

BoxDecoration _dotDecoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(FortalAvatarStatusDot),
                    matching: find.byType(DecoratedBox),
                  )
                  .last,
            )
            .decoration
        as BoxDecoration;

Future<AvatarSpec> _resolve(
  WidgetTester tester,
  AvatarStyler style, {
  FortalScaling scaling = .percent100,
  FortalRadius radius = .medium,
  bool dark = false,
  bool highContrast = false,
}) async {
  late AvatarSpec resolved;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: dark ? .dark : .light,
      scaling: scaling,
      radius: radius,
      highContrast: highContrast,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) {
          resolved = style.build(context).spec;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return resolved;
}

typedef _Tokens = ({
  Color accent1,
  Color accentSolid,
  Color accent12,
  Color accentContrast,
  Color background,
  Color gray3,
  Color gray7,
  Color gray10,
  Color gray12,
  Color success,
});

Future<_Tokens> _tokens(WidgetTester tester, {bool dark = false}) async {
  late _Tokens result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: dark ? .dark : .light,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) {
          Color token(ColorToken value) => MixScope.tokenOf(value, context);
          result = (
            accent1: token(FortalTokens.accent1),
            accentSolid: token(FortalTokens.accentSolid),
            accent12: token(FortalTokens.accent12),
            accentContrast: token(FortalTokens.accentContrast),
            background: token(FortalTokens.colorBackground),
            gray3: token(FortalTokens.gray3),
            gray7: token(FortalTokens.gray7),
            gray10: token(FortalTokens.gray10),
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

Color? _color(AvatarSpec spec) =>
    (spec.container.spec.decoration as BoxDecoration?)?.color;

Color? _border(AvatarSpec spec) =>
    ((spec.container.spec.decoration as BoxDecoration?)?.border as Border?)
        ?.top
        .color;
