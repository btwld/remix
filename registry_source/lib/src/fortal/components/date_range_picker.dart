import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../theme/theme.dart';
import 'calendar.dart';
import 'popover.dart';
import 'range_calendar.dart';

/// Fortal's DateRangePicker composition.
///
/// Remix owns civil-date selection, focus, keyboard navigation and semantics.
/// Multiple independent child styles require a hand-written facade; caller
/// overrides merge last and there is no generated adapter.
class FortalDateRangePicker extends StatelessWidget {
  const FortalDateRangePicker({
    super.key,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    this.onChanged,
    this.onOpen,
    this.onClose,
    this.currentDate,
    this.isDateUnavailable,
    this.firstDayOfWeek = DateTime.sunday,
    this.enabled = true,
    this.semanticLabel = 'Choose date range',
    this.placeholder = 'Select dates',
    this.formatRange,
    this.calendarLabels = const RemixCalendarLabels(),
    this.rangeLabels = const RemixRangeCalendarLabels(),
    this.focusNode,
    this.autofocus = false,
    this.positioning = const OverlayPositionConfig(
      sideOffset: 8,
      collisionPadding: EdgeInsets.all(8),
    ),
    this.buttonStyle = const ButtonStyler.create(),
    this.calendarStyle = const CalendarStyler.create(),
    this.popoverStyle = const PopoverStyler.create(),
    this.navigationStyle = const IconButtonStyler.create(),
    this.selectorStyle = const SelectStyler.create(),
    this.summaryBuilder,
  });

  /// Parent-owned complete inclusive range, or null for an empty selection.
  /// Civil-date comparison and bounds follow [RemixRangeCalendar].
  final CivilDateRange? value;

  /// Inclusive earliest selectable civil date; time and UTC flag are ignored.
  final DateTime firstDate;

  /// Inclusive latest selectable civil date, on or after [firstDate].
  final DateTime lastDate;

  /// Complete-range request. Null disables the trigger and calendar.
  final ValueChanged<CivilDateRange>? onChanged;

  /// Called when the picker's popover opens.
  final VoidCallback? onOpen;

  /// Called when the popover closes: after [onChanged] for a completed range,
  /// or alone when the picker is dismissed with or without a draft.
  /// Removing an open picker does not call this callback.
  final VoidCallback? onClose;

  /// Today marker and fallback focus date; defaults to the current date.
  final DateTime? currentDate;

  /// Marks in-range dates unselectable while keeping them keyboard-focusable.
  final bool Function(DateTime)? isDateUnavailable;

  /// First weekday column, from Monday=1 through Sunday=7.
  final int firstDayOfWeek;

  /// Whether the trigger can open the calendar and dates can be selected.
  /// Disabling an open picker closes it without selecting.
  final bool enabled;

  /// Field purpose and the trigger's accessible name, such as "Stay dates".
  /// The trigger's accessible value is the complete range from
  /// [RemixRangeCalendarLabels.rangeValue], a one-day range's single date, or
  /// [RemixRangeCalendarLabels.noRange].
  final String semanticLabel;

  /// Visible trigger text without a complete range.
  final String placeholder;

  /// Visible trigger and footer text for a complete range. With English
  /// [calendarLabels] it defaults to the short form "Mar 10 – 18, 2026",
  /// "Mar 10 – Apr 2, 2026" or "Mar 10, 2026"; with localized month names, to
  /// the [RemixCalendarLabels.fullDate] endpoints joined by an en dash.
  /// Provide this callback for locale-specific range grammar. It only changes
  /// what is painted, never the accessible value.
  final String Function(CivilDateRange)? formatRange;

  /// Caller-owned date labels and formatters; English by default.
  final RemixCalendarLabels calendarLabels;

  /// Caller-owned range roles, summaries and accessible values; English by default.
  final RemixRangeCalendarLabels rangeLabels;

  /// Optional caller-owned trigger focus node. Replacing it closes the picker.
  final FocusNode? focusNode;

  /// Whether to focus the trigger automatically; does not open the calendar.
  final bool autofocus;

  /// Panel placement, offsets and collision padding relative to the trigger.
  /// The panel also avoids the view's safe area and keyboard exclusions.
  final OverlayPositionConfig positioning;

  /// Trigger styling, resolved against the trigger's own interaction state.
  final ButtonStyler buttonStyle;

  /// Calendar and day styling, resolved against each part's own state.
  final CalendarStyler calendarStyle;

  /// Styling for the popover panel containing the calendar.
  final PopoverStyler popoverStyle;

  /// Month-navigation button styling, resolved in each button's state.
  final IconButtonStyler navigationStyle;

  /// Month/year selector styling, resolved in each selector’s state.
  final SelectStyler selectorStyle;

  /// Paints the calendar's range summary; see
  /// [RemixRangeCalendar.summaryBuilder]. Unpainted, but still announced, by
  /// default.
  final Widget Function(BuildContext context, String summary)? summaryBuilder;

  @override
  Widget build(BuildContext context) => RemixDateRangePicker(
    value: value,
    firstDate: firstDate,
    lastDate: lastDate,
    onChanged: onChanged,
    onOpen: onOpen,
    onClose: onClose,
    currentDate: currentDate,
    isDateUnavailable: isDateUnavailable,
    firstDayOfWeek: firstDayOfWeek,
    enabled: enabled,
    semanticLabel: semanticLabel,
    placeholder: placeholder,
    calendarLabels: calendarLabels,
    rangeLabels: rangeLabels,
    summaryBuilder: summaryBuilder,
    formatRange: formatRange ?? _shortRange(calendarLabels),
    focusNode: focusNode,
    autofocus: autofocus,
    positioning: positioning,
    icon: RemixIcons.calendar,
    trailingIcon: RemixIcons.chevronDown,
    footerBuilder: (context, value) => fortalCalendarFooter(
      value == null
          ? calendarLabels.noDate
          : (formatRange ??
                _shortRange(calendarLabels) ??
                _range(calendarLabels))(value),
    ),
    closeDelay: const Duration(milliseconds: 300),
    placeholderStyle: ButtonStyler().label(
      TextStyler()
          .color(FortalTokens.gray11())
          .fontWeight(FortalTokens.fontWeightRegular()),
    ),
    expandedStyle: _triggerHover,
    buttonStyle: _trigger(context).merge(buttonStyle),
    popoverStyle: fortalPopoverStyle()
        .maxWidth(_popupMaxWidth(context))
        .padding(.all(10))
        .borderRadius(.all(_panelCorner()))
        .color(FortalTokens.colorPanelSolid())
        .panelTransition(fortalCalendarPanelTransition)
        .merge(popoverStyle),
    navigationStyle: fortalCalendarNavigationStyle(
      context,
    ).merge(navigationStyle),
    selectorStyle: fortalCalendarSelectorStyle(context).merge(selectorStyle),
    calendarStyle: fortalRangeCalendarStyle(
      style: fortalCalendarGeometry(
        context,
        width: 252,
      ).wrap(fortalCalendarScrollCue()).merge(calendarStyle),
    ),
  );
}

/// The calendar scales with text, so the popup's cap grows with it. Reduced
/// text keeps the cap, which would otherwise fall under the popup's minimum
/// width.
double _popupMaxWidth(BuildContext context) {
  final cap = FortalTokens.popoverMaxWidth.resolve(context);

  return math.max(cap, MediaQuery.textScalerOf(context).scale(cap));
}

String Function(CivilDateRange) _range(RemixCalendarLabels labels) =>
    (range) =>
        '${labels.fullDate(range.start)} – ${labels.fullDate(range.end)}';

/// Fortal's short English range, which shares the year and month between the
/// ends when they match. Null when [labels] carry localized month names: the
/// order and abbreviations below are English.
String Function(CivilDateRange)? _shortRange(RemixCalendarLabels labels) {
  if (labels.month != const RemixCalendarLabels().month) return null;
  String month(DateTime d) => labels.month(d.month).substring(0, 3);
  String date(DateTime d) => '${month(d)} ${d.day}, ${d.year}';

  return (range) {
    final start = range.start, end = range.end;
    if (isSameCivilDate(start, end)) return date(start);
    if (start.year != end.year) return '${date(start)} – ${date(end)}';
    final tail = start.month == end.month
        ? '${end.day}'
        : '${month(end)} ${end.day}';

    return '${month(start)} ${start.day} – $tail, ${end.year}';
  };
}

/// The trigger: a raised 40px pill-cornered field (18px corner) with the
/// resting shadow, a 1px gray 7 frame, a 16px calendar icon and chevron 10px
/// from 13px medium tabular text, 12px in at the end and 14px at the start.
/// The width follows the text, with no floor.
ButtonStyler _trigger(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);

  return ButtonStyler()
      .minHeight(FortalTokens.controlHeight2())
      // The frame takes 1px of each inset.
      .padding(.only(left: 13, right: 11))
      .spacing(10)
      .borderRadius(.all(_triggerCorner()))
      .color(FortalTokens.colorPanelSolid())
      .border(.all(.color(_frame()).width(FortalTokens.borderWidth1())))
      .decoration(
        BoxDecorationMix.create(boxShadow: FortalTokens.shadow1.mix()),
      )
      .label(
        TextStyler()
            .style(FortalTokens.text2.mix())
            .fontWeight(FortalTokens.fontWeightMedium())
            .fontFeatures(const [FontFeature.tabularFigures()])
            .color(FortalTokens.gray12()),
      )
      .icon(.size(scaler.scale(16)).color(FortalTokens.gray11()))
      .onHovered(_triggerHover)
      .onPressed(_triggerHover)
      .onFocusVisible(.containerEffects(fortalFocusOutline()))
      // Directional navigation still focuses a disabled trigger, which must
      // not ring.
      .onDisabled(
        ButtonStyler()
            .wrap(.opacity(0.5))
            .containerEffects(.outline(.style(.none))),
      )
      .animate(
        AnimationConfig.curve(
          duration: FortalMotion.fast,
          curve: FortalMotion.easeStandard,
        ),
      );
}

final _triggerHover = ButtonStyler()
    .color(_hoverFill())
    .border(.all(.color(_hoverFrame()).width(FortalTokens.borderWidth1())));

/// Gray 7 and 8 frames sit under 1.5:1 on the field.
final _frame = fortalContrastLift(
  FortalTokens.gray7,
  FortalTokens.controlBorder,
);
final _hoverFrame = fortalContrastLift(
  FortalTokens.gray8,
  FortalTokens.controlBorder,
);

/// The foreground mixed 3% into the raised surface.
final _hoverFill = ContextToken<Color>(
  (context) => Color.alphaBlend(
    FortalTokens.gray12.resolve(context).withValues(alpha: 0.03),
    FortalTokens.colorPanelSolid.resolve(context),
  ),
);

final _triggerCorner = ContextToken<Radius>(
  (context) => Radius.circular(18 * FortalTheme.of(context).scaling.factor),
);

final _panelCorner = ContextToken<Radius>(
  (context) => Radius.circular(26 * FortalTheme.of(context).scaling.factor),
);
