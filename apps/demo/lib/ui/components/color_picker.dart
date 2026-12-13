import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

part 'color_picker.g.dart';

const _width = 304.0;
const _padding = 14.0;
// The panel keeps 6px to the header; the controls sit 8px further in, so
// every control is 14px from the panel's edge.
const _edge = 6.0;
const _inset = _padding - _edge;
// The open panel's corner is rounder than the 20px panel radius.
const _panelRadius = 26.0;
const _areaHeight = 164.0;
const _trackHeight = 14.0;
const _thumbSize = 22.0;
const _thumbRing = 3.0;
const _thumbLift = 1.2;
const _contrastRingWidth = 2.0;
const _focusOffset = 2.0;
const _focusWidth = 2.0;
const _inputHeight = 40.0;
const _inputPaddingX = 10.0;
const _swatchSize = 30.0;
const _swatchChipSize = 26.0;
const _swatchGap = 6.0;
const _swatchRowHeight = 32.0;
const _selectedRing = 2.0;
const _selectedChipScale = 0.78;
const _checkerSize = 5.0;

// A bar is 14px tall inside a 24px pointer target, so 5px of each target
// already separates neighbours. These gaps bring every painted distance to
// 14px, and to 16px above the input.
const _barGap = 4.0;
const _areaGap = 5.0;
const _inputGap = 7.0;
const _swatchesGap = 10.0;

const _white = Color(0xFFFFFFFF);
// The thumb's second ring under high contrast. With the white ring beside
// it, one of the two stands 3:1 clear of any color underneath.
const _ink = Color(0xFF0B0B0B);
const _fillEdge = Color(0x14000000);
const _thumbEdge = Color(0x1F000000);
const _chipEdge = Color(0x1A000000);
const _thumbShadow = BoxShadow(
  color: Color(0x4D000000),
  offset: Offset(0, 2),
  blurRadius: 6.06,
);

/// The Fortal color picker recipe: a 304px panel on the raised surface with
/// a 1px `gray7` edge and a 26px radius.
///
/// The saturation and brightness area is 164px tall with a 16px radius. The
/// hue and opacity bars are 14px pills. Every thumb is a 22px circle of the
/// color it reports inside a 3px white ring with a soft shadow, and grows to
/// 1.2 times its size while held. The hex input is 40px tall on `gray3` with
/// a `gray7` edge and a 14px radius, 12px tabular text in `gray12`; its edge
/// turns `gray12` under the pointer or focus and `error8` when the text is
/// not a color. Swatches are 26px chips in 30px targets, 6px apart in a 32px
/// row; the
/// current one shrinks inside a 2px `gray12` ring. Transparent colors show a
/// 5px checker.
///
/// The panel floats on a soft shadow. Keyboard focus draws Fortal's 2px
/// `focus8` ring 2px clear of the thumb's circle or of the swatch; the input
/// shows focus with its `gray12` edge, as Fortal's text fields do.
///
/// [highContrast], or the theme's switch, moves the panel, area, bar, input
/// and chip edges to `gray10` and adds a dark ring outside each thumb's white
/// one, so a thumb stays visible on any color. The focus ring then sits 2px
/// clear of the dark ring.
///
/// The panel pads 6px and each control sits 8px further in, 14px from the
/// edge. The `header`, `details` and `swatchesLeading` builders take
/// [FortalColorPickerHeader], [FortalColorPickerContrast] and
/// [FortalColorPickerAddSwatch]; [FortalColorPickerPopover] opens the whole
/// panel from a swatch trigger.
@MixWidget(target: RemixColorPicker.new)
ColorPickerStyler fortalColorPickerStyle({
  bool highContrast = false,
  ColorPickerStyler style = const ColorPickerStyler.create(),
}) {
  final frame = highContrast ? FortalTokens.gray10() : _frameEdge();
  final fillEdge = highContrast
      ? FortalTokens.gray10()
      : _edgeOver(_fillEdge)();
  final chipEdge = highContrast
      ? FortalTokens.gray10()
      : _edgeOver(_chipEdge)();
  final border = FortalTokens.borderWidth1();

  BoxStyler thumb({required bool focused}) => BoxStyler()
      .size(_thumbSize, _thumbSize)
      .decoration(
        BoxDecorationMix(
          shape: BoxShape.circle,
          boxShadow: _thumbShadows(
            highContrast: highContrast,
            focused: focused,
          ),
        ),
      )
      .foregroundDecoration(
        BoxDecorationMix(
          shape: BoxShape.circle,
          border: BoxBorderMix.all(BorderSideMix(color: _thumbEdge)),
        ),
      );

  return ColorPickerStyler()
      .width(_width)
      .container(
        _flexWithInsets(
          padding: _PickerInsets(_edge, top: _edge, bottom: _padding),
        ),
      )
      .border(.all(.color(frame).width(border)))
      .borderRadius(.circular(_panelRadius))
      .color(FortalTokens.colorPanelSolid())
      .shadows(_panelShadows())
      .spacing(_barGap)
      .area(
        BoxStyler.create(
              margin: _PickerInsets(_inset, top: _inset, bottom: _areaGap),
            )
            .height(_areaHeight)
            .borderRadius(.all(FortalTokens.radius5()))
            .foregroundDecoration(
              BoxDecorationMix(
                borderRadius: BorderRadiusMix.all(FortalTokens.radius5()),
                border: BoxBorderMix.all(
                  BorderSideMix(color: fillEdge, width: border),
                ),
              ),
            ),
      )
      .track(
        BoxStyler.create(margin: _PickerInsets(_inset))
            .height(_trackHeight)
            .borderRadius(.circular(_trackHeight / 2))
            .foregroundDecoration(
              BoxDecorationMix(
                borderRadius: BorderRadiusMix.circular(_trackHeight / 2),
                border: BoxBorderMix.all(
                  BorderSideMix(color: fillEdge, width: border),
                ),
              ),
            ),
      )
      .thumb(thumb(focused: false))
      .input(
        BoxStyler.create(
              margin: _PickerInsets(_inset, top: _inputGap),
              padding: _PickerInsets(_inputPaddingX),
            )
            .height(_inputHeight)
            .alignment(AlignmentDirectional.centerStart)
            .borderRadius(.all(FortalTokens.radius4()))
            .border(.all(.color(frame).width(border)))
            .color(FortalTokens.gray3()),
      )
      .inputText(
        TextStyler()
            .style(FortalTokens.text1.mix())
            .fontFeatures(const [FontFeature.tabularFigures()])
            .color(FortalTokens.gray12()),
      )
      .swatches(
        _flexWithInsets(margin: _PickerInsets(_inset, top: _swatchesGap))
            .spacing(_swatchGap)
            .minHeight(_swatchRowHeight)
            .crossAxisAlignment(.center)
            // More swatches than fit scroll. The strip paints out to the
            // frame, so a swatch at either end keeps its whole focus ring.
            .wrap(
              WidgetModifierConfig.clipRect(
                clipper: const _StripClip(),
              ).scrollView(scrollDirection: .horizontal, clipBehavior: .none),
            ),
      )
      .swatch(
        BoxStyler()
            .size(_swatchSize, _swatchSize)
            .alignment(Alignment.center)
            .decoration(BoxDecorationMix(shape: BoxShape.circle)),
      )
      .swatchChip(
        BoxStyler()
            .size(_swatchChipSize, _swatchChipSize)
            .decoration(BoxDecorationMix(shape: BoxShape.circle))
            .foregroundDecoration(
              BoxDecorationMix(
                shape: BoxShape.circle,
                border: BoxBorderMix.all(
                  BorderSideMix(color: chipEdge, width: border),
                ),
              ),
            ),
      )
      .checkerColor(_checkerColor())
      .checkerBackground(_checkerBackground())
      .checkerSize(_checkerSize)
      .onHovered(
        ColorPickerStyler().input(
          BoxStyler().border(.all(.color(FortalTokens.gray12()).width(border))),
        ),
      )
      .onPressed(ColorPickerStyler().thumb(BoxStyler().scale(_thumbLift)))
      .onSelected(
        ColorPickerStyler()
            .swatch(
              BoxStyler().decoration(
                BoxDecorationMix(
                  border: BoxBorderMix.all(
                    BorderSideMix(
                      color: FortalTokens.gray12(),
                      width: _selectedRing,
                    ),
                  ),
                ),
              ),
            )
            .swatchChip(BoxStyler().scale(_selectedChipScale)),
      )
      .onFocused(
        ColorPickerStyler().input(
          BoxStyler().border(.all(.color(FortalTokens.gray12()).width(border))),
        ),
      )
      .onFocusVisible(
        ColorPickerStyler()
            .thumb(thumb(focused: true))
            .swatch(BoxStyler().decoration(_focusRing())),
      )
      .variant(
        ContextVariant.widgetState(.error),
        ColorPickerStyler().input(
          BoxStyler().border(.all(.color(FortalTokens.error8()).width(border))),
        ),
      )
      .onDisabled(
        ColorPickerStyler().inputText(TextStyler().color(FortalTokens.gray9())),
      )
      .animate(
        AnimationConfig.curve(
          duration: FortalSpringCurve.css.duration,
          curve: FortalSpringCurve.css,
        ),
      )
      .merge(style);
}

// Mix merges only like kinds of insets. The picker uses symmetric horizontal
// defaults, so express them as start/end when a caller overrides either one.
class _PickerInsets extends Prop<EdgeInsetsGeometry> {
  _PickerInsets(this.horizontal, {this.top, this.bottom})
    : super.fromProp(
        Prop.mix(
          EdgeInsetsMix(
            left: horizontal,
            right: horizontal,
            top: top,
            bottom: bottom,
          ),
        ),
      );

  final double horizontal;
  final double? top;
  final double? bottom;

  @override
  Prop<EdgeInsetsGeometry> mergeProp(Prop<EdgeInsetsGeometry>? other) {
    if (other?.sources.firstOrNull case MixSource(
      mix: EdgeInsetsDirectionalMix(),
    )) {
      return Prop.mix<EdgeInsetsGeometry>(
        EdgeInsetsDirectionalMix(
          start: horizontal,
          end: horizontal,
          top: top,
          bottom: bottom,
        ),
      ).mergeProp(other);
    }
    return super.mergeProp(other);
  }
}

FlexBoxStyler _flexWithInsets({
  _PickerInsets? margin,
  _PickerInsets? padding,
}) => FlexBoxStyler.create(
  box: Prop.mix(BoxStyler.create(margin: margin, padding: padding)),
);

/// The swatch strip's bounds, grown by the panel's padding on every side.
class _StripClip extends CustomClipper<Rect> {
  const _StripClip();

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(_edge);

  @override
  bool shouldReclip(_StripClip oldClipper) => false;
}

/// Fortal's focus ring as shadows: 2px of `focus8`, 2px clear of the box,
/// with the panel showing through the gap.
BoxDecorationMix _focusRing() => BoxDecorationMix(
  boxShadow: [
    BoxShadowMix(
      color: FortalTokens.focus8(),
      spreadRadius: _focusOffset + _focusWidth,
    ),
    BoxShadowMix(
      color: FortalTokens.colorPanelSolid(),
      spreadRadius: _focusOffset,
    ),
  ],
);

/// Painted bottom to top: the soft shadow, the focus ring, the gap that
/// high contrast keeps inside it, the high contrast ring, then the white ring
/// that every thumb has.
///
/// The focus ring sits where Fortal's outline would: 2px clear of the 22px
/// circle, so it covers the outer pixel of the white ring. Under high
/// contrast it moves 2px clear of the dark ring instead.
List<BoxShadowMix> _thumbShadows({
  required bool highContrast,
  required bool focused,
}) {
  ContextToken<double> spread(double normal, double contrast) =>
      ContextToken<double>(
        (context) =>
            highContrast || _themeHighContrast(context) ? contrast : normal,
      );
  final white = spread(focused ? _focusOffset : _thumbRing, _thumbRing)();

  return [
    BoxShadowMix.value(_thumbShadow),
    // Always present, clear when unfocused, so the ring fades in place.
    BoxShadowMix(
      color: focused ? FortalTokens.focus8() : _clearFocus(),
      spreadRadius: spread(
        _focusOffset + _focusWidth,
        _thumbRing + _contrastRingWidth + _focusOffset + _focusWidth,
      )(),
    ),
    BoxShadowMix(
      color: _contrastGap(highContrast, focused)(),
      spreadRadius: spread(
        _focusOffset,
        _thumbRing + _contrastRingWidth + _focusOffset,
      )(),
    ),
    BoxShadowMix(
      color: _contrastRing(highContrast)(),
      spreadRadius: spread(
        focused ? _focusOffset : _thumbRing,
        _thumbRing + _contrastRingWidth,
      )(),
    ),
    BoxShadowMix(color: _white, spreadRadius: white),
  ];
}

/// The panel floats: two soft shadows in light, one deeper shadow in dark.
/// Each is clear in the other mode.
List<BoxShadowMix> _panelShadows() => [
  BoxShadowMix(
    color: _modeColor(light: const Color(0x1F000000))(),
    offset: const Offset(0, 18),
    blurRadius: 30.31,
  ),
  BoxShadowMix(
    color: _modeColor(light: const Color(0x0F000000))(),
    offset: const Offset(0, 2),
    blurRadius: 4.33,
  ),
  BoxShadowMix(
    color: _modeColor(dark: const Color(0x80000000))(),
    offset: const Offset(0, 20),
    blurRadius: 37.24,
  ),
];

ContextToken<Color> _modeColor({
  Color light = const Color(0x00000000),
  Color dark = const Color(0x00000000),
}) => ContextToken<Color>((context) => _isDark(context) ? dark : light);

bool _themeHighContrast(BuildContext context) =>
    FortalTheme.maybeOf(context)?.highContrast ?? false;

bool _isDark(BuildContext context) =>
    FortalTheme.maybeOf(context)?.isDark ?? false;

final _frameEdge = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

/// A faint edge over a painted color, or `gray10` under the theme's switch.
ContextToken<Color> _edgeOver(Color faint) => ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : faint,
);

/// The thumb's outer ring: dark under high contrast, else the white ring's
/// own color so it adds nothing.
ContextToken<Color> _contrastRing(bool flag) => ContextToken<Color>(
  (context) => flag || _themeHighContrast(context) ? _ink : _white,
);

final _clearFocus = ContextToken<Color>(
  (context) => FortalTokens.focus8.resolve(context).withValues(alpha: 0),
);

/// The panel showing between the dark ring and the focus ring. Without high
/// contrast the focus ring touches the white ring and there is no gap.
ContextToken<Color> _contrastGap(bool flag, bool focused) =>
    ContextToken<Color>((context) {
      final panel = FortalTokens.colorPanelSolid.resolve(context);

      return focused && (flag || _themeHighContrast(context))
          ? panel
          : panel.withValues(alpha: 0);
    });

final _checkerColor = ContextToken<Color>(
  (context) =>
      _isDark(context) ? const Color(0xFF4D4D4D) : const Color(0xFFD7D7D7),
);

final _checkerBackground = ContextToken<Color>(
  (context) => _isDark(context) ? const Color(0xFF2E2E2E) : _white,
);

/// The grade a contrast ratio earns for text, by the WCAG 2 thresholds.
enum FortalColorPickerGrade {
  /// 7:1 or more.
  aaa('AAA'),

  /// 4.5:1 or more.
  aa('AA'),

  /// 3:1 or more: enough for large text only.
  aaLarge('AA large'),

  /// Under 3:1.
  fails('Fails');

  const FortalColorPickerGrade(this.label);

  /// The grade's English name.
  final String label;

  /// The grade [ratio] earns.
  static FortalColorPickerGrade of(double ratio) => ratio >= 7
      ? aaa
      : ratio >= 4.5
      ? aa
      : ratio >= 3
      ? aaLarge
      : fails;
}

const _chipSize = 32.0;
const _headerHeight = 32.0;
// With the panel's 4px row gap and the area's 8px inset, the area starts
// 14px under the chip.
const _headerGap = 2.0;
const _headerSpacing = 10.0;
const _partButtonSize = 32.0;
const _partButtonRadius = 12.0;
const _partIconSize = 18.0;
const _pressedScale = 0.96;
const _addIconSize = 16.0;
const _dash = 3.0;
const _sampleSize = Size(36, 28);
const _sampleRadius = 9.0;
const _readoutGap = 10.0;
// Between the readout's lines when large text wraps it.
const _readoutLineGap = 6.0;
const _gradeHeight = 22.0;
const _gradePaddingX = 8.0;
const _triggerHeight = 44.0;
const _titleLeading = 1.15;
const _medium = FontWeight.w500;

final _partMotion = AnimationConfig.curve(
  duration: FortalMotion.fast,
  curve: FortalMotion.easeStandard,
);

bool _contrastMode(BuildContext context, bool flag) =>
    flag || _themeHighContrast(context);

/// The name over the hex text, as the header and the trigger both show it.
class _Title extends StatelessWidget {
  const _Title({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FortalTokens.text1
              .resolve(context)
              .copyWith(
                height: _titleLeading,
                color: FortalTokens.gray11.resolve(context),
              ),
        ),
        Text(
          RemixColorPicker.formatHex(color),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FortalTokens.text2
              .resolve(context)
              .copyWith(
                height: _titleLeading,
                fontWeight: _medium,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: FortalTokens.gray12.resolve(context),
              ),
        ),
      ],
    );
  }
}

/// A 32px circle of [color] over the checker, inside a faint edge.
class _Chip extends StatelessWidget {
  const _Chip({required this.color, required this.highContrast});

  final Color color;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(_chipSize),
      painter: _ChipPainter(
        color: color,
        checker: _checkerColor.resolve(context),
        checkerBackground: _checkerBackground.resolve(context),
        edge: _contrastMode(context, highContrast)
            ? FortalTokens.gray10.resolve(context)
            : _chipEdge,
      ),
    );
  }
}

class _ChipPainter extends CustomPainter {
  const _ChipPainter({
    required this.color,
    required this.checker,
    required this.checkerBackground,
    required this.edge,
  });

  final Color color;
  final Color checker;
  final Color checkerBackground;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    if (color.a < 1) {
      canvas.drawRect(rect, Paint()..color = checkerBackground);
      final dark = Paint()..color = checker;
      for (var y = 0; y * _checkerSize < size.height; y++) {
        for (var x = 0; x * _checkerSize < size.width; x++) {
          if ((x + y).isOdd) {
            canvas.drawRect(
              Rect.fromLTWH(
                x * _checkerSize,
                y * _checkerSize,
                _checkerSize,
                _checkerSize,
              ),
              dark,
            );
          }
        }
      }
    }
    canvas.drawRect(rect, Paint()..color = color);
    canvas.restore();
    canvas.drawCircle(
      rect.center,
      size.shortestSide / 2 - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_ChipPainter old) =>
      old.color != color ||
      old.checker != checker ||
      old.checkerBackground != checkerBackground ||
      old.edge != edge;
}

/// The quiet square button the header uses, and the base of the add button.
IconButtonStyler _partButtonStyle() => IconButtonStyler()
    .animate(_partMotion)
    .alignment(.center)
    .scale(1)
    .size(_partButtonSize, _partButtonSize)
    .borderRadius(.circular(_partButtonRadius))
    .icon(.size(_partIconSize).color(FortalTokens.gray11()))
    .onHovered(
      IconButtonStyler()
          .color(FortalTokens.gray3())
          .icon(.color(FortalTokens.gray12())),
    )
    .onPressed(.scale(_pressedScale))
    .onFocusVisible(.containerEffects(fortalFocusOutline()))
    .onDisabled(.icon(.color(FortalTokens.gray9())));

/// The row that opens a [FortalColorPicker]: a 32px chip of the color, the
/// name over the hex text, and a Done button.
///
/// Pass it to the picker's `header`. The name is 12px `gray11`; the hex text
/// is 13px medium tabular `gray12`. The Done button is a 32px square with a
/// 12px radius and an 18px check in `gray11`; under the pointer it fills
/// with `gray3` and turns `gray12`, and it shrinks to 0.96 while held. A
/// null [onDone] shows no button.
class FortalColorPickerHeader extends StatelessWidget {
  /// Creates the header for [color].
  const FortalColorPickerHeader({
    super.key,
    required this.color,
    this.label = 'Color',
    this.onDone,
    this.doneLabel = 'Done',
    this.highContrast = false,
  });

  /// The picker's current color.
  final Color color;

  /// The color's name, such as "Accent".
  final String label;

  /// Called when the Done button is pressed. Null shows no button.
  ///
  /// Inside a picker, [RemixColorPicker.commitInput] runs before [onDone].
  final VoidCallback? onDone;

  /// The Done button's accessible name.
  final String doneLabel;

  /// Moves the chip's edge to `gray10`. The theme's switch does the same.
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _headerGap),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _headerHeight),
        child: Row(
          children: [
            _Chip(color: color, highContrast: highContrast),
            const SizedBox(width: _headerSpacing),
            Expanded(
              child: MergeSemantics(
                child: _Title(label: label, color: color),
              ),
            ),
            if (onDone case final onDone?)
              RemixIconButton(
                icon: RemixIcons.check,
                semanticLabel: doneLabel,
                onPressed: () {
                  RemixColorPicker.commitInput(context);
                  onDone();
                },
                style: _partButtonStyle(),
              ),
          ],
        ),
      ),
    );
  }
}

/// The contrast readout of a [FortalColorPicker]: a sample of [color] on
/// [background], their WCAG 2 contrast ratio, a caption and the grade.
///
/// Pass it to the picker's `details`. The sample is a 36 by 28px box with a
/// 9px radius and a `gray7` edge. The ratio is 13px medium tabular `gray12`;
/// the caption is 12px `gray11` and gives way first. The grade sits in a 22px
/// pill: `success` for AAA and AA, `warning` for AA large, `error8` for
/// Fails, each on a tint of itself. A color that is not opaque is measured
/// as it shows over [background].
///
/// Large text grows the sample and the pill past those sizes rather than
/// cutting their text. When the sample, ratio and grade no longer fit on one
/// line, the sample, ratio and caption wrap, and the grade moves below them,
/// to the line's end.
///
/// [highContrast], or the theme's switch, moves the sample's edge to
/// `gray10` and the grade's text to `gray12`.
class FortalColorPickerContrast extends StatelessWidget {
  /// Creates the readout for [color] on [background].
  const FortalColorPickerContrast({
    super.key,
    required this.color,
    this.background = _white,
    this.caption = 'against background',
    this.gradeLabel = _gradeLabel,
    this.semanticLabel = _contrastSemanticLabel,
    this.highContrast = false,
  });

  /// The picker's current color.
  final Color color;

  /// The opaque surface the color is read against.
  final Color background;

  /// The words after the ratio.
  final String caption;

  /// Names a grade. Defaults to its English name.
  final String Function(FortalColorPickerGrade grade) gradeLabel;

  /// The sentence given to assistive technology in place of the row's parts.
  /// Receives the unrounded ratio and the grade it earns.
  final String Function(double ratio, FortalColorPickerGrade grade)
  semanticLabel;

  /// Moves the sample's edge to `gray10` and the grade's text to `gray12`.
  final bool highContrast;

  /// The WCAG 2 contrast ratio of [color], as it shows over [background],
  /// against [background].
  static double ratioOf(Color color, Color background) {
    final surface = background.withValues(colorSpace: .sRGB);

    return computeContrastRatio(
      Color.alphaBlend(color.withValues(colorSpace: .sRGB), surface),
      surface,
    );
  }

  static String _gradeLabel(FortalColorPickerGrade grade) => grade.label;

  static String _formatRatio(
    double ratio,
    FortalColorPickerGrade grade, {
    bool spoken = false,
  }) {
    final rounded = (ratio * 100).round() / 100;
    final text = rounded.toStringAsFixed(2);
    if (FortalColorPickerGrade.of(rounded) == grade) return text;

    // Rounding up to a cutoff must not imply a pass. All three cutoffs
    // fit in one decimal place, leaving room for the less-than sign.
    return spoken ? 'below $text' : '<${rounded.toStringAsFixed(1)}';
  }

  static String _contrastSemanticLabel(
    double ratio,
    FortalColorPickerGrade grade,
  ) {
    final verdict = grade == .fails ? 'fails' : 'passes ${grade.label}';

    return 'Contrast ${_formatRatio(ratio, grade, spoken: true)} to 1, $verdict';
  }

  @override
  Widget build(BuildContext context) {
    final contrast = _contrastMode(context, highContrast);
    final ratio = ratioOf(color, background);
    final grade = FortalColorPickerGrade.of(ratio);
    final (toneToken, tint) = switch (grade) {
      .aaa || .aa => (FortalTokens.success, 0.14),
      .aaLarge => (FortalTokens.warning, 0.16),
      .fails => (FortalTokens.error8, 0.12),
    };
    final tone = toneToken.resolve(context);
    final ink = FortalTokens.gray12.resolve(context);
    final small = FortalTokens.text1.resolve(context);
    final body = FortalTokens.text2
        .resolve(context)
        .copyWith(fontWeight: _medium);
    final sampleStyle = body.copyWith(color: color);
    final ratioText = '${_formatRatio(ratio, grade)}:1';
    final ratioStyle = body.copyWith(
      color: ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final label = gradeLabel(grade);
    final gradeStyle = small.copyWith(
      fontWeight: _medium,
      color: contrast ? ink : tone,
    );

    final sample = Container(
      // At least 36 by 28, growing with large text.
      constraints: BoxConstraints(
        minWidth: _sampleSize.width,
        minHeight: _sampleSize.height,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(_sampleRadius),
        border: Border.all(
          color: (contrast ? FortalTokens.gray10 : FortalTokens.gray7).resolve(
            context,
          ),
        ),
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Text('Aa', style: sampleStyle),
      ),
    );
    final ratioLabel = Text(
      ratioText,
      style: ratioStyle,
      textDirection: TextDirection.ltr,
    );
    final captionLabel = Text(
      caption,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: small.copyWith(color: FortalTokens.gray11.resolve(context)),
    );
    final pill = RemixReducedMotionBuilder(
      builder: (context, reduceMotion) => AnimatedContainer(
        duration: reduceMotion ? Duration.zero : FortalMotion.standard,
        curve: FortalMotion.easeStandard,
        // At least 22 tall, growing with large text.
        constraints: const BoxConstraints(minHeight: _gradeHeight),
        padding: const EdgeInsets.symmetric(horizontal: _gradePaddingX),
        decoration: ShapeDecoration(
          color: tone.withValues(alpha: tint),
          shape: const StadiumBorder(),
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          // Wraps only when a long grade name is wider than the readout.
          child: Text(label, style: gradeStyle),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: semanticLabel(ratio, grade),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(
            left: _inset,
            top: _swatchesGap,
            right: _inset,
          ),
          child: _ContrastLayout(
            children: [
              sample,
              ratioLabel,
              captionLabel,
              // In a Wrap this takes its own line and puts the pill at its end.
              Align(
                alignment: AlignmentDirectional.centerEnd,
                heightFactor: 1,
                child: pill,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContrastLayout extends MultiChildRenderObjectWidget {
  const _ContrastLayout({required super.children});

  @override
  _RenderContrastLayout createRenderObject(BuildContext context) =>
      _RenderContrastLayout(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderContrastLayout renderObject,
  ) => renderObject.textDirection = Directionality.of(context);
}

/// A single line with a flexible caption while the sample, ratio and pill fit.
/// Otherwise use Flutter's normal wrap layout on these same children.
class _RenderContrastLayout extends RenderWrap {
  _RenderContrastLayout(TextDirection direction)
    : super(
        textDirection: direction,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: _readoutGap,
        runSpacing: _readoutLineGap,
      );

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    3 * spacing,
    (width, child) => width + child.getMaxIntrinsicWidth(height),
  );

  Size? _inline(
    BoxConstraints bounds,
    ChildLayouter layoutChild, {
    void Function(RenderBox child, BoxConstraints constraints, Offset offset)?
    place,
  }) {
    final [sample, ratio, caption, pill] = getChildrenAsList();
    final natural = BoxConstraints(maxHeight: bounds.maxHeight);
    final sampleSize = layoutChild(sample, natural);
    final ratioSize = layoutChild(ratio, natural);
    final pillSize = layoutChild(pill, natural);
    final fixed =
        sampleSize.width + ratioSize.width + pillSize.width + 3 * spacing;
    if (fixed > bounds.maxWidth) return null;

    final captionConstraints = bounds.hasBoundedWidth
        ? natural.tighten(width: bounds.maxWidth - fixed)
        : natural;
    final captionSize = layoutChild(caption, captionConstraints);
    final size = bounds.constrain(
      Size(
        fixed + captionSize.width,
        math.max(
          math.max(sampleSize.height, ratioSize.height),
          math.max(captionSize.height, pillSize.height),
        ),
      ),
    );
    if (place != null) {
      var start = 0.0;
      for (final (child, extent, constraints) in [
        (sample, sampleSize, natural),
        (ratio, ratioSize, natural),
        (caption, captionSize, captionConstraints),
        (pill, pillSize, natural),
      ]) {
        final x = textDirection == TextDirection.rtl
            ? size.width - start - extent.width
            : start;
        place(child, constraints, Offset(x, (size.height - extent.height) / 2));
        start += extent.width + spacing;
      }
    }
    return size;
  }

  @override
  void performLayout() {
    final inline = _inline(
      constraints,
      ChildLayoutHelper.layoutChild,
      place: (child, _, offset) =>
          (child.parentData! as WrapParentData).offset = offset,
    );
    if (inline == null) {
      super.performLayout();
    } else {
      size = inline;
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _inline(constraints, ChildLayoutHelper.dryLayoutChild) ??
      super.computeDryLayout(constraints);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    double? highest;
    final inline = _inline(
      constraints,
      ChildLayoutHelper.dryLayoutChild,
      place: (child, childConstraints, offset) {
        final distance = child.getDryBaseline(childConstraints, baseline);
        if (distance != null) {
          highest = math.min(highest ?? double.infinity, offset.dy + distance);
        }
      },
    );
    return inline == null
        ? super.computeDryBaseline(constraints, baseline)
        : highest;
  }
}

/// The button that asks the app to save the current color as a swatch: a
/// 30px circle with a dashed `gray8` edge and a 16px plus in `gray11`.
///
/// Pass it to the picker's `swatchesLeading`. The app owns the swatch list:
/// [onPressed] only reports the request. Under the pointer the plus turns
/// `gray12`; the button shrinks to 0.96 while held. [highContrast], or the
/// theme's switch, moves the dashed edge to `gray10`.
class FortalColorPickerAddSwatch extends StatefulWidget {
  /// Creates the add button.
  const FortalColorPickerAddSwatch({
    super.key,
    required this.onPressed,
    this.semanticLabel = 'Save color',
    this.highContrast = false,
  });

  /// Called when the button is pressed. Null disables it.
  ///
  /// Inside a picker, [RemixColorPicker.commitInput] runs first. If a color
  /// change is pending, the button calls the callback from the rebuilt
  /// swatch row so it captures the color the owner accepted.
  final VoidCallback? onPressed;

  /// The button's accessible name, such as "Save #2F6BFF".
  final String semanticLabel;

  /// Moves the dashed edge to `gray10`. The theme's switch does the same.
  final bool highContrast;

  @override
  State<FortalColorPickerAddSwatch> createState() =>
      _FortalColorPickerAddSwatchState();
}

class _FortalColorPickerAddSwatchState
    extends State<FortalColorPickerAddSwatch> {
  void _save() {
    RemixColorPicker.commitInput(
      context,
      onCommitted: () => widget.onPressed?.call(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedRingPainter(
        (_contrastMode(context, widget.highContrast)
                ? FortalTokens.gray10
                : FortalTokens.gray8)
            .resolve(context),
      ),
      child: RemixIconButton(
        icon: RemixIcons.plus,
        semanticLabel: widget.semanticLabel,
        onPressed: widget.onPressed == null ? null : _save,
        style: _partButtonStyle()
            .size(_swatchSize, _swatchSize)
            .borderRadius(.circular(_swatchSize / 2))
            .icon(.size(_addIconSize))
            .onHovered(.color(const Color(0x00000000))),
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Path()..addOval((Offset.zero & size).deflate(0.5));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (final metric in ring.computeMetrics()) {
      // A whole number of dashes, so the ring closes without a short one.
      final count = (metric.length / (_dash * 2)).round();
      final period = metric.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(
          metric.extractPath(i * period, i * period + period / 2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}

/// A swatch trigger that opens the Fortal color picker in a popover.
///
/// The picker is the popover's panel: the popover adds no frame, padding or
/// blur of its own.
///
/// The trigger is a 44px pill on the raised surface with a `gray7` edge: a
/// 32px chip of the color, then [label] over the hex text. Larger text makes
/// it taller. Its edge turns `gray8` under the pointer, and keyboard focus
/// draws Fortal's focus ring. The popover owns the trigger's press, focus and
/// semantics.
///
/// The panel opens over the trigger, corner on corner, and shows the header
/// with a Done button that closes it, the picker's controls, the contrast
/// readout against [contrastBackground], and the swatches. It stays above the
/// keyboard and inside the view, and scrolls when it is taller than the space
/// it has. A null
/// [contrastBackground] hides the readout. [onAddSwatch] shows the add
/// button; the app owns [swatches] and decides what a request adds.
class FortalColorPickerPopover extends StatefulWidget {
  /// Creates a swatch trigger for [value].
  const FortalColorPickerPopover({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Color',
    this.contrastBackground = _white,
    this.swatches = const [],
    this.onAddSwatch,
    this.showAlpha = true,
    this.showInput = true,
    this.highContrast = false,
    this.labels = const RemixColorPickerLabels(),
    this.doneLabel = 'Done',
    this.addSwatchLabel = 'Save color',
    this.semanticLabel,
    this.controller,
    this.style = const ColorPickerStyler.create(),
  });

  /// The color the caller owns.
  final HSVColor value;

  /// Called with each requested color. Null makes the picker read-only.
  final ValueChanged<HSVColor>? onChanged;

  /// The color's name, shown on the trigger and in the header.
  final String label;

  /// The surface the contrast readout measures against. Null hides it.
  final Color? contrastBackground;

  /// Colors offered as one-press choices.
  final List<Color> swatches;

  /// Called when the add button is pressed. Null shows no add button.
  final VoidCallback? onAddSwatch;

  /// Whether to show the opacity bar.
  final bool showAlpha;

  /// Whether to show the hex input.
  final bool showInput;

  /// Raises the edges of the trigger and the panel to `gray10`.
  final bool highContrast;

  /// The picker's words for assistive technology.
  final RemixColorPickerLabels labels;

  /// The Done button's accessible name.
  final String doneLabel;

  /// The add button's accessible name.
  final String addSwatchLabel;

  /// The trigger's accessible name. Defaults to [label] and the hex text.
  final String? semanticLabel;

  /// Opens and closes the panel from code.
  final MenuController? controller;

  /// Merged onto the panel's style.
  final ColorPickerStyler style;

  @override
  State<FortalColorPickerPopover> createState() =>
      _FortalColorPickerPopoverState();
}

class _FortalColorPickerPopoverState extends State<FortalColorPickerPopover> {
  final _ownController = MenuController();
  final _triggerKey = GlobalKey();
  // Larger text makes the trigger taller than its 44px minimum.
  double _openTriggerHeight = _triggerHeight;

  MenuController get _controller => widget.controller ?? _ownController;

  void _openOverTrigger(Offset? _, VoidCallback showOverlay) {
    final trigger = _triggerKey.currentContext?.findRenderObject();
    if (trigger is RenderBox && trigger.size.height != _openTriggerHeight) {
      setState(() => _openTriggerHeight = trigger.size.height);
    }
    showOverlay();
  }

  @override
  Widget build(BuildContext context) {
    final FortalColorPickerPopover(
      :value,
      :label,
      :contrastBackground,
      :onAddSwatch,
      :highContrast,
    ) = widget;
    final color = widget.showAlpha
        ? value.toColor()
        : value.withAlpha(1).toColor();
    final border = FortalTokens.borderWidth1.resolve(context);

    return RemixPopover(
      controller: _controller,
      semanticLabel:
          widget.semanticLabel ??
          '$label, ${RemixColorPicker.formatHex(color)}',
      onOpenRequested: _openOverTrigger,
      // The panel covers the trigger, one pixel out on each side, unless the
      // viewport edge clamps it.
      positioning: OverlayPositionConfig(
        side: .bottom,
        alignment: .start,
        sideOffset: -_openTriggerHeight - border,
        alignmentOffset: -border,
      ),
      constrainToAvailableSpace: true,
      avoidViewInsets: true,
      popoverChild: SingleChildScrollView(
        child: FortalColorPicker(
          highContrast: highContrast,
          style: widget.style,
          value: value,
          onChanged: widget.onChanged,
          showAlpha: widget.showAlpha,
          showInput: widget.showInput,
          swatches: widget.swatches,
          labels: widget.labels,
          semanticLabel: label,
          header: (context, value) => FortalColorPickerHeader(
            color: color,
            label: label,
            doneLabel: widget.doneLabel,
            highContrast: highContrast,
            onDone: _controller.close,
          ),
          details: contrastBackground == null
              ? null
              : (context, value) => FortalColorPickerContrast(
                  color: value.toColor(),
                  background: contrastBackground,
                  highContrast: highContrast,
                ),
          swatchesLeading: onAddSwatch == null
              ? null
              : (context, value) => FortalColorPickerAddSwatch(
                  onPressed: onAddSwatch,
                  semanticLabel: widget.addSwatchLabel,
                  highContrast: highContrast,
                ),
        ),
      ),
      child: FocusVisibilityScope(
        child: _Trigger(
          key: _triggerKey,
          color: color,
          label: label,
          highContrast: highContrast,
        ),
      ),
    );
  }
}

/// What the trigger shows. The popover around it owns press and focus; this
/// reads the states the popover publishes.
class _Trigger extends StatelessWidget {
  const _Trigger({
    super.key,
    required this.color,
    required this.label,
    required this.highContrast,
  });

  final Color color;
  final String label;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final states = NakedPopoverState.maybeOf(context)?.states ?? const {};
    final ringed =
        states.contains(WidgetState.focused) && FocusVisibility.of(context);
    final outline = fortalFocusOutline().resolve(context);
    final edge = _contrastMode(context, highContrast)
        ? FortalTokens.gray10
        : states.contains(WidgetState.hovered)
        ? FortalTokens.gray8
        : FortalTokens.gray7;

    return CustomPaint(
      foregroundPainter: ringed
          ? _PillRingPainter(
              color: outline.outline.color,
              width: outline.outline.width,
              offset: outline.outlineOffset,
            )
          : null,
      child: RemixReducedMotionBuilder(
        builder: (context, reduceMotion) => AnimatedContainer(
          duration: reduceMotion ? Duration.zero : FortalMotion.fast,
          curve: FortalMotion.easeStandard,
          constraints: const BoxConstraints(minHeight: _triggerHeight),
          // One pixel less than the header's inset above and below: with the
          // 1px edge, the 32px chip fills the pill's 44px exactly.
          padding: const EdgeInsetsDirectional.fromSTEB(
            _edge,
            _edge - 1,
            _padding + 2,
            _edge - 1,
          ),
          decoration: BoxDecoration(
            color: FortalTokens.colorPanelSolid.resolve(context),
            borderRadius: BorderRadius.circular(_triggerHeight / 2),
            border: Border.all(
              color: edge.resolve(context),
              width: FortalTokens.borderWidth1.resolve(context),
            ),
            boxShadow: FortalTokens.shadow1.resolve(context),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Chip(color: color, highContrast: highContrast),
              const SizedBox(width: _headerSpacing),
              Flexible(
                child: _Title(label: label, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fortal's focus ring around the trigger, clear of its edge and concentric
/// with its corners when larger text makes it taller.
class _PillRingPainter extends CustomPainter {
  const _PillRingPainter({
    required this.color,
    required this.width,
    required this.offset,
  });

  final Color color;
  final double width;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    final grow = offset + width / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(grow),
        Radius.circular(_triggerHeight / 2 + grow),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_PillRingPainter old) =>
      old.color != color || old.width != width || old.offset != offset;
}
