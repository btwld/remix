import 'dart:collection' show UnmodifiableListView;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_fonts/remix_ui_fonts.dart';

import 'computed.dart';
import 'fortal_colors.dart' as colors;
import 'palette.dart';
import 'theme_scope.dart' show UiTheme;
import 'tokens.dart';

/// Fortal accents, named for Fortaleza landscapes and coastal materials.
/// Every accent shares one untinted neutral; an accent recolours selection
/// controls, accent text, soft tints, the focus outline and chart series.
/// Error roles use a dedicated red palette that is not a selectable accent.
enum UiAccentColor { orla, mar, ceu, serra, sol, duna, caju, jambo }

/// Theme-level radius multipliers.
enum UiRadius { none, small, medium, large, full }

/// Background treatment used by floating panels.
enum UiPanelBackground { solid, translucent }

/// Discrete theme scaling values supported by Fortal.
enum UiScaling {
  percent90(0.9),
  percent95(0.95),
  percent100(1.0),
  percent105(1.05),
  percent110(1.1);

  const UiScaling(this.factor);

  /// Numeric multiplier represented by this preset.
  final double factor;
}

/// Appearance selection for a Fortal scope. A root defaults to system;
/// a nested scope inherits its parent's selection when mode is omitted.
enum UiThemeMode { system, light, dark }

/// Partial theme values applied by a [UiTheme].
@immutable
class UiThemeConfig {
  const UiThemeConfig({
    this.accent,
    this.accentPalette,
    this.brightness,
    this.panelBackground,
    this.radius,
    this.scaling,
    this.hasBackground,
    this.highContrast,
    this.fontFamily,
    this.displayFontFamily,
    this.monoFontFamily,
  });

  final UiAccentColor? accent;

  /// Optional seed-generated brand palette, overriding the named accent.
  final UiColorTheme? accentPalette;
  final Brightness? brightness;
  final UiPanelBackground? panelBackground;
  final UiRadius? radius;
  final UiScaling? scaling;
  final bool? hasBackground;

  /// Moves the foundation's low-contrast boundaries (control borders, the off
  /// track, thumb outlines, mark fills and accent text) to values that meet
  /// Fortal's contrast gates. Per-family `highContrast` parameters keep their
  /// step-12 treatment on top of it.
  final bool? highContrast;

  /// Family of body text, `text1` to `text6` and typed field text.
  final String? fontFamily;

  /// Family of display text, `text7` to `text9`.
  final String? displayFontFamily;

  /// Family of code and keyboard text.
  final String? monoFontFamily;

  bool get isDark => brightness == .dark;

  UiThemeConfig copyWith({
    UiAccentColor? accent,
    UiColorTheme? accentPalette,
    Brightness? brightness,
    UiPanelBackground? panelBackground,
    UiRadius? radius,
    UiScaling? scaling,
    bool? hasBackground,
    bool? highContrast,
    String? fontFamily,
    String? displayFontFamily,
    String? monoFontFamily,
  }) => UiThemeConfig(
    accent: accent ?? this.accent,
    accentPalette:
        accentPalette ?? (accent == null ? this.accentPalette : null),
    brightness: brightness ?? this.brightness,
    panelBackground: panelBackground ?? this.panelBackground,
    radius: radius ?? this.radius,
    scaling: scaling ?? this.scaling,
    hasBackground: hasBackground ?? this.hasBackground,
    highContrast: highContrast ?? this.highContrast,
    fontFamily: fontFamily ?? this.fontFamily,
    displayFontFamily: displayFontFamily ?? this.displayFontFamily,
    monoFontFamily: monoFontFamily ?? this.monoFontFamily,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UiThemeConfig &&
          accent == other.accent &&
          accentPalette == other.accentPalette &&
          brightness == other.brightness &&
          panelBackground == other.panelBackground &&
          radius == other.radius &&
          scaling == other.scaling &&
          hasBackground == other.hasBackground &&
          highContrast == other.highContrast &&
          fontFamily == other.fontFamily &&
          displayFontFamily == other.displayFontFamily &&
          monoFontFamily == other.monoFontFamily;

  @override
  int get hashCode => Object.hash(
    accent,
    accentPalette,
    brightness,
    panelBackground,
    radius,
    scaling,
    hasBackground,
    highContrast,
    fontFamily,
    displayFontFamily,
    monoFontFamily,
  );
}

/// Fully resolved theme values inherited by a Fortal subtree.
@immutable
class UiThemeData extends UiThemeConfig {
  const UiThemeData({
    required UiAccentColor super.accent,
    super.accentPalette,
    required Brightness super.brightness,
    required UiPanelBackground super.panelBackground,
    required UiRadius super.radius,
    required UiScaling super.scaling,
    required bool super.hasBackground,
    bool super.highContrast = false,
    super.fontFamily,
    super.displayFontFamily,
    super.monoFontFamily,
  });

  /// The preset's light appearance, with editable design options.
  ///
  /// Body text is set in Inter and display text in Geist. Pass a null family
  /// through the unnamed constructor to leave one to the application.
  const UiThemeData.light({
    UiAccentColor accent = UiAccentColor.orla,
    UiColorTheme? accentPalette,
    UiPanelBackground panelBackground = UiPanelBackground.solid,
    UiRadius radius = UiRadius.medium,
    UiScaling scaling = UiScaling.percent100,
    bool hasBackground = true,
    bool highContrast = false,
    String? fontFamily = RemixFonts.inter,
    String? displayFontFamily = RemixFonts.geist,
    String? monoFontFamily = RemixFonts.geistMono,
  }) : this(
         accent: accent,
         accentPalette: accentPalette,
         brightness: Brightness.light,
         panelBackground: panelBackground,
         radius: radius,
         scaling: scaling,
         hasBackground: hasBackground,
         highContrast: highContrast,
         fontFamily: fontFamily,
         displayFontFamily: displayFontFamily,
         monoFontFamily: monoFontFamily,
       );

  /// The preset's dark appearance, with editable design options.
  const UiThemeData.dark({
    UiAccentColor accent = UiAccentColor.orla,
    UiColorTheme? accentPalette,
    UiPanelBackground panelBackground = UiPanelBackground.solid,
    UiRadius radius = UiRadius.medium,
    UiScaling scaling = UiScaling.percent100,
    bool hasBackground = true,
    bool highContrast = false,
    String? fontFamily = RemixFonts.inter,
    String? displayFontFamily = RemixFonts.geist,
    String? monoFontFamily = RemixFonts.geistMono,
  }) : this(
         accent: accent,
         accentPalette: accentPalette,
         brightness: Brightness.dark,
         panelBackground: panelBackground,
         radius: radius,
         scaling: scaling,
         hasBackground: hasBackground,
         highContrast: highContrast,
         fontFamily: fontFamily,
         displayFontFamily: displayFontFamily,
         monoFontFamily: monoFontFamily,
       );

  @override
  UiAccentColor get accent => super.accent!;
  @override
  Brightness get brightness => super.brightness!;
  @override
  UiPanelBackground get panelBackground => super.panelBackground!;
  @override
  UiRadius get radius => super.radius!;
  @override
  UiScaling get scaling => super.scaling!;
  @override
  bool get hasBackground => super.hasBackground!;
  @override
  bool get highContrast => super.highContrast!;

  @override
  bool get isDark => brightness == .dark;

  @override
  UiThemeData copyWith({
    UiAccentColor? accent,
    UiColorTheme? accentPalette,
    Brightness? brightness,
    UiPanelBackground? panelBackground,
    UiRadius? radius,
    UiScaling? scaling,
    bool? hasBackground,
    bool? highContrast,
    String? fontFamily,
    String? displayFontFamily,
    String? monoFontFamily,
  }) => UiThemeData(
    accent: accent ?? this.accent,
    accentPalette:
        accentPalette ?? (accent == null ? this.accentPalette : null),
    brightness: brightness ?? this.brightness,
    panelBackground: panelBackground ?? this.panelBackground,
    radius: radius ?? this.radius,
    scaling: scaling ?? this.scaling,
    hasBackground: hasBackground ?? this.hasBackground,
    highContrast: highContrast ?? this.highContrast,
    fontFamily: fontFamily ?? this.fontFamily,
    displayFontFamily: displayFontFamily ?? this.displayFontFamily,
    monoFontFamily: monoFontFamily ?? this.monoFontFamily,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UiThemeData &&
          accent == other.accent &&
          accentPalette == other.accentPalette &&
          brightness == other.brightness &&
          panelBackground == other.panelBackground &&
          radius == other.radius &&
          scaling == other.scaling &&
          hasBackground == other.hasBackground &&
          highContrast == other.highContrast &&
          fontFamily == other.fontFamily &&
          displayFontFamily == other.displayFontFamily &&
          monoFontFamily == other.monoFontFamily;

  @override
  int get hashCode => Object.hash(
    accent,
    accentPalette,
    brightness,
    panelBackground,
    radius,
    scaling,
    hasBackground,
    highContrast,
    fontFamily,
    displayFontFamily,
    monoFontFamily,
  );
}

/// The token maps already built, by theme.
///
/// A scope rebuilds whenever its parent does, and nested scopes are common: a
/// table of status badges holds one per row. Building a map resolves every
/// computed role, so each distinct theme is built once and then shared. The
/// same instance also lets Mix skip comparing the map entry by entry.
final _scopeTokens = <UiThemeData, Map<MixToken<Object?>, Object>>{};

/// Themes kept before the cache starts over. An application has two
/// appearances and a handful of nested accents; a theme animated through
/// custom palettes must not grow the cache without bound.
const _scopeTokensLimit = 64;

/// Returns the token map for a Fortal scope. Used by [UiTheme].
///
/// The map is shared between scopes with an equal [theme] and cannot be
/// modified.
Map<MixToken<Object?>, Object> buildUiScopeTokens(UiThemeData theme) {
  final cached = _scopeTokens[theme];
  if (cached != null) return cached;
  if (_scopeTokens.length >= _scopeTokensLimit) _scopeTokens.clear();

  return _scopeTokens[theme] = Map.unmodifiable(_buildScopeTokens(theme));
}

Map<MixToken<Object?>, Object> _buildScopeTokens(UiThemeData theme) {
  final tokens = resolveUiTokens(theme);
  final scaling = theme.scaling.factor;
  final shadows = buildUiShadows(isDark: theme.isDark);
  // Error roles never follow the accent or a custom palette.
  final error = theme.isDark
      ? colors.uiError.dark.scale
      : colors.uiError.light.scale;
  final functional = tokens.functional;
  TextStyle text(
    double size, {
    required double leading,
    required double tracking,
    String? family,
  }) => TextStyle(
    fontFamily: family ?? theme.fontFamily,
    fontSize: size * scaling,
    letterSpacing: tracking * size * scaling,
    height: leading,
    // CSS splits leading evenly around the glyphs; Flutter's default places
    // it by font metrics, which sits a label off-centre in a control sized to
    // the line height.
    leadingDistribution: TextLeadingDistribution.even,
  );
  TextStyle body(
    double size, {
    double leading = 1.4,
    double tracking = -0.01,
  }) => text(size, leading: leading, tracking: tracking);
  TextStyle display(double size) => text(
    size,
    leading: 1.1,
    tracking: -0.03,
    family: theme.displayFontFamily ?? theme.fontFamily,
  );

  final colorTokens = {
    // Role and functional tokens
    UiTokens.colorBackground: tokens.colorBackground,
    UiTokens.colorSurface: tokens.colorSurface,
    UiTokens.segmentedControlIndicatorBackground: theme.isDark
        ? tokens.gray.scale.alphaStep(3)
        : tokens.colorBackground,
    UiTokens.colorPanelSolid: tokens.colorPanelSolid,
    UiTokens.colorPanelTranslucent: tokens.colorPanelTranslucent,
    UiTokens.colorPanel: theme.panelBackground == .solid
        ? tokens.colorPanelSolid
        : tokens.colorPanelTranslucent,
    UiTokens.colorOverlay: tokens.colorOverlay,
    UiTokens.controlBorder: tokens.controlBorder,
    UiTokens.controlTrack: tokens.controlTrack,
    UiTokens.controlTrackHover: functional.controlTrackHover,
    UiTokens.controlThumb: functional.controlThumb,
    UiTokens.accentThumbRing: tokens.accentThumbRing,
    UiTokens.success: functional.success,
    UiTokens.warning: functional.warning,
    UiTokens.info: functional.info,
    UiTokens.toneTeal: functional.toneTeal,
    UiTokens.toneSky: functional.toneSky,
    UiTokens.toneOrchid: functional.toneOrchid,
    UiTokens.toneViolet: functional.toneViolet,
    UiTokens.toneRose: functional.toneRose,
    UiTokens.toneAmber: functional.toneAmber,
    UiTokens.toneGreen: functional.toneGreen,
    UiTokens.sliderHighContrastOverlay: theme.isDark
        ? const Color(0x00000000)
        : tokens.blackAlpha[8]!,
    UiTokens.error3: error.step(3),
    UiTokens.error7: error.step(7),
    UiTokens.error8: error.step(8),
    UiTokens.error9: error.step(9),
    UiTokens.error11: error.step(11),
    UiTokens.error12: error.step(12),
    UiTokens.errorA7: error.alphaStep(7),
    ..._accentColorTokens(tokens),
    // Gray steps
    UiTokens.gray1: tokens.gray.scale.step(1),
    UiTokens.gray2: tokens.gray.scale.step(2),
    UiTokens.gray3: tokens.gray.scale.step(3),
    UiTokens.gray4: tokens.gray.scale.step(4),
    UiTokens.gray5: tokens.gray.scale.step(5),
    UiTokens.gray6: tokens.gray.scale.step(6),
    UiTokens.gray7: tokens.gray.scale.step(7),
    UiTokens.gray8: tokens.gray.scale.step(8),
    UiTokens.gray9: tokens.gray.scale.step(9),
    UiTokens.gray10: tokens.gray.scale.step(10),
    UiTokens.gray11: tokens.gray.scale.step(11),
    UiTokens.gray12: tokens.gray.scale.step(12),
    // Gray role tokens (from resolved colors)
    UiTokens.graySurface: tokens.gray.surface,
    UiTokens.grayIndicator: tokens.gray.indicator,
    UiTokens.grayTrack: tokens.gray.track,
    UiTokens.grayContrast: tokens.gray.contrast,
    // Gray alpha a1..a12
    UiTokens.grayA1: tokens.gray.scale.alphaStep(1),
    UiTokens.grayA2: tokens.gray.scale.alphaStep(2),
    UiTokens.grayA3: tokens.gray.scale.alphaStep(3),
    UiTokens.grayA4: tokens.gray.scale.alphaStep(4),
    UiTokens.grayA5: tokens.gray.scale.alphaStep(5),
    UiTokens.grayA6: tokens.gray.scale.alphaStep(6),
    UiTokens.grayA7: tokens.gray.scale.alphaStep(7),
    UiTokens.grayA8: tokens.gray.scale.alphaStep(8),
    UiTokens.grayA9: tokens.gray.scale.alphaStep(9),
    UiTokens.grayA10: tokens.gray.scale.alphaStep(10),
    UiTokens.grayA11: tokens.gray.scale.alphaStep(11),
    UiTokens.grayA12: tokens.gray.scale.alphaStep(12),
    // Neutral helpers derived from primitives
    UiTokens.blackA1: tokens.blackAlpha[1]!,
    UiTokens.blackA2: tokens.blackAlpha[2]!,
    UiTokens.blackA3: tokens.blackAlpha[3]!,
    UiTokens.blackA4: tokens.blackAlpha[4]!,
    UiTokens.blackA5: tokens.blackAlpha[5]!,
    UiTokens.blackA6: tokens.blackAlpha[6]!,
    UiTokens.blackA7: tokens.blackAlpha[7]!,
    UiTokens.blackA8: tokens.blackAlpha[8]!,
    UiTokens.blackA9: tokens.blackAlpha[9]!,
    UiTokens.blackA10: tokens.blackAlpha[10]!,
    UiTokens.blackA11: tokens.blackAlpha[11]!,
    UiTokens.blackA12: tokens.blackAlpha[12]!,
    UiTokens.whiteA1: tokens.whiteAlpha[1]!,
    UiTokens.whiteA2: tokens.whiteAlpha[2]!,
    UiTokens.whiteA3: tokens.whiteAlpha[3]!,
    UiTokens.whiteA4: tokens.whiteAlpha[4]!,
    UiTokens.whiteA5: tokens.whiteAlpha[5]!,
    UiTokens.whiteA6: tokens.whiteAlpha[6]!,
    UiTokens.whiteA7: tokens.whiteAlpha[7]!,
    UiTokens.whiteA8: tokens.whiteAlpha[8]!,
    UiTokens.whiteA9: tokens.whiteAlpha[9]!,
    UiTokens.whiteA10: tokens.whiteAlpha[10]!,
    UiTokens.whiteA11: tokens.whiteAlpha[11]!,
    UiTokens.whiteA12: tokens.whiteAlpha[12]!,
    UiTokens.shadowStroke: tokens.shadowStroke,
    UiTokens.grayStroke3: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(3),
      tokens.gray.scale.step(3),
      0.25,
    ),
    UiTokens.grayStroke4: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(4),
      tokens.gray.scale.step(4),
      0.25,
    ),
    UiTokens.grayStroke5: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(5),
      tokens.gray.scale.step(5),
      0.25,
    ),
    UiTokens.grayStroke6: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(6),
      tokens.gray.scale.step(6),
      0.25,
    ),
    UiTokens.grayStroke7: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(7),
      tokens.gray.scale.step(7),
      0.25,
    ),
    UiTokens.dataTableBorder: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(5),
      tokens.gray.scale.step(6),
      0.5,
    ),
  };
  final allTokens = <MixToken<Object?>, Object>{
    ...colorTokens,
    UiTokens.panelBlur: theme.panelBackground == UiPanelBackground.translucent
        ? 64.0
        : 0.0,
    UiTokens.activityMaxHeight: 200.0 * scaling,
    UiTokens.dataTableSortIconSize1: 14.0 * scaling,
    UiTokens.dataTableSortIconSize3: 18.0 * scaling,
    // ignore: deprecated_member_use_from_same_package
    UiTokens.planMaxHeight: 220.0 * scaling,
    // ignore: deprecated_member_use_from_same_package
    UiTokens.messageAvatarSize: 28.0 * scaling,
    UiTokens.messageContentMaxWidth: 768.0 * scaling,
    UiTokens.messageCollapsedHeight: 72.0 * scaling,
    // ignore: deprecated_member_use_from_same_package
    UiTokens.composerFieldMinHeight: 56.0 * scaling,
    UiTokens.touchTargetMin: 40.0 * math.max(1.0, scaling),
    UiTokens.sidebarDestinationMinHeight: 40.0 * math.max(1.0, scaling),
    UiTokens.popoverMaxWidth: 352.0 * scaling,
    UiTokens.dialogMaxWidth: 440.0 * scaling,
    UiTokens.toastMaxWidth: 416.0 * scaling,
    UiTokens.space1: 4.0 * scaling,
    UiTokens.space2: 8.0 * scaling,
    UiTokens.space3: 12.0 * scaling,
    UiTokens.space4: 16.0 * scaling,
    UiTokens.space5: 24.0 * scaling,
    UiTokens.space6: 32.0 * scaling,
    UiTokens.space7: 40.0 * scaling,
    UiTokens.space8: 48.0 * scaling,
    UiTokens.space9: 64.0 * scaling,
    UiTokens.space18: 18.0 * scaling,
    UiTokens.space20: 20.0 * scaling,
    UiTokens.space56: 56.0 * scaling,
    UiTokens.controlHeight1: 32.0 * scaling,
    UiTokens.controlHeight2: 40.0 * scaling,
    UiTokens.controlHeight3: 44.0 * scaling,
    UiTokens.controlHeight4: 48.0 * scaling,
    UiTokens.spinnerSize3: 20.0 * scaling,
    UiTokens.avatarSize6: 88.0 * scaling,
    UiTokens.avatarSize7: 96.0 * scaling,
    UiTokens.avatarSize8: 128.0 * scaling,
    UiTokens.avatarSize9: 160.0 * scaling,
    UiTokens.avatarIconSize3: 20.0 * scaling,
    UiTokens.avatarIconSize9: 80.0 * scaling,
    UiTokens.badgePaddingY1: 2.0 * scaling,
    UiTokens.checkboxSize1: 14.0 * scaling,
    UiTokens.checkboxSize2: 18.0 * scaling,
    UiTokens.checkboxSize3: 20.0 * scaling,
    UiTokens.checkboxIndicatorSize1: 14.0 * scaling,
    UiTokens.checkboxIndicatorSize2: 18.0 * scaling,
    UiTokens.radioSize2: 17.0 * scaling,
    UiTokens.radioSize3: 19.0 * scaling,
    UiTokens.radioIndicatorSize1: 6.0 * scaling,
    UiTokens.radioIndicatorSize2: 7.0 * scaling,
    UiTokens.checkboxRadius1: _scaledRadiusToken(theme.radius, scaling, 4.0),
    UiTokens.checkboxRadius2: _scaledRadiusToken(theme.radius, scaling, 5.0),
    UiTokens.checkboxRadius3: _scaledRadiusToken(theme.radius, scaling, 5.5),
    UiTokens.switchHeight2: 24.0 * scaling,
    UiTokens.switchHeight3: 26.0 * scaling,
    UiTokens.switchWidth1: 34.0 * scaling,
    UiTokens.switchWidth2: 42.0 * scaling,
    UiTokens.switchWidth3: 46.0 * scaling,
    UiTokens.switchThumbSize1: 14.0 * scaling,
    UiTokens.switchThumbSize2: 18.0 * scaling,
    UiTokens.switchThumbSize3: 20.0 * scaling,
    UiTokens.progressHeight2: 6.0 * scaling,
    UiTokens.sliderTrackSize1: 5.0 * scaling,
    UiTokens.sliderTrackSize2: 6.0 * scaling,
    UiTokens.sliderTrackSize3: 7.0 * scaling,
    UiTokens.sliderThumbSize1: 18.0 * scaling,
    UiTokens.sliderThumbSize2: 22.0 * scaling,
    UiTokens.sliderThumbSize3: 24.0 * scaling,
    UiTokens.textAreaMinHeight3: 80.0,
    UiTokens.dataListRowGap3: 20.0 * scaling,
    UiTokens.dataListLabelMinWidth: 120.0,
    UiTokens.tabInnerPaddingY1: 2.0 * scaling,
    UiTokens.tabActiveLetterSpacing1: -0.12 * scaling,
    UiTokens.tabActiveLetterSpacing2: -0.14 * scaling,
    UiTokens.selectIndicatorWidth1: 20.0 * scaling,
    UiTokens.selectIndicatorSize2: 10.0 * scaling,
    UiTokens.selectTriggerIndicatorSize12: 9.0,
    UiTokens.selectTriggerIndicatorSize3: 11.0,
    UiTokens.selectGhostMarginX12: -8.0 * scaling,
    UiTokens.selectGhostMarginY12: -4.0 * scaling,
    UiTokens.selectGhostMarginX3: -12.0 * scaling,
    UiTokens.selectGhostMarginY3: -6.0 * scaling,
    ..._radiusTokensFor(theme.radius, scaling),

    ...shadows,
    UiTokens.baseButtonGhostMarginX12: -8.0 * scaling,
    UiTokens.baseButtonGhostMarginY12: -4.0 * scaling,
    UiTokens.baseButtonGhostMarginX3: -12.0 * scaling,
    UiTokens.baseButtonGhostMarginY3: -8.0 * scaling,
    UiTokens.baseButtonGhostMarginX4: -16.0 * scaling,
    UiTokens.baseButtonGhostMarginY4: -8.0 * scaling,
    UiTokens.iconButtonGhostMargin1: -4.0 * scaling,
    UiTokens.iconButtonGhostMargin2: -8.0 * scaling,
    UiTokens.iconButtonGhostMargin3: -8.0 * scaling,
    UiTokens.iconButtonGhostMargin4: -12.0 * scaling,
    UiTokens.cardGhostMargin1: -12.0 * scaling,
    UiTokens.cardGhostMargin2: -16.0 * scaling,
    UiTokens.cardGhostMargin3: -24.0 * scaling,
    UiTokens.cardGhostMargin4: -32.0 * scaling,
    UiTokens.cardGhostMargin5: -48.0 * scaling,
    UiTokens.borderWidth1: 1.0,
    UiTokens.borderWidth2: 2.0,
    UiTokens.focusRingWidth: 2.0,
    UiTokens.focusRingOffset: 2.0,
    UiTokens.text1: body(12),
    UiTokens.text2: body(13),
    UiTokens.text3: body(15),
    UiTokens.text4: body(17),
    UiTokens.text5: body(20, leading: 1.2),
    UiTokens.text6: body(22, leading: 1.15, tracking: -0.02),
    UiTokens.text7: display(28),
    UiTokens.text8: display(34),
    UiTokens.text9: display(40),
    UiTokens.textField: body(14),
    UiTokens.avatarFallback1One: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback1Two: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback2One: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback2Two: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback3One: _avatarFallbackText(
      fontSize: 12,
      letterSpacing: -0.01 * 12,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback3Two: _avatarFallbackText(
      fontSize: 12,
      letterSpacing: -0.01 * 12,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback4One: _avatarFallbackText(
      fontSize: 13,
      letterSpacing: -0.01 * 13,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback4Two: _avatarFallbackText(
      fontSize: 13,
      letterSpacing: -0.01 * 13,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback5: _avatarFallbackText(
      fontSize: 15,
      letterSpacing: -0.01 * 15,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback6: _avatarFallbackText(
      fontSize: 20,
      letterSpacing: -0.01 * 20,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback7: _avatarFallbackText(
      fontSize: 20 * 96 / 88,
      letterSpacing: -0.01 * (20 * 96 / 88),
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback8: _avatarFallbackText(
      fontSize: 20 * 128 / 88,
      letterSpacing: -0.01 * (20 * 128 / 88),
      scaling: scaling,
      family: theme.fontFamily,
    ),
    UiTokens.avatarFallback9: _avatarFallbackText(
      fontSize: 20 * 160 / 88,
      letterSpacing: -0.01 * (20 * 160 / 88),
      scaling: scaling,
      family: theme.fontFamily,
    ),

    // Font weights (token values)
    UiTokens.fontWeightLight: FontWeight.w300,
    UiTokens.fontWeightRegular: FontWeight.w400,
    UiTokens.fontWeightSemibold: FontWeight.w600,
    UiTokens.fontWeightMedium: FontWeight.w500,
    // Match Fortal font weights (bold = 700)
    UiTokens.fontWeightBold: FontWeight.w700,

    // Durations (token values)
    // ignore: deprecated_member_use_from_same_package
    UiTokens.transitionFast: const Duration(milliseconds: 100),
    // ignore: deprecated_member_use_from_same_package
    UiTokens.transitionSlow: const Duration(milliseconds: 300),
    UiTokens.skeletonPulseDuration: const Duration(milliseconds: 1000),
  };

  return {
    for (final MapEntry(:key, :value) in allTokens.entries)
      key: switch (value) {
        List<RemixBoxShadow>() => _ValueList(value),
        List<BoxShadow>() => _ValueList(value),
        _ => value,
      },
  };
}

/// An unmodifiable list that compares by value.
///
/// [MixScope] decides whether to notify token readers by comparing the old and
/// new token maps value by value, and a plain [List] equals only itself. The
/// shadow tokens are lists, so without this every rebuild of an unchanged
/// theme would restyle every widget that reads a Fortal token.
class _ValueList<E> extends UnmodifiableListView<E> {
  _ValueList(super.source);

  @override
  bool operator ==(Object other) =>
      other is _ValueList<E> && listEquals(this, other);

  @override
  int get hashCode => Object.hashAll(this);
}

TextStyle _avatarFallbackText({
  required double fontSize,
  required double letterSpacing,
  required double scaling,
  required String? family,
}) => TextStyle(
  fontFamily: family,
  fontSize: fontSize * scaling,
  letterSpacing: letterSpacing * scaling,
  height: 1,
  leadingDistribution: TextLeadingDistribution.even,
);

Map<RadiusToken, Radius> _radiusTokensFor(UiRadius radius, double scaling) {
  final factor = _radiusFactor(radius);
  final thumb = switch (radius) {
    .none || .small => const Radius.circular(0.5),
    .medium || .large || .full => const Radius.circular(9999.0),
  };
  Radius scaled(double base) => Radius.circular(base * factor * scaling);
  Radius larger(Radius first, Radius second) => Radius.elliptical(
    first.x > second.x ? first.x : second.x,
    first.y > second.y ? first.y : second.y,
  );
  // At the medium factor the ladder is the foundation's control radius (14)
  // with its inner and outer offsets, the panel radius (20) and the surface
  // radius (24).
  final radius1 = scaled(6.0);
  final radius2 = scaled(10.0);
  final radius3 = scaled(12.0);
  final radius4 = scaled(14.0);
  final radius5 = scaled(16.0);
  final radius6 = scaled(20.0);
  final radius7 = scaled(24.0);
  final full = radius == .full ? const Radius.circular(9999.0) : Radius.zero;
  Radius progressRadius(double height) {
    final thumbBase = switch (radius) {
      .none || .small => 0.5,
      .medium || .large || .full => 9999.0,
    };
    return Radius.circular(math.max(factor * height / 3, factor * thumbBase));
  }

  return {
    UiTokens.radius1: radius1,
    UiTokens.radius2: radius2,
    UiTokens.radius3: radius3,
    UiTokens.radius4: radius4,
    UiTokens.radius5: radius5,
    UiTokens.radius6: radius6,
    UiTokens.radius7: radius7,
    UiTokens.radiusFull: full,
    UiTokens.radiusThumb: thumb,
    UiTokens.radiusCircle: const Radius.circular(9999.0),
    UiTokens.radius1OrFull: larger(radius1, full),
    UiTokens.radius2OrFull: larger(radius2, full),
    UiTokens.radius3OrFull: larger(radius3, full),
    UiTokens.radius4OrFull: larger(radius4, full),
    UiTokens.radius5OrFull: larger(radius5, full),
    UiTokens.radius6OrFull: larger(radius6, full),
    UiTokens.radius1OrThumb: larger(radius1, thumb),
    UiTokens.radius2OrThumb: larger(radius2, thumb),
    UiTokens.progressRadius1: progressRadius(4.0 * scaling),
    UiTokens.progressRadius2: progressRadius(6.0 * scaling),
    UiTokens.progressRadius3: progressRadius(8.0 * scaling),
    UiTokens.sliderTrackRadius1: progressRadius(5.0 * scaling),
    UiTokens.sliderTrackRadius2: progressRadius(6.0 * scaling),
    UiTokens.sliderTrackRadius3: progressRadius(7.0 * scaling),
  };
}

double _radiusFactor(UiRadius radius) => switch (radius) {
  .none => 0.0,
  .small => 0.75,
  .medium => 1.0,
  .large || .full => 1.5,
};

Radius _scaledRadiusToken(UiRadius radius, double scaling, double base) =>
    Radius.circular(base * scaling * _radiusFactor(radius));

Map<ColorToken, Color> _accentColorTokens(UiThemeColors tokens) {
  final scale = tokens.accent.scale;

  return {
    UiTokens.accentSurface: tokens.accent.surface,
    UiTokens.accentIndicator: tokens.accent.indicator,
    UiTokens.accentTrack: tokens.accent.track,
    UiTokens.accentMarkHover: tokens.accent.markHover,
    UiTokens.accentContrast: tokens.accent.contrast,
    UiTokens.accentSolid: tokens.accent.solid,
    UiTokens.accentSolidHover: tokens.accent.solidHover,
    UiTokens.accentContent: tokens.accentContent,
    UiTokens.accentContentAlpha: tokens.accentContentAlpha,
    UiTokens.accentIndicatorContrast: tokens.accentIndicatorContrast,
    UiTokens.accentRange: tokens.accentRange,
    UiTokens.accentThumb: tokens.accentThumb,
    UiTokens.accentSwatchContrast: tokens.accentSwatchContrast,
    UiTokens.focus8: tokens.focus8,
    UiTokens.focusA5: tokens.focusA5,
    UiTokens.focusA8: tokens.focusA8,
    UiTokens.accent1: scale.step(1),
    UiTokens.accent2: scale.step(2),
    UiTokens.accent3: scale.step(3),
    UiTokens.accent4: scale.step(4),
    UiTokens.accent5: scale.step(5),
    UiTokens.accent6: scale.step(6),
    UiTokens.accent7: scale.step(7),
    UiTokens.accent8: scale.step(8),
    UiTokens.accent9: scale.step(9),
    UiTokens.accent10: scale.step(10),
    UiTokens.accent11: scale.step(11),
    UiTokens.accent12: scale.step(12),
    UiTokens.accentA1: scale.alphaStep(1),
    UiTokens.accentA2: scale.alphaStep(2),
    UiTokens.accentA3: scale.alphaStep(3),
    UiTokens.accentA4: scale.alphaStep(4),
    UiTokens.accentA5: scale.alphaStep(5),
    UiTokens.accentA6: scale.alphaStep(6),
    UiTokens.accentA7: scale.alphaStep(7),
    UiTokens.accentA8: scale.alphaStep(8),
    UiTokens.accentA9: scale.alphaStep(9),
    UiTokens.accentA10: scale.alphaStep(10),
    UiTokens.accentA11: scale.alphaStep(11),
    UiTokens.accentA12: scale.alphaStep(12),
  };
}
