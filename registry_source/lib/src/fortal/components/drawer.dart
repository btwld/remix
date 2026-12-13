import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'dialog.dart';

/// The screen edge a [FortalDrawer] is anchored to. Sides are physical: a
/// right drawer stays on the right in right-to-left layouts.
enum FortalDrawerSide {
  /// The right edge, full height. The default.
  right(Alignment.centerRight, Offset(1, 0)),

  /// The left edge, full height.
  left(Alignment.centerLeft, Offset(-1, 0)),

  /// The top edge, full width.
  top(Alignment.topCenter, Offset(0, -1)),

  /// The bottom edge, full width, with a grab bar drawn at its top.
  bottom(Alignment.bottomCenter, Offset(0, 1));

  const FortalDrawerSide(this.alignment, this.away);

  /// Where the panel sits on the screen.
  final Alignment alignment;

  /// The panel's closed position, as a fraction of its own size.
  final Offset away;

  bool get _vertical => this == .top || this == .bottom;

  // The free edge stops at the safe area. At the other three edges the
  // panel reaches the screen and only its contents are inset.
  EdgeInsets _oppositePadding(EdgeInsets safe) => switch (this) {
    .right => EdgeInsets.only(left: safe.left),
    .left => EdgeInsets.only(right: safe.right),
    .top => EdgeInsets.only(bottom: safe.bottom),
    .bottom => EdgeInsets.only(top: safe.top),
  };
}

const _sideWidth = 480.0;
const _maxHeight = 512.0;
const _descriptionWidth = 512.0;
const _narrowWidth = 640.0;
const _radius = Radius.circular(22);
const _narrowRadius = Radius.circular(18);
const _scrimAlpha = .38;
const _scrimBlur = 4.0;
const _grabWidth = 36.0;
const _grabHeight = 4.0;
const _grabTop = 9.0;
const _grabOpacity = .75;
// The closing panel holds full opacity for this share of its exit, so its
// shadow leaves with it.
const _exitHold = .65;

final _panelSpring = FortalSpringCurve.smooth;

bool _highContrast(BuildContext context) =>
    FortalTheme.maybeOf(context)?.highContrast ?? false;

/// Gray 7, or gray 10 (3:1 on the panel) under the theme's high contrast.
final _frame = ContextToken<Color>(
  (context) =>
      (_highContrast(context) ? FortalTokens.gray10 : FortalTokens.gray7)
          .resolve(context),
);

/// The Fortal drawer recipe: the Fortal dialog's header, title, description
/// and close button on a panel anchored to one screen edge.
///
/// A side panel is `min(480px, screen width - 16px)` wide and full height; a
/// top or bottom panel is full width and at most `min(512px, screen height)`
/// tall. The panel has a 22px radius on its inner corners, a 1px `gray7`
/// border on every side but the screen edge, the raised surface and the
/// floating shadow. The header and the scrolling body pad 20px, and the body
/// text is 13px `gray12`. On screens 640px wide or narrower a side panel
/// leaves 12px of the screen, the radius is 18px and the padding 18px.
///
/// Under the theme's high contrast the border and the header divider are
/// `gray10`.
DialogStyler fortalDrawerStyle({
  FortalDrawerSide side = .right,
  DialogStyler style = const DialogStyler.create(),
}) {
  final edge = BorderSideMix(
    color: _frame(),
    width: FortalTokens.borderWidth1(),
  );
  final open = BorderSideMix.none;

  return fortalDialogStyle()
      .wrap(.reset())
      .border(
        BorderMix(
          top: side == .bottom || !side._vertical ? edge : open,
          bottom: side == .top || !side._vertical ? edge : open,
          left: side == .right ? edge : open,
          right: side == .left ? edge : open,
        ),
      )
      .description(
        TextStyler().wrap(.box(BoxStyler().maxWidth(_descriptionWidth))),
      )
      // The caller's style merges again after the geometry so it still wins.
      .onBuilder((context) => _panelGeometry(context, side).merge(style))
      .merge(style);
}

/// The sizes, corners and padding that follow the screen size. A builder
/// variant, so it lands after the dialog's own header layout.
DialogStyler _panelGeometry(BuildContext context, FortalDrawerSide side) {
  final screen = MediaQuery.sizeOf(context);
  final safe = MediaQuery.paddingOf(context);
  final narrow = screen.width <= _narrowWidth;
  final inset = (narrow ? FortalTokens.space18 : FortalTokens.space20).resolve(
    context,
  );
  final radius = narrow ? _narrowRadius : _radius;
  final style = DialogStyler()
      .padding(EdgeInsetsMix.value(safe - side._oppositePadding(safe)))
      .header(FlexBoxStyler().padding(.all(inset)))
      .body(
        BoxStyler()
            .padding(.all(inset))
            .wrap(
              WidgetModifierConfig.defaultTextStyle(
                style: FortalTokens.text2.mix(),
              ).defaultTextStyle(
                style: TextStyleMix().color(FortalTokens.gray12()),
              ),
            ),
      );

  if (side._vertical) {
    return style
        .width(screen.width)
        .maxHeight(math.min(_maxHeight, screen.height))
        .borderRadius(_innerCorners(side, radius));
  }

  final gap = (narrow ? FortalTokens.space3 : FortalTokens.space4).resolve(
    context,
  );
  final width = screen.width - gap;
  return style
      .width(narrow ? width : math.min(_sideWidth, width))
      .height(screen.height)
      .borderRadius(_innerCorners(side, radius));
}

/// Rounds the two corners away from the screen edge. Every corner is set, so
/// none of the dialog's corners survive the merge.
BorderRadiusMix _innerCorners(FortalDrawerSide side, Radius r) =>
    switch (side) {
      .right => BorderRadiusMix(
        topLeft: r,
        bottomLeft: r,
        topRight: .zero,
        bottomRight: .zero,
      ),
      .left => BorderRadiusMix(
        topRight: r,
        bottomRight: r,
        topLeft: .zero,
        bottomLeft: .zero,
      ),
      .top => BorderRadiusMix(
        bottomLeft: r,
        bottomRight: r,
        topLeft: .zero,
        topRight: .zero,
      ),
      .bottom => BorderRadiusMix(
        topLeft: r,
        topRight: r,
        bottomLeft: .zero,
        bottomRight: .zero,
      ),
    };

/// A modal panel that slides in from one screen edge, with a title, an
/// optional description, a close button and a scrolling body.
///
/// Open it with [showFortalDrawer]. The panel springs in from [side] on the
/// smooth spring at full opacity, and returns to it in 200ms, fading over
/// the last 35% of that. Under reduced motion it only fades, over 100ms.
///
/// A visual composition of [RemixDialog]: the close button, focus, dismissal
/// and semantics stay Remix's.
class FortalDrawer extends StatelessWidget {
  const FortalDrawer({
    super.key,
    required this.title,
    required this.onClose,
    required this.closeLabel,
    this.description,
    this.child,
    this.side = .right,
    this.semanticLabel,
    this.style = const DialogStyler.create(),
  });

  /// The heading in the header row.
  final String title;

  /// Called by the close button, typically `Navigator.pop(context)`.
  final VoidCallback onClose;

  /// The close button's localized accessible name.
  final String closeLabel;

  /// Secondary text under [title].
  final String? description;

  /// The body, which scrolls under the header.
  final Widget? child;

  /// The screen edge the panel is anchored to.
  final FortalDrawerSide side;

  /// Replaces [title] as the drawer's accessible name.
  final String? semanticLabel;

  /// Merged over [fortalDrawerStyle].
  final DialogStyler style;

  @override
  Widget build(BuildContext context) {
    Widget panel = RemixDialog(
      title: title,
      description: description,
      onClose: onClose,
      closeLabel: closeLabel,
      semanticLabel: semanticLabel,
      scrollable: true,
      style: fortalDrawerStyle(side: side, style: style),
      child: child,
    );
    if (side == .bottom) {
      panel = Stack(
        children: [
          panel,
          const Positioned(
            // Below the panel's 1px top border.
            top: _grabTop + 1,
            left: 0,
            right: 0,
            child: _GrabBar(),
          ),
        ],
      );
    }

    return Padding(
      padding:
          MediaQuery.viewInsetsOf(context) +
          side._oppositePadding(MediaQuery.paddingOf(context)),
      child: Align(
        alignment: side.alignment,
        child: _EdgeMotion(away: side.away, child: panel),
      ),
    );
  }
}

/// Decoration only: the drawer has no drag.
class _GrabBar extends StatelessWidget {
  const _GrabBar();

  @override
  Widget build(BuildContext context) {
    final highContrast = _highContrast(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: .topCenter,
          child: Opacity(
            opacity: highContrast ? 1 : _grabOpacity,
            child: SizedBox(
              width: _grabWidth,
              height: _grabHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color:
                      (highContrast ? FortalTokens.gray10 : FortalTokens.gray8)
                          .resolve(context),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(_grabHeight / 2),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Slides the panel along [away] with its route's animation.
class _EdgeMotion extends StatelessWidget {
  const _EdgeMotion({required this.away, required this.child});

  final Offset away;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null) return child;

    return RemixReducedMotionBuilder(
      builder: (context, reduceMotion) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final t = animation.value;
          var travel = 0.0;
          var opacity = 1.0;
          if (reduceMotion) {
            opacity = t;
          } else if (animation.status == .reverse) {
            final elapsed = 1 - t;
            travel = FortalMotion.easeStandard.transform(elapsed);
            opacity = elapsed <= _exitHold
                ? 1
                : (1 - elapsed) / (1 - _exitHold);
          } else {
            travel = 1 - _panelSpring.transform(t);
          }

          return FractionalTranslation(
            translation: away * travel,
            child: Opacity(
              opacity: opacity,
              alwaysIncludeSemantics: true,
              child: child,
            ),
          );
        },
      ),
    );
  }
}

/// Shows [builder], normally a [FortalDrawer], as a modal drawer over a
/// blurred scrim.
///
/// The scrim (the theme overlay at 38%, 4px blur) fades in over 200ms and
/// out over 150ms; the drawer moves itself. The route lasts as long as the
/// drawer's spring when opening and 200ms when closing, or 100ms both ways
/// under reduced motion. Escape and a tap on the scrim close it while
/// [barrierDismissible], which needs a localized [barrierLabel].
///
/// A visual wrapper over [showRemixDialog]: dismissal, focus and semantics
/// stay Remix's.
Future<T?> showFortalDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) => showRemixDialog<T>(
  context: context,
  builder: builder,
  barrierColor: const Color(0x00000000),
  barrierDismissible: barrierDismissible,
  barrierLabel: barrierLabel,
  useRootNavigator: useRootNavigator,
  routeSettings: routeSettings,
  transitionDuration: _panelSpring.duration,
  reverseTransitionDuration: FortalMotion.standard,
  reducedMotionDuration: FortalMotion.instant,
  transitionBuilder: fortalRouteTransition(
    context,
    useRootNavigator: useRootNavigator,
    transition: _scrimTransition,
  ),
);

Widget _scrimTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  double progress(double t, Duration route, Duration over, Curve curve) =>
      curve.transform(
        (t * route.inMicroseconds / over.inMicroseconds).clamp(0.0, 1.0),
      );

  return Stack(
    fit: .expand,
    children: [
      // Taps fall through to the route's barrier, which dismisses.
      IgnorePointer(
        child: RemixReducedMotionBuilder(
          builder: (context, reduceMotion) => AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final t = animation.value;
              final double shown;
              if (reduceMotion) {
                shown = t;
              } else if (animation.status == .reverse) {
                shown =
                    1 -
                    progress(
                      1 - t,
                      FortalMotion.standard,
                      FortalMotion.fast,
                      FortalMotion.easeStandard,
                    );
              } else {
                shown = progress(
                  t,
                  _panelSpring.duration,
                  FortalMotion.standard,
                  FortalMotion.easeEnter,
                );
              }
              final scrim = FortalTokens.colorOverlay.resolve(context);

              return BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: _scrimBlur * shown,
                  sigmaY: _scrimBlur * shown,
                ),
                child: ColoredBox(
                  color: scrim.withValues(alpha: _scrimAlpha * shown),
                ),
              );
            },
          ),
        ),
      ),
      child,
    ],
  );
}
