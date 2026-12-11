import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'typography.dart';

/// The Fortal hover card recipe: a read-only panel that opens 8px under the
/// start edge of its trigger after the pointer rests there for 500ms, or at
/// once on keyboard focus, and closes 140ms after the pointer leaves both.
///
/// The panel is at most 296px wide with 16px padding, 15px text, a 20px
/// corner, a 1px border, the raised surface and the floating shadow, and
/// stays 12px inside the window. It grows from 96% and travels 4px away from
/// its trigger on the smooth spring while it fades in over 160ms, and leaves
/// in 120ms. Under reduced motion it only fades.
TooltipStyler fortalHoverCardStyle({
  TooltipStyler style = const TooltipStyler.create(),
}) {
  return TooltipStyler(
        label: .style(FortalTokens.text3.mix()),
        waitDuration: const Duration(milliseconds: 500),
        dismissDuration: const Duration(milliseconds: 140),
        skipDelayDuration: const Duration(milliseconds: 300),
        transitionBuilder: _cardMotion,
        animationStyle: AnimationStyle(
          duration: FortalSpringCurve.smooth.duration,
          curve: Curves.linear,
          reverseDuration: _fadeOut,
          reverseCurve: Curves.linear,
        ),
        positioning: const OverlayPositionConfig(
          side: .bottom,
          alignment: .start,
          sideOffset: 8,
          collisionPadding: EdgeInsets.all(12),
        ),
      )
      .maxWidth(_width)
      .borderRadius(.all(FortalTokens.radius6()))
      .padding(.all(FortalTokens.space4()))
      .label(.color(FortalTokens.gray12()))
      .color(FortalTokens.colorPanelSolid())
      .border(.all(.color(_edge()).width(FortalTokens.borderWidth1())))
      .decoration(
        BoxDecorationMix.create(boxShadow: FortalTokens.shadow5.mix()),
      )
      .merge(style);
}

/// Gray 7, or gray 10 under the theme's high contrast.
final _edge = ContextToken<Color>(
  (context) =>
      ((FortalTheme.maybeOf(context)?.highContrast ?? false)
              ? FortalTokens.gray10
              : FortalTokens.gray7)
          .resolve(context),
);

/// A read-only card that opens when the pointer rests on [child] or keyboard
/// focus lands in it, and stays open while the pointer is over the card.
///
/// [child] is visual content: the hover card adds hover, focus-visible and
/// long-press opening around it and takes nothing from it, so a link or
/// button inside keeps its own tap, focus and name. [content] is anything;
/// [FortalHoverCardProfile] lays out a person preview. The card is not
/// focusable, so put nothing in it that needs a keyboard.
///
/// ```dart
/// FortalHoverCard(
///   content: const FortalHoverCardProfile(
///     name: 'Ana Souza',
///     role: 'Product designer, Payments',
///   ),
///   child: FortalLink(label: '@ana', onPressed: openProfile),
/// )
/// ```
class FortalHoverCard extends StatelessWidget {
  const FortalHoverCard({
    super.key,
    required this.content,
    required this.child,
    this.semanticLabel,
    this.onOpenChanged,
    this.positioning = const OverlayPositionConfig(),
    this.style = const TooltipStyler.create(),
  });

  /// What the card shows.
  final Widget content;

  /// The trigger.
  final Widget child;

  /// Read with the trigger in place of the card's own text.
  final String? semanticLabel;

  final ValueChanged<bool>? onOpenChanged;

  /// Left at its default, the card opens under the trigger's start edge.
  final OverlayPositionConfig positioning;

  final TooltipStyler style;

  @override
  Widget build(BuildContext context) => RemixTooltip(
    tooltipSemantics: semanticLabel,
    onOpenChanged: onOpenChanged,
    positioning: positioning,
    style: fortalHoverCardStyle(style: style),
    // The card keeps its width however short its content is.
    tooltipChild: SizedBox(width: double.infinity, child: content),
    child: child,
  );
}

/// A number and its label in a [FortalHoverCardProfile].
@immutable
class FortalHoverCardStat {
  const FortalHoverCardStat({required this.value, required this.label});

  final String value;
  final String label;
}

/// A person preview for a [FortalHoverCard]: a 48px portrait beside a name
/// and role, a short bio, a row of numbers over a hairline, and a quiet
/// footer line. The rows settle in one after another when the card opens.
///
/// The portrait shows [image], or the initials of [name] on the muted fill.
class FortalHoverCardProfile extends StatelessWidget {
  const FortalHoverCardProfile({
    super.key,
    required this.name,
    this.role,
    this.image,
    this.bio,
    this.stats = const [],
    this.meta,
  });

  final String name;

  /// Role and team, such as "Product designer, Payments".
  final String? role;

  final ImageProvider? image;
  final String? bio;
  final List<FortalHoverCardStat> stats;

  /// A footer line, such as a location and local time, in 12px muted text.
  final Widget? meta;

  String get _initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((part) => part.isEmpty ? '' : part.substring(0, 1).toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final highContrast = FortalTheme.maybeOf(context)?.highContrast ?? false;
    final muted = highContrast ? FortalTokens.gray11 : FortalTokens.gray10;
    final gap = FortalTokens.space3.resolve(context);
    final role = this.role;
    final bio = this.bio;
    final image = this.image;
    final meta = this.meta;
    final border = (highContrast ? FortalTokens.gray10 : FortalTokens.gray7)
        .resolve(context);
    TextStyler text(
      TextStyleToken token,
      ColorToken color, {
      bool medium = false,
    }) {
      final style = TextStyler(style: token.mix()).color(color());

      return fortalOwnTextStyle(
        medium ? style.fontWeight(FortalTokens.fontWeightMedium()) : style,
      );
    }

    final rows = [
      Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: _portrait,
              height: _portrait,
              alignment: .center,
              clipBehavior: .antiAlias,
              foregroundDecoration: BoxDecoration(
                shape: .circle,
                border: Border.all(
                  color: border,
                  width: FortalTokens.borderWidth1.resolve(context),
                ),
              ),
              decoration: BoxDecoration(
                shape: .circle,
                color: FortalTokens.gray3.resolve(context),
              ),
              child: image == null
                  ? StyledText(
                      _initials,
                      style: text(
                        FortalTokens.text2,
                        FortalTokens.gray12,
                        medium: true,
                      ),
                    )
                  : Image(
                      image: image,
                      width: _portrait,
                      height: _portrait,
                      fit: .cover,
                      // A cached portrait shows at once; one still loading
                      // fades in.
                      frameBuilder: (context, child, frame, sync) => sync
                          ? child
                          : AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: FortalMotion.standard,
                              curve: FortalMotion.easeEnter,
                              child: child,
                            ),
                    ),
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              children: [
                StyledText(
                  name,
                  style: text(
                    FortalTokens.text3,
                    FortalTokens.gray12,
                    medium: true,
                  ).maxLines(1).overflow(.ellipsis),
                ),
                if (role != null)
                  StyledText(
                    role,
                    style: text(
                      FortalTokens.text2,
                      FortalTokens.gray11,
                    ).maxLines(1).overflow(.ellipsis),
                  ),
              ],
            ),
          ),
        ],
      ),
      if (bio != null)
        StyledText(bio, style: text(FortalTokens.text2, FortalTokens.gray11)),
      if (stats.isNotEmpty)
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(top: gap),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: (highContrast ? FortalTokens.gray10 : FortalTokens.gray6)
                    .resolve(context),
                width: FortalTokens.borderWidth1.resolve(context),
              ),
            ),
          ),
          child: Wrap(
            spacing: FortalTokens.space20.resolve(context),
            runSpacing: FortalTokens.space2.resolve(context),
            children: [
              for (final stat in stats)
                Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .start,
                  children: [
                    StyledText(
                      stat.value,
                      style: text(
                        FortalTokens.text3,
                        FortalTokens.gray12,
                        medium: true,
                      ).fontFeatures(const [FontFeature.tabularFigures()]),
                    ),
                    StyledText(
                      stat.label,
                      style: text(FortalTokens.text1, muted),
                    ),
                  ],
                ),
            ],
          ),
        ),
      if (meta != null)
        StyleSpecBuilder(
          styleSpec: text(FortalTokens.text1, muted).resolve(context),
          builder: (context, spec) => DefaultTextStyle.merge(
            style: spec.style,
            textHeightBehavior: spec.textHeightBehavior,
            child: IconTheme.merge(
              data: IconThemeData(color: muted.resolve(context)),
              child: meta,
            ),
          ),
        ),
    ];

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        for (final (order, row) in rows.indexed) ...[
          if (order > 0) SizedBox(height: gap),
          FortalAnimatedVisual(
            initial: _rowStart,
            visual: FortalVisual.rest,
            timing: FortalVisualTiming.all(
              FortalTiming.enter.delayed(
                _rowLead + FortalMotion.staggerItem * order,
              ),
            ),
            child: row,
          ),
        ],
      ],
    );
  }
}

Widget _cardMotion(
  BuildContext context,
  Animation<double> animation,
  Widget child,
) {
  final placement = OverlayPlacement.maybeOf(context);
  final side = placement?.side ?? OverlaySide.bottom;
  final across = switch (placement?.alignment ?? OverlayAlignment.start) {
    .start => -1.0,
    .center => 0.0,
    .end => 1.0,
  };
  // The card starts 4px toward its trigger and pivots on the corner nearest
  // it.
  final (travel, origin) = switch (side) {
    .bottom => (const Offset(0, -_travel), AlignmentDirectional(across, -1)),
    .top => (const Offset(0, _travel), AlignmentDirectional(across, 1)),
    .left => (const Offset(_travel, 0), Alignment(1, across)),
    .right => (const Offset(-_travel, 0), Alignment(-1, across)),
  };
  final open = FortalSpringCurve.smooth;

  return RemixReducedMotionBuilder(
    builder: (context, reduceMotion) => AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        if (reduceMotion) {
          return Opacity(
            opacity: t,
            alwaysIncludeSemantics: true,
            child: child,
          );
        }

        final double opacity;
        // How far the card is from its resting place: 1 at the start.
        final double away;
        if (animation.status == .reverse) {
          final gone = 1 - t;
          opacity = 1 - FortalMotion.easeStandard.transform(gone);
          away = FortalMotion.easeStandard.transform(
            (gone * _fadeOut.inMicroseconds / _moveOut.inMicroseconds).clamp(
              0.0,
              1.0,
            ),
          );
        } else {
          opacity = FortalMotion.easeEnter.transform(
            (t * open.duration.inMicroseconds / _fadeIn.inMicroseconds).clamp(
              0.0,
              1.0,
            ),
          );
          away = 1 - open.transform(t);
        }

        return Opacity(
          opacity: opacity,
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: travel * away,
            child: Transform.scale(
              scale: 1 - (1 - _fromScale) * away,
              alignment: origin,
              child: child,
            ),
          ),
        );
      },
    ),
  );
}

const _width = 296.0;
const _portrait = 48.0;
const _travel = 4.0;
const _fromScale = 0.96;
const _fadeIn = Duration(milliseconds: 160);
const _fadeOut = Duration(milliseconds: 120);
const _moveOut = FortalMotion.instant;
const _rowLead = Duration(milliseconds: 40);
const _rowStart = FortalVisual(opacity: 0, offset: Offset(0, 4));
