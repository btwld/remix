import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

part 'divider.g.dart';

/// The lengths a divider comes in. Pixel values are at 100% theme scaling.
enum UiDividerSize {
  /// 16px long.
  size1,

  /// 32px long.
  size2,

  /// 64px long.
  size3,

  /// As long as the space it sits in.
  size4,
}

/// The Fortal Divider recipe: a 1px gray line, horizontal or vertical.
@MixWidget(target: RemixDivider.new)
DividerStyler uiDividerStyle({
  UiDividerSize size = .size1,
  Axis orientation = Axis.horizontal,
  DividerStyler style = const DividerStyler.create(),
}) =>
    DividerStyler().color(_rule()).merge(_line(size, orientation)).merge(style);

/// A line [orientation] wide or tall by one border width, and as long as
/// [size].
DividerStyler _line(UiDividerSize size, Axis orientation) {
  final length = switch (size) {
    .size1 => UiTokens.space4(),
    .size2 => UiTokens.space6(),
    .size3 => UiTokens.space9(),
    .size4 => null,
  };

  if (orientation == Axis.horizontal) {
    final line = DividerStyler().height(UiTokens.borderWidth1());

    return length == null
        ? line.wrap(
            WidgetModifierConfig.fractionallySizedBox(widthFactor: 1).align(),
          )
        : line.width(length);
  }

  final line = DividerStyler().width(UiTokens.borderWidth1());

  return length == null
      ? line.wrap(
          WidgetModifierConfig.fractionallySizedBox(heightFactor: 1).align(),
        )
      : line.height(length);
}

/// The page hairline, gray 7, or gray 10 under the theme's high contrast.
final _rule = ContextToken<Color>(
  (context) => UiTheme.of(context).highContrast
      ? UiTokens.gray10.resolve(context)
      : UiTokens.gray7.resolve(context),
);
