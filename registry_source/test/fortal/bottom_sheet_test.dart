import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';
import '../vanilla/support.dart' show contrastRatio;

const _screen = Size(800, 600);
const _panelKey = Key('sheet');
const _short = 'Departs 09:10 from Santa Apolonia.';

class _Opener extends StatelessWidget {
  const _Opener({this.highContrast = false, this.long = false});

  final bool highContrast;
  final bool long;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => showFortalBottomSheet<void>(
      context: context,
      barrierLabel: 'Dismiss',
      builder: (context) => FortalBottomSheet(
        key: _panelKey,
        highContrast: highContrast,
        title: 'Trip details',
        description: 'Lisbon to Porto, Friday',
        onClose: () => Navigator.pop(context),
        closeLabel: 'Close',
        child: long
            ? Column(
                children: [for (var i = 0; i < 40; i++) Text('$_short $i')],
              )
            : const Text(_short),
      ),
    ),
    child: const SizedBox(width: 120, height: 40, child: Text('Open sheet')),
  );
}

Future<void> _open(
  WidgetTester tester, {
  Size screen = _screen,
  FortalThemeMode mode = .light,
  bool? themeHighContrast,
  bool highContrast = false,
  bool long = false,
  bool reduceMotion = false,
  bool settle = true,
}) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpRemixApp(
    MediaQuery(
      data: MediaQueryData(size: screen, disableAnimations: reduceMotion),
      child: _Opener(highContrast: highContrast, long: long),
    ),
    accent: .orla,
    mode: mode,
    highContrast: themeHighContrast,
  );
  await tester.tap(find.text('Open sheet'));
  await tester.pump();
  if (settle) await tester.pumpAndSettle();
}

Rect _panel(WidgetTester tester) => tester.getRect(find.byKey(_panelKey));

BottomSheetSpec _spec(WidgetTester tester) =>
    tester.resolvedSpecOf<BottomSheetSpec>(find.text('Trip details'));

Color _token(WidgetTester tester, ColorToken token) =>
    token.resolve(tester.element(find.text('Trip details')));

BoxDecoration _decoration(StyleSpec<BoxSpec> box) =>
    box.spec.decoration! as BoxDecoration;

/// The scrim is the full-screen translucent ColoredBox under the sheet.
Color _scrim(WidgetTester tester) => tester
    .widgetList<ColoredBox>(find.byType(ColoredBox))
    .firstWhere(
      (box) =>
          box.color.a < 1 &&
          tester.getSize(find.byWidget(box)) == tester.view.physicalSize,
    )
    .color;

Finder get _close => find
    .descendant(
      of: find.byType(RemixIconButton),
      matching: find.byType(CustomPaint),
    )
    .last;

double _smooth(double ms) {
  final w = math.sqrt(FortalMotion.springSmooth.stiffness);
  final t = ms / 1000;
  return 1 - (1 + w * t) * math.exp(-w * t);
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('the focused editor stays above the keyboard at ${scale}x', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final focus = FocusNode();
      final text = TextEditingController();
      addTearDown(focus.dispose);
      addTearDown(text.dispose);
      await tester.pumpRemixApp(
        Builder(
          builder: (context) => GestureDetector(
            onTap: () => showFortalBottomSheet<void>(
              context: context,
              barrierLabel: 'Dismiss',
              builder: (context) => FortalBottomSheet(
                key: _panelKey,
                title: 'Delivery address',
                description:
                    'Enter your address and the delivery instructions.',
                closeLabel: 'Close',
                onClose: () => Navigator.pop(context),
                child: EditableText(
                  focusNode: focus,
                  controller: text,
                  style: const TextStyle(fontSize: 16),
                  cursorColor: const Color(0xff222222),
                  backgroundCursorColor: const Color(0xffeeeeee),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final field = find.byType(EditableText);
      await tester.enterText(field, 'Main Street');
      await tester.pumpAndSettle();
      final editor = tester.state<EditableTextState>(field);

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_panel(tester).bottom, closeTo(268, .5));
      final viewport = tester.getRect(find.byType(SingleChildScrollView));
      expect(viewport.height, greaterThan(0));
      final bounds = tester.getRect(field);
      expect(bounds.top, greaterThanOrEqualTo(viewport.top));
      expect(bounds.bottom, lessThanOrEqualTo(viewport.bottom));
      expect(focus.hasPrimaryFocus, isTrue);
      expect(tester.state<EditableTextState>(field), same(editor));

      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(_panel(tester).bottom, closeTo(568, .5));
      expect(tester.state<EditableTextState>(field), same(editor));
      expect(text.text, 'Main Street');
    });
  }

  testWidgets('the default cell: a 576px panel resting at 45% height', (
    tester,
  ) async {
    await _open(tester);
    final panel = _panel(tester);
    expect(panel.width, 576);
    expect(panel.center.dx, _screen.width / 2);
    expect(panel.bottom, _screen.height);
    expect(panel.height, _screen.height * .45);

    final spec = _spec(tester);
    final frame = _decoration(spec.container);
    final border = frame.border! as Border;
    expect(frame.color, _token(tester, FortalTokens.colorPanelSolid));
    expect(border.top.color, _token(tester, FortalTokens.gray7));
    expect(border.top.width, 1);
    expect(border.left, border.top);
    expect(border.right, border.top);
    expect(border.bottom, BorderSide.none);
    expect(
      frame.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(24)),
    );
    expect(frame.boxShadow, isNotEmpty);

    expect(spec.handle.spec.constraints?.maxWidth, 36);
    expect(spec.handle.spec.constraints?.maxHeight, 5);
    expect(_decoration(spec.handle).borderRadius, BorderRadius.circular(2.5));
    expect(_decoration(spec.handle).color, _token(tester, FortalTokens.gray8));
    final body = DefaultTextStyle.of(tester.element(find.text(_short))).style;
    expect(body.fontSize, 13);
    expect(body.color, _token(tester, FortalTokens.gray12));
    expect(spec.title.spec.style!.fontSize, 17);
    expect(spec.title.spec.style!.fontWeight, FontWeight.w500);
    expect(spec.description.spec.style!.fontSize, 13);
    expect(
      spec.description.spec.style!.color,
      _token(tester, FortalTokens.gray11),
    );
  });

  testWidgets(
    'the header and body sit 18px inside the frame, 16px on narrow screens',
    (tester) async {
      for (final (width, inset) in [(800.0, 18.0), (600.0, 16.0)]) {
        await _open(tester, screen: Size(width, 600));
        // Insets count from inside the 1px frame.
        final panel = _panel(tester).deflate(1);
        expect(
          tester.getTopLeft(find.text('Trip details')).dx - panel.left,
          inset,
        );
        expect(tester.getTopLeft(find.text(_short)).dx - panel.left, inset);
        // The close button reaches 6px into the end padding.
        expect(
          panel.right - tester.getRect(find.byType(RemixIconButton)).right,
          inset - 6,
        );
        Navigator.of(tester.element(find.byKey(_panelKey))).pop();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets('the sheet and the dim rise together on the smooth spring', (
    tester,
  ) async {
    await _open(tester, settle: false);
    await tester.pump(const Duration(milliseconds: 100));
    final rest = _screen.height * .45;
    final hidden = 1 - _smooth(100);
    expect(
      _panel(tester).top,
      moreOrLessEquals(
        _screen.height - rest + hidden * (rest + 40),
        epsilon: .5,
      ),
    );
    expect(
      _scrim(tester).a,
      moreOrLessEquals(.34 * .78 * _smooth(100), epsilon: .005),
    );

    await tester.pumpAndSettle();
    expect(
      _scrim(tester),
      const Color(0xFF0D0D0D).withValues(alpha: .34 * .78),
    );

    Navigator.of(tester.element(find.byKey(_panelKey))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      _panel(tester).top,
      moreOrLessEquals(
        _screen.height - rest + _smooth(100) * (rest + 40),
        epsilon: .5,
      ),
    );
  });

  testWidgets('dark mode dims with black at 52%', (tester) async {
    await _open(tester, mode: .dark);
    expect(
      _scrim(tester),
      const Color(0xFF000000).withValues(alpha: .52 * .78),
    );
  });

  testWidgets('closing during entry keeps the sheet and dim in sync', (
    tester,
  ) async {
    await _open(tester, settle: false);
    await tester.pump(const Duration(milliseconds: 100));
    final top = _panel(tester).top;
    final dim = _scrim(tester).a;

    Navigator.of(tester.element(find.byKey(_panelKey))).pop();
    await tester.pump();
    expect(_panel(tester).top, closeTo(top, 1));
    expect(_scrim(tester).a, closeTo(dim, .005));
    await tester.pumpAndSettle();
    expect(find.byKey(_panelKey), findsNothing);
  });

  for (final reduceMotion in [false, true]) {
    testWidgets(
      'named from the first frame${reduceMotion ? ' under reduced motion' : ''}',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await _open(tester, reduceMotion: reduceMotion, settle: false);
        expect(find.semantics.byLabel('Trip details'), findsWidgets);
        expect(find.semantics.byLabel(_short), findsOne);
        if (reduceMotion) expect(_panel(tester).bottom, _screen.height);
        semantics.dispose();
      },
    );
  }

  testWidgets('the close button is quiet until pointed at or pressed', (
    tester,
  ) async {
    await _open(tester);
    final close = find.bySemanticsLabel('Close');
    final rest = tester.resolvedSpecOf<IconButtonSpec>(_close);
    expect(tester.getSize(close), const Size(32, 32));
    expect(rest.icon.spec.color, _token(tester, FortalTokens.gray10));
    expect(rest.icon.spec.size, 16);

    final mouse = await tester.createGesture(kind: .mouse);
    await mouse.addPointer(location: tester.getCenter(close));
    await tester.pumpAndSettle();
    expect(
      tester.resolvedSpecOf<IconButtonSpec>(_close).icon.spec.color,
      _token(tester, FortalTokens.gray12),
    );
    await mouse.removePointer();
  });

  testWidgets('Tab draws the Fortal focus ring on the close button', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await _open(tester);
    expect(
      tester.resolvedSpecOf<IconButtonSpec>(_close).containerEffects?.outline,
      isNull,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final outline = tester
        .resolvedSpecOf<IconButtonSpec>(_close)
        .containerEffects!
        .outline;
    expect(outline.color, _token(tester, FortalTokens.focus8));
    expect(outline.width, 2);
  });

  testWidgets('the header line shows only while the body is scrolled', (
    tester,
  ) async {
    await _open(tester, long: true);
    expect(_panel(tester).height, _screen.height * .92);
    expect(_decoration(_spec(tester).divider).color!.a, 0);

    tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(40);
    await tester.pumpAndSettle();
    expect(
      _decoration(_spec(tester).divider).color,
      _token(tester, FortalTokens.gray7),
    );
  });

  // The header's own inset is a directional modifier, because its end side
  // differs; plain box insets and plain body modifiers must still merge.
  testWidgets('a caller can merge plain insets onto the parts', (tester) async {
    await tester.pumpRemixApp(
      FortalBottomSheet(
        key: _panelKey,
        title: 'Trip details',
        description: 'Lisbon to Porto, Friday',
        onClose: () {},
        closeLabel: 'Close',
        style: BottomSheetStyler()
            .padding(.all(4))
            .handle(BoxStyler().margin(.all(3)).padding(.all(1)))
            .header(FlexBoxStyler().padding(.all(8)).margin(.all(2)))
            .description(TextStyler().wrap(.padding(EdgeInsetsMix.all(1))))
            .divider(BoxStyler().margin(.all(1)))
            .body(
              BoxStyler()
                  .padding(.all(8))
                  .margin(.all(2))
                  .wrap(.padding(EdgeInsetsMix.all(5))),
            ),
        child: const Text(_short),
      ),
      accent: .orla,
    );

    expect(tester.takeException(), isNull);
    expect(_spec(tester).body.spec.padding, const EdgeInsets.all(8));
  });

  for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
    testWidgets(
      '${mode.name}: text and marks hold their contrast on the panel',
      (tester) async {
        await _open(tester, mode: mode);
        final spec = _spec(tester);
        final panel = _token(tester, FortalTokens.colorPanelSolid);
        expect(
          contrastRatio(spec.title.spec.style!.color!, panel),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(spec.description.spec.style!.color!, panel),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(
            DefaultTextStyle.of(tester.element(find.text(_short))).style.color!,
            panel,
          ),
          greaterThanOrEqualTo(4.5),
        );
        final close = tester.resolvedSpecOf<IconButtonSpec>(_close);
        expect(
          contrastRatio(close.icon.spec.color!, panel),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio(_token(tester, FortalTokens.focus8), panel),
          greaterThanOrEqualTo(3),
        );
      },
    );

    testWidgets(
      '${mode.name}: high contrast lifts the frame, handle and line to 3:1',
      (tester) async {
        for (final viaTheme in [false, true]) {
          await _open(
            tester,
            mode: mode,
            long: true,
            highContrast: !viaTheme,
            themeHighContrast: viaTheme ? true : null,
          );
          tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position
              .jumpTo(40);
          await tester.pumpAndSettle();
          final spec = _spec(tester);
          final panel = _token(tester, FortalTokens.colorPanelSolid);
          final reason = viaTheme ? 'theme switch' : 'family flag';
          final frame =
              (_decoration(spec.container).border! as Border).top.color;
          expect(
            contrastRatio(frame, panel),
            greaterThanOrEqualTo(3),
            reason: reason,
          );
          expect(
            contrastRatio(_decoration(spec.handle).color!, panel),
            greaterThanOrEqualTo(3),
            reason: reason,
          );
          expect(
            contrastRatio(_decoration(spec.divider).color!, panel),
            greaterThanOrEqualTo(3),
            reason: reason,
          );
          expect(
            contrastRatio(spec.description.spec.style!.color!, panel),
            greaterThanOrEqualTo(4.5),
            reason: reason,
          );
          Navigator.of(tester.element(find.byKey(_panelKey))).pop();
          await tester.pumpAndSettle();
        }
      },
    );
  }
}
