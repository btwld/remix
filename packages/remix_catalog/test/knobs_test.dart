import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix_catalog/remix_catalog.dart';
import 'package:remix_catalog/src/domain/models/knobs.dart';
import 'package:remix_catalog/src/ui/core/shell_controls.dart';

enum Variant { primary, secondary, destructive }

enum ButtonSize { small, medium, large }

final _button = CatalogStory(
  id: 'button',
  name: 'Button',
  build: (context, knobs) {
    final label = knobs.text('label');
    final variant = knobs.choice('variant', Variant.values);
    final size = knobs.choice(
      'size',
      ButtonSize.values,
      initial: ButtonSize.medium,
    );
    final loading = knobs.toggle('loading');
    final width = knobs.number('width', initial: 120, min: 80, max: 200);

    return Text(
      '$label ${variant.name} ${size.name} '
      '${loading ? 'loading' : 'idle'} ${width.toInt()}',
    );
  },
);

final _chip = CatalogStory(
  id: 'chip',
  name: 'Chip',
  build: (context, knobs) => Text('chip ${knobs.toggle('selected')}'),
);

Future<void> _pumpCatalog(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CatalogApp(stories: [_button, _chip]));
  await tester.pumpAndSettle();
}

Finder _inKnob(String name, String text) => find.descendant(
  of: find.byKey(ValueKey('knob:$name')),
  matching: find.text(text),
);

void main() {
  group('Knobs API', () {
    test('sentence case labels', () {
      expect(sentenceCase('label'), 'Label');
      expect(sentenceCase('isLoading'), 'Is loading');
      expect(sentenceCase('max_lines'), 'Max lines');
    });

    test('initial values and declared knobs', () {
      final knobs = KnobRecorder(const {});

      expect(knobs.text('label'), 'Label');
      expect(knobs.choice('variant', Variant.values), Variant.primary);
      expect(knobs.toggle('loading'), isFalse);
      expect(knobs.number('gap', initial: 8, max: 32), 8);
      expect(knobs.definitions.map((d) => d.name), [
        'label',
        'variant',
        'loading',
        'gap',
      ]);
    });

    test('values come from the query', () {
      final knobs = KnobRecorder(const {'variant': 'destructive', 'gap': '12'});

      expect(knobs.choice('variant', Variant.values), Variant.destructive);
      expect(knobs.number('gap', max: 32), 12);
    });

    test('a value that no longer fits falls back to initial', () {
      final knobs = KnobRecorder(const {'variant': 'destructive'});

      expect(
        knobs.choice('variant', [Variant.primary, Variant.secondary]),
        Variant.primary,
      );
    });

    test('the initial value stays out of the query', () {
      const toggle = ToggleKnob('loading', false);

      expect(toggle.queryValue(false), isNull);
      expect(toggle.queryValue(true), 'true');
    });

    test('URL encoding round-trips', () {
      final choice = ChoiceKnob<Variant>(
        'variant',
        Variant.values,
        Variant.primary,
        (v) => v.name,
      );
      expect(
        choice.decode(choice.encode(Variant.destructive)),
        Variant.destructive,
      );
      expect(choice.decode('nope'), isNull);
      expect(const ToggleKnob('x', false).decode('true'), isTrue);
      expect(const NumberKnob('w', 10, 0, 50).decode('99'), 50);
      expect(const NumberKnob('w', 10, 0, 50).encode(12), '12');
    });

    test('bad arguments are rejected', () {
      final recorder = KnobRecorder(const {});

      expect(() => recorder.choice('x', <Variant>[]), throwsArgumentError);
      expect(
        () =>
            recorder.choice('x', [Variant.primary], initial: Variant.secondary),
        throwsArgumentError,
      );
      expect(() => recorder.number('x', initial: 200), throwsArgumentError);
    });
  });

  group('Knobs panel', () {
    testWidgets('shows a control per knob with initial values', (tester) async {
      await _pumpCatalog(tester);

      expect(find.text('Label primary medium idle 120'), findsOneWidget);
      for (final label in ['Label', 'Variant', 'Size', 'Loading', 'Width']) {
        expect(
          find.byKey(ValueKey('knob:${label.toLowerCase()}')),
          findsOneWidget,
        );
      }
    });

    testWidgets('changing knobs rebuilds the story', (tester) async {
      await _pumpCatalog(tester);

      await tester.tap(_inKnob('variant', 'destructive'));
      await tester.tap(_inKnob('size', 'large'));
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('knob:loading')),
          matching: find.byType(ShellSwitch),
        ),
      );
      // The dial's middle is halfway between 80 and 200.
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('knob:width')),
          matching: find.byType(ShellDial),
        ),
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('knob:label')),
          matching: find.byType(EditableText),
        ),
        'Save',
      );
      await tester.pumpAndSettle();

      expect(find.text('Save destructive large loading 140'), findsOneWidget);
    });

    testWidgets('values survive switching stories', (tester) async {
      await _pumpCatalog(tester);

      await tester.tap(_inKnob('variant', 'secondary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chip'));
      await tester.pumpAndSettle();

      expect(find.text('chip false'), findsOneWidget);
      expect(find.byKey(const ValueKey('knob:variant')), findsNothing);

      await tester.tap(find.text('Button'));
      await tester.pumpAndSettle();

      expect(find.text('Label secondary medium idle 120'), findsOneWidget);
    });

    testWidgets('the panel lists the knobs in the first frame', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(CatalogApp(stories: [_button]));

      expect(find.byKey(const ValueKey('knob:variant')), findsOneWidget);
    });

    testWidgets('a story that reads canvas-only context explains the empty '
        'panel', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final story = CatalogStory(
        id: 'themed',
        name: 'Themed',
        build: (context, knobs) =>
            Text('${_CanvasOnly.of(context)} ${knobs.toggle('on')}'),
      );
      await tester.pumpWidget(
        CatalogApp(
          stories: [story],
          themeBuilder: (context, brightness, child) =>
              _CanvasOnly(child: child),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('canvas false'), findsOneWidget);
      expect(find.textContaining('Could not list the knobs'), findsOneWidget);
    });
  });
}

class _CanvasOnly extends InheritedWidget {
  const _CanvasOnly({required super.child});

  static String of(BuildContext context) {
    final found = context.dependOnInheritedWidgetOfExactType<_CanvasOnly>();
    if (found == null) throw StateError('No _CanvasOnly above this context.');

    return 'canvas';
  }

  @override
  bool updateShouldNotify(_CanvasOnly oldWidget) => false;
}
