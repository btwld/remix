import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:mix_annotations/mix_annotations.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

part 'dialog.g.dart';

/// The sizes a dialog comes in, from the padding of its header and body.
/// Pixel values are at 100% theme scaling.
enum FortalDialogSize {
  /// 12px padding.
  size1,

  /// 16px padding.
  size2,

  /// 20px padding. The default.
  size3,

  /// 24px padding.
  size4,
}

/// Padding that keeps the dialog 12px off the screen edges, or the safe area
/// when that is larger.
final _dialogViewportInsets = ContextToken<EdgeInsetsGeometry>((context) {
  final safeArea = MediaQuery.paddingOf(context);
  final gap = FortalTokens.space3.resolve(context);

  return EdgeInsets.fromLTRB(
    math.max(safeArea.left, gap),
    math.max(safeArea.top, gap),
    math.max(safeArea.right, gap),
    math.max(safeArea.bottom, gap),
  );
});

/// The Fortal Dialog recipe: a floating 440px panel. The title, description
/// and close button, when there is one, form a header row over a divider;
/// the body and actions come below it. A scrollable dialog without a close
/// button stacks them in one padded column instead.
///
/// The generated [FortalDialog] defaults to [FortalDialogSize.size3] and
/// [Alignment.center], keeps 12px from the viewport edges, and is modal. Open
/// it with [showFortalDialog] for the blurred scrim and the panel's spring.
@MixWidget(target: RemixDialog.new)
DialogStyler fortalDialogStyle({
  FortalDialogSize size = .size3,
  AlignmentGeometry align = Alignment.center,
  DialogStyler style = const DialogStyler.create(),
}) {
  final padding = switch (size) {
    .size1 => FortalTokens.space3(),
    .size2 => FortalTokens.space4(),
    .size3 => FortalTokens.space20(),
    .size4 => FortalTokens.space5(),
  };

  return DialogStyler()
      .wrap(
        .modifier(
          PaddingModifierMix.create(padding: Prop.token(_dialogViewportInsets)),
        ).align(alignment: align).orderOfModifiers([
          PaddingModifier,
          AlignModifier,
        ]),
      )
      .title(
        .style(FortalTokens.text4.mix())
            .fontWeight(FortalTokens.fontWeightMedium())
            .color(FortalTokens.gray12())
            .wrap(_headingWidth),
      )
      .description(
        TextStyler(style: FortalTokens.text2.mix())
            .color(FortalTokens.gray11())
            .wrap(
              .padding(EdgeInsetsMix.fromLTRB(0, FortalTokens.space2(), 0, 0)),
            )
            .wrap(_headingWidth),
      )
      .actions(
        FlexBoxStyler()
            .mainAxisAlignment(.end)
            .spacing(FortalTokens.space3())
            .margin(.top(padding)),
      )
      .padding(.all(padding))
      .onBuilder(
        (context) => _divided(context)
            ? _withHeader(padding)
            : const DialogStyler.create(),
      )
      .closeButton(_closeButton())
      .width(FortalTokens.dialogMaxWidth())
      .borderRadius(.all(FortalTokens.radius7()))
      .border(.all(.color(fortalHairline()).width(FortalTokens.borderWidth1())))
      .color(FortalTokens.colorPanelSolid())
      .decoration(
        BoxDecorationMix.create(boxShadow: FortalTokens.shadow5.mix()),
      )
      .merge(style);
}

/// Whether the dialog being styled draws the divided header.
///
/// Remix keeps the header outside a scrollable dialog's scroll region, so a
/// scrollable dialog without a close button keeps one padded column: its
/// description then scrolls with the body instead of overflowing under large
/// text.
bool _divided(BuildContext context) {
  final dialog = context.findAncestorWidgetOfExactType<RemixDialog>();
  return dialog == null || dialog.onClose != null || !dialog.scrollable;
}

/// The header row over a divider, then the body and actions. The container's
/// bottom padding closes whichever part comes last, so the body and actions
/// only pad their top and sides.
DialogStyler _withHeader(double padding) => DialogStyler()
    .header(
      FlexBoxStyler()
          .crossAxisAlignment(.start)
          .spacing(FortalTokens.space18())
          .padding(.all(padding))
          .border(
            .bottom(
              .color(fortalHairline()).width(FortalTokens.borderWidth1()),
            ),
          )
          .wrap(_publishHeadingWidth(padding)),
    )
    .body(BoxStyler().padding(.fromLTRB(padding, padding, padding, 0)))
    .actions(
      FlexBoxStyler()
          .margin(.top(0))
          .padding(.fromLTRB(padding, padding, padding, 0)),
    )
    .padding(.fromLTRB(0, 0, 0, padding));

/// Remix lays a heading without a close button out as the only child of the
/// header row, which gives it unbounded width. The header publishes the
/// width inside its padding so the title and description wrap there.
WidgetModifierConfig _publishHeadingWidth(double padding) =>
    WidgetModifierConfig.modifier(_PublishHeadingWidthMix(padding));

final _headingWidth = WidgetModifierConfig.modifier(
  const _BoundHeadingWidthMix(),
);

final class _HeadingWidth extends InheritedWidget {
  const _HeadingWidth({required this.width, required super.child});
  final double width;

  @override
  bool updateShouldNotify(_HeadingWidth oldWidget) => width != oldWidget.width;
}

final class _PublishHeadingWidthMix extends ModifierMix<_PublishHeadingWidth> {
  const _PublishHeadingWidthMix(this.padding);
  final double padding;

  @override
  _PublishHeadingWidth resolve(BuildContext context) =>
      _PublishHeadingWidth(MixOps.resolve(context, Prop.value(padding)) ?? 0);

  @override
  _PublishHeadingWidthMix merge(_PublishHeadingWidthMix? other) =>
      other ?? this;

  @override
  List<Object?> get props => [padding];
}

final class _PublishHeadingWidth extends WidgetModifier<_PublishHeadingWidth> {
  const _PublishHeadingWidth(this.padding);
  final double padding;

  @override
  Widget build(Widget child) => LayoutBuilder(
    builder: (context, constraints) => _HeadingWidth(
      width: math.max(0, constraints.maxWidth - 2 * padding),
      child: child,
    ),
  );

  @override
  _PublishHeadingWidth copyWith({double? padding}) =>
      _PublishHeadingWidth(padding ?? this.padding);

  @override
  _PublishHeadingWidth lerp(_PublishHeadingWidth? other, double t) =>
      _PublishHeadingWidth(
        padding + ((other?.padding ?? padding) - padding) * t,
      );

  @override
  List<Object?> get props => [padding];
}

final class _BoundHeadingWidthMix extends ModifierMix<_BoundHeadingWidth> {
  const _BoundHeadingWidthMix();

  @override
  _BoundHeadingWidth resolve(BuildContext context) =>
      const _BoundHeadingWidth();

  @override
  _BoundHeadingWidthMix merge(_BoundHeadingWidthMix? other) => other ?? this;

  @override
  List<Object?> get props => const [];
}

final class _BoundHeadingWidth extends WidgetModifier<_BoundHeadingWidth> {
  const _BoundHeadingWidth();

  @override
  Widget build(Widget child) => Builder(
    builder: (context) {
      final width = context
          .dependOnInheritedWidgetOfExactType<_HeadingWidth>()
          ?.width;
      return width == null
          ? child
          : ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: child,
            );
    },
  );

  @override
  _BoundHeadingWidth copyWith() => this;

  @override
  _BoundHeadingWidth lerp(_BoundHeadingWidth? other, double t) => this;

  @override
  List<Object?> get props => const [];
}

final _closeFill = ContextToken<Color>(
  (context) => FortalTokens.gray3.resolve(context).withValues(alpha: .5),
);

/// A 32px framed square, lifted 4px so it centers on the title's line.
IconButtonStyler _closeButton() => IconButtonStyler()
    .size(32, 32)
    .alignment(.center)
    .borderRadius(.all(FortalTokens.radius4()))
    .border(.all(.color(fortalHairline()).width(FortalTokens.borderWidth1())))
    .color(_closeFill())
    .icon(IconStyler().size(FortalTokens.space4()).color(FortalTokens.gray11()))
    .wrap(.transform(transform: Matrix4.translationValues(0, -4, 0)))
    .onHovered(
      IconButtonStyler()
          .color(FortalTokens.gray3())
          .icon(.color(FortalTokens.gray12())),
    )
    .onPressed(IconButtonStyler().scale(.96))
    .onFocusVisible(.containerEffects(fortalFocusOutline()))
    .animate(.easeOut(FortalMotion.fast));

final _panelSpring = FortalSpringCurve(FortalMotion.springSmooth);

/// Shows [builder] as a modal dialog with Fortal's motion: a blurred scrim
/// that fades in over 200ms, and a panel that fades in over 150ms while it
/// rises 8px and grows from 96% on the smooth spring. Closing takes 150ms:
/// the panel sinks 4px to 98% as both fade. Under reduced motion both only
/// fade, over 100ms.
///
/// A visual wrapper over [showRemixDialog]: dismissal, focus and semantics
/// stay Remix's.
Future<T?> showFortalDialog<T>({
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
  reverseTransitionDuration: FortalMotion.fast,
  reducedMotionDuration: FortalMotion.instant,
  transitionBuilder: fortalRouteTransition(
    context,
    useRootNavigator: useRootNavigator,
    transition: _dialogTransition,
  ),
);

/// Shows [builder] as an alert dialog with the motion of [showFortalDialog].
///
/// A visual wrapper over [showRemixAlertDialog]: the alert role, dismissal,
/// focus and semantics stay Remix's.
Future<T?> showFortalAlertDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required String semanticLabel,
  bool barrierDismissible = false,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  FocusNode? initialFocusNode,
}) => showRemixAlertDialog<T>(
  context: context,
  builder: builder,
  semanticLabel: semanticLabel,
  barrierColor: const Color(0x00000000),
  barrierDismissible: barrierDismissible,
  barrierLabel: barrierLabel,
  useRootNavigator: useRootNavigator,
  routeSettings: routeSettings,
  initialFocusNode: initialFocusNode,
  transitionDuration: _panelSpring.duration,
  reverseTransitionDuration: FortalMotion.fast,
  reducedMotionDuration: FortalMotion.instant,
  transitionBuilder: fortalRouteTransition(
    context,
    useRootNavigator: useRootNavigator,
    transition: _dialogTransition,
  ),
);

Widget _dialogTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final enterMs = _panelSpring.duration.inMicroseconds / 1000;
  double fadeIn(double t, Duration over) => FortalMotion.easeEnter.transform(
    (t * enterMs / over.inMilliseconds).clamp(0.0, 1.0),
  );

  return RemixReducedMotionBuilder(
    builder: (context, reduceMotion) => AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final leaving = animation.status == .reverse;
        final exit = FortalMotion.easeStandard.transform(1 - t);
        final double scrim;
        final double panel;
        var offset = 0.0;
        var scale = 1.0;
        if (reduceMotion) {
          scrim = t;
          panel = t;
        } else if (leaving) {
          scrim = 1 - exit;
          panel = 1 - exit;
          offset = 4 * exit;
          scale = 1 - .02 * exit;
        } else {
          final spring = _panelSpring.transform(t);
          scrim = fadeIn(t, FortalMotion.standard);
          panel = fadeIn(t, FortalMotion.fast);
          offset = 8 * (1 - spring);
          scale = .96 + .04 * spring;
        }

        return Stack(
          fit: .expand,
          children: [
            // Taps fall through to the route's barrier, which dismisses.
            IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7 * scrim, sigmaY: 7 * scrim),
                child: Opacity(
                  opacity: scrim,
                  child: ColoredBox(
                    color: FortalTokens.colorOverlay.resolve(context),
                  ),
                ),
              ),
            ),
            Opacity(
              opacity: panel,
              alwaysIncludeSemantics: true,
              child: Transform.translate(
                offset: Offset(0, offset),
                child: Transform.scale(scale: scale, child: child),
              ),
            ),
          ],
        );
      },
    ),
  );
}
