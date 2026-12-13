import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

part 'bottom_sheet.g.dart';

// The grabber bar sits centred in a 20px-tall target, 8px below the sheet's
// top edge and 4px above the title row.
const _handleWidth = 36.0;
const _handleHeight = 5.0;
const _handleTop = 8 + (20 - _handleHeight) / 2;
const _handleBottom = (20 - _handleHeight) / 2 + 4;
const _sheetMaxWidth = 576.0;
const _closeSize = 32.0;
// The close button is centred on the title's first line (17px at 1.4) and
// sits 6px into the header's end padding.
const _closeLift = (17 * 1.4 - _closeSize) / 2;
const _closeOutset = 6.0;
const _restingHeight = .45;
const _tallestHeight = .92;
// The page dims less while the sheet rests low.
const _restingDim = .78;

final _sheetSpring = FortalSpringCurve(FortalMotion.springSmooth);

/// Side padding of the header and body: 18px, or 16px on screens 640px wide
/// or narrower.
final _inline = ContextToken<double>(
  (context) => MediaQuery.sizeOf(context).width <= 640 ? 16 : 18,
);

final _inlineBesideClose = ContextToken<double>(
  (context) => _inline.resolve(context) - _closeOutset,
);

bool _themeHighContrast(BuildContext context) =>
    FortalTheme.maybeOf(context)?.highContrast ?? false;

final _frame = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

final _handle = ContextToken<Color>(
  (context) => _themeHighContrast(context)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray8.resolve(context),
);

final _clearFrame = ContextToken<Color>(
  (context) => _frame.resolve(context).withValues(alpha: 0),
);

/// The page dims under the sheet: `#0d0d0d` at 34% in light mode and black
/// at 52% in dark mode, at [_restingDim] of that while the sheet rests.
final _scrim = ContextToken<Color>(
  (context) => FortalTheme.of(context).isDark
      ? const Color(0xFF000000).withValues(alpha: .52 * _restingDim)
      : const Color(0xFF0D0D0D).withValues(alpha: .34 * _restingDim),
);

/// The Fortal bottom sheet recipe: a solid panel up to 576px wide on the
/// bottom edge, with a 24px top radius, a 1px `gray7` frame open at the
/// bottom, and the floating shadow.
///
/// A 36 by 5px `gray8` grabber bar sits above a header with a 17px medium
/// title, a 13px `gray11` description and a quiet 32px close button. The
/// body scrolls below the header with 13px text; a `gray7` line fades in
/// under the header once it does. The sheet rests at 45% of the screen
/// height and grows with its content to 92%.
///
/// [highContrast], or the theme's switch, moves the frame, the grabber bar
/// and the header line to `gray10`.
@MixWidget(target: RemixBottomSheet.new)
BottomSheetStyler fortalBottomSheetStyle({
  bool highContrast = false,
  BottomSheetStyler style = const BottomSheetStyler.create(),
}) {
  final frame = highContrast ? FortalTokens.gray10() : _frame();
  final edge = BorderSideMix(color: frame, width: FortalTokens.borderWidth1());

  return BottomSheetStyler()
      .maxWidth(_sheetMaxWidth)
      .minHeightFactor(_restingHeight)
      .maxHeightFactor(_tallestHeight)
      .color(FortalTokens.colorPanelSolid())
      .border(BorderMix(top: edge, left: edge, right: edge))
      .borderRadius(.top(FortalTokens.radius7()))
      .decoration(
        BoxDecorationMix.create(boxShadow: FortalTokens.shadow5.mix()),
      )
      .clipBehavior(.antiAlias)
      .handle(
        BoxStyler()
            .size(_handleWidth, _handleHeight)
            .margin(.only(top: _handleTop, bottom: _handleBottom))
            .borderRadius(.circular(_handleHeight / 2))
            .color(highContrast ? FortalTokens.gray10() : _handle()),
      )
      .header(
        FlexBoxStyler()
            .crossAxisAlignment(.start)
            .spacing(FortalTokens.space4())
            .wrap(
              .padding(
                EdgeInsetsDirectionalMix(
                  start: _inline(),
                  end: _inlineBesideClose(),
                  bottom: FortalTokens.space4(),
                ),
              ),
            ),
      )
      .title(
        TextStyler(style: FortalTokens.text4.mix())
            .fontWeight(FortalTokens.fontWeightMedium())
            .color(FortalTokens.gray12()),
      )
      .description(
        TextStyler(
          style: FortalTokens.text2.mix(),
        ).color(FortalTokens.gray11()).wrap(.padding(EdgeInsetsMix(top: 2))),
      )
      .divider(BoxStyler().height(1).color(_clearFrame()))
      .onScrolledUnder(BottomSheetStyler().divider(BoxStyler().color(frame)))
      .body(
        BoxStyler()
            .wrap(
              WidgetModifierConfig.defaultTextStyle(
                style: FortalTokens.text2.mix(),
              ).defaultTextStyle(
                style: TextStyleMix().color(FortalTokens.gray12()),
              ),
            )
            .wrap(
              .padding(
                EdgeInsetsMix(
                  left: _inline(),
                  top: FortalTokens.space1(),
                  right: _inline(),
                  bottom: FortalTokens.space6(),
                ),
              ),
            ),
      )
      .closeButton(_closeButton())
      .animate(
        const CurveAnimationConfig(
          duration: FortalMotion.fast,
          curve: FortalMotion.easeStandard,
        ),
      )
      .merge(style);
}

IconButtonStyler _closeButton() => IconButtonStyler()
    .size(_closeSize, _closeSize)
    .alignment(.center)
    .borderRadius(.circular(_closeSize / 2))
    .color(const Color(0x00000000))
    .icon(IconStyler().size(16).color(FortalTokens.gray10()))
    .wrap(.transform(transform: Matrix4.translationValues(0, _closeLift, 0)))
    .onHovered(IconButtonStyler().icon(.color(FortalTokens.gray12())))
    .onPressed(
      IconButtonStyler()
          .color(FortalTokens.gray3())
          .icon(.color(FortalTokens.gray12()))
          .scale(.96),
    )
    .onFocusVisible(.containerEffects(fortalFocusOutline()))
    .animate(
      const CurveAnimationConfig(
        duration: FortalMotion.fast,
        curve: FortalMotion.easeStandard,
      ),
    );

/// Shows a [FortalBottomSheet] (or any sheet [builder] returns) on the
/// bottom edge.
///
/// The sheet rises on Fortal's smooth spring while the page dims with it,
/// and leaves on the same spring. Escape and a tap on the dimmed page close
/// it while [barrierDismissible], which needs a localized [barrierLabel].
/// Under reduced motion it appears and leaves at once.
Future<T?> showFortalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) => showRemixBottomSheet<T>(
  context: context,
  builder: builder,
  barrierColor: const Color(0x00000000),
  barrierDismissible: barrierDismissible,
  barrierLabel: barrierLabel,
  useRootNavigator: useRootNavigator,
  routeSettings: routeSettings,
  transitionDuration: _sheetSpring.duration,
  curve: _sheetSpring,
  transitionBuilder: fortalRouteTransition(
    context,
    useRootNavigator: useRootNavigator,
    transition: _scrimTransition,
  ),
);

// The dim follows the sheet's position, so it rides the same spring.
Widget _scrimTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) => Stack(
  fit: .expand,
  children: [
    // Taps fall through to the route's barrier, which dismisses.
    IgnorePointer(child: _SheetScrim(animation)),
    child,
  ],
);

class _SheetScrim extends StatefulWidget {
  const _SheetScrim(this.animation);

  final Animation<double> animation;

  @override
  State<_SheetScrim> createState() => _SheetScrimState();
}

class _SheetScrimState extends State<_SheetScrim> {
  late final _shown = CurvedAnimation(
    parent: widget.animation,
    curve: _sheetSpring,
    reverseCurve: FlippedCurve(_sheetSpring),
  );

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scrim = _scrim.resolve(context);

    return AnimatedBuilder(
      animation: _shown,
      builder: (context, _) =>
          ColoredBox(color: scrim.withValues(alpha: scrim.a * _shown.value)),
    );
  }
}
