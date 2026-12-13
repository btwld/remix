import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';

double _springFrom(SpringDescription spring, double from, Duration elapsed) =>
    SpringSimulation(
      spring,
      from,
      1,
      0,
    ).x(elapsed.inMicroseconds / Duration.microsecondsPerSecond);

double _scaleOf(WidgetTester t, Finder disc) => t
    .widget<Transform>(
      find.descendant(of: disc, matching: find.byType(Transform)).last,
    )
    .transform
    .storage[0];

void main() {
  testWidgets('a new selection disc grows from 70% on the snappy spring', (
    t,
  ) async {
    await t.pumpRemixApp(const _Single());
    await t.pumpAndSettle();
    expect(find.byType(AnimatedPositioned), findsNothing);

    await t.tap(find.text('20'));
    await t.pump();
    const elapsed = Duration(milliseconds: 40);
    await t.pump(elapsed);

    expect(
      _scaleOf(t, find.byKey(const ValueKey('start'))),
      moreOrLessEquals(
        _springFrom(FortalMotion.springSnappy, 0.7, elapsed),
        epsilon: 1e-3,
      ),
    );
  });

  testWidgets("a range's end disc grows from 80% on the morph spring", (
    t,
  ) async {
    await t.pumpRemixApp(const _Range());
    await t.tap(find.text('10'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('start')), findsOneWidget);
    expect(find.byKey(const ValueKey('end')), findsNothing);

    await t.tap(find.text('20'));
    await t.pump();
    const elapsed = Duration(milliseconds: 60);
    await t.pump(elapsed);

    expect(
      _scaleOf(t, find.byKey(const ValueKey('end'))),
      moreOrLessEquals(
        _springFrom(FortalMotion.springMorph, 0.8, elapsed),
        epsilon: 1e-3,
      ),
    );
  });

  testWidgets('the picker popover fades in over 150ms on the enter ease', (
    t,
  ) async {
    final transition = fortalCalendarPanelTransition;
    final controller = AnimationController(
      vsync: t,
      duration: transition.duration,
    );
    addTearDown(controller.dispose);
    await t.pumpRemixApp(
      Builder(
        builder: (context) => transition.builder(
          context,
          RemixPanelTransitionInfo(
            animation: controller,
            anchorRect: Rect.zero,
          ),
          const SizedBox(width: 10, height: 10),
        ),
      ),
    );

    void seek(Duration elapsed) => controller.value =
        elapsed.inMicroseconds / transition.duration.inMicroseconds;

    for (final ms in [30, 60, 120]) {
      seek(Duration(milliseconds: ms));
      await t.pump();
      expect(
        t.widget<Opacity>(find.byType(Opacity)).opacity,
        moreOrLessEquals(
          FortalMotion.easeEnter.transform(ms / 150),
          epsilon: 1e-3,
        ),
        reason: '$ms ms',
      );
    }
    seek(FortalMotion.fast);
    await t.pump();
    expect(t.widget<Opacity>(find.byType(Opacity)).opacity, 1);
  });
}

class _Single extends StatefulWidget {
  const _Single();

  @override
  State<_Single> createState() => _SingleState();
}

class _SingleState extends State<_Single> {
  DateTime? _value;

  @override
  Widget build(BuildContext context) => FortalCalendar(
    value: _value,
    firstDate: DateTime(2025),
    lastDate: DateTime(2028, 12, 31),
    currentDate: DateTime(2026, 11, 6),
    onChanged: (next) => setState(() => _value = next),
  );
}

class _Range extends StatefulWidget {
  const _Range();

  @override
  State<_Range> createState() => _RangeState();
}

class _RangeState extends State<_Range> {
  CivilDateRange? _value;

  @override
  Widget build(BuildContext context) => FortalRangeCalendar(
    value: _value,
    firstDate: DateTime(2025),
    lastDate: DateTime(2028, 12, 31),
    currentDate: DateTime(2026, 11, 6),
    onChanged: (next) => setState(() => _value = next),
  );
}
