part of 'bottom_sheet.dart';

/// Resolved visual properties for a [RemixBottomSheet].
///
/// [closeButton] holds an *unresolved* style, which the sheet hands to its
/// composed [RemixIconButton] through Mix's `StyleProvider` inheritance, so
/// the button resolves it against its own hover, focus, and press states.
@MixableSpec(
  target: RemixBottomSheet.new,
  extraStylerMixins: [RemixBoxStylerMixin],
)
class BottomSheetSpec with _$BottomSheetSpec {
  /// The sheet's panel.
  @override
  @MixableField(forwardStyler: true)
  final StyleSpec<BoxSpec> container;

  @override
  @MixableField(setterType: RemixBoxEffectsMix)
  final RemixBoxEffectsSpec? containerEffects;

  /// The grabber bar, centred at the top of the sheet.
  ///
  /// It is drawn only and takes no input: the sheet does not drag.
  @override
  final StyleSpec<BoxSpec> handle;

  /// The row holding the title and description, with the close button at
  /// its end.
  @override
  final StyleSpec<FlexBoxSpec> header;

  @override
  final StyleSpec<TextSpec> title;

  @override
  final StyleSpec<TextSpec> description;

  /// A line along the bottom of the header, drawn over the body's first
  /// pixels so it takes no height.
  ///
  /// The sheet adds [WidgetState.scrolledUnder] while its body is scrolled
  /// away from the top, so a style can show the line only then (see
  /// `onScrolledUnder`).
  @override
  final StyleSpec<BoxSpec> divider;

  /// The box around the custom body, inside the scroll region.
  @override
  final StyleSpec<BoxSpec> body;

  /// Unresolved style inherited by the composed close button.
  @override
  final Style<IconButtonSpec>? closeButton;

  /// The sheet's least height, as a fraction of the height it is laid out
  /// in. Shorter content leaves space at the bottom of the panel.
  @override
  final double? minHeightFactor;

  /// The sheet's greatest height, as a fraction of the height it is laid
  /// out in. Taller content scrolls inside [body].
  @override
  final double? maxHeightFactor;

  const BottomSheetSpec({
    StyleSpec<BoxSpec>? container,
    this.containerEffects,
    StyleSpec<BoxSpec>? handle,
    StyleSpec<FlexBoxSpec>? header,
    StyleSpec<TextSpec>? title,
    StyleSpec<TextSpec>? description,
    StyleSpec<BoxSpec>? divider,
    StyleSpec<BoxSpec>? body,
    this.closeButton,
    this.minHeightFactor,
    this.maxHeightFactor,
  }) : container = container ?? const StyleSpec(spec: BoxSpec()),
       handle = handle ?? const StyleSpec(spec: BoxSpec()),
       header = header ?? const StyleSpec(spec: FlexBoxSpec()),
       title = title ?? const StyleSpec(spec: TextSpec()),
       description = description ?? const StyleSpec(spec: TextSpec()),
       divider = divider ?? const StyleSpec(spec: BoxSpec()),
       body = body ?? const StyleSpec(spec: BoxSpec());

  // Deliberate: route effects through lerpNullable so shadows/blends animate;
  // the generator's default snap-lerps unrecognized spec types.
  @override
  BottomSheetSpec lerp(BottomSheetSpec? other, double t) {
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
