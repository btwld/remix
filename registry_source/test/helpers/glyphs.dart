import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The glyph boxes [text] paints, in global coordinates, one per line run.
///
/// A [RenderParagraph] clamps its own size to its constraints, so its rect
/// stays inside a fixed box even while its glyphs overflow or wrap out of it.
List<Rect> glyphBoxes(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final origin = paragraph.localToGlobal(Offset.zero);
  return [
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: paragraph.text.toPlainText().length,
      ),
    ))
      box.toRect().shift(origin),
  ];
}

/// The union of [glyphBoxes].
Rect glyphRect(WidgetTester tester, Finder text) =>
    glyphBoxes(tester, text).reduce((a, b) => a.expandToInclude(b));

/// Whether every corner of [rect] lies inside the circle inscribed in
/// [square].
bool insideCircle(Rect rect, Rect square) {
  final radius = square.shortestSide / 2;
  return [
    rect.topLeft,
    rect.topRight,
    rect.bottomLeft,
    rect.bottomRight,
  ].every((corner) => (corner - square.center).distance <= radius + 1e-6);
}

/// The size [text] paints a font of [at] logical pixels at, after its text
/// scaler.
double paintedFontSize(WidgetTester tester, String text, {required double at}) {
  return tester
      .renderObject<RenderParagraph>(find.text(text))
      .textScaler
      .scale(at);
}
