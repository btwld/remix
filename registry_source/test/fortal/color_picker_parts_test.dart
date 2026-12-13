import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' show AlertDialog, MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart'
    show NakedAreaSliderTrack, NakedRadio, NakedRadioGroup;
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/test_helpers.dart';
import '../vanilla/support.dart' show contrastRatio;

const _blue = Color(0xFF2F6BFF);
const _swatches = [_blue, Color(0xFF16A34A)];
final _boundary = GlobalKey();

/// The whole panel: every optional part on, the color owned here.
class _Full extends StatefulWidget {
  const _Full({
    super.key,
    this.highContrast = false,
    this.color = _blue,
    this.swatches = _swatches,
    this.log,
  });

  final bool highContrast;
  final Color color;
  final List<Color> swatches;
  final List<String>? log;

  @override
  State<_Full> createState() => _FullState();
}

class _FullState extends State<_Full> {
  late HSVColor value = HSVColor.fromColor(widget.color);

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: RepaintBoundary(
      key: _boundary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FortalColorPicker(
          semanticLabel: 'Accent color',
          highContrast: widget.highContrast,
          value: value,
          onChanged: (next) => setState(() => value = next),
          swatches: widget.swatches,
          header: (context, value) => FortalColorPickerHeader(
            color: value.toColor(),
            highContrast: widget.highContrast,
            onDone: () => widget.log?.add('done'),
          ),
          details: (context, value) => FortalColorPickerContrast(
            color: value.toColor(),
            highContrast: widget.highContrast,
          ),
          swatchesLeading: (context, value) => FortalColorPickerAddSwatch(
            highContrast: widget.highContrast,
            onPressed: () => widget.log?.add('add'),
          ),
        ),
      ),
    ),
  );
}

class _Popover extends StatefulWidget {
  const _Popover({
    this.highContrast = false,
    this.color = _blue,
    this.log,
    this.style = const ColorPickerStyler.create(),
  });

  final bool highContrast;
  final Color color;
  final List<String>? log;
  final ColorPickerStyler style;

  @override
  State<_Popover> createState() => _PopoverState();
}

class _PopoverState extends State<_Popover> {
  late HSVColor value = HSVColor.fromColor(widget.color);

  String get _hex => RemixColorPicker.formatHex(value.toColor());

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: RepaintBoundary(
      key: _boundary,
      child: Container(
        // The page under the trigger, so the ring is read against it.
        color: FortalTokens.colorBackground.resolve(context),
        padding: const EdgeInsets.all(20),
        child: FortalColorPickerPopover(
          highContrast: widget.highContrast,
          style: widget.style,
          value: value,
          onChanged: (next) {
            setState(() => value = next);
            widget.log?.add('changed $_hex');
          },
          swatches: _swatches,
          onAddSwatch: () => widget.log?.add('add $_hex'),
        ),
      ),
    ),
  );
}

final _panel = find.byType(FortalColorPicker);
final _header = find.byType(FortalColorPickerHeader);
final _contrast = find.byType(FortalColorPickerContrast);
final _add = find.byType(FortalColorPickerAddSwatch);
final _done = find.widgetWithIcon(RemixIconButton, RemixIcons.check);
final _trigger = find.bySemanticsLabel('Color, #2F6BFF');
Finder _chipIn(Finder part) => find.descendant(
  of: part,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.size == const Size.square(32),
  ),
);

/// [ink] as it shows over [surface], within the rounding of one 8-bit step.
Matcher _shows(Color ink, Color surface) {
  final expected = Color.alphaBlend(ink, surface);

  return predicate<Color>(
    (actual) =>
        (actual.r - expected.r).abs() < 0.01 &&
        (actual.g - expected.g).abs() < 0.01 &&
        (actual.b - expected.b).abs() < 0.01,
    'shows $expected',
  );
}

/// A [Text] showing [text]. Unlike `find.text` it skips the hex input.
Finder _text(String text) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == text);

Color _token(WidgetTester tester, ColorToken token) =>
    token.resolve(tester.element(find.byKey(_boundary)));

Color _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(_text(text)).style!.color!;

Future<Color> _pixel(WidgetTester tester, Offset global) async {
  final boundary =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final local = boundary.globalToLocal(global);
  late Color color;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    final offset = (local.dy.floor() * image.width + local.dx.floor()) * 4;
    color = Color.fromARGB(
      bytes.getUint8(offset + 3),
      bytes.getUint8(offset),
      bytes.getUint8(offset + 1),
      bytes.getUint8(offset + 2),
    );
    image.dispose();
  });

  return color;
}

/// The pixel in the middle of Fortal's ring: 3px outside [rect]'s left edge.
Future<Color> _ringPixel(WidgetTester tester, Rect rect) =>
    _pixel(tester, rect.centerLeft - const Offset(3, 0));

void _useKeyboardHighlight() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

Future<void> _tabTo(WidgetTester tester, bool Function() reached) async {
  for (var i = 0; i < 12 && !reached(); i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
  expect(reached(), isTrue);
}

bool _focused(WidgetTester tester, String label) =>
    tester
        .getSemantics(find.bySemanticsLabel(label))
        .getSemanticsData()
        .flagsCollection
        .isFocused ==
    ui.Tristate.isTrue;

void main() {
  testWidgets('the standalone readout fits a stock AlertDialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FortalTheme(
        child: MaterialApp(
          home: AlertDialog(content: FortalColorPickerContrast(color: _blue)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(_contrast).contains(tester.getCenter(_text('AA large'))),
      isTrue,
    );
  });

  for (final width in [304.0, 180.0]) {
    testWidgets('an inline picker measures its readout under IntrinsicHeight '
        'at ${width.toInt()}px', (tester) async {
      await tester.pumpRemixApp(
        SizedBox(
          width: width,
          child: IntrinsicHeight(
            child: FortalColorPicker(
              value: HSVColor.fromColor(_blue),
              details: (context, value) =>
                  FortalColorPickerContrast(color: value.toColor()),
            ),
          ),
        ),
        accent: .orla,
        textDirection: TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
      final readout = tester.renderObject<RenderBox>(_contrast);
      expect(readout.getDryLayout(readout.constraints), readout.size);
      expect(
        readout.getMaxIntrinsicHeight(readout.size.width),
        readout.size.height,
      );
      final ratio = tester.getRect(_text('<4.5:1'));
      final grade = tester.getRect(_text('AA large'));
      expect(grade.intersect(tester.getRect(_contrast)), grade);
      expect(grade.left, lessThan(ratio.left));
      if (width == 180) {
        expect(grade.top, greaterThanOrEqualTo(ratio.bottom));
      } else {
        expect(grade.center.dy, closeTo(ratio.center.dy, 1));
      }
    });
  }

  testWidgets('the full cell: header, readout and add button sit on the '
      "panel's 14px grid", (tester) async {
    await tester.pumpRemixApp(const _Full(), accent: .orla);
    await tester.pumpAndSettle();

    final panel = tester.getRect(_panel);
    Rect at(Finder finder) => tester.getRect(finder).shift(-panel.topLeft);
    final area = at(find.byType(NakedAreaSliderTrack));
    final input = at(
      find
          .ancestor(
            of: find.byType(EditableText),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final sample = at(
      find.ancestor(of: _text('Aa'), matching: find.byType(Container)).first,
    );
    final add = at(find.descendant(of: _add, matching: _iconButton));
    final first = at(find.bySemanticsLabel('#2F6BFF'));

    expect(panel.size, const Size(304, 432));
    expect(at(_chipIn(_header)), const Rect.fromLTWH(7, 7, 32, 32));
    expect(at(_done), const Rect.fromLTWH(265, 7, 32, 32));
    expect(at(_text('Color')).left, 49);
    expect(area, const Rect.fromLTWH(15, 53, 274, 164));
    expect(input.left, 15);
    expect(input.right, 289);
    expect(sample, Rect.fromLTWH(15, input.bottom + 14, 36, 28));
    expect(at(_text('<4.5:1')).left, sample.right + 10);
    expect(at(_text('AA large')).right, 289 - 8);
    expect(add, Rect.fromLTWH(15, sample.bottom + 15, 30, 30));
    expect(first.left, add.right + 6);
    expect(first.center.dy, add.center.dy);
    expect(panel.height - add.bottom, 16);
  });

  testWidgets('header and readout text: sizes, weights and token colors', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Full(), accent: .orla);
    await tester.pumpAndSettle();
    TextStyle style(String text) => tester.widget<Text>(_text(text)).style!;
    final gray11 = _token(tester, FortalTokens.gray11);
    final gray12 = _token(tester, FortalTokens.gray12);

    expect(style('Color').fontSize, 12);
    expect(style('Color').color, gray11);
    expect(style('#2F6BFF').fontSize, 13);
    expect(style('#2F6BFF').fontWeight, FontWeight.w500);
    expect(style('#2F6BFF').color, gray12);
    expect(style('#2F6BFF').fontFeatures, const [FontFeature.tabularFigures()]);
    expect(style('Aa').color, _blue);
    expect(style('<4.5:1').fontSize, 13);
    expect(style('<4.5:1').color, gray12);
    expect(style('against background').fontSize, 12);
    expect(style('against background').color, gray11);
    expect(style('AA large').fontWeight, FontWeight.w500);

    final icon = tester.widget<Icon>(
      find.descendant(of: _done, matching: find.byType(Icon)),
    );
    expect(icon.size, 18);
    expect(icon.color, gray11);
    final plus = tester.widget<Icon>(
      find.descendant(of: _add, matching: find.byType(Icon)),
    );
    expect(plus.size, 16);
    expect(plus.color, gray11);
    expect(_chipIn(_header), paints..circle(color: const Color(0x1A000000)));
    expect(
      _add,
      paints..path(color: _token(tester, FortalTokens.gray8), strokeWidth: 1),
    );
  });

  // Each pair rounds to the same two decimal places on white, but only
  // the second color meets the threshold.
  for (final (color, text, announcement) in [
    (const Color(0xFF959594), '<3.0:1', 'below 3.00 to 1, fails'),
    (const Color(0xFF979497), '3.00:1', '3.00 to 1, passes AA large'),
    (_blue, '<4.5:1', 'below 4.50 to 1, passes AA large'),
    (const Color(0xFF757778), '4.50:1', '4.50 to 1, passes AA'),
    (const Color(0xFF5A5957), '<7.0:1', 'below 7.00 to 1, passes AA'),
    (const Color(0xFF575A55), '7.00:1', '7.00 to 1, passes AAA'),
  ]) {
    testWidgets('contrast at the grade boundary shows and announces $text', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        FortalColorPickerContrast(color: color),
        accent: .orla,
        textDirection: TextDirection.rtl,
      );
      expect(_text(text), findsOneWidget);
      expect(
        tester.renderObject<RenderParagraph>(_text(text)).textDirection,
        TextDirection.ltr,
      );
      expect(find.semantics.byLabel('Contrast $announcement'), findsOne);
    });
  }

  testWidgets('custom contrast labels receive the unrounded ratio', (
    tester,
  ) async {
    final exact = FortalColorPickerContrast.ratioOf(
      _blue,
      const Color(0xFFFFFFFF),
    );
    await tester.pumpRemixApp(
      FortalColorPickerContrast(
        color: _blue,
        semanticLabel: (ratio, grade) => '${grade.label} $ratio',
      ),
      accent: .orla,
    );
    expect(find.semantics.byLabel('AA large $exact'), findsOne);
  });

  testWidgets('the grade follows the WCAG thresholds and takes its tone', (
    tester,
  ) async {
    expect(FortalColorPickerGrade.of(7), FortalColorPickerGrade.aaa);
    expect(FortalColorPickerGrade.of(6.99), FortalColorPickerGrade.aa);
    expect(FortalColorPickerGrade.of(4.5), FortalColorPickerGrade.aa);
    expect(FortalColorPickerGrade.of(4.49), FortalColorPickerGrade.aaLarge);
    expect(FortalColorPickerGrade.of(3), FortalColorPickerGrade.aaLarge);
    expect(FortalColorPickerGrade.of(2.99), FortalColorPickerGrade.fails);
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    expect(FortalColorPickerContrast.ratioOf(black, white), closeTo(21, 1e-9));
    expect(FortalColorPickerContrast.ratioOf(white, white), 1);
    // Half-opaque black over white shows as mid gray, not as black.
    expect(
      FortalColorPickerContrast.ratioOf(const Color(0x80000000), white),
      closeTo(contrastRatio(const Color(0xFF7F7F7F), white), 0.05),
    );

    for (final (color, ratio, grade, token, tint) in [
      (black, '21.00:1', 'AAA', FortalTokens.success, 0.14),
      (const Color(0xFF767676), '4.54:1', 'AA', FortalTokens.success, 0.14),
      (_blue, '<4.5:1', 'AA large', FortalTokens.warning, 0.16),
      (white, '1.00:1', 'Fails', FortalTokens.error8, 0.12),
    ]) {
      await tester.pumpRemixApp(
        _Full(key: ValueKey(color), color: color),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      final tone = _token(tester, token);

      expect(_text(ratio), findsOneWidget);
      expect(_textColor(tester, grade), tone);
      final pill = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: _text(grade),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        (pill.decoration! as ShapeDecoration).color,
        tone.withValues(alpha: tint),
      );
      expect(tester.getSize(find.byWidget(pill)).height, 22);
    }
  });

  testWidgets('Done and add report a press and keep no swatches', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpRemixApp(_Full(log: log), accent: .orla);
    await tester.pumpAndSettle();

    await tester.tap(_done);
    await tester.tap(_add);
    await tester.pumpAndSettle();
    expect(log, ['done', 'add']);
    expect(
      find.descendant(
        of: find.byType(NakedRadioGroup<int>),
        matching: find.byType(NakedRadio<int>),
      ),
      findsNWidgets(_swatches.length),
    );
  });

  testWidgets('every part is named from the first frame, with and without '
      'reduced motion', (tester) async {
    for (final reduced in [false, true]) {
      final handle = tester.ensureSemantics();
      await tester.pumpRemixApp(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: _Full(key: ValueKey(reduced)),
        ),
        accent: .orla,
      );
      SemanticsData data(String label) =>
          find.semantics.byLabel(label).evaluate().single.getSemanticsData();

      expect(find.semantics.byLabel('Color\n#2F6BFF'), findsOne);
      expect(data('Done').flagsCollection.isButton, isTrue);
      expect(data('Done').hasAction(ui.SemanticsAction.tap), isTrue);
      expect(data('Save color').flagsCollection.isButton, isTrue);
      expect(
        find.semantics.byLabel('Contrast below 4.50 to 1, passes AA large'),
        findsOne,
      );
      // The readout is one sentence, not its four parts.
      expect(find.semantics.byLabel('<4.5:1'), findsNothing);
      expect(find.semantics.byLabel('Aa'), findsNothing);
      // The add button is beside the swatch group, not one of its choices.
      expect(
        find.semantics.descendant(
          of: find.semantics.byLabel('Swatches'),
          matching: find.semantics.byLabel('Save color'),
        ),
        findsNothing,
      );
      handle.dispose();
    }
  });

  testWidgets('keyboard focus rings Done and the add button; a press does '
      'not', (tester) async {
    _useKeyboardHighlight();
    final handle = tester.ensureSemantics();
    await tester.pumpRemixApp(const _Full(), accent: .orla);
    await tester.pumpAndSettle();
    final focus = _token(tester, FortalTokens.focus8);
    final panel = _token(tester, FortalTokens.colorPanelSolid);
    final done = tester.getRect(_done);
    final add = tester.getRect(
      find.descendant(of: _add, matching: _iconButton),
    );

    expect(await _ringPixel(tester, done), panel);
    await _tabTo(tester, () => _focused(tester, 'Done'));
    expect(await _ringPixel(tester, done), _shows(focus, panel));
    expect(await _ringPixel(tester, add), panel);

    await _tabTo(tester, () => _focused(tester, 'Save color'));
    expect(await _ringPixel(tester, add), _shows(focus, panel));
    expect(await _ringPixel(tester, done), panel);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await tester.tap(_done);
    await tester.pumpAndSettle();
    expect(await _ringPixel(tester, done), panel);
    handle.dispose();
  });

  testWidgets('every new control offers at least a 24px target', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Full(), accent: .orla);
    await tester.pumpAndSettle();
    expect(tester.getSize(_done), const Size.square(32));
    expect(
      tester.getSize(find.descendant(of: _add, matching: _iconButton)),
      const Size.square(30),
    );

    await tester.pumpRemixApp(const _Popover(), accent: .orla);
    await tester.pumpAndSettle();
    expect(tester.getSize(_trigger).height, 44);
    expect(tester.getSize(_trigger).width, greaterThan(44));
  });

  testWidgets('iOS Reduce Motion: the grade takes its new tint on the next '
      'frame', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    Future<void> show(Color color) => tester.pumpRemixApp(
      FortalColorPickerContrast(color: color),
      accent: .orla,
    );
    await show(const Color(0xFF000000));
    await tester.pumpAndSettle();

    await show(const Color(0xFFFFFF00));
    final badge = find.ancestor(
      of: _text('Fails'),
      matching: find.byType(AnimatedContainer),
    );
    final painted = tester.widget<DecoratedBox>(
      find.descendant(of: badge, matching: find.byType(DecoratedBox)).first,
    );
    expect(
      (painted.decoration as ShapeDecoration).color,
      (tester.widget<AnimatedContainer>(badge).decoration! as ShapeDecoration)
          .color,
    );
  });

  test('a Display P3 surface is measured as the sRGB color it shows', () {
    const p3White = Color.from(
      alpha: 1,
      red: 1,
      green: 1,
      blue: 1,
      colorSpace: ui.ColorSpace.displayP3,
    );
    final p3Blue = _blue.withValues(colorSpace: ui.ColorSpace.displayP3);
    final srgb = FortalColorPickerContrast.ratioOf(
      _blue,
      const Color(0xFFFFFFFF),
    );

    expect(
      FortalColorPickerContrast.ratioOf(_blue, p3White),
      closeTo(srgb, 0.01),
    );
    expect(
      FortalColorPickerContrast.ratioOf(p3Blue, const Color(0xFFFFFFFF)),
      FortalColorPickerContrast.ratioOf(
        p3Blue.withValues(colorSpace: ui.ColorSpace.sRGB),
        const Color(0xFFFFFFFF),
      ),
    );
  });

  testWidgets('eight swatches and the add button scroll in the strip; Tab '
      'reveals the current swatch with its whole ring', (tester) async {
    _useKeyboardHighlight();
    final handle = tester.ensureSemantics();
    const eight = [
      _blue,
      Color(0xFF16A34A),
      Color(0xFFF76B15),
      Color(0xFFE5484D),
      Color(0xFF8E4EC6),
      Color(0xFF12A594),
      Color(0xFFFFC53D),
      Color(0xFF6E56CF),
    ];
    await tester.pumpRemixApp(
      const _Full(color: Color(0xFF6E56CF), swatches: eight),
      accent: .orla,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final panel = tester.getRect(_panel);
    final last = find.bySemanticsLabel('#6E56CF');
    final save = find.bySemanticsLabel('Save color');
    final home = tester.getRect(save);
    expect(tester.getRect(last).right, greaterThan(panel.right));

    await _tabTo(tester, () => _focused(tester, 'Save color'));
    expect(tester.getRect(save), home);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_focused(tester, '#6E56CF'), isTrue);
    final swatch = tester.getRect(last);
    expect(swatch.right, lessThanOrEqualTo(panel.right - 6));
    expect(
      await _pixel(tester, swatch.centerRight + const Offset(2, 0)),
      _shows(
        _token(tester, FortalTokens.focus8),
        _token(tester, FortalTokens.colorPanelSolid),
      ),
    );
    handle.dispose();
  });

  // A screen reader activates by semantics, with no pointer down outside
  // the input to commit its edit first.
  final activations = <(String, _Activate, bool)>[
    (
      'touching',
      (tester, label) => tester.tap(find.bySemanticsLabel(label)),
      // EditableTextTapOutsideIntent unfocuses even touch input on web.
      !kIsWeb,
    ),
    (
      'pressing Enter on',
      (tester, label) async {
        await _tabTo(tester, () => _focused(tester, label));
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      },
      false,
    ),
    (
      'assistive tap on',
      (tester, label) async {
        tester.semantics.tap(find.semantics.byLabel(label));
      },
      true,
    ),
  ];

  group('inline picker', () {
    for (final (how, activate, _) in activations) {
      const blue = HSVColor.fromAHSV(1, 210, .5, .8);
      const red = HSVColor.fromAHSV(1, 0, 1, 1);
      const green = HSVColor.fromAHSV(1, 120, 1, 1);
      for (final (owner, initial, response) in [
        ('uncontrolled', null, null),
        ('accepted', blue, red),
        ('declined', blue, null),
        ('replaced', blue, green),
      ]) {
        testWidgets('$how Save uses the accepted color ($owner)', (
          tester,
        ) async {
          final log = <String>[];
          var color = initial;
          String hex(HSVColor hsv) => RemixColorPicker.formatHex(hsv.toColor());
          await tester.pumpRemixApp(
            StatefulBuilder(
              builder: (context, update) => FortalColorPicker(
                initialValue: blue,
                value: color,
                onChanged: (next) {
                  log.add('changed ${hex(next)}');
                  if (response != null) update(() => color = response);
                },
                swatchesLeading: (context, value) => FortalColorPickerAddSwatch(
                  onPressed: () => log.add('saved ${hex(value)}'),
                ),
              ),
            ),
            accent: .orla,
          );
          final input = find.byType(EditableText);
          await tester.enterText(input, '#FF0000');
          await tester.pump();
          expect(log, isEmpty);
          await activate(tester, 'Save color');
          await tester.pumpAndSettle();
          final expected = hex(response ?? initial ?? red);
          expect(log, ['changed #FF0000', 'saved $expected']);
          expect(tester.widget<EditableText>(input).controller.text, expected);
        });
      }
    }
    for (final remove in [false, true]) {
      testWidgets(
        'Save is canceled if the owner ${remove ? "removes" : "disables"} the button',
        (tester) async {
          var active = true;
          var saves = 0;
          await tester.pumpRemixApp(
            StatefulBuilder(
              builder: (context, update) => FortalColorPicker(
                onChanged: (_) => update(() => active = false),
                swatchesLeading: !active && remove
                    ? null
                    : (context, value) => FortalColorPickerAddSwatch(
                        onPressed: active ? () => saves++ : null,
                      ),
              ),
            ),
            accent: .orla,
          );
          await tester.enterText(find.byType(EditableText), '#FF0000');
          await tester.pump();
          tester.semantics.tap(find.semantics.byLabel('Save color'));
          await tester.pumpAndSettle();
          expect(active, isFalse);
          expect(_add, remove ? findsNothing : findsOneWidget);
          expect(saves, 0);
        },
      );
    }
  });

  group('popover', () {
    testWidgets('the trigger is a 44px pill; the panel opens over it and '
        'Done closes it', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpRemixApp(_Popover(log: log), accent: .orla);
      await tester.pumpAndSettle();

      final trigger = tester.getRect(_trigger);
      final pill = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(FortalColorPickerPopover),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final decoration = pill.decoration! as BoxDecoration;
      expect(trigger.height, 44);
      expect(decoration.borderRadius, BorderRadius.circular(22));
      expect(decoration.color, _token(tester, FortalTokens.colorPanelSolid));
      expect(decoration.border!.top.color, _token(tester, FortalTokens.gray7));
      expect(
        tester.getRect(_chipIn(find.byType(FortalColorPickerPopover))),
        Rect.fromLTWH(trigger.left + 7, trigger.top + 6, 32, 32),
      );
      expect(tester.getRect(_text('Color')).left, trigger.left + 49);
      expect(trigger.right - tester.getRect(_text('#2F6BFF')).right, 17);

      final node = tester.getSemantics(_trigger).getSemanticsData();
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isExpanded, ui.Tristate.isFalse);
      expect(_panel, findsNothing);

      await tester.tap(_trigger);
      await tester.pump();
      // One frame after the press the panel is there and named.
      expect(tester.getTopLeft(_panel), trigger.topLeft - const Offset(1, 1));
      expect(tester.getSize(_panel), const Size(304, 432));
      expect(find.semantics.byLabel('Done'), findsOne);
      expect(find.semantics.byLabel('Hue'), findsOne);
      expect(
        find.semantics.byLabel('Contrast below 4.50 to 1, passes AA large'),
        findsOne,
      );
      expect(
        tester
            .getSemantics(_trigger)
            .getSemanticsData()
            .flagsCollection
            .isExpanded,
        ui.Tristate.isTrue,
      );

      await tester.tap(find.bySemanticsLabel('Save color'));
      expect(log, ['add #2F6BFF']);
      await tester.tap(find.bySemanticsLabel('#16A34A'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Color, #16A34A'), findsOneWidget);

      await tester.tap(_done);
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      handle.dispose();
    });

    for (final (how, activate, keepsFocus) in activations) {
      testWidgets('$how Done commits the typed hex once, then closes', (
        tester,
      ) async {
        final log = <String>[];
        await tester.pumpRemixApp(
          _Popover(color: const Color(0xFF6699CC), log: log),
          accent: .orla,
        );
        await _openAndType(tester, '#FF0000');

        await activate(tester, 'Done');
        await tester.pumpAndSettle();
        expect(_panel, findsNothing);
        expect(log, ['changed #FF0000']);

        await tester.tap(find.bySemanticsLabel('Color, #FF0000'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: _header, matching: _text('#FF0000')),
          findsOne,
        );
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          '#FF0000',
        );
      });

      testWidgets('$how Save color saves the typed hex, and Done after it '
          'reports nothing again', (tester) async {
        final log = <String>[];
        await tester.pumpRemixApp(
          _Popover(color: const Color(0xFF6699CC), log: log),
          accent: .orla,
        );
        await _openAndType(tester, '#FF0000');

        await activate(tester, 'Save color');
        await tester.pump();
        expect(log, ['changed #FF0000', 'add #FF0000']);

        await activate(tester, 'Done');
        await tester.pumpAndSettle();
        expect(_panel, findsNothing);
        expect(log, ['changed #FF0000', 'add #FF0000']);
      });

      testWidgets('$how Save color or Done with invalid text keeps '
          'the last accepted color', (tester) async {
        final log = <String>[];
        await tester.pumpRemixApp(
          _Popover(color: const Color(0xFF6699CC), log: log),
          accent: .orla,
        );
        await _openAndType(tester, '#FF000');

        await activate(tester, 'Save color');
        await tester.pump();
        expect(log, ['add #6699CC']);
        final field = tester.widget<EditableText>(find.byType(EditableText));
        expect(field.focusNode.hasFocus, keepsFocus);
        expect(field.controller.text, keepsFocus ? '#FF000' : '#6699CC');

        await activate(tester, 'Done');
        await tester.pumpAndSettle();
        expect(_panel, findsNothing);
        expect(log, ['add #6699CC']);
        expect(find.bySemanticsLabel('Color, #6699CC'), findsOne);
      });

      testWidgets('$how Save color with an owner that declines requests the '
          'typed hex once and shows the color again', (tester) async {
        final log = <String>[];
        await tester.pumpRemixApp(
          Align(
            alignment: Alignment.topLeft,
            child: FortalColorPickerPopover(
              value: HSVColor.fromColor(const Color(0xFF6699CC)),
              onChanged: (next) => log.add(
                'requested ${RemixColorPicker.formatHex(next.toColor())}',
              ),
              onAddSwatch: () => log.add('add'),
            ),
          ),
          accent: .orla,
        );
        await _openAndType(tester, '#FF0000');

        await activate(tester, 'Save color');
        await tester.pump();
        expect(log, ['requested #FF0000', 'add']);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          '#6699CC',
        );

        await activate(tester, 'Done');
        await tester.pumpAndSettle();
        expect(log, ['requested #FF0000', 'add']);
      });

      testWidgets('$how Done and add outside a picker report each press once', (
        tester,
      ) async {
        final log = <String>[];
        await tester.pumpRemixApp(
          Row(
            mainAxisSize: .min,
            children: [
              Expanded(
                child: FortalColorPickerHeader(
                  color: _blue,
                  onDone: () => log.add('done'),
                ),
              ),
              FortalColorPickerAddSwatch(onPressed: () => log.add('add')),
            ],
          ),
          accent: .orla,
        );

        await activate(tester, 'Done');
        await activate(tester, 'Save color');
        await tester.pump();
        expect(log, ['done', 'add']);
      });
    }

    testWidgets('the panel opens named at once under reduced motion, and '
        'Escape closes it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpRemixApp(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: _Popover(),
        ),
        accent: .orla,
      );
      await tester.pump();
      await tester.tap(_trigger);
      await tester.pump();
      expect(find.semantics.byLabel('Done'), findsOne);
      expect(find.semantics.byLabel('Saturation and brightness'), findsOne);
      expect(
        find.semantics.byLabel('Contrast below 4.50 to 1, passes AA large'),
        findsOne,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      handle.dispose();
    });

    testWidgets('in a short viewport the panel scrolls to Save color', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 320)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final log = <String>[];
      await tester.pumpRemixApp(_Popover(log: log), accent: .orla);
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(_panel).top, tester.getRect(_trigger).top - 1);

      final save = find.bySemanticsLabel('Save color');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      expect(tester.getRect(save).bottom, lessThanOrEqualTo(320));
      await tester.tap(save);
      expect(log, ['add #2F6BFF']);
    });

    testWidgets('the panel stays above the keyboard', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1
        ..viewInsets = const FakeViewPadding(bottom: 234);
      addTearDown(tester.view.reset);
      await tester.pumpRemixApp(const _Popover(), accent: .orla);
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final save = find.bySemanticsLabel('Save color');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      expect(tester.getRect(save).bottom, lessThanOrEqualTo(366));
    });

    testWidgets('200% text grows the trigger and header; the panel still '
        'opens over the trigger', (tester) async {
      await tester.pumpRemixApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: const _Popover(),
          ),
        ),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final trigger = tester.getRect(_trigger);
      expect(trigger.height, greaterThan(44));
      expect(
        tester.getRect(_text('#2F6BFF')).bottom,
        lessThanOrEqualTo(trigger.bottom - 5),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(_panel), trigger.topLeft - const Offset(1, 1));
      final header = tester.getRect(_header);
      expect(header.height, greaterThan(32));
      expect(
        tester
            .renderObject<RenderParagraph>(_text('AA large'))
            .textScaler
            .scale(12),
        24,
      );
      expect(
        tester
            .getRect(find.descendant(of: _header, matching: _text('#2F6BFF')))
            .bottom,
        lessThanOrEqualTo(header.bottom),
      );
    });

    testWidgets('right-to-left mirrors the chip inset', (tester) async {
      await tester.pumpRemixApp(
        const _Popover(),
        accent: .orla,
        textDirection: TextDirection.rtl,
      );
      await tester.pumpAndSettle();
      final trigger = tester.getRect(_trigger);

      expect(
        trigger.right -
            tester
                .getRect(_chipIn(find.byType(FortalColorPickerPopover)))
                .right,
        7,
      );
      expect(tester.getRect(_text('#2F6BFF')).left - trigger.left, 17);
    });

    testWidgets("a caller's panel width wins over the default", (tester) async {
      await tester.pumpRemixApp(
        _Popover(style: ColorPickerStyler().width(360)),
        accent: .orla,
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(tester.getSize(_panel).width, 360);
    });

    testWidgets('touching elsewhere hides the ring keyboard focus drew', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpRemixApp(const _Popover(), accent: .orla);
      await tester.pumpAndSettle();
      final rect = tester.getRect(_trigger);
      final page = await _ringPixel(tester, rect);
      await _tabTo(tester, () => _focused(tester, 'Color, #2F6BFF'));
      expect(
        await _ringPixel(tester, rect),
        _shows(_token(tester, FortalTokens.focus8), page),
      );

      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();
      expect(_focused(tester, 'Color, #2F6BFF'), isTrue);
      expect(await _ringPixel(tester, rect), page);
      handle.dispose();
    });

    testWidgets('iOS Reduce Motion: the trigger edge changes on the next '
        'frame', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpRemixApp(const _Popover(), accent: .orla);
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(
        kind: ui.PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(_trigger));
      await tester.pump();
      final painted = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(FortalColorPickerPopover),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (painted.decoration as BoxDecoration).border!.top.color,
        _token(tester, FortalTokens.gray8),
      );
    });

    testWidgets('hiding opacity preserves the selected color in the contrast '
        'readout', (tester) async {
      await tester.pumpRemixApp(
        Align(
          child: FortalColorPickerPopover(
            value: const HSVColor.fromAHSV(0, 0, 0, 0),
            onChanged: (_) {},
            showAlpha: false,
          ),
        ),
        accent: .orla,
      );
      await tester.tap(_text('Color'));
      await tester.pumpAndSettle();

      expect(_text('1.00:1'), findsOneWidget);
      expect(_text('Fails'), findsOneWidget);
      expect(find.semantics.byLabel('Contrast 1.00 to 1, fails'), findsOne);
    });

    testWidgets('a null background and no add callback drop those parts', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        FortalColorPickerPopover(
          value: HSVColor.fromColor(_blue),
          onChanged: (_) {},
          contrastBackground: null,
        ),
        accent: .orla,
      );
      await tester.tap(_text('Color'));
      await tester.pumpAndSettle();

      expect(_header, findsOneWidget);
      expect(_contrast, findsNothing);
      expect(_add, findsNothing);
    });

    testWidgets('keyboard focus rings the trigger, the pointer darkens its '
        'edge', (tester) async {
      _useKeyboardHighlight();
      final handle = tester.ensureSemantics();
      await tester.pumpRemixApp(const _Popover(), accent: .orla);
      await tester.pumpAndSettle();
      final rect = tester.getRect(_trigger);
      final page = await _ringPixel(tester, rect);

      await _tabTo(tester, () => _focused(tester, 'Color, #2F6BFF'));
      expect(
        await _ringPixel(tester, rect),
        _shows(_token(tester, FortalTokens.focus8), page),
      );
      expect(page, isNot(_shows(_token(tester, FortalTokens.focus8), page)));

      FocusManager.instance.primaryFocus!.unfocus();
      final mouse = await tester.createGesture(
        kind: ui.PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(rect.center);
      await tester.pumpAndSettle();
      final pill = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(FortalColorPickerPopover),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        (pill.decoration! as BoxDecoration).border!.top.color,
        _token(tester, FortalTokens.gray8),
      );
      handle.dispose();
    });
  });

  for (final dark in [false, true]) {
    for (final viaTheme in [false, true]) {
      final name =
          '${dark ? 'dark' : 'light'}, high contrast by '
          '${viaTheme ? 'theme switch' : 'family flag'}';
      testWidgets('$name: part text reaches 4.5:1, edges, icons and rings '
          '3:1', (tester) async {
        _useKeyboardHighlight();
        final handle = tester.ensureSemantics();
        Future<void> pump(Widget child) async {
          await tester.pumpRemixApp(
            child,
            accent: .orla,
            mode: dark ? .dark : .light,
            highContrast: viaTheme ? true : null,
          );
          await tester.pumpAndSettle();
        }

        await pump(_Full(highContrast: !viaTheme));
        final panel = _token(tester, FortalTokens.colorPanelSolid);
        final gray10 = _token(tester, FortalTokens.gray10);
        final pill = tester.widget<AnimatedContainer>(
          find.ancestor(
            of: _text('AA large'),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final tint = Color.alphaBlend(
          (pill.decoration! as ShapeDecoration).color!,
          panel,
        );
        final text = {
          'name': (_textColor(tester, 'Color'), panel),
          'hex': (_textColor(tester, '#2F6BFF'), panel),
          'ratio': (_textColor(tester, '<4.5:1'), panel),
          'caption': (_textColor(tester, 'against background'), panel),
          'grade': (_textColor(tester, 'AA large'), tint),
        };
        for (final MapEntry(:key, value: (ink, surface)) in text.entries) {
          expect(
            contrastRatio(ink, surface),
            greaterThanOrEqualTo(4.5),
            reason: key,
          );
        }

        expect(_chipIn(_header), paints..circle(color: gray10));
        expect(_add, paints..path(color: gray10));
        final sample = tester.widget<Container>(
          find
              .ancestor(of: _text('Aa'), matching: find.byType(Container))
              .first,
        );
        final marks = {
          'chip, add and sample edge': gray10,
          'sample edge':
              (sample.decoration! as BoxDecoration).border!.top.color,
          'Done icon': tester
              .widget<Icon>(
                find.descendant(of: _done, matching: find.byType(Icon)),
              )
              .color!,
          'add icon': tester
              .widget<Icon>(
                find.descendant(of: _add, matching: find.byType(Icon)),
              )
              .color!,
        };
        await _tabTo(tester, () => _focused(tester, 'Done'));
        marks['Done ring'] = await _ringPixel(tester, tester.getRect(_done));
        await _tabTo(tester, () => _focused(tester, 'Save color'));
        marks['add ring'] = await _ringPixel(
          tester,
          tester.getRect(find.descendant(of: _add, matching: _iconButton)),
        );
        final focus = _token(tester, FortalTokens.focus8);
        expect(marks['sample edge'], gray10);
        expect(marks['Done ring'], _shows(focus, panel));
        expect(marks['add ring'], _shows(focus, panel));

        await pump(_Popover(highContrast: !viaTheme));
        final trigger = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byType(FortalColorPickerPopover),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final decoration = trigger.decoration! as BoxDecoration;
        marks['trigger edge'] = decoration.border!.top.color;
        expect(marks['trigger edge'], gray10);
        final rect = tester.getRect(_trigger);
        final page = await _ringPixel(tester, rect);
        await _tabTo(tester, () => _focused(tester, 'Color, #2F6BFF'));
        final ring = await _ringPixel(tester, rect);
        expect(ring, _shows(focus, page));
        expect(contrastRatio(ring, page), greaterThanOrEqualTo(3));
        expect(
          contrastRatio(_textColor(tester, 'Color'), decoration.color!),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(_textColor(tester, '#2F6BFF'), decoration.color!),
          greaterThanOrEqualTo(4.5),
        );

        await tester.tap(_trigger);
        await tester.pumpAndSettle();
        final frame = tester.widget<FlexBox>(
          find.descendant(of: _panel, matching: find.byType(FlexBox)).first,
        );
        marks['open panel frame'] =
            (frame.styleSpec!.spec.box!.spec.decoration! as BoxDecoration)
                .border!
                .top
                .color;
        expect(marks['open panel frame'], gray10);

        for (final MapEntry(:key, :value) in marks.entries) {
          expect(
            contrastRatio(value, panel),
            greaterThanOrEqualTo(3),
            reason: key,
          );
        }
        handle.dispose();
      });
    }
  }
}

final _iconButton = find.byType(RemixIconButton);

/// Opens the #6699CC popover and leaves [text] pending in its hex input.
Future<void> _openAndType(WidgetTester tester, String text) async {
  await tester.tap(find.bySemanticsLabel('Color, #6699CC'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText), text);
  await tester.pump();
}

typedef _Activate = Future<void> Function(WidgetTester tester, String label);
