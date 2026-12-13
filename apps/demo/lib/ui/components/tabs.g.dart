// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tabs.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal TabBar recipe: a muted, framed bar whose raised pill glides to
/// the selected tab.
///
/// The bar hugs its tabs: the muted fill inside a 1px border with 14px
/// corners, with 4px beside and between the tabs. Each tab carries half of
/// that gap on either side, so the gap holds in whatever row the caller lays
/// the tabs out in. The pill is the surface fill with a 1px border, 11px
/// corners and the resting shadow, inset from the selected tab's 40px touch
/// target by that half gap and by 4px top and bottom, so it is 32px tall in a
/// 42px bar. It glides over 200ms on the standard ease. Under the theme's
/// high contrast both borders move to gray step 10, which keeps 3:1 against
/// the bar and the page.
class FortalTabBar extends StatelessWidget {
  const FortalTabBar({
    super.key,
    this.style = const TabBarStyler.create(),
    required this.child,
  });

  final TabBarStyler style;

  final Widget child;

  @override
  Widget build(BuildContext _) {
    return RemixTabBar(
      style: fortalTabBarStyle(style: style),
      child: child,
    );
  }
}

/// The Fortal Tab recipe.
///
/// A tab is a 32px trigger with 11px corners and a medium-weight label.
/// Labels are muted at rest, foreground under the pointer and the accent's
/// strong text step when selected, where the bar's pill shows through. Colours
/// change over 150ms. A disabled tab shows at 50%.
///
/// [highContrast], or the theme's high contrast, moves resting labels from
/// gray step 10 to step 11 and the selected label to accent step 12, which
/// keeps 4.5:1 on the bar and the pill.
class FortalTab extends StatelessWidget {
  const FortalTab({
    super.key,
    this.size = FortalTabsSize.size2,
    this.highContrast = false,
    this.style = const TabStyler.create(),
    required this.tabId,
    this.child,
    this.label,
    this.icon,
    this.enabled = true,
    this.mouseCursor = SystemMouseCursors.click,
    this.enableFeedback = true,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.onHoverChange,
    this.onPressChange,
    this.builder,
    this.semanticLabel,
  });

  final FortalTabsSize size;

  final bool highContrast;

  final TabStyler style;

  final String tabId;

  final Widget? child;

  final String? label;

  final IconData? icon;

  final bool enabled;

  final MouseCursor mouseCursor;

  final bool enableFeedback;

  final FocusNode? focusNode;

  final bool autofocus;

  final ValueChanged<bool>? onFocusChange;

  final ValueChanged<bool>? onHoverChange;

  final ValueChanged<bool>? onPressChange;

  final ValueWidgetBuilder<NakedTabState>? builder;

  final String? semanticLabel;

  @override
  Widget build(BuildContext _) {
    return RemixTab(
      style: fortalTabStyle(
        size: size,
        highContrast: highContrast,
        style: style,
      ),
      tabId: tabId,
      label: label,
      icon: icon,
      enabled: enabled,
      mouseCursor: mouseCursor,
      enableFeedback: enableFeedback,
      focusNode: focusNode,
      autofocus: autofocus,
      onFocusChange: onFocusChange,
      onHoverChange: onHoverChange,
      onPressChange: onPressChange,
      builder: builder,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}
