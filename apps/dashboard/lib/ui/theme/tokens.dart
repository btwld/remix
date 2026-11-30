import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import 'theme_scope.dart' show UiTheme;

/// Design tokens for the Fortal UI system.
///
/// Provides color scales (12-step accent and gray), spacing, radius (7-step),
/// shadows (6-level), typography (9-size), status tones and functional colors.
///
/// Example:
/// ```dart
/// ButtonStyler().color(UiTokens.accentSolid())
/// ```
///
/// Must be used within [UiTheme] to resolve actual values.
abstract final class UiTokens {
  static const activityMaxHeight = DoubleToken('ui.activity.max-height');

  @Deprecated(
    'Use app-owned sizing. Will be removed in a future registry revision.',
  )
  static const planMaxHeight = DoubleToken('ui.plan.max-height');

  @Deprecated(
    'Use app-owned sizing. Will be removed in a future registry revision.',
  )
  static const messageAvatarSize = DoubleToken('ui.message.avatar-size');
  static const messageContentMaxWidth = DoubleToken(
    'ui.message.content-max-width',
  );
  static const messageCollapsedHeight = DoubleToken(
    'ui.message.collapsed-height',
  );

  @Deprecated(
    'Use app-owned sizing. Will be removed in a future registry revision.',
  )
  static const composerFieldMinHeight = DoubleToken(
    'ui.composer-field-min-height',
  );

  static const touchTargetMin = DoubleToken('ui.touch-target-min');
  static const popoverMaxWidth = DoubleToken('ui.popover-max-width');
  static const dialogMaxWidth = DoubleToken('ui.dialog-max-width');
  static const toastMaxWidth = DoubleToken('ui.toast-max-width');
  static const sidebarDestinationMinHeight = DoubleToken(
    'ui.sidebar.destination-min-height',
  );

  /// Sort icons retain their optical sizes where the spacing scale has no step.
  static const dataTableSortIconSize1 = DoubleToken(
    'ui.data-table.sort-icon-size.1',
  );
  static const dataTableSortIconSize3 = DoubleToken(
    'ui.data-table.sort-icon-size.3',
  );

  /// Page background color selected for the active brightness.
  static const colorBackground = ColorToken('ui.color.background');

  /// Neutral surface color for input fields and controls.
  static const colorSurface = ColorToken('ui.color.surface');

  /// Selected SegmentedControl surface for the active brightness.
  static const segmentedControlIndicatorBackground = ColorToken(
    'ui.segmented-control.indicator-background',
  );

  /// Solid panel background selected for the active brightness.
  static const colorPanelSolid = ColorToken('ui.color.panel.solid');

  /// Translucent panel background with alpha transparency.
  static const colorPanelTranslucent = ColorToken('ui.color.panel.translucent');

  /// Panel background selected by [UiPanelBackground].
  static const colorPanel = ColorToken('ui.color.panel');

  /// Backdrop blur applied to translucent floating panels.
  static const panelBlur = DoubleToken('ui.panel.blur');

  /// Dark overlay for modals and dialogs.
  static const colorOverlay = ColorToken('ui.color.overlay');

  /// Subtle accent surface for soft button variants and chips.
  static const accentSurface = ColorToken('ui.accent.surface');

  /// Mark fill of selected checkboxes, radios and tab indicators; white or
  /// [accentIndicatorContrast] marks keep 3:1 on it.
  static const accentIndicator = ColorToken('ui.accent.indicator');

  /// Selected switch track and slider and progress range, under a light
  /// thumb outlined by [accentThumbRing].
  static const accentTrack = ColorToken('ui.accent.track');

  /// Hovered or pressed selected mark/track fill, paired with its mark ink.
  static const accentMarkHover = ColorToken('ui.accent.mark-hover');

  /// Mode-aware overlay used by high-contrast slider ranges.
  static const sliderHighContrastOverlay = ColorToken(
    'ui.slider.high-contrast-overlay',
  );

  /// Label colour on [accentSolid] and [accentSolidHover] (4.5:1 or more).
  static const accentContrast = ColorToken('ui.accent.contrast');

  /// Labelled solid fill of buttons, icon buttons, solid badges, avatars,
  /// code and highlighted menu and select items. It can be deeper than
  /// raw [accent9]. Small-control marks use [accentIndicator].
  static const accentSolid = ColorToken('ui.accent.solid');

  /// Hovered [accentSolid]; pressed fills are derived from it.
  static const accentSolidHover = ColorToken('ui.accent.solid-hover');

  /// Check and radio-dot ink on [accentIndicator] (3:1 or more): white where
  /// it fits, otherwise a dark ink.
  static const accentIndicatorContrast = ColorToken(
    'ui.accent.indicator-contrast',
  );

  /// Outline of a switch or slider thumb. Transparent by default, because
  /// thumbs carry [shadowThumb]; under the theme's high contrast switch the
  /// track colour where white stands out on the track, [controlBorder] where
  /// the track is too light against the page, and a dark ink on bright tracks.
  static const accentThumbRing = ColorToken('ui.accent.thumb-ring');

  /// The slider's filled range; differs from [accentTrack] for dark orla.
  static const accentRange = ColorToken('ui.accent.range');

  /// Thumb of a selected switch; dark for dark orla, white elsewhere.
  static const accentThumb = ColorToken('ui.accent.thumb');

  /// Ink on a swatch filled with [accent9], such as a selected calendar day.
  static const accentSwatchContrast = ColorToken('ui.accent.swatch-contrast');

  /// Neutral boundary of active empty controls (unchecked checkbox and radio,
  /// off switch, surface text input): the strong border, or under the theme's
  /// high contrast switch a tone fitted to 3:1 against page and panel.
  static const controlBorder = ColorToken('ui.control.border');

  /// Rail of an off switch and the empty slider track.
  static const controlTrack = ColorToken('ui.control.track');

  /// Hovered [controlTrack].
  static const controlTrackHover = ColorToken('ui.control.track-hover');

  /// Thumb of an off switch and of a slider.
  static const controlThumb = ColorToken('ui.control.thumb');

  /// Status colours, the same under every accent.
  static const success = ColorToken('ui.success');
  static const warning = ColorToken('ui.warning');
  static const info = ColorToken('ui.info');

  /// Categorical tones for tags, status and charts.
  static const toneTeal = ColorToken('ui.tone.teal');
  static const toneSky = ColorToken('ui.tone.sky');
  static const toneOrchid = ColorToken('ui.tone.orchid');
  static const toneViolet = ColorToken('ui.tone.violet');
  static const toneRose = ColorToken('ui.tone.rose');
  static const toneAmber = ColorToken('ui.tone.amber');
  static const toneGreen = ColorToken('ui.tone.green');

  /// The focus outline: the accent's strong tone at 72 percent, or under the
  /// theme's high contrast switch step 8 fitted to 3:1 on page and panel.
  static const focus8 = ColorToken('ui.focus.8');

  /// Translucent text-selection color (accent alpha step 5).
  static const focusA5 = ColorToken('ui.focus.a5');

  /// Translucent focus ring color with alpha transparency.
  static const focusA8 = ColorToken('ui.focus.a8');

  /// Mode-aware red roles used by documented validation extensions.
  static const error3 = ColorToken('ui.error.3');
  static const error7 = ColorToken('ui.error.7');
  static const error8 = ColorToken('ui.error.8');
  static const error9 = ColorToken('ui.error.9');
  static const error11 = ColorToken('ui.error.11');
  static const error12 = ColorToken('ui.error.12');
  static const errorA7 = ColorToken('ui.error.a7');

  /// Accent step 1 - App background, most subtle.
  static const accent1 = ColorToken('ui.accent.1');

  /// Accent step 2 - Subtle background.
  static const accent2 = ColorToken('ui.accent.2');

  /// Accent step 3 - Component background at rest.
  static const accent3 = ColorToken('ui.accent.3');

  /// Accent step 4 - Component background on hover.
  static const accent4 = ColorToken('ui.accent.4');

  /// Accent step 5 - Component background when active/pressed.
  static const accent5 = ColorToken('ui.accent.5');

  /// Accent step 6 - Subtle borders and separators.
  static const accent6 = ColorToken('ui.accent.6');

  /// Accent step 7 - Component borders at rest.
  static const accent7 = ColorToken('ui.accent.7');

  /// Accent step 8 - Component borders on hover and focus.
  static const accent8 = ColorToken('ui.accent.8');

  /// Accent step 9 - The most chromatic step: the mark fill behind
  /// [accentIndicator] and [accentTrack], and accent dots and icons. Labelled
  /// fills use [accentSolid].
  static const accent9 = ColorToken('ui.accent.9');

  /// Accent step 10 - Pressed or hovered mark fill. Labelled fills use
  /// [accentSolidHover].
  static const accent10 = ColorToken('ui.accent.10');

  /// Accent step 11 - Low contrast text.
  static const accent11 = ColorToken('ui.accent.11');

  /// Normal content fitted to the theme's soft and neutral surfaces.
  static const accentContent = ColorToken('ui.accent.content');

  /// Alpha content retained or fitted to the same contrast contract.
  static const accentContentAlpha = ColorToken('ui.accent.content-alpha');

  /// Accent step 12 - High contrast text.
  static const accent12 = ColorToken('ui.accent.12');

  /// Gray step 1 - Page background.
  static const gray1 = ColorToken('ui.gray.1');

  /// Gray step 2 - Panel and card backgrounds.
  static const gray2 = ColorToken('ui.gray.2');

  /// Gray step 3 - Input backgrounds and pressed states.
  static const gray3 = ColorToken('ui.gray.3');

  /// Gray step 4 - Input backgrounds on hover.
  static const gray4 = ColorToken('ui.gray.4');

  /// Gray step 5 - Active states and disabled backgrounds.
  static const gray5 = ColorToken('ui.gray.5');

  /// Gray step 6 - Subtle borders and dividers.
  static const gray6 = ColorToken('ui.gray.6');

  /// Gray step 7 - Standard borders and outlines.
  static const gray7 = ColorToken('ui.gray.7');

  /// Gray step 8 - Borders on hover and focus.
  static const gray8 = ColorToken('ui.gray.8');

  /// Gray step 9 - Solid neutral backgrounds.
  static const gray9 = ColorToken('ui.gray.9');

  /// Gray step 10 - Solid neutral backgrounds on hover.
  static const gray10 = ColorToken('ui.gray.10');

  /// Gray step 11 - Low contrast text and secondary content.
  static const gray11 = ColorToken('ui.gray.11');

  /// Gray step 12 - High contrast text and primary content.
  static const gray12 = ColorToken('ui.gray.12');

  /// Neutral surface baseline for the selected gray scale.
  static const graySurface = ColorToken('ui.gray.surface');

  /// Neutral indicator color (typically gray step 9)
  static const grayIndicator = ColorToken('ui.gray.indicator');

  /// Neutral track color (typically gray step 9)
  static const grayTrack = ColorToken('ui.gray.track');

  /// Contrast color for content over neutral solid backgrounds (white)
  static const grayContrast = ColorToken('ui.gray.contrast');

  // Accent alpha steps a1..a12
  static const accentA1 = ColorToken('ui.accent.a1');
  static const accentA2 = ColorToken('ui.accent.a2');
  static const accentA3 = ColorToken('ui.accent.a3');
  static const accentA4 = ColorToken('ui.accent.a4');
  static const accentA5 = ColorToken('ui.accent.a5');
  static const accentA6 = ColorToken('ui.accent.a6');
  static const accentA7 = ColorToken('ui.accent.a7');
  static const accentA8 = ColorToken('ui.accent.a8');
  static const accentA9 = ColorToken('ui.accent.a9');
  static const accentA10 = ColorToken('ui.accent.a10');
  static const accentA11 = ColorToken('ui.accent.a11');
  static const accentA12 = ColorToken('ui.accent.a12');

  // Gray alpha steps a1..a12
  static const grayA1 = ColorToken('ui.gray.a1');
  static const grayA2 = ColorToken('ui.gray.a2');
  static const grayA3 = ColorToken('ui.gray.a3');
  static const grayA4 = ColorToken('ui.gray.a4');
  static const grayA5 = ColorToken('ui.gray.a5');
  static const grayA6 = ColorToken('ui.gray.a6');
  static const grayA7 = ColorToken('ui.gray.a7');
  static const grayA8 = ColorToken('ui.gray.a8');
  static const grayA9 = ColorToken('ui.gray.a9');
  static const grayA10 = ColorToken('ui.gray.a10');
  static const grayA11 = ColorToken('ui.gray.a11');
  static const grayA12 = ColorToken('ui.gray.a12');

  /// Translucent black steps, independent of the selected theme.
  static const blackA1 = ColorToken('ui.black.a1');
  static const blackA2 = ColorToken('ui.black.a2');
  static const blackA3 = ColorToken('ui.black.a3');
  static const blackA4 = ColorToken('ui.black.a4');
  static const blackA5 = ColorToken('ui.black.a5');
  static const blackA6 = ColorToken('ui.black.a6');
  static const blackA7 = ColorToken('ui.black.a7');
  static const blackA8 = ColorToken('ui.black.a8');
  static const blackA9 = ColorToken('ui.black.a9');
  static const blackA10 = ColorToken('ui.black.a10');
  static const blackA11 = ColorToken('ui.black.a11');
  static const blackA12 = ColorToken('ui.black.a12');

  /// White alpha steps for transparent decoration and overlays.
  static const whiteA1 = ColorToken('ui.white.a1');
  static const whiteA2 = ColorToken('ui.white.a2');
  static const whiteA3 = ColorToken('ui.white.a3');
  static const whiteA4 = ColorToken('ui.white.a4');
  static const whiteA5 = ColorToken('ui.white.a5');
  static const whiteA6 = ColorToken('ui.white.a6');
  static const whiteA7 = ColorToken('ui.white.a7');
  static const whiteA8 = ColorToken('ui.white.a8');
  static const whiteA9 = ColorToken('ui.white.a9');
  static const whiteA10 = ColorToken('ui.white.a10');
  static const whiteA11 = ColorToken('ui.white.a11');
  static const whiteA12 = ColorToken('ui.white.a12');

  /// Mode-aware mixed shadow stroke.
  static const shadowStroke = ColorToken('ui.shadow.stroke');

  static const grayStroke3 = ColorToken('ui.gray.stroke.3');
  static const grayStroke4 = ColorToken('ui.gray.stroke.4');
  static const grayStroke5 = ColorToken('ui.gray.stroke.5');
  static const grayStroke6 = ColorToken('ui.gray.stroke.6');
  static const grayStroke7 = ColorToken('ui.gray.stroke.7');

  /// Space step 1 - 4px.
  static const space1 = SpaceToken('ui.space.1');

  /// Space step 2 - 8px.
  static const space2 = SpaceToken('ui.space.2');

  /// Space step 3 - 12px.
  static const space3 = SpaceToken('ui.space.3');

  /// Space step 4 - 16px.
  static const space4 = SpaceToken('ui.space.4');

  /// Space step 5 - 24px.
  static const space5 = SpaceToken('ui.space.5');

  /// Space step 6 - 32px.
  static const space6 = SpaceToken('ui.space.6');

  /// Space step 7 - 40px.
  static const space7 = SpaceToken('ui.space.7');

  /// Space step 8 - 48px.
  static const space8 = SpaceToken('ui.space.8');

  /// Space step 9 - 64px.
  static const space9 = SpaceToken('ui.space.9');

  /// Off-ladder steps the foundation uses: 18px (the large button's inline
  /// padding), 20px and 56px.
  static const space18 = SpaceToken('ui.space.18px');
  static const space20 = SpaceToken('ui.space.20px');
  static const space56 = SpaceToken('ui.space.56px');

  /// Control heights at sizes 1 to 4: 32, 40, 44 and 48px at 100% scaling.
  static const controlHeight1 = DoubleToken('ui.control.height.1');
  static const controlHeight2 = DoubleToken('ui.control.height.2');
  static const controlHeight3 = DoubleToken('ui.control.height.3');
  static const controlHeight4 = DoubleToken('ui.control.height.4');

  /// Spinner size 3 - 20px at 100% scaling.
  static const spinnerSize3 = DoubleToken('ui.spinner.size.3');

  /// Avatar sizes expressed as scaled pixels rather than spacing steps.
  static const avatarSize6 = DoubleToken('ui.avatar.size.6');
  static const avatarSize7 = DoubleToken('ui.avatar.size.7');
  static const avatarSize8 = DoubleToken('ui.avatar.size.8');
  static const avatarSize9 = DoubleToken('ui.avatar.size.9');

  static const avatarIconSize3 = DoubleToken('ui.avatar.icon-size.3');
  static const avatarIconSize9 = DoubleToken('ui.avatar.icon-size.9');

  static const badgePaddingY1 = DoubleToken('ui.badge.padding-y.1');

  /// Checkbox square sides expressed as scaled pixels by Fortal.
  static const checkboxSize1 = DoubleToken('ui.checkbox.size.1');
  static const checkboxSize2 = DoubleToken('ui.checkbox.size.2');
  static const checkboxSize3 = DoubleToken('ui.checkbox.size.3');

  /// The box the checkbox fill and stroked mark are drawn in; it covers the
  /// square, frame included.
  static const checkboxIndicatorSize1 = DoubleToken(
    'ui.checkbox.indicator-size.1',
  );
  static const checkboxIndicatorSize2 = DoubleToken(
    'ui.checkbox.indicator-size.2',
  );

  /// Radio circles; odd circles keep an odd dot on whole pixels.
  ///
  /// These values need dedicated tokens because arithmetic on an unresolved
  /// token reference would destroy its identity before Mix can resolve it.
  static const radioSize2 = DoubleToken('ui.radio.size.2');
  static const radioSize3 = DoubleToken('ui.radio.size.3');
  static const radioIndicatorSize1 = DoubleToken('ui.radio.indicator-size.1');
  static const radioIndicatorSize2 = DoubleToken('ui.radio.indicator-size.2');

  /// Checkbox corners, following the theme's radius setting.
  static const checkboxRadius1 = RadiusToken('ui.checkbox.radius.1');
  static const checkboxRadius2 = RadiusToken('ui.checkbox.radius.2');
  static const checkboxRadius3 = RadiusToken('ui.checkbox.radius.3');

  /// Switch geometry that cannot be derived from unresolved token references.
  static const switchHeight2 = DoubleToken('ui.switch.height.2');
  static const switchHeight3 = DoubleToken('ui.switch.height.3');
  static const switchWidth1 = DoubleToken('ui.switch.width.1');
  static const switchWidth2 = DoubleToken('ui.switch.width.2');
  static const switchWidth3 = DoubleToken('ui.switch.width.3');
  static const switchThumbSize1 = DoubleToken('ui.switch.thumb-size.1');
  static const switchThumbSize2 = DoubleToken('ui.switch.thumb-size.2');
  static const switchThumbSize3 = DoubleToken('ui.switch.thumb-size.3');

  static const progressHeight2 = DoubleToken('ui.progress.height.2');
  static const progressRadius1 = RadiusToken('ui.progress.radius.1');
  static const progressRadius2 = RadiusToken('ui.progress.radius.2');
  static const progressRadius3 = RadiusToken('ui.progress.radius.3');

  static const sliderTrackSize1 = DoubleToken('ui.slider.track-size.1');
  static const sliderTrackSize2 = DoubleToken('ui.slider.track-size.2');
  static const sliderTrackSize3 = DoubleToken('ui.slider.track-size.3');
  static const sliderThumbSize1 = DoubleToken('ui.slider.thumb-size.1');
  static const sliderThumbSize2 = DoubleToken('ui.slider.thumb-size.2');
  static const sliderThumbSize3 = DoubleToken('ui.slider.thumb-size.3');
  static const sliderTrackRadius1 = RadiusToken('ui.slider.track-radius.1');
  static const sliderTrackRadius2 = RadiusToken('ui.slider.track-radius.2');
  static const sliderTrackRadius3 = RadiusToken('ui.slider.track-radius.3');

  /// TextArea metrics that cannot be expressed by existing spacing tokens.
  static const textAreaMinHeight3 = DoubleToken('ui.text-area.min-height.3');

  /// DataList metrics that cannot be expressed by existing spacing tokens.
  static const dataListRowGap3 = DoubleToken('ui.data-list.row-gap.3');
  static const dataListLabelMinWidth = DoubleToken(
    'ui.data-list.label-min-width',
  );

  /// Exact uppercase fallback typography for each Avatar size.
  static const avatarFallback1One = TextStyleToken('ui.avatar.fallback.1.one');
  static const avatarFallback1Two = TextStyleToken('ui.avatar.fallback.1.two');
  static const avatarFallback2One = TextStyleToken('ui.avatar.fallback.2.one');
  static const avatarFallback2Two = TextStyleToken('ui.avatar.fallback.2.two');
  static const avatarFallback3One = TextStyleToken('ui.avatar.fallback.3.one');
  static const avatarFallback3Two = TextStyleToken('ui.avatar.fallback.3.two');
  static const avatarFallback4One = TextStyleToken('ui.avatar.fallback.4.one');
  static const avatarFallback4Two = TextStyleToken('ui.avatar.fallback.4.two');
  static const avatarFallback5 = TextStyleToken('ui.avatar.fallback.5');
  static const avatarFallback6 = TextStyleToken('ui.avatar.fallback.6');
  static const avatarFallback7 = TextStyleToken('ui.avatar.fallback.7');
  static const avatarFallback8 = TextStyleToken('ui.avatar.fallback.8');
  static const avatarFallback9 = TextStyleToken('ui.avatar.fallback.9');

  /// Tabs size 1 inner vertical padding - 2px at 100% scaling.
  static const tabInnerPaddingY1 = DoubleToken('ui.tabs.inner-padding-y.1');

  /// Tabs size 1 active tracking - -0.12px at 100% scaling.
  static const tabActiveLetterSpacing1 = DoubleToken(
    'ui.tabs.active-letter-spacing.1',
  );

  /// Tabs size 2 active tracking - -0.14px at 100% scaling.
  static const tabActiveLetterSpacing2 = DoubleToken(
    'ui.tabs.active-letter-spacing.2',
  );

  /// Table surface border - `color-mix(in oklab, gray-a5, gray-6)`.
  ///
  /// The existing `grayStroke*` tokens blend an alpha step with the *same*
  /// numbered solid step at 25%; Table blends step 5 with step 6 at 50%.
  static const dataTableBorder = ColorToken('ui.data-table.border');

  /// Select size-1 indicator column width (20px at 100% scaling).
  static const selectIndicatorWidth1 = DoubleToken(
    'ui.select.indicator-width.1',
  );

  /// Select size-2/3 check size (10px at 100% scaling).
  static const selectIndicatorSize2 = DoubleToken('ui.select.indicator-size.2');

  /// Select trigger chevron, sizes 1-2 (9px; does not follow scaling).
  static const selectTriggerIndicatorSize12 = DoubleToken(
    'ui.select.trigger-indicator-size.1-2',
  );

  /// Select trigger chevron, size 3 (11px; does not follow scaling).
  static const selectTriggerIndicatorSize3 = DoubleToken(
    'ui.select.trigger-indicator-size.3',
  );

  /// Negative margins that cancel Select ghost-trigger padding.
  static const selectGhostMarginX12 = DoubleToken(
    'ui.select.ghost-margin-x.1-2',
  );
  static const selectGhostMarginY12 = DoubleToken(
    'ui.select.ghost-margin-y.1-2',
  );
  static const selectGhostMarginX3 = DoubleToken('ui.select.ghost-margin-x.3');
  static const selectGhostMarginY3 = DoubleToken('ui.select.ghost-margin-y.3');

  /// Radius step 1 - 6px: small marks.
  static const radius1 = RadiusToken('ui.radius.1');

  /// Radius step 2 - 10px: items inside a control.
  static const radius2 = RadiusToken('ui.radius.2');

  /// Radius step 3 - 12px: small controls.
  static const radius3 = RadiusToken('ui.radius.3');

  /// Radius step 4 - 14px: controls.
  static const radius4 = RadiusToken('ui.radius.4');

  /// Radius step 5 - 16px: large controls.
  static const radius5 = RadiusToken('ui.radius.5');

  /// Radius step 6 - 20px: panels.
  static const radius6 = RadiusToken('ui.radius.6');

  /// Radius step 7 - 24px: dialogs and large surfaces.
  static const radius7 = RadiusToken('ui.radius.7');

  /// Theme-level full radius, enabled only by [UiRadius.full].
  static const radiusFull = RadiusToken('ui.radius.full');

  /// Radius used by control thumbs.
  static const radiusThumb = RadiusToken('ui.radius.thumb');

  /// Fixed circle radius for shapes that stay circular across theme presets.
  static const radiusCircle = RadiusToken('ui.radius.circle');

  /// Radius step 1 promoted to a pill when the theme radius is full.
  static const radius1OrFull = RadiusToken('ui.radius.1-or-full');

  /// Radius step 2 promoted to a pill when the theme radius is full.
  static const radius2OrFull = RadiusToken('ui.radius.2-or-full');

  /// Radius step 3 promoted to a pill when the theme radius is full.
  static const radius3OrFull = RadiusToken('ui.radius.3-or-full');

  /// Radius step 4 promoted to a pill when the theme radius is full.
  static const radius4OrFull = RadiusToken('ui.radius.4-or-full');

  /// Radius step 5 promoted to a pill when the theme radius is full.
  static const radius5OrFull = RadiusToken('ui.radius.5-or-full');

  /// Radius step 6 promoted to a pill when the theme radius is full.
  static const radius6OrFull = RadiusToken('ui.radius.6-or-full');

  /// Radius step 1 promoted to the control-thumb radius when larger.
  static const radius1OrThumb = RadiusToken('ui.radius.1-or-thumb');

  /// Radius step 2 promoted to the control-thumb radius when larger.
  static const radius2OrThumb = RadiusToken('ui.radius.2-or-thumb');

  /// Shadow level 1 - Resting: hovered buttons.
  static const shadow1 = BoxShadowToken('ui.shadow.1');

  /// Shadow level 1 as a [RemixBoxShadow] list.
  static const shadow1Layers = RemixBoxShadowListToken('ui.shadow.1.layers');

  /// Shadow level 2 - Low elevation.
  static const shadow2 = BoxShadowToken('ui.shadow.2');

  /// Shadow level 3 - Raised: tooltips and hovered cards.
  static const shadow3 = BoxShadowToken('ui.shadow.3');

  /// Shadow level 4 - High elevation.
  static const shadow4 = BoxShadowToken('ui.shadow.4');

  /// Shadow level 5 - Floating: menus, popovers, dialogs and toasts.
  static const shadow5 = BoxShadowToken('ui.shadow.5');

  /// Shadow level 6 - Maximum elevation.
  static const shadow6 = BoxShadowToken('ui.shadow.6');

  /// Three-layer shadow of switch and slider thumbs.
  static const shadowThumb = BoxShadowToken('ui.shadow.thumb');

  static const baseButtonGhostMarginX12 = DoubleToken(
    'ui.base-button.ghost.margin-x.1-2',
  );
  static const baseButtonGhostMarginY12 = DoubleToken(
    'ui.base-button.ghost.margin-y.1-2',
  );
  static const baseButtonGhostMarginX3 = DoubleToken(
    'ui.base-button.ghost.margin-x.3',
  );
  static const baseButtonGhostMarginY3 = DoubleToken(
    'ui.base-button.ghost.margin-y.3',
  );
  static const baseButtonGhostMarginX4 = DoubleToken(
    'ui.base-button.ghost.margin-x.4',
  );
  static const baseButtonGhostMarginY4 = DoubleToken(
    'ui.base-button.ghost.margin-y.4',
  );
  static const iconButtonGhostMargin1 = DoubleToken(
    'ui.icon-button.ghost.margin.1',
  );
  static const iconButtonGhostMargin2 = DoubleToken(
    'ui.icon-button.ghost.margin.2',
  );
  static const iconButtonGhostMargin3 = DoubleToken(
    'ui.icon-button.ghost.margin.3',
  );
  static const iconButtonGhostMargin4 = DoubleToken(
    'ui.icon-button.ghost.margin.4',
  );
  static const cardGhostMargin1 = DoubleToken('ui.card.ghost.margin.1');
  static const cardGhostMargin2 = DoubleToken('ui.card.ghost.margin.2');
  static const cardGhostMargin3 = DoubleToken('ui.card.ghost.margin.3');
  static const cardGhostMargin4 = DoubleToken('ui.card.ghost.margin.4');
  static const cardGhostMargin5 = DoubleToken('ui.card.ghost.margin.5');

  /// Standard border width (1px).
  static const borderWidth1 = SpaceToken('ui.border.width.1');

  /// Thick border width (2px).
  static const borderWidth2 = SpaceToken('ui.border.width.2');

  /// Focus ring border width (2px).
  static const focusRingWidth = SpaceToken('ui.focus.ring.width');

  /// Focus ring offset distance from element edge.
  static const focusRingOffset = SpaceToken('ui.focus.ring.offset');

  /// Text size 1 - 12px (hints, captions and badges).
  static const text1 = TextStyleToken('ui.text.1');

  /// Text size 2 - 13px (control labels: buttons, tabs, menu items).
  static const text2 = TextStyleToken('ui.text.2');

  /// Text size 3 - 15px (body text, the page default).
  static const text3 = TextStyleToken('ui.text.3');

  /// Text size 4 - 17px (dialog and card titles).
  static const text4 = TextStyleToken('ui.text.4');

  /// Text size 5 - 20px (small headings).
  static const text5 = TextStyleToken('ui.text.5');

  /// Text size 6 - 22px (medium headings).
  static const text6 = TextStyleToken('ui.text.6');

  /// Text size 7 - 28px (large headings, display family).
  static const text7 = TextStyleToken('ui.text.7');

  /// Text size 8 - 34px (extra large headings, display family).
  static const text8 = TextStyleToken('ui.text.8');

  /// Text size 9 - 40px (display text, display family).
  static const text9 = TextStyleToken('ui.text.9');

  /// Typed text in fields: 14px, between [text2] and [text3].
  static const textField = TextStyleToken('ui.text.field');

  /// Light font weight (300).
  static const fontWeightLight = FontWeightToken('ui.font.weight.light');

  /// Regular font weight (400).
  static const fontWeightRegular = FontWeightToken('ui.font.weight.regular');

  /// Medium font weight (500).
  static const fontWeightMedium = FontWeightToken('ui.font.weight.medium');

  /// Semibold font weight (600).
  static const fontWeightSemibold = FontWeightToken('ui.font.weight.semibold');

  /// Bold font weight (700).
  static const fontWeightBold = FontWeightToken('ui.font.weight.bold');

  /// Fast animation duration (100ms).
  @Deprecated(
    'Use Duration(milliseconds: 100) or an app-owned DurationToken. '
    'Will be removed in a future registry revision.',
  )
  static const transitionFast = DurationToken('ui.transition.fast');

  /// Slow animation duration (300ms).
  @Deprecated(
    'Use Duration(milliseconds: 300) or an app-owned DurationToken. '
    'Will be removed in a future registry revision.',
  )
  static const transitionSlow = DurationToken('ui.transition.slow');

  static const skeletonPulseDuration = DurationToken(
    'ui.skeleton.pulse-duration',
  );
}

/// Whether the nearest [UiTheme] asks for high contrast. False outside one.
bool uiThemeHighContrast(BuildContext context) =>
    UiTheme.maybeOf(context)?.highContrast ?? false;

/// [rest], or [lifted] once the theme asks for high contrast. [force] is a
/// recipe's own `highContrast` flag and picks [lifted] under any theme.
///
/// One token per pair, so equal recipes stay equal.
MixToken<Color> uiContrastLift(
  MixToken<Color> rest,
  MixToken<Color> lifted, {
  bool force = false,
}) => force
    ? lifted
    : _lifts.putIfAbsent(
        (rest, lifted),
        () => ContextToken<Color>(
          (context) =>
              (uiThemeHighContrast(context) ? lifted : rest).resolve(context),
        ),
      );

final _lifts = <(MixToken<Color>, MixToken<Color>), ContextToken<Color>>{};

/// Muted ink for placeholders, captions and resting labels: gray 10, which
/// reads near 4:1 on the page, or gray 11 under high contrast.
final uiMutedInk = uiContrastLift(UiTokens.gray10, UiTokens.gray11);

/// The quiet edge of frames, rules and dividers: gray 7, which sits near
/// 1.2:1 on the page, or gray 10 under high contrast.
final uiHairline = uiContrastLift(UiTokens.gray7, UiTokens.gray10);
