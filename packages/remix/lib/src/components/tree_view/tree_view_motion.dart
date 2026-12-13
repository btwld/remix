part of 'tree_view.dart';

/// Progress from 0 to 1 of [config], [seconds] after it starts. Configs that
/// are neither curves nor springs, and `null`, are done at once.
double _progressAt(AnimationConfig? config, double seconds) {
  switch (config) {
    case CurveAnimationConfig(:final duration, :final curve, :final delay):
      final start = delay.inMicroseconds / Duration.microsecondsPerSecond;
      final length = duration.inMicroseconds / Duration.microsecondsPerSecond;
      if (seconds <= start) return 0;
      if (length <= 0 || seconds >= start + length) return 1;
      return curve.transform((seconds - start) / length);
    case SpringAnimationConfig(:final spring):
      if (seconds <= 0) return 0;
      final simulation = SpringSimulation(spring, 0, 1, 0);
      return simulation.isDone(seconds) ? 1 : simulation.x(seconds);
    default:
      return 1;
  }
}

/// Seconds until [config] settles, capped at three.
double _settleSeconds(AnimationConfig? config) {
  switch (config) {
    case CurveAnimationConfig(:final duration, :final delay):
      return (duration + delay).inMicroseconds / Duration.microsecondsPerSecond;
    case SpringAnimationConfig(:final spring):
      final simulation = SpringSimulation(spring, 0, 1, 0);
      var seconds = 0.0;
      while (seconds < 3 && !simulation.isDone(seconds)) {
        seconds += 1 / 120;
      }
      return seconds;
    default:
      return 0;
  }
}

/// Drives [controller] from its current value to [target] along [config].
void _animateTo(
  AnimationController controller,
  double target,
  AnimationConfig? config, {
  required bool reduced,
}) {
  if (controller.value == target && !controller.isAnimating) return;
  switch (reduced ? null : config) {
    case CurveAnimationConfig(:final duration, :final curve)
        when duration > Duration.zero:
      controller.animateTo(target, duration: duration, curve: curve);
    case SpringAnimationConfig(:final spring):
      controller.animateWith(
        SpringSimulation(
          spring,
          controller.value,
          target,
          controller.velocity,
          snapToEnd: true,
        ),
      );
    default:
      controller.value = target;
  }
}

/// The disclosure glyph, turning a quarter turn toward the reading direction's
/// cross axis as its branch expands. Under right-to-left text it is mirrored
/// and turns the other way, so it still ends pointing down.
class _TreeDisclosure extends StatefulWidget {
  const _TreeDisclosure({
    required this.expanded,
    required this.motion,
    required this.reduced,
    required this.child,
  });

  final bool expanded;
  final AnimationConfig? motion;
  final bool reduced;
  final Widget child;

  @override
  State<_TreeDisclosure> createState() => _TreeDisclosureState();
}

class _TreeDisclosureState extends State<_TreeDisclosure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn;

  @override
  void initState() {
    super.initState();
    _turn = AnimationController.unbounded(
      vsync: this,
      value: widget.expanded ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(_TreeDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded != oldWidget.expanded ||
        widget.reduced != oldWidget.reduced) {
      _animateTo(
        _turn,
        widget.expanded ? 1 : 0,
        widget.motion,
        reduced: widget.reduced,
      );
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final glyph = rtl
        ? Transform.flip(flipX: true, child: widget.child)
        : widget.child;
    return AnimatedBuilder(
      animation: _turn,
      builder: (context, child) => Transform.rotate(
        angle: _turn.value * (rtl ? -math.pi / 2 : math.pi / 2),
        child: child,
      ),
      child: glyph,
    );
  }
}

/// The animation state of one branch's group of rows.
///
/// Rows listen to the chain of groups above them and follow the nearest one
/// that is moving, so rows of an already open sub-branch grow with the
/// branch that just opened.
class _TreeGroupMotion extends ChangeNotifier {
  _TreeGroupMotion(this.branch, this.parent, {required this.shown});

  final Object branch;
  final _TreeGroupMotion? parent;

  /// Whether the group's rows are shown: its branch is expanded and every
  /// group above it is shown.
  bool shown;

  /// Whether the group is moving, and in which direction.
  bool moving = false;
  bool entering = true;

  /// Seconds since the current move started.
  double elapsed = 0;

  /// The row height factor when the current move started, so a reversal
  /// continues from where the rows are.
  double startFactor = 0;

  _TreeGroupMotion? get nearestMoving {
    for (_TreeGroupMotion? group = this; group != null; group = group.parent) {
      if (group.moving) return group;
    }
    return null;
  }

  bool get chainShown {
    for (_TreeGroupMotion? group = this; group != null; group = group.parent) {
      if (!group.shown) return false;
    }
    return true;
  }

  Listenable get chain => Listenable.merge([
    for (_TreeGroupMotion? group = this; group != null; group = group.parent)
      group,
  ]);

  double sizeFactor(TreeViewRowMotion? motion) {
    if (!moving) return entering ? 1 : 0;
    final progress = _progressAt(motion?.size, elapsed);
    return entering
        ? startFactor + (1 - startFactor) * progress
        : startFactor * (1 - progress);
  }

  void notify() => notifyListeners();
}

class _TreeGroupScope extends InheritedWidget {
  const _TreeGroupScope({required this.motion, required super.child});

  final _TreeGroupMotion motion;

  static _TreeGroupMotion? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TreeGroupScope>()?.motion;

  @override
  bool updateShouldNotify(_TreeGroupScope oldWidget) =>
      motion != oldWidget.motion;
}

/// Wraps a branch's rows, keeps them painted while they leave, and drops them
/// once the branch has finished collapsing.
class _TreeGroupPresence extends StatefulWidget {
  const _TreeGroupPresence({
    required this.branch,
    required this.expanded,
    required this.shown,
    required this.motion,
    required this.reduced,
    required this.child,
  });

  final Object branch;

  /// Whether the caller's expanded set holds [branch]. Only changes of this
  /// animate; a group hidden by a collapsing ancestor rides along with it.
  final bool expanded;
  final bool shown;
  final TreeViewRowMotion? motion;
  final bool reduced;
  final Widget child;

  @override
  State<_TreeGroupPresence> createState() => _TreeGroupPresenceState();
}

class _TreeGroupPresenceState extends State<_TreeGroupPresence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  _TreeGroupMotion? _motion;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController.unbounded(vsync: this)..addListener(_tick);
  }

  double get _length {
    final motion = widget.motion;
    if (motion == null) return 0;
    final size = _settleSeconds(motion.size);
    if (!widget.expanded) return math.max(size, _settleSeconds(motion.exit));
    final stagger =
        motion.stagger.inMicroseconds /
        Duration.microsecondsPerSecond *
        motion.maxStaggerSteps;
    return math.max(
      math.max(size, _settleSeconds(motion.size) + stagger),
      _settleSeconds(motion.enter) + stagger,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final parent = _TreeGroupScope.maybeOf(context);
    if (_motion == null || _motion!.parent != parent) {
      final previous = _motion;
      _motion = _TreeGroupMotion(widget.branch, parent, shown: widget.shown)
        ..entering = widget.expanded
        ..moving = previous?.moving ?? false
        ..elapsed = previous?.elapsed ?? 0
        ..startFactor = previous?.startFactor ?? 0;
      if (previous != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      }
    }
  }

  @override
  void didUpdateWidget(_TreeGroupPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    final motion = _motion!..shown = widget.shown;
    if (widget.expanded == oldWidget.expanded) return;
    final factor = motion.sizeFactor(widget.motion);
    motion
      ..entering = widget.expanded
      ..startFactor = factor;
    final length = _length;
    if (widget.reduced || length <= 0) {
      _settle();
      return;
    }
    motion
      ..moving = true
      ..elapsed = 0;
    _clock
      ..value = 0
      ..animateTo(
        length,
        duration: Duration(microseconds: (length * 1e6).round()),
      ).whenCompleteOrCancel(() {
        if (mounted && _clock.value >= length) setState(_settle);
      });
  }

  void _tick() {
    final motion = _motion;
    if (motion == null || !motion.moving) return;
    motion
      ..elapsed = _clock.value
      ..notify();
  }

  void _settle() {
    _clock.stop();
    _motion!
      ..moving = false
      ..elapsed = 0
      ..notify();
  }

  @override
  void dispose() {
    _clock.dispose();
    _motion?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = _motion!;
    if (!widget.expanded && !motion.moving) return const SizedBox.shrink();
    return _TreeGroupScope(motion: motion, child: widget.child);
  }
}

const _minHeightFactor = 0.001;

/// Grows, fades, and slides one row with the nearest moving group above it.
class _TreeRowPresence extends StatelessWidget {
  const _TreeRowPresence({
    required this.group,
    required this.motion,
    required this.delaySteps,
    required this.child,
  });

  final _TreeGroupMotion group;
  final TreeViewRowMotion? motion;

  /// How many [TreeViewRowMotion.stagger] steps this row waits when its
  /// group enters, given the branch that opened.
  final int Function(Object openedBranch) delaySteps;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sign = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return ListenableBuilder(
      listenable: group.chain,
      child: child,
      builder: (context, child) {
        final moving = group.nearestMoving;
        final motion = this.motion;
        if (moving == null || motion == null) return child!;
        final factor = moving.sizeFactor(motion);
        final double opacity;
        final double offset;
        if (moving.entering) {
          final steps = math.min(
            delaySteps(moving.branch),
            motion.maxStaggerSteps,
          );
          final delayed =
              moving.elapsed -
              steps *
                  motion.stagger.inMicroseconds /
                  Duration.microsecondsPerSecond;
          opacity = _progressAt(motion.enter, delayed);
          offset = motion.enterOffset * (1 - _progressAt(motion.size, delayed));
        } else {
          final progress = _progressAt(motion.exit, moving.elapsed);
          opacity = 1 - progress;
          offset = motion.exitOffset * progress;
        }
        // A row never lays out to zero height while it moves: a branch whose
        // rows are all zero high has an empty semantics rect and drops out.
        return _PaintClip(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: factor.clamp(_minHeightFactor, 1.0),
            child: Transform.translate(
              offset: Offset(offset * sign, 0),
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                alwaysIncludeSemantics: true,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Clips painting to its size but not semantics, so a row that has not grown
/// yet keeps its node from the first frame, the way its opacity does.
class _PaintClip extends SingleChildRenderObjectWidget {
  const _PaintClip({required super.child});

  @override
  _RenderPaintClip createRenderObject(BuildContext context) =>
      _RenderPaintClip();
}

class _RenderPaintClip extends RenderProxyBox {
  final _layer = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    _layer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _layer.layer,
    );
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

/// Lets rows hand their render boxes to the selection fill above them.
final class _TreeSelectionRegistry {
  final Map<Object, _RenderTreeSelectionAnchor> _rows = {};
}

/// Marks one row's bounds for the selection fill. [active] is false while
/// the row is leaving, so the fill drops it at once.
class _TreeSelectionAnchor extends SingleChildRenderObjectWidget {
  const _TreeSelectionAnchor({
    required this.registry,
    required this.value,
    required this.active,
    required super.child,
  });

  final _TreeSelectionRegistry registry;
  final Object value;
  final bool active;

  @override
  _RenderTreeSelectionAnchor createRenderObject(BuildContext context) =>
      _RenderTreeSelectionAnchor(registry, value, active);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTreeSelectionAnchor renderObject,
  ) {
    renderObject.update(registry, value, active);
  }
}

class _RenderTreeSelectionAnchor extends RenderProxyBox {
  _RenderTreeSelectionAnchor(this._registry, this._value, this.active);

  _TreeSelectionRegistry _registry;
  Object _value;
  bool active;

  void update(_TreeSelectionRegistry registry, Object value, bool active) {
    this.active = active;
    if (registry == _registry && value == _value) return;
    if (attached) _unregister();
    _registry = registry;
    _value = value;
    if (attached) _registry._rows[_value] = this;
  }

  void _unregister() {
    if (identical(_registry._rows[_value], this)) {
      _registry._rows.remove(_value);
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _registry._rows[_value] = this;
  }

  @override
  void detach() {
    _unregister();
    super.detach();
  }
}

/// Paints the selection fill behind the rows, at the selected row's bounds.
///
/// The bounds are read each time the tree paints, so the fill follows a row
/// that moves while other rows grow or shrink. When the selection changes,
/// the fill moves from where it was painted last along [_TreeSelectionLayer]'s
/// motion.
class _TreeSelectionLayer extends StatefulWidget {
  const _TreeSelectionLayer({
    required this.registry,
    required this.selected,
    required this.fill,
    required this.motion,
    required this.reduced,
    required this.child,
  });

  final _TreeSelectionRegistry registry;
  final Object? selected;
  final BoxSpec? fill;
  final AnimationConfig? motion;
  final bool reduced;
  final Widget child;

  @override
  State<_TreeSelectionLayer> createState() => _TreeSelectionLayerState();
}

class _TreeSelectionLayerState extends State<_TreeSelectionLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glide;
  final GlobalKey _hostKey = GlobalKey();
  Rect? _from;

  @override
  void initState() {
    super.initState();
    _glide = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void didUpdateWidget(_TreeSelectionLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;
    final host =
        _hostKey.currentContext?.findRenderObject()
            as _RenderTreeSelectionHost?;
    _from = host?.lastPainted;
    if (_from == null) {
      _glide.value = 1;
      return;
    }
    _glide.value = 0;
    _animateTo(_glide, 1, widget.motion, reduced: widget.reduced);
  }

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fill = widget.fill;
    if (fill == null) return widget.child;
    return _TreeSelectionHost(
      key: _hostKey,
      registry: widget.registry,
      selected: widget.selected,
      decoration: fill.decoration,
      margin: fill.margin?.resolve(Directionality.of(context)),
      glide: _glide,
      from: _from,
      child: widget.child,
    );
  }
}

class _TreeSelectionHost extends SingleChildRenderObjectWidget {
  const _TreeSelectionHost({
    super.key,
    required this.registry,
    required this.selected,
    required this.decoration,
    required this.margin,
    required this.glide,
    required this.from,
    required super.child,
  });

  final _TreeSelectionRegistry registry;
  final Object? selected;
  final Decoration? decoration;
  final EdgeInsets? margin;
  final Animation<double> glide;
  final Rect? from;

  @override
  _RenderTreeSelectionHost createRenderObject(BuildContext context) =>
      _RenderTreeSelectionHost(
        registry: registry,
        selected: selected,
        decoration: decoration,
        margin: margin,
        glide: glide,
        from: from,
        configuration: createLocalImageConfiguration(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTreeSelectionHost renderObject,
  ) {
    renderObject
      ..registry = registry
      ..selected = selected
      ..decoration = decoration
      ..margin = margin
      ..glide = glide
      ..from = from
      ..configuration = createLocalImageConfiguration(context);
  }
}

class _RenderTreeSelectionHost extends RenderProxyBox {
  _RenderTreeSelectionHost({
    required this.registry,
    required Object? selected,
    required Decoration? decoration,
    required this.margin,
    required Animation<double> glide,
    required this.from,
    required this.configuration,
  }) : _selected = selected,
       _decoration = decoration,
       _glide = glide;

  _TreeSelectionRegistry registry;
  EdgeInsets? margin;
  Rect? from;
  ImageConfiguration configuration;

  /// Where the fill was painted last, in this box's coordinates.
  Rect? lastPainted;

  Object? _selected;
  set selected(Object? value) {
    if (_selected == value) return;
    _selected = value;
    markNeedsPaint();
  }

  Decoration? _decoration;
  BoxPainter? _painter;
  set decoration(Decoration? value) {
    if (_decoration == value) return;
    _decoration = value;
    _painter?.dispose();
    _painter = null;
    markNeedsPaint();
  }

  Animation<double> _glide;
  set glide(Animation<double> value) {
    if (_glide == value) return;
    if (attached) _glide.removeListener(markNeedsPaint);
    _glide = value;
    if (attached) _glide.addListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _glide.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _glide.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _painter?.dispose();
    super.dispose();
  }

  Rect? _target() {
    final row = registry._rows[_selected];
    if (row == null || !row.active || !row.attached || !row.hasSize) {
      return null;
    }
    var rect = MatrixUtils.transformRect(
      row.getTransformTo(this),
      Offset.zero & row.size,
    );
    final margin = this.margin;
    if (margin != null) rect = margin.deflateRect(rect);
    return rect;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final target = _target();
    final decoration = _decoration;
    if (target == null || decoration == null) {
      lastPainted = null;
    } else {
      final from = this.from;
      final t = _glide.value;
      final rect = from == null || t >= 1
          ? target
          : Rect.lerp(from, target, t)!;
      lastPainted = rect;
      _painter ??= decoration.createBoxPainter(markNeedsPaint);
      _painter!.paint(
        context.canvas,
        offset + rect.topLeft,
        configuration.copyWith(size: rect.size),
      );
    }
    super.paint(context, offset);
  }
}
