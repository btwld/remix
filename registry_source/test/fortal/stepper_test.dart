import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

const _steps = [
  FortalStep(label: 'Account', description: 'Your details'),
  FortalStep(label: 'Workspace', description: 'Name and region'),
  FortalStep(label: 'Invite', description: 'Add teammates'),
  FortalStep(label: 'Review', description: 'Confirm and finish'),
];

Widget _stepper({
  int current = 1,
  List<FortalStep> steps = _steps,
  double width = 560,
  Axis orientation = Axis.horizontal,
  FortalStepperDetails details = FortalStepperDetails.all,
  bool compact = false,
  bool reduceMotion = false,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: SizedBox(
    width: width,
    child: FortalStepper(
      steps: steps,
      current: current,
      orientation: orientation,
      details: details,
      compact: compact,
    ),
  ),
);

/// The discs, in step order. Each marker builds its ring before its disc.
List<BoxDecoration> _discs(WidgetTester tester) => [
  for (final (index, box)
      in tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .indexed)
    if (index.isOdd) box.decoration! as BoxDecoration,
];

Color _stroke(BoxDecoration disc) => (disc.border! as Border).top.color;

double _strokeWidth(BoxDecoration disc) => (disc.border! as Border).top.width;

/// How far each connector's fill has scaled along its track; an empty
/// connector paints no fill.
List<double> _fills(WidgetTester tester, {Axis axis = Axis.horizontal}) => [
  for (final clip in find.byType(ClipRRect).evaluate())
    if (find
            .descendant(
              of: find.byWidget(clip.widget),
              matching: find.byType(Transform),
            )
            .evaluate()
            .firstOrNull
        case final fill?)
      (fill.widget as Transform).transform.entry(
        axis == Axis.horizontal ? 0 : 1,
        axis == Axis.horizontal ? 0 : 1,
      )
    else
      0,
];

Color _textColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

/// A critically damped spring's progress [ms] after it starts.
double _spring(double stiffness, double ms) {
  final omega = math.sqrt(stiffness) * ms / 1000;

  return 1 - (1 + omega) * math.exp(-omega);
}

const _smooth = 304.6;

void main() {
  group('FortalStepper statuses', () {
    testWidgets('complete, current and upcoming markers', (tester) async {
      await tester.pumpRemixApp(_stepper(), accent: .orla);
      final colors = resolveFortalTokens(const FortalThemeData.light());
      final accent = colors.accent.scale.step(9);
      final [complete, current, upcoming, _] = _discs(tester);

      expect(complete.color, accent);
      expect(_stroke(complete), accent);
      expect(_strokeWidth(complete), 1);
      expect(find.byType(CustomPaint), findsWidgets);

      expect(current.color, colors.gray.scale.step(2));
      expect(_stroke(current), accent);
      expect(_strokeWidth(current), 1.5);

      expect(upcoming.color, colors.gray.scale.step(2));
      expect(_stroke(upcoming), colors.gray.scale.step(8));
      expect(_strokeWidth(upcoming), 1);

      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsOneWidget);
      expect(_textColor(tester, '2'), colors.gray.scale.step(12));
      expect(_textColor(tester, '3'), colors.gray.scale.step(10));
      expect(_textColor(tester, 'Account'), colors.gray.scale.step(11));
      expect(_textColor(tester, 'Workspace'), colors.gray.scale.step(12));
      expect(_textColor(tester, 'Invite'), colors.gray.scale.step(10));
      expect(_fills(tester), [1, 0, 0]);
    });

    testWidgets('28px markers, 13px labels and 12px details', (tester) async {
      await tester.pumpRemixApp(_stepper(), accent: .orla);
      final disc = find.byType(AnimatedContainer).at(1);
      final ring = find.byType(AnimatedContainer).at(0);

      expect(tester.getSize(disc), const Size.square(28));
      expect(tester.getSize(ring), const Size.square(36));
      expect(tester.getCenter(ring), tester.getCenter(disc));

      final label = tester.renderObject<RenderParagraph>(find.text('Account'));
      expect(label.text.style!.fontSize, 13);
      expect(label.text.style!.fontWeight, FontWeight.w500);
      expect(label.size.height, 20);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Your details'))
            .text
            .style!
            .fontSize,
        12,
      );
      // Marker, 12px, label.
      expect(
        tester.getTopLeft(find.text('Account')).dy -
            tester.getBottomLeft(disc).dy,
        12,
      );
    });

    testWidgets('only the current step shows its ring', (tester) async {
      await tester.pumpRemixApp(_stepper(), accent: .orla);
      final rings = [
        for (var index = 0; index < 8; index += 2)
          tester
              .widget<FortalAnimatedVisual>(
                find
                    .ancestor(
                      of: find.byType(AnimatedContainer).at(index),
                      matching: find.byType(FortalAnimatedVisual),
                    )
                    .first,
              )
              .visual
              .opacity,
      ];
      expect(rings, [0, 1, 0, 0]);
    });

    testWidgets('an error replaces the description and marks the step', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _stepper(
          steps: const [
            FortalStep(label: 'Account', description: 'Your details'),
            FortalStep(
              label: 'Workspace',
              description: 'Name and region',
              error: 'Name is taken',
            ),
          ],
        ),
        accent: .orla,
      );
      final danger = FortalTokens.error9.resolve(
        tester.element(find.byType(FortalStepper)),
      );

      expect(find.text('Name and region'), findsNothing);
      expect(_textColor(tester, 'Name is taken'), danger);
      expect(_stroke(_discs(tester)[1]), danger);
      expect(_strokeWidth(_discs(tester)[1]), 1.5);
      expect(find.text('2'), findsNothing);
    });

    testWidgets('details: current keeps only the current description', (
      tester,
    ) async {
      await tester.pumpRemixApp(_stepper(details: .current));
      expect(find.text('Name and region'), findsOneWidget);
      expect(find.text('Your details'), findsNothing);
      expect(find.text('Add teammates'), findsNothing);
    });

    testWidgets('a current past the last step completes every step', (
      tester,
    ) async {
      await tester.pumpRemixApp(_stepper(current: 9), accent: .orla);
      expect(_fills(tester), [1, 1, 1]);
      expect(find.text('4'), findsNothing);
    });
  });

  group('FortalStepper layout', () {
    testWidgets('a horizontal stepper fills its width with the connector '
        'between the markers', (tester) async {
      await tester.pumpRemixApp(_stepper());
      final box = tester.getRect(find.byType(FortalStepper));
      expect(box.width, 560);

      final first = tester.getRect(find.byType(AnimatedContainer).at(1));
      final second = tester.getRect(find.byType(AnimatedContainer).at(3));
      final track = tester.getRect(find.byType(ClipRRect).first);
      expect(track.height, 2);
      expect(track.center.dy, first.center.dy);
      expect(track.left - first.right, 8);
      expect(second.left - track.right, 8);
    });

    testWidgets('480px or narrower shows markers and names the current step '
        'underneath', (tester) async {
      await tester.pumpRemixApp(_stepper(width: 481));
      expect(find.text('Account'), findsOneWidget);

      await tester.pumpRemixApp(_stepper(width: 480));
      expect(find.text('Account'), findsNothing);
      expect(find.text('Workspace'), findsOneWidget);
      expect(find.text('Name and region'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Workspace')).dy -
            tester.getBottomLeft(find.byType(AnimatedContainer).at(1)).dy,
        12,
      );

      await tester.pumpRemixApp(_stepper(width: 480, current: 4));
      await tester.pumpAndSettle();
      expect(find.text('All steps complete'), findsOneWidget);
    });

    testWidgets('compact shows markers at any width', (tester) async {
      await tester.pumpRemixApp(_stepper(compact: true));
      expect(find.text('Account'), findsNothing);
      expect(find.text('Workspace'), findsOneWidget);

      await tester.pumpRemixApp(
        _stepper(compact: true, orientation: Axis.vertical),
      );
      expect(find.text('Workspace'), findsNothing);
    });

    testWidgets('a vertical stepper puts the label beside the marker and the '
        'connector below it', (tester) async {
      await tester.pumpRemixApp(_stepper(orientation: Axis.vertical));
      final first = tester.getRect(find.byType(AnimatedContainer).at(1));
      final second = tester.getRect(find.byType(AnimatedContainer).at(3));
      final label = tester.getRect(find.text('Account'));
      final track = tester.getRect(find.byType(ClipRRect).first);

      expect(label.left - first.right, 12);
      expect(label.top - first.top, 4);
      expect(track.width, 2);
      expect(track.center.dx, first.center.dx);
      expect(track.top - first.bottom, 6);
      expect(second.top - track.bottom, 6);
    });

    testWidgets('lays out without a width bound', (tester) async {
      await tester.pumpRemixApp(
        UnconstrainedBox(child: FortalStepper(steps: _steps, current: 1)),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Review'), findsOneWidget);
    });
  });

  group('FortalStepper semantics', () {
    testWidgets('each step reads its label, status and detail on the first '
        'frame', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_stepper());

      expect(
        tester.getSemantics(find.bySemanticsLabel('Account, Completed')).value,
        'Your details',
      );
      expect(find.bySemanticsLabel('Workspace, Current step'), findsOneWidget);
      expect(find.bySemanticsLabel('Invite, Not started'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a compact stepper keeps every step readable', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_stepper(compact: true));

      expect(find.bySemanticsLabel('Account, Completed'), findsOneWidget);
      expect(find.bySemanticsLabel('Workspace, Current step'), findsOneWidget);
      expect(find.bySemanticsLabel('Review, Not started'), findsOneWidget);
      // The caption repeats the current step for sighted users only.
      expect(find.bySemanticsLabel('Workspace'), findsNothing);
      semantics.dispose();
    });

    testWidgets('a step is readable while its detail fades in', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_stepper(details: .current));
      await tester.pumpRemixApp(_stepper(details: .current, current: 2));
      await tester.pump();

      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Invite, Current step'))
            .value,
        'Add teammates',
      );
      semantics.dispose();
    });

    testWidgets('an errored step reads the error', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(
        _stepper(
          steps: const [
            FortalStep(label: 'Account'),
            FortalStep(label: 'Workspace', error: 'Name is taken'),
          ],
        ),
      );
      expect(
        tester
            .getSemantics(
              find.bySemanticsLabel('Workspace, Error, Current step'),
            )
            .value,
        'Name is taken',
      );
      semantics.dispose();
    });

    testWidgets('a changed step list announces each change of progress once', (
      tester,
    ) async {
      Future<List<String>> show(int count, {int current = 3}) async {
        await tester.pumpRemixApp(
          _stepper(
            current: current,
            compact: true,
            steps: _steps.take(count).toList(),
          ),
        );
        await tester.pumpAndSettle();

        return [for (final event in tester.takeAnnouncements()) event.message];
      }

      expect(await show(3), isEmpty);
      expect(await show(4), ['Step 4 of 4: Review']);
      expect(find.text('Review'), findsOneWidget);
      expect(await show(4), isEmpty);
      expect(await show(3), ['All steps complete']);
      expect(find.text('All steps complete'), findsOneWidget);
      expect(await show(2), isEmpty);
      expect(await show(2, current: 1), ['Step 2 of 2: Workspace']);
      expect(await show(4, current: 1), ['Step 2 of 4: Workspace']);
    });

    testWidgets('announces the new current step, completion and errors '
        'politely', (tester) async {
      await tester.pumpRemixApp(_stepper());
      expect(tester.takeAnnouncements(), isEmpty);

      await tester.pumpRemixApp(_stepper(current: 2));
      final step = tester.takeAnnouncements().single;
      expect(step.message, 'Step 3 of 4: Invite');
      expect(step.assertiveness, Assertiveness.polite);

      await tester.pumpRemixApp(_stepper(current: 2));
      expect(tester.takeAnnouncements(), isEmpty);

      await tester.pumpRemixApp(_stepper(current: 4));
      expect(tester.takeAnnouncements().single.message, 'All steps complete');

      await tester.pumpRemixApp(
        _stepper(
          current: 4,
          steps: [
            ..._steps.take(3),
            const FortalStep(label: 'Review', error: 'Card declined'),
          ],
        ),
      );
      expect(
        tester.takeAnnouncements().single.message,
        'Review, Error: Card declined',
      );
      await tester.pumpAndSettle();
    });
  });

  group('FortalStepper motion', () {
    testWidgets('connectors fill on the smooth spring, 80ms apart', (
      tester,
    ) async {
      await tester.pumpRemixApp(_stepper());
      await tester.pumpRemixApp(_stepper(current: 3));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final fills = _fills(tester);
      expect(fills[0], 1);
      expect(fills[1], closeTo(_spring(_smooth, 100), 0.005));
      expect(fills[2], closeTo(_spring(_smooth, 20), 0.005));

      await tester.pumpAndSettle();
      expect(_fills(tester), [1, 1, 1]);
    });

    testWidgets('going back drains the far connector first', (tester) async {
      await tester.pumpRemixApp(_stepper(current: 3));
      await tester.pumpRemixApp(_stepper());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final fills = _fills(tester);
      expect(fills[2], closeTo(1 - _spring(_smooth, 100), 0.005));
      expect(fills[1], closeTo(1 - _spring(_smooth, 20), 0.005));
      await tester.pumpAndSettle();
    });

    testWidgets('a vertical connector fills downward', (tester) async {
      await tester.pumpRemixApp(_stepper(orientation: Axis.vertical));
      await tester.pumpRemixApp(
        _stepper(orientation: Axis.vertical, current: 2),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        _fills(tester, axis: Axis.vertical)[1],
        closeTo(_spring(_smooth, 100), 0.005),
      );
      expect(_fills(tester)[1], 1);
      final fill = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(ClipRRect),
              matching: find.byType(Transform),
            )
            .at(1),
      );
      expect(fill.alignment, Alignment.topCenter);
      await tester.pumpAndSettle();
    });

    testWidgets('the fill grows from the right in right-to-left', (
      tester,
    ) async {
      await tester.pumpRemixApp(_stepper(), textDirection: .rtl);
      final fill = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(ClipRRect),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(fill.alignment!.resolve(TextDirection.rtl), Alignment.centerRight);
      expect(
        tester.getCenter(find.byType(AnimatedContainer).at(1)).dx,
        greaterThan(tester.getCenter(find.byType(AnimatedContainer).at(3)).dx),
      );
    });

    testWidgets('under reduced motion every change is immediate', (
      tester,
    ) async {
      await tester.pumpRemixApp(_stepper(reduceMotion: true));
      await tester.pumpRemixApp(_stepper(current: 3, reduceMotion: true));
      await tester.pump();

      expect(_fills(tester), [1, 1, 1]);
      expect(
        tester
            .widget<AnimatedContainer>(find.byType(AnimatedContainer).at(1))
            .duration,
        Duration.zero,
      );
    });

    testWidgets('removing the stepper mid-change leaves nothing running', (
      tester,
    ) async {
      await tester.pumpRemixApp(_stepper());
      await tester.pumpRemixApp(_stepper(current: 3));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpRemixApp(const SizedBox());

      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('FortalStepper high contrast', () {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts strokes and track to 3:1 and '
          'muted text to 4.5:1 in ${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final page = colors.colorBackground;

        Future<void> pump({required bool highContrast}) => tester.pumpRemixApp(
          _stepper(),
          accent: .orla,
          mode: mode,
          highContrast: highContrast,
        );
        Color track() => tester
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byType(ClipRRect).last,
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color;

        await pump(highContrast: false);
        expect(contrastRatio(_stroke(_discs(tester)[2]), page), lessThan(3));
        expect(contrastRatio(track(), page), lessThan(3));
        // Dark muted text already clears 4.5:1.
        if (mode == .light) {
          expect(
            contrastRatio(_textColor(tester, 'Invite'), page),
            lessThan(4.5),
          );
        }

        await pump(highContrast: true);
        await tester.pumpAndSettle();
        final [complete, current, upcoming, _] = _discs(tester);
        expect(contrastRatio(_stroke(upcoming), page), greaterThanOrEqualTo(3));
        expect(contrastRatio(_stroke(current), page), greaterThanOrEqualTo(3));
        expect(contrastRatio(complete.color!, page), greaterThanOrEqualTo(3));
        expect(contrastRatio(track(), page), greaterThanOrEqualTo(3));
        for (final text in [
          'Account',
          'Workspace',
          'Invite',
          'Add teammates',
        ]) {
          expect(
            contrastRatio(_textColor(tester, text), page),
            greaterThanOrEqualTo(4.5),
            reason: text,
          );
        }
        for (final number in ['2', '3']) {
          expect(
            contrastRatio(
              _textColor(tester, number),
              colors.gray.scale.step(2),
            ),
            greaterThanOrEqualTo(4.5),
            reason: number,
          );
        }
        final fill = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(ClipRRect).first,
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final fillColor = (fill.decoration as BoxDecoration).color!;
        expect(contrastRatio(fillColor, page), greaterThanOrEqualTo(3));
        expect(contrastRatio(fillColor, track()), greaterThanOrEqualTo(3));
      });

      testWidgets('the error text and stroke hold their ratios in '
          '${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        await tester.pumpRemixApp(
          _stepper(
            steps: const [
              FortalStep(label: 'Account'),
              FortalStep(label: 'Workspace', error: 'Name is taken'),
            ],
          ),
          accent: .orla,
          mode: mode,
          highContrast: true,
        );
        expect(
          contrastRatio(
            _textColor(tester, 'Name is taken'),
            colors.colorBackground,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(_stroke(_discs(tester)[1]), colors.colorBackground),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}
