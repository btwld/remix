import 'dart:math' as math;

import 'package:demo/main.dart';
import 'package:demo/main.directories.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import 'support/review_fonts.dart';

void main() {
  // Ahem paints every glyph a full em wide, so at 200% text it overflows rows
  // that real faces fit.
  setUpAll(loadReviewFonts);

  final routes = WidgetbookRoot(children: directories).leaves
      .whereType<WidgetbookUseCase>()
      .map((useCase) => useCase.path)
      .toList();

  test('generated catalog has executable routes', () {
    expect(routes, isNotEmpty);
    expect(routes.toSet(), hasLength(routes.length));
  });

  for (final path in routes) {
    for (final textScale in [0.85, 1.0, 2.0]) {
      final atScale = textScale == 1
          ? ''
          : ' at ${(textScale * 100).round()}% text';
      testWidgets('Widgetbook route $path renders$atScale', (tester) async {
        tester.view.devicePixelRatio = 1;
        // Catalog stories intentionally show all enum combinations at once.
        tester.view.physicalSize = Size(4000, 3000 * math.max(1, textScale));
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          Widgetbook(
            initialRoute: Uri(
              path: '/',
              queryParameters: {'path': path, 'preview': ''},
            ).toString(),
            addons: [FortalThemeAddon()],
            appBuilder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: storyHost(context, child),
            ),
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
}
