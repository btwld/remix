import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../../helpers/test_helpers.dart';

void main() {
  testWidgets('draws a three-quarter foreground ring, 1.5px thick', (
    tester,
  ) async {
    final ink = await resolveInFortalTheme(
      tester,
      (context) => FortalTokens.gray12.resolve(context),
    );

    await tester.pumpRemixApp(const FortalSpinner());
    await tester.pump();

    final painter = tester.widget<CustomPaint>(_spinnerPaint()).painter;
    expect(painter, isA<RemixSpinnerPainter>());
    final ring = painter! as RemixSpinnerPainter;
    expect(ring.indicatorColor, ink);
    expect(ring.strokeWidth * 2, 1.5);
    expect(ring.sweepAngle, closeTo(3 * pi / 2, 1e-9));
  });

  testWidgets('Fortal forwards one labelled loading status node', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpRemixApp(
        const FortalSpinner(
          semanticsLabel: 'Loading workspaces',
          semanticsValue: 'Connecting',
        ),
      );
      await tester.pump();

      final nodes = tester.semantics
          .simulatedAccessibilityTraversal()
          .where(
            (node) =>
                node.getSemanticsData().role == SemanticsRole.loadingSpinner,
          )
          .toList();
      expect(nodes, hasLength(1));
      expect(
        nodes.single,
        isSemantics(
          label: 'Loading workspaces',
          value: 'Connecting',
          hasTapAction: false,
          hasLongPressAction: false,
          hasIncreaseAction: false,
          hasDecreaseAction: false,
        ),
      );

      final spinner = tester.widget<RemixSpinner>(find.byType(RemixSpinner));
      expect(spinner.semanticsLabel, 'Loading workspaces');
      expect(spinner.semanticsValue, 'Connecting');
    } finally {
      semantics.dispose();
    }
  });
}

Finder _spinnerPaint() => find.descendant(
  of: find.byType(RemixSpinner),
  matching: find.byType(CustomPaint),
);
