import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';

import '../../helpers/contrast.dart';

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('$mode: the rule is gray 7, gray 10 under high contrast', (
      tester,
    ) async {
      Future<(Color, Color, Color)> read({required bool high}) async {
        late (Color, Color, Color) result;
        await tester.pumpWidget(
          FortalTheme(
            mode: dark ? .dark : .light,
            highContrast: high,
            child: Builder(
              builder: (context) {
                final spec = fortalDividerStyle().build(context).spec;
                result = (
                  (spec.container.spec.decoration! as BoxDecoration).color!,
                  FortalTokens.gray7.resolve(context),
                  FortalTokens.colorBackground.resolve(context),
                );
                return const SizedBox();
              },
            ),
          ),
        );
        return result;
      }

      final (rule, gray7, page) = await read(high: false);
      final (lifted, _, _) = await read(high: true);
      expect(rule, gray7);
      expect(contrastRatio(rule, page), lessThan(3));
      expect(contrastRatio(lifted, page), greaterThanOrEqualTo(3));
    });
  }
}
