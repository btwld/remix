// Flutter's Chrome widget-test runner stalls loading the bundled font.
@TestOn('vm')
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix_ui_fonts/remix_ui_fonts.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader(RemixFonts.inter);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load(
          'packages/remix_ui_fonts/lib/fonts/inter/Inter-$weight.ttf',
        ),
      );
    }
    await loader.load();
  });

  for (final (viewportWidth, letterSpacing) in [
    (800.0, null),
    (280.0, null),
    (800.0, 1.5),
  ]) {
    testWidgets('the full contrast readout fits at 200% text with '
        '${viewportWidth.toInt()}px of viewport width and '
        '${letterSpacing ?? "default"} letter spacing', (tester) async {
      tester.view
        ..physicalSize = Size(viewportWidth, 800)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.letterSpacingOverrideTestValue = letterSpacing;
      addTearDown(
        tester.platformDispatcher.clearLetterSpacingOverrideTestValue,
      );
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpRemixApp(
        FortalColorPickerPopover(
          value: HSVColor.fromColor(const Color(0xFF2F6BFF)),
          onChanged: (_) {},
        ),
        accent: .orla,
      );
      await tester.tap(find.bySemanticsLabel('Color, #2F6BFF'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.semantics.byLabel('Contrast below 4.50 to 1, passes AA large'),
        findsOne,
      );

      final readout = tester.getRect(find.byType(FortalColorPickerContrast));
      for (final label in ['Aa', '<4.5:1', 'AA large']) {
        final finder = find.text(label);
        final paragraph = tester.renderObject<RenderParagraph>(finder);
        expect(paragraph.text.style!.fontFamily, RemixFonts.inter);
        expect(paragraph.textScaler.scale(12), 24);
        final line = TextPainter(
          text: paragraph.text,
          textDirection: paragraph.textDirection,
          textScaler: paragraph.textScaler,
        )..layout();
        // A RenderParagraph can clip glyphs without raising a layout error.
        // Its box must fit the whole line in the font the picker actually uses.
        expect(
          paragraph.size.width + 0.01,
          greaterThanOrEqualTo(line.width),
          reason: label,
        );
        expect(
          paragraph.size.height,
          greaterThanOrEqualTo(line.height),
          reason: label,
        );
        line.dispose();
        final rect = tester.getRect(finder);
        expect(rect.intersect(readout), rect, reason: label);
      }
      final ratio = tester.getRect(find.text('<4.5:1'));
      final grade = tester.getRect(find.text('AA large'));
      if (viewportWidth == 280 || letterSpacing != null) {
        expect(grade.top, greaterThanOrEqualTo(ratio.bottom));
      } else {
        expect(grade.center.dy, closeTo(ratio.center.dy, 1));
      }
    });
  }
}
