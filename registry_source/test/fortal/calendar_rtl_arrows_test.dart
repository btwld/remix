import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/test_helpers.dart';
import 'calendar_polish_test.dart' show fixture;

/// The glyph drawn inside the month button named [label].
IconData? _glyph(WidgetTester t, String label) => t
    .widget<Icon>(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is RemixIconButton && w.semanticLabel == label,
        ),
        matching: find.byType(Icon),
      ),
    )
    .icon;

void main() {
  for (final family in ['calendar', 'range']) {
    for (final (direction, previous, next) in [
      (TextDirection.ltr, RemixIcons.chevronLeft, RemixIcons.chevronRight),
      (TextDirection.rtl, RemixIcons.chevronRight, RemixIcons.chevronLeft),
    ]) {
      testWidgets('$family month arrows point away from the month in '
          '${direction.name}', (t) async {
        await t.pumpRemixApp(fixture(family), textDirection: direction);
        expect(_glyph(t, 'Previous month'), previous);
        expect(_glyph(t, 'Next month'), next);
      });
    }
  }
}
