import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mix/mix.dart';
import 'package:remix_catalog/remix_catalog.dart';
import 'package:remix_catalog/src/domain/models/resolved_props.dart';

enum _Tone { solid, quiet }

final _stories = [
  CatalogStory(
    id: 'box',
    name: 'Box',
    build: (context, knobs) {
      final tone = knobs.choice('tone', _Tone.values);

      return Box(
        style: BoxStyler()
            .height(36)
            .padding(.horizontal(14))
            .borderRadius(.circular(6))
            .color(
              tone == .solid
                  ? const Color(0xFFFAFAFA)
                  : const Color(0x66000000),
            ),
        child: const Text('Save'),
      );
    },
  ),
  CatalogStory(id: 'plain', name: 'Plain', build: (_, _) => const Text('Hi')),
];

Future<void> _pump(WidgetTester tester, String at) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CatalogApp(stories: _stories, initialLocation: at));
  await tester.pumpAndSettle();
}

void main() {
  group('resolvedProps', () {
    test('reads a box as a designer would', () {
      const spec = StyleSpec(
        spec: FlexBoxSpec(
          box: StyleSpec(
            spec: BoxSpec(
              padding: EdgeInsets.symmetric(horizontal: 14),
              constraints: BoxConstraints(minHeight: 36),
              decoration: BoxDecoration(
                color: Color(0xFFFAFAFA),
                borderRadius: BorderRadius.all(Radius.circular(6)),
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0x00000000)),
                ),
              ),
            ),
          ),
          flex: StyleSpec(spec: FlexSpec(direction: Axis.horizontal)),
        ),
      );

      expect(resolvedProps(spec.spec).map((p) => '$p'), [
        'padding.horizontal: 14',
        'minHeight: 36',
        'backgroundColor: #FAFAFA',
        'borderRadius: 6',
      ]);
    });

    test('formats text, translucent colors and uneven insets', () {
      const spec = TextSpec(
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w500,
          color: Color(0x6618181B),
        ),
      );

      expect(resolvedProps(spec).map((p) => '$p'), [
        'textStyle: Inter 12/16',
        'fontWeight: 500',
        'color: #18181B 40%',
      ]);
      expect(
        resolvedProps(
          const BoxSpec(padding: EdgeInsets.fromLTRB(4, 2, 0, 2)),
        ).map((p) => '$p'),
        ['padding.top: 2', 'padding.bottom: 2', 'padding.start: 4'],
      );
    });
  });

  group('groupSpecProps', () {
    test('sorts own values by kind and parts by name', () {
      const props = [
        ResolvedProp('padding.horizontal', '16'),
        ResolvedProp('backgroundColor', '#E5E5E5'),
        ResolvedProp('label.fontWeight', '500'),
        ResolvedProp('borderRadius', '8'),
        ResolvedProp('minHeight', '36'),
        ResolvedProp('icon.size', '16'),
        ResolvedProp('animation.duration', '200ms'),
        ResolvedProp('clipBehavior', '1'),
      ];

      expect(groupSpecProps(props).map((g) => '$g'), [
        'Layout: [padding.horizontal: 16, minHeight: 36]',
        'Border: [borderRadius: 8]',
        'Fill: [backgroundColor: #E5E5E5]',
        'label: [label.fontWeight: 500]',
        'icon: [icon.size: 16]',
        'Other: [clipBehavior: 1]',
      ]);
      expect(props.where(isMotionProp).map((p) => p.path), [
        'animation.duration',
      ]);
    });
  });

  group('inspector', () {
    testWidgets('shows the resolved style of the story by section', (
      tester,
    ) async {
      await _pump(tester, '/box?panel=inspector');

      expect(find.text('LAYOUT'), findsOneWidget);
      expect(find.text('BORDER'), findsOneWidget);
      expect(find.text('FILL'), findsOneWidget);
      expect(find.text('height'), findsOneWidget);
      expect(find.text('36'), findsOneWidget);
      expect(find.text('padding.horizontal'), findsOneWidget);
      expect(find.text('#FAFAFA'), findsOneWidget);
      expect(find.text('PARAMETERS'), findsNothing);
    });

    testWidgets('follows the knobs', (tester) async {
      await _pump(tester, '/box?tone=quiet&panel=inspector');

      expect(find.text('#000000 40%'), findsOneWidget);
    });

    testWidgets('opens from the tab bar and keeps the tab across stories', (
      tester,
    ) async {
      await _pump(tester, '/box');
      expect(find.text('PARAMETERS'), findsOneWidget);

      await tester.tap(find.text('Inspector'));
      await tester.pumpAndSettle();
      expect(find.text('LAYOUT'), findsOneWidget);
      expect(find.text('PARAMETERS'), findsNothing);

      await tester.tap(find.text('Plain'));
      await tester.pumpAndSettle();
      expect(find.text('No Mix style on the canvas.'), findsOneWidget);
    });

    testWidgets('Motion says so when there are no durations', (tester) async {
      await _pump(tester, '/box?panel=motion');

      expect(find.text('No motion values on this component.'), findsOneWidget);
    });

    testWidgets('a narrow panel never overflows', (tester) async {
      await _pump(tester, '/box?panel=inspector');

      expect(tester.takeException(), isNull);
    });
  });
}
