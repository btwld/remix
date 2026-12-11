import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

void main() {
  testWidgets('hover and focus draw no fill; focus draws the 2px ring', (
    tester,
  ) async {
    final hovered = await _resolve(tester, const {WidgetState.hovered});
    final focusedHovered = await _resolve(tester, const {
      WidgetState.focused,
      WidgetState.hovered,
    });

    expect(_containerColor(hovered.spec), isNull);
    expect(_containerColor(focusedHovered.spec), isNull);
    expect(hovered.spec.label.spec.style?.color, hovered.gray12);
    expect(focusedHovered.spec.containerEffects?.outline.width, 2);
  });

  for (final states in [
    {WidgetState.disabled},
    {WidgetState.disabled, WidgetState.hovered},
    {WidgetState.disabled, WidgetState.focused},
  ]) {
    testWidgets('a disabled tab keeps its resting ink, no fill and no ring '
        '(${states.join(', ')})', (tester) async {
      final disabled = await _resolve(tester, states);

      expect(disabled.spec.label.spec.style?.color, disabled.gray10);
      expect(disabled.spec.icon.spec.color, disabled.gray10);
      expect(_containerColor(disabled.spec), isNull);
      expect(disabled.spec.containerEffects?.outline.style, BorderStyle.none);
    });
  }

  testWidgets('a disabled selected tab keeps its medium label', (tester) async {
    final disabled = await _resolve(tester, const {
      WidgetState.disabled,
      WidgetState.selected,
    });

    expect(disabled.spec.label.spec.style?.fontWeight, FontWeight.w500);
    expect(disabled.spec.containerEffects?.outline.style, BorderStyle.none);
  });
}

Future<({TabSpec spec, Color gray10, Color gray12})> _resolve(
  WidgetTester tester,
  Set<WidgetState> states,
) async {
  late ({TabSpec spec, Color gray10, Color gray12}) result;

  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      child: WidgetsApp(
        color: Colors.black,
        builder: (context, child) => WidgetStateStyleOverride(
          states: states,
          child: Builder(
            builder: (context) {
              final style = fortalTabStyle().build(context);
              result = (
                spec: style.spec,
                gray10: MixScope.tokenOf(FortalTokens.gray10, context),
                gray12: MixScope.tokenOf(FortalTokens.gray12, context),
              );

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    ),
  );

  return result;
}

Color? _containerColor(TabSpec spec) {
  return _containerDecoration(spec)?.color;
}

BoxDecoration? _containerDecoration(TabSpec spec) =>
    spec.container.spec.box?.spec.decoration as BoxDecoration?;
