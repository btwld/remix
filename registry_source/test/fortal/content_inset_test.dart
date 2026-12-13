import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';

const _body = Key('body');

Widget _accordion(FortalAccordionSize size, AccordionStyler style) =>
    FortalAccordionGroup<String>(
      controller: RemixAccordionController<String>(),
      initialExpandedValues: const ['a'],
      child: FortalAccordion<String>(
        value: 'a',
        size: size,
        style: style,
        title: 'Title',
        child: const SizedBox(key: _body, height: 20, width: double.infinity),
      ),
    );

Widget _disclosure(FortalDisclosureSize size, DisclosureStyler style) =>
    FortalDisclosure(
      size: size,
      style: style,
      defaultExpanded: true,
      trigger: const Text('Title'),
      content: const SizedBox(key: _body, height: 20, width: double.infinity),
    );

/// Gaps between the item's edges and its panel, as (start, end, bottom).
Future<(double, double, double)> _gaps(
  WidgetTester tester,
  TextDirection direction,
  Widget item,
  Type itemType,
) async {
  await tester.pumpRemixApp(
    Directionality(
      textDirection: direction,
      child: SizedBox(width: 400, child: item),
    ),
  );
  await tester.pumpAndSettle();
  final outer = tester.getRect(find.byType(itemType));
  final body = tester.getRect(find.byKey(_body));
  final left = body.left - outer.left;
  final right = outer.right - body.right;
  final ltr = direction == TextDirection.ltr;

  return (ltr ? left : right, ltr ? right : left, outer.bottom - body.bottom);
}

// The panel keeps clear of the trailing edge only, so in right-to-left text
// the inset moves to the left with the chevron.
void main() {
  for (final direction in TextDirection.values) {
    group('${direction.name} panel inset', () {
      for (final (size, end) in const [
        (FortalAccordionSize.size1, 16.0),
        (FortalAccordionSize.size2, 24.0),
        (FortalAccordionSize.size3, 40.0),
      ]) {
        testWidgets('accordion ${size.name} insets the end by $end', (
          tester,
        ) async {
          final gaps = await _gaps(
            tester,
            direction,
            _accordion(size, AccordionStyler()),
            FortalAccordion<String>,
          );

          expect((gaps.$1, gaps.$2), (0, end));
        });
      }

      for (final (size, end) in const [
        (FortalDisclosureSize.size1, 16.0),
        (FortalDisclosureSize.size2, 24.0),
        (FortalDisclosureSize.size3, 40.0),
      ]) {
        testWidgets('disclosure ${size.name} insets the end by $end', (
          tester,
        ) async {
          final gaps = await _gaps(
            tester,
            direction,
            _disclosure(size, DisclosureStyler()),
            FortalDisclosure,
          );

          expect((gaps.$1, gaps.$2), (0, end));
        });
      }

      testWidgets('a caller padding replaces the bottom inset and keeps the '
          'end inset', (tester) async {
        final accordion = await _gaps(
          tester,
          direction,
          _accordion(
            .size2,
            AccordionStyler().content(BoxStyler().padding(.all(8))),
          ),
          FortalAccordion<String>,
        );
        final disclosure = await _gaps(
          tester,
          direction,
          _disclosure(
            .size2,
            DisclosureStyler().content(BoxStyler().padding(.all(8))),
          ),
          FortalDisclosure,
        );

        expect(accordion, (8, 32, 9));
        expect(disclosure, (8, 32, 9));
      });

      testWidgets('a caller margin adds to both insets', (tester) async {
        final accordion = await _gaps(
          tester,
          direction,
          _accordion(
            .size2,
            AccordionStyler().content(BoxStyler().margin(.all(8))),
          ),
          FortalAccordion<String>,
        );
        final disclosure = await _gaps(
          tester,
          direction,
          _disclosure(
            .size2,
            DisclosureStyler().content(BoxStyler().margin(.only(left: 8))),
          ),
          FortalDisclosure,
        );

        expect(tester.takeException(), isNull);
        expect(accordion, (8, 32, 18 + 8 + 1));
        expect(
          disclosure,
          direction == TextDirection.ltr ? (8, 24, 18 + 1) : (0, 32, 18 + 1),
        );
      });

      testWidgets('an end padding modifier of zero removes the end inset', (
        tester,
      ) async {
        final clear = BoxStyler().wrap(.padding(EdgeInsetsGeometryMix.end(0)));
        final accordion = await _gaps(
          tester,
          direction,
          _accordion(.size2, AccordionStyler().content(clear)),
          FortalAccordion<String>,
        );
        final disclosure = await _gaps(
          tester,
          direction,
          _disclosure(.size2, DisclosureStyler().content(clear)),
          FortalDisclosure,
        );

        expect((accordion.$1, accordion.$2), (0, 0));
        expect((disclosure.$1, disclosure.$2), (0, 0));
      });

      for (final (name, style) in [
        ('sources', fortalAgentSourcesRecipe().disclosureStyle),
        ('steps', fortalAgentStepsRecipe().disclosureStyle),
        ('tool call', fortalAgentToolCallRecipe().disclosureStyle),
      ]) {
        testWidgets('the $name recipe panel runs edge to edge', (tester) async {
          final gaps = await _gaps(
            tester,
            direction,
            RemixDisclosure(
              style: style,
              defaultExpanded: true,
              trigger: const Text('Title'),
              content: const SizedBox(
                key: _body,
                height: 20,
                width: double.infinity,
              ),
            ),
            RemixDisclosure,
          );

          expect((gaps.$1, gaps.$2), (0, 0));
        });
      }
    });
  }
}
