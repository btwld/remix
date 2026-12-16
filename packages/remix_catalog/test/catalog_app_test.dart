import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:remix_catalog/remix_catalog.dart';
import 'package:remix_catalog/src/routing/catalog_router.dart';
import 'package:remix_catalog/src/ui/features/shell/views/catalog_shell.dart';

final _stories = [
  CatalogStory(
    id: 'button',
    name: 'Button',
    build: (_, _) => const Text('A button'),
  ),
  CatalogStory(id: 'chip', name: 'Chip', build: (_, _) => const Text('A chip')),
];

String _location(WidgetTester tester) => GoRouter.of(
  tester.element(find.byType(CatalogShell)),
).routerDelegate.currentConfiguration.uri.toString();

void main() {
  testWidgets('opens the first story at /', (tester) async {
    await tester.pumpWidget(CatalogApp(stories: _stories));
    await tester.pumpAndSettle();

    expect(find.text('A button'), findsOneWidget);
    expect(_location(tester), '/button');
  });

  testWidgets('tapping a story in the tree changes the URL', (tester) async {
    await tester.pumpWidget(CatalogApp(stories: _stories));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chip'));
    await tester.pumpAndSettle();

    expect(find.text('A chip'), findsOneWidget);
    expect(find.text('A button'), findsNothing);
    expect(_location(tester), '/chip');
  });

  testWidgets('a link opens its story and keeps the query', (tester) async {
    await tester.pumpWidget(
      CatalogApp(stories: _stories, initialLocation: '/chip?variant=outline'),
    );
    await tester.pumpAndSettle();

    expect(find.text('A chip'), findsOneWidget);
    expect(_location(tester), '/chip?variant=outline');
  });

  testWidgets('a parent rebuild with a new list keeps the location', (
    tester,
  ) async {
    await tester.pumpWidget(
      CatalogApp(stories: [..._stories], initialLocation: '/chip?x=1'),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(CatalogApp(stories: [..._stories]));
    await tester.pumpAndSettle();

    expect(_location(tester), '/chip?x=1');
  });

  testWidgets('a new theme builder applies without a restart', (tester) async {
    Widget app(String mark) => CatalogApp(
      stories: _stories,
      themeBuilder: (context, brightness, child) =>
          Column(children: [Text(mark), child]),
    );
    await tester.pumpWidget(app('first theme'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(app('second theme'));
    await tester.pumpAndSettle();

    expect(find.text('second theme'), findsOneWidget);
  });

  testWidgets('an unknown id shows a message', (tester) async {
    await tester.pumpWidget(
      CatalogApp(stories: _stories, initialLocation: '/nope'),
    );
    await tester.pumpAndSettle();

    expect(find.text('No story with id "nope".'), findsOneWidget);
  });

  test('duplicate ids are rejected', () {
    expect(
      () => buildCatalogRouter([_stories.first, _stories.first]),
      throwsArgumentError,
    );
  });
}
