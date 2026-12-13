import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';
import 'select.dart';
import 'typography.dart';

/// How a [FortalTimePicker] writes times.
enum FortalTimeFormat {
  /// `9:00 AM`, `12:30 PM`. The default.
  twelveHour,

  /// `09:00`, `12:30`.
  twentyFourHour,
}

/// A time of day to the minute.
@immutable
class FortalTime {
  const FortalTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24, 'hour is 0 to 23'),
      assert(minute >= 0 && minute < 60, 'minute is 0 to 59');

  /// 0 to 23.
  final int hour;

  /// 0 to 59.
  final int minute;

  /// This time in [format].
  String format(FortalTimeFormat format) {
    final mm = minute.toString().padLeft(2, '0');
    return switch (format) {
      .twentyFourHour => '${hour.toString().padLeft(2, '0')}:$mm',
      .twelveHour =>
        '${hour % 12 == 0 ? 12 : hour % 12}:$mm ${hour < 12 ? 'AM' : 'PM'}',
    };
  }

  @override
  bool operator ==(Object other) =>
      other is FortalTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => format(.twentyFourHour);
}

const _clock = 16.0;
const _clockGap = 9.0;
const _inset = 12.0;
const _menuGap = 6.0;
const _menuMaxHeight = 250.0;
const _menuPadding = 5.0;
const _optionRadius = 15.0;
const _dot = 6.0;
const _descriptionLift = 1.0;

bool _themeHighContrast(BuildContext context) =>
    FortalTheme.maybeOf(context)?.highContrast ?? false;

/// Gray 10, or gray 11 (4.5:1) under the theme's high contrast.
SelectTriggerStyler _frame(Color stroke) => SelectTriggerStyler()
    .containerEffects(.behindContent(fortalInsetSurface(strokes: [stroke])));

final _muted = ContextToken<Color>(
  (context) =>
      (_themeHighContrast(context) ? FortalTokens.gray11 : FortalTokens.gray10)
          .resolve(context),
);

/// The Fortal time picker recipe: the Fortal select's surface trigger and
/// panel, reshaped for a list of times.
///
/// The trigger fills its width, is 40px tall with a 12px inset and a 9px gap
/// after the clock, and sets 13px text in tabular figures. The menu opens
/// 6px under the trigger at its width, at most 250px tall, with 5px padding,
/// a 20px radius, a 1px gray-7 border, the raised surface and the floating
/// shadow. Options are 36px rows with a 12px inset and a 15px radius in
/// tabular figures; the chosen one ends in a 6px gray-12 dot, and the
/// highlight changes over 80ms.
///
/// [highContrast], or the theme's switch, applies the select's high contrast
/// look and lifts the dot to step 1 on a highlighted row.
SelectStyler fortalTimePickerStyle({
  bool highContrast = false,
  SelectStyler style = const SelectStyler.create(),
}) {
  final tabular = TextStyler().fontFeatures(const [
    FontFeature.tabularFigures(),
  ]);
  final highlightedDot = SelectMenuItemStyler().indicator(
    BoxStyler().color(FortalTokens.accent1()),
  );

  final rest = highContrast
      ? FortalTokens.controlBorder()
      : FortalTokens.gray7();

  return fortalSelectStyle(highContrast: highContrast)
      .trigger(
        SelectTriggerStyler()
            // Drops the select's intrinsic width so the trigger fills the
            // field; the touch target comes back after the reset.
            .wrap(.reset())
            .wrap(fortalTouchTarget())
            .mainAxisSize(.max)
            .spacing(_clockGap)
            .padding(.horizontal(_inset + 1))
            .label(tabular)
            .icon(.size(_clock))
            // Keyboard focus adds the ring alone: the frame keeps its rest
            // stroke, and the pointer still strengthens it.
            .onFocusVisible(_frame(rest))
            .onHovered(_frame(FortalTokens.gray8())),
      )
      .content(
        SelectContentStyler()
            .maxWidth(remixAnchorWidth())
            .maxHeight(_menuMaxHeight)
            .margin(.vertical(_menuGap))
            .padding(.all(_menuPadding))
            .borderRadius(.all(FortalTokens.radius6())),
      )
      .item(
        SelectMenuItemStyler()
            .padding(.only(left: _inset, right: _inset))
            .borderRadius(.all(const Radius.circular(_optionRadius)))
            .text(tabular)
            .indicator(
              BoxStyler()
                  .constraints(
                    BoxConstraintsMix(
                      minWidth: _dot,
                      maxWidth: _dot,
                      minHeight: _dot,
                      maxHeight: _dot,
                    ),
                  )
                  .borderRadius(.circular(_dot / 2))
                  .color(FortalTokens.gray12()),
            )
            .icon(IconStyler(size: 0))
            .onHovered(highContrast ? highlightedDot : SelectMenuItemStyler())
            .onFocused(highContrast ? highlightedDot : SelectMenuItemStyler())
            .animate(
              AnimationConfig.curve(
                duration: const Duration(milliseconds: 80),
                curve: FortalMotion.easeStandard,
              ),
            ),
      )
      .merge(style);
}

/// A labelled field that picks a time of day from a list, every
/// [minuteStep] minutes from midnight.
///
/// A facade over [RemixSelect]: the listbox, keyboard, selection, focus and
/// semantics are the select's, and [value] is the caller's. The field is a
/// 13px medium [label], the trigger with a clock and the time or
/// [placeholder], and an optional 12px [description], 8px apart. It fills
/// the width it is given.
class FortalTimePicker extends StatelessWidget {
  const FortalTimePicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.placeholder = 'Select a time',
    this.minuteStep = 15,
    this.format = .twelveHour,
    this.enabled = true,
    this.highContrast = false,
    this.focusNode,
    this.style = const SelectStyler.create(),
  }) : assert(
         minuteStep == 1 ||
             minuteStep == 5 ||
             minuteStep == 10 ||
             minuteStep == 15 ||
             minuteStep == 30,
         'minuteStep is 1, 5, 10, 15 or 30',
       );

  /// The field's visible label and the trigger's accessible name.
  final String label;

  /// The chosen time, or null to show [placeholder]. A time between two
  /// [minuteStep] options stays selected until the caller replaces it.
  final FortalTime? value;

  /// Called with the time the user picks. Null disables the field.
  final ValueChanged<FortalTime>? onChanged;

  /// Help text under the trigger.
  final String? description;

  /// The trigger's text while [value] is null.
  final String placeholder;

  /// Minutes between options: 1, 5, 10, 15 or 30.
  final int minuteStep;

  /// How the trigger and the options write times.
  final FortalTimeFormat format;

  /// Whether the field can open.
  final bool enabled;

  /// Forces the high contrast look; the theme's switch also turns it on.
  final bool highContrast;

  /// The trigger's focus node, owned by the caller.
  final FocusNode? focusNode;

  /// Merged over [fortalTimePickerStyle].
  final SelectStyler style;

  List<RemixSelectItem<FortalTime>> _items() {
    // The loop must advance even when constructor assertions are off.
    if (minuteStep <= 0) {
      throw ArgumentError.value(minuteStep, 'minuteStep', 'Must be positive');
    }
    RemixSelectItem<FortalTime> item(FortalTime time) =>
        RemixSelectItem(value: time, label: time.format(format));

    final items = [
      for (var at = 0; at < Duration.minutesPerDay; at += minuteStep)
        item(FortalTime(at ~/ 60, at % 60)),
    ];
    // Keep the selected row in time order so the arrow keys still move
    // to the adjacent options after an interval change.
    if (value case final time?) {
      final at = time.hour * 60 + time.minute;
      if (at % minuteStep != 0) items.insert(at ~/ minuteStep + 1, item(time));
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final active = enabled && onChanged != null;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      spacing: FortalTokens.space2.resolve(context),
      children: [
        // The trigger carries the label as its name.
        ExcludeSemantics(
          child: StyledText(
            label,
            style: fortalOwnTextStyle(
              TextStyler(style: FortalTokens.text2.mix())
                  .fontWeight(FortalTokens.fontWeightMedium())
                  .color(FortalTokens.gray12()),
            ),
          ),
        ),
        Stack(
          fit: .passthrough,
          children: [
            RemixSelect<FortalTime>(
              trigger: RemixSelectTrigger(
                placeholder: placeholder,
                // Holds the clock's place; the clock is painted over it.
                icon: const IconData(0x20),
              ),
              items: _items(),
              selectedValue: value,
              onChanged: onChanged == null
                  ? null
                  : (time) {
                      if (time != null) onChanged(time);
                    },
              enabled: active,
              semanticLabel: label,
              focusNode: focusNode,
              style: fortalTimePickerStyle(
                highContrast: highContrast || _themeHighContrast(context),
                style: style,
              ),
            ),
            PositionedDirectional(
              start: _inset + 1,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Center(
                    child: Opacity(
                      opacity: active ? 1 : .5,
                      child: CustomPaint(
                        size: const Size.square(_clock),
                        painter: _ClockPainter(_muted.resolve(context)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (description case final description?)
          // A 12px line sets its glyphs 1px low in its box, which would
          // leave the description a pixel further from the field than the
          // label is. The box keeps its place so the height stays put.
          Transform.translate(
            offset: const Offset(0, -_descriptionLift),
            child: StyledText(
              description,
              style: fortalOwnTextStyle(
                TextStyler(style: FortalTokens.text1.mix()).color(_muted()),
              ),
            ),
          ),
      ],
    );
  }
}

/// A clock face with the hands at three o'clock, drawn on a 24-unit grid
/// with a 2-unit stroke and round ends.
class _ClockPainter extends CustomPainter {
  const _ClockPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawCircle(Offset(12 * unit, 12 * unit), 10 * unit, paint)
      ..drawPath(
        Path()
          ..moveTo(12 * unit, 6 * unit)
          ..lineTo(12 * unit, 12 * unit)
          ..lineTo(16.5 * unit, 12 * unit),
        paint,
      );
  }

  @override
  bool shouldRepaint(_ClockPainter oldDelegate) => color != oldDelegate.color;
}
