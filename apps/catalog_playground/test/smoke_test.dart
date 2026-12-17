import 'package:catalog_playground/main.dart';
import 'package:catalog_playground/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<void> _pump(WidgetTester tester, {String? at}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CatalogPlayground(initialLocation: at));
  await tester.pumpAndSettle();
}

String _location(WidgetTester tester) => GoRouter.of(
  tester.element(find.byType(Navigator).first),
).routerDelegate.currentConfiguration.uri.toString();

Finder _inKnob(String name, String text) => find.descendant(
  of: find.byKey(ValueKey('knob:$name')),
  matching: find.text(text),
);

void main() {
  testWidgets('every story opens without errors', (tester) async {
    await _pump(tester);

    for (final story in ['Button', 'Badge', 'Select']) {
      // The sidebar comes first in the tree, before the canvas.
      await tester.tap(find.text(story).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: story);
    }
  });

  testWidgets('button knobs drive VanillaButton and the URL', (tester) async {
    await _pump(tester, at: '/button');

    expect(find.byType(VanillaButton), findsOneWidget);

    await tester.tap(_inKnob('variant', 'destructive'));
    await tester.pumpAndSettle();
    await tester.tap(_inKnob('size', 'large'));
    await tester.pumpAndSettle();

    final button = tester.widget<VanillaButton>(find.byType(VanillaButton));
    expect(button.variant, VanillaButtonVariant.destructive);
    expect(button.size, VanillaButtonSize.large);
    expect(_location(tester), '/button?variant=destructive&size=large');
  });

  testWidgets('the select opens its menu inside the canvas', (tester) async {
    await _pump(tester, at: '/select');

    await tester.tap(find.byType(VanillaSelect<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pear').last);
    await tester.pumpAndSettle();

    expect(find.text('Pear'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Light and Dark switch the Vanilla theme', (tester) async {
    await _pump(tester, at: '/badge?theme=light');

    VanillaThemeMode? mode() =>
        tester.widget<VanillaTheme>(find.byType(VanillaTheme)).mode;
    expect(mode(), VanillaThemeMode.light);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(mode(), VanillaThemeMode.dark);
    expect(_location(tester), '/badge');
  });
}
