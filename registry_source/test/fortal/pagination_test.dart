import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

class _Host extends StatefulWidget {
  const _Host({this.initial = 1, this.pageCount = 12});

  final int initial;
  final int pageCount;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int page = widget.initial;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 400,
    child: FortalPagination(
      page: page,
      pageCount: widget.pageCount,
      onPageChanged: (next) => setState(() => page = next),
    ),
  );
}

List<String> _numbers(WidgetTester tester) => [
  for (final button in tester.widgetList<RemixButton>(find.byType(RemixButton)))
    button.label,
];

Finder _page(int number) => find.widgetWithText(RemixButton, '$number').first;

Rect _mark(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(FortalPagination),
        matching: find.byType(DecoratedBox),
      )
      .first,
);

void main() {
  group('FortalPagination window', () {
    testWidgets('shows five pages centered on the current one', (tester) async {
      await tester.pumpRemixApp(const _Host(initial: 6));
      expect(_numbers(tester), ['4', '5', '6', '7', '8']);

      await tester.pumpRemixApp(const _Host(initial: 1, pageCount: 3));
      expect(_numbers(tester), ['1', '2', '3']);
    });

    testWidgets('clamps the window at the ends', (tester) async {
      await tester.pumpRemixApp(const _Host(initial: 12));
      expect(_numbers(tester), ['8', '9', '10', '11', '12']);
      final next = tester.widget<RemixIconButton>(
        find.byType(RemixIconButton).last,
      );
      expect(next.onPressed, isNull);
    });

    testWidgets('steps and pages change the page', (tester) async {
      await tester.pumpRemixApp(const _Host());
      expect(
        tester
            .widget<RemixIconButton>(find.byType(RemixIconButton).first)
            .onPressed,
        isNull,
      );

      await tester.tap(find.byType(RemixIconButton).last);
      await tester.pumpAndSettle();
      await tester.tap(_page(5));
      await tester.pumpAndSettle();
      expect(_numbers(tester), ['3', '4', '5', '6', '7']);
    });

    testWidgets('names every control', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(const _Host(initial: 3));

      expect(find.bySemanticsLabel('Page 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Previous page'), findsOneWidget);
      expect(find.bySemanticsLabel('Next page'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('FortalPagination motion', () {
    testWidgets('only the current page reads as current', (tester) async {
      final semantics = tester.ensureSemantics();
      String? hint(int page) =>
          tester.getSemantics(find.bySemanticsLabel('Page $page')).hint;
      await tester.pumpRemixApp(
        FortalPagination(page: 3, pageCount: 12, onPageChanged: (_) {}),
      );
      expect(hint(3), 'Current page');
      expect([1, 2, 4, 5].map(hint), everyElement(isEmpty));

      await tester.pumpRemixApp(
        FortalPagination(
          page: 4,
          pageCount: 12,
          onPageChanged: (_) {},
          currentPageSemanticHint: 'Showing',
        ),
      );
      await tester.pumpAndSettle();
      expect(hint(4), 'Showing');
      expect(hint(3), isEmpty);
      semantics.dispose();
    });

    testWidgets('the mark and current hint agree when the range shrinks '
        'and grows without changing the controlled page', (tester) async {
      final changes = <int>[];
      for (final (count, current) in [(12, 8), (3, 3), (0, 0), (12, 8)]) {
        await tester.pumpRemixApp(
          FortalPagination(
            page: 8,
            pageCount: count,
            onPageChanged: changes.add,
          ),
        );
        await tester.pumpAndSettle();
        if (count == 0) {
          expect(_numbers(tester), isEmpty);
        } else {
          expect(_mark(tester), tester.getRect(_page(current)));
          for (final number in _numbers(tester)) {
            final node = tester.getSemantics(
              find.bySemanticsLabel('Page $number'),
            );
            expect(node.hint, number == '$current' ? 'Current page' : '');
          }
        }
      }
      expect(changes, isEmpty);
    });

    testWidgets('the mark springs to the current page', (tester) async {
      await tester.pumpRemixApp(const _Host(initial: 2));
      final from = _mark(tester);
      expect(from, tester.getRect(_page(2)));

      await tester.tap(_page(3));
      await tester.pump();
      final target = tester.getRect(_page(3));
      await tester.pump(const Duration(milliseconds: 100));
      final mid = _mark(tester);
      // The morph spring covers 0.521 of the way in 100ms.
      expect(
        (mid.left - from.left) / (target.left - from.left),
        closeTo(0.521, 0.08),
      );
      await tester.pumpAndSettle();
      expect(_mark(tester), tester.getRect(_page(3)));
    });

    testWidgets('a window shift slides the numbers like a belt, fades in new '
        'ones, and keeps them readable from the first frame', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(const _Host(initial: 3));

      await tester.tap(_page(4));
      await tester.pump();
      // The slot each number lays out in, outside its slide.
      Rect slotOf(int page) => tester.getRect(
        find.ancestor(of: _page(page), matching: find.byType(Opacity)).first,
      );
      double opacityOf(int page) => tester
          .widget<Opacity>(
            find
                .ancestor(of: _page(page), matching: find.byType(Opacity))
                .first,
          )
          .opacity;

      expect(_numbers(tester), ['2', '3', '4', '5', '6']);
      // The window moved one slot, ten ninths of a 32px control.
      expect(
        tester.getRect(_page(4)).left - slotOf(4).left,
        closeTo(32 * 10 / 9, 0.5),
      );
      expect(opacityOf(6), 0);
      expect(opacityOf(4), 1);
      expect(find.bySemanticsLabel('Page 6'), findsOneWidget);
      expect(_mark(tester), slotOf(4), reason: 'The mark measures the slot.');

      await tester.pump(const Duration(milliseconds: 100));
      // The smooth spring covers 0.52 of the way in 100ms.
      expect(
        (tester.getRect(_page(4)).left - slotOf(4).left) / (32 * 10 / 9),
        closeTo(1 - 0.521, 0.08),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_page(4)).left, closeTo(slotOf(4).left, 0.01));
      expect(opacityOf(6), 1);
      semantics.dispose();
    });

    testWidgets('under reduced motion nothing slides', (tester) async {
      await tester.pumpRemixApp(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: _Host(initial: 3),
        ),
      );
      await tester.tap(_page(4));
      await tester.pump();
      await tester.pump();

      expect(
        tester.getRect(_page(4)).left,
        tester
            .getRect(
              find.ancestor(of: _page(4), matching: find.byType(Opacity)).first,
            )
            .left,
      );
      expect(_mark(tester), tester.getRect(_page(4)));
    });
  });

  group('FortalPagination look', () {
    testWidgets('32px controls 4px apart with 12px secondary text', (
      tester,
    ) async {
      await tester.pumpRemixApp(const _Host(initial: 3));

      expect(tester.getSize(_page(2)), const Size.square(32));
      expect(
        tester.getSize(find.byType(RemixIconButton).first),
        const Size.square(32),
      );
      final page = await resolveInFortalTheme(
        tester,
        (context) => fortalPaginationPageStyle().build(context),
        accent: .orla,
      );
      final current = await resolveInFortalTheme(
        tester,
        (context) => fortalPaginationPageStyle(current: true).build(context),
        accent: .orla,
      );
      final ink = await resolveInFortalTheme(
        tester,
        (context) => (
          FortalTokens.gray11.resolve(context),
          FortalTokens.gray12.resolve(context),
        ),
        accent: .orla,
      );
      expect(page.spec.label.spec.style?.fontSize, 12);
      expect(page.spec.label.spec.style?.color, ink.$1);
      expect(current.spec.label.spec.style?.color, ink.$2);
    });

    testWidgets('steps press to 0.96 and show at 40% when disabled', (
      tester,
    ) async {
      final pressed = await resolveInFortalTheme(
        tester,
        (context) => fortalPaginationStepStyle().build(context),
        accent: .orla,
        states: {WidgetState.pressed},
      );
      final disabled = await resolveInFortalTheme(
        tester,
        (context) => fortalPaginationStepStyle().build(context),
        accent: .orla,
        states: {WidgetState.disabled},
      );

      expect(
        pressed.spec.container.spec.transform?.storage[0],
        closeTo(0.96, 1e-9),
      );
      expect(
        disabled.widgetModifiers?.whereType<OpacityModifier>().last.opacity,
        0.4,
      );
    });

    testWidgets('keyboard focus rings a page', (tester) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      final focused = await resolveInFortalTheme(
        tester,
        (context) => fortalPaginationPageStyle().build(context),
        accent: .orla,
        states: {WidgetState.focused},
      );
      final focus8 = await resolveInFortalTheme(
        tester,
        FortalTokens.focus8.resolve,
        accent: .orla,
      );
      final ring = focused.spec.containerEffects!;

      expect(ring.outline.color, focus8);
      expect(ring.outline.width, 2);
      expect(ring.outlineOffset, 2);
    });

    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the mark border to 3:1 and keeps '
          'the numbers at 4.5:1 in ${mode.name}', (tester) async {
        Future<Color> markBorder({required bool highContrast}) async {
          await tester.pumpRemixApp(
            const _Host(initial: 3),
            accent: .orla,
            mode: mode,
            highContrast: highContrast,
          );
          final box = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(FortalPagination),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );

          return ((box.decoration as BoxDecoration).border! as Border)
              .top
              .color;
        }

        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        expect(
          contrastRatio(
            await markBorder(highContrast: false),
            colors.colorBackground,
          ),
          lessThan(3),
        );
        expect(
          contrastRatio(
            await markBorder(highContrast: true),
            colors.colorBackground,
          ),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio(colors.gray.scale.step(11), colors.colorBackground),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });
}
