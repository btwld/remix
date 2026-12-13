import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naked_ui/naked_ui.dart'
    show NakedAreaSlider, NakedAreaSliderTrack, NakedSlider;
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';

import '../helpers/test_helpers.dart';
import '../vanilla/support.dart' show contrastRatio;

const _blue = HSVColor.fromAHSV(1, 210, 0.5, 0.8);
const _swatches = [Color(0xFF6699CC), Color(0xFFFFFFFF), Color(0x80FF0000)];

class _Host extends StatefulWidget {
  const _Host({super.key, this.highContrast = false, this.style});

  final bool highContrast;
  final ColorPickerStyler? style;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  HSVColor value = _blue;

  @override
  Widget build(BuildContext context) => FortalColorPicker(
    semanticLabel: 'Accent color',
    highContrast: widget.highContrast,
    value: value,
    onChanged: (next) => setState(() => value = next),
    swatches: _swatches,
    style: widget.style ?? const ColorPickerStyler.create(),
  );
}

final _area = find.byType(NakedAreaSlider);
final _painted = find.byType(NakedAreaSliderTrack);
final _bars = find.byType(NakedSlider);
final _input = find.byType(EditableText);
Finder _swatch(String hex) => find.bySemanticsLabel(hex);

Finder _thumbOf(Finder control) =>
    find.descendant(of: control, matching: find.byType(IgnorePointer)).first;

BoxSpec _box(WidgetTester tester, Finder finder) =>
    tester.widget<Box>(finder).styleSpec!.spec;

// The foreground around the gradient is the visible rail. The thumb has
// its own border and can extend beyond the rail at both ends.
Finder _rail(Finder bar) => find
    .ancestor(
      of: find.descendant(of: bar, matching: find.byType(CustomPaint)),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.position == DecorationPosition.foreground,
      ),
    )
    .first;

Color _railEdge(WidgetTester tester, Finder bar) {
  final decoration = tester.widget<DecoratedBox>(_rail(bar)).decoration;
  return (decoration as BoxDecoration).border!.top.color;
}

/// The outermost box inside [control], either the area or a swatch.
BoxSpec _outer(WidgetTester tester, Finder control) => _box(
  tester,
  find.descendant(of: control, matching: find.byType(Box)).first,
);

BoxSpec _thumb(WidgetTester tester, Finder control) => _box(
  tester,
  find.descendant(of: _thumbOf(control), matching: find.byType(Box)),
);

BoxSpec _inputBox(WidgetTester tester) =>
    _box(tester, find.ancestor(of: _input, matching: find.byType(Box)).first);

BoxSpec _panel(WidgetTester tester) =>
    _box(tester, find.ancestor(of: _area, matching: find.byType(Box)).last);

Color _token(WidgetTester tester, ColorToken token) =>
    token.resolve(tester.element(find.byType(_Host)));

Color _edge(BoxSpec box) =>
    ((box.foregroundDecoration ?? box.decoration)! as BoxDecoration)
        .border!
        .top
        .color;

List<BoxShadow> _shadows(BoxSpec box) =>
    (box.decoration! as BoxDecoration).boxShadow ?? const [];

/// The ring a keyboard user sees: its color, how wide it is drawn, and how
/// far it starts from the box. Shadows paint bottom to top, so the ring is
/// what shows of the focus shadow outside the next opaque one above it.
({Color color, double width, double offset})? _focusRing(
  WidgetTester tester,
  BoxSpec box,
) {
  final focus = _token(tester, FortalTokens.focus8);
  final shadows = _shadows(box);
  for (var i = 0; i < shadows.length; i++) {
    if (shadows[i].color != focus) continue;
    final inner = shadows
        .skip(i + 1)
        .firstWhere((shadow) => shadow.color.a > 0)
        .spreadRadius;

    return (
      color: shadows[i].color,
      width: shadows[i].spreadRadius - inner,
      offset: inner,
    );
  }

  return null;
}

void _useKeyboardHighlight() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

void main() {
  testWidgets('the default cell: a 304px panel, a 164px area, 14px bars', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();

    final panel = tester.getRect(find.byType(FortalColorPicker));
    final area = tester.getRect(_painted);
    final hue = tester.getRect(_bars.first);
    final alpha = tester.getRect(_bars.at(1));
    final input = tester.getRect(
      find.ancestor(of: _input, matching: find.byType(DecoratedBox)).first,
    );
    expect(panel.width, 304);
    expect(area.left - panel.left, 15);
    expect(area.top - panel.top, 15);
    expect(area.size, const Size(274, 164));
    // A bar is drawn 14px tall in the middle of its 24px target.
    expect(hue.height, 24);
    for (final bar in [_bars.first, _bars.at(1)]) {
      final rail = tester.getRect(_rail(bar));
      expect(rail.height, 14);
      expect(rail.center, tester.getCenter(bar));
    }
    expect(hue.center.dy - 7 - area.bottom, 14);
    expect(alpha.center.dy - hue.center.dy, 28);
    expect(input.top - (alpha.center.dy + 7), 16);
    expect(input.height, 40);
    expect(tester.getSize(_thumbOf(_area)), const Size.square(22));
    expect(tester.getSize(_thumbOf(_bars.first)), const Size.square(22));
    final first = tester.getRect(_swatch('#6699CC'));
    final second = tester.getRect(_swatch('#FFFFFF'));
    expect(first.size, const Size.square(30));
    // 30px targets sit in the middle of a 32px row.
    expect(first.top - input.bottom, 15);
    expect(second.left - first.right, 6);
    expect(panel.bottom - first.bottom, 16);
    expect(panel.height, 352);

    final frame = _panel(tester).decoration! as BoxDecoration;
    expect(frame.color, _token(tester, FortalTokens.colorPanelSolid));
    expect(frame.border!.top.color, _token(tester, FortalTokens.gray7));
    expect(frame.borderRadius, BorderRadius.circular(26));
    final areaBox = _outer(tester, _area);
    expect(
      (areaBox.foregroundDecoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(16),
    );
    expect(_edge(areaBox), const Color(0x14000000));
    final field = _inputBox(tester).decoration! as BoxDecoration;
    expect(field.color, _token(tester, FortalTokens.gray3));
    expect(field.border!.top.color, _token(tester, FortalTokens.gray7));
    expect(field.borderRadius, BorderRadius.circular(14));
    final text = tester.widget<EditableText>(_input).style;
    expect(text.fontSize, 12);
    expect(text.color, _token(tester, FortalTokens.gray12));
    expect(text.fontFeatures, const [FontFeature.tabularFigures()]);
  });

  testWidgets('every thumb is the reported color in a white ring', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();

    for (final control in [_area, _bars.first, _bars.at(1)]) {
      final shadows = _shadows(_thumb(tester, control));
      expect(shadows.last.color, const Color(0xFFFFFFFF));
      expect(shadows.last.spreadRadius, 3);
      expect(shadows.first.offset, const Offset(0, 2));
      expect(shadows.first.color, const Color(0x4D000000));
      expect(_focusRing(tester, _thumb(tester, control)), isNull);
    }
  });

  testWidgets('the current swatch shrinks inside a 2px gray12 ring', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    final current = _outer(tester, _swatch('#6699CC'));
    final other = _outer(tester, _swatch('#FFFFFF'));
    final border = (current.decoration! as BoxDecoration).border!.top;

    expect(border.color, _token(tester, FortalTokens.gray12));
    expect(border.width, 2);
    expect((other.decoration! as BoxDecoration).border, isNull);
    Matrix4? chip(String hex) => _box(
      tester,
      find.descendant(of: _swatch(hex), matching: find.byType(Box)).at(1),
    ).transform;
    expect(chip('#6699CC')!.storage[0], closeTo(0.78, 1e-9));
    expect(chip('#6699CC')!.storage[5], closeTo(0.78, 1e-9));
    expect(chip('#FFFFFF'), isNull);
  });

  testWidgets('holding a thumb lifts it to 1.2 times; reduced motion jumps', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      await tester.pumpRemixApp(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: _Host(key: ValueKey(reduced)),
        ),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      expect(_thumb(tester, _area).transform, isNull);

      final gesture = await tester.startGesture(tester.getCenter(_area));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final early = _thumb(tester, _area).transform?.getMaxScaleOnAxis() ?? 1.0;
      if (reduced) {
        expect(early, closeTo(1.2, 1e-9));
      } else {
        expect(early, inExclusiveRange(1.0, 1.2));
      }
      await tester.pumpAndSettle();
      expect(
        _thumb(tester, _area).transform!.getMaxScaleOnAxis(),
        closeTo(1.2, 1e-6),
      );
      expect(_thumb(tester, _bars.first).transform, isNull);
      await gesture.up();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('keyboard focus rings each control in focus8, 2px wide', (
    tester,
  ) async {
    _useKeyboardHighlight();
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    final focus = _token(tester, FortalTokens.focus8);

    final rings = <String, BoxSpec Function()>{
      'area': () => _thumb(tester, _area),
      'hue': () => _thumb(tester, _bars.first),
      'opacity': () => _thumb(tester, _bars.at(1)),
      'swatch': () => _outer(tester, _swatch('#6699CC')),
    };
    Color inputEdge() =>
        (_inputBox(tester).decoration! as BoxDecoration).border!.top.color;
    for (final read in rings.values) {
      expect(_focusRing(tester, read()), isNull);
    }
    expect(inputEdge(), _token(tester, FortalTokens.gray7));

    for (final name in ['area', 'hue', 'opacity', 'input', 'swatch']) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      for (final entry in rings.entries) {
        final ring = _focusRing(tester, entry.value());
        if (entry.key == name) {
          expect(ring?.color, focus, reason: '$name is focused');
          expect(ring?.width, 2, reason: name);
          expect(ring?.offset, 2, reason: name);
        } else {
          expect(ring, isNull, reason: '${entry.key} while $name is focused');
        }
      }
      // The input marks focus with its edge, as Fortal text fields do.
      expect(
        inputEdge(),
        _token(
          tester,
          name == 'input' ? FortalTokens.gray12 : FortalTokens.gray7,
        ),
        reason: 'input edge while $name is focused',
      );
    }
    // A focused thumb keeps a white ring inside the focus ring.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    final focused = _shadows(_thumb(tester, _area));
    expect(focused.last.color, const Color(0xFFFFFFFF));
    expect(focused.last.spreadRadius, 2);
  });

  testWidgets('a pointer press focuses without the ring', (tester) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(_area));
    await tester.pumpAndSettle();

    expect(_focusRing(tester, _thumb(tester, _area)), isNull);
  });

  testWidgets('text that is not a color turns the input edge error8', (
    tester,
  ) async {
    await tester.pumpRemixApp(const _Host(), accent: .orla);
    await tester.pumpAndSettle();
    await tester.tap(_input);
    await tester.enterText(_input, '#12');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      (_inputBox(tester).decoration! as BoxDecoration).border!.top.color,
      _token(tester, FortalTokens.error8),
    );
  });

  for (final dark in [false, true]) {
    final name = dark ? 'dark' : 'light';
    testWidgets('$name: text, the current swatch and the focus ring hold '
        'their contrast', (tester) async {
      _useKeyboardHighlight();
      await tester.pumpRemixApp(
        const _Host(),
        accent: .orla,
        mode: dark ? .dark : .light,
      );
      await tester.pumpAndSettle();
      final panel = _token(tester, FortalTokens.colorPanelSolid);

      expect(
        contrastRatio(
          tester.widget<EditableText>(_input).style.color!,
          (_inputBox(tester).decoration! as BoxDecoration).color!,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(
          (_outer(tester, _swatch('#6699CC')).decoration! as BoxDecoration)
              .border!
              .top
              .color,
          panel,
        ),
        greaterThanOrEqualTo(3),
      );
      expect(
        contrastRatio(
          Color.alphaBlend(_token(tester, FortalTokens.focus8), panel),
          panel,
        ),
        greaterThanOrEqualTo(3),
      );
      final shadows = _shadows(
        _panel(tester),
      ).where((shadow) => shadow.color.a > 0).toList();
      expect([
        for (final shadow in shadows)
          (shadow.offset.dy, (shadow.color.a * 100).round()),
      ], dark ? [(20.0, 50)] : [(18.0, 12), (2.0, 6)]);
      final checker = _token(tester, FortalTokens.gray12).computeLuminance();
      final spec = fortalColorPickerStyle()
          .build(tester.element(find.byType(_Host)))
          .spec;
      expect(
        spec.checkerBackground!.computeLuminance() > 0.5,
        checker < 0.5,
        reason: 'the checker follows the mode',
      );
      expect(spec.checkerColor, isNot(spec.checkerBackground));
      expect(spec.checkerSize, 5);
    });

    for (final viaTheme in [false, true]) {
      final path = viaTheme ? 'theme switch' : 'family flag';
      testWidgets('$name, high contrast by $path: edges reach 3:1 and '
          'thumbs stay visible on any color', (tester) async {
        _useKeyboardHighlight();
        await tester.pumpRemixApp(
          _Host(highContrast: !viaTheme),
          accent: .orla,
          mode: dark ? .dark : .light,
          highContrast: viaTheme ? true : null,
        );
        await tester.pumpAndSettle();
        final panel = _token(tester, FortalTokens.colorPanelSolid);
        final edges = {
          'panel':
              (_panel(tester).decoration! as BoxDecoration).border!.top.color,
          'area': _edge(_outer(tester, _area)),
          'hue bar': _railEdge(tester, _bars.first),
          'opacity bar': _railEdge(tester, _bars.at(1)),
          'input': (_inputBox(tester).decoration! as BoxDecoration)
              .border!
              .top
              .color,
          'swatch chip': _edge(
            _box(
              tester,
              find
                  .descendant(
                    of: _swatch('#FFFFFF'),
                    matching: find.byType(Box),
                  )
                  .at(1),
            ),
          ),
          'current swatch':
              (_outer(tester, _swatch('#6699CC')).decoration! as BoxDecoration)
                  .border!
                  .top
                  .color,
        };
        for (final MapEntry(:key, :value) in edges.entries) {
          expect(
            contrastRatio(value, panel),
            greaterThanOrEqualTo(3),
            reason: '$key edge on the panel',
          );
        }
        expect(
          contrastRatio(
            tester.widget<EditableText>(_input).style.color!,
            (_inputBox(tester).decoration! as BoxDecoration).color!,
          ),
          greaterThanOrEqualTo(4.5),
        );

        var outerRing = 0.0;
        for (final control in [_area, _bars.first, _bars.at(1)]) {
          final shadows = _shadows(_thumb(tester, control));
          outerRing = shadows[shadows.length - 2].spreadRadius;
          final inner = shadows.last;
          final outer = shadows[shadows.length - 2];
          expect(outer.spreadRadius - inner.spreadRadius, 2);
          expect(contrastRatio(inner.color, outer.color), greaterThan(9));
          for (final under in const [
            Color(0xFFFFFFFF),
            Color(0xFF000000),
            Color(0xFF808080),
            Color(0xFFFFFF00),
            Color(0xFF0000FF),
            Color(0xFF777777),
          ]) {
            final best = [
              contrastRatio(inner.color, under),
              contrastRatio(outer.color, under),
            ].reduce((a, b) => a > b ? a : b);
            expect(best, greaterThanOrEqualTo(3), reason: 'thumb on $under');
          }
        }

        // The focus ring keeps its 2px and its gap outside the darker ring.
        await tester.tapAt(tester.getCenter(_area));
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        final ring = _focusRing(tester, _thumb(tester, _area));
        expect(ring?.width, 2);
        expect(ring?.offset, outerRing + 2);
        expect(
          contrastRatio(Color.alphaBlend(ring!.color, panel), panel),
          greaterThanOrEqualTo(3),
        );
      });
    }
  }

  testWidgets('named from the first frame, with and without reduced motion', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      final handle = tester.ensureSemantics();
      await tester.pumpRemixApp(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: _Host(key: ValueKey(reduced)),
        ),
        accent: .orla,
      );

      expect(find.semantics.byLabel('Accent color'), findsOne);
      final area = find.semantics
          .byLabel('Saturation and brightness')
          .evaluate()
          .single
          .getSemanticsData();
      expect(area.flagsCollection.isSlider, isTrue);
      expect(area.value, 'Saturation 50%, brightness 80%');
      expect(find.semantics.byLabel('Hue'), findsOne);
      expect(find.semantics.byLabel('Opacity'), findsOne);
      expect(find.semantics.byLabel('Hex color'), findsOne);
      expect(find.semantics.byLabel('#6699CC'), findsOne);
      handle.dispose();
    }
  });

  testWidgets('right-to-left mirrors the area, the bars and the swatches', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      const _Host(),
      accent: .orla,
      textDirection: TextDirection.rtl,
    );
    await tester.pumpAndSettle();
    final area = tester.getRect(_area);
    final hue = tester.getRect(_bars.first);

    expect(tester.getCenter(_thumbOf(_area)).dx, closeTo(area.center.dx, 1e-6));
    // Hue 210 of 360 sits 7/12 along a 252px travel that starts on the right,
    // 8px inside the bar's pointer target.
    expect(
      tester.getCenter(_thumbOf(_bars.first)).dx,
      closeTo(hue.right - 8 - 11 - 252 * 210 / 360, 1e-6),
    );
    expect(tester.getCenter(_thumbOf(_bars.at(1))).dx, hue.left + 8 + 11);
    expect(
      tester.getRect(_swatch('#6699CC')).right,
      tester.getRect(_input).right + 11,
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets('start padding overrides only the leading edge in $direction', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _Host(style: ColorPickerStyler().padding(.start(20))),
        accent: .orla,
        textDirection: direction,
      );
      await tester.pumpAndSettle();

      final panel = tester.getRect(find.byType(FortalColorPicker));
      final area = tester.getRect(_painted);
      // One pixel of border and eight of area margin sit outside each edge.
      final left = area.left - panel.left;
      final right = panel.right - area.right;
      expect(direction == TextDirection.ltr ? left : right, 1 + 20 + 8);
      expect(direction == TextDirection.ltr ? right : left, 1 + 6 + 8);
      expect(area.top - panel.top, 1 + 6 + 8);
    });
  }

  testWidgets('the controls accept directional margins and padding', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      _Host(
        style: ColorPickerStyler()
            .area(BoxStyler().margin(.start(12)))
            .track(BoxStyler().margin(.end(12)))
            .input(BoxStyler().padding(.end(16)).margin(.start(12)))
            .swatches(FlexBoxStyler().margin(.start(12))),
      ),
      accent: .orla,
    );
    await tester.pumpAndSettle();

    final panel = tester.getRect(find.byType(FortalColorPicker));
    expect(tester.getRect(_painted).left - panel.left, 1 + 6 + 12);
    expect(panel.right - tester.getRect(_rail(_bars.first)).right, 1 + 6 + 12);
    expect(tester.getRect(_input).left - panel.left, 1 + 6 + 12 + 1 + 10);
    expect(
      _inputBox(tester).padding!.resolve(TextDirection.ltr),
      const EdgeInsets.only(left: 10, right: 16),
    );
    expect(tester.getRect(_swatch('#6699CC')).left - panel.left, 1 + 6 + 12);
  });

  testWidgets('the Fortal recipe can override an existing panel style', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      RemixColorPicker(
        style: ColorPickerStyler()
            .padding(.all(4))
            .input(BoxStyler().padding(.top(2)))
            .merge(fortalColorPickerStyle()),
      ),
      accent: .orla,
    );
    await tester.pumpAndSettle();

    expect(_panel(tester).padding, const EdgeInsets.fromLTRB(6, 6, 6, 14));
    expect(_inputBox(tester).padding, const EdgeInsets.fromLTRB(10, 2, 10, 0));
  });

  testWidgets('a caller can merge plain insets onto every part', (
    tester,
  ) async {
    await tester.pumpRemixApp(
      _Host(
        style: ColorPickerStyler()
            .padding(.all(20))
            .margin(.all(2))
            .area(BoxStyler().margin(.all(3)).padding(.all(1)))
            .track(BoxStyler().margin(.all(1)))
            .input(BoxStyler().padding(.all(6)).margin(.all(4)))
            .swatches(FlexBoxStyler().padding(.all(2)).margin(.all(2)))
            .swatch(BoxStyler().padding(.all(1))),
      ),
      accent: .orla,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(_painted).left -
          tester.getRect(find.byType(FortalColorPicker)).left,
      2 + 1 + 20 + 3 + 1,
    );
  });
}
