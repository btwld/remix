import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

part 'color_picker.g.dart';

const _width = 304.0;
const _padding = 14.0;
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
      .padding(.all(_padding))
      .border(.all(.color(frame).width(border)))
      .borderRadius(.circular(_panelRadius))
      .color(FortalTokens.colorPanelSolid())
      .shadows(_panelShadows())
      .spacing(_barGap)
      .area(
        BoxStyler()
            .height(_areaHeight)
            .margin(.only(bottom: _areaGap))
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
        BoxStyler()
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
        BoxStyler()
            .height(_inputHeight)
            .margin(.only(top: _inputGap))
            .padding(.horizontal(_inputPaddingX))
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
        FlexBoxStyler()
            .spacing(_swatchGap)
            .minHeight(_swatchRowHeight)
            .crossAxisAlignment(.center)
            .margin(.only(top: _swatchesGap)),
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
