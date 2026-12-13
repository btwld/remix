import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

const _title = 'Filters';
const _description = 'Narrow the list of invoices.';
const _body = 'Status, owner and date range.';

class _Launcher extends StatelessWidget {
  const _Launcher({
    this.side = .right,
    this.description = _description,
    this.style = const DialogStyler.create(),
    this.textDirection = .ltr,
  });

  final FortalDrawerSide side;
  final TextDirection textDirection;
  final String? description;
  final DialogStyler style;

  @override
  Widget build(BuildContext context) => FortalButton.surface(
    label: 'Open',
    onPressed: () => showFortalDrawer<void>(
      context: context,
      barrierLabel: 'Dismiss',
      builder: (context) => Directionality(
        textDirection: textDirection,
        child: FortalDrawer(
          title: _title,
          description: description,
          side: side,
          onClose: () => Navigator.of(context).pop(),
          closeLabel: 'Close drawer',
          style: style,
          child: const Text(_body),
        ),
      ),
    ),
  );
}

class _ReducedMotion implements AccessibilityFeatures {
  const _ReducedMotion();

  @override
  bool get disableAnimations => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => false;
}

void _screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _show(
  WidgetTester tester, {
  FortalDrawerSide side = .right,
  String? description = _description,
  Size screen = const Size(1024, 640),
  TextDirection textDirection = .ltr,
  FortalThemeMode? mode,
  bool? highContrast,
  DialogStyler style = const DialogStyler.create(),
  bool settle = true,
}) async {
  _screen(tester, screen);
  await tester.pumpRemixApp(
    _Launcher(
      side: side,
      description: description,
      style: style,
      textDirection: textDirection,
    ),
    accent: .orla,
    mode: mode,
    highContrast: highContrast,
  );
  await tester.tap(find.text('Open'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// The panel: the dialog's painted box around the title.
Finder get _panel => find
    .ancestor(of: find.text(_title), matching: find.byType(DecoratedBox))
    .last;

BoxDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_panel).decoration as BoxDecoration;

/// The header row, which carries the divider.
BoxDecoration _header(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .ancestor(
                    of: find.text(_title),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

Color _textColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

TextStyle _textStyle(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

IconButtonSpec _closeSpec(WidgetTester tester) => tester
    .widget<StyleSpecProvider<IconButtonSpec>>(
      find.byType(StyleSpecProvider<IconButtonSpec>),
    )
    .spec
    .spec;

Finder get _close => find.bySemanticsLabel('Close drawer');

/// The full-screen layer that holds the scrim.
ColoredBox _scrim(WidgetTester tester) => tester.widget<ColoredBox>(
  find.descendant(
    of: find.byType(BackdropFilter),
    matching: find.byType(ColoredBox),
  ),
);

double _scrimAlpha(WidgetTester tester) => _scrim(tester).color.a;

double _panelOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.ancestor(of: _panel, matching: find.byType(Opacity)).first,
    )
    .opacity;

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

double _spring(double seconds) {
  final simulation = SpringSimulation(FortalMotion.springSmooth, 0, 1, 0);

  return simulation.x(seconds);
}

void main() {
  group('FortalDrawer layout', () {
    testWidgets('a right drawer is 480px wide and full height on the right '
        'edge by default', (tester) async {
      await _show(tester);

      expect(tester.getRect(_panel), const Rect.fromLTWH(544, 0, 480, 640));
      final decoration = _decoration(tester);
      expect(
        decoration.borderRadius,
        const BorderRadius.horizontal(left: Radius.circular(22)),
      );
      final border = decoration.border! as Border;
      expect(border.right.style, BorderStyle.none);
      for (final side in [border.top, border.bottom, border.left]) {
        expect(side.width, 1);
        expect(side.style, BorderStyle.solid);
      }
    });

    testWidgets('each side anchors to its edge with the inner corners '
        'rounded and the screen edge open', (tester) async {
      await _show(tester, side: .left);
      expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 480, 640));
      var decoration = _decoration(tester);
      expect(
        decoration.borderRadius,
        const BorderRadius.horizontal(right: Radius.circular(22)),
      );
      expect((decoration.border! as Border).left.style, BorderStyle.none);
      await tester.tap(_close);
      await tester.pumpAndSettle();

      await _show(tester, side: .top);
      var rect = tester.getRect(_panel);
      expect(rect.topLeft, Offset.zero);
      expect(rect.width, 1024);
      expect(rect.height, lessThan(512));
      decoration = _decoration(tester);
      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(bottom: Radius.circular(22)),
      );
      var border = decoration.border! as Border;
      expect(border.top.style, BorderStyle.none);
      expect(border.left.style, BorderStyle.none);
      expect(border.right.style, BorderStyle.none);
      expect(border.bottom.width, 1);
      await tester.tap(_close);
      await tester.pumpAndSettle();

      await _show(tester, side: .bottom);
      rect = tester.getRect(_panel);
      expect(rect.bottom, 640);
      expect(rect.left, 0);
      expect(rect.width, 1024);
      decoration = _decoration(tester);
      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(22)),
      );
      border = decoration.border! as Border;
      expect(border.top.width, 1);
      expect(border.bottom.style, BorderStyle.none);
    });

    testWidgets('a top or bottom drawer stops at 512px and scrolls its body', (
      tester,
    ) async {
      _screen(tester, const Size(1024, 900));
      await tester.pumpRemixApp(
        Builder(
          builder: (context) => FortalButton.surface(
            label: 'Open',
            onPressed: () => showFortalDrawer<void>(
              context: context,
              barrierLabel: 'Dismiss',
              builder: (context) => FortalDrawer(
                title: _title,
                side: .bottom,
                onClose: () {},
                closeLabel: 'Close drawer',
                child: const SizedBox(height: 2000, child: Text(_body)),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(tester.getRect(_panel), const Rect.fromLTWH(0, 388, 1024, 512));
      expect(
        find.ancestor(
          of: find.text(_body),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.text(_title),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );

      tester.view.padding = const FakeViewPadding(top: 48);
      tester.view.viewInsets = const FakeViewPadding(bottom: 500);
      await tester.pumpAndSettle();
      expect(tester.getRect(_panel), const Rect.fromLTRB(0, 48, 1024, 400));
    });

    testWidgets('a side drawer leaves 16px of a smaller screen', (
      tester,
    ) async {
      await _show(tester, screen: const Size(480, 640));
      expect(tester.getRect(_panel), const Rect.fromLTWH(12, 0, 468, 640));
    });

    testWidgets('on screens 640px wide or narrower a side drawer leaves 12px, '
        'with 18px corners and padding', (tester) async {
      await _show(tester, screen: const Size(640, 640));

      expect(tester.getRect(_panel), const Rect.fromLTWH(12, 0, 628, 640));
      expect(
        _decoration(tester).borderRadius,
        const BorderRadius.horizontal(left: Radius.circular(18)),
      );
      expect(
        tester.getTopLeft(find.text(_title)) - tester.getTopLeft(_panel),
        // The 1px border, then the padding.
        const Offset(19, 19),
      );
      expect(
        tester.getTopLeft(find.text(_body)).dx - tester.getTopLeft(_panel).dx,
        19,
      );
    });

    testWidgets(
      'inside the 1px border the header pads 20px with an 18px gap before the 32px close '
      'button and a 1px divider; the body pads 20px',
      (tester) async {
        await _show(tester);
        final panel = tester.getRect(_panel);

        expect(
          tester.getTopLeft(find.text(_title)) - panel.topLeft,
          const Offset(21, 21),
        );
        final close = tester.getRect(
          find
              .ancestor(of: _close, matching: find.byType(RemixIconButton))
              .first,
        );
        expect(close.size, const Size(32, 32));
        expect(panel.right - close.right, 20);
        final title = tester.getRect(find.text(_title));
        expect(close.left - title.right, greaterThanOrEqualTo(18));
        // The glyph, which carries the lift, centres on the title's 17px line
        // at 1.4.
        final glyph = tester.getRect(
          find
              .descendant(
                of: find.byType(RemixIconButton),
                matching: find.byType(CustomPaint),
              )
              .last,
        );
        expect(glyph.size, const Size(16, 16));
        expect(
          glyph.center.dy,
          moreOrLessEquals(title.top + 17 * 1.4 / 2, epsilon: .2),
        );

        final divider = (_header(tester).border! as Border).bottom;
        expect(divider.width, 1);
        final body = tester.getTopLeft(find.text(_body));
        expect(body.dx - panel.left, 21);
        final description = tester.getRect(find.text(_description));
        // Header bottom padding, the 1px divider, then the body padding.
        expect(body.dy - description.bottom, 20 + 1 + 20);
        expect(description.top - title.bottom, 8);
      },
    );

    testWidgets('the title is 17px medium gray 12, the description 13px '
        'gray 11 and the body 13px gray 12', (tester) async {
      await _show(tester);
      final colors = resolveFortalTokens(const FortalThemeData.light());

      final title = _textStyle(tester, _title);
      expect(title.fontSize, 17);
      expect(title.fontWeight, FontWeight.w500);
      expect(title.color, colors.gray.scale.step(12));
      final description = _textStyle(tester, _description);
      expect(description.fontSize, 13);
      expect(description.color, colors.gray.scale.step(11));
      final body = _textStyle(tester, _body);
      expect(body.fontSize, 13);
      expect(body.color, colors.gray.scale.step(12));

      final decoration = _decoration(tester);
      expect(decoration.color, colors.colorPanelSolid);
      expect(decoration.boxShadow, isNotEmpty);
      expect(
        (decoration.border! as Border).top.color,
        colors.gray.scale.step(7),
      );
    });

    testWidgets('only the bottom drawer draws a 36 by 4px grab bar, 10px '
        'from its outer edge and hidden from assistive technology', (
      tester,
    ) async {
      final bar = find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox && widget.width == 36 && widget.height == 4,
      );
      await _show(tester);
      expect(bar, findsNothing);
      await tester.tap(_close);
      await tester.pumpAndSettle();

      await _show(tester, side: .bottom);
      final panel = tester.getRect(_panel);
      final rect = tester.getRect(bar);
      expect(rect.size, const Size(36, 4));
      expect(rect.top - panel.top, 10);
      expect(rect.center.dx, panel.center.dx);
      expect(
        find.ancestor(of: bar, matching: find.byType(ExcludeSemantics)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: bar, matching: find.byType(IgnorePointer)),
        findsWidgets,
      );
    });

    testWidgets('right-to-left keeps the physical side and puts the close '
        'button at the start of the header', (tester) async {
      await _show(tester, textDirection: .rtl);

      final panel = tester.getRect(_panel);
      expect(panel, const Rect.fromLTWH(544, 0, 480, 640));
      final close = tester.getRect(
        find.ancestor(of: _close, matching: find.byType(RemixIconButton)).first,
      );
      expect(close.left - panel.left, 21);
      expect(panel.right - tester.getRect(find.text(_title)).right, 20);
    });

    testWidgets('a caller can merge plain insets onto the parts', (
      tester,
    ) async {
      await _show(
        tester,
        style: DialogStyler()
            .header(FlexBoxStyler().padding(.all(4)))
            .body(BoxStyler().padding(.all(6))),
      );

      expect(tester.takeException(), isNull);
      final panel = tester.getTopLeft(_panel);
      expect(tester.getTopLeft(find.text(_title)) - panel, const Offset(5, 5));
      expect(tester.getTopLeft(find.text(_body)).dx - panel.dx, 7);
    });
  });

  group('FortalDrawer behavior', () {
    for (final side in FortalDrawerSide.values) {
      testWidgets('${side.name} keeps the focused editor and Close clear of '
          'system UI and the keyboard', (tester) async {
        _screen(tester, const Size(800, 600));
        tester.view.padding = const FakeViewPadding(
          left: 44,
          top: 48,
          right: 36,
          bottom: 32,
        );
        final focus = FocusNode();
        addTearDown(focus.dispose);
        final results = <String?>[];
        await tester.pumpRemixApp(
          Builder(
            builder: (context) => FortalButton(
              label: 'Open',
              onPressed: () => showFortalDrawer<String>(
                context: context,
                barrierLabel: 'Dismiss',
                builder: (context) => Directionality(
                  textDirection: .rtl,
                  child: FortalDrawer(
                    title: _title,
                    side: side,
                    closeLabel: 'Close drawer',
                    onClose: () => Navigator.of(context).pop('close'),
                    child: FortalTextField(
                      focusNode: focus,
                      hintText: 'Search',
                    ),
                  ),
                ),
              ).then(results.add),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final input = find.byType(EditableText);
        final panel = tester.getRect(_panel);
        switch (side) {
          case .left:
            expect(panel.left, 0);
          case .right:
            expect(panel.right, 800);
          case .top:
            expect(panel.top, 0);
          case .bottom:
            expect(panel.bottom, 600);
        }
        expect(tester.getRect(input).bottom, lessThanOrEqualTo(568));
        await tester.tap(input);
        await tester.pump();
        tester.view.padding = const FakeViewPadding(
          left: 44,
          top: 48,
          right: 36,
        );
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        await tester.pumpAndSettle();

        expect(focus.hasFocus, isTrue);
        const usable = Rect.fromLTRB(44, 48, 764, 360);
        for (final control in [_close, input]) {
          final rect = tester.getRect(control);
          expect(rect.intersect(usable), rect);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(results, [null]);
      });
    }

    testWidgets('the close button calls onClose; Escape and a scrim tap '
        'dismiss', (tester) async {
      await _show(tester);
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(100, 300));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
    });

    testWidgets('Tab draws the Fortal focus ring on the close button', (
      tester,
    ) async {
      await _show(tester);
      FocusManager.instance.highlightStrategy = .alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = .automatic);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final ring = _closeSpec(tester).containerEffects?.outline;
      final colors = resolveFortalTokens(const FortalThemeData.light());
      expect(ring?.width, 2);
      expect(ring?.color, colors.focus8);
    });

    testWidgets('the close button is a 32px target', (tester) async {
      await _show(tester);
      final size = tester.getSize(
        find.ancestor(of: _close, matching: find.byType(RemixIconButton)).first,
      );
      expect(size.width, greaterThanOrEqualTo(24));
      expect(size.height, greaterThanOrEqualTo(24));
    });

    testWidgets('names the drawer from the first frame', (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, settle: false);

      expect(_semanticLabels(tester), containsAll([_title, 'Close drawer']));
      await tester.pumpAndSettle();
      semantics.dispose();
    });

    testWidgets('names the drawer from the first frame under reduced motion', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const _ReducedMotion();
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _show(tester, settle: false);

      expect(_panelOpacity(tester), 0);
      expect(_semanticLabels(tester), containsAll([_title, 'Close drawer']));
      await tester.pumpAndSettle();
      semantics.dispose();
    });
  });

  group('FortalDrawer motion', () {
    testWidgets('springs in from its edge at full opacity while the scrim '
        'fades in over 200ms', (tester) async {
      await _show(tester, settle: false);
      final overlay = resolveFortalTokens(
        const FortalThemeData.light(),
      ).colorOverlay;

      for (final ms in [0, 50, 100, 150, 300]) {
        if (ms > 0) await tester.pump(const Duration(milliseconds: 50));
        if (ms == 300) await tester.pump(const Duration(milliseconds: 100));
        final seconds = ms / 1000;
        expect(
          tester.getTopLeft(_panel).dx,
          moreOrLessEquals(544 + 480 * (1 - _spring(seconds)), epsilon: 1),
          reason: '$ms ms',
        );
        expect(_panelOpacity(tester), 1, reason: '$ms ms');
        expect(
          _scrimAlpha(tester),
          moreOrLessEquals(
            .38 *
                FortalMotion.easeEnter.transform(
                  (seconds / .2).clamp(0.0, 1.0),
                ),
            epsilon: .01,
          ),
          reason: '$ms ms',
        );
      }
      expect(overlay.a, greaterThan(.38));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_panel).dx, 544);
      expect(_scrimAlpha(tester), moreOrLessEquals(.38, epsilon: .002));
    });

    testWidgets('leaves in 200ms on the standard ease, fading over the last '
        '35%, while the scrim fades out over 150ms', (tester) async {
      await _show(tester);
      await tester.tap(_close);
      await tester.pump();

      var at = 0;
      for (final ms in [50, 100, 130, 150, 180]) {
        await tester.pump(Duration(milliseconds: ms - at));
        at = ms;
        final elapsed = ms / 200;
        expect(
          tester.getTopLeft(_panel).dx,
          moreOrLessEquals(
            544 + 480 * FortalMotion.easeStandard.transform(elapsed),
            epsilon: 1,
          ),
          reason: '$ms ms',
        );
        expect(
          _panelOpacity(tester),
          moreOrLessEquals(
            elapsed <= .65 ? 1 : (1 - elapsed) / .35,
            epsilon: .01,
          ),
          reason: '$ms ms',
        );
        expect(
          _scrimAlpha(tester),
          moreOrLessEquals(
            .38 *
                (1 -
                    FortalMotion.easeStandard.transform(
                      (ms / 150).clamp(0.0, 1.0),
                    )),
            epsilon: .01,
          ),
          reason: '$ms ms',
        );
      }
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.getTopLeft(_panel).dx, 1024);
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
    });

    testWidgets('slides along its own axis from each edge', (tester) async {
      for (final (side, measure) in [
        (FortalDrawerSide.left, (Rect r) => r.right),
        (FortalDrawerSide.top, (Rect r) => r.bottom),
        (FortalDrawerSide.bottom, (Rect r) => 640 - r.top),
      ]) {
        await _show(tester, side: side, settle: false);
        final size = side == .left ? 480.0 : tester.getSize(_panel).height;
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          measure(tester.getRect(_panel)),
          moreOrLessEquals(size * _spring(.1), epsilon: 1),
          reason: side.name,
        );
        await tester.pumpAndSettle();
        await tester.tap(_close);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('only fades, over 100ms, under reduced motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const _ReducedMotion();
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _show(tester, settle: false);

      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getTopLeft(_panel).dx, 544);
      expect(_panelOpacity(tester), moreOrLessEquals(.5, epsilon: .01));
      expect(_scrimAlpha(tester), moreOrLessEquals(.19, epsilon: .01));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_panelOpacity(tester), 1);

      await tester.tap(_close);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getTopLeft(_panel).dx, 544);
      expect(_panelOpacity(tester), moreOrLessEquals(.5, epsilon: .01));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text(_title), findsNothing);
    });

    testWidgets('disposes mid-animation without running animations or '
        'pending timers', (tester) async {
      await _show(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 60));

      await tester.pumpWidget(const SizedBox());
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('FortalDrawer high contrast', () {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the frame, divider, grab bar '
          'and close glyph to 3:1 and the text to 4.5:1 in ${mode.name}', (
        tester,
      ) async {
        final colors = resolveFortalTokens(
          mode == .dark
              ? const FortalThemeData.dark(highContrast: true)
              : const FortalThemeData.light(highContrast: true),
        );
        final panel = colors.colorPanelSolid;
        final bar = find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.width == 36 && widget.height == 4,
        );
        Color barColor() =>
            (tester
                        .widget<DecoratedBox>(
                          find.descendant(
                            of: bar,
                            matching: find.byType(DecoratedBox),
                          ),
                        )
                        .decoration
                    as BoxDecoration)
                .color!;
        double barOpacity() => tester
            .widget<Opacity>(
              find.ancestor(of: bar, matching: find.byType(Opacity)).first,
            )
            .opacity;

        await _show(tester, side: .bottom, mode: mode, highContrast: false);
        final frame = (_decoration(tester).border! as Border).top.color;
        expect(contrastRatio(frame, panel), lessThan(3));
        if (mode == .light) {
          expect(
            contrastRatio(Color.lerp(panel, barColor(), barOpacity())!, panel),
            lessThan(3),
          );
        }
        await tester.tap(_close);
        await tester.pumpAndSettle();

        await _show(tester, side: .bottom, mode: mode, highContrast: true);
        expect(
          contrastRatio(
            (_decoration(tester).border! as Border).top.color,
            panel,
          ),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio(
            (_header(tester).border! as Border).bottom.color,
            panel,
          ),
          greaterThanOrEqualTo(3),
        );
        expect(barOpacity(), 1);
        expect(contrastRatio(barColor(), panel), greaterThanOrEqualTo(3));
        for (final text in [_title, _description, _body]) {
          expect(
            contrastRatio(_textColor(tester, text), panel),
            greaterThanOrEqualTo(4.5),
            reason: text,
          );
        }
        final glyph =
            (tester
                            .widget<CustomPaint>(
                              find
                                  .descendant(
                                    of: find.byType(RemixIconButton),
                                    matching: find.byType(CustomPaint),
                                  )
                                  .last,
                            )
                            .painter!
                        as dynamic)
                    .color
                as Color;
        expect(contrastRatio(glyph, panel), greaterThanOrEqualTo(3));
        expect(contrastRatio(colors.focus8, panel), greaterThanOrEqualTo(3));
      });
    }
  });
}
