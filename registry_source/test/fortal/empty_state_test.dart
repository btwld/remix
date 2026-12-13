import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

const _longBody =
    'Try another name or clear the filters to see every project in this '
    'workspace.';

Widget _state({
  String title = 'No projects yet',
  String body = 'Create a project to start tracking work.',
  IconData icon = RemixIcons.folder,
  Widget? action,
  String? semanticLabel,
  double width = 420,
  double window = 1024,
  TextScaler textScaler = TextScaler.noScaling,
  bool reduceMotion = false,
}) => MediaQuery(
  data: MediaQueryData(
    size: Size(window, 768),
    textScaler: textScaler,
    disableAnimations: reduceMotion,
  ),
  child: SizedBox(
    width: width,
    child: FortalEmptyState(
      icon: icon,
      title: title,
      body: body,
      action: action,
      semanticLabel: semanticLabel,
    ),
  ),
);

final _tile = find.descendant(
  of: find.byType(FortalEmptyState),
  matching: find.byType(Container),
);

BoxDecoration _tileDecoration(WidgetTester tester) =>
    tester.widget<Container>(_tile).decoration! as BoxDecoration;

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

/// Every label in the semantics tree, as assistive technology reads it.
List<String> _semanticLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);

      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );

  return labels;
}

void main() {
  group('FortalEmptyState look', () {
    testWidgets('tile, title, body and action sit on the fixed rhythm', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _state(
          action: const SizedBox(key: Key('action'), width: 80, height: 32),
        ),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      final colors = resolveFortalTokens(const FortalThemeData.light());
      final box = tester.getRect(find.byType(FortalEmptyState));
      final tile = tester.getRect(_tile);
      final title = tester.getRect(find.text('No projects yet'));
      final body = tester.getRect(
        find.text('Create a project to start tracking work.'),
      );
      final action = tester.getRect(find.byKey(const Key('action')));

      expect(box.width, 420);
      expect(tile.size, const Size.square(40));
      expect(tile.center.dx, box.center.dx);
      expect(tile.top - box.top, 40);
      expect(title.top - tile.bottom, 18);
      expect(title.height, 21);
      expect(body.top - title.bottom, 8);
      expect(action.top - body.bottom, 18);
      expect(box.bottom - action.bottom, 40);
      expect(title.center.dx, closeTo(box.center.dx, 0.5));
      expect(body.center.dx, closeTo(box.center.dx, 0.5));

      final decoration = _tileDecoration(tester);
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.color, colors.gray.scale.step(3));
      expect(
        (decoration.border! as Border).top.color,
        colors.gray.scale.step(7),
      );
      expect((decoration.border! as Border).top.width, 1);

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, RemixIcons.folder);
      expect(icon.size, 24);
      expect(icon.color, colors.gray.scale.step(11));

      final titleStyle = _paragraph(tester, 'No projects yet').text.style!;
      expect(titleStyle.fontSize, 15);
      expect(titleStyle.fontWeight, FontWeight.w500);
      expect(titleStyle.color, colors.gray.scale.step(12));
      final bodyStyle = _paragraph(
        tester,
        'Create a project to start tracking work.',
      ).text.style!;
      expect(bodyStyle.fontSize, 13);
      expect(bodyStyle.color, colors.gray.scale.step(11));
    });

    testWidgets('the folder is the default icon', (tester) async {
      await tester.pumpRemixApp(
        const FortalEmptyState(title: 'Nothing here', body: 'Add an item.'),
      );
      expect(tester.widget<Icon>(find.byType(Icon)).icon, RemixIcons.folder);
    });

    testWidgets('vertical padding is 8% of the window, from 24px to 40px', (
      tester,
    ) async {
      for (final (window, padding) in [
        (200.0, 24.0),
        (400.0, 32.0),
        (1024.0, 40.0),
      ]) {
        await tester.pumpRemixApp(_state(window: window, width: 200));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(_tile).top -
              tester.getRect(find.byType(FortalEmptyState)).top,
          padding,
          reason: 'window $window',
        );
      }
    });

    testWidgets('the body stays within 288px and 18px side padding', (
      tester,
    ) async {
      await tester.pumpRemixApp(_state(body: _longBody, width: 600));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.text(_longBody)).width,
        lessThanOrEqualTo(288),
      );

      await tester.pumpRemixApp(_state(body: _longBody, width: 200));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.text(_longBody)).width,
        lessThanOrEqualTo(200 - 36),
      );
    });

    testWidgets('balancing at 200% keeps the line count and whole words', (
      tester,
    ) async {
      const title = 'No editions found';
      const body = 'Try another title, artist, status or price.';
      await tester.pumpRemixApp(
        _state(
          title: title,
          body: body,
          width: 320,
          textScaler: const TextScaler.linear(2),
        ),
      );
      await tester.pumpAndSettle();

      for (final text in [title, body]) {
        final balanced = _paragraph(tester, text);
        final regular = TextPainter(
          text: balanced.text,
          textAlign: balanced.textAlign,
          textDirection: balanced.textDirection,
          textHeightBehavior: balanced.textHeightBehavior,
          textScaler: balanced.textScaler,
        )..layout(maxWidth: 320 - 2 * 18);
        addTearDown(regular.dispose);
        expect(balanced.textScaler.scale(13), 26);
        expect(regular.computeLineMetrics().length, greaterThan(1));
        expect(balanced.size.height, regular.height);
        expect(
          balanced.size.width,
          inInclusiveRange(regular.minIntrinsicWidth, regular.width),
        );
      }
    });

    testWidgets('the body wraps into lines of even length', (tester) async {
      await tester.pumpRemixApp(_state(body: _longBody));
      await tester.pumpAndSettle();
      final paragraph = _paragraph(tester, _longBody);
      final lines = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: _longBody.length),
          )
          .map((box) => box.right - box.left)
          .toList();

      expect(lines.length, greaterThan(1));
      // Greedy wrapping fills every line but the last and leaves it short.
      expect(
        lines.last,
        greaterThan(lines.reduce((a, b) => a > b ? a : b) / 2),
      );
      expect(paragraph.size.width, lessThan(288 - 8));
    });
  });

  group('FortalEmptyState semantics', () {
    testWidgets('the title is a level 3 heading and the body is readable on '
        'the first frame', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_state());

      final title = tester.getSemantics(
        find.bySemanticsLabel('No projects yet'),
      );
      expect(title.flagsCollection.isHeader, isTrue);
      expect(title.headingLevel, 3);
      expect(
        find.bySemanticsLabel('Create a project to start tracking work.'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('semanticLabel names the state', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_state(semanticLabel: 'Projects'));
      expect(find.bySemanticsLabel('Projects'), findsOneWidget);
      semantics.dispose();
    });

    for (final reduceMotion in [false, true]) {
      testWidgets('new copy is readable on the frame it arrives and the old '
          'copy is gone${reduceMotion ? ' under reduced motion' : ''}', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpRemixApp(_state(reduceMotion: reduceMotion));
        await tester.pumpAndSettle();
        await tester.pumpRemixApp(
          _state(
            title: 'No results',
            body: _longBody,
            reduceMotion: reduceMotion,
          ),
        );
        await tester.pump();

        final labels = _semanticLabels(tester);
        expect(labels, contains('No results'));
        expect(labels, contains(_longBody));
        expect(labels, isNot(contains('No projects yet')));
        // The old copy is still painting its way out.
        expect(find.text('No projects yet'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('No projects yet'), findsNothing);
        semantics.dispose();
      });
    }
  });

  group('FortalEmptyState motion', () {
    FortalAnimatedVisual tileVisual(WidgetTester tester) =>
        tester.widget<FortalAnimatedVisual>(
          find
              .ancestor(of: _tile, matching: find.byType(FortalAnimatedVisual))
              .first,
        );

    testWidgets('the tile settles in from 0.92 over 360ms', (tester) async {
      await tester.pumpRemixApp(_state());
      final visual = tileVisual(tester);
      expect(visual.initial, const FortalVisual(opacity: 0, scale: 0.92));
      expect(
        visual.timing,
        const FortalVisualTiming.all(
          FortalCurveTiming(FortalMotion.considered, FortalMotion.easeEnter),
        ),
      );

      double opacity() => tester
          .widget<Opacity>(
            find
                .descendant(
                  of: find.byType(FortalAnimatedVisual).first,
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      expect(opacity(), 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      expect(opacity(), inExclusiveRange(0.5, 1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(opacity(), 1);
    });

    testWidgets('the copy block springs to its new height', (tester) async {
      await tester.pumpRemixApp(_state());
      await tester.pumpAndSettle();
      final before = tester.getSize(find.byType(FortalSizeMorph)).height;

      await tester.pumpRemixApp(_state(body: _longBody));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final during = tester.getSize(find.byType(FortalSizeMorph)).height;
      await tester.pumpAndSettle();
      final after = tester.getSize(find.byType(FortalSizeMorph)).height;

      expect(after, greaterThan(before));
      // The smooth spring is 52% of the way after 100ms.
      expect((during - before) / (after - before), closeTo(0.52, 0.03));
    });

    testWidgets('under reduced motion the height jumps and the tile only '
        'fades', (tester) async {
      await tester.pumpRemixApp(_state(reduceMotion: true));
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(_state(body: _longBody, reduceMotion: true));
      await tester.pump();
      final first = tester.getSize(find.byType(FortalSizeMorph)).height;
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(FortalSizeMorph)).height, first);
    });

    testWidgets('a new icon swaps in the tile', (tester) async {
      await tester.pumpRemixApp(_state());
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(_state(icon: RemixIcons.search));
      await tester.pump();
      expect(find.byType(Icon), findsNWidgets(2));
      await tester.pumpAndSettle();
      expect(tester.widget<Icon>(find.byType(Icon)).icon, RemixIcons.search);
    });

    testWidgets('removing the state mid-change leaves nothing running', (
      tester,
    ) async {
      await tester.pumpRemixApp(_state());
      await tester.pumpRemixApp(_state(title: 'No results', body: _longBody));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpRemixApp(const SizedBox());

      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('FortalEmptyState high contrast', () {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the tile border to 3:1 and the '
          'copy holds 4.5:1 in ${mode.name}', (tester) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final page = colors.colorBackground;
        Future<Color> border({required bool highContrast}) async {
          await tester.pumpRemixApp(
            _state(),
            accent: .orla,
            mode: mode,
            highContrast: highContrast,
          );
          await tester.pumpAndSettle();

          return (_tileDecoration(tester).border! as Border).top.color;
        }

        expect(
          contrastRatio(await border(highContrast: false), page),
          lessThan(3),
        );
        expect(
          contrastRatio(await border(highContrast: true), page),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio(
            _paragraph(tester, 'No projects yet').text.style!.color!,
            page,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(
            _paragraph(
              tester,
              'Create a project to start tracking work.',
            ).text.style!.color!,
            page,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(
            tester.widget<Icon>(find.byType(Icon)).color!,
            _tileDecoration(tester).color!,
          ),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}
