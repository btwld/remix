import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'button.dart';

/// Where an action button is in its run.
enum FortalActionPhase {
  /// Ready: the label with a trailing arrow.
  idle,

  /// The action is running: the pending label with a spinner.
  pending,

  /// The action finished: the success label with a check that draws itself.
  success,
}

/// A solid button that runs an async action and shows its progress in
/// place: the label swaps to [pendingLabel] beside a spinner while
/// [onAction] runs, then to [successLabel] beside a check, and back to
/// [label] after [resetAfter].
///
/// The button is a [FortalButton.solid] of the default size, 40px tall with
/// 18px sides. It shows its resting shadow under the pointer and keeps its
/// fill; a disabled button shows at 70%. The width follows each label on a
/// spring and the labels crossfade. The arrow leaves toward the action, the
/// spinner and the check grow in from 0.6 out of a 2px blur, and the check
/// draws its stroke.
///
/// While pending the button stays enabled and focused, ignores presses and
/// does not scale. A throw from [onAction] returns it to idle and goes to
/// [onActionError], or on to the zone when that is null. Without [onAction]
/// the button is disabled. Entering pending and success announces the new
/// label politely.
///
/// Changing the labels replaces the action. A pending run keeps its original
/// progress label until it finishes, then the replacement appears idle.
/// Use a different widget key for distinct actions with identical labels.
///
/// ```dart
/// FortalActionButton(label: 'Save', onAction: () => repository.save(draft))
/// ```
class FortalActionButton extends StatefulWidget {
  const FortalActionButton({
    super.key,
    required this.label,
    this.pendingLabel = 'Saving',
    this.successLabel = 'Saved',
    this.onAction,
    this.onActionError,
    this.resetAfter = const Duration(milliseconds: 2400),
    this.enabled = true,
    this.highContrast = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style = const ButtonStyler.create(),
  });

  final String label;
  final String pendingLabel;
  final String successLabel;

  /// Runs on press while idle or after success.
  final Future<void> Function()? onAction;

  /// The handler at the time of the press receives the failure, even if the
  /// button rebuilds. Disposal cancels delivery. Without a handler, failures
  /// still reach the zone.
  final void Function(Object error, StackTrace stackTrace)? onActionError;

  /// How long the success phase shows. [Duration.zero] keeps it until the
  /// next press.
  final Duration resetAfter;

  final bool enabled;

  /// Passed to [FortalButton.highContrast].
  final bool highContrast;

  final FocusNode? focusNode;
  final bool autofocus;

  /// Names the button for assistive technology; defaults to the visible
  /// label of the current phase.
  final String? semanticLabel;

  /// Merges over the action button's look.
  final ButtonStyler style;

  @override
  State<FortalActionButton> createState() => _FortalActionButtonState();
}

class _FortalActionButtonState extends State<FortalActionButton> {
  var _phase = FortalActionPhase.idle;
  var _previous = FortalActionPhase.idle;
  Timer? _reset;

  // Only a run replaced while pending needs to keep its old presentation.
  FortalActionButton? _replaced;

  @override
  void didUpdateWidget(FortalActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Callbacks are often new closures on every rebuild.
    if (oldWidget.label == widget.label &&
        oldWidget.pendingLabel == widget.pendingLabel &&
        oldWidget.successLabel == widget.successLabel &&
        oldWidget.semanticLabel == widget.semanticLabel) {
      return;
    }
    if (_phase == .pending) _replaced ??= oldWidget;
    if (_phase == .success) {
      _reset?.cancel();
      _go(.idle);
    }
  }

  void _go(FortalActionPhase next) {
    if (!mounted || next == _phase) return;
    setState(() {
      _previous = _phase;
      _phase = next;
      if (next == .idle) _replaced = null;
    });
    final status = switch (next) {
      .idle => null,
      .pending => widget.pendingLabel,
      .success => widget.successLabel,
    };
    if (status != null) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          status,
          Directionality.of(context),
        ),
      );
    }
  }

  Future<void> _run() async {
    if (_phase == .pending) return;
    final onError = widget.onActionError;
    _reset?.cancel();
    _go(.pending);
    try {
      await widget.onAction!();
    } catch (error, stackTrace) {
      _go(.idle);
      if (onError == null) rethrow;
      if (mounted) onError(error, stackTrace);

      return;
    }
    if (!mounted) return;
    if (_replaced != null) {
      _go(.idle);
      return;
    }
    _go(.success);
    if (widget.resetAfter > Duration.zero) {
      _reset = Timer(widget.resetAfter, () => _go(.idle));
    }
  }

  @override
  void dispose() {
    _reset?.cancel();
    _replaced = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pending = _phase == .pending;
    final action = _replaced ?? widget;
    final text = switch (_phase) {
      .idle => action.label,
      .pending => action.pendingLabel,
      .success => action.successLabel,
    };

    return FortalButton.solid(
      label: text,
      enabled: widget.enabled,
      highContrast: widget.highContrast,
      onPressed: widget.onAction == null ? null : () => unawaited(_run()),
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: action.semanticLabel,
      mouseCursor: pending
          ? SystemMouseCursors.progress
          : SystemMouseCursors.click,
      textBuilder: (context, spec, text) => FortalSizeMorph(
        widthTiming: FortalTiming.morph,
        heightTiming: FortalTiming.morph,
        alignment: AlignmentDirectional.centerStart,
        child: FortalSwap(
          motion: _labelSwap,
          child: Text(
            text,
            key: ValueKey(text),
            style: spec.style,
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ),
      trailingIconBuilder: (context, spec, _) => SizedBox.square(
        dimension: _iconSlot,
        child: FortalSwap(
          motion: _iconSwap(from: _previous, to: _phase),
          alignment: Alignment.center,
          child: KeyedSubtree(
            key: ValueKey(_phase),
            child: _PhaseIcon(phase: _phase, color: spec.color),
          ),
        ),
      ),
      style: fortalActionButtonStyle(
        pending: pending,
        highContrast: widget.highContrast,
      ).merge(widget.style),
    );
  }
}

/// The action button's overrides on the solid default-size button: 18px
/// sides, a hover that only lifts, a press that never thins the fill, no
/// press while [pending], and 70% when disabled.
ButtonStyler fortalActionButtonStyle({
  bool pending = false,
  bool highContrast = false,
}) {
  final steady = ButtonStyler()
      .color(
        highContrast ? FortalTokens.accent12() : FortalTokens.accentSolid(),
      )
      .wrap(.opacity(1));

  return ButtonStyler()
      .padding(.horizontal(FortalTokens.space18()))
      .onHovered(steady)
      .onPressed(pending ? steady.scale(1) : steady)
      .onDisabled(ButtonStyler().wrap(.opacity(_disabledOpacity)));
}

const _disabledOpacity = 0.7;

/// The icon slot holds one 17px phase at a time.
const _iconSlot = 17.0;

/// The new label rises 2px as it fades in; the old one fades out in place.
const _labelSwap = FortalSwapMotion(
  enter: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, offset: Offset(0, 2)),
    timing: FortalVisualTiming.all(_fastEnter),
  ),
  exit: FortalSwapPhase(
    visual: FortalVisual(opacity: 0),
    timing: FortalVisualTiming.all(FortalTiming.instant),
  ),
);

const _fastEnter = FortalCurveTiming(FortalMotion.fast, FortalMotion.easeEnter);

/// Scale rides the snappy spring; opacity and blur take a short curve so the
/// blur never springs below zero.
const _iconEnterTiming = FortalVisualTiming(
  opacity: _fastEnter,
  transform: FortalTiming.snappy,
);

const _shrunk = FortalVisual(
  opacity: 0,
  scale: 0.6,
  blur: FortalMotion.blurSubtle,
);

/// The arrow leaves 8px toward the action and returns from 6px behind.
FortalSwapMotion _iconSwap({
  required FortalActionPhase from,
  required FortalActionPhase to,
}) => FortalSwapMotion(
  enter: FortalSwapPhase(
    visual: to == .idle
        ? const FortalVisual(
            opacity: 0,
            offset: Offset(-6, 0),
            blur: FortalMotion.blurSubtle,
          )
        : _shrunk,
    timing: _iconEnterTiming,
  ),
  exit: FortalSwapPhase(
    visual: from == .idle
        ? const FortalVisual(
            opacity: 0,
            offset: Offset(8, 0),
            blur: FortalMotion.blurSubtle,
          )
        : _shrunk,
    timing: const FortalVisualTiming.all(FortalTiming.fade),
  ),
);

class _PhaseIcon extends StatelessWidget {
  const _PhaseIcon({required this.phase, required this.color});

  final FortalActionPhase phase;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? const Color(0xFF000000);

    return switch (phase) {
      .idle => Icon(RemixIcons.arrowRight, size: _iconSlot, color: color),
      .pending => RemixSpinner(
        style: SpinnerStyler()
            .size(FortalTokens.space4())
            .strokeWidth(_spinnerStroke)
            .sweepAngle(_spinnerSweep)
            .duration(_spinnerRevolution)
            .indicatorColor(color),
      ),
      .success => FortalDrawnStroke(
        path: _checkPath,
        color: color,
        from: 0,
        size: _iconSlot,
        timing: const FortalCurveTiming(
          FortalMotion.standard,
          FortalMotion.easeEnter,
          delay: Duration(milliseconds: 50),
        ),
      ),
    };
  }
}

/// A 1.5px ring open on one quarter, one turn per 700ms.
const _spinnerStroke = 0.75;
const _spinnerSweep = 3 * math.pi / 2;
const _spinnerRevolution = Duration(milliseconds: 700);

/// The check drawn from its short stroke, in a 24-unit box.
final _checkPath = Path()
  ..moveTo(4, 12)
  ..lineTo(9, 17)
  ..lineTo(20, 6);
