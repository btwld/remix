import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'typography.dart';

/// One step of a [FortalStepper].
@immutable
class FortalStep {
  const FortalStep({required this.label, this.description, this.error});

  final String label;

  /// A short hint under the label.
  final String? description;

  /// Marks the step as failed: its marker becomes an alert and this message
  /// replaces [description].
  final String? error;
}

/// Which steps show their description. Errors always show.
enum FortalStepperDetails { all, current }

/// A read-only steps indicator for onboarding, checkout and setup flows.
///
/// Each step is a 28px marker over (or beside, when [orientation] is
/// vertical) a 13px medium label and an optional 12px description. Steps
/// before [current] are complete: an accent disc with a check, joined by a
/// filled 2px connector. The current step is a surface disc in a 1.5px
/// accent stroke inside a 36px accent-tinted ring; later steps are a surface
/// disc in a 1px border with a muted number. A step with an error shows an
/// alert in the error color and its message.
///
/// When [current] moves, the connectors fill or drain one after another,
/// 80ms apart, on the smooth spring; glyphs swap with a scale and blur and
/// the check draws its stroke; the ring grows in behind the new current
/// step. Under reduced motion every change is immediate.
///
/// A horizontal stepper fills its width. When [compact], or when it is 480px
/// wide or narrower, it shows markers only and names the current step
/// underneath. A compact vertical stepper shows markers only.
///
/// The app owns [current]; pass `steps.length` once every step is done. The
/// stepper takes no input. Each step reads its label and status. A change
/// of step number, total or current label triggers [stepAnnouncement].
/// Entering completion announces [completeLabel] once.
///
/// ```dart
/// FortalStepper(
///   current: 1,
///   steps: const [
///     FortalStep(label: 'Account'),
///     FortalStep(label: 'Workspace'),
///     FortalStep(label: 'Invite'),
///   ],
/// )
/// ```
class FortalStepper extends StatefulWidget {
  const FortalStepper({
    super.key,
    required this.steps,
    required this.current,
    this.orientation = Axis.horizontal,
    this.details = FortalStepperDetails.all,
    this.compact = false,
    this.completeLabel = 'All steps complete',
    this.completedSemanticLabel = 'Completed',
    this.currentSemanticLabel = 'Current step',
    this.upcomingSemanticLabel = 'Not started',
    this.errorSemanticLabel = 'Error',
    this.stepAnnouncement = _stepAnnouncement,
  });

  final List<FortalStep> steps;

  /// Index of the step in progress. `steps.length` marks the flow complete.
  final int current;

  final Axis orientation;
  final FortalStepperDetails details;

  /// Markers only.
  final bool compact;

  /// Announced, and shown under a compact horizontal stepper, once every
  /// step is complete.
  final String completeLabel;

  /// Read after a step's label, by status.
  final String completedSemanticLabel;
  final String currentSemanticLabel;
  final String upcomingSemanticLabel;
  final String errorSemanticLabel;

  /// The announcement for a new current step; "Step 2 of 4: Workspace" by
  /// default. [step] counts from 1.
  final String Function(int step, int count, String label) stepAnnouncement;

  @override
  State<FortalStepper> createState() => _FortalStepperState();
}

String _stepAnnouncement(int step, int count, String label) =>
    'Step $step of $count: $label';

enum _Status { complete, current, upcoming, error }

enum _Glyph { number, check, alert }

class _FortalStepperState extends State<FortalStepper> {
  /// Where progress was before its last change, so a jump across several
  /// steps staggers its connectors.
  late int _from = _activeOf(widget);

  /// False until the first change: nothing animates on the first build.
  bool _changed = false;

  static int _activeOf(FortalStepper widget) =>
      widget.current.clamp(0, widget.steps.length);

  int get _active => _activeOf(widget);

  @override
  void didUpdateWidget(FortalStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    _changed = true;
    final was = _activeOf(oldWidget);
    final active = _active;
    final steps = widget.steps;
    if (was != active) _from = was;

    // An unchanged index can move into or out of completion as steps change.
    if (active == steps.length) {
      if (was < oldWidget.steps.length) _announce(widget.completeLabel);
    } else if (was != active ||
        oldWidget.steps.length != steps.length ||
        oldWidget.steps[was].label != steps[active].label) {
      _announce(
        widget.stepAnnouncement(active + 1, steps.length, steps[active].label),
      );
    }
    for (var index = 0; index < steps.length; index++) {
      final error = steps[index].error;
      final before = index < oldWidget.steps.length
          ? oldWidget.steps[index].error
          : null;
      if (error != null && error != before) {
        _announce(
          '${steps[index].label}, ${widget.errorSemanticLabel}: $error',
        );
      }
    }
  }

  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  Duration _delayAt(int index) {
    final active = _active;
    final from = _from;
    if (active > from) {
      return index >= from && index < active
          ? FortalMotion.staggerLine * (index - from)
          : Duration.zero;
    }

    return index >= active && index < from
        ? FortalMotion.staggerLine * (from - 1 - index)
        : Duration.zero;
  }

  Duration get _ringDelay =>
      FortalMotion.staggerLine * math.max(0, (_active - _from).abs() - 1) +
      _ringLead;

  _Status _statusOf(int index) {
    if (widget.steps[index].error != null) return .error;
    if (index < _active) return .complete;

    return index == _active ? .current : .upcoming;
  }

  String? _detailOf(int index) {
    final step = widget.steps[index];

    return step.error ??
        (widget.details == .all || index == _active ? step.description : null);
  }

  String _semanticLabelOf(int index) {
    final status = switch (_statusOf(index)) {
      .complete => widget.completedSemanticLabel,
      .current => widget.currentSemanticLabel,
      .upcoming => widget.upcomingSemanticLabel,
      .error =>
        index == _active
            ? '${widget.errorSemanticLabel}, ${widget.currentSemanticLabel}'
            : widget.errorSemanticLabel,
    };

    return '${widget.steps[index].label}, $status';
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = FortalTheme.maybeOf(context)?.highContrast ?? false;
    final vertical = widget.orientation == Axis.vertical;

    return RemixReducedMotionBuilder(
      builder: (context, reduceMotion) {
        Widget item(int index, {required bool compact}) {
          final status = _statusOf(index);
          final last = index == widget.steps.length - 1;
          final detail = _detailOf(index);
          final marker = _Marker(
            number: index + 1,
            status: status,
            glyph: switch (status) {
              .error => .alert,
              .complete => .check,
              _ => .number,
            },
            current: index == _active,
            glyphDelay: _delayAt(index),
            ringDelay: _ringDelay,
            animate: _changed,
            highContrast: highContrast,
            reduceMotion: reduceMotion,
          );
          final text = compact
              ? null
              : _StepText(
                  label: widget.steps[index].label,
                  detail: detail,
                  status: status,
                  highContrast: highContrast,
                  reduceMotion: reduceMotion,
                );
          final connector = last
              ? null
              : _Connector(
                  axis: widget.orientation,
                  filled: index < _active,
                  delay: _delayAt(index),
                  highContrast: highContrast,
                  reduceMotion: reduceMotion,
                );

          return Semantics(
            container: true,
            label: _semanticLabelOf(index),
            value: detail,
            child: ExcludeSemantics(
              child: vertical
                  ? _VerticalItem(
                      marker: marker,
                      text: text,
                      connector: connector,
                    )
                  : _HorizontalItem(
                      marker: marker,
                      text: text,
                      connector: connector,
                    ),
            ),
          );
        }

        if (vertical) {
          return Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              for (var index = 0; index < widget.steps.length; index++)
                item(index, compact: widget.compact),
            ],
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final bounded = constraints.hasBoundedWidth;
            final compact =
                widget.compact || constraints.maxWidth <= _compactBelow;
            final count = widget.steps.length;
            final now = _active < count ? widget.steps[_active] : null;

            return Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              children: [
                Row(
                  mainAxisSize: bounded ? .max : .min,
                  crossAxisAlignment: .start,
                  children: [
                    for (var index = 0; index < count; index++)
                      if (bounded && index < count - 1)
                        Expanded(child: item(index, compact: compact))
                      else
                        item(index, compact: compact),
                  ],
                ),
                if (compact)
                  ExcludeSemantics(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: FortalTokens.space3.resolve(context),
                      ),
                      child: _StepText(
                        label: now?.label ?? widget.completeLabel,
                        detail: now?.error ?? now?.description,
                        status: now?.error != null ? .error : .current,
                        swapLabel: true,
                        highContrast: highContrast,
                        reduceMotion: reduceMotion,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _HorizontalItem extends StatelessWidget {
  const _HorizontalItem({
    required this.marker,
    required this.text,
    required this.connector,
  });

  final Widget marker;
  final Widget? text;
  final Widget? connector;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    final connector = this.connector;

    return Stack(
      clipBehavior: .none,
      children: [
        // The track keeps a clear gap from both markers and from the ring.
        if (connector != null)
          PositionedDirectional(
            top: _marker / 2 - _line / 2,
            start: _marker + _halo + _connectorGap,
            end: _halo + _connectorGap,
            height: _line,
            child: connector,
          ),
        Padding(
          padding: EdgeInsetsDirectional.only(
            end: connector == null ? 0 : FortalTokens.space4.resolve(context),
          ),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              marker,
              if (text != null) ...[
                SizedBox(height: FortalTokens.space3.resolve(context)),
                text,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _VerticalItem extends StatelessWidget {
  const _VerticalItem({
    required this.marker,
    required this.text,
    required this.connector,
  });

  final Widget marker;
  final Widget? text;
  final Widget? connector;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    final connector = this.connector;
    final gap = text == null ? FortalTokens.space20 : FortalTokens.space18;

    return Stack(
      clipBehavior: .none,
      children: [
        if (connector != null)
          PositionedDirectional(
            top: _marker + _halo + _line,
            bottom: _halo + _line,
            start: _marker / 2 - _line / 2,
            width: _line,
            child: connector,
          ),
        Padding(
          padding: EdgeInsets.only(
            bottom: connector == null ? 0 : gap.resolve(context),
          ),
          child: Row(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              marker,
              if (text != null) ...[
                SizedBox(width: FortalTokens.space3.resolve(context)),
                // Centers the label's first line on the marker.
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: FortalTokens.space1.resolve(context),
                    ),
                    child: text,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The ring, the disc and its glyph.
class _Marker extends StatelessWidget {
  const _Marker({
    required this.number,
    required this.status,
    required this.glyph,
    required this.current,
    required this.glyphDelay,
    required this.ringDelay,
    required this.animate,
    required this.highContrast,
    required this.reduceMotion,
  });

  final int number;
  final _Status status;
  final _Glyph glyph;
  final bool current;
  final Duration glyphDelay;
  final Duration ringDelay;
  final bool animate;
  final bool highContrast;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final surface = FortalTokens.gray2.resolve(context);
    final danger = FortalTokens.error9.resolve(context);
    final accent = (highContrast ? FortalTokens.accent11 : FortalTokens.accent9)
        .resolve(context);
    final onAccent =
        (highContrast
                ? FortalTokens.colorBackground
                : FortalTokens.accentSwatchContrast)
            .resolve(context);
    final muted = highContrast ? FortalTokens.gray11 : FortalTokens.gray10;

    final (fill, stroke, strokeWidth) = switch (status) {
      .upcoming => (
        surface,
        (highContrast ? FortalTokens.gray10 : FortalTokens.gray8).resolve(
          context,
        ),
        _stroke,
      ),
      .current => (surface, accent, _strongStroke),
      .complete => (accent, accent, _stroke),
      .error => (
        Color.lerp(surface, danger, _errorTint)!,
        danger,
        _strongStroke,
      ),
    };
    final duration = reduceMotion ? Duration.zero : FortalMotion.standard;

    return SizedBox.square(
      dimension: _marker,
      child: Stack(
        clipBehavior: .none,
        alignment: .center,
        children: [
          Positioned(
            left: -_halo,
            top: -_halo,
            right: -_halo,
            bottom: -_halo,
            child: FortalAnimatedVisual(
              visual: current ? FortalVisual.rest : _ringHidden,
              timing: current
                  ? FortalVisualTiming(
                      opacity: FortalTiming.fade.delayed(ringDelay),
                      transform: FortalTiming.snappy.delayed(ringDelay),
                    )
                  : const FortalVisualTiming.all(FortalTiming.fade),
              child: AnimatedContainer(
                duration: duration,
                curve: FortalMotion.easeStandard,
                decoration: BoxDecoration(
                  shape: .circle,
                  color: status == .error
                      ? danger.withValues(alpha: _errorRing)
                      : FortalTokens.accentA3.resolve(context),
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: duration,
            curve: FortalMotion.easeStandard,
            width: _marker,
            height: _marker,
            alignment: .center,
            decoration: BoxDecoration(
              shape: .circle,
              color: fill,
              border: Border.all(color: stroke, width: strokeWidth),
            ),
            child: FortalSwap(
              alignment: Alignment.center,
              motion: FortalSwapMotion(
                enter: FortalSwapPhase(
                  visual: _glyphHidden,
                  timing: FortalVisualTiming(
                    opacity: FortalTiming.fade.delayed(glyphDelay),
                    transform: FortalTiming.snappy.delayed(glyphDelay),
                  ),
                ),
                exit: const FortalSwapPhase(
                  visual: _glyphHidden,
                  timing: FortalVisualTiming.all(FortalTiming.fade),
                ),
              ),
              child: switch (glyph) {
                .number => StyledText(
                  '$number',
                  key: const ValueKey(_Glyph.number),
                  style: _animated(
                    fortalOwnTextStyle(
                      TextStyler(style: FortalTokens.text1.mix())
                          .height(1)
                          .fontWeight(FortalTokens.fontWeightMedium())
                          .fontFeatures(const [FontFeature.tabularFigures()])
                          .color(current ? FortalTokens.gray12() : muted()),
                    ),
                    reduceMotion: reduceMotion,
                  ),
                ),
                .check || .alert => _DrawnGlyph(
                  key: ValueKey(glyph),
                  glyph: glyph,
                  color: glyph == .check ? onAccent : danger,
                  delay: glyphDelay,
                  animate: animate && !reduceMotion,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The check or the alert, drawing its stroke as it arrives.
class _DrawnGlyph extends StatefulWidget {
  const _DrawnGlyph({
    super.key,
    required this.glyph,
    required this.color,
    required this.delay,
    required this.animate,
  });

  final _Glyph glyph;
  final Color color;
  final Duration delay;
  final bool animate;

  @override
  State<_DrawnGlyph> createState() => _DrawnGlyphState();
}

class _DrawnGlyphState extends State<_DrawnGlyph>
    with SingleTickerProviderStateMixin {
  late final _clock = FortalMotionClock(this, () => setState(() {}));
  late final _line = _clock.channel(widget.animate ? 0 : 1);
  late final _dot = _clock.channel(widget.animate ? 0 : 1);

  @override
  void initState() {
    super.initState();
    if (!widget.animate) return;
    _clock
      ..animate(_line, 1, FortalTiming.enter.delayed(widget.delay + _drawLead))
      ..animate(_dot, 1, FortalTiming.snappy.delayed(widget.delay + _dotLead));
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(_glyphSize),
    painter: _GlyphPainter(
      glyph: widget.glyph,
      color: widget.color,
      line: _line.value.clamp(0.0, 1.0),
      dot: _dot.value.clamp(0.0, 1.0),
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.glyph,
    required this.color,
    required this.line,
    required this.dot,
  });

  final _Glyph glyph;
  final Color color;
  final double line;
  final double dot;

  @override
  void paint(Canvas canvas, Size size) {
    // Both glyphs are drawn on a 24-unit grid.
    canvas.scale(size.width / 24);
    final path = glyph == .check
        ? (Path()
            ..moveTo(5.5, 12.5)
            ..relativeLineTo(4.25, 4.25)
            ..lineTo(18.5, 8))
        : (Path()
            ..moveTo(12, 6.75)
            ..relativeLineTo(0, 6.5));
    final stroke = Paint()
      ..color = color
      ..style = .stroke
      ..strokeWidth = 2.5
      ..strokeCap = .round
      ..strokeJoin = .round;
    if (line > 0) {
      for (final metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * line), stroke);
      }
    }
    if (glyph == .alert && dot > 0) {
      canvas.drawCircle(
        const Offset(12, 17.4),
        1.4 * dot,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.line != line ||
      oldDelegate.dot != dot;
}

/// The 2px track to the next step and the fill that scales along it from the
/// step just finished.
class _Connector extends StatefulWidget {
  const _Connector({
    required this.axis,
    required this.filled,
    required this.delay,
    required this.highContrast,
    required this.reduceMotion,
  });

  final Axis axis;
  final bool filled;
  final Duration delay;
  final bool highContrast;
  final bool reduceMotion;

  @override
  State<_Connector> createState() => _ConnectorState();
}

class _ConnectorState extends State<_Connector>
    with SingleTickerProviderStateMixin {
  late final _clock = FortalMotionClock(this, () => setState(() {}));
  late final _fill = _clock.channel(widget.filled ? 1 : 0);

  @override
  void didUpdateWidget(_Connector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filled == oldWidget.filled) return;
    _clock.animate(
      _fill,
      widget.filled ? 1 : 0,
      FortalTiming.smooth.delayed(widget.delay),
      jump: widget.reduceMotion,
    );
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final high = widget.highContrast;
    final horizontal = widget.axis == Axis.horizontal;
    final amount = _fill.value.clamp(0.0, 1.0);
    const pill = BorderRadius.all(Radius.circular(_line));

    return ClipRRect(
      borderRadius: pill,
      child: ColoredBox(
        color: _trackColor(context, highContrast: high),
        // An empty connector paints no fill at all, not a zero-wide bar.
        child: amount == 0
            ? const SizedBox.expand()
            : Transform(
                alignment: horizontal
                    ? AlignmentDirectional.centerStart
                    : Alignment.topCenter,
                transform: Matrix4.diagonal3Values(
                  horizontal ? amount : 1,
                  horizontal ? 1 : amount,
                  1,
                ),
                child: SizedBox.expand(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: pill,
                      color:
                          (high ? FortalTokens.accent12 : FortalTokens.accent9)
                              .resolve(context),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// A label over a detail line whose slot springs to the new text's height.
class _StepText extends StatelessWidget {
  const _StepText({
    required this.label,
    required this.detail,
    required this.status,
    this.swapLabel = false,
    required this.highContrast,
    required this.reduceMotion,
  });

  final String label;
  final String? detail;
  final _Status status;

  /// The caption under a compact stepper swaps its label like the detail.
  final bool swapLabel;
  final bool highContrast;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final muted = highContrast ? FortalTokens.gray11 : FortalTokens.gray10;
    final detail = this.detail;
    final labelText = StyledText(
      label,
      key: swapLabel ? ValueKey(label) : null,
      style: _animated(
        fortalOwnTextStyle(
          TextStyler(style: FortalTokens.text2.mix())
              .height(_labelLeading)
              .fontWeight(FortalTokens.fontWeightMedium())
              .color(switch (status) {
                .upcoming => muted(),
                .complete => FortalTokens.gray11(),
                .current || .error => FortalTokens.gray12(),
              }),
        ),
        reduceMotion: reduceMotion,
      ),
    );

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        if (swapLabel) _slot(labelText, fontSize: 13) else labelText,
        _slot(
          detail == null
              ? const SizedBox.shrink(key: ValueKey(null))
              : Padding(
                  key: ValueKey((status == .error, detail)),
                  padding: const EdgeInsets.only(top: 2),
                  child: StyledText(
                    detail,
                    style: fortalOwnTextStyle(
                      TextStyler(style: FortalTokens.text1.mix()).color(
                        status == .error ? FortalTokens.error9() : muted(),
                      ),
                    ),
                  ),
                ),
          fontSize: 12,
        ),
      ],
    );
  }

  Widget _slot(Widget child, {required double fontSize}) => FortalSizeMorph(
    widthTiming: _jump,
    heightTiming: FortalTiming.smooth,
    child: FortalSwap(
      motion: FortalSwapMotion.text(fontSize: fontSize),
      child: child,
    ),
  );
}

TextStyler _animated(TextStyler style, {required bool reduceMotion}) =>
    reduceMotion ? style : style.animate(_colorMotion);

final _colorMotion = AnimationConfig.curve(
  duration: FortalMotion.standard,
  curve: FortalMotion.easeStandard,
);

const _marker = 28.0;
const _halo = 4.0;
const _line = 2.0;
const _connectorGap = 4.0;
const _glyphSize = 14.0;
const _stroke = 1.0;
const _strongStroke = 1.5;
const _errorTint = 0.10;
const _errorRing = 0.16;
const _labelLeading = 20 / 13;

/// A horizontal stepper this wide or narrower shows markers only.
const _compactBelow = 480.0;

const _ringLead = Duration(milliseconds: 120);
const _drawLead = Duration(milliseconds: 40);
const _dotLead = Duration(milliseconds: 160);

const _ringHidden = FortalVisual(opacity: 0, scale: 0.6);
const _glyphHidden = FortalVisual(
  opacity: 0,
  scale: 0.5,
  blur: FortalMotion.blurSubtle,
);

/// Width follows the text at once; only the height springs.
const _jump = FortalCurveTiming(Duration.zero, Curves.linear);

/// The unfilled connector. Under high contrast it must clear 3:1 against the
/// page and against the fill at once; in dark only gray 9 does both.
Color _trackColor(BuildContext context, {required bool highContrast}) {
  if (!highContrast) return FortalTokens.gray7.resolve(context);
  final dark = FortalTheme.maybeOf(context)?.isDark ?? false;

  return (dark ? FortalTokens.gray9 : FortalTokens.gray10).resolve(context);
}
