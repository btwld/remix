part of 'resizable_panels.dart';

/// Resolved visual values for a [RemixResizablePanels].
///
/// [handle] holds an *unresolved* style. Each handle resolves it in its own
/// state: hovered, focused, pressed while a pointer holds or drags it, and
/// disabled, plus the collapsed variant of [ResizableHandleStyler].
@MixableSpec(extraStylerMixins: [RemixBoxStylerMixin])
class ResizablePanelsSpec with _$ResizablePanelsSpec {
  /// The frame around the panes: background, border, radius, and clip.
  @override
  @MixableField(forwardStyler: true)
  final StyleSpec<BoxSpec> container;

  /// Unresolved style each handle resolves in its own state.
  @override
  final Style<ResizableHandleSpec>? handle;

  /// The gap between two panes, which the handle's line fills. Defaults
  /// to 1.
  @override
  final double? handleExtent;

  /// The extent of each handle's pointer target, centred on its gap and
  /// overlapping both panes. Defaults to 24.
  @override
  final double? handleHitExtent;

  /// How panes glide to a new layout after a key press, an assistive action,
  /// or a change of the caller's sizes. A pointer drag never glides. Accepts
  /// [CurveAnimationConfig] or [SpringAnimationConfig]; a spring keeps the
  /// panes' velocity when it is retargeted. Any other config, or `null`,
  /// moves the panes at once.
  @override
  final AnimationConfig? resizeMotion;

  /// How panes glide when one of them hides or comes back. Same rules as
  /// [resizeMotion].
  @override
  final AnimationConfig? collapseMotion;

  const ResizablePanelsSpec({
    StyleSpec<BoxSpec>? container,
    this.handle,
    this.handleExtent,
    this.handleHitExtent,
    this.resizeMotion,
    this.collapseMotion,
  }) : container = container ?? const StyleSpec(spec: BoxSpec());
}

/// Resolved visual values for one handle of a [RemixResizablePanels].
///
/// The values describe the handle of a horizontal group: a vertical line.
/// A vertical group draws the same handle turned a quarter turn, so a recipe
/// styles one orientation.
@MixableSpec(extraStylerMixins: [RemixBoxStylerMixin])
class ResizableHandleSpec with _$ResizableHandleSpec {
  /// The line between the two panes. It fills the gap and runs the full
  /// length of the handle, so only its decoration matters.
  @override
  @MixableField(forwardStyler: true)
  final StyleSpec<BoxSpec> container;

  /// Outline and paint layers drawn around [container] without affecting
  /// layout, such as a focus ring.
  @override
  @MixableField(setterType: RemixBoxEffectsMix)
  final RemixBoxEffectsSpec? containerEffects;

  /// The grip centred on the line. Give it a size and a fill. It is not
  /// built while a neighboring pane is hidden.
  @override
  final StyleSpec<BoxSpec> grip;

  /// The tab shown beside the line while a neighboring pane is hidden. It
  /// sits over the shown pane, [restoreGap] away from the line.
  @override
  final StyleSpec<BoxSpec> restore;

  /// The distance between the line and [restore]. Keep the gap plus the
  /// tab's width inside the handle's pointer target.
  @override
  final double? restoreGap;

  /// The glyph inside [restore], pointing the way the pane comes back.
  /// Without an `icon`, a chevron is drawn.
  @override
  final StyleSpec<IconSpec> restoreIcon;

  const ResizableHandleSpec({
    StyleSpec<BoxSpec>? container,
    this.containerEffects,
    StyleSpec<BoxSpec>? grip,
    StyleSpec<BoxSpec>? restore,
    this.restoreGap,
    StyleSpec<IconSpec>? restoreIcon,
  }) : container = container ?? const StyleSpec(spec: BoxSpec()),
       grip = grip ?? const StyleSpec(spec: BoxSpec()),
       restore = restore ?? const StyleSpec(spec: BoxSpec()),
       restoreIcon = restoreIcon ?? const StyleSpec(spec: IconSpec());

  // Deliberate: route effects through lerpNullable so the focus ring fades;
  // the generator's default snap-lerps unrecognized spec types.
  @override
  ResizableHandleSpec lerp(ResizableHandleSpec? other, double t) {
    final generated = super.lerp(other, t);
    if (other == null) return generated;

    return generated.copyWith(
      containerEffects: RemixBoxEffectsSpec.lerpNullable(
        containerEffects,
        other.containerEffects,
        t,
      ),
    );
  }
}
