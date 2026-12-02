import 'package:demo/main.dart';
import 'package:demo/main.directories.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  final routes = WidgetbookRoot(children: directories).leaves
      .whereType<WidgetbookUseCase>()
      .map((useCase) => useCase.path)
      .toList();

  test('generated catalog has executable routes', () {
    expect(routes, isNotEmpty);
    expect(routes.toSet(), hasLength(routes.length));
  });

  for (final path in routes) {
    testWidgets('Widgetbook route $path renders', (tester) async {
      tester.view.devicePixelRatio = 1;
      // Catalog stories intentionally show all enum combinations at once.
      tester.view.physicalSize = const Size(4000, 3000);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        Widgetbook(
          initialRoute: Uri(
            path: '/',
            queryParameters: {'path': path, 'preview': ''},
          ).toString(),
          addons: [FortalThemeAddon()],
          appBuilder: storyHost,
          directories: directories,
        ),
      );
      // Spinner and Skeleton are intentionally continuous animations.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      final state = WidgetbookState.of(
        tester.element(find.byType(MaterialApp)),
      );
      expect(state.useCase?.path, path);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
