// Flutter's Chrome widget-test runner stalls loading the bundled font.
@TestOn('vm')
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_fonts/remix_ui_fonts.dart';

import '../../helpers/glyphs.dart';
import '../../helpers/test_helpers.dart';

void main() {
  // Initials are sized for Fortal's Inter; the test font's square glyphs
  // would not fit three of them in a 24px circle at any scale.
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

  Future<({Rect circle, Rect label})> pump(
    WidgetTester tester,
    FortalAvatar avatar, {
    required double scale,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpRemixApp(avatar);
    expect(tester.takeException(), isNull);
    return (
      circle: tester.getRect(find.byType(FortalAvatar)),
      label: glyphRect(tester, find.text(avatar.label!)),
    );
  }

  for (final size in FortalAvatarSize.values) {
    for (final label in ['R', 'RF', 'RFK']) {
      testWidgets('${size.name} keeps "$label" inside its circle at 200% '
          'text, where it sits at 100%', (tester) async {
        final avatar = FortalAvatar(
          label: label,
          size: size,
          fallbackLength: label.length,
        );
        final regular = await pump(tester, avatar, scale: 1);
        final large = await pump(tester, avatar, scale: 2);

        expect(paragraphFont(tester, label), RemixFonts.inter);
        expect(insideCircle(regular.label, regular.circle), isTrue);
        expect(large.circle, regular.circle);
        expect(
          insideCircle(large.label, large.circle),
          isTrue,
          reason: '${large.label} must sit inside ${large.circle}',
        );
        expect(large.label, regular.label);
      });
    }
  }

  testWidgets('200% text scales a badge and a custom child, not the initials', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpRemixApp(
      const Column(
        children: [
          FortalAvatar(
            size: .size8,
            label: 'RF',
            badge: FortalBadge(label: '3'),
          ),
          FortalAvatar(size: .size8, child: Text('me')),
        ],
      ),
    );

    expect(paintedFontSize(tester, 'RF', at: 10), 10);
    expect(paintedFontSize(tester, '3', at: 10), 20);
    expect(paintedFontSize(tester, 'me', at: 10), 20);
  });

  testWidgets('three initials stay on one line when a caller enlarges them', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      FortalAvatar(
        label: 'RFK',
        size: .size1,
        fallbackLength: 3,
        style: AvatarStyler().label(TextStyler().fontSize(16)),
      ),
    );

    final lines = glyphBoxes(tester, find.text('RFK')).map((box) => box.top);
    expect(lines.toSet(), hasLength(1));
  });
}

String? paragraphFont(WidgetTester tester, String label) => tester
    .renderObject<RenderParagraph>(find.text(label))
    .text
    .style
    ?.fontFamily;
