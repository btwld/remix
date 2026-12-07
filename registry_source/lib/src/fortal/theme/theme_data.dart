import 'dart:collection' show UnmodifiableListView;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_fonts/remix_ui_fonts.dart';

import 'computed.dart';
import 'fortal_colors.dart' as colors;
import 'palette.dart';
import 'theme_scope.dart' show FortalTheme;
import 'tokens.dart';

/// Fortal accents, named for Fortaleza landscapes and coastal materials.
/// Every accent shares one untinted neutral; an accent recolours selection
/// controls, accent text, soft tints, the focus outline and chart series.
/// Error roles use a dedicated red palette that is not a selectable accent.
enum FortalAccentColor { orla, mar, ceu, serra, sol, duna, caju, jambo }

/// Theme-level radius multipliers.
enum FortalRadius { none, small, medium, large, full }

/// Background treatment used by floating panels.
enum FortalPanelBackground { solid, translucent }

/// Discrete theme scaling values supported by Fortal.
enum FortalScaling {
  percent90(0.9),
  percent95(0.95),
  percent100(1.0),
  percent105(1.05),
  percent110(1.1);

  const FortalScaling(this.factor);

  /// Numeric multiplier represented by this preset.
  final double factor;
}

/// Appearance selection for a Fortal scope. A root defaults to system;
/// a nested scope inherits its parent's selection when mode is omitted.
enum FortalThemeMode { system, light, dark }

/// Partial theme values applied by a [FortalTheme].
@immutable
class FortalThemeConfig {
  const FortalThemeConfig({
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

  final FortalAccentColor? accent;

  /// Optional seed-generated brand palette, overriding the named accent.
  final FortalColorTheme? accentPalette;
  final Brightness? brightness;
  final FortalPanelBackground? panelBackground;
  final FortalRadius? radius;
  final FortalScaling? scaling;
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

  FortalThemeConfig copyWith({
    FortalAccentColor? accent,
    FortalColorTheme? accentPalette,
    Brightness? brightness,
    FortalPanelBackground? panelBackground,
    FortalRadius? radius,
    FortalScaling? scaling,
    bool? hasBackground,
    bool? highContrast,
    String? fontFamily,
    String? displayFontFamily,
    String? monoFontFamily,
  }) => FortalThemeConfig(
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
      other is FortalThemeConfig &&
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
class FortalThemeData extends FortalThemeConfig {
  const FortalThemeData({
    required FortalAccentColor super.accent,
    super.accentPalette,
    required Brightness super.brightness,
    required FortalPanelBackground super.panelBackground,
    required FortalRadius super.radius,
    required FortalScaling super.scaling,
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
  const FortalThemeData.light({
    FortalAccentColor accent = FortalAccentColor.orla,
    FortalColorTheme? accentPalette,
    FortalPanelBackground panelBackground = FortalPanelBackground.solid,
    FortalRadius radius = FortalRadius.medium,
    FortalScaling scaling = FortalScaling.percent100,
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
  const FortalThemeData.dark({
    FortalAccentColor accent = FortalAccentColor.orla,
    FortalColorTheme? accentPalette,
    FortalPanelBackground panelBackground = FortalPanelBackground.solid,
    FortalRadius radius = FortalRadius.medium,
    FortalScaling scaling = FortalScaling.percent100,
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
  FortalAccentColor get accent => super.accent!;
  @override
  Brightness get brightness => super.brightness!;
  @override
  FortalPanelBackground get panelBackground => super.panelBackground!;
  @override
  FortalRadius get radius => super.radius!;
  @override
  FortalScaling get scaling => super.scaling!;
  @override
  bool get hasBackground => super.hasBackground!;
  @override
  bool get highContrast => super.highContrast!;

  @override
  bool get isDark => brightness == .dark;

  @override
  FortalThemeData copyWith({
    FortalAccentColor? accent,
    FortalColorTheme? accentPalette,
    Brightness? brightness,
    FortalPanelBackground? panelBackground,
    FortalRadius? radius,
    FortalScaling? scaling,
    bool? hasBackground,
    bool? highContrast,
    String? fontFamily,
    String? displayFontFamily,
    String? monoFontFamily,
  }) => FortalThemeData(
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
      other is FortalThemeData &&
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
final _scopeTokens = <FortalThemeData, Map<MixToken<Object?>, Object>>{};

/// Themes kept before the cache starts over. An application has two
/// appearances and a handful of nested accents; a theme animated through
/// custom palettes must not grow the cache without bound.
const _scopeTokensLimit = 64;

/// Returns the token map for a Fortal scope. Used by [FortalTheme].
///
/// The map is shared between scopes with an equal [theme] and cannot be
/// modified.
Map<MixToken<Object?>, Object> buildFortalScopeTokens(FortalThemeData theme) {
  final cached = _scopeTokens[theme];
  if (cached != null) return cached;
  if (_scopeTokens.length >= _scopeTokensLimit) _scopeTokens.clear();

  return _scopeTokens[theme] = Map.unmodifiable(_buildScopeTokens(theme));
}

Map<MixToken<Object?>, Object> _buildScopeTokens(FortalThemeData theme) {
  final tokens = resolveFortalTokens(theme);
  final scaling = theme.scaling.factor;
  final shadows = buildFortalShadows(isDark: theme.isDark);
  // Error roles never follow the accent or a custom palette.
  final error = theme.isDark
      ? colors.fortalError.dark.scale
      : colors.fortalError.light.scale;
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
    FortalTokens.colorBackground: tokens.colorBackground,
    FortalTokens.colorSurface: tokens.colorSurface,
    FortalTokens.segmentedControlIndicatorBackground: theme.isDark
        ? tokens.gray.scale.alphaStep(3)
        : tokens.colorBackground,
    FortalTokens.colorPanelSolid: tokens.colorPanelSolid,
    FortalTokens.colorPanelTranslucent: tokens.colorPanelTranslucent,
    FortalTokens.colorPanel: theme.panelBackground == .solid
        ? tokens.colorPanelSolid
        : tokens.colorPanelTranslucent,
    FortalTokens.colorOverlay: tokens.colorOverlay,
    FortalTokens.controlBorder: tokens.controlBorder,
    FortalTokens.controlTrack: tokens.controlTrack,
    FortalTokens.controlTrackHover: functional.controlTrackHover,
    FortalTokens.controlThumb: functional.controlThumb,
    FortalTokens.accentThumbRing: tokens.accentThumbRing,
    FortalTokens.success: functional.success,
    FortalTokens.warning: functional.warning,
    FortalTokens.info: functional.info,
    FortalTokens.toneTeal: functional.toneTeal,
    FortalTokens.toneSky: functional.toneSky,
    FortalTokens.toneOrchid: functional.toneOrchid,
    FortalTokens.toneViolet: functional.toneViolet,
    FortalTokens.toneRose: functional.toneRose,
    FortalTokens.toneAmber: functional.toneAmber,
    FortalTokens.toneGreen: functional.toneGreen,
    FortalTokens.sliderHighContrastOverlay: theme.isDark
        ? const Color(0x00000000)
        : tokens.blackAlpha[8]!,
    FortalTokens.error3: error.step(3),
    FortalTokens.error7: error.step(7),
    FortalTokens.error8: error.step(8),
    FortalTokens.error9: error.step(9),
    FortalTokens.error11: error.step(11),
    FortalTokens.error12: error.step(12),
    FortalTokens.errorA7: error.alphaStep(7),
    ..._accentColorTokens(tokens),
    // Gray steps
    FortalTokens.gray1: tokens.gray.scale.step(1),
    FortalTokens.gray2: tokens.gray.scale.step(2),
    FortalTokens.gray3: tokens.gray.scale.step(3),
    FortalTokens.gray4: tokens.gray.scale.step(4),
    FortalTokens.gray5: tokens.gray.scale.step(5),
    FortalTokens.gray6: tokens.gray.scale.step(6),
    FortalTokens.gray7: tokens.gray.scale.step(7),
    FortalTokens.gray8: tokens.gray.scale.step(8),
    FortalTokens.gray9: tokens.gray.scale.step(9),
    FortalTokens.gray10: tokens.gray.scale.step(10),
    FortalTokens.gray11: tokens.gray.scale.step(11),
    FortalTokens.gray12: tokens.gray.scale.step(12),
    // Gray role tokens (from resolved colors)
    FortalTokens.graySurface: tokens.gray.surface,
    FortalTokens.grayIndicator: tokens.gray.indicator,
    FortalTokens.grayTrack: tokens.gray.track,
    FortalTokens.grayContrast: tokens.gray.contrast,
    // Gray alpha a1..a12
    FortalTokens.grayA1: tokens.gray.scale.alphaStep(1),
    FortalTokens.grayA2: tokens.gray.scale.alphaStep(2),
    FortalTokens.grayA3: tokens.gray.scale.alphaStep(3),
    FortalTokens.grayA4: tokens.gray.scale.alphaStep(4),
    FortalTokens.grayA5: tokens.gray.scale.alphaStep(5),
    FortalTokens.grayA6: tokens.gray.scale.alphaStep(6),
    FortalTokens.grayA7: tokens.gray.scale.alphaStep(7),
    FortalTokens.grayA8: tokens.gray.scale.alphaStep(8),
    FortalTokens.grayA9: tokens.gray.scale.alphaStep(9),
    FortalTokens.grayA10: tokens.gray.scale.alphaStep(10),
    FortalTokens.grayA11: tokens.gray.scale.alphaStep(11),
    FortalTokens.grayA12: tokens.gray.scale.alphaStep(12),
    // Neutral helpers derived from primitives
    FortalTokens.blackA1: tokens.blackAlpha[1]!,
    FortalTokens.blackA2: tokens.blackAlpha[2]!,
    FortalTokens.blackA3: tokens.blackAlpha[3]!,
    FortalTokens.blackA4: tokens.blackAlpha[4]!,
    FortalTokens.blackA5: tokens.blackAlpha[5]!,
    FortalTokens.blackA6: tokens.blackAlpha[6]!,
    FortalTokens.blackA7: tokens.blackAlpha[7]!,
    FortalTokens.blackA8: tokens.blackAlpha[8]!,
    FortalTokens.blackA9: tokens.blackAlpha[9]!,
    FortalTokens.blackA10: tokens.blackAlpha[10]!,
    FortalTokens.blackA11: tokens.blackAlpha[11]!,
    FortalTokens.blackA12: tokens.blackAlpha[12]!,
    FortalTokens.whiteA1: tokens.whiteAlpha[1]!,
    FortalTokens.whiteA2: tokens.whiteAlpha[2]!,
    FortalTokens.whiteA3: tokens.whiteAlpha[3]!,
    FortalTokens.whiteA4: tokens.whiteAlpha[4]!,
    FortalTokens.whiteA5: tokens.whiteAlpha[5]!,
    FortalTokens.whiteA6: tokens.whiteAlpha[6]!,
    FortalTokens.whiteA7: tokens.whiteAlpha[7]!,
    FortalTokens.whiteA8: tokens.whiteAlpha[8]!,
    FortalTokens.whiteA9: tokens.whiteAlpha[9]!,
    FortalTokens.whiteA10: tokens.whiteAlpha[10]!,
    FortalTokens.whiteA11: tokens.whiteAlpha[11]!,
    FortalTokens.whiteA12: tokens.whiteAlpha[12]!,
    FortalTokens.shadowStroke: tokens.shadowStroke,
    FortalTokens.grayStroke3: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(3),
      tokens.gray.scale.step(3),
      0.25,
    ),
    FortalTokens.grayStroke4: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(4),
      tokens.gray.scale.step(4),
      0.25,
    ),
    FortalTokens.grayStroke5: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(5),
      tokens.gray.scale.step(5),
      0.25,
    ),
    FortalTokens.grayStroke6: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(6),
      tokens.gray.scale.step(6),
      0.25,
    ),
    FortalTokens.grayStroke7: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(7),
      tokens.gray.scale.step(7),
      0.25,
    ),
    FortalTokens.dataTableBorder: mixOklabPremultiplied(
      tokens.gray.scale.alphaStep(5),
      tokens.gray.scale.step(6),
      0.5,
    ),
  };
  final allTokens = <MixToken<Object?>, Object>{
    ...colorTokens,
    FortalTokens.panelBlur:
        theme.panelBackground == FortalPanelBackground.translucent ? 64.0 : 0.0,
    FortalTokens.activityMaxHeight: 200.0 * scaling,
    FortalTokens.dataTableSortIconSize1: 14.0 * scaling,
    FortalTokens.dataTableSortIconSize3: 18.0 * scaling,
    // ignore: deprecated_member_use_from_same_package
    FortalTokens.planMaxHeight: 220.0 * scaling,
    // ignore: deprecated_member_use_from_same_package
    FortalTokens.messageAvatarSize: 28.0 * scaling,
    FortalTokens.messageContentMaxWidth: 768.0 * scaling,
    FortalTokens.messageCollapsedHeight: 72.0 * scaling,
    // ignore: deprecated_member_use_from_same_package
    FortalTokens.composerFieldMinHeight: 56.0 * scaling,
    FortalTokens.touchTargetMin: 40.0 * math.max(1.0, scaling),
    FortalTokens.sidebarDestinationMinHeight: 40.0 * math.max(1.0, scaling),
    FortalTokens.popoverMaxWidth: 352.0 * scaling,
    FortalTokens.dialogMaxWidth: 440.0 * scaling,
    FortalTokens.toastMaxWidth: 416.0 * scaling,
    FortalTokens.space1: 4.0 * scaling,
    FortalTokens.space2: 8.0 * scaling,
    FortalTokens.space3: 12.0 * scaling,
    FortalTokens.space4: 16.0 * scaling,
    FortalTokens.space5: 24.0 * scaling,
    FortalTokens.space6: 32.0 * scaling,
    FortalTokens.space7: 40.0 * scaling,
    FortalTokens.space8: 48.0 * scaling,
    FortalTokens.space9: 64.0 * scaling,
    FortalTokens.space18: 18.0 * scaling,
    FortalTokens.space20: 20.0 * scaling,
    FortalTokens.space56: 56.0 * scaling,
    FortalTokens.controlHeight1: 32.0 * scaling,
    FortalTokens.controlHeight2: 40.0 * scaling,
    FortalTokens.controlHeight3: 44.0 * scaling,
    FortalTokens.controlHeight4: 48.0 * scaling,
    FortalTokens.spinnerSize3: 20.0 * scaling,
    FortalTokens.avatarSize6: 88.0 * scaling,
    FortalTokens.avatarSize7: 96.0 * scaling,
    FortalTokens.avatarSize8: 128.0 * scaling,
    FortalTokens.avatarSize9: 160.0 * scaling,
    FortalTokens.avatarIconSize3: 20.0 * scaling,
    FortalTokens.avatarIconSize9: 80.0 * scaling,
    FortalTokens.badgePaddingY1: 2.0 * scaling,
    FortalTokens.checkboxSize1: 14.0 * scaling,
    FortalTokens.checkboxSize2: 18.0 * scaling,
    FortalTokens.checkboxSize3: 20.0 * scaling,
    FortalTokens.checkboxIndicatorSize1: 14.0 * scaling,
    FortalTokens.checkboxIndicatorSize2: 18.0 * scaling,
    FortalTokens.radioSize2: 17.0 * scaling,
    FortalTokens.radioSize3: 19.0 * scaling,
    FortalTokens.radioIndicatorSize1: 6.0 * scaling,
    FortalTokens.radioIndicatorSize2: 7.0 * scaling,
    FortalTokens.checkboxRadius1: _scaledRadiusToken(
      theme.radius,
      scaling,
      4.0,
    ),
    FortalTokens.checkboxRadius2: _scaledRadiusToken(
      theme.radius,
      scaling,
      5.0,
    ),
    FortalTokens.checkboxRadius3: _scaledRadiusToken(
      theme.radius,
      scaling,
      5.5,
    ),
    FortalTokens.switchHeight2: 24.0 * scaling,
    FortalTokens.switchHeight3: 26.0 * scaling,
    FortalTokens.switchWidth1: 34.0 * scaling,
    FortalTokens.switchWidth2: 42.0 * scaling,
    FortalTokens.switchWidth3: 46.0 * scaling,
    FortalTokens.switchThumbSize1: 14.0 * scaling,
    FortalTokens.switchThumbSize2: 18.0 * scaling,
    FortalTokens.switchThumbSize3: 20.0 * scaling,
    FortalTokens.progressHeight2: 6.0 * scaling,
    FortalTokens.sliderTrackSize1: 5.0 * scaling,
    FortalTokens.sliderTrackSize2: 6.0 * scaling,
    FortalTokens.sliderTrackSize3: 7.0 * scaling,
    FortalTokens.sliderThumbSize1: 18.0 * scaling,
    FortalTokens.sliderThumbSize2: 22.0 * scaling,
    FortalTokens.sliderThumbSize3: 24.0 * scaling,
    FortalTokens.textAreaMinHeight3: 80.0,
    FortalTokens.dataListRowGap3: 20.0 * scaling,
    FortalTokens.dataListLabelMinWidth: 120.0,
    FortalTokens.tabInnerPaddingY1: 2.0 * scaling,
    FortalTokens.tabActiveLetterSpacing1: -0.12 * scaling,
    FortalTokens.tabActiveLetterSpacing2: -0.14 * scaling,
    FortalTokens.selectIndicatorWidth1: 20.0 * scaling,
    FortalTokens.selectIndicatorSize2: 10.0 * scaling,
    FortalTokens.selectTriggerIndicatorSize12: 9.0,
    FortalTokens.selectTriggerIndicatorSize3: 11.0,
    FortalTokens.selectGhostMarginX12: -8.0 * scaling,
    FortalTokens.selectGhostMarginY12: -4.0 * scaling,
    FortalTokens.selectGhostMarginX3: -12.0 * scaling,
    FortalTokens.selectGhostMarginY3: -6.0 * scaling,
    ..._radiusTokensFor(theme.radius, scaling),

    ...shadows,
    FortalTokens.baseButtonGhostMarginX12: -8.0 * scaling,
    FortalTokens.baseButtonGhostMarginY12: -4.0 * scaling,
    FortalTokens.baseButtonGhostMarginX3: -12.0 * scaling,
    FortalTokens.baseButtonGhostMarginY3: -8.0 * scaling,
    FortalTokens.baseButtonGhostMarginX4: -16.0 * scaling,
    FortalTokens.baseButtonGhostMarginY4: -8.0 * scaling,
    FortalTokens.iconButtonGhostMargin1: -4.0 * scaling,
    FortalTokens.iconButtonGhostMargin2: -8.0 * scaling,
    FortalTokens.iconButtonGhostMargin3: -8.0 * scaling,
    FortalTokens.iconButtonGhostMargin4: -12.0 * scaling,
    FortalTokens.cardGhostMargin1: -18.0 * scaling,
    FortalTokens.cardGhostMargin2: -20.0 * scaling,
    FortalTokens.cardGhostMargin3: -24.0 * scaling,
    FortalTokens.cardGhostMargin4: -32.0 * scaling,
    FortalTokens.cardGhostMargin5: -48.0 * scaling,
    FortalTokens.borderWidth1: 1.0,
    FortalTokens.borderWidth2: 2.0,
    FortalTokens.focusRingWidth: 2.0,
    FortalTokens.focusRingOffset: 2.0,
    FortalTokens.text1: body(12),
    FortalTokens.text2: body(13),
    FortalTokens.text3: body(15),
    FortalTokens.text4: body(17),
    FortalTokens.text5: body(20, leading: 1.2),
    FortalTokens.text6: body(22, leading: 1.15, tracking: -0.02),
    FortalTokens.text7: display(28),
    FortalTokens.text8: display(34),
    FortalTokens.text9: display(40),
    FortalTokens.textField: body(14),
    FortalTokens.avatarFallback1One: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback1Two: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback2One: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback2Two: _avatarFallbackText(
      fontSize: 10,
      letterSpacing: -0.01 * 10,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback3One: _avatarFallbackText(
      fontSize: 12,
      letterSpacing: -0.01 * 12,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback3Two: _avatarFallbackText(
      fontSize: 12,
      letterSpacing: -0.01 * 12,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback4One: _avatarFallbackText(
      fontSize: 13,
      letterSpacing: -0.01 * 13,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback4Two: _avatarFallbackText(
      fontSize: 13,
      letterSpacing: -0.01 * 13,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback5: _avatarFallbackText(
      fontSize: 15,
      letterSpacing: -0.01 * 15,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback6: _avatarFallbackText(
      fontSize: 20,
      letterSpacing: -0.01 * 20,
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback7: _avatarFallbackText(
      fontSize: 20 * 96 / 88,
      letterSpacing: -0.01 * (20 * 96 / 88),
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback8: _avatarFallbackText(
      fontSize: 20 * 128 / 88,
      letterSpacing: -0.01 * (20 * 128 / 88),
      scaling: scaling,
      family: theme.fontFamily,
    ),
    FortalTokens.avatarFallback9: _avatarFallbackText(
      fontSize: 20 * 160 / 88,
      letterSpacing: -0.01 * (20 * 160 / 88),
      scaling: scaling,
      family: theme.fontFamily,
    ),

    // Font weights (token values)
    FortalTokens.fontWeightLight: FontWeight.w300,
    FortalTokens.fontWeightRegular: FontWeight.w400,
    FortalTokens.fontWeightSemibold: FontWeight.w600,
    FortalTokens.fontWeightMedium: FontWeight.w500,
    // Match Fortal font weights (bold = 700)
    FortalTokens.fontWeightBold: FontWeight.w700,

    // Durations (token values)
    // ignore: deprecated_member_use_from_same_package
    FortalTokens.transitionFast: const Duration(milliseconds: 100),
    // ignore: deprecated_member_use_from_same_package
    FortalTokens.transitionSlow: const Duration(milliseconds: 300),
    FortalTokens.skeletonPulseDuration: const Duration(milliseconds: 1000),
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

Map<RadiusToken, Radius> _radiusTokensFor(FortalRadius radius, double scaling) {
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
    FortalTokens.radius1: radius1,
    FortalTokens.radius2: radius2,
    FortalTokens.radius3: radius3,
    FortalTokens.radius4: radius4,
    FortalTokens.radius5: radius5,
    FortalTokens.radius6: radius6,
    FortalTokens.radius7: radius7,
    FortalTokens.radiusFull: full,
    FortalTokens.radiusThumb: thumb,
    FortalTokens.radiusCircle: const Radius.circular(9999.0),
    FortalTokens.radius1OrFull: larger(radius1, full),
    FortalTokens.radius2OrFull: larger(radius2, full),
    FortalTokens.radius3OrFull: larger(radius3, full),
    FortalTokens.radius4OrFull: larger(radius4, full),
    FortalTokens.radius5OrFull: larger(radius5, full),
    FortalTokens.radius6OrFull: larger(radius6, full),
    FortalTokens.radius1OrThumb: larger(radius1, thumb),
    FortalTokens.radius2OrThumb: larger(radius2, thumb),
    FortalTokens.progressRadius1: progressRadius(4.0 * scaling),
    FortalTokens.progressRadius2: progressRadius(6.0 * scaling),
    FortalTokens.progressRadius3: progressRadius(8.0 * scaling),
    FortalTokens.sliderTrackRadius1: progressRadius(5.0 * scaling),
    FortalTokens.sliderTrackRadius2: progressRadius(6.0 * scaling),
    FortalTokens.sliderTrackRadius3: progressRadius(7.0 * scaling),
  };
}

double _radiusFactor(FortalRadius radius) => switch (radius) {
  .none => 0.0,
  .small => 0.75,
  .medium => 1.0,
  .large || .full => 1.5,
};

Radius _scaledRadiusToken(FortalRadius radius, double scaling, double base) =>
    Radius.circular(base * scaling * _radiusFactor(radius));

Map<ColorToken, Color> _accentColorTokens(FortalThemeColors tokens) {
  final scale = tokens.accent.scale;

  return {
    FortalTokens.accentSurface: tokens.accent.surface,
    FortalTokens.accentIndicator: tokens.accent.indicator,
    FortalTokens.accentTrack: tokens.accent.track,
    FortalTokens.accentMarkHover: tokens.accent.markHover,
    FortalTokens.accentContrast: tokens.accent.contrast,
    FortalTokens.accentSolid: tokens.accent.solid,
    FortalTokens.accentSolidHover: tokens.accent.solidHover,
    FortalTokens.accentContent: tokens.accentContent,
    FortalTokens.accentContentAlpha: tokens.accentContentAlpha,
    FortalTokens.accentIndicatorContrast: tokens.accentIndicatorContrast,
    FortalTokens.accentRange: tokens.accentRange,
    FortalTokens.accentThumb: tokens.accentThumb,
    FortalTokens.accentSwatchContrast: tokens.accentSwatchContrast,
    FortalTokens.focus8: tokens.focus8,
    FortalTokens.focusA5: tokens.focusA5,
    FortalTokens.focusA8: tokens.focusA8,
    FortalTokens.accent1: scale.step(1),
    FortalTokens.accent2: scale.step(2),
    FortalTokens.accent3: scale.step(3),
    FortalTokens.accent4: scale.step(4),
    FortalTokens.accent5: scale.step(5),
    FortalTokens.accent6: scale.step(6),
    FortalTokens.accent7: scale.step(7),
    FortalTokens.accent8: scale.step(8),
    FortalTokens.accent9: scale.step(9),
    FortalTokens.accent10: scale.step(10),
    FortalTokens.accent11: scale.step(11),
    FortalTokens.accent12: scale.step(12),
    FortalTokens.accentA1: scale.alphaStep(1),
    FortalTokens.accentA2: scale.alphaStep(2),
    FortalTokens.accentA3: scale.alphaStep(3),
    FortalTokens.accentA4: scale.alphaStep(4),
    FortalTokens.accentA5: scale.alphaStep(5),
    FortalTokens.accentA6: scale.alphaStep(6),
    FortalTokens.accentA7: scale.alphaStep(7),
    FortalTokens.accentA8: scale.alphaStep(8),
    FortalTokens.accentA9: scale.alphaStep(9),
    FortalTokens.accentA10: scale.alphaStep(10),
    FortalTokens.accentA11: scale.alphaStep(11),
    FortalTokens.accentA12: scale.alphaStep(12),
  };
}
