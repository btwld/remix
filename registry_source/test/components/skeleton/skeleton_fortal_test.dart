import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../../helpers/contrast.dart';

void main() {
  for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
    testWidgets('a block dims to 52% and back on a calm, finite pulse '
        '(${mode.name})', (tester) async {
      final result = await _resolve(tester, mode: mode);
      final spec = result.spec;
      final box = spec.container.spec;
      final decoration = box.decoration! as BoxDecoration;
      final fill = decoration.color!;

      // The border mixed 38% into the surface: between the two, nearer the
      // surface.
      expect(fill, isNot(result.surface));
      expect(
        contrastRatio(fill, result.surface),
        lessThan(contrastRatio(result.border, result.surface)),
      );
      expect(spec.pulseColor, fill.withValues(alpha: .52));
      expect(spec.duration, const Duration(milliseconds: 900));
      expect(spec.curve, FortalMotion.easeInOut);
      expect(spec.cycles, 11);
      expect(box.constraints?.minHeight, 12);
      expect(
        (decoration.borderRadius! as BorderRadius).topLeft,
        const Radius.circular(14),
      );
    });
  }

  testWidgets('content fades in over 200ms as it rises 4px', (tester) async {
    final spec = (await _resolve(tester)).spec;

    expect(spec.revealDuration, FortalMotion.standard);
    expect(spec.revealCurve, FortalMotion.easeEnter);
    expect(spec.revealOffset, const Offset(0, 4));
  });

  testWidgets('space and radius metrics scale with Fortal', (tester) async {
    final result = await _resolve(tester, scaling: .percent110);
    final box = result.spec.container.spec;
    final decoration = box.decoration! as BoxDecoration;

    expect(box.constraints?.minHeight, closeTo(13.2, 1e-9));
    expect(
      (decoration.borderRadius! as BorderRadius).topLeft.x,
      closeTo(15.4, 1e-9),
    );
  });
}

Future<({SkeletonSpec spec, Color surface, Color border})> _resolve(
  WidgetTester tester, {
  FortalScaling scaling = FortalScaling.percent100,
  FortalThemeMode mode = FortalThemeMode.light,
}) async {
  late ({SkeletonSpec spec, Color surface, Color border}) result;
  await tester.pumpWidget(
    FortalTheme(
      scaling: scaling,
      mode: mode,
      child: Builder(
        builder: (context) {
          result = (
            spec: fortalSkeletonStyle().build(context).spec,
            surface: MixScope.tokenOf(FortalTokens.colorSurface, context),
            border: MixScope.tokenOf(FortalTokens.gray8, context),
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return result;
}
