// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spinner.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal Spinner recipe: three quarters of a thin ring in the
/// foreground color, one turn every 700ms, the same ring a loading button
/// draws.
class FortalSpinner extends StatelessWidget {
  const FortalSpinner({
    super.key,
    this.size = .size2,
    this.style = const SpinnerStyler.create(),
    this.semanticsLabel,
    this.semanticsValue,
  });

  final FortalSpinnerSize size;

  final SpinnerStyler style;

  final String? semanticsLabel;

  final String? semanticsValue;

  @override
  Widget build(BuildContext _) {
    return RemixSpinner(
      style: fortalSpinnerStyle(size: size, style: style),
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
    );
  }
}
