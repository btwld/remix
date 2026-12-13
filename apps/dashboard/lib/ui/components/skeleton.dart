import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';

part 'skeleton.g.dart';

/// The Fortal Skeleton recipe: a block of the border color mixed 38% into
/// the surface, with 14px corners, that dims to 52% and back every 1.8s on an
/// ease-in-out and rests after 11 cycles. When loading ends, the content
/// fades in over 200ms as it rises 4px.
@MixWidget(target: RemixSkeleton.new)
SkeletonStyler uiSkeletonStyle({
  SkeletonStyler style = const SkeletonStyler.create(),
}) {
  return SkeletonStyler()
      .container(
        BoxStyler()
            .minHeight(UiTokens.space3())
            .color(_fill())
            .borderRadius(.all(UiTokens.radius4())),
      )
      .pulseColor(_dimmed())
      .duration(_leg)
      .curve(UiMotion.easeInOut)
      .cycles(11)
      .revealDuration(UiMotion.standard)
      .revealCurve(UiMotion.easeEnter)
      .revealOffset(const Offset(0, 4))
      .merge(style);
}

/// One leg of the pulse: half of a 1.8s cycle.
const _leg = Duration(milliseconds: 900);

Color _mix(BuildContext context) => mixOklabPremultiplied(
  UiTokens.colorSurface.resolve(context),
  UiTokens.gray8.resolve(context),
  .38,
);

const _fill = ContextToken<Color>(_mix);

/// The fill at 52% opacity, which the pulse dims to.
final _dimmed = ContextToken<Color>(
  (context) => _mix(context).withValues(alpha: .52),
);
