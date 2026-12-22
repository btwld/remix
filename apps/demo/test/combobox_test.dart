import 'package:demo/components/combobox.dart';
import 'package:demo/main.dart';
import 'package:demo/main.directories.g.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import 'support/review_fonts.dart';

/// Android 14 scales small text more than large text: at the 200% setting a
/// 14px size grows to 26px while sizes of 100px and up stay as they are.
class _Android14LargestText extends TextScaler {
  const _Android14LargestText();

  @override
  double scale(double fontSize) => switch (fontSize) {
    <= 14 => fontSize * 26 / 14,
    < 100 => 26 + (fontSize - 14) * 74 / 86,
    _ => fontSize,
  };

  @override
  double get textScaleFactor => 2;
}

void main() {
  testWidgets('the catalog shows the whole hint when small text scales more '
      'than large text', (tester) async {
    // Ahem paints every glyph a full em wide, which no field width fits.
    await tester.runAsync(loadReviewFonts);
    tester.view.physicalSize = const Size(4000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: _Android14LargestText()),
          child: FortalTheme(
            child: Builder(builder: buildComboboxCatalogUseCase),
          ),
        ),
      ),
    );
    await tester.pump();

    final hints = find.text('Search cities');
    expect(
      hints,
      findsNWidgets(
        FortalTextFieldSize.values.length *
            FortalTextFieldVariant.values.length,
      ),
    );
    for (final hint in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: hints, matching: find.byType(RichText)),
    )) {
      expect(
        hint.size.width,
        greaterThanOrEqualTo(hint.getMaxIntrinsicWidth(double.infinity)),
        reason: 'the hint must fit on one line',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('typing into the story keeps the editor where it is in the '
      'semantics tree while the suggestions open', (tester) async {
    await tester.pumpWidget(
      Widgetbook(
        initialRoute: Uri(
          path: '/',
          queryParameters: {
            'path': 'components/remixcombobox<object>/combobox-component',
            'preview': '',
          },
        ).toString(),
        addons: [FortalThemeAddon()],
        appBuilder: storyHost,
        directories: directories,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    // On the web the engine moves an element whose node changes parent,
    // which takes DOM focus from the editor and drops the next keystrokes.
    final ancestry = _editorAncestry(tester);
    for (final text in ['s', 'sa', 'san']) {
      await tester.enterText(find.byType(EditableText), text);
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(_editorAncestry(tester), ancestry);
      }
    }
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'san',
    );
    expect(
      find.text('San Francisco, California · United States'),
      findsOneWidget,
    );
  });

  testWidgets('editing an accepted destination clears the selection status', (
    tester,
  ) async {
    final state = WidgetbookState(
      root: WidgetbookRoot(children: const []),
      queryParams: {},
    );
    addTearDown(state.dispose);
    await tester.pumpWidget(
      WidgetbookScope(
        state: state,
        child: const MaterialApp(
          home: FortalTheme(child: Builder(builder: buildComboboxUseCase)),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'san');
    await tester.pumpAndSettle();
    const city = 'San Sebastián, Basque Country · Spain';
    await tester.tap(find.text(city));
    await tester.pumpAndSettle();
    expect(find.text('Selected: $city'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Selected: $city'), findsNothing);
    expect(find.text('Choose a suggested destination.'), findsOneWidget);
  });
}

/// Ids from the editor's semantics node up to the root.
List<int> _editorAncestry(WidgetTester tester) {
  final ids = <int>[];
  for (
    SemanticsNode? node = tester.getSemantics(find.byType(EditableText));
    node != null;
    node = node.parent
  ) {
    ids.add(node.id);
  }
  return ids;
}
