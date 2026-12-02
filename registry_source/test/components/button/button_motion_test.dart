import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('Fortal button motion', () {
    testWidgets('FortalButton thins on hover over 150ms and settles back', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        FortalButton.solid(label: 'Continue', onPressed: () {}),
      );

      await _expectHoverMotion(tester, target: find.byType(FortalButton));
    });

    testWidgets('FortalButton scales to 97% while held', (tester) async {
      await tester.pumpRemixApp(
        FortalButton.solid(label: 'Continue', onPressed: () {}),
      );
      await tester.pumpAndSettle();
      final target = find.byType(FortalButton);
      final width = tester.getSize(target).width;
      double drawnWidth() =>
          tester.getBottomRight(find.text('Continue')).dx -
          tester.getBottomLeft(find.text('Continue')).dx;
      final label = drawnWidth();

      final press = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(press.removePointer);
      await press.addPointer(location: tester.getCenter(target));
      await tester.pump();
      await press.down(tester.getCenter(target));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      // The tap reports its press after the press timeout; the scale then
      // runs its 150ms from that frame.
      await tester.pump(const Duration(milliseconds: 200));
      expect(drawnWidth(), closeTo(label * 0.97, 0.01));
      expect(tester.getSize(target).width, width, reason: 'layout unchanged');

      await press.up();
      await tester.pumpAndSettle();
      expect(drawnWidth(), closeTo(label, 0.01));
    });

    testWidgets('FortalIconButton thins on hover over 150ms and settles back', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        FortalIconButton.solid(
          icon: Icons.add,
          semanticLabel: 'Add',
          onPressed: () {},
        ),
      );

      await _expectHoverMotion(tester, target: find.byType(FortalIconButton));
    });

    group('loading', () {
      late RemixLoadingTransition transition;
      late AnimationController controller;

      Future<void> pumpPart(
        WidgetTester tester,
        RemixLoadingTransitionBuilder Function(RemixLoadingTransition) part,
      ) async {
        await resolveInFortalTheme(tester, (context) {
          transition = fortalButtonStyle()
              .build(context)
              .spec
              .loadingTransition!;
          return null;
        });
        controller = AnimationController(
          vsync: tester,
          duration: transition.duration,
          reverseDuration: transition.reverseDuration,
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          Builder(
            builder: (context) =>
                part(transition)(context, controller, const SizedBox()),
          ),
        );
      }

      double opacity(WidgetTester tester) =>
          tester.widget<Opacity>(find.byType(Opacity)).opacity;
      double scale(WidgetTester tester) => tester
          .widget<Transform>(find.byType(Transform))
          .transform
          .entry(0, 0);

      testWidgets('the spinner grows in on the snappy spring', (tester) async {
        await pumpPart(tester, (t) => t.spinnerBuilder);
        controller.forward();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));

        final t = 40 / transition.duration.inMilliseconds;
        expect(
          scale(tester),
          closeTo(.7 + .3 * FortalSpringCurve.snappy.transform(t), 1e-3),
        );
        expect(
          opacity(tester),
          closeTo(FortalMotion.easeEnter.transform(40 / 150), 1e-3),
        );
        await tester.pumpAndSettle();
      });

      testWidgets('the spinner leaves on the standard ease, fast first', (
        tester,
      ) async {
        await pumpPart(tester, (t) => t.spinnerBuilder);
        controller.value = 1;
        controller.reverse();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));

        final gone = FortalMotion.easeStandard.transform(.3);
        expect(opacity(tester), closeTo(1 - gone, 1e-3));
        expect(scale(tester), closeTo(1 - .2 * gone, 1e-3));
        await tester.pumpAndSettle();
      });

      testWidgets('the label fades out over 150ms on the standard ease', (
        tester,
      ) async {
        await pumpPart(tester, (t) => t.contentBuilder);
        controller.forward();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));

        expect(
          opacity(tester),
          closeTo(1 - FortalMotion.easeStandard.transform(60 / 150), 1e-3),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(opacity(tester), 0);
        await tester.pumpAndSettle();
      });
    });
  });
}

/// Hovers [target] and checks the solid button's opacity between rest (1)
/// and hover (0.91) partway through each 150ms transition.
Future<void> _expectHoverMotion(
  WidgetTester tester, {
  required Finder target,
}) async {
  await tester.pumpAndSettle();
  double opacity() => tester
      .widget<Opacity>(
        find.descendant(of: target, matching: find.byType(Opacity)).first,
      )
      .opacity;
  expect(opacity(), 1);

  final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(pointer.removePointer);
  await pointer.addPointer(location: Offset.zero);
  await tester.pump();
  await pointer.moveTo(tester.getCenter(target));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 30));

  expect(opacity(), allOf(lessThan(1), greaterThan(0.91)));

  await tester.pump(const Duration(milliseconds: 130));
  expect(opacity(), closeTo(0.91, 1e-9));

  await pointer.moveTo(Offset.zero);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 30));

  expect(opacity(), allOf(lessThan(1), greaterThan(0.91)));

  await tester.pumpAndSettle();
  expect(opacity(), 1);
}
