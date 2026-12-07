/// Remix design system widgets and styles.
///
/// Remix ships no theme. For a ready-made Fortaleza-inspired starting point,
/// initialize the application-owned `fortal` preset with `remix_cli`.
library remix;

/// COMPONENTS
export 'src/components/accordion/accordion.dart';
export 'src/components/app_bar/app_bar.dart';
export 'src/components/avatar/avatar.dart';
export 'src/components/badge/badge.dart';
export 'src/components/bottom_sheet/bottom_sheet.dart';
export 'src/components/button/button.dart';
export 'src/components/calendar/calendar.dart';
export 'src/components/date_picker/date_picker.dart';
export 'src/components/callout/callout.dart';
export 'src/components/card/card.dart';
export 'src/components/checkbox/checkbox.dart';
export 'src/components/color_picker/color_picker.dart';
export 'src/components/combobox/combobox.dart';
export 'src/components/data_list/data_list.dart';
export 'src/components/data_table/data_table.dart';
export 'src/components/dialog/dialog.dart';
export 'src/components/disclosure/disclosure.dart';
export 'src/components/divider/divider.dart';
export 'src/components/icon_button/icon_button.dart';
export 'src/components/link/link.dart';
export 'src/components/menu/menu.dart';
export 'src/components/number_field/number_field.dart';
export 'src/components/popover/popover.dart';
export 'src/components/progress/progress.dart';
export 'src/components/radio/radio.dart';
export 'src/components/resizable_panels/resizable_panels.dart';
export 'src/components/rating/rating.dart';
export 'src/components/segmented_control/segmented_control.dart';
export 'src/components/select/select.dart';
export 'src/components/sidebar/sidebar.dart';
export 'src/components/sidebar/sidebar_layout.dart'
    show RemixSidebarLayout, RemixSidebarLayoutScope;
export 'src/components/skeleton/skeleton.dart';
export 'src/components/slider/slider.dart';
export 'src/components/spinner/spinner.dart';
export 'src/components/switch/switch.dart';
export 'src/components/tabs/tabs.dart';
export 'src/components/tag_input/tag_input.dart';
export 'src/components/textfield/textfield.dart';
export 'src/components/toast/toast.dart';
export 'src/components/toggle/toggle.dart';
export 'src/components/toggle_group/toggle_group.dart';
export 'src/components/tooltip/tooltip.dart';
export 'src/components/tree_view/tree_view.dart';

/// EXTERNAL DEPENDENCIES
export 'package:mix/mix.dart';
export 'package:naked_ui/naked_ui.dart'
    show
        CivilDateRange,
        NakedAccordionItemState,
        NakedAccordionTriggerBuilder,
        NakedAreaSliderState,
        NakedCalendarState,
        NakedCalendarDayState,
        NakedDisclosureState,
        NakedComboboxState,
        NakedComboboxFieldBuilder,
        NakedDisclosureTransitionBuilder,
        NakedMenuState,
        NakedPopoverState,
        NakedRangeCalendarState,
        NakedRangePosition,
        NakedResizableHandleState,
        NakedResizablePanelSide,
        NakedResizableSemanticFormatter,
        NakedScrollbar,
        NakedSearchField,
        NakedSearchFieldBindings,
        NakedSliderSemanticFormatterCallback,
        NakedTabState,
        NakedTabsScope,
        NakedTagInputDuplicates,
        NakedTagInputMessages,
        NakedTreeItemState,
        OverlayAlignment,
        OverlayPlacement,
        OverlayPositionConfig,
        OverlaySide,
        civilDate,
        compareCivilDates,
        isSameCivilDate;

/// RENDERING
export 'src/rendering/remix_blend_mode.dart' show RemixBlendMode;
export 'src/rendering/remix_ordered_color_filter.dart'
    show
        RemixCssColorFilterFunction,
        RemixCssColorFilterOperation,
        RemixOrderedColorFilterModifier;
export 'src/rendering/remix_box_effects.dart'
    show
        RemixBoxShadowKind,
        RemixBoxShadow,
        RemixBoxShadowMix,
        RemixBoxShadowListToken,
        RemixLinearGradientMix,
        RemixBoxEffectLayerSpec,
        RemixBoxEffectLayerMix,
        RemixBoxEffectsSpec,
        RemixBoxEffectsMix;

export 'src/utilities/remix_anchor.dart' show remixAnchorWidth;
export 'src/utilities/remix_loading.dart'
    show RemixLoadingTransition, RemixLoadingTransitionBuilder;
export 'src/utilities/remix_panel_transition.dart'
    show
        RemixPanelTransition,
        RemixPanelTransitionBuilder,
        RemixPanelTransitionInfo;
export 'src/utilities/remix_placement.dart' show RemixPlacement;
export 'src/utilities/remix_reduced_motion.dart' show RemixReducedMotionBuilder;

/// STYLER CONVENIENCES
export 'src/utilities/remix_style.dart'
    show RemixBoxStylerAnchors, RemixBoxStylerMixin, RemixStyleSpecBuilder;
export 'src/utilities/selected_mixin.dart'
    show SelectedWidgetStateVariantExtension;

/// DEPRECATED
export 'deprecated.dart'
    show
        RemixAccordionStyler,
        RemixAvatarStyler,
        RemixBadgeStyler,
        RemixButtonStyler,
        RemixCalloutStyler,
        RemixCardStyler,
        RemixCheckboxStyler,
        RemixDialogStyler,
        RemixDividerStyler,
        RemixIconButtonStyler,
        RemixMenuItemStyler,
        RemixMenuStyler,
        RemixMenuTriggerStyler,
        RemixPopoverStyler,
        RemixProgressStyler,
        RemixRadioStyler,
        RemixSelectContentStyler,
        RemixSelectMenuItemStyler,
        RemixSelectStyler,
        RemixSelectTriggerStyler,
        RemixSliderStyler,
        RemixSpinnerStyler,
        RemixSwitchStyler,
        RemixTabBarStyler,
        RemixTabStyler,
        RemixTabViewStyler,
        RemixTextFieldStyler,
        RemixToggleGroupItemStyler,
        RemixToggleGroupStyler,
        RemixToggleStyler,
        RemixTooltipStyler;
