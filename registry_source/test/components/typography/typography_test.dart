import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart';
import 'package:remix/remix.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix_ui_fonts/remix_ui_fonts.dart';

import '../../helpers/contrast.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('metrics', () {
    testWidgets('kbd preserves token font families', (tester) async {
      for (final size in [null, FortalTextSize.size2]) {
        final token = size == null ? FortalTokens.text3 : FortalTokens.text2;
        await _pump(
          tester,
          Builder(
            builder: (context) => MixScope.inherit(
              textStyles: {
                token: token
                    .resolve(context)
                    .copyWith(
                      fontFamily: 'Custom family',
                      fontFamilyFallback: ['Fallback family'],
                    ),
              },
              child: FortalKbd('Key', size: size),
            ),
          ),
          ambient: const TextStyle(fontFamily: 'Unrelated ambient family'),
        );
        final style = _renderedTextStyle(tester, 'Key');
        expect(style.fontFamily, 'Custom family');
        expect(style.fontFamilyFallback, ['Fallback family']);
        expect(style.inherit, isFalse);
        expect(style.fontWeight, FontWeight.w400);
        expect(style.fontSize, closeTo(size == null ? 11.25 : 10.4, 1e-9));
        expect(style.height, 1.7);
      }
    });

    testWidgets('all nine sizes resolve the pinned scale across scaling', (
      tester,
    ) async {
      const fontSizes = [12.0, 13, 15, 17, 20, 22, 28, 34, 40];
      for (final (scaling, factor) in const [
        (FortalScaling.percent90, 0.9),
        (FortalScaling.percent100, 1.0),
        (FortalScaling.percent110, 1.1),
      ]) {
        for (var i = 0; i < FortalTextSize.values.length; i++) {
          final label = '${scaling.name}-$i';
          await _pump(
            tester,
            FortalText(label, size: FortalTextSize.values[i]),
            scaling: scaling,
          );
          expect(
            _text(tester, label).style?.fontSize,
            closeTo(fontSizes[i] * factor, 1e-9),
          );
        }
      }
    });

    testWidgets('heading keeps the pinned line boxes and bold size6 default', (
      tester,
    ) async {
      const fontSizes = [12.0, 13, 15, 17, 20, 22, 28, 34, 40];
      // The heading pins its line-height ratios; the boxes follow the new sizes.
      const lineRatios = [
        16 / 12,
        18 / 14,
        22 / 16,
        24 / 18,
        26 / 20,
        30 / 24,
        36 / 28,
        40 / 36,
        1.0,
      ];
      for (var i = 0; i < FortalTextSize.values.length; i++) {
        final label = 'h$i';
        await _pump(
          tester,
          FortalHeading(label, size: FortalTextSize.values[i]),
        );
        final style = _text(tester, label).style!;
        expect(style.fontSize, closeTo(fontSizes[i], 1e-9));
        expect(
          style.fontSize! * style.height!,
          closeTo(fontSizes[i] * lineRatios[i], 1e-9),
        );
      }

      await _pump(tester, const FortalHeading('default'));
      final style = _text(tester, 'default').style!;
      expect(style.fontSize, 22);
      expect(style.fontWeight, FontWeight.w700);
    });

    testWidgets('code applies nested factors to the text3 token', (
      tester,
    ) async {
      await _pump(
        tester,
        const Column(
          children: [
            FortalCode.soft('unsized'),
            FortalCode.soft('explicit', size: FortalTextSize.size2),
            FortalCode.ghost('ghost', size: FortalTextSize.size2),
          ],
        ),
      );

      final unsized = _text(tester, 'unsized').style!;
      expect(unsized.fontSize, closeTo(15 * 0.95 * 0.95, 1e-9));
      expect(unsized.height, 1.25);
      expect(
        unsized.letterSpacing,
        closeTo(-0.15 - 0.007 * 15 * 0.95 * 0.95, 1e-9),
      );
      expect(unsized.fontFamily, RemixFonts.geistMono);

      final explicit = _text(tester, 'explicit').style!;
      expect(explicit.fontSize, closeTo(13 * 0.95 * 0.95, 1e-9));
      expect(explicit.fontSize! * explicit.height!, closeTo(18.2, 1e-9));

      // Ghost keeps the outer adjustment only.
      expect(_text(tester, 'ghost').style!.fontSize, closeTo(13 * 0.95, 1e-9));
    });

    testWidgets('kbd applies distinct unsized and explicit token factors', (
      tester,
    ) async {
      await _pump(
        tester,
        const Column(
          children: [
            FortalKbd('unsized'),
            FortalKbd('explicit', size: FortalTextSize.size2),
          ],
        ),
      );

      expect(
        _text(tester, 'unsized').style?.fontSize,
        closeTo(15 * 0.75, 1e-9),
      );
      final explicit = _text(tester, 'explicit').style!;
      expect(explicit.fontSize, closeTo(10.4, 1e-9));
      expect(explicit.height, 1.7);
      expect(explicit.wordSpacing, closeTo(-1.04, 1e-9));
      expect(explicit.fontWeight, FontWeight.normal);
    });

    testWidgets('an explicit kbd size scales its letter spacing by 0.8 too', (
      tester,
    ) async {
      // Upstream `--letter-spacing-N` is an em, so it re-resolves against
      // Kbd's own 0.8em rather than the token's own font size.
      for (var i = 0; i < FortalTextSize.values.length; i++) {
        final size = FortalTextSize.values[i];
        final label = 'kbd$i';
        await _pump(tester, FortalKbd(label, size: size));
        final style = _text(tester, label).style!;
        expect(style.fontSize, closeTo(_fontSizes[i] * 0.8, 1e-9));
        expect(style.letterSpacing, closeTo(_letterSpacings[i] * 0.8, 1e-9));
        expect(
          _surface(tester).container.spec.constraints?.minWidth,
          closeTo(1.75 * _fontSizes[i] * 0.8, 1e-9),
          reason: size.name,
        );
      }

      // The unsized path remains anchored to text3, whose letter spacing is
      // zero, instead of inheriting the hostile run's 2px spacing.
      await _pump(tester, const FortalKbd('unsized'));
      expect(
        _text(tester, 'unsized').style?.letterSpacing,
        closeTo(-0.15, 1e-9),
      );
    });

    testWidgets('code letter spacing adds the pinned -0.007em to the token', (
      tester,
    ) async {
      for (var i = 0; i < FortalTextSize.values.length; i++) {
        final size = FortalTextSize.values[i];
        final label = 'code$i';
        await _pump(tester, FortalCode.soft(label, size: size));
        final style = _text(tester, label).style!;
        final fontSize = _fontSizes[i] * 0.95 * 0.95;
        expect(style.fontSize, closeTo(fontSize, 1e-9));
        expect(
          style.letterSpacing,
          closeTo(_letterSpacings[i] - 0.007 * fontSize, 1e-9),
          reason: size.name,
        );
      }
    });

    testWidgets('weights map to the shared Fortal tokens', (tester) async {
      const weights = {
        FortalTextWeight.light: FontWeight.w300,
        FortalTextWeight.regular: FontWeight.w400,
        FortalTextWeight.medium: FontWeight.w500,
        FortalTextWeight.bold: FontWeight.w700,
      };
      // Text, Heading, Code, and Link all read the same four weight tokens;
      // Kbd deliberately pins regular regardless of the ambient style.
      final builders = <String, Widget Function(String, FortalTextWeight)>{
        'text': (label, weight) => FortalText(label, weight: weight),
        'heading': (label, weight) => FortalHeading(label, weight: weight),
        'code': (label, weight) => FortalCode.soft(label, weight: weight),
        'link': (label, weight) =>
            FortalLink(label, weight: weight, onPressed: _noop),
      };

      for (final builder in builders.entries) {
        for (final entry in weights.entries) {
          final label = '${builder.key}-${entry.key.name}';
          await _pump(tester, builder.value(label, entry.key));
          expect(
            _text(tester, label).style?.fontWeight,
            entry.value,
            reason: label,
          );
        }
      }
    });
  });

  // CSS splits a line's leading evenly above and below the glyphs, so a
  // heading, code run or key sits on the same rows as body text of its size.
  // Line boxes land on whole pixels, which moves up to half a pixel to one
  // side; splitting by font metrics instead is 2px or more off centre.
  group('even leading', () {
    final cases = <String, Widget Function(String, FortalTextSize)>{
      'heading': (label, size) => FortalHeading(label, size: size),
      'code': (label, size) => FortalCode(label, size: size),
      'kbd': (label, size) => FortalKbd(label, size: size),
    };
    for (final MapEntry(key: name, value: build) in cases.entries) {
      testWidgets('$name glyphs sit centred in the line at every size', (
        tester,
      ) async {
        await _pump(
          tester,
          Column(
            children: [
              for (final size in FortalTextSize.values)
                build('$name ${size.name}', size),
            ],
          ),
        );

        for (final size in FortalTextSize.values) {
          final label = '$name ${size.name}';
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label),
          );
          final glyphs = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: label.length),
              )
              .first;

          expect(
            glyphs.top,
            closeTo(paragraph.size.height - glyphs.bottom, 0.5),
            reason: label,
          );
        }
      });
    }
  });

  group('flow', () {
    testWidgets('truncate wins over softWrap and TextAlign passes through', (
      tester,
    ) async {
      await _pump(
        tester,
        const Column(
          children: [
            FortalText('wrap'),
            FortalText('nowrap', softWrap: false),
            FortalText('truncated', truncate: true),
            FortalText('aligned', align: TextAlign.end),
          ],
        ),
      );

      expect(_text(tester, 'wrap').softWrap, isTrue);
      expect(_text(tester, 'nowrap').softWrap, isFalse);
      expect(_text(tester, 'truncated').softWrap, isFalse);
      expect(_text(tester, 'truncated').maxLines, 1);
      expect(_text(tester, 'truncated').overflow, TextOverflow.ellipsis);
      // start/end are only reachable now that Flutter's TextAlign is used.
      expect(_text(tester, 'aligned').textAlign, TextAlign.end);
    });
  });

  group('regressions', () {
    testWidgets(
      'token-default typography isolates every hostile ambient field',
      (tester) async {
        final gray12 = await _resolveToken(tester, FortalTokens.gray12);
        final gray11 = await _resolveToken(tester, FortalTokens.gray11);
        final accentContentAlpha = await _resolveToken(
          tester,
          FortalTokens.accentContentAlpha,
        );
        final samples = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FortalText('body copy'),
            const FortalHeading('section heading'),
            const FortalCode.soft('soft code'),
            const FortalCode.ghost('ghost code'),
            const FortalKbd('command key'),
            const FortalLink('inert link'),
            FortalLink('actionable link', onPressed: _noop),
          ],
        );
        const labels = [
          'body copy',
          'section heading',
          'soft code',
          'ghost code',
          'command key',
          'inert link',
          'actionable link',
        ];

        await _pump(tester, samples, ambient: const TextStyle());
        final baselineSizes = {
          for (final label in labels) label: tester.getSize(find.text(label)),
        };

        await _pump(
          tester,
          samples,
          ambient: const TextStyle(
            color: Colors.green,
            backgroundColor: Colors.yellow,
            fontFamily: 'Hostile family',
            fontSize: 20,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            height: 2,
            letterSpacing: 2,
            wordSpacing: 13,
            decoration: TextDecoration.lineThrough,
            shadows: [Shadow(color: Colors.red, blurRadius: 3)],
          ),
        );

        for (final entry in baselineSizes.entries) {
          expect(
            tester.getSize(find.text(entry.key)),
            entry.value,
            reason: entry.key,
          );
        }

        final expected = <String, (double, Color)>{
          'body copy': (15, gray12),
          'section heading': (22, gray12),
          'soft code': (15 * 0.95 * 0.95, gray12),
          'ghost code': (15 * 0.95, Colors.green),
          'command key': (15 * 0.75, gray11),
          'inert link': (15, accentContentAlpha),
          'actionable link': (15, accentContentAlpha),
        };
        for (final entry in expected.entries) {
          final style = _renderedTextStyle(tester, entry.key);
          expect(style.inherit, isFalse, reason: entry.key);
          expect(
            style.fontSize,
            closeTo(entry.value.$1, 1e-9),
            reason: entry.key,
          );
          expect(style.color, entry.value.$2, reason: entry.key);
          expect(style.fontStyle, isNull, reason: entry.key);
          expect(style.backgroundColor, isNull, reason: entry.key);
          expect(style.shadows, isNull, reason: entry.key);
          expect(
            style.decoration,
            anyOf(isNull, TextDecoration.none),
            reason: entry.key,
          );
        }
        expect(
          _renderedTextStyle(tester, 'body copy').fontWeight,
          FontWeight.w400,
        );
        expect(
          _renderedTextStyle(tester, 'section heading').fontWeight,
          FontWeight.w700,
        );
        expect(
          _renderedTextStyle(tester, 'command key').fontWeight,
          FontWeight.w400,
        );
        expect(
          _renderedTextStyle(tester, 'soft code').fontFamily,
          RemixFonts.geistMono,
        );
        expect(
          _renderedTextStyle(tester, 'ghost code').fontFamily,
          RemixFonts.geistMono,
        );
        for (final label in [
          'body copy',
          'section heading',
          'command key',
          'inert link',
          'actionable link',
        ]) {
          // The theme's Inter run wins over the hostile ambient family.
          expect(
            _renderedTextStyle(tester, label).fontFamily,
            RemixFonts.inter,
            reason: label,
          );
        }
      },
    );

    testWidgets(
      'ghost preserves ambient Paint until a composed color overrides it',
      (tester) async {
        final ambientPaint = Paint()
          ..color = Colors.green
          ..strokeWidth = 2;
        final composedPaint = Paint()
          ..color = Colors.orange
          ..strokeWidth = 3;

        await _pump(
          tester,
          Builder(
            builder: (context) => Column(
              children: [
                fortalCodeStyle(context, variant: FortalCodeVariant.ghost)(
                  label: 'paint ghost',
                ),
                fortalCodeStyle(
                  context,
                  variant: FortalCodeVariant.ghost,
                ).label(TextStyler().color(Colors.orange))(
                  label: 'custom ghost',
                ),
                fortalCodeStyle(
                  context,
                  variant: FortalCodeVariant.ghost,
                ).label(TextStyler().foreground(composedPaint))(
                  label: 'custom paint ghost',
                ),
              ],
            ),
          ),
          ambient: TextStyle(foreground: ambientPaint),
        );

        expect(tester.takeException(), isNull);
        final inherited = _renderedTextStyle(tester, 'paint ghost');
        expect(inherited.color, isNull);
        expect(inherited.foreground, same(ambientPaint));

        final customized = _renderedTextStyle(tester, 'custom ghost');
        expect(customized.color, Colors.orange);
        expect(customized.foreground, isNull);

        final paintCustomized = _renderedTextStyle(
          tester,
          'custom paint ghost',
        );
        expect(paintCustomized.color, isNull);
        expect(paintCustomized.foreground, same(composedPaint));
      },
    );

    testWidgets('later merged ghost recipe replaces the ambient fallback', (
      tester,
    ) async {
      final nearerPaint = Paint()..color = Colors.green;
      late BadgeStyler outerRecipe;
      late BadgeStyler nearerRecipe;

      await _pump(
        tester,
        Column(
          children: [
            DefaultTextStyle(
              style: const TextStyle(color: Colors.red),
              child: Builder(
                builder: (context) {
                  outerRecipe = fortalCodeStyle(
                    context,
                    variant: FortalCodeVariant.ghost,
                  );
                  return const SizedBox.shrink();
                },
              ),
            ),
            DefaultTextStyle(
              style: TextStyle(foreground: nearerPaint),
              child: Builder(
                builder: (context) {
                  nearerRecipe = fortalCodeStyle(
                    context,
                    variant: FortalCodeVariant.ghost,
                  );
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      );

      await _pump(
        tester,
        Column(
          children: [
            outerRecipe.merge(nearerRecipe)(label: 'paint later'),
            nearerRecipe.merge(outerRecipe)(label: 'color later'),
          ],
        ),
      );

      final paintLater = _renderedTextStyle(tester, 'paint later');
      expect(paintLater.color, isNull);
      expect(paintLater.foreground, same(nearerPaint));
      expect(paintLater.debugLabel, isNull);

      final colorLater = _renderedTextStyle(tester, 'color later');
      expect(
        (colorLater.foreground?.color ?? colorLater.color)?.toARGB32(),
        Colors.red.toARGB32(),
      );
      expect(colorLater.debugLabel, isNull);
    });

    testWidgets('inert links never underline; upstream gates on anchors', (
      tester,
    ) async {
      await _pump(
        tester,
        const Column(
          children: [
            FortalLink('inert always', underline: FortalLinkUnderline.always),
            FortalLink(
              'inert high auto',
              highContrast: true,
              underline: FortalLinkUnderline.auto,
            ),
          ],
        ),
      );

      expect(_underlined(tester, 'inert always'), isFalse);
      expect(_underlined(tester, 'inert high auto'), isFalse);
    });

    testWidgets('disabled links never underline even with a callback', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          children: [
            FortalLink(
              'disabled always',
              enabled: false,
              underline: FortalLinkUnderline.always,
              onPressed: _noop,
            ),
            FortalLink(
              'disabled high auto',
              enabled: false,
              highContrast: true,
              underline: FortalLinkUnderline.auto,
              onPressed: _noop,
            ),
          ],
        ),
      );

      expect(_underlined(tester, 'disabled always'), isFalse);
      expect(_underlined(tester, 'disabled high auto'), isFalse);
    });

    testWidgets('actionable links underline per mode', (tester) async {
      await _pump(
        tester,
        Column(
          children: [
            FortalLink(
              'always',
              underline: FortalLinkUnderline.always,
              onPressed: _noop,
            ),
            FortalLink(
              'none',
              underline: FortalLinkUnderline.none,
              onPressed: _noop,
            ),
            FortalLink(
              'high auto',
              highContrast: true,
              underline: FortalLinkUnderline.auto,
              onPressed: _noop,
            ),
          ],
        ),
      );

      expect(_underlined(tester, 'always'), isTrue);
      expect(_underlined(tester, 'none'), isFalse);
      expect(_underlined(tester, 'high auto'), isTrue);
    });
  });

  group('code variants', () {
    testWidgets('every variant resolves the pinned fill and foreground', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        final tokens = await _accentTokens(tester, brightness);
        final neutral = (
          gray3: await _resolveToken(
            tester,
            FortalTokens.gray3,
            brightness: brightness,
          ),
          gray12: await _resolveToken(
            tester,
            FortalTokens.gray12,
            brightness: brightness,
          ),
        );
        for (final highContrast in [false, true]) {
          for (final variant in FortalCodeVariant.values) {
            await _pump(
              tester,
              FortalCode(
                '${variant.name}-$highContrast',
                variant: variant,
                highContrast: highContrast,
              ),
              brightness: brightness,
            );
            final fill = _boxColor(_surface(tester));
            final fg = _text(
              tester,
              '${variant.name}-$highContrast',
            ).style?.color;

            switch (variant) {
              case FortalCodeVariant.solid:
                // The opaque labelled solid its label is fitted to.
                expect(
                  fill,
                  highContrast ? tokens.accent12 : tokens.accentSolid,
                );
                expect(
                  fg,
                  highContrast ? tokens.accent1 : tokens.accentContrast,
                );
              // Soft and outline are neutral without `accent`.
              case FortalCodeVariant.soft:
                expect(fill, neutral.gray3);
                expect(fg, neutral.gray12);
              case FortalCodeVariant.outline:
                expect(fg, neutral.gray12);
              case FortalCodeVariant.ghost:
                // Upstream gates ghost's colour on an explicit accent, so an
                // opt-out ghost inherits the ambient foreground.
                expect(fill, isNull);
                expect(fg, Colors.purple);
                expect(
                  _renderedTextStyle(
                    tester,
                    '${variant.name}-$highContrast',
                  ).color,
                  Colors.purple,
                );
            }
          }
        }
      }
    });

    testWidgets('outline draws a gray ring, or the accent ring when opted '
        'in, two at high contrast', (tester) async {
      final tokens = await _accentTokens(tester, Brightness.light);
      final gray7 = await _resolveToken(
        tester,
        FortalTokens.gray7,
        brightness: Brightness.light,
      );
      final gray10 = await _resolveToken(
        tester,
        FortalTokens.gray10,
        brightness: Brightness.light,
      );
      for (final (accent, highContrast, rings, color) in [
        (false, false, 1, gray7),
        (false, true, 1, gray10),
        (true, false, 1, tokens.accentA8),
        (true, true, 2, tokens.accentA7),
      ]) {
        await _pump(
          tester,
          FortalCode.outline(
            'ring-$accent-$highContrast',
            size: FortalTextSize.size9,
            accent: accent,
            highContrast: highContrast,
          ),
        );
        final shadows = _surface(
          tester,
        ).containerEffects!.behindContent!.shadows;
        expect(shadows, hasLength(rings));
        expect(shadows.first.color, color);
        for (final shadow in shadows) {
          expect(shadow.spreadRadius, closeTo(0.033 * 40 * 0.95 * 0.95, 1e-9));
        }
      }
    });

    testWidgets('soft takes the accent tint only when opted in', (
      tester,
    ) async {
      final tokens = await _accentTokens(tester, Brightness.light);
      await _pump(tester, const FortalCode.soft('accent soft', accent: true));
      expect(_boxColor(_surface(tester)), tokens.accentA3);
      expect(
        _text(tester, 'accent soft').style?.color,
        tokens.accentContentAlpha,
      );
    });

    testWidgets('ghost gains the accent foreground only when opted in', (
      tester,
    ) async {
      final tokens = await _accentTokens(tester, Brightness.light);
      await _pump(
        tester,
        const Column(
          children: [
            FortalCode.ghost('plain ghost'),
            FortalCode.ghost('accent ghost', accent: true),
            FortalCode.ghost(
              'accent hc ghost',
              accent: true,
              highContrast: true,
            ),
          ],
        ),
      );
      expect(_renderedTextStyle(tester, 'plain ghost').color, Colors.purple);
      expect(
        _text(tester, 'accent ghost').style?.color,
        tokens.accentContentAlpha,
      );
      expect(_text(tester, 'accent hc ghost').style?.color, tokens.accent12);
    });

    testWidgets('truncation and kbd min-width reach the rendered box', (
      tester,
    ) async {
      await _pump(
        tester,
        const SizedBox(
          width: 60,
          child: FortalCode.soft('a very long code sample', truncate: true),
        ),
      );
      final code = _text(tester, 'a very long code sample');
      expect(code.maxLines, 1);
      expect(code.overflow, TextOverflow.ellipsis);

      await _pump(tester, const FortalKbd('x', size: FortalTextSize.size2));
      expect(
        _surface(tester).container.spec.constraints?.minWidth,
        closeTo(1.75 * 13 * 0.8, 1e-9),
      );
    });
  });

  group('kbd fill', () {
    testWidgets('gray 3 key cap in a gray 7 hairline with gray 11 text, '
        'lifted under high contrast', (tester) async {
      for (final brightness in Brightness.values) {
        Future<Color> token(ColorToken value) =>
            _resolveToken(tester, value, brightness: brightness);
        final gray3 = await token(FortalTokens.gray3);
        final gray7 = await token(FortalTokens.gray7);
        final gray11 = await token(FortalTokens.gray11);
        final page = await token(FortalTokens.colorBackground);

        final label = brightness.name;
        await _pump(tester, FortalKbd(label), brightness: brightness);
        final box =
            _surface(tester).container.spec.decoration! as BoxDecoration;
        expect(box.color, gray3, reason: label);
        expect((box.border! as Border).top.color, gray7, reason: label);
        expect(_text(tester, label).style?.color, gray11, reason: label);

        await tester.pumpWidget(
          FortalTheme(
            mode: brightness == Brightness.dark ? .dark : .light,
            highContrast: true,
            child: Directionality(
              textDirection: .ltr,
              child: Center(child: FortalKbd('high $label')),
            ),
          ),
        );
        final lifted =
            _surface(tester).container.spec.decoration! as BoxDecoration;
        expect(
          contrastRatio(_text(tester, 'high $label').style!.color!, gray3),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio((lifted.border! as Border).top.color, page),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio((box.border! as Border).top.color, page),
          lessThan(3),
        );
      }
    });

    testWidgets('draws no key-cap stack', (tester) async {
      await _pump(tester, const FortalKbd('kbd'));
      expect(_surface(tester).containerEffects?.behindContent, isNull);
    });
  });

  group('link', () {
    testWidgets('underline thickness follows the Fortal min/max ramp', (
      tester,
    ) async {
      // The ramp is `min(2px, max(1px, 0.05em))`, so it is flat at 1
      // through size5, rises through size8, and clamps at 2 for size9.
      const expected = [1.0, 1, 1, 1, 1, 1.1, 1.4, 1.7, 2];
      for (var i = 0; i < FortalTextSize.values.length; i++) {
        final size = FortalTextSize.values[i];
        final label = 'link$i';
        await _pump(
          tester,
          FortalLink(
            label,
            size: size,
            underline: FortalLinkUnderline.always,
            onPressed: _noop,
          ),
        );
        final style = _text(tester, label).style!;
        expect(style.fontSize, closeTo(_fontSizes[i], 1e-9));
        expect(
          style.decorationThickness,
          closeTo(expected[i], 1e-9),
          reason: size.name,
        );
        expect(style.decorationStyle, TextDecorationStyle.solid);
      }
    });

    testWidgets('an unlined link carries no decoration metrics', (
      tester,
    ) async {
      await _pump(
        tester,
        FortalLink(
          'plain',
          underline: FortalLinkUnderline.none,
          onPressed: _noop,
        ),
      );
      final style = _text(tester, 'plain').style!;
      expect(style.decoration, anyOf(isNull, TextDecoration.none));
      expect(style.decorationThickness, isNull);
    });

    testWidgets('foreground follows accent and high contrast in both modes', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        final accentContentAlpha = await _resolveToken(
          tester,
          FortalTokens.accentContentAlpha,
          brightness: brightness,
        );
        final accent12 = await _resolveToken(
          tester,
          FortalTokens.accent12,
          brightness: brightness,
        );

        await _pump(
          tester,
          Column(
            children: [
              FortalLink('plain-${brightness.name}', onPressed: _noop),
              FortalLink(
                'high-${brightness.name}',
                highContrast: true,
                onPressed: _noop,
              ),
            ],
          ),
          brightness: brightness,
        );
        expect(
          _text(tester, 'plain-${brightness.name}').style?.color,
          accentContentAlpha,
        );
        expect(_text(tester, 'high-${brightness.name}').style?.color, accent12);
      }
    });

    testWidgets('the underline is the text colour at 45%, whole under high '
        'contrast', (tester) async {
      final ink = await _resolveToken(tester, FortalTokens.accentContentAlpha);
      final accent12 = await _resolveToken(tester, FortalTokens.accent12);

      await _pump(
        tester,
        Column(
          children: [
            FortalLink(
              'always',
              underline: FortalLinkUnderline.always,
              onPressed: _noop,
            ),
            FortalLink(
              'auto high',
              underline: FortalLinkUnderline.auto,
              highContrast: true,
              onPressed: _noop,
            ),
          ],
        ),
      );

      expect(
        _text(tester, 'always').style?.decorationColor,
        ink.withValues(alpha: ink.a * 0.45),
      );
      expect(_text(tester, 'auto high').style?.decorationColor, accent12);
    });

    testWidgets('size and weight resolve the shared typography tokens', (
      tester,
    ) async {
      const weights = {
        FortalTextWeight.light: FontWeight.w300,
        FortalTextWeight.regular: FontWeight.w400,
        FortalTextWeight.medium: FontWeight.w500,
        FortalTextWeight.bold: FontWeight.w700,
      };
      for (final entry in weights.entries) {
        await _pump(
          tester,
          FortalLink(
            entry.key.name,
            size: FortalTextSize.size4,
            weight: entry.key,
            onPressed: _noop,
          ),
        );
        final style = _text(tester, entry.key.name).style!;
        expect(style.fontWeight, entry.value);
        expect(style.fontSize, 17);
      }
    });

    testWidgets('flow settings reach an actionable and an inert link', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          children: [
            FortalLink('wrapped', onPressed: _noop),
            FortalLink('clipped', truncate: true, onPressed: _noop),
            const FortalLink('inert clipped', truncate: true),
          ],
        ),
      );

      expect(_text(tester, 'wrapped').softWrap, isTrue);
      for (final label in ['clipped', 'inert clipped']) {
        expect(_text(tester, label).softWrap, isFalse, reason: label);
        expect(_text(tester, label).maxLines, 1, reason: label);
        expect(
          _text(tester, label).overflow,
          TextOverflow.ellipsis,
          reason: label,
        );
      }
    });
  });

  group('focus', () {
    testWidgets('link focus treatment follows the highlight mode', (
      tester,
    ) async {
      final previousStrategy = FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previousStrategy;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        FortalLink(
          'focus me',
          underline: FortalLinkUnderline.always,
          focusNode: focusNode,
          onPressed: _noop,
        ),
      );
      final idleSize = tester.getSize(find.text('focus me'));
      expect(_underlined(tester, 'focus me'), isTrue);

      focusNode.requestFocus();
      await tester.pumpAndSettle();

      expect(focusNode.hasFocus, isTrue);
      expect(
        _linkSurface(tester, 'focus me').containerEffects?.outline.width ?? 0,
        0,
      );
      expect(_underlined(tester, 'focus me'), isTrue);
      expect(tester.getSize(find.text('focus me')), idleSize);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await tester.pump();

      final effects = _linkSurface(tester, 'focus me').containerEffects!;
      expect(effects.outline.width, 2);
      expect(effects.outlineOffset, 2);
      expect(_underlined(tester, 'focus me'), isFalse);
      expect(tester.getSize(find.text('focus me')), idleSize);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      await tester.pump();

      expect(
        _linkSurface(tester, 'focus me').containerEffects?.outline.width ?? 0,
        0,
      );
      expect(_underlined(tester, 'focus me'), isTrue);
    });

    testWidgets('focus-visible outline takes precedence over hover underline', (
      tester,
    ) async {
      final previousStrategy = FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previousStrategy;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await _pump(
        tester,
        FortalLink(
          'hover me',
          underline: FortalLinkUnderline.hover,
          focusNode: focusNode,
          onPressed: _noop,
        ),
      );
      expect(_underlined(tester, 'hover me'), isFalse);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('hover me')));
      await tester.pump();
      expect(_underlined(tester, 'hover me'), isTrue);

      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(
        _linkSurface(tester, 'hover me').containerEffects?.outline.width,
        2,
      );
      expect(_underlined(tester, 'hover me'), isFalse);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      await tester.pump();
      expect(
        _linkSurface(tester, 'hover me').containerEffects?.outline.width ?? 0,
        0,
      );
      expect(_underlined(tester, 'hover me'), isTrue);
    });
  });

  group('theme', () {
    testWidgets('neutral and accent colours differ between light and dark', (
      tester,
    ) async {
      final resolved = <Brightness, (Color?, Color?)>{};
      for (final brightness in Brightness.values) {
        await _pump(
          tester,
          const Column(
            children: [FortalKbd('kbd'), FortalText('accent', accent: true)],
          ),
          brightness: brightness,
        );
        resolved[brightness] = (
          _text(tester, 'kbd').style?.color,
          _text(tester, 'accent').style?.color,
        );
      }

      // Guards the class of bug where a stale scope pins tokens to one theme.
      expect(
        resolved[Brightness.light]!.$1,
        isNot(resolved[Brightness.dark]!.$1),
      );
      expect(
        resolved[Brightness.light]!.$2,
        isNot(resolved[Brightness.dark]!.$2),
      );
    });
  });

  group('semantics', () {
    testWidgets('heading publishes one exact header node', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const FortalHeading(
          'Visual title',
          semanticLabel: 'Chapter title',
          headingLevel: 4,
          size: FortalTextSize.size2,
        ),
      );

      final node = tester.getSemantics(find.bySemanticsLabel('Chapter title'));
      expect(node, matchesSemantics(label: 'Chapter title', isHeader: true));
      expect(node.getSemanticsData().headingLevel, 4);
      // Visual size stays independent of the semantic level.
      expect(_text(tester, 'Visual title').style?.fontSize, 13);
      handle.dispose();
    });

    testWidgets('kbd publishes one keyboard-key node without an action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const FortalKbd('Escape', semanticLabel: 'Escape key'),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Escape key')),
        matchesSemantics(label: 'Escape key', isKeyboardKey: true),
      );
      handle.dispose();
    });

    testWidgets('actionable link is one link node with no nested button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final url = Uri.parse('https://example.com/docs');
      await _pump(tester, FortalLink('Docs', linkUrl: url, onPressed: _noop));

      final node = tester.getSemantics(find.bySemanticsLabel('Docs'));
      expect(
        node,
        matchesSemantics(
          label: 'Docs',
          isLink: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          // NakedLink publishes the focus stop through the same node, so
          // assistive tech can move focus here without a separate target.
          hasFocusAction: true,
        ),
      );
      expect(node.getSemanticsData().linkUrl, url);
      expect(find.byType(NakedButton), findsNothing);
      handle.dispose();
    });

    testWidgets('a link with no callback is a disabled link', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const FortalLink('Read more'));

      // `onPressed: null` disables the link the way it disables any Flutter
      // control: still one node, but no Link role, destination, or tap.
      final data = tester
          .getSemantics(find.bySemanticsLabel('Read more'))
          .getSemanticsData();
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      expect(data.flagsCollection.isLink, isFalse);
      expect(data.linkUrl, isNull);
      handle.dispose();
    });
  });

  group('interaction', () {
    testWidgets('pointer and Enter activate once each; Space does not', (
      tester,
    ) async {
      var activations = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        FortalLink(
          'Activate',
          focusNode: focusNode,
          enableFeedback: false,
          onPressed: () => activations++,
        ),
      );

      await tester.tap(find.text('Activate'));
      expect(activations, 1);
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(activations, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
      expect(activations, 3);
      // A Link takes Enter, not Space. Space scrolls the page for a real
      // anchor; the previous Button-backed recipe activated on it by mistake.
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(activations, 3);
    });

    testWidgets('disabled link cannot focus or activate', (tester) async {
      var activations = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        FortalLink(
          'Disabled',
          enabled: false,
          focusNode: focusNode,
          onPressed: () => activations++,
        ),
      );

      await tester.tap(find.text('Disabled'));
      focusNode.requestFocus();
      await tester.pump();
      expect(activations, 0);
      expect(focusNode.hasFocus, isFalse);
    });
  });

  group('accent', () {
    testWidgets('text and heading take the accent only when opted in', (
      tester,
    ) async {
      final accentContentAlpha = await _resolveToken(
        tester,
        FortalTokens.accentContentAlpha,
      );
      final accent12 = await _resolveToken(tester, FortalTokens.accent12);
      final gray12 = await _resolveToken(tester, FortalTokens.gray12);

      await _pump(
        tester,
        const Column(
          children: [
            FortalText('neutral text'),
            FortalText('neutral hc text', highContrast: true),
            FortalText('accent text', accent: true),
            FortalText('accent hc text', accent: true, highContrast: true),
            FortalHeading('neutral heading'),
            FortalHeading('neutral hc heading', highContrast: true),
            FortalHeading('accent heading', accent: true),
            FortalHeading(
              'accent hc heading',
              accent: true,
              highContrast: true,
            ),
          ],
        ),
      );

      expect(_text(tester, 'neutral text').style?.color, gray12);
      expect(_text(tester, 'neutral hc text').style?.color, gray12);
      expect(_text(tester, 'accent text').style?.color, accentContentAlpha);
      expect(_text(tester, 'accent hc text').style?.color, accent12);
      expect(_text(tester, 'neutral heading').style?.color, gray12);
      expect(_text(tester, 'neutral hc heading').style?.color, gray12);
      expect(_text(tester, 'accent heading').style?.color, accentContentAlpha);
      expect(_text(tester, 'accent hc heading').style?.color, accent12);
    });

    testWidgets('heading flow settings match the shared text flow', (
      tester,
    ) async {
      await _pump(
        tester,
        const Column(
          children: [
            FortalHeading('heading wrap'),
            FortalHeading('heading nowrap', softWrap: false),
            FortalHeading('heading clipped', truncate: true),
            FortalHeading('heading aligned', align: TextAlign.end),
          ],
        ),
      );

      expect(_text(tester, 'heading wrap').softWrap, isTrue);
      expect(_text(tester, 'heading nowrap').softWrap, isFalse);
      expect(_text(tester, 'heading clipped').maxLines, 1);
      expect(_text(tester, 'heading clipped').overflow, TextOverflow.ellipsis);
      expect(_text(tester, 'heading aligned').textAlign, TextAlign.end);
    });
  });

  group('defaults', () {
    test('public wrappers keep their documented default arguments', () {
      const text = FortalText('t');
      const heading = FortalHeading('h');
      const code = FortalCode('c');
      const kbd = FortalKbd('k');
      const link = FortalLink('l');

      expect(text.size, isNull);
      expect(text.weight, isNull);
      expect(text.align, isNull);
      expect(text.softWrap, isTrue);
      expect(text.truncate, isFalse);
      expect(text.accent, isFalse);
      expect(text.highContrast, isFalse);

      expect(heading.headingLevel, 1);
      expect(heading.size, FortalTextSize.size6);
      expect(heading.weight, FortalTextWeight.bold);
      expect(heading.excludeSemantics, isFalse);

      expect(code.size, isNull);
      expect(code.variant, FortalCodeVariant.soft);
      expect(code.weight, isNull);

      expect(kbd.size, isNull);
      expect(kbd.excludeSemantics, isFalse);

      expect(link.size, isNull);
      expect(link.weight, isNull);
      expect(link.underline, FortalLinkUnderline.auto);
      expect(link.enabled, isTrue);
      expect(link.onPressed, isNull);
      expect(link.linkUrl, isNull);
      expect(link.autofocus, isFalse);
      expect(link.enableFeedback, isTrue);
      expect(link.mouseCursor, SystemMouseCursors.click);
    });

    test('named variant constructors pin their variant', () {
      expect(const FortalCode.solid('c').variant, FortalCodeVariant.solid);
      expect(const FortalCode.soft('c').variant, FortalCodeVariant.soft);
      expect(const FortalCode.outline('c').variant, FortalCodeVariant.outline);
      expect(const FortalCode.ghost('c').variant, FortalCodeVariant.ghost);
    });

    testWidgets('excludeSemantics drops the published node', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            FortalHeading('Silent heading', excludeSemantics: true),
            FortalKbd('Silent key', excludeSemantics: true),
            FortalLink('Silent link', excludeSemantics: true),
          ],
        ),
      );

      for (final label in ['Silent heading', 'Silent key', 'Silent link']) {
        expect(find.bySemanticsLabel(label), findsNothing, reason: label);
      }
      handle.dispose();
    });
  });
}

const _fontSizes = [12.0, 13, 15, 17, 20, 22, 28, 34, 40];
const _letterSpacings = [
  -0.01 * 12,
  -0.01 * 13,
  -0.01 * 15,
  -0.01 * 17,
  -0.01 * 20,
  -0.02 * 22,
  -0.03 * 28,
  -0.03 * 34,
  -0.03 * 40,
];

void _noop() {}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  FortalScaling scaling = FortalScaling.percent100,
  Brightness brightness = Brightness.light,
  TextStyle ambient = const TextStyle(
    fontSize: 20,
    height: 1.4,
    letterSpacing: 2,
    color: Colors.purple,
  ),
}) => tester.pumpWidget(
  WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: FortalTheme(
      accent: .mar,
      scaling: scaling,
      mode: brightness == Brightness.dark ? .dark : .light,
      child: DefaultTextStyle(style: ambient, child: child),
    ),
  ),
);

Text _text(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text));

TextStyle _renderedTextStyle(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

BadgeSpec _surface(WidgetTester tester) {
  final widget = tester.widget<RemixBadge>(find.byType(RemixBadge));
  return widget.styleSpec ??
      widget.style.resolve(tester.element(find.byType(RemixBadge))).spec;
}

/// Reads a link's *resolved* spec.
///
/// [RemixLink] resolves its style beneath the Naked state scope, so reading the
/// widget's own `style` field would report the idle snapshot; the published
/// provider is the only place the hover and focus-visible variants have landed.
LinkSpec _linkSurface(WidgetTester tester, String text) =>
    tester.resolvedSpecOf<LinkSpec>(find.text(text));

Color? _boxColor(BadgeSpec spec) =>
    (spec.container.spec.decoration as BoxDecoration?)?.color;

Future<
  ({
    Color accent1,
    Color accent12,
    Color accentA3,
    Color accentA7,
    Color accentA8,
    Color accentSolid,
    Color accentContentAlpha,
    Color accentContrast,
  })
>
_accentTokens(WidgetTester tester, Brightness brightness) async {
  late ({
    Color accent1,
    Color accent12,
    Color accentA3,
    Color accentA7,
    Color accentA8,
    Color accentSolid,
    Color accentContentAlpha,
    Color accentContrast,
  })
  result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: brightness == Brightness.dark ? .dark : .light,
      child: Builder(
        builder: (context) {
          Color token(ColorToken value) => MixScope.tokenOf(value, context);
          result = (
            accent1: token(FortalTokens.accent1),
            accent12: token(FortalTokens.accent12),
            accentA3: token(FortalTokens.accentA3),
            accentA7: token(FortalTokens.accentA7),
            accentA8: token(FortalTokens.accentA8),
            accentSolid: token(FortalTokens.accentSolid),
            accentContentAlpha: token(FortalTokens.accentContentAlpha),
            accentContrast: token(FortalTokens.accentContrast),
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );

  return result;
}

Future<Color> _resolveToken(
  WidgetTester tester,
  ColorToken token, {
  Brightness brightness = Brightness.light,
}) async {
  late Color result;
  await tester.pumpWidget(
    FortalTheme(
      accent: .mar,
      mode: brightness == Brightness.dark ? .dark : .light,
      child: Builder(
        builder: (context) {
          result = MixScope.tokenOf(token, context);

          return const SizedBox.shrink();
        },
      ),
    ),
  );

  return result;
}

bool _underlined(WidgetTester tester, String text) =>
    _text(tester, text).style?.decoration == TextDecoration.underline;
