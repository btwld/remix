part of 'tree_view.dart';

/// Resolved visual values for a [RemixTreeView].
///
/// [item] holds an *unresolved* style. Each row resolves it in its own state:
/// hovered, focused, selected, and disabled, plus the expanded and branch
/// variants of [TreeViewItemStyler].
@MixableSpec(extraStylerMixins: [RemixBoxStylerMixin])
class TreeViewSpec with _$TreeViewSpec {
  /// The frame around every row: background, border, radius, and padding.
  @override
  @MixableField(forwardStyler: true)
  final StyleSpec<BoxSpec> container;

  /// How far each level of depth moves a row's content toward the end edge.
  @override
  final double? indent;

  /// Unresolved style each row resolves in its own state.
  @override
  final Style<TreeViewItemSpec>? item;

  /// One fill shared by the rows that sits behind the selected row and
  /// glides to the next one when the selection changes.
  ///
  /// It takes the selected row's bounds, so `margin` insets it and the
  /// decoration draws it. `null`, the default, draws none and leaves each
  /// row's own selected style in charge. A row that is leaving drops it.
  @override
  final StyleSpec<BoxSpec>? selection;

  /// How [selection] moves between rows. Accepts [CurveAnimationConfig] or
  /// [SpringAnimationConfig]; any other config, or `null`, moves it at once.
  @override
  final AnimationConfig? selectionMotion;

  /// How a branch's disclosure glyph turns a quarter turn as it expands.
  /// Accepts [CurveAnimationConfig] or [SpringAnimationConfig]; any other
  /// config, or `null`, turns it at once.
  @override
  final AnimationConfig? disclosureMotion;

  /// How rows enter and leave when a branch expands or collapses. `null`
  /// shows and hides them at once.
  @override
  final TreeViewRowMotion? rowMotion;

  const TreeViewSpec({
    StyleSpec<BoxSpec>? container,
    this.indent,
    this.item,
    this.selection,
    this.selectionMotion,
    this.disclosureMotion,
    this.rowMotion,
  }) : container = container ?? const StyleSpec(spec: BoxSpec());
}

/// Resolved visual values for one row of a [RemixTreeView].
///
/// A row lays out its disclosure glyph, its icon, and its label in a line,
/// with the depth indent before the disclosure glyph. Leaves keep the empty
/// disclosure box so labels line up.
@MixableSpec(
  extraStylerMixins: [RemixBoxStylerMixin, LabelStyleMixin, IconStyleMixin],
)
class TreeViewItemSpec with _$TreeViewItemSpec {
  /// The row box: height, padding, radius, and fill.
  @override
  @MixableField(forwardStyler: true)
  final StyleSpec<BoxSpec> container;

  /// Outline and paint layers drawn around [container] without affecting
  /// layout, such as a focus ring.
  @override
  @MixableField(setterType: RemixBoxEffectsMix)
  final RemixBoxEffectsSpec? containerEffects;

  /// Gap between the disclosure glyph, the icon, and the label.
  @override
  final double? spacing;

  /// The disclosure glyph. Its size sets the width of the disclosure box,
  /// which leaves keep empty. Without an `icon`, a chevron is drawn.
  @override
  final StyleSpec<IconSpec> disclosure;

  /// The row icon. [RemixTreeNode.icon] wins over this spec's `icon`.
  @override
  final StyleSpec<IconSpec> icon;

  @override
  final StyleSpec<TextSpec> label;

  /// The vertical line beside rows below the first level, centered under the
  /// parent's disclosure glyph. Give it a width and a fill; its margin insets
  /// it from the row's top and bottom.
  @override
  final StyleSpec<BoxSpec> guide;

  const TreeViewItemSpec({
    StyleSpec<BoxSpec>? container,
    this.containerEffects,
    this.spacing,
    StyleSpec<IconSpec>? disclosure,
    StyleSpec<IconSpec>? icon,
    StyleSpec<TextSpec>? label,
    StyleSpec<BoxSpec>? guide,
  }) : container = container ?? const StyleSpec(spec: BoxSpec()),
       disclosure = disclosure ?? const StyleSpec(spec: IconSpec()),
       icon = icon ?? const StyleSpec(spec: IconSpec()),
       label = label ?? const StyleSpec(spec: TextSpec()),
       guide = guide ?? const StyleSpec(spec: BoxSpec());

  // Deliberate: route effects through lerpNullable so the focus ring fades;
  // the generator's default snap-lerps unrecognized spec types.
  @override
  TreeViewItemSpec lerp(TreeViewItemSpec? other, double t) {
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

/// How the rows of a [RemixTreeView] branch enter and leave.
///
/// When a branch expands, each new row grows from zero height on [size],
/// fades in on [enter], and slides from [enterOffset] to its place on [size].
/// The rows after the first wait [stagger] each, up to [maxStaggerSteps]
/// steps. When a branch collapses, its rows shrink on [size] and fade and
/// slide to [exitOffset] on [exit], all together. Offsets are logical pixels
/// along the reading direction; negative values point to the start edge.
@immutable
final class TreeViewRowMotion {
  const TreeViewRowMotion({
    this.size,
    this.enter,
    this.exit,
    this.enterOffset = 0,
    this.exitOffset = 0,
    this.stagger = Duration.zero,
    this.maxStaggerSteps = 7,
  }) : assert(maxStaggerSteps >= 0);

  /// Row height, both ways. [CurveAnimationConfig] or
  /// [SpringAnimationConfig]; `null` changes the height at once.
  final AnimationConfig? size;

  /// Opacity of entering rows. `null` shows them at once.
  final CurveAnimationConfig? enter;

  /// Opacity and slide of leaving rows. `null` hides them at once.
  final CurveAnimationConfig? exit;

  final double enterOffset;
  final double exitOffset;
  final Duration stagger;
  final int maxStaggerSteps;

  @override
  bool operator ==(Object other) =>
      other is TreeViewRowMotion &&
      other.size == size &&
      other.enter == enter &&
      other.exit == exit &&
      other.enterOffset == enterOffset &&
      other.exitOffset == exitOffset &&
      other.stagger == stagger &&
      other.maxStaggerSteps == maxStaggerSteps;

  @override
  int get hashCode => Object.hash(
    size,
    enter,
    exit,
    enterOffset,
    exitOffset,
    stagger,
    maxStaggerSteps,
  );
}
