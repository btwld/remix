import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:registry_source/src/fortal/motion/trail_fit.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../../helpers/contrast.dart';
import '../../helpers/pixels.dart';
import '../../helpers/test_helpers.dart';

void main() {
  test('defaults to size2', () {
    const trail = FortalBreadcrumbs(items: [FortalBreadcrumbItem('Home')]);

    expect(trail.size, FortalBreadcrumbsSize.size2);
    expect(trail.semanticLabel, isNull);
  });

  group('steps', () {
    testWidgets('actionable steps are links; the last step never is', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        SizedBox(
          width: 600,
          child: FortalBreadcrumbs(
            items: [
              FortalBreadcrumbItem('Studio', onPressed: () {}),
              const FortalBreadcrumbItem('Catalog'),
              FortalBreadcrumbItem('Editions', onPressed: () {}),
            ],
          ),
        ),
      );

      expect(find.byType(FortalLink), findsOneWidget);
      expect(tester.widget<FortalLink>(find.byType(FortalLink)).text, 'Studio');
      expect(find.text('Catalog'), findsOneWidget);
      expect(find.text('Editions'), findsOneWidget);
    });

    for (final mode in const [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('plain steps are muted, the current page the accent text in '
          '${mode.name}', (tester) async {
        await tester.pumpRemixApp(
          const SizedBox(
            width: 600,
            child: FortalBreadcrumbs(
              items: [
                FortalBreadcrumbItem('Catalog'),
                FortalBreadcrumbItem('Editions'),
              ],
            ),
          ),
          mode: mode,
        );
        final context = tester.element(find.byType(FortalBreadcrumbs));
        final muted = _textStyle(tester, 'Catalog');
        final current = _textStyle(tester, 'Editions');

        expect(muted.color, FortalTokens.gray10.resolve(context));
        expect(muted.fontWeight, FontWeight.w400);
        expect(current.color, FortalTokens.accent11.resolve(context));
        expect(current.fontWeight, FontWeight.w500);
        final chevron = tester.widget<StyledIcon>(find.byType(StyledIcon));
        expect(chevron.icon, RemixIcons.chevronRight);
        expect(
          tester.widget<Icon>(find.byType(Icon)).color,
          FortalTokens.gray8.resolve(context),
        );
      });

      testWidgets('high contrast lifts muted steps to 4.5:1 and chevrons to '
          '3:1 in ${mode.name}', (tester) async {
        await tester.pumpRemixApp(
          const SizedBox(
            width: 600,
            child: FortalBreadcrumbs(
              items: [
                FortalBreadcrumbItem('Catalog'),
                FortalBreadcrumbItem('Editions'),
              ],
            ),
          ),
          mode: mode,
          highContrast: true,
        );
        final context = tester.element(find.byType(FortalBreadcrumbs));
        final page = FortalTokens.gray1.resolve(context);

        expect(
          contrastRatio(_textStyle(tester, 'Catalog').color!, page),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(_textStyle(tester, 'Editions').color!, page),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(tester.widget<Icon>(find.byType(Icon)).color!, page),
          greaterThanOrEqualTo(3),
        );
      });
    }

    testWidgets('a step link is secondary, then the accent text underlined', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        SizedBox(
          width: 600,
          child: FortalBreadcrumbs(
            items: [
              FortalBreadcrumbItem('Studio', onPressed: () {}),
              const FortalBreadcrumbItem('Editions'),
            ],
          ),
        ),
      );
      final context = tester.element(find.byType(FortalBreadcrumbs));
      final accent = FortalTokens.accent11.resolve(context);

      expect(
        _textStyle(tester, 'Studio').color,
        FortalTokens.gray11.resolve(context),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('Studio')));
      await tester.pumpAndSettle();
      final hovered = _textStyle(tester, 'Studio');

      expect(hovered.color, isSameColorAs(accent));
      expect(hovered.decoration, TextDecoration.underline);
      expect(
        hovered.decorationColor,
        isSameColorAs(accent.withValues(alpha: 0.45)),
      );
      await mouse.removePointer();
    });

    testWidgets('a step link activates on pointer and Enter, with a ring', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpRemixApp(
        SizedBox(
          width: 600,
          child: FortalBreadcrumbs(
            items: [
              FortalBreadcrumbItem('Studio', onPressed: () => presses++),
              const FortalBreadcrumbItem('Editions'),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Studio'));
      await tester.pump();
      expect(presses, 1);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final spec = tester.resolvedSpecOf<LinkSpec>(find.text('Studio'));
      expect(spec.containerEffects?.outline.width, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);

      // The link is the trail's only Tab stop: the current page is not one.
      expect(
        FocusManager.instance.rootScope.traversalDescendants.where(
          (node) => node is! FocusScopeNode && node.canRequestFocus,
        ),
        hasLength(1),
      );
    });
  });

  group('geometry', () {
    // CSS splits a line's leading evenly above and below the glyphs; a
    // label that splits it by font metrics sits lower than the reference.
    // The paragraph rounds its line height to a whole pixel, hence 0.25.
    for (final size in FortalBreadcrumbsSize.values) {
      testWidgets('${size.name} labels split their leading evenly', (
        tester,
      ) async {
        await tester.pumpRemixApp(
          FortalBreadcrumbs(
            size: size,
            items: [
              FortalBreadcrumbItem('Home', onPressed: () {}),
              const FortalBreadcrumbItem('Settings'),
              const FortalBreadcrumbItem('Billing'),
            ],
          ),
        );

        for (final label in ['Home', 'Settings', 'Billing']) {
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
            closeTo(paragraph.size.height - glyphs.bottom, 0.25),
            reason: label,
          );
        }
      });
    }

    for (final (size, fontSize, chevron, gap) in const [
      (FortalBreadcrumbsSize.size1, 12.0, 12 * 16 / 13, 12 * 6 / 13),
      (FortalBreadcrumbsSize.size2, 13.0, 16.0, 6.0),
      (FortalBreadcrumbsSize.size3, 15.0, 15 * 16 / 13, 15 * 6 / 13),
    ]) {
      testWidgets('${size.name} sets ${fontSize}px text, '
          '${chevron.toStringAsFixed(1)}px chevrons '
          '${gap.toStringAsFixed(1)}px from the steps', (tester) async {
        await tester.pumpRemixApp(
          SizedBox(
            width: 600,
            child: FortalBreadcrumbs(
              size: size,
              items: const [
                FortalBreadcrumbItem('Catalog'),
                FortalBreadcrumbItem('Editions'),
              ],
            ),
          ),
        );

        expect(_textStyle(tester, 'Catalog').fontSize, fontSize);
        expect(_textStyle(tester, 'Editions').fontSize, fontSize);
        final icon = tester.getRect(find.byType(Icon));
        expect(icon.width, closeTo(chevron, 1e-9));
        // Each step sits in a 2px side inset.
        expect(
          icon.left - tester.getRect(find.text('Catalog')).right,
          closeTo(gap + 2, 1e-9),
        );
        expect(
          tester.getRect(find.text('Editions')).left - icon.right,
          closeTo(gap + 2, 1e-9),
        );
      });
    }

    testWidgets('a long trail keeps to one line and ellipsizes', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        SizedBox(
          width: 200,
          child: FortalBreadcrumbs(
            items: [
              FortalBreadcrumbItem(
                'A workspace with a long name',
                onPressed: () {},
              ),
              const FortalBreadcrumbItem('An even longer current page title'),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(FortalBreadcrumbs)).width, 200);
      for (final label in [
        'A workspace with a long name',
        'An even longer current page title',
      ]) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        expect(paragraph.maxLines, 1, reason: label);
        expect(paragraph.overflow, TextOverflow.ellipsis, reason: label);
        expect(paragraph.didExceedMaxLines, isTrue, reason: label);
      }
    });
  });

  group('fitting', () {
    testWidgets('a trail that fits keeps every step whole', (tester) async {
      // The test font draws 16px squares: 96 + 160 + 160 for the steps and
      // 64 for the chevrons and gaps. Even thirds would cut the last two.
      await tester.pumpRemixApp(
        SizedBox(
          width: 490,
          child: FortalBreadcrumbs(
            size: .size3,
            items: [
              FortalBreadcrumbItem('Studio', onPressed: () {}),
              const FortalBreadcrumbItem('Collection'),
              const FortalBreadcrumbItem('Mar Aberto'),
            ],
          ),
        ),
      );

      for (final label in ['Studio', 'Collection', 'Mar Aberto']) {
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(label))
              .didExceedMaxLines,
          isFalse,
          reason: label,
        );
      }
    });

    testWidgets('a short step stays whole while long ones share the rest', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const SizedBox(
          width: 240,
          child: FortalBreadcrumbs(
            items: [
              FortalBreadcrumbItem('Home'),
              FortalBreadcrumbItem('A collection with a long name'),
              FortalBreadcrumbItem('A current page with a longer title'),
            ],
          ),
        ),
      );

      bool cut(String label) => tester
          .renderObject<RenderParagraph>(find.text(label))
          .didExceedMaxLines;
      expect(cut('Home'), isFalse);
      expect(cut('A collection with a long name'), isTrue);
      expect(cut('A current page with a longer title'), isTrue);
      expect(
        tester.getSize(find.text('A collection with a long name')).width,
        closeTo(
          tester.getSize(find.text('A current page with a longer title')).width,
          1,
        ),
      );
    });

    testWidgets('an unbounded trail lays every step out whole', (tester) async {
      await tester.pumpRemixApp(
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FortalBreadcrumbs(
              items: [
                FortalBreadcrumbItem('Catalog'),
                FortalBreadcrumbItem('Editions'),
              ],
            ),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Editions'))
            .didExceedMaxLines,
        isFalse,
      );
    });
  });

  group('fitTrail', () {
    // Three 100px steps between 28px separators, 356px in all, with a 60px
    // floor and a 20px mark.
    const natural = [100.0, 28.0, 100.0, 28.0, 100.0];
    TrailFit fit(double available, [List<double> natural = natural]) =>
        fitTrail(natural, available, floor: 60, mark: 20);
    double used(TrailFit fit) =>
        fit.widths.fold(fit.collapsed > 0 ? 20.0 : 0.0, (sum, w) => sum + w);
    final everyWidth = [for (var width = 0.0; width <= 360; width++) width];

    test('natural widths that fit stay as they are', () {
      for (final available in [356.0, 400.0, double.infinity]) {
        expect(fit(available).widths, natural);
        expect(fit(available).collapsed, 0);
      }
    });

    test('steps take fair shares while every share reaches the floor', () {
      // 184px for the steps: the short one stays whole, the others halve
      // the rest.
      final shared = fit(240, [56, 28, 382, 28, 446]);
      expect(shared.widths, [56, 28, 64, 28, 64]);
      expect(shared.collapsed, 0);

      // 180px for the steps is the last width that gives each its floor.
      expect(fit(236).widths, [60, 28, 60, 28, 60]);
      expect(fit(236).collapsed, 0);
    });

    test('a share under the floor collapses the leading step into the '
        'mark', () {
      // 235px leaves 59.67px a step. Without the first, the mark takes 20
      // and the two that show halve 159.
      final one = fit(235);
      expect(one.collapsed, 1);
      expect(one.widths, [0, 28, 79.5, 28, 79.5]);

      // Two steps beside the mark need 196px.
      expect(fit(196).widths, [0, 28, 60, 28, 60]);
      final two = fit(195);
      expect(two.collapsed, 2);
      expect(two.widths, [0, 0, 0, 28, 100]);
    });

    test('a leading step no wider than the mark stays, ahead of the mark', () {
      // The mark in its place would take more room than the step does.
      final result = fit(170, [10, 28, 300, 28, 300]);
      expect(result.widths, [10, 28, 0, 28, 84]);
      expect(result.lead, 1);
      expect(result.collapsed, 1);

      // A wider one gives way first, as ever.
      final wider = fit(170, [30, 28, 300, 28, 300]);
      expect(wider.widths, [0, 0, 0, 28, 122]);
      expect(wider.lead, 0);
      expect(wider.collapsed, 2);
    });

    test('the current page never collapses', () {
      for (final available in everyWidth) {
        expect(fit(available).collapsed, lessThan(3), reason: '$available');
        expect(fit(available, [300]).collapsed, 0, reason: '$available');
      }
    });

    test('no step shows narrower than the floor while a step before the '
        'current page is left to collapse', () {
      for (final available in everyWidth) {
        final result = fit(available);
        if (result.collapsed == 2) continue;
        for (var step = 2 * result.collapsed; step < 5; step += 2) {
          expect(
            result.widths[step],
            greaterThanOrEqualTo(60),
            reason: 'step $step at $available',
          );
        }
      }
    });

    test('a step shorter than the floor stays whole and forces no '
        'collapse', () {
      final result = fit(300, [20, 28, 300, 28, 300]);

      expect(result.collapsed, 0);
      expect(result.widths, [20, 28, 112, 28, 112]);
    });

    test('alone with the mark, the current page takes what is left', () {
      // 90px less the mark and one separator.
      expect(fit(90).collapsed, 2);
      expect(fit(90).widths, [0, 0, 0, 28, 42]);
      // A single step has no mark to share with.
      expect(fit(40, [300]).widths, [40]);
    });

    test('the widths and the mark fit the width, until the mark and a '
        'separator alone are wider', () {
      for (final available in everyWidth) {
        final result = fit(available);
        if (available >= 48) {
          expect(
            used(result),
            lessThanOrEqualTo(available + 1e-9),
            reason: '$available',
          );
        } else {
          expect(result.widths, [0, 0, 0, 28, 0], reason: '$available');
        }
      }
    });
  });

  group('collapsing', () {
    for (final size in FortalBreadcrumbsSize.values) {
      testWidgets('${size.name} at 200% text keeps the current page and cuts '
          'no step below a glyph and an ellipsis', (tester) async {
        await tester.pumpRemixApp(_narrowTrail(size: size));

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(FortalBreadcrumbs)).width,
          lessThanOrEqualTo(200),
        );
        expect(_legible(tester, 'Mar Aberto, a print'), isTrue);
        final marked = await _markShows(tester);
        for (final label in ['Studio', 'Collection']) {
          expect(
            _legible(tester, label) || (marked && _underMark(tester, label)),
            isTrue,
            reason: '$label is cut to nothing, and no mark stands for it.',
          );
        }
      });
    }

    testWidgets('one mark stands for the leading steps that do not fit', (
      tester,
    ) async {
      // size1 has room for two steps beside the mark, size3 for one.
      await tester.pumpRemixApp(_narrowTrail(size: .size1));
      expect(await _markShows(tester), isTrue);
      expect(_underMark(tester, 'Studio'), isTrue);
      expect(_legible(tester, 'Collection'), isTrue);
      expect(
        tester.getRect(find.text('…')).right,
        lessThan(tester.getRect(find.text('Collection')).left),
      );

      await tester.pumpRemixApp(_narrowTrail(size: .size3));
      expect(await _markShows(tester), isTrue);
      for (final label in ['Studio', 'Collection']) {
        expect(_underMark(tester, label), isTrue, reason: label);
        // Under the mark a step lays out no glyph of its own.
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(label))
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: label.length),
              ),
          isEmpty,
          reason: label,
        );
      }
      final chevrons = [
        for (final element in find.byType(Icon).evaluate())
          tester.getRect(find.byElementPredicate((e) => e == element)),
      ];
      // Both steps, the mark, one chevron and the current page: the chevron
      // between the collapsed steps is gone.
      expect(tester.renderObject(_trail), _paintsParagraphs(5));
      // The chevron after the last collapsed step follows the mark.
      expect(
        chevrons.last.left,
        greaterThan(tester.getRect(find.text('…')).right),
      );
      expect(
        chevrons.last.right,
        lessThan(tester.getRect(find.text('Mar Aberto, a print')).left),
      );
    });

    testWidgets('right to left puts the mark at the right end', (tester) async {
      await tester.pumpRemixApp(
        _narrowTrail(size: .size3),
        textDirection: .rtl,
      );

      final trail = tester.getRect(find.byType(FortalBreadcrumbs));
      final mark = tester.getRect(find.text('…'));
      expect(await _markShows(tester), isTrue);
      expect(mark.right, closeTo(trail.right - 2, 1e-9));
      expect(
        tester.getRect(find.text('Mar Aberto, a print')).right,
        lessThan(mark.left),
      );
    });

    testWidgets('a step no wider than the mark stays ahead of it', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 180,
            child: RepaintBoundary(
              key: _narrowTrailKey,
              child: const FortalBreadcrumbs(
                items: [
                  FortalBreadcrumbItem('~'),
                  FortalBreadcrumbItem('Collection'),
                  FortalBreadcrumbItem('Mar Aberto, a print'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(await _markShows(tester), isTrue);
      expect(_legible(tester, '~'), isTrue);
      expect(_underMark(tester, 'Collection'), isTrue);
      expect(_legible(tester, 'Mar Aberto, a print'), isTrue);
      final home = tester.getRect(find.text('~'));
      final mark = tester.getRect(find.text('…'));
      expect(
        home.left,
        tester.getRect(find.byType(FortalBreadcrumbs)).left + 2,
      );
      expect(home.right, lessThan(mark.left));
      expect(
        mark.right,
        lessThan(tester.getRect(find.text('Mar Aberto, a print')).left),
      );
    });

    testWidgets('what a trail leaves out is no text on the page', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      // A trail that fits leaves out the mark; a collapsed one the chevron
      // between the steps under the mark.
      for (final (width, leftOut) in const [(1200.0, '…'), (200.0, null)]) {
        // From nothing, so no child keeps a size from another layout.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpRemixApp(_narrowTrail(size: .size3, width: width));

        // Every text the render tree holds with a size, shown or not.
        final paragraphs = <RenderParagraph>[];
        void collect(RenderObject node) {
          if (node is RenderParagraph && node.hasSize) paragraphs.add(node);
          node.visitChildren(collect);
        }

        collect(tester.renderObject(_trail));
        // Three steps with two chevrons, or with the mark and one chevron.
        expect(paragraphs, hasLength(5), reason: '$width');
        for (final paragraph in paragraphs) {
          final text = paragraph.text.toPlainText();
          expect(text, isNot(leftOut), reason: '$width');
          if (paragraph.didExceedMaxLines) continue;
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicWidth(double.infinity) - 1e-6,
            ),
            reason: '"$text" at $width',
          );
          expect(
            paragraph.size.height,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicHeight(paragraph.size.width) - 1e-6,
            ),
            reason: '"$text" at $width',
          );
        }
        expect(find.semantics.byLabel('…'), findsNothing, reason: '$width');
      }
      semantics.dispose();
    });

    testWidgets('a trail that fits shows no mark', (tester) async {
      await tester.pumpRemixApp(_narrowTrail(size: .size3, width: 1200));
      final trail = tester.renderObject(_trail);

      expect(_legible(tester, 'Studio'), isTrue);
      expect(await _markShows(tester), isFalse);
      // Three steps and two chevrons, and nothing else.
      expect(trail, _paintsParagraphs(5));
    });

    testWidgets('collapsed steps stay in the semantics tree, and the mark '
        'takes no press', (tester) async {
      final semantics = tester.ensureSemantics();
      var presses = 0;
      // At size1 the link is the only step under the mark, so nothing else
      // there could take the press for it.
      await tester.pumpRemixApp(
        _narrowTrail(size: .size1, onStudio: () => presses++),
      );
      expect(_underMark(tester, 'Studio'), isTrue);
      await tester.tapAt(tester.getCenter(find.text('…')));
      await tester.pump();
      expect(presses, 0);

      await tester.pumpRemixApp(
        _narrowTrail(size: .size3, onStudio: () => presses++),
      );
      expect(find.semantics.byLabel('Studio'), findsOne);
      expect(
        find.semantics.byLabel('Studio').evaluate().single,
        isSemantics(isLink: true, hasTapAction: true),
      );
      expect(find.semantics.byLabel('Collection'), findsOne);
      expect(find.semantics.byLabel('…'), findsNothing);
      semantics.dispose();
    });

    testWidgets('keyboard focus on a collapsed link rings the mark', (
      tester,
    ) async {
      final boundary = GlobalKey();
      var presses = 0;
      await tester.pumpRemixApp(
        RepaintBoundary(
          key: boundary,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: _narrowTrail(size: .size3, onStudio: () => presses++),
          ),
        ),
      );
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final origin = tester.getTopLeft(find.byKey(boundary));
      Future<Color> pixel(Offset at) async =>
          (await capturePixels(tester, boundary)).at(
            ((at.dx - origin.dx) * pixelScale).round(),
            ((at.dy - origin.dy) * pixelScale).round(),
          );
      final mark = find.text('…');
      // The ring is 2px wide, 2px out from the mark's inset box.
      final onRing =
          tester
              .getRect(
                find.ancestor(of: mark, matching: find.byType(Padding)).first,
              )
              .centerLeft -
          const Offset(3, 0);

      expect(
        (await pixel(tester.getCenter(mark))).a,
        greaterThan(0),
        reason: 'The mark paints.',
      );
      expect((await pixel(onRing)).a, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(
        (await pixel(onRing)).a,
        greaterThan(0),
        reason: 'The ring paints.',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 1);
    });
  });

  group('direction, scale and semantics', () {
    testWidgets('right to left mirrors the chevron and the order', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpRemixApp(
          const SizedBox(
            width: 600,
            child: FortalBreadcrumbs(
              items: [
                FortalBreadcrumbItem('Catalog'),
                FortalBreadcrumbItem('Editions'),
              ],
            ),
          ),
          textDirection: direction,
        );

        final flip = tester.widget<Transform>(
          find
              .ancestor(
                of: find.byType(StyledIcon),
                matching: find.byType(Transform),
              )
              .first,
        );
        final rtl = direction == TextDirection.rtl;
        expect(flip.transform.entry(0, 0), rtl ? -1 : 1);
        final catalog = tester.getRect(find.text('Catalog'));
        final editions = tester.getRect(find.text('Editions'));
        expect(
          rtl ? editions.right < catalog.left : catalog.right < editions.left,
          isTrue,
        );
      }
    });

    testWidgets('200% text in right to left stays on one line', (tester) async {
      await tester.pumpRemixApp(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 320,
            child: FortalBreadcrumbs(
              size: .size3,
              items: [
                FortalBreadcrumbItem('Studio', onPressed: () {}),
                const FortalBreadcrumbItem('Catalog'),
                const FortalBreadcrumbItem('Editions'),
              ],
            ),
          ),
        ),
        textDirection: .rtl,
      );

      expect(tester.takeException(), isNull);
      final tops = [
        for (final label in ['Studio', 'Catalog', 'Editions'])
          tester.getCenter(find.text(label)).dy,
      ];
      expect(tops.toSet(), hasLength(1));
    });

    testWidgets('chevrons are hidden; labels and the trail name read', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(
        SizedBox(
          width: 600,
          child: FortalBreadcrumbs(
            semanticLabel: 'Breadcrumbs',
            items: [
              FortalBreadcrumbItem(
                'Home',
                onPressed: () {},
                semanticLabel: 'Studio home',
              ),
              const FortalBreadcrumbItem('Editions'),
            ],
          ),
        ),
      );

      expect(find.bySemanticsLabel('Breadcrumbs'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Studio home')),
        isSemantics(isLink: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('Editions'), findsOneWidget);
      final icon = find.byType(StyledIcon);
      expect(
        find.ancestor(of: icon, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
      semantics.dispose();
    });

    testWidgets('the trail is a navigation landmark named Breadcrumb unless '
        'given a name', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final (label, expected) in const [
        (null, 'Breadcrumb'),
        ('Collection path', 'Collection path'),
      ]) {
        await tester.pumpRemixApp(
          SizedBox(
            width: 600,
            child: FortalBreadcrumbs(
              semanticLabel: label,
              items: const [
                FortalBreadcrumbItem('Catalog'),
                FortalBreadcrumbItem('Editions'),
              ],
            ),
          ),
        );

        final node = tester.getSemantics(find.bySemanticsLabel(expected));
        expect(node.getSemanticsData().role, SemanticsRole.navigation);
        // The steps stay their own nodes inside the landmark.
        expect(node.childrenCount, greaterThan(0));
        expect(find.bySemanticsLabel('Editions'), findsOneWidget);
      }
      semantics.dispose();
    });
  });

  group('render box', () {
    testWidgets('a measured baseline row lays the trail out without errors', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const SizedBox(
          width: 400,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                FortalText('Path', size: .size2),
                Expanded(
                  child: FortalBreadcrumbs(
                    items: [
                      FortalBreadcrumbItem('Catalog'),
                      FortalBreadcrumbItem('Editions'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      // The trail sits on the row's baseline by its first step; the two
      // texts share their size, so their tops line up too.
      expect(
        tester.getTopLeft(find.text('Catalog')).dy,
        tester.getTopLeft(find.text('Path')).dy,
      );
    });

    testWidgets('an empty trail in a baseline row has no baseline', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        const Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [FortalBreadcrumbs(items: [])],
        ),
      );

      expect(tester.takeException(), isNull);
      final trail = tester.renderObject<RenderBox>(_trail);
      expect(
        trail.getDryBaseline(trail.constraints, TextBaseline.alphabetic),
        isNull,
      );
      expect(tester.getSize(find.byType(FortalBreadcrumbs)), Size.zero);
    });

    testWidgets('the dry baseline matches the laid-out one', (tester) async {
      await tester.pumpRemixApp(
        const SizedBox(
          width: 300,
          child: FortalBreadcrumbs(
            size: .size3,
            items: [
              FortalBreadcrumbItem('Catalog'),
              FortalBreadcrumbItem('Editions of the year'),
            ],
          ),
        ),
      );

      final trail = tester.renderObject<RenderBox>(
        find.descendant(
          of: find.byType(FortalBreadcrumbs),
          matching: find.byWidgetPredicate(
            (widget) => widget.runtimeType.toString() == '_Trail',
          ),
        ),
      );
      // The first step's baseline, where layout put it.
      final first = tester.renderObject<RenderParagraph>(find.text('Catalog'));
      final expected =
          first.localToGlobal(Offset.zero).dy -
          trail.localToGlobal(Offset.zero).dy +
          first.getDryBaseline(first.constraints, TextBaseline.alphabetic)!;
      expect(
        trail.getDryBaseline(trail.constraints, TextBaseline.alphabetic),
        closeTo(expected, 1e-9),
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets('a trail too narrow even for its chevrons is clipped in '
          '${direction.name}', (tester) async {
        await tester.pumpRemixApp(
          const SizedBox(
            width: 20,
            child: FortalBreadcrumbs(
              items: [
                FortalBreadcrumbItem('Studio'),
                FortalBreadcrumbItem('Catalog'),
                FortalBreadcrumbItem('Editions'),
              ],
            ),
          ),
          textDirection: direction,
        );

        expect(tester.takeException(), isNull);
        final trail = find.descendant(
          of: find.byType(FortalBreadcrumbs),
          matching: find.byWidgetPredicate(
            (widget) => widget.runtimeType.toString() == '_Trail',
          ),
        );
        final box = tester.getRect(trail);
        expect(box.width, 20);
        // The chevrons and gaps alone are wider than the box...
        final chevrons = find.byType(StyledIcon);
        expect(
          chevrons.evaluate().any((element) {
            final rect = tester.getRect(
              find.byElementPredicate((e) => e == element),
            );
            return rect.left < box.left || rect.right > box.right;
          }),
          isTrue,
        );
        // ...so the trail clips its painting to its own box.
        expect(
          tester.renderObject(trail),
          paints..clipRect(rect: Offset.zero & box.size),
        );
      });
    }

    testWidgets('shares that fill the trail are not clipped', (tester) async {
      // A clip would cut the focus ring of the first step. Shares can add up
      // to the last float digit over the trail.
      for (var width = 200.0; width <= 260; width++) {
        await tester.pumpRemixApp(
          SizedBox(
            width: width,
            child: const FortalBreadcrumbs(
              items: [
                FortalBreadcrumbItem('A workspace with a long name'),
                FortalBreadcrumbItem('A collection with a long name'),
                FortalBreadcrumbItem('A current page with a longer title'),
              ],
            ),
          ),
        );
        final trail = tester.renderObject<RenderBox>(_trail);

        expect(trail.size.width, width);
        expect(
          trail,
          isNot(paints..clipRect(rect: Offset.zero & trail.size)),
          reason: '$width',
        );
      }
    });

    testWidgets('a trail that fits paints without a clip', (tester) async {
      await tester.pumpRemixApp(
        const SizedBox(
          width: 400,
          child: FortalBreadcrumbs(
            items: [
              FortalBreadcrumbItem('Catalog'),
              FortalBreadcrumbItem('Editions'),
            ],
          ),
        ),
      );

      expect(
        tester.renderObject(
          find.descendant(
            of: find.byType(FortalBreadcrumbs),
            matching: find.byWidgetPredicate(
              (widget) => widget.runtimeType.toString() == '_Trail',
            ),
          ),
        ),
        isNot(paints..clipRect()),
      );
    });
  });
}

/// Three steps in a box too narrow for them at 200% text, as the catalog's
/// truncated row is.
Widget _narrowTrail({
  required FortalBreadcrumbsSize size,
  double width = 200,
  VoidCallback? onStudio,
}) => MediaQuery(
  data: const MediaQueryData(textScaler: TextScaler.linear(2)),
  child: SizedBox(
    width: width,
    child: RepaintBoundary(
      key: _narrowTrailKey,
      child: FortalBreadcrumbs(
        size: size,
        items: [
          FortalBreadcrumbItem('Studio', onPressed: onStudio ?? () {}),
          const FortalBreadcrumbItem('Collection'),
          const FortalBreadcrumbItem('Mar Aberto, a print'),
        ],
      ),
    ),
  ),
);

final _narrowTrailKey = GlobalKey();

/// Whether the trail under [_narrowTrailKey] shows its mark: the mark is on
/// stage, and it paints.
Future<bool> _markShows(WidgetTester tester) async {
  final mark = find.text('…');
  if (mark.evaluate().isEmpty) return false;
  final at =
      tester.getCenter(mark) - tester.getTopLeft(find.byKey(_narrowTrailKey));
  final pixels = await capturePixels(tester, _narrowTrailKey);

  return pixels
          .at((at.dx * pixelScale).round(), (at.dy * pixelScale).round())
          .a >
      0;
}

/// Whether the step that reads [label] is whole, or cut with room for its
/// first glyph and an ellipsis: anything narrower paints nothing.
bool _legible(WidgetTester tester, String label) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
  final least = TextPainter(
    text: TextSpan(text: '${label[0]}…', style: paragraph.text.style),
    textDirection: TextDirection.ltr,
    textScaler: paragraph.textScaler,
  )..layout();
  addTearDown(least.dispose);

  return !paragraph.didExceedMaxLines || paragraph.size.width >= least.width;
}

Finder get _trail => find.descendant(
  of: find.byType(FortalBreadcrumbs),
  matching: find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString() == '_Trail',
  ),
);

/// Matches a render object that paints [count] runs of text, chevron glyphs
/// included, and no more.
Matcher _paintsParagraphs(int count) {
  PaintPattern runs(int count) {
    final pattern = paints;
    for (var run = 0; run < count; run++) {
      pattern.paragraph();
    }

    return pattern;
  }

  return allOf(runs(count), isNot(runs(count + 1)));
}

/// Whether the step that reads [label] sits where the mark does.
bool _underMark(WidgetTester tester, String label) =>
    tester.getRect(find.text('…')).contains(tester.getCenter(find.text(label)));

/// The resolved style of the text that reads [label].
TextStyle _textStyle(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).text.style!;
