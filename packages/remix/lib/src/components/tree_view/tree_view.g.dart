// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tree_view.dart';

// **************************************************************************
// SpecGenerator
// **************************************************************************

mixin _$TreeViewSpec implements Spec<TreeViewSpec>, Diagnosticable {
  StyleSpec<BoxSpec> get container;
  double? get indent;
  Style<TreeViewItemSpec>? get item;
  StyleSpec<BoxSpec>? get selection;
  AnimationConfig? get selectionMotion;
  AnimationConfig? get disclosureMotion;
  TreeViewRowMotion? get rowMotion;

  @override
  Type get type => TreeViewSpec;

  @override
  TreeViewSpec copyWith({
    StyleSpec<BoxSpec>? container,
    double? indent,
    Style<TreeViewItemSpec>? item,
    StyleSpec<BoxSpec>? selection,
    AnimationConfig? selectionMotion,
    AnimationConfig? disclosureMotion,
    TreeViewRowMotion? rowMotion,
  }) {
    return TreeViewSpec(
      container: container ?? this.container,
      indent: indent ?? this.indent,
      item: item ?? this.item,
      selection: selection ?? this.selection,
      selectionMotion: selectionMotion ?? this.selectionMotion,
      disclosureMotion: disclosureMotion ?? this.disclosureMotion,
      rowMotion: rowMotion ?? this.rowMotion,
    );
  }

  @override
  TreeViewSpec lerp(TreeViewSpec? other, double t) {
    return TreeViewSpec(
      container: container.lerp(other?.container, t),
      indent: MixOps.lerp(indent, other?.indent, t),
      item: MixOps.lerpSnap(item, other?.item, t),
      selection: selection?.lerp(other?.selection, t),
      selectionMotion: MixOps.lerpSnap(
        selectionMotion,
        other?.selectionMotion,
        t,
      ),
      disclosureMotion: MixOps.lerpSnap(
        disclosureMotion,
        other?.disclosureMotion,
        t,
      ),
      rowMotion: MixOps.lerpSnap(rowMotion, other?.rowMotion, t),
    );
  }

  @override
  List<Object?> get props => [
    container,
    indent,
    item,
    selection,
    selectionMotion,
    disclosureMotion,
    rowMotion,
  ];

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TreeViewSpec &&
            runtimeType == other.runtimeType &&
            propsEquals(props, other.props);
  }

  @override
  int get hashCode => propsHash(runtimeType, props);

  @override
  bool get stringify => true;

  @override
  Map<String, String> getDiff(Equatable other) {
    if (this == other) return const {};

    return propsDiff(props, other.props);
  }

  @override
  String toStringShort() => '$runtimeType';

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      toDiagnosticsNode(
        style: DiagnosticsTreeStyle.singleLine,
      ).toString(minLevel: minLevel);

  @override
  DiagnosticsNode toDiagnosticsNode({
    String? name,
    DiagnosticsTreeStyle? style,
  }) =>
      DiagnosticableNode<Diagnosticable>(name: name, value: this, style: style);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('container', container))
      ..add(DoubleProperty('indent', indent))
      ..add(DiagnosticsProperty('item', item))
      ..add(DiagnosticsProperty('selection', selection))
      ..add(DiagnosticsProperty('selectionMotion', selectionMotion))
      ..add(DiagnosticsProperty('disclosureMotion', disclosureMotion))
      ..add(DiagnosticsProperty('rowMotion', rowMotion));
  }
}

@Deprecated(
  'Rename to `_\$TreeViewSpec` and migrate the class declaration to `class TreeViewSpec with _\$TreeViewSpec`. The `_\$TreeViewSpecMethods` alias will be removed in mix_generator 3.0.',
)
typedef _$TreeViewSpecMethods = _$TreeViewSpec; // ignore: unused_element

mixin _$TreeViewItemSpec implements Spec<TreeViewItemSpec>, Diagnosticable {
  StyleSpec<BoxSpec> get container;
  RemixBoxEffectsSpec? get containerEffects;
  double? get spacing;
  StyleSpec<IconSpec> get disclosure;
  StyleSpec<IconSpec> get icon;
  StyleSpec<TextSpec> get label;
  StyleSpec<BoxSpec> get guide;

  @override
  Type get type => TreeViewItemSpec;

  @override
  TreeViewItemSpec copyWith({
    StyleSpec<BoxSpec>? container,
    RemixBoxEffectsSpec? containerEffects,
    double? spacing,
    StyleSpec<IconSpec>? disclosure,
    StyleSpec<IconSpec>? icon,
    StyleSpec<TextSpec>? label,
    StyleSpec<BoxSpec>? guide,
  }) {
    return TreeViewItemSpec(
      container: container ?? this.container,
      containerEffects: containerEffects ?? this.containerEffects,
      spacing: spacing ?? this.spacing,
      disclosure: disclosure ?? this.disclosure,
      icon: icon ?? this.icon,
      label: label ?? this.label,
      guide: guide ?? this.guide,
    );
  }

  @override
  TreeViewItemSpec lerp(TreeViewItemSpec? other, double t) {
    return TreeViewItemSpec(
      container: container.lerp(other?.container, t),
      containerEffects: MixOps.lerpSnap(
        containerEffects,
        other?.containerEffects,
        t,
      ),
      spacing: MixOps.lerp(spacing, other?.spacing, t),
      disclosure: disclosure.lerp(other?.disclosure, t),
      icon: icon.lerp(other?.icon, t),
      label: label.lerp(other?.label, t),
      guide: guide.lerp(other?.guide, t),
    );
  }

  @override
  List<Object?> get props => [
    container,
    containerEffects,
    spacing,
    disclosure,
    icon,
    label,
    guide,
  ];

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TreeViewItemSpec &&
            runtimeType == other.runtimeType &&
            propsEquals(props, other.props);
  }

  @override
  int get hashCode => propsHash(runtimeType, props);

  @override
  bool get stringify => true;

  @override
  Map<String, String> getDiff(Equatable other) {
    if (this == other) return const {};

    return propsDiff(props, other.props);
  }

  @override
  String toStringShort() => '$runtimeType';

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      toDiagnosticsNode(
        style: DiagnosticsTreeStyle.singleLine,
      ).toString(minLevel: minLevel);

  @override
  DiagnosticsNode toDiagnosticsNode({
    String? name,
    DiagnosticsTreeStyle? style,
  }) =>
      DiagnosticableNode<Diagnosticable>(name: name, value: this, style: style);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('container', container))
      ..add(DiagnosticsProperty('containerEffects', containerEffects))
      ..add(DoubleProperty('spacing', spacing))
      ..add(DiagnosticsProperty('disclosure', disclosure))
      ..add(DiagnosticsProperty('icon', icon))
      ..add(DiagnosticsProperty('label', label))
      ..add(DiagnosticsProperty('guide', guide));
  }
}

@Deprecated(
  'Rename to `_\$TreeViewItemSpec` and migrate the class declaration to `class TreeViewItemSpec with _\$TreeViewItemSpec`. The `_\$TreeViewItemSpecMethods` alias will be removed in mix_generator 3.0.',
)
typedef _$TreeViewItemSpecMethods = _$TreeViewItemSpec; // ignore: unused_element

// **************************************************************************
// SpecStylerGenerator
// **************************************************************************

class TreeViewStyler extends MixStyler<TreeViewStyler, TreeViewSpec>
    with RemixBoxStylerMixin<TreeViewStyler>
    implements StylerFieldMetadata {
  final Prop<StyleSpec<BoxSpec>>? $container;
  final Prop<double>? $indent;
  final Prop<Style<TreeViewItemSpec>>? $item;
  final Prop<StyleSpec<BoxSpec>>? $selection;
  final Prop<AnimationConfig>? $selectionMotion;
  final Prop<AnimationConfig>? $disclosureMotion;
  final Prop<TreeViewRowMotion>? $rowMotion;

  const TreeViewStyler.create({
    Prop<StyleSpec<BoxSpec>>? container,
    Prop<double>? indent,
    Prop<Style<TreeViewItemSpec>>? item,
    Prop<StyleSpec<BoxSpec>>? selection,
    Prop<AnimationConfig>? selectionMotion,
    Prop<AnimationConfig>? disclosureMotion,
    Prop<TreeViewRowMotion>? rowMotion,
    super.variants,
    super.modifier,
    super.animation,
  }) : $container = container,
       $indent = indent,
       $item = item,
       $selection = selection,
       $selectionMotion = selectionMotion,
       $disclosureMotion = disclosureMotion,
       $rowMotion = rowMotion;

  TreeViewStyler({
    BoxStyler? container,
    double? indent,
    Style<TreeViewItemSpec>? item,
    BoxStyler? selection,
    AnimationConfig? selectionMotion,
    AnimationConfig? disclosureMotion,
    TreeViewRowMotion? rowMotion,
    AnimationConfig? animation,
    WidgetModifierConfig? modifier,
    List<VariantStyle<TreeViewSpec>>? variants,
  }) : this.create(
         container: Prop.maybeMix(container),
         indent: Prop.maybe(indent),
         item: Prop.maybe(item),
         selection: Prop.maybeMix(selection),
         selectionMotion: Prop.maybe(selectionMotion),
         disclosureMotion: Prop.maybe(disclosureMotion),
         rowMotion: Prop.maybe(rowMotion),
         variants: variants,
         modifier: modifier,
         animation: animation,
       );

  factory TreeViewStyler.container(BoxStyler value) =>
      TreeViewStyler().container(value);
  factory TreeViewStyler.indent(double value) => TreeViewStyler().indent(value);
  factory TreeViewStyler.item(Style<TreeViewItemSpec> value) =>
      TreeViewStyler().item(value);
  factory TreeViewStyler.selection(BoxStyler value) =>
      TreeViewStyler().selection(value);
  factory TreeViewStyler.selectionMotion(AnimationConfig value) =>
      TreeViewStyler().selectionMotion(value);
  factory TreeViewStyler.disclosureMotion(AnimationConfig value) =>
      TreeViewStyler().disclosureMotion(value);
  factory TreeViewStyler.rowMotion(TreeViewRowMotion value) =>
      TreeViewStyler().rowMotion(value);
  factory TreeViewStyler.alignment(AlignmentGeometry value) =>
      TreeViewStyler().alignment(value);
  factory TreeViewStyler.padding(EdgeInsetsGeometryMix value) =>
      TreeViewStyler().padding(value);
  factory TreeViewStyler.margin(EdgeInsetsGeometryMix value) =>
      TreeViewStyler().margin(value);
  factory TreeViewStyler.constraints(BoxConstraintsMix value) =>
      TreeViewStyler().constraints(value);
  factory TreeViewStyler.decoration(DecorationMix value) =>
      TreeViewStyler().decoration(value);
  factory TreeViewStyler.foregroundDecoration(DecorationMix value) =>
      TreeViewStyler().foregroundDecoration(value);
  factory TreeViewStyler.clipBehavior(Clip value) =>
      TreeViewStyler().clipBehavior(value);
  factory TreeViewStyler.color(Color value) => TreeViewStyler().color(value);
  factory TreeViewStyler.gradient(GradientMix value) =>
      TreeViewStyler().gradient(value);
  factory TreeViewStyler.border(BoxBorderMix value) =>
      TreeViewStyler().border(value);
  factory TreeViewStyler.borderRadius(BorderRadiusGeometryMix value) =>
      TreeViewStyler().borderRadius(value);
  factory TreeViewStyler.elevation(ElevationShadow value) =>
      TreeViewStyler().elevation(value);
  factory TreeViewStyler.shadow(BoxShadowMix value) =>
      TreeViewStyler().shadow(value);
  factory TreeViewStyler.shadows(List<BoxShadowMix> value) =>
      TreeViewStyler().shadows(value);
  factory TreeViewStyler.width(double value) => TreeViewStyler().width(value);
  factory TreeViewStyler.height(double value) => TreeViewStyler().height(value);
  factory TreeViewStyler.size(double width, double height) =>
      TreeViewStyler().size(width, height);
  factory TreeViewStyler.minWidth(double value) =>
      TreeViewStyler().minWidth(value);
  factory TreeViewStyler.maxWidth(double value) =>
      TreeViewStyler().maxWidth(value);
  factory TreeViewStyler.minHeight(double value) =>
      TreeViewStyler().minHeight(value);
  factory TreeViewStyler.maxHeight(double value) =>
      TreeViewStyler().maxHeight(value);
  factory TreeViewStyler.scale(double scale, {Alignment alignment = .center}) =>
      TreeViewStyler().scale(scale, alignment: alignment);
  factory TreeViewStyler.rotate(
    double radians, {
    Alignment alignment = .center,
  }) => TreeViewStyler().rotate(radians, alignment: alignment);
  factory TreeViewStyler.translate(double x, double y, [double z = 0.0]) =>
      TreeViewStyler().translate(x, y, z);
  factory TreeViewStyler.skew(double skewX, double skewY) =>
      TreeViewStyler().skew(skewX, skewY);
  factory TreeViewStyler.textStyle(TextStyler value) =>
      TreeViewStyler().textStyle(value);
  factory TreeViewStyler.image(DecorationImageMix value) =>
      TreeViewStyler().image(value);
  factory TreeViewStyler.shape(ShapeBorderMix value) =>
      TreeViewStyler().shape(value);
  factory TreeViewStyler.backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => TreeViewStyler().backgroundImage(
    image,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory TreeViewStyler.backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => TreeViewStyler().backgroundImageUrl(
    url,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory TreeViewStyler.backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => TreeViewStyler().backgroundImageAsset(
    path,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory TreeViewStyler.linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewStyler().linearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewStyler.radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewStyler().radialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewStyler.sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewStyler().sweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewStyler.foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewStyler().foregroundLinearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewStyler.foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewStyler().foregroundRadialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewStyler.foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewStyler().foregroundSweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewStyler.transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) => TreeViewStyler().transform(value, alignment: alignment);
  factory TreeViewStyler.wrap(WidgetModifierConfig value) =>
      TreeViewStyler().wrap(value);

  TreeViewStyler alignment(AlignmentGeometry value) {
    return container(BoxStyler().alignment(value));
  }

  TreeViewStyler padding(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().padding(value));
  }

  TreeViewStyler margin(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().margin(value));
  }

  TreeViewStyler constraints(BoxConstraintsMix value) {
    return container(BoxStyler().constraints(value));
  }

  TreeViewStyler decoration(DecorationMix value) {
    return container(BoxStyler().decoration(value));
  }

  TreeViewStyler foregroundDecoration(DecorationMix value) {
    return container(BoxStyler().foregroundDecoration(value));
  }

  TreeViewStyler clipBehavior(Clip value) {
    return container(BoxStyler().clipBehavior(value));
  }

  TreeViewStyler color(Color value) {
    return container(BoxStyler().color(value));
  }

  TreeViewStyler gradient(GradientMix value) {
    return container(BoxStyler().gradient(value));
  }

  TreeViewStyler border(BoxBorderMix value) {
    return container(BoxStyler().border(value));
  }

  TreeViewStyler borderRadius(BorderRadiusGeometryMix value) {
    return container(BoxStyler().borderRadius(value));
  }

  TreeViewStyler elevation(ElevationShadow value) {
    return container(BoxStyler().elevation(value));
  }

  TreeViewStyler shadow(BoxShadowMix value) {
    return container(BoxStyler().shadow(value));
  }

  TreeViewStyler shadows(List<BoxShadowMix> value) {
    return container(BoxStyler().shadows(value));
  }

  TreeViewStyler width(double value) {
    return container(BoxStyler().width(value));
  }

  TreeViewStyler height(double value) {
    return container(BoxStyler().height(value));
  }

  TreeViewStyler size(double width, double height) {
    return container(BoxStyler().size(width, height));
  }

  TreeViewStyler minWidth(double value) {
    return container(BoxStyler().minWidth(value));
  }

  TreeViewStyler maxWidth(double value) {
    return container(BoxStyler().maxWidth(value));
  }

  TreeViewStyler minHeight(double value) {
    return container(BoxStyler().minHeight(value));
  }

  TreeViewStyler maxHeight(double value) {
    return container(BoxStyler().maxHeight(value));
  }

  TreeViewStyler scale(double scale, {Alignment alignment = .center}) {
    return container(BoxStyler().scale(scale, alignment: alignment));
  }

  TreeViewStyler rotate(double radians, {Alignment alignment = .center}) {
    return container(BoxStyler().rotate(radians, alignment: alignment));
  }

  TreeViewStyler translate(double x, double y, [double z = 0.0]) {
    return container(BoxStyler().translate(x, y, z));
  }

  TreeViewStyler skew(double skewX, double skewY) {
    return container(BoxStyler().skew(skewX, skewY));
  }

  TreeViewStyler textStyle(TextStyler value) {
    return container(BoxStyler().textStyle(value));
  }

  TreeViewStyler image(DecorationImageMix value) {
    return container(BoxStyler().image(value));
  }

  TreeViewStyler shape(ShapeBorderMix value) {
    return container(BoxStyler().shape(value));
  }

  TreeViewStyler backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      BoxStyler().backgroundImage(
        image,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  TreeViewStyler backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      BoxStyler().backgroundImageUrl(
        url,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  TreeViewStyler backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      BoxStyler().backgroundImageAsset(
        path,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  TreeViewStyler linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().linearGradient(
        colors: colors,
        stops: stops,
        begin: begin,
        end: end,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewStyler radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().radialGradient(
        colors: colors,
        stops: stops,
        center: center,
        radius: radius,
        focal: focal,
        focalRadius: focalRadius,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewStyler sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().sweepGradient(
        colors: colors,
        stops: stops,
        center: center,
        startAngle: startAngle,
        endAngle: endAngle,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewStyler foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().foregroundLinearGradient(
        colors: colors,
        stops: stops,
        begin: begin,
        end: end,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewStyler foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().foregroundRadialGradient(
        colors: colors,
        stops: stops,
        center: center,
        radius: radius,
        focal: focal,
        focalRadius: focalRadius,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewStyler foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().foregroundSweepGradient(
        colors: colors,
        stops: stops,
        center: center,
        startAngle: startAngle,
        endAngle: endAngle,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewStyler transform(Matrix4 value, {Alignment alignment = .center}) {
    return container(BoxStyler().transform(value, alignment: alignment));
  }

  @override
  Set<String> get $stylerFieldNames => const {
    'container',
    'indent',
    'item',
    'selection',
    'selectionMotion',
    'disclosureMotion',
    'rowMotion',
    'animation',
    'modifier',
    'variants',
  };

  /// Sets the container.
  TreeViewStyler container(BoxStyler value) {
    return merge(TreeViewStyler(container: value));
  }

  /// Sets the indent.
  TreeViewStyler indent(double value) {
    return merge(TreeViewStyler(indent: value));
  }

  /// Sets the item.
  TreeViewStyler item(Style<TreeViewItemSpec> value) {
    return merge(TreeViewStyler(item: value));
  }

  /// Sets the selection.
  TreeViewStyler selection(BoxStyler value) {
    return merge(TreeViewStyler(selection: value));
  }

  /// Sets the selectionMotion.
  TreeViewStyler selectionMotion(AnimationConfig value) {
    return merge(TreeViewStyler(selectionMotion: value));
  }

  /// Sets the disclosureMotion.
  TreeViewStyler disclosureMotion(AnimationConfig value) {
    return merge(TreeViewStyler(disclosureMotion: value));
  }

  /// Sets the rowMotion.
  TreeViewStyler rowMotion(TreeViewRowMotion value) {
    return merge(TreeViewStyler(rowMotion: value));
  }

  /// Sets the animation configuration.
  @override
  TreeViewStyler animate(AnimationConfig value) {
    return merge(TreeViewStyler(animation: value));
  }

  /// Sets the style variants.
  @override
  TreeViewStyler variants(List<VariantStyle<TreeViewSpec>> value) {
    return merge(TreeViewStyler(variants: value));
  }

  /// Wraps with a widget modifier.
  @override
  TreeViewStyler wrap(WidgetModifierConfig value) {
    return merge(TreeViewStyler(modifier: value));
  }

  /// Sets the widget modifier.
  TreeViewStyler modifier(WidgetModifierConfig value) {
    return merge(TreeViewStyler(modifier: value));
  }

  /// Merges with another [TreeViewStyler].
  @override
  TreeViewStyler merge(TreeViewStyler? other) {
    return TreeViewStyler.create(
      container: MixOps.merge($container, other?.$container),
      indent: MixOps.merge($indent, other?.$indent),
      item: MixOps.merge($item, other?.$item),
      selection: MixOps.merge($selection, other?.$selection),
      selectionMotion: MixOps.merge($selectionMotion, other?.$selectionMotion),
      disclosureMotion: MixOps.merge(
        $disclosureMotion,
        other?.$disclosureMotion,
      ),
      rowMotion: MixOps.merge($rowMotion, other?.$rowMotion),
      variants: MixOps.mergeVariants($variants, other?.$variants),
      modifier: MixOps.mergeModifier($modifier, other?.$modifier),
      animation: MixOps.mergeAnimation($animation, other?.$animation),
    );
  }

  /// Resolves to [StyleSpec<TreeViewSpec>] using [context].
  @override
  StyleSpec<TreeViewSpec> resolve(BuildContext context) {
    final spec = TreeViewSpec(
      container: MixOps.resolve(context, $container),
      indent: MixOps.resolve(context, $indent),
      item: MixOps.resolve(context, $item),
      selection: MixOps.resolve(context, $selection),
      selectionMotion: MixOps.resolve(context, $selectionMotion),
      disclosureMotion: MixOps.resolve(context, $disclosureMotion),
      rowMotion: MixOps.resolve(context, $rowMotion),
    );

    return StyleSpec(
      spec: spec,
      animation: $animation,
      widgetModifiers: $modifier?.resolve(context),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('container', $container))
      ..add(DiagnosticsProperty('indent', $indent))
      ..add(DiagnosticsProperty('item', $item))
      ..add(DiagnosticsProperty('selection', $selection))
      ..add(DiagnosticsProperty('selectionMotion', $selectionMotion))
      ..add(DiagnosticsProperty('disclosureMotion', $disclosureMotion))
      ..add(DiagnosticsProperty('rowMotion', $rowMotion));
  }

  @override
  List<Object?> get props => [
    $container,
    $indent,
    $item,
    $selection,
    $selectionMotion,
    $disclosureMotion,
    $rowMotion,
    $animation,
    $modifier,
    $variants,
  ];
}

class TreeViewItemStyler extends MixStyler<TreeViewItemStyler, TreeViewItemSpec>
    with
        RemixBoxStylerMixin<TreeViewItemStyler>,
        LabelStyleMixin<TreeViewItemStyler>,
        IconStyleMixin<TreeViewItemStyler>
    implements StylerFieldMetadata {
  final Prop<StyleSpec<BoxSpec>>? $container;
  final Prop<RemixBoxEffectsSpec>? $containerEffects;
  final Prop<double>? $spacing;
  final Prop<StyleSpec<IconSpec>>? $disclosure;
  final Prop<StyleSpec<IconSpec>>? $icon;
  final Prop<StyleSpec<TextSpec>>? $label;
  final Prop<StyleSpec<BoxSpec>>? $guide;

  const TreeViewItemStyler.create({
    Prop<StyleSpec<BoxSpec>>? container,
    Prop<RemixBoxEffectsSpec>? containerEffects,
    Prop<double>? spacing,
    Prop<StyleSpec<IconSpec>>? disclosure,
    Prop<StyleSpec<IconSpec>>? icon,
    Prop<StyleSpec<TextSpec>>? label,
    Prop<StyleSpec<BoxSpec>>? guide,
    super.variants,
    super.modifier,
    super.animation,
  }) : $container = container,
       $containerEffects = containerEffects,
       $spacing = spacing,
       $disclosure = disclosure,
       $icon = icon,
       $label = label,
       $guide = guide;

  TreeViewItemStyler({
    BoxStyler? container,
    RemixBoxEffectsMix? containerEffects,
    double? spacing,
    IconStyler? disclosure,
    IconStyler? icon,
    TextStyler? label,
    BoxStyler? guide,
    AnimationConfig? animation,
    WidgetModifierConfig? modifier,
    List<VariantStyle<TreeViewItemSpec>>? variants,
  }) : this.create(
         container: Prop.maybeMix(container),
         containerEffects: Prop.maybeMix(containerEffects),
         spacing: Prop.maybe(spacing),
         disclosure: Prop.maybeMix(disclosure),
         icon: Prop.maybeMix(icon),
         label: Prop.maybeMix(label),
         guide: Prop.maybeMix(guide),
         variants: variants,
         modifier: modifier,
         animation: animation,
       );

  factory TreeViewItemStyler.container(BoxStyler value) =>
      TreeViewItemStyler().container(value);
  factory TreeViewItemStyler.containerEffects(RemixBoxEffectsMix value) =>
      TreeViewItemStyler().containerEffects(value);
  factory TreeViewItemStyler.spacing(double value) =>
      TreeViewItemStyler().spacing(value);
  factory TreeViewItemStyler.disclosure(IconStyler value) =>
      TreeViewItemStyler().disclosure(value);
  factory TreeViewItemStyler.icon(IconStyler value) =>
      TreeViewItemStyler().icon(value);
  factory TreeViewItemStyler.label(TextStyler value) =>
      TreeViewItemStyler().label(value);
  factory TreeViewItemStyler.guide(BoxStyler value) =>
      TreeViewItemStyler().guide(value);
  factory TreeViewItemStyler.alignment(AlignmentGeometry value) =>
      TreeViewItemStyler().alignment(value);
  factory TreeViewItemStyler.padding(EdgeInsetsGeometryMix value) =>
      TreeViewItemStyler().padding(value);
  factory TreeViewItemStyler.margin(EdgeInsetsGeometryMix value) =>
      TreeViewItemStyler().margin(value);
  factory TreeViewItemStyler.constraints(BoxConstraintsMix value) =>
      TreeViewItemStyler().constraints(value);
  factory TreeViewItemStyler.decoration(DecorationMix value) =>
      TreeViewItemStyler().decoration(value);
  factory TreeViewItemStyler.foregroundDecoration(DecorationMix value) =>
      TreeViewItemStyler().foregroundDecoration(value);
  factory TreeViewItemStyler.clipBehavior(Clip value) =>
      TreeViewItemStyler().clipBehavior(value);
  factory TreeViewItemStyler.color(Color value) =>
      TreeViewItemStyler().color(value);
  factory TreeViewItemStyler.gradient(GradientMix value) =>
      TreeViewItemStyler().gradient(value);
  factory TreeViewItemStyler.border(BoxBorderMix value) =>
      TreeViewItemStyler().border(value);
  factory TreeViewItemStyler.borderRadius(BorderRadiusGeometryMix value) =>
      TreeViewItemStyler().borderRadius(value);
  factory TreeViewItemStyler.elevation(ElevationShadow value) =>
      TreeViewItemStyler().elevation(value);
  factory TreeViewItemStyler.shadow(BoxShadowMix value) =>
      TreeViewItemStyler().shadow(value);
  factory TreeViewItemStyler.shadows(List<BoxShadowMix> value) =>
      TreeViewItemStyler().shadows(value);
  factory TreeViewItemStyler.width(double value) =>
      TreeViewItemStyler().width(value);
  factory TreeViewItemStyler.height(double value) =>
      TreeViewItemStyler().height(value);
  factory TreeViewItemStyler.size(double width, double height) =>
      TreeViewItemStyler().size(width, height);
  factory TreeViewItemStyler.minWidth(double value) =>
      TreeViewItemStyler().minWidth(value);
  factory TreeViewItemStyler.maxWidth(double value) =>
      TreeViewItemStyler().maxWidth(value);
  factory TreeViewItemStyler.minHeight(double value) =>
      TreeViewItemStyler().minHeight(value);
  factory TreeViewItemStyler.maxHeight(double value) =>
      TreeViewItemStyler().maxHeight(value);
  factory TreeViewItemStyler.scale(
    double scale, {
    Alignment alignment = .center,
  }) => TreeViewItemStyler().scale(scale, alignment: alignment);
  factory TreeViewItemStyler.rotate(
    double radians, {
    Alignment alignment = .center,
  }) => TreeViewItemStyler().rotate(radians, alignment: alignment);
  factory TreeViewItemStyler.translate(double x, double y, [double z = 0.0]) =>
      TreeViewItemStyler().translate(x, y, z);
  factory TreeViewItemStyler.skew(double skewX, double skewY) =>
      TreeViewItemStyler().skew(skewX, skewY);
  factory TreeViewItemStyler.textStyle(TextStyler value) =>
      TreeViewItemStyler().textStyle(value);
  factory TreeViewItemStyler.image(DecorationImageMix value) =>
      TreeViewItemStyler().image(value);
  factory TreeViewItemStyler.shape(ShapeBorderMix value) =>
      TreeViewItemStyler().shape(value);
  factory TreeViewItemStyler.backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => TreeViewItemStyler().backgroundImage(
    image,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory TreeViewItemStyler.backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => TreeViewItemStyler().backgroundImageUrl(
    url,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory TreeViewItemStyler.backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => TreeViewItemStyler().backgroundImageAsset(
    path,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory TreeViewItemStyler.linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewItemStyler().linearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewItemStyler.radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewItemStyler().radialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewItemStyler.sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewItemStyler().sweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewItemStyler.foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewItemStyler().foregroundLinearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewItemStyler.foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewItemStyler().foregroundRadialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewItemStyler.foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => TreeViewItemStyler().foregroundSweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory TreeViewItemStyler.transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) => TreeViewItemStyler().transform(value, alignment: alignment);
  factory TreeViewItemStyler.wrap(WidgetModifierConfig value) =>
      TreeViewItemStyler().wrap(value);

  TreeViewItemStyler alignment(AlignmentGeometry value) {
    return container(BoxStyler().alignment(value));
  }

  TreeViewItemStyler padding(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().padding(value));
  }

  TreeViewItemStyler margin(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().margin(value));
  }

  TreeViewItemStyler constraints(BoxConstraintsMix value) {
    return container(BoxStyler().constraints(value));
  }

  TreeViewItemStyler decoration(DecorationMix value) {
    return container(BoxStyler().decoration(value));
  }

  TreeViewItemStyler foregroundDecoration(DecorationMix value) {
    return container(BoxStyler().foregroundDecoration(value));
  }

  TreeViewItemStyler clipBehavior(Clip value) {
    return container(BoxStyler().clipBehavior(value));
  }

  TreeViewItemStyler color(Color value) {
    return container(BoxStyler().color(value));
  }

  TreeViewItemStyler gradient(GradientMix value) {
    return container(BoxStyler().gradient(value));
  }

  TreeViewItemStyler border(BoxBorderMix value) {
    return container(BoxStyler().border(value));
  }

  TreeViewItemStyler borderRadius(BorderRadiusGeometryMix value) {
    return container(BoxStyler().borderRadius(value));
  }

  TreeViewItemStyler elevation(ElevationShadow value) {
    return container(BoxStyler().elevation(value));
  }

  TreeViewItemStyler shadow(BoxShadowMix value) {
    return container(BoxStyler().shadow(value));
  }

  TreeViewItemStyler shadows(List<BoxShadowMix> value) {
    return container(BoxStyler().shadows(value));
  }

  TreeViewItemStyler width(double value) {
    return container(BoxStyler().width(value));
  }

  TreeViewItemStyler height(double value) {
    return container(BoxStyler().height(value));
  }

  TreeViewItemStyler size(double width, double height) {
    return container(BoxStyler().size(width, height));
  }

  TreeViewItemStyler minWidth(double value) {
    return container(BoxStyler().minWidth(value));
  }

  TreeViewItemStyler maxWidth(double value) {
    return container(BoxStyler().maxWidth(value));
  }

  TreeViewItemStyler minHeight(double value) {
    return container(BoxStyler().minHeight(value));
  }

  TreeViewItemStyler maxHeight(double value) {
    return container(BoxStyler().maxHeight(value));
  }

  TreeViewItemStyler scale(double scale, {Alignment alignment = .center}) {
    return container(BoxStyler().scale(scale, alignment: alignment));
  }

  TreeViewItemStyler rotate(double radians, {Alignment alignment = .center}) {
    return container(BoxStyler().rotate(radians, alignment: alignment));
  }

  TreeViewItemStyler translate(double x, double y, [double z = 0.0]) {
    return container(BoxStyler().translate(x, y, z));
  }

  TreeViewItemStyler skew(double skewX, double skewY) {
    return container(BoxStyler().skew(skewX, skewY));
  }

  TreeViewItemStyler textStyle(TextStyler value) {
    return container(BoxStyler().textStyle(value));
  }

  TreeViewItemStyler image(DecorationImageMix value) {
    return container(BoxStyler().image(value));
  }

  TreeViewItemStyler shape(ShapeBorderMix value) {
    return container(BoxStyler().shape(value));
  }

  TreeViewItemStyler backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      BoxStyler().backgroundImage(
        image,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  TreeViewItemStyler backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      BoxStyler().backgroundImageUrl(
        url,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  TreeViewItemStyler backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      BoxStyler().backgroundImageAsset(
        path,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  TreeViewItemStyler linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().linearGradient(
        colors: colors,
        stops: stops,
        begin: begin,
        end: end,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewItemStyler radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().radialGradient(
        colors: colors,
        stops: stops,
        center: center,
        radius: radius,
        focal: focal,
        focalRadius: focalRadius,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewItemStyler sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().sweepGradient(
        colors: colors,
        stops: stops,
        center: center,
        startAngle: startAngle,
        endAngle: endAngle,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewItemStyler foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().foregroundLinearGradient(
        colors: colors,
        stops: stops,
        begin: begin,
        end: end,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewItemStyler foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().foregroundRadialGradient(
        colors: colors,
        stops: stops,
        center: center,
        radius: radius,
        focal: focal,
        focalRadius: focalRadius,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewItemStyler foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      BoxStyler().foregroundSweepGradient(
        colors: colors,
        stops: stops,
        center: center,
        startAngle: startAngle,
        endAngle: endAngle,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  TreeViewItemStyler transform(Matrix4 value, {Alignment alignment = .center}) {
    return container(BoxStyler().transform(value, alignment: alignment));
  }

  @override
  Set<String> get $stylerFieldNames => const {
    'container',
    'containerEffects',
    'spacing',
    'disclosure',
    'icon',
    'label',
    'guide',
    'animation',
    'modifier',
    'variants',
  };

  /// Sets the container.
  TreeViewItemStyler container(BoxStyler value) {
    return merge(TreeViewItemStyler(container: value));
  }

  /// Sets the containerEffects.
  TreeViewItemStyler containerEffects(RemixBoxEffectsMix value) {
    return merge(TreeViewItemStyler(containerEffects: value));
  }

  /// Sets the spacing.
  TreeViewItemStyler spacing(double value) {
    return merge(TreeViewItemStyler(spacing: value));
  }

  /// Sets the disclosure.
  TreeViewItemStyler disclosure(IconStyler value) {
    return merge(TreeViewItemStyler(disclosure: value));
  }

  /// Sets the icon.
  @override
  TreeViewItemStyler icon(IconStyler value) {
    return merge(TreeViewItemStyler(icon: value));
  }

  /// Sets the label.
  @override
  TreeViewItemStyler label(TextStyler value) {
    return merge(TreeViewItemStyler(label: value));
  }

  /// Sets the guide.
  TreeViewItemStyler guide(BoxStyler value) {
    return merge(TreeViewItemStyler(guide: value));
  }

  /// Sets the animation configuration.
  @override
  TreeViewItemStyler animate(AnimationConfig value) {
    return merge(TreeViewItemStyler(animation: value));
  }

  /// Sets the style variants.
  @override
  TreeViewItemStyler variants(List<VariantStyle<TreeViewItemSpec>> value) {
    return merge(TreeViewItemStyler(variants: value));
  }

  /// Wraps with a widget modifier.
  @override
  TreeViewItemStyler wrap(WidgetModifierConfig value) {
    return merge(TreeViewItemStyler(modifier: value));
  }

  /// Sets the widget modifier.
  TreeViewItemStyler modifier(WidgetModifierConfig value) {
    return merge(TreeViewItemStyler(modifier: value));
  }

  /// Merges with another [TreeViewItemStyler].
  @override
  TreeViewItemStyler merge(TreeViewItemStyler? other) {
    return TreeViewItemStyler.create(
      container: MixOps.merge($container, other?.$container),
      containerEffects: MixOps.merge(
        $containerEffects,
        other?.$containerEffects,
      ),
      spacing: MixOps.merge($spacing, other?.$spacing),
      disclosure: MixOps.merge($disclosure, other?.$disclosure),
      icon: MixOps.merge($icon, other?.$icon),
      label: MixOps.merge($label, other?.$label),
      guide: MixOps.merge($guide, other?.$guide),
      variants: MixOps.mergeVariants($variants, other?.$variants),
      modifier: MixOps.mergeModifier($modifier, other?.$modifier),
      animation: MixOps.mergeAnimation($animation, other?.$animation),
    );
  }

  /// Resolves to [StyleSpec<TreeViewItemSpec>] using [context].
  @override
  StyleSpec<TreeViewItemSpec> resolve(BuildContext context) {
    final spec = TreeViewItemSpec(
      container: MixOps.resolve(context, $container),
      containerEffects: MixOps.resolve(context, $containerEffects),
      spacing: MixOps.resolve(context, $spacing),
      disclosure: MixOps.resolve(context, $disclosure),
      icon: MixOps.resolve(context, $icon),
      label: MixOps.resolve(context, $label),
      guide: MixOps.resolve(context, $guide),
    );

    return StyleSpec(
      spec: spec,
      animation: $animation,
      widgetModifiers: $modifier?.resolve(context),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('container', $container))
      ..add(DiagnosticsProperty('containerEffects', $containerEffects))
      ..add(DiagnosticsProperty('spacing', $spacing))
      ..add(DiagnosticsProperty('disclosure', $disclosure))
      ..add(DiagnosticsProperty('icon', $icon))
      ..add(DiagnosticsProperty('label', $label))
      ..add(DiagnosticsProperty('guide', $guide));
  }

  @override
  List<Object?> get props => [
    $container,
    $containerEffects,
    $spacing,
    $disclosure,
    $icon,
    $label,
    $guide,
    $animation,
    $modifier,
    $variants,
  ];
}
