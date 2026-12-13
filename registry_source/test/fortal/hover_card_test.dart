import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

const _body = 'Opens the billing settings.';

const _profile = FortalHoverCardProfile(
  name: 'Ana Souza',
  role: 'Product designer, Payments',
  bio: 'Leads checkout and billing design.',
  stats: [
    FortalHoverCardStat(value: '12', label: 'Projects'),
    FortalHoverCardStat(value: '148', label: 'Reviews'),
  ],
  meta: Text('Lisbon, 10:42 local time'),
);

Widget _card({
  Widget content = const Text(_body),
  VoidCallback? onPressed,
  ValueChanged<bool>? onOpenChanged,
  bool reduceMotion = false,
}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(800, 600),
    disableAnimations: reduceMotion,
  ),
  child: Align(
    alignment: const Alignment(0, -0.5),
    child: FortalHoverCard(
      content: content,
      onOpenChanged: onOpenChanged,
      child: FortalButton.surface(
        label: 'Trigger',
        onPressed: onPressed ?? () {},
      ),
    ),
  ),
);

Future<TestGesture> _hover(WidgetTester tester, Finder target) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: const Offset(1, 1));
  await gesture.moveTo(tester.getCenter(target));
  await tester.pump();

  return gesture;
}

Future<TestGesture> _open(WidgetTester tester) async {
  final gesture = await _hover(tester, find.text('Trigger'));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();

  return gesture;
}

/// The card's painted box: the nearest decorated ancestor of its content.
Finder _panel(String text) => find
    .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
    .first;

BoxDecoration _decoration(WidgetTester tester, String text) =>
    tester.widget<DecoratedBox>(_panel(text)).decoration as BoxDecoration;

List<String> _semanticLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    if (node.tooltip.isNotEmpty) labels.add(node.tooltip);
    node.visitChildren((child) {
      visit(child);

      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );

  return labels;
}

void main() {
  group('FortalHoverCard opening', () {
    testWidgets('opens after the pointer rests 500ms and closes 140ms after '
        'it leaves', (tester) async {
      final changes = <bool>[];
      await tester.pumpRemixApp(_card(onOpenChanged: changes.add));
      final gesture = await _hover(tester, find.text('Trigger'));

      await tester.pump(const Duration(milliseconds: 490));
      expect(find.text(_body), findsNothing);
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text(_body), findsOneWidget);
      await tester.pumpAndSettle();
      expect(changes, [true]);

      await gesture.moveTo(const Offset(1, 1));
      // Two frames, so a fade that had begun would have advanced.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 30));
      // Still fully shown: the fade out has not begun.
      expect(
        tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.text(_body),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity,
        1,
      );
      expect(changes, [true]);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
      expect(find.text(_body), findsNothing);
    });

    testWidgets('stays open while the pointer is over the card', (
      tester,
    ) async {
      await tester.pumpRemixApp(_card());
      final gesture = await _hover(tester, find.text('Trigger'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      await gesture.moveTo(tester.getCenter(find.text(_body)));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(_body), findsOneWidget);
    });

    testWidgets('keyboard focus on the trigger opens it without the wait', (
      tester,
    ) async {
      await tester.pumpRemixApp(_card());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text(_body), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('Escape closes the preview and leaves focus on the link', (
      tester,
    ) async {
      final link = FocusNode();
      addTearDown(link.dispose);
      final changes = <bool>[];
      await tester.pumpRemixApp(
        FortalHoverCard(
          content: const FortalHoverCardProfile(name: 'e\u0301lodie Li'),
          onOpenChanged: changes.add,
          child: FortalLink('@elodie', focusNode: link, onPressed: () {}),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('E\u0301L'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(FortalHoverCardProfile), findsNothing);
      expect(link.hasFocus, isTrue);
      expect(changes, [true, false]);
    });

    testWidgets(
      'long press in a dialog previews the profile without following the link',
      (tester) async {
        var visits = 0;
        void openProfile() => visits++;

        await tester.pumpRemixApp(
          Builder(
            builder: (context) => FortalButton(
              label: 'Open',
              onPressed: () => showFortalDialog<void>(
                context: context,
                barrierLabel: 'Dismiss',
                builder: (_) => FortalDialog(
                  title: 'Team',
                  child: FortalHoverCard(
                    content: const FortalHoverCardProfile(
                      name: 'Ana Souza',
                      role: 'Product designer, Payments',
                    ),
                    child: FortalLink('@ana', onPressed: openProfile),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('Ana Souza'), findsNothing);
        await tester.longPress(find.text('@ana'));
        await tester.pumpAndSettle();
        expect(find.text('Ana Souza'), findsOneWidget);
        expect(visits, 0);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Ana Souza'), findsNothing);
        expect(find.text('Team'), findsOneWidget);
        await tester.tap(find.text('@ana'));
        await tester.pumpAndSettle();
        expect(visits, 1);
      },
    );

    testWidgets('the trigger keeps its own tap, name and role', (tester) async {
      final semantics = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpRemixApp(_card(onPressed: () => presses++));

      await tester.tap(find.text('Trigger'));
      await tester.pump();
      expect(presses, 1);
      final node = tester.getSemantics(find.bySemanticsLabel('Trigger'));
      expect(node.flagsCollection.isButton, isTrue);
      await tester.pumpAndSettle();
      semantics.dispose();
    });

    testWidgets('removing a waiting or open card leaves no timer', (
      tester,
    ) async {
      await tester.pumpRemixApp(_card());
      await _hover(tester, find.text('Trigger'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpRemixApp(const SizedBox());

      await tester.pumpRemixApp(_card());
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpRemixApp(const SizedBox());
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('FortalHoverCard look', () {
    testWidgets('a 296px panel 8px under the trigger, start edges aligned', (
      tester,
    ) async {
      await tester.pumpRemixApp(_card(), accent: .orla);
      await _open(tester);
      final colors = resolveFortalTokens(const FortalThemeData.light());
      final trigger = tester.getRect(find.byType(RemixButton));
      final panel = tester.getRect(_panel(_body));
      final text = tester.getRect(find.text(_body));

      expect(panel.width, 296);
      expect(panel.top - trigger.bottom, 8);
      expect(panel.left, trigger.left);
      // 16px padding inside the 1px border.
      expect(text.left - panel.left, 17);
      expect(text.top - panel.top, 17);

      final decoration = _decoration(tester, _body);
      expect(decoration.color, colors.colorPanelSolid);
      expect(decoration.borderRadius, BorderRadius.circular(20));
      expect(
        (decoration.border! as Border).top.color,
        colors.gray.scale.step(7),
      );
      expect((decoration.border! as Border).top.width, 1);
      expect(
        decoration.boxShadow,
        FortalTokens.shadow5.resolve(tester.element(find.text(_body))),
      );

      final style = tester
          .renderObject<RenderParagraph>(find.text(_body))
          .text
          .style!;
      expect(style.fontSize, 15);
      expect(style.color, colors.gray.scale.step(12));
    });

    testWidgets('a card with little content keeps the full width', (
      tester,
    ) async {
      await tester.pumpRemixApp(_card(content: const Text('Hi')));
      await _open(tester);
      expect(tester.getRect(_panel('Hi')).width, 296);
    });

    testWidgets('the profile lays out portrait, identity, bio, stats and '
        'meta', (tester) async {
      await tester.pumpRemixApp(_card(content: _profile), accent: .orla);
      await _open(tester);
      final colors = resolveFortalTokens(const FortalThemeData.light());
      TextStyle style(String text) =>
          tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

      expect(find.text('AS'), findsOneWidget);
      final portrait = tester.getRect(
        find
            .ancestor(of: find.text('AS'), matching: find.byType(Container))
            .first,
      );
      expect(portrait.size, const Size.square(48));
      expect(tester.getRect(find.text('Ana Souza')).left - portrait.right, 12);

      expect(style('Ana Souza').fontSize, 15);
      expect(style('Ana Souza').fontWeight, FontWeight.w500);
      expect(style('Ana Souza').color, colors.gray.scale.step(12));
      expect(style('Product designer, Payments').fontSize, 13);
      expect(
        style('Product designer, Payments').color,
        colors.gray.scale.step(11),
      );
      expect(style('Leads checkout and billing design.').fontSize, 13);
      expect(style('148').fontSize, 15);
      expect(style('148').fontFeatures, const [FontFeature.tabularFigures()]);
      expect(style('Reviews').fontSize, 12);
      expect(style('Reviews').color, colors.gray.scale.step(10));
      expect(style('Lisbon, 10:42 local time').fontSize, 12);
      expect(
        style('Lisbon, 10:42 local time').color,
        colors.gray.scale.step(10),
      );

      // The label sits under its value, and stats sit 20px apart.
      expect(
        tester.getRect(find.text('Projects')).top,
        tester.getRect(find.text('12')).bottom,
      );
      expect(
        tester.getRect(find.text('148')).left -
            tester.getRect(find.text('Projects')).right,
        20,
      );
      expect(
        tester.getRect(find.text('Leads checkout and billing design.')).top -
            portrait.bottom,
        12,
      );
    });

    testWidgets('initials come from the first two words of the name', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _card(content: const FortalHoverCardProfile(name: ' maria da silva ')),
      );
      await _open(tester);
      expect(find.text('MD'), findsOneWidget);
    });
  });

  group('FortalHoverCard semantics', () {
    for (final reduceMotion in [false, true]) {
      testWidgets('the card is readable on its first frame'
          '${reduceMotion ? ' under reduced motion' : ''}', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpRemixApp(
          _card(content: _profile, reduceMotion: reduceMotion),
        );
        await _hover(tester, find.text('Trigger'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();

        final labels = _semanticLabels(tester).join('\n');
        expect(labels, contains('Ana Souza'));
        expect(labels, contains('Leads checkout and billing design.'));
        expect(labels, contains('Reviews'));
        expect(labels, contains('Lisbon, 10:42 local time'));
        // The portrait repeats the name for sighted users only.
        expect(labels, isNot(contains('AS')));
        await tester.pumpAndSettle();
        semantics.dispose();
      });
    }
  });

  group('FortalHoverCard motion', () {
    testWidgets('grows from 96% and travels 4px from the trigger on the '
        'smooth spring, pivoting on the near corner', (tester) async {
      await tester.pumpRemixApp(_card());
      await _hover(tester, find.text('Trigger'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      Transform scale() => tester.widget<Transform>(
        find
            .ancestor(of: find.text(_body), matching: find.byType(Transform))
            .first,
      );
      double offset() => tester
          .widget<Transform>(
            find
                .ancestor(
                  of: find.text(_body),
                  matching: find.byType(Transform),
                )
                .at(1),
          )
          .transform
          .getTranslation()
          .y;
      double opacity() => tester
          .widget<Opacity>(
            find
                .ancestor(of: find.text(_body), matching: find.byType(Opacity))
                .first,
          )
          .opacity;

      expect(scale().transform.entry(0, 0), closeTo(0.96, 0.001));
      expect(scale().alignment!.resolve(TextDirection.ltr), Alignment.topLeft);
      expect(offset(), closeTo(-4, 0.01));
      expect(opacity(), 0);

      await tester.pump(const Duration(milliseconds: 100));
      // The smooth spring is 52% of the way after 100ms.
      expect(scale().transform.entry(0, 0), closeTo(0.96 + 0.04 * 0.52, 0.002));
      expect(offset(), closeTo(-4 * 0.48, 0.1));
      await tester.pump(const Duration(milliseconds: 60));
      expect(opacity(), 1);

      await tester.pumpAndSettle();
      expect(scale().transform.entry(0, 0), 1);
      expect(offset(), 0);
    });

    testWidgets('profile rows settle in 35ms apart after 40ms', (tester) async {
      await tester.pumpRemixApp(_card(content: _profile));
      await _open(tester);
      final rows = tester
          .widgetList<FortalAnimatedVisual>(
            find.descendant(
              of: find.byType(FortalHoverCardProfile),
              matching: find.byType(FortalAnimatedVisual),
            ),
          )
          .toList();

      expect(rows, hasLength(4));
      expect(
        [for (final row in rows) row.timing.opacity.delay.inMilliseconds],
        [40, 75, 110, 145],
      );
      expect(
        rows.first.initial,
        const FortalVisual(opacity: 0, offset: Offset(0, 4)),
      );
      expect(
        rows.first.timing.opacity,
        FortalTiming.enter.delayed(const Duration(milliseconds: 40)),
      );
    });

    testWidgets('under reduced motion the card does not move', (tester) async {
      await tester.pumpRemixApp(_card(reduceMotion: true));
      await _hover(tester, find.text('Trigger'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(
        find.ancestor(of: find.text(_body), matching: find.byType(Transform)),
        findsNothing,
      );
      await tester.pumpAndSettle();
    });
  });

  group('FortalHoverCard high contrast', () {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the frame and the stats rule to '
          '3:1 and muted text to 4.5:1 in ${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final panel = colors.colorPanelSolid;
        TestGesture? pointer;
        Future<void> open({required bool highContrast}) async {
          await pointer?.removePointer();
          await tester.pumpRemixApp(const SizedBox());
          await tester.pumpRemixApp(
            _card(content: _profile),
            accent: .orla,
            mode: mode,
            highContrast: highContrast,
          );
          pointer = await _open(tester);
        }

        Color frame() =>
            (_decoration(tester, 'Ana Souza').border! as Border).top.color;
        Color text(String value) => tester
            .renderObject<RenderParagraph>(find.text(value))
            .text
            .style!
            .color!;

        await open(highContrast: false);
        expect(contrastRatio(frame(), colors.colorBackground), lessThan(3));

        await open(highContrast: true);
        expect(
          contrastRatio(frame(), colors.colorBackground),
          greaterThanOrEqualTo(3),
        );
        for (final value in [
          'Ana Souza',
          'Product designer, Payments',
          'Leads checkout and billing design.',
          '148',
          'Reviews',
          'Lisbon, 10:42 local time',
          'AS',
        ]) {
          expect(
            contrastRatio(text(value), panel),
            greaterThanOrEqualTo(4.5),
            reason: value,
          );
        }
        final rule = tester.widget<Container>(
          find
              .ancestor(of: find.text('148'), matching: find.byType(Container))
              .first,
        );
        expect(
          contrastRatio(
            ((rule.decoration! as BoxDecoration).border! as Border).top.color,
            panel,
          ),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}
