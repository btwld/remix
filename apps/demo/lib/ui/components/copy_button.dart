import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'button.dart';

/// The looks a copy button comes in.
enum FortalCopyButtonVariant {
  /// The surface fill inside a 1px border. The default.
  outline,

  /// No fill or border; secondary text that inks under the pointer.
  plain,
}

/// What a copy button shows after its last press.
enum FortalCopyPhase {
  /// The copy glyph and [FortalCopyButton.label].
  idle,

  /// A green check that draws itself, and "Copied".
  copied,

  /// A red alert mark, and "Failed".
  failed,
}

/// A small button that copies [value] to the clipboard and confirms it in
/// place: the copy glyph gives way to a check that draws itself in the
/// success tone and the label to "Copied", or to an alert mark in the
/// danger tone and "Failed" when the clipboard refuses. Both return to idle
/// after [resetAfter].
///
/// It is 32px tall with 12px sides, a 14px corner, 13px medium text and a
/// 16px glyph. [FortalCopyButtonVariant.outline] sits on the surface inside
/// the border and mutes its fill under the pointer;
/// [FortalCopyButtonVariant.plain] has neither and inks its secondary text.
/// The label keeps the width of its longest word, so the button never
/// resizes. With [iconOnly] it is a 32px square that shows the glyph alone
/// and is named by [label]. Disabled shows at 50%.
///
/// Only the latest press can show and announce "Copied" or "Failed".
/// Changing [value] clears that feedback. Focus, keys and semantics are
/// the button's own.
///
/// ```dart
/// FortalCopyButton(value: apiKey)
/// ```
class FortalCopyButton extends StatefulWidget {
  const FortalCopyButton({
    super.key,
    required this.value,
    this.variant = .outline,
    this.label = 'Copy',
    this.copiedLabel = 'Copied',
    this.failedLabel = 'Failed',
    this.iconOnly = false,
    this.enabled = true,
    this.resetAfter = const Duration(milliseconds: 1800),
    this.onCopied,
    this.focusNode,
    this.autofocus = false,
    this.style = const ButtonStyler.create(),
  });

  /// The surface fill inside a 1px border.
  const FortalCopyButton.outline({
    super.key,
    required this.value,
    this.label = 'Copy',
    this.copiedLabel = 'Copied',
    this.failedLabel = 'Failed',
    this.iconOnly = false,
    this.enabled = true,
    this.resetAfter = const Duration(milliseconds: 1800),
    this.onCopied,
    this.focusNode,
    this.autofocus = false,
    this.style = const ButtonStyler.create(),
  }) : variant = FortalCopyButtonVariant.outline;

  /// No fill or border; secondary text that inks under the pointer.
  const FortalCopyButton.plain({
    super.key,
    required this.value,
    this.label = 'Copy',
    this.copiedLabel = 'Copied',
    this.failedLabel = 'Failed',
    this.iconOnly = false,
    this.enabled = true,
    this.resetAfter = const Duration(milliseconds: 1800),
    this.onCopied,
    this.focusNode,
    this.autofocus = false,
    this.style = const ButtonStyler.create(),
  }) : variant = FortalCopyButtonVariant.plain;

  /// The text written to the clipboard.
  final String value;

  final FortalCopyButtonVariant variant;
  final String label;
  final String copiedLabel;
  final String failedLabel;
  final bool iconOnly;
  final bool enabled;

  /// How long the copied or failed phase shows.
  final Duration resetAfter;

  /// Each successful write calls the callback from its press, even if
  /// [value] has changed. Disposal cancels delivery.
  final VoidCallback? onCopied;

  final FocusNode? focusNode;
  final bool autofocus;

  /// Merges over the copy button's look.
  final ButtonStyler style;

  @override
  State<FortalCopyButton> createState() => _FortalCopyButtonState();
}

class _FortalCopyButtonState extends State<FortalCopyButton> {
  var _phase = FortalCopyPhase.idle;
  int _write = 0;

  /// Counts successful copies so the check redraws on each one.
  var _pulse = 0;
  Timer? _reset;

  @override
  void didUpdateWidget(FortalCopyButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _write++;
      _reset?.cancel();
      _phase = .idle;
    }
  }

  Future<void> _copy() async {
    final write = ++_write;
    final onCopied = widget.onCopied;
    FortalCopyPhase next;
    try {
      await Clipboard.setData(ClipboardData(text: widget.value));
      next = .copied;
    } on Exception {
      next = .failed;
    }
    if (!mounted) return;
    if (write == _write) _show(next);
    if (next == .copied) onCopied?.call();
  }

  void _show(FortalCopyPhase next) {
    setState(() {
      _phase = next;
      if (next == .copied) _pulse++;
    });
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        next == .copied ? widget.copiedLabel : widget.failedLabel,
        Directionality.of(context),
      ),
    );
    _reset?.cancel();
    _reset = Timer(widget.resetAfter, () {
      if (mounted) setState(() => _phase = .idle);
    });
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = [widget.label, widget.copiedLabel, widget.failedLabel];
    final text = switch (_phase) {
      .idle => widget.label,
      .copied => widget.copiedLabel,
      .failed => widget.failedLabel,
    };

    return FortalButton(
      variant: widget.variant == .outline ? .surface : .ghost,
      size: .size1,
      label: text,
      enabled: widget.enabled,
      onPressed: () => unawaited(_copy()),
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.iconOnly ? widget.label : null,
      leadingIconBuilder: (context, spec, _) => _CopyGlyph(
        phase: _phase,
        pulse: _pulse,
        color: spec.color ?? const Color(0xFF000000),
      ),
      textBuilder: (context, spec, text) => widget.iconOnly
          ? const SizedBox.shrink()
          : Stack(
              alignment: Alignment.center,
              children: [
                for (final word in words)
                  Visibility(
                    visible: false,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: Text(word, style: spec.style, maxLines: 1),
                  ),
                FortalSwap(
                  motion: _wordSwap,
                  alignment: Alignment.center,
                  child: Text(
                    text,
                    key: ValueKey(text),
                    style: spec.style,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
      style: fortalCopyButtonStyle(
        variant: widget.variant,
        iconOnly: widget.iconOnly,
      ).merge(widget.style),
    );
  }
}

/// The copy button's overrides on the size-1 surface or ghost button: a 14px
/// corner, a hover that only mutes the fill, 50% when disabled, and for
/// [iconOnly] a 32px square with no padding or gap.
///
/// Under the theme's high contrast the outline border moves to gray 10, 3:1
/// on the page.
ButtonStyler fortalCopyButtonStyle({
  FortalCopyButtonVariant variant = .outline,
  bool iconOnly = false,
}) {
  final outline = variant == .outline;
  final ink = outline ? FortalTokens.gray12() : FortalTokens.gray11();
  final hovered = ButtonStyler()
      .color(FortalTokens.gray3())
      .decoration(BoxDecorationMix.create(boxShadow: Prop.value(const [])));
  final style = ButtonStyler()
      .borderRadius(.all(FortalTokens.radius4OrFull()))
      .onHovered(outline ? hovered : hovered._ink(FortalTokens.gray12()))
      .onPressed(outline ? hovered : hovered._ink(FortalTokens.gray12()))
      .onDisabled(
        ButtonStyler()
            ._ink(ink)
            .color(
              outline ? FortalTokens.gray2() : fortalClear(FortalTokens.gray3),
            )
            .wrap(.opacity(_disabledOpacity)),
      );
  final framed = outline
      ? style.containerEffects(
          .behindContent(fortalInsetSurface(strokes: [_frame()])),
        )
      : style;

  return iconOnly
      ? framed
            .padding(.all(0))
            .spacing(0)
            .minWidth(FortalTokens.controlHeight1())
            .mainAxisAlignment(.center)
      : framed;
}

extension on ButtonStyler {
  ButtonStyler _ink(Color color) => label(.color(color)).icon(.color(color));
}

const _disabledOpacity = 0.5;

/// The border, or gray 10 under the theme's high contrast.
final _frame = ContextToken<Color>(
  (context) => (FortalTheme.maybeOf(context)?.highContrast ?? false)
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

/// The new word rises 3px as it fades in after 40ms; the old one lifts 3px
/// as it fades out.
const _wordSwap = FortalSwapMotion(
  enter: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, offset: Offset(0, 3)),
    timing: FortalVisualTiming.all(
      FortalCurveTiming(
        FortalMotion.standard,
        FortalMotion.easeStandard,
        delay: Duration(milliseconds: 40),
      ),
    ),
  ),
  exit: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, offset: Offset(0, -3)),
    timing: FortalVisualTiming.all(FortalTiming.instant),
  ),
);

/// Glyphs grow from 0.7 on the snappy spring and fade over 100ms, with no
/// blur.
const _glyphSwap = FortalSwapMotion(
  enter: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, scale: 0.7),
    timing: FortalVisualTiming(
      opacity: FortalTiming.instant,
      transform: FortalTiming.snappy,
    ),
  ),
  exit: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, scale: 0.7),
    timing: FortalVisualTiming.all(FortalTiming.instant),
  ),
);

const _glyphSize = 16.0;

class _CopyGlyph extends StatelessWidget {
  const _CopyGlyph({
    required this.phase,
    required this.pulse,
    required this.color,
  });

  final FortalCopyPhase phase;
  final int pulse;

  /// The label's color, which the idle glyph takes.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final target = switch (phase) {
      .idle => color,
      .copied => FortalTokens.success.resolve(context),
      .failed => FortalTokens.error9.resolve(context),
    };

    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: target),
      duration: FortalMotion.fast,
      curve: FortalMotion.easeStandard,
      builder: (context, color, _) => SizedBox.square(
        dimension: _glyphSize,
        child: FortalSwap(
          motion: _glyphSwap,
          alignment: Alignment.center,
          child: KeyedSubtree(
            key: ValueKey((phase, phase == .copied ? pulse : 0)),
            child: switch (phase) {
              .idle => Icon(RemixIcons.copy, size: _glyphSize, color: color),
              .copied => FortalDrawnStroke(
                path: _tick,
                color: color ?? target,
                from: 0,
                size: _glyphSize,
                timing: const FortalCurveTiming(
                  FortalMotion.standard,
                  FortalMotion.easeStandard,
                  delay: Duration(milliseconds: 60),
                ),
              ),
              .failed => CustomPaint(
                size: const Size.square(_glyphSize),
                painter: _AlertMark(color ?? target),
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// The tick, in a 24-unit box.
final _tick = Path()
  ..moveTo(5, 12.5)
  ..lineTo(9.5, 17)
  ..lineTo(19, 7.5);

/// A circle with a bar and a dot below it, in a 24-unit box at stroke 2.
class _AlertMark extends CustomPainter {
  const _AlertMark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas
      ..save()
      ..scale(size.width / 24)
      ..drawCircle(const Offset(12, 12), 9, paint)
      ..drawLine(const Offset(12, 7.5), const Offset(12, 12.5), paint)
      ..drawLine(const Offset(12, 16.2), const Offset(12.01, 16.2), paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_AlertMark old) => old.color != color;
}
