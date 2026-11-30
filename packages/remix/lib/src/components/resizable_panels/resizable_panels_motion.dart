part of 'resizable_panels.dart';

/// A curve as a [Simulation], so curves and springs drive panes the same way.
class _CurveSimulation extends Simulation {
  _CurveSimulation(this.from, this.to, this.duration, this.curve);

  final double from;
  final double to;
  final Duration duration;
  final Curve curve;

  double get _seconds =>
      duration.inMicroseconds / Duration.microsecondsPerSecond;

  @override
  double x(double time) => isDone(time)
      ? to
      : from + (to - from) * curve.transform((time / _seconds).clamp(0, 1));

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => time >= _seconds;
}

/// Every pane's share on its way to a target layout.
class _SizeGlide {
  _SizeGlide._(this._simulations, this.target);

  /// Starts at [from] with [velocity] and heads to [target] along [config].
  /// Returns null when [config] moves the panes at once.
  static _SizeGlide? start({
    required AnimationConfig? config,
    required List<double> from,
    required List<double> velocity,
    required List<double> target,
  }) {
    Simulation? simulate(int i) => switch (config) {
      CurveAnimationConfig(:final duration, :final curve)
          when duration > Duration.zero =>
        _CurveSimulation(from[i], target[i], duration, curve),
      SpringAnimationConfig(:final spring) => SpringSimulation(
        spring,
        from[i],
        target[i],
        velocity[i],
        snapToEnd: true,
        // Shares run from 0 to 1, so the default tolerance of a thousandth
        // would end the glide a visible pixel short on a wide group.
        tolerance: const Tolerance(distance: 1e-5, velocity: 1e-4),
      ),
      _ => null,
    };
    final simulations = [for (var i = 0; i < target.length; i++) ?simulate(i)];

    return simulations.length == target.length
        ? _SizeGlide._(simulations, target)
        : null;
  }

  final List<Simulation> _simulations;
  final List<double> target;

  List<double> at(double seconds) => [
    for (final simulation in _simulations) simulation.x(seconds),
  ];

  List<double> velocityAt(double seconds) => [
    for (final simulation in _simulations) simulation.dx(seconds),
  ];

  bool isDone(double seconds) =>
      _simulations.every((simulation) => simulation.isDone(seconds));
}
