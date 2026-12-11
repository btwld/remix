import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';

void main() {
  Future<BuildContext> pump(WidgetTester tester, {bool? highContrast}) async {
    late BuildContext captured;
    await tester.pumpWidget(
      FortalTheme(
        highContrast: highContrast,
        child: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return captured;
  }

  testWidgets('muted ink and the hairline lift with the theme', (tester) async {
    var context = await pump(tester);
    expect(fortalThemeHighContrast(context), isFalse);
    expect(
      fortalMutedInk.resolve(context),
      FortalTokens.gray10.resolve(context),
    );
    expect(
      fortalHairline.resolve(context),
      FortalTokens.gray7.resolve(context),
    );

    context = await pump(tester, highContrast: true);
    expect(fortalThemeHighContrast(context), isTrue);
    expect(
      fortalMutedInk.resolve(context),
      FortalTokens.gray11.resolve(context),
    );
    expect(
      fortalHairline.resolve(context),
      FortalTokens.gray10.resolve(context),
    );
  });

  testWidgets('a forced lift ignores the theme; pairs share one token', (
    tester,
  ) async {
    final context = await pump(tester);
    expect(
      fortalContrastLift(
        FortalTokens.gray8,
        FortalTokens.gray12,
        force: true,
      ).resolve(context),
      FortalTokens.gray12.resolve(context),
    );
    expect(
      fortalContrastLift(FortalTokens.gray10, FortalTokens.gray11),
      same(fortalMutedInk),
    );
  });

  testWidgets('outside a Fortal theme nothing asks for high contrast', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(fortalThemeHighContrast(context), isFalse);
  });
}
