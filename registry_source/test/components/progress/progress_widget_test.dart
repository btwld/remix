import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/semantics.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../../helpers/contrast.dart';
import '../../helpers/test_helpers.dart';

void main() {
  testWidgets('the default bar is a 7px bordered pill whose fill slides', (
    tester,
  ) async {
    final spec = await resolveInFortalTheme(
      tester,
      (context) => fortalProgressStyle().build(context).spec,
    );
    final container = spec.container.spec;
    final border =
        ((container.decoration! as BoxDecoration).border! as Border).top;

    expect(container.constraints?.maxHeight, 7);
    expect(border.width, 1);
    expect(spec.track.spec.constraints?.maxHeight, 5);
    expect(spec.indicatorFill, RemixProgressFill.slide);
  });

  for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
    testWidgets('theme high contrast holds the fill and frame at 3:1 under '
        'every accent (${mode.name})', (tester) async {
      for (final accent in FortalAccentColor.values) {
        late ProgressSpec spec;
        late Color page;
        await tester.pumpRemixApp(
          Builder(
            builder: (context) {
              spec = fortalProgressStyle().build(context).spec;
              page = FortalTokens.colorBackground.resolve(context);
              return const SizedBox.shrink();
            },
          ),
          accent: accent,
          mode: mode,
          highContrast: true,
        );
        Color fill(StyleSpec<BoxSpec> box) =>
            (box.spec.decoration! as BoxDecoration).color!;
        final frame =
            ((spec.container.spec.decoration! as BoxDecoration).border!
                    as Border)
                .top
                .color;

        expect(
          contrastRatio(fill(spec.indicator), fill(spec.track)),
          greaterThanOrEqualTo(3),
          reason: accent.name,
        );
        expect(contrastRatio(frame, page), greaterThanOrEqualTo(3));
      }
    });
  }

  testWidgets('Fortal forwards one named normalized progress node', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpRemixApp(
        const FortalProgress(
          value: 0.42,
          semanticsLabel: 'Uploading workspace',
        ),
      );
      await tester.pump();

      final nodes = tester.semantics
          .simulatedAccessibilityTraversal()
          .where(
            (node) => node.getSemanticsData().role == SemanticsRole.progressBar,
          )
          .toList();
      expect(nodes, hasLength(1));
      expect(
        nodes.single,
        isSemantics(
          label: 'Uploading workspace',
          value: '42',
          minValue: '0',
          maxValue: '100',
          hasTapAction: false,
          hasLongPressAction: false,
          hasIncreaseAction: false,
          hasDecreaseAction: false,
        ),
      );

      final progress = tester.widget<RemixProgress>(find.byType(RemixProgress));
      expect(progress.semanticsLabel, 'Uploading workspace');
      expect(progress.semanticsValue, isNull);
    } finally {
      semantics.dispose();
    }
  });
  testWidgets('updates the existing progress node', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      var value = 0.25;
      late StateSetter update;

      await tester.pumpRemixApp(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return FortalProgress(
              value: value,
              semanticsLabel: 'Uploading workspace',
            );
          },
        ),
      );
      await tester.pump();

      List<SemanticsNode> progressNodes() => tester.semantics
          .simulatedAccessibilityTraversal()
          .where(
            (node) => node.getSemanticsData().role == SemanticsRole.progressBar,
          )
          .toList();

      final initialNode = progressNodes().single;
      expect(initialNode.getSemanticsData().value, '25');

      update(() => value = 0.75);
      await tester.pump();

      final updatedNodes = progressNodes();
      expect(updatedNodes, hasLength(1));
      expect(updatedNodes.single.id, initialNode.id);
      expect(updatedNodes.single.getSemanticsData().value, '75');
    } finally {
      semantics.dispose();
    }
  });
}
