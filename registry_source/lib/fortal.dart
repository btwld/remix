/// Fortal: a Fortaleza-inspired preset theme and widget catalog for Remix.
///
/// Fortal is built on [package:remix](https://pub.dev/packages/remix). It adds a
/// token scope ([FortalTheme]), the `fortal*Style()` recipes, and a matching
/// catalog of ready-made `Fortal*` widgets. It does not re-export `remix`; add
/// `package:remix/remix.dart` alongside this import when you need the base
/// widgets or stylers.
library;

/// ICONS
export 'src/fortal/icons.dart';

/// THEME
export 'src/fortal/theme/fortal_colors.dart'
    hide
        fortalNeutral,
        fortalNeutralPalettes,
        fortalGrayNeutral,
        fortalSageNeutral,
        fortalSlateNeutral,
        fortalOliveNeutral,
        fortalSandNeutral,
        fortalFunctionalLight,
        fortalFunctionalDark;
export 'src/fortal/theme/palette.dart';
export 'src/fortal/theme/theme.dart';
export 'src/fortal/components/base_button.dart';

/// MOTION
export 'src/fortal/motion/motion.dart';

/// RECIPES
export 'src/fortal/components/accordion.dart';
export 'src/fortal/components/action_button.dart';
export 'src/fortal/components/app_bar.dart';
export 'src/fortal/components/avatar.dart';
export 'src/fortal/components/avatar_group.dart';
export 'src/fortal/components/badge.dart';
export 'src/fortal/components/breadcrumbs.dart';
export 'src/fortal/components/bottom_sheet.dart';
export 'src/fortal/components/button.dart';
export 'src/fortal/components/button_group.dart';
export 'src/fortal/components/callout.dart';
export 'src/fortal/components/card.dart';
export 'src/fortal/components/chart.dart';
export 'src/fortal/components/checkbox.dart';
export 'src/fortal/components/code.dart';
export 'src/fortal/components/data_list.dart';
export 'src/fortal/components/data_table.dart';
export 'src/fortal/components/dialog.dart';
export 'src/fortal/components/disclosure.dart';
export 'src/fortal/components/divider.dart';
export 'src/fortal/components/drawer.dart';
export 'src/fortal/components/empty_state.dart';
export 'src/fortal/components/file_dropzone.dart';
export 'src/fortal/components/heading.dart';
export 'src/fortal/components/hover_card.dart';
export 'src/fortal/components/icon_button.dart';
export 'src/fortal/components/kbd.dart';
export 'src/fortal/components/link.dart';
export 'src/fortal/components/context_menu.dart';
export 'src/fortal/components/copy_button.dart';
export 'src/fortal/components/menu.dart';
export 'src/fortal/components/number_field.dart';
export 'src/fortal/components/pagination.dart';
export 'src/fortal/components/password_field.dart';
export 'src/fortal/components/popover.dart';
export 'src/fortal/components/progress.dart';
export 'src/fortal/components/radio.dart';
export 'src/fortal/components/rating.dart';
export 'src/fortal/components/scroll_area.dart';
export 'src/fortal/components/search_field.dart';
export 'src/fortal/components/tag_input.dart';
export 'src/fortal/components/range_slider.dart';
export 'src/fortal/components/segmented_control.dart';
export 'src/fortal/components/multi_select.dart';
export 'src/fortal/components/select.dart';
export 'src/fortal/components/sidebar.dart';
export 'src/fortal/components/sidebar_layout.dart';
export 'src/fortal/components/skeleton.dart';
export 'src/fortal/components/slider.dart';
export 'src/fortal/components/split_button.dart';
export 'src/fortal/components/spinner.dart';
export 'src/fortal/components/stepper.dart';
export 'src/fortal/components/surface.dart';
export 'src/fortal/components/switch.dart';
export 'src/fortal/components/tabs.dart';
export 'src/fortal/components/text.dart';
export 'src/fortal/components/text_field.dart';
export 'src/fortal/components/time_picker.dart';
export 'src/fortal/components/toast.dart';
export 'src/fortal/components/toggle.dart';
export 'src/fortal/components/toggle_group.dart';
export 'src/fortal/components/tooltip.dart';
export 'src/fortal/components/tree_view.dart';
export 'src/fortal/components/typography.dart';
export 'src/fortal/components/color_picker.dart';
export 'src/fortal/components/combobox.dart';
export 'src/fortal/components/calendar.dart';
export 'src/fortal/components/date_picker.dart';
export 'src/fortal/components/range_calendar.dart';
export 'src/fortal/components/date_range_picker.dart';
export 'src/fortal/components/resizable_panels.dart';

/// AGENT RECIPES
export 'src/fortal/recipes/agent_glyphs_recipe.dart';
export 'src/fortal/recipes/answer_recipe.dart';
export 'src/fortal/recipes/composer_recipe.dart';
export 'src/fortal/recipes/conversation_recipe.dart';
export 'src/fortal/recipes/message_recipe.dart';
export 'src/fortal/recipes/sources_recipe.dart';
export 'src/fortal/recipes/steps_recipe.dart';
export 'src/fortal/recipes/suggestions_recipe.dart';
export 'src/fortal/recipes/tool_call_recipe.dart';
