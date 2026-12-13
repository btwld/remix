import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';

import '../helpers/test_helpers.dart';

/// The scrim [showFortalDialog] settles on, composited over the page.
void main() {
  for (final (mode, gray) in [
    (FortalThemeMode.light, 139),
    (FortalThemeMode.dark, 12),
  ]) {
    testWidgets('${mode.name}: the settled scrim reads $gray over the page', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        Builder(
          builder: (context) => FortalButton(
            label: 'Open',
            onPressed: () => showFortalDialog<void>(
              context: context,
              barrierLabel: 'Dismiss',
              builder: (_) => const FortalDialog(title: 'Title'),
            ),
          ),
        ),
        mode: mode,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // The route's own barrier stays clear, so only the scrim tints.
      final barrier = tester.widget<ModalBarrier>(
        find.byType(ModalBarrier).last,
      );
      expect(barrier.color?.a ?? 0, 0);

      final context = tester.element(find.byType(FortalDialog));
      final scrim = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(BackdropFilter),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(scrim.color, const Color(0x75030303));
      expect(
        tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byWidget(scrim),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity,
        1,
      );
      final painted = Color.alphaBlend(
        scrim.color,
        FortalTokens.colorBackground.resolve(context),
      );
      expect((painted.r * 255).round(), gray);
      expect((painted.g * 255).round(), gray);
      expect((painted.b * 255).round(), gray);
    });
  }

  testWidgets('the alert dialog takes the same clear barrier and scrim, and '
      'stays up on a scrim tap', (tester) async {
    await tester.pumpRemixApp(
      Builder(
        builder: (context) => FortalButton(
          label: 'Open',
          onPressed: () => showFortalAlertDialog<void>(
            context: context,
            semanticLabel: 'Delete project confirmation',
            builder: (_) => const FortalDialog(title: 'Delete project?'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final barrier = tester.widget<ModalBarrier>(find.byType(ModalBarrier).last);
    expect(barrier.color?.a ?? 0, 0);
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byType(BackdropFilter),
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      const Color(0x75030303),
    );
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byType(FortalDialog), findsOneWidget);
  });
}
