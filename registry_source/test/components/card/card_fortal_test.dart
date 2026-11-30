import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';
import 'package:registry_source/src/fortal/theme/fortal_colors.dart'
    show fortalNeutral;

import '../../helpers/contrast.dart';
import '../../helpers/test_helpers.dart';

void main() {
  test('card API and defaults', () {
    expect(FortalCardVariant.values.map((v) => v.name), ['surface', 'ghost']);
    const card = FortalCard(child: Text('Panel'));
    expect(card.variant, FortalCardVariant.surface);
    expect(card.size, FortalCardSize.size1);
    expect(card.padded, isTrue);
  });

  for (final (size, padding, radius) in const [
    (FortalCardSize.size1, 18.0, 20.0),
    (FortalCardSize.size2, 20.0, 20.0),
    (FortalCardSize.size3, 24.0, 24.0),
    (FortalCardSize.size4, 32.0, 24.0),
    (FortalCardSize.size5, 48.0, 24.0),
  ]) {
    testWidgets(
      '${size.name} padding, radius, scaling and ghost compensation',
      (tester) async {
        for (final scaling in FortalScaling.values) {
          final surface = await _resolve(tester, size: size, scaling: scaling);
          final ghost = await _resolve(
            tester,
            size: size,
            scaling: scaling,
            variant: .ghost,
          );
          expect(
            surface.container.spec.padding,
            EdgeInsets.all(padding * scaling.factor),
          );
          final decoration =
              surface.container.spec.decoration! as BoxDecoration;
          expect(
            decoration.borderRadius!.resolve(TextDirection.ltr).topLeft.x,
            closeTo(radius * scaling.factor, 1e-9),
          );
          expect(
            ghost.container.spec.margin,
            EdgeInsets.all(-padding * scaling.factor),
          );
        }
      },
    );
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('$mode surface rests flat and lifts on hover', (tester) async {
      final scale = (dark ? fortalNeutral.dark : fortalNeutral.light).scale;
      final surface = dark ? const Color(0xff191919) : const Color(0xffffffff);
      for (final states in <Set<WidgetState>>[
        {},
        {WidgetState.hovered},
        {WidgetState.pressed},
        {WidgetState.selected},
        {WidgetState.focused},
      ]) {
        final card = await _resolve(tester, dark: dark, states: states);
        final decoration = card.container.spec.decoration! as BoxDecoration;
        final hovered = states.contains(WidgetState.hovered);
        final strong = hovered || states.contains(WidgetState.focused);

        // No press fill: only selection tints the surface.
        expect(
          decoration.color,
          states.contains(WidgetState.selected) ? scale.step(3) : surface,
          reason: '$states',
        );
        expect(
          decoration.border!.top.color,
          scale.step(strong ? 8 : 7),
          reason: '$states',
        );
        expect(
          decoration.boxShadow,
          hovered ? hasLength(dark ? 1 : 2) : isNull,
          reason: '$states',
        );
        expect(
          card.container.spec.transform?.getTranslation().y ?? 0,
          hovered ? -2 : 0,
          reason: '$states',
        );
      }
    });

    testWidgets('$mode theme high contrast lifts the frame to 3:1', (
      tester,
    ) async {
      final page = dark ? const Color(0xff141414) : const Color(0xffffffff);
      final normal = await _resolve(tester, dark: dark);
      final lifted = await _resolve(tester, dark: dark, highContrast: true);
      Color border(CardSpec card) =>
          (card.container.spec.decoration! as BoxDecoration).border!.top.color;

      expect(contrastRatio(border(normal), page), lessThan(3));
      expect(contrastRatio(border(lifted), page), greaterThanOrEqualTo(3));
    });
  }

  testWidgets('hover moves on the snappy spring; focus lands at once', (
    tester,
  ) async {
    Future<AnimationConfig?> animation(Set<WidgetState> states) async {
      late AnimationConfig? result;
      await tester.pumpWidget(
        FortalTheme(
          child: WidgetStateStyleOverride(
            states: states,
            child: Builder(
              builder: (context) {
                result = fortalCardStyle().build(context).animation;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return result;
    }

    final hovered = await animation({WidgetState.hovered});
    expect(
      (hovered! as SpringAnimationConfig).spring,
      FortalMotion.springSnappy,
    );
    expect(await animation({WidgetState.focused}), isNull);
  });

  testWidgets('an unpadded card runs content to the frame', (tester) async {
    late CardSpec spec;
    await tester.pumpWidget(
      FortalTheme(
        child: Builder(
          builder: (context) {
            spec = fortalCardStyle(padded: false).build(context).spec;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(spec.container.spec.padding, EdgeInsets.zero);
  });

  testWidgets('focus is outside, and disabled wins over focus', (tester) async {
    final focused = await _resolve(tester, states: {WidgetState.focused});
    expect(focused.containerEffects!.outline.width, 2);
    expect(focused.containerEffects!.outlineOffset, 2);
    final disabled = await _resolve(
      tester,
      states: {WidgetState.disabled, WidgetState.focused},
    );
    expect(disabled.containerEffects!.outline.style, BorderStyle.none);
  });

  testWidgets('a focused card hides its ring in touch mode', (tester) async {
    final strategy = FocusManager.instance.highlightStrategy;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    addTearDown(() => FocusManager.instance.highlightStrategy = strategy);

    await tester.pumpRemixApp(
      WidgetStateProvider(
        states: const {WidgetState.focused},
        child: const FortalCard(child: Text('Card')),
      ),
    );
    await tester.pumpAndSettle();

    final spec = tester.resolvedSpecOf<CardSpec>(find.text('Card'));
    expect(spec.containerEffects?.outline.width ?? 0, 0);
  });

  testWidgets('a card clips its content to the frame', (tester) async {
    final spec = await _resolve(tester);
    expect(spec.container.spec.clipBehavior, Clip.antiAlias);
  });

  testWidgets('ghost state fills keep their independent semantics', (
    tester,
  ) async {
    for (final (states, color) in [
      (<WidgetState>{}, const Color(0x00000000)),
      ({WidgetState.hovered}, fortalNeutral.light.scale.alphaStep(3)),
      ({WidgetState.pressed}, fortalNeutral.light.scale.alphaStep(4)),
      ({WidgetState.selected}, fortalNeutral.light.scale.alphaStep(3)),
    ]) {
      final card = await _resolve(tester, variant: .ghost, states: states);
      expect((card.container.spec.decoration! as BoxDecoration).color, color);
    }
  });
}

Future<CardSpec> _resolve(
  WidgetTester tester, {
  FortalCardSize size = .size1,
  FortalCardVariant variant = .surface,
  FortalScaling scaling = .percent100,
  bool dark = false,
  bool highContrast = false,
  Set<WidgetState> states = const {},
}) async {
  late CardSpec result;
  await tester.pumpWidget(
    FortalTheme(
      mode: dark ? .dark : .light,
      scaling: scaling,
      highContrast: highContrast,
      child: WidgetStateStyleOverride(
        states: states,
        child: Builder(
          builder: (context) {
            result = fortalCardStyle(
              size: size,
              variant: variant,
            ).build(context).spec;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return result;
}
