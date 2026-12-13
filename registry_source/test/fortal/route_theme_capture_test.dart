import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';

/// A [FortalTheme] inside `home`, below the root navigator the routes are
/// pushed on.
Widget _app(void Function(BuildContext context) open) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: FortalTheme(
    child: Center(
      child: Builder(
        builder: (context) =>
            FortalButton(label: 'Open', onPressed: () => open(context)),
      ),
    ),
  ),
);

void main() {
  final routes = <String, void Function(BuildContext context)>{
    'dialog': (context) => showFortalDialog<void>(
      context: context,
      barrierLabel: 'Dismiss',
      builder: (_) => const FortalDialog(title: 'Title'),
    ),
    'alert dialog': (context) => showFortalAlertDialog<void>(
      context: context,
      semanticLabel: 'Delete project confirmation',
      builder: (_) => const FortalDialog(title: 'Delete project?'),
    ),
    'bottom sheet': (context) => showFortalBottomSheet<void>(
      context: context,
      barrierLabel: 'Dismiss',
      builder: (_) =>
          const FortalBottomSheet(semanticLabel: 'Sheet', child: Text('Sheet')),
    ),
    'drawer': (context) => showFortalDrawer<void>(
      context: context,
      barrierLabel: 'Dismiss',
      builder: (_) => FortalDrawer(
        title: 'Drawer',
        onClose: () {},
        closeLabel: 'Close',
        child: const Text('Body'),
      ),
    ),
  };

  for (final MapEntry(key: name, value: open) in routes.entries) {
    testWidgets('the $name opens with the theme below the navigator', (
      tester,
    ) async {
      await tester.pumpWidget(_app(open));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final content = switch (name) {
        'bottom sheet' => find.text('Sheet'),
        'drawer' => find.text('Body'),
        _ => find.byType(FortalDialog),
      };
      expect(content, findsOneWidget);
      // The route resolves the caller's theme, not a default.
      expect(FortalTheme.maybeOf(tester.element(content)), isNotNull);
    });
  }
}
