import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart' show NakedAreaSlider, NakedSlider;
import 'package:remix/remix.dart';

final _style = ColorPickerStyler()
    .thumb(BoxStyler().size(20, 20))
    .onPressed(ColorPickerStyler().thumb(BoxStyler().scale(1.5)))
    .animate(
      AnimationConfig.curve(
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      ),
    );

double _scale(WidgetTester tester, Finder control) {
  final thumb = find.descendant(
    of: find.descendant(of: control, matching: find.byType(IgnorePointer)),
    matching: find.byType(Box),
  );

  return tester
          .widget<Box>(thumb.first)
          .styleSpec!
          .spec
          .transform
          ?.getMaxScaleOnAxis() ??
      1.0;
}

void main() {
  for (final (name, control) in [
    ('the area', find.byType(NakedAreaSlider)),
    ('a bar', find.byType(NakedSlider).first),
  ]) {
    testWidgets('$name animates a pressed thumb, and jumps when motion is '
        'reduced', (tester) async {
      for (final reduced in [false, true]) {
        await tester.pumpWidget(
          WidgetsApp(
            key: ValueKey(reduced),
            color: const Color(0xFF000000),
            builder: (context, _) => MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (context) => Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: 200,
                        child: RemixColorPicker(style: _style),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(_scale(tester, control), 1.0);

        final gesture = await tester.startGesture(tester.getCenter(control));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        if (reduced) {
          expect(_scale(tester, control), closeTo(1.5, 1e-9));
        } else {
          expect(_scale(tester, control), inExclusiveRange(1.05, 1.45));
        }
        await tester.pumpAndSettle();
        expect(_scale(tester, control), closeTo(1.5, 1e-9));
        await gesture.up();
        await tester.pumpAndSettle();
      }
    });
  }
}
