import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';

/// A loading button draws the ring [FortalSpinner] draws at its default
/// size. Only the ink differs: the button's ring follows its label.
void main() {
  Object ring(SpinnerSpec spec) => (
    size: spec.size,
    strokeWidth: spec.strokeWidth,
    sweepAngle: spec.sweepAngle,
    duration: spec.duration,
    leafRadius: spec.leafRadius,
    opacity: spec.opacity,
    trackColor: spec.trackColor,
    trackStrokeWidth: spec.trackStrokeWidth,
    strokeCap: spec.strokeCap,
  );

  testWidgets('button and icon button loading rings match the spinner', (
    tester,
  ) async {
    final spinner = await resolveInFortalTheme(
      tester,
      (context) => fortalSpinnerStyle().build(context).spec,
    );
    expect(spinner.size, 16);
    expect(spinner.strokeWidth, 0.75);

    for (final variant in FortalButtonVariant.values) {
      for (final size in FortalButtonSize.values) {
        final button = await resolveInFortalTheme(
          tester,
          (context) => fortalButtonStyle(
            variant: variant,
            size: size,
          ).build(context).spec.spinner.spec,
        );
        expect(ring(button), ring(spinner), reason: 'button $variant $size');
      }
    }
    for (final variant in FortalIconButtonVariant.values) {
      for (final size in FortalIconButtonSize.values) {
        final button = await resolveInFortalTheme(
          tester,
          (context) => fortalIconButtonStyle(
            variant: variant,
            size: size,
          ).build(context).spec.spinner.spec,
        );
        expect(
          ring(button),
          ring(spinner),
          reason: 'icon button $variant $size',
        );
      }
    }
  });
}
