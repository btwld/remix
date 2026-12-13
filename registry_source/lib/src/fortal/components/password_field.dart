import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';
import 'text_field.dart';

/// A text field for a password, with a button at its end that shows and
/// hides what was typed.
///
/// The field is a default [FortalTextField]: 40px tall, the surface fill in
/// a 1px strong border that inks under the pointer and while focused. The
/// toggle is a 30px button with a 14px corner, inset 4px from the top,
/// bottom and end inside the border, so the typed text runs up to it. Its
/// 18px eye is muted at rest and inks under the pointer and while the
/// password shows; a slash draws itself across the eye as the password
/// shows, cutting the outline beneath it, and undraws as it hides. The
/// toggle presses to 0.96.
///
/// Whether the password shows is the only state the field holds. The toggle
/// is named [showSemanticLabel] or [hideSemanticLabel] for what it will do;
/// the editor keeps its focus and selection on pointer activation. Showing
/// the password leaves suggestions, corrections and smart punctuation off.
///
/// ```dart
/// FortalPasswordField(label: 'Password', controller: password)
/// ```
class FortalPasswordField extends StatefulWidget {
  const FortalPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.error = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.showSemanticLabel = 'Show password',
    this.hideSemanticLabel = 'Hide password',
    this.style = const TextFieldStyler.create(),
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool error;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final String showSemanticLabel;
  final String hideSemanticLabel;

  /// Merges over the field's look.
  final TextFieldStyler style;

  @override
  State<FortalPasswordField> createState() => _FortalPasswordFieldState();
}

class _FortalPasswordFieldState extends State<FortalPasswordField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final inset =
        FortalTokens.space3.resolve(context) +
        FortalTokens.borderWidth1.resolve(context);
    final toggleInset =
        (FortalTokens.controlHeight2.resolve(context) - _toggleSize) / 2;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return FortalTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      label: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      error: widget.error,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      obscureText: !_shown,
      autocorrect: false,
      enableSuggestions: false,
      smartDashesType: .disabled,
      smartQuotesType: .disabled,
      enableIMEPersonalizedLearning: false,
      trailing: TextFieldTapRegion(
        child: RemixIconButton(
          icon: _eyeGlyph,
          semanticLabel: _shown
              ? widget.hideSemanticLabel
              : widget.showSemanticLabel,
          enabled: widget.enabled,
          onPressed: () => setState(() => _shown = !_shown),
          iconBuilder: (context, spec, _) => _Eye(
            slashed: _shown,
            color: spec.color ?? const Color(0xFF000000),
          ),
          style: fortalPasswordToggleStyle(shown: _shown),
        ),
      ),
      style: TextFieldStyler()
          .spacing(0)
          .container(
            BoxStyler().padding(
              EdgeInsetsMix(
                left: rtl ? toggleInset : inset,
                right: rtl ? inset : toggleInset,
                top: toggleInset,
                bottom: toggleInset,
              ),
            ),
          )
          .merge(widget.style),
    );
  }
}

/// The show and hide toggle: a 30px button, muted until hovered or while
/// the password [shown].
IconButtonStyler fortalPasswordToggleStyle({bool shown = false}) {
  final ink = FortalTokens.gray12();

  return IconButtonStyler()
      .animate(_fill)
      .size(_toggleSize, _toggleSize)
      .borderRadius(.all(FortalTokens.radius4OrFull()))
      .color(fortalClear(FortalTokens.gray3))
      .icon(.size(_eyeSize).color(shown ? ink : FortalTokens.gray10()))
      .scale(1)
      .onHovered(
        IconButtonStyler().color(FortalTokens.gray3()).icon(.color(ink)),
      )
      .onPressed(IconButtonStyler().scale(_pressedScale))
      .onFocusVisible(.containerEffects(fortalFocusOutline()))
      .onDisabled(
        IconButtonStyler()
            .color(fortalClear(FortalTokens.gray3))
            .scale(1)
            .containerEffects(.outline(.style(.none))),
      );
}

/// The toggle draws its own eye; this glyph only satisfies the button.
const _eyeGlyph = IconData(0x20);
const _toggleSize = 30.0;
const _eyeSize = 18.0;
const _pressedScale = 0.96;

final _fill = AnimationConfig.curve(
  duration: FortalMotion.fast,
  curve: FortalMotion.easeStandard,
);

/// One eye that a slash draws across, over 200ms, instead of two icons.
class _Eye extends StatelessWidget {
  const _Eye({required this.slashed, required this.color});

  final bool slashed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RemixReducedMotionBuilder(
      builder: (context, reduceMotion) => TweenAnimationBuilder<double>(
        tween: Tween(end: slashed ? 1 : 0),
        duration: reduceMotion ? Duration.zero : FortalMotion.standard,
        curve: FortalMotion.easeStandard,
        builder: (context, slash, _) => Center(
          child: SizedBox.square(
            dimension: _eyeSize,
            child: CustomPaint(
              painter: _EyePainter(color: color, slash: slash),
            ),
          ),
        ),
      ),
    );
  }
}

class _EyePainter extends CustomPainter {
  const _EyePainter({required this.color, required this.slash});

  final Color color;

  /// How much of the slash is drawn, 0 to 1.
  final double slash;

  static final _outline = Path()
    ..moveTo(2.062, 12.348)
    ..arcToPoint(const Offset(2.062, 11.652), radius: const Radius.circular(1))
    ..arcToPoint(
      const Offset(21.938, 11.652),
      radius: const Radius.circular(10.75),
    )
    ..arcToPoint(const Offset(21.938, 12.348), radius: const Radius.circular(1))
    ..arcToPoint(
      const Offset(2.062, 12.348),
      radius: const Radius.circular(10.75),
    )
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 3));

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final end = Offset(2 + 20 * slash, 2 + 20 * slash);
    canvas
      ..save()
      ..scale(size.width / 24)
      ..saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint())
      ..drawPath(_outline, stroke);
    if (slash > 0) {
      // The slash cuts a 5-unit gap through the outline beneath it.
      canvas.drawLine(
        const Offset(2, 2),
        end,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
    if (slash > 0) canvas.drawLine(const Offset(2, 2), end, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EyePainter old) =>
      old.color != color || old.slash != slash;
}
