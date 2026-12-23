import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix_ui_fonts/remix_ui_fonts.dart';

import '../../helpers/pixels.dart';
import '../../helpers/test_helpers.dart';

// Trails set in the bundled Inter, where a glyph can be narrower than the
// "…" mark. The other breadcrumb tests measure the square test font.
void main() {
  setUpAll(() async {
    final loader = FontLoader(RemixFonts.inter);
    for (final weight in ['Regular', 'Medium']) {
      loader.addFont(
        rootBundle.load(
          'packages/remix_ui_fonts/lib/fonts/inter/Inter-$weight.ttf',
        ),
      );
    }
    await loader.load();
  });

  testWidgets('a collapsed step short enough to fit the mark paints no label '
      'over it', (tester) async {
    final boundary = GlobalKey();
    Future<Pixels> capture(String second) async {
      await tester.pumpRemixApp(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: RepaintBoundary(
            key: boundary,
            child: SizedBox(
              width: 140,
              child: FortalBreadcrumbs(
                size: .size3,
                items: [
                  FortalBreadcrumbItem('Studio', onPressed: () {}),
                  FortalBreadcrumbItem(second),
                  const FortalBreadcrumbItem('Mar Aberto, a print'),
                ],
              ),
            ),
          ),
        ),
      );
      final mark = tester.getRect(find.text('…'));
      for (final label in ['Studio', second]) {
        expect(
          mark.contains(
            tester.getCenter(find.text(label, skipOffstage: false)),
          ),
          isTrue,
          reason: '$label collapses under the mark.',
        );
      }

      return capturePixels(tester, boundary);
    }

    // A long second step is cut to nothing at the mark's width, so its
    // trail shows the mark alone.
    final long = await capture('Collection');
    final short = await capture('B');
    final size = tester.getSize(find.byKey(boundary)) * pixelScale.toDouble();

    expect([
      for (var y = 0; y < size.height; y++)
        for (var x = 0; x < size.width; x++)
          if (short.at(x, y) != long.at(x, y)) (x, y),
    ], isEmpty);
  });

  testWidgets('a trail of steps narrower than the mark reports a minimum '
      'width within its maximum', (tester) async {
    debugCheckIntrinsicSizes = true;
    try {
      await tester.pumpRemixApp(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: IntrinsicWidth(
            child: FortalBreadcrumbs(
              size: .size3,
              items: [FortalBreadcrumbItem('i'), FortalBreadcrumbItem('j')],
            ),
          ),
        ),
      );
    } finally {
      debugCheckIntrinsicSizes = false;
    }

    expect(tester.takeException(), isNull);
    final trail = tester.renderObject<RenderBox>(
      find.descendant(
        of: find.byType(FortalBreadcrumbs),
        matching: find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == '_Trail',
        ),
      ),
    );
    final widest = trail.getMaxIntrinsicWidth(double.infinity);
    expect(trail.getMinIntrinsicWidth(double.infinity), widest);
    expect(tester.getSize(find.byType(FortalBreadcrumbs)).width, widest);
  });
}
