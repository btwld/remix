// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bottom_sheet.dart';

// **************************************************************************
// SpecGenerator
// **************************************************************************

mixin _$BottomSheetSpec implements Spec<BottomSheetSpec>, Diagnosticable {
  StyleSpec<BoxSpec> get container;
  RemixBoxEffectsSpec? get containerEffects;
  StyleSpec<BoxSpec> get handle;
  StyleSpec<FlexBoxSpec> get header;
  StyleSpec<TextSpec> get title;
  StyleSpec<TextSpec> get description;
  StyleSpec<BoxSpec> get divider;
  StyleSpec<BoxSpec> get body;
  Style<IconButtonSpec>? get closeButton;
  double? get minHeightFactor;
  double? get maxHeightFactor;

  @override
  Type get type => BottomSheetSpec;

  @override
  BottomSheetSpec copyWith({
    StyleSpec<BoxSpec>? container,
    RemixBoxEffectsSpec? containerEffects,
    StyleSpec<BoxSpec>? handle,
    StyleSpec<FlexBoxSpec>? header,
    StyleSpec<TextSpec>? title,
    StyleSpec<TextSpec>? description,
    StyleSpec<BoxSpec>? divider,
    StyleSpec<BoxSpec>? body,
    Style<IconButtonSpec>? closeButton,
    double? minHeightFactor,
    double? maxHeightFactor,
  }) {
    return BottomSheetSpec(
      container: container ?? this.container,
      containerEffects: containerEffects ?? this.containerEffects,
      handle: handle ?? this.handle,
      header: header ?? this.header,
      title: title ?? this.title,
      description: description ?? this.description,
      divider: divider ?? this.divider,
      body: body ?? this.body,
      closeButton: closeButton ?? this.closeButton,
      minHeightFactor: minHeightFactor ?? this.minHeightFactor,
      maxHeightFactor: maxHeightFactor ?? this.maxHeightFactor,
    );
  }

  @override
  BottomSheetSpec lerp(BottomSheetSpec? other, double t) {
    return BottomSheetSpec(
      container: container.lerp(other?.container, t),
      containerEffects: MixOps.lerpSnap(
        containerEffects,
        other?.containerEffects,
        t,
      ),
      handle: handle.lerp(other?.handle, t),
      header: header.lerp(other?.header, t),
      title: title.lerp(other?.title, t),
      description: description.lerp(other?.description, t),
      divider: divider.lerp(other?.divider, t),
      body: body.lerp(other?.body, t),
      closeButton: MixOps.lerpSnap(closeButton, other?.closeButton, t),
      minHeightFactor: MixOps.lerp(minHeightFactor, other?.minHeightFactor, t),
      maxHeightFactor: MixOps.lerp(maxHeightFactor, other?.maxHeightFactor, t),
    );
  }

  @override
  List<Object?> get props => [
    container,
    containerEffects,
    handle,
    header,
    title,
    description,
    divider,
    body,
    closeButton,
    minHeightFactor,
    maxHeightFactor,
  ];

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BottomSheetSpec &&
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
      ..add(DiagnosticsProperty('handle', handle))
      ..add(DiagnosticsProperty('header', header))
      ..add(DiagnosticsProperty('title', title))
      ..add(DiagnosticsProperty('description', description))
      ..add(DiagnosticsProperty('divider', divider))
      ..add(DiagnosticsProperty('body', body))
      ..add(DiagnosticsProperty('closeButton', closeButton))
      ..add(DoubleProperty('minHeightFactor', minHeightFactor))
      ..add(DoubleProperty('maxHeightFactor', maxHeightFactor));
  }
}

@Deprecated(
  'Rename to `_\$BottomSheetSpec` and migrate the class declaration to `class BottomSheetSpec with _\$BottomSheetSpec`. The `_\$BottomSheetSpecMethods` alias will be removed in mix_generator 3.0.',
)
typedef _$BottomSheetSpecMethods = _$BottomSheetSpec; // ignore: unused_element

// **************************************************************************
// SpecStylerGenerator
// **************************************************************************

class BottomSheetStyler extends MixStyler<BottomSheetStyler, BottomSheetSpec>
    with RemixBoxStylerMixin<BottomSheetStyler>
    implements StylerFieldMetadata {
  final Prop<StyleSpec<BoxSpec>>? $container;
  final Prop<RemixBoxEffectsSpec>? $containerEffects;
  final Prop<StyleSpec<BoxSpec>>? $handle;
  final Prop<StyleSpec<FlexBoxSpec>>? $header;
  final Prop<StyleSpec<TextSpec>>? $title;
  final Prop<StyleSpec<TextSpec>>? $description;
  final Prop<StyleSpec<BoxSpec>>? $divider;
  final Prop<StyleSpec<BoxSpec>>? $body;
  final Prop<Style<IconButtonSpec>>? $closeButton;
  final Prop<double>? $minHeightFactor;
  final Prop<double>? $maxHeightFactor;

  const BottomSheetStyler.create({
    Prop<StyleSpec<BoxSpec>>? container,
    Prop<RemixBoxEffectsSpec>? containerEffects,
    Prop<StyleSpec<BoxSpec>>? handle,
    Prop<StyleSpec<FlexBoxSpec>>? header,
    Prop<StyleSpec<TextSpec>>? title,
    Prop<StyleSpec<TextSpec>>? description,
    Prop<StyleSpec<BoxSpec>>? divider,
    Prop<StyleSpec<BoxSpec>>? body,
    Prop<Style<IconButtonSpec>>? closeButton,
    Prop<double>? minHeightFactor,
    Prop<double>? maxHeightFactor,
    super.variants,
    super.modifier,
    super.animation,
  }) : $container = container,
       $containerEffects = containerEffects,
       $handle = handle,
       $header = header,
       $title = title,
       $description = description,
       $divider = divider,
       $body = body,
       $closeButton = closeButton,
       $minHeightFactor = minHeightFactor,
       $maxHeightFactor = maxHeightFactor;

  BottomSheetStyler({
    BoxStyler? container,
    RemixBoxEffectsMix? containerEffects,
    BoxStyler? handle,
    FlexBoxStyler? header,
    TextStyler? title,
    TextStyler? description,
    BoxStyler? divider,
    BoxStyler? body,
    Style<IconButtonSpec>? closeButton,
    double? minHeightFactor,
    double? maxHeightFactor,
    AnimationConfig? animation,
    WidgetModifierConfig? modifier,
    List<VariantStyle<BottomSheetSpec>>? variants,
  }) : this.create(
         container: Prop.maybeMix(container),
         containerEffects: Prop.maybeMix(containerEffects),
         handle: Prop.maybeMix(handle),
         header: Prop.maybeMix(header),
         title: Prop.maybeMix(title),
         description: Prop.maybeMix(description),
         divider: Prop.maybeMix(divider),
         body: Prop.maybeMix(body),
         closeButton: Prop.maybe(closeButton),
         minHeightFactor: Prop.maybe(minHeightFactor),
         maxHeightFactor: Prop.maybe(maxHeightFactor),
         variants: variants,
         modifier: modifier,
         animation: animation,
       );

  factory BottomSheetStyler.container(BoxStyler value) =>
      BottomSheetStyler().container(value);
  factory BottomSheetStyler.containerEffects(RemixBoxEffectsMix value) =>
      BottomSheetStyler().containerEffects(value);
  factory BottomSheetStyler.handle(BoxStyler value) =>
      BottomSheetStyler().handle(value);
  factory BottomSheetStyler.header(FlexBoxStyler value) =>
      BottomSheetStyler().header(value);
  factory BottomSheetStyler.title(TextStyler value) =>
      BottomSheetStyler().title(value);
  factory BottomSheetStyler.description(TextStyler value) =>
      BottomSheetStyler().description(value);
  factory BottomSheetStyler.divider(BoxStyler value) =>
      BottomSheetStyler().divider(value);
  factory BottomSheetStyler.body(BoxStyler value) =>
      BottomSheetStyler().body(value);
  factory BottomSheetStyler.closeButton(Style<IconButtonSpec> value) =>
      BottomSheetStyler().closeButton(value);
  factory BottomSheetStyler.minHeightFactor(double value) =>
      BottomSheetStyler().minHeightFactor(value);
  factory BottomSheetStyler.maxHeightFactor(double value) =>
      BottomSheetStyler().maxHeightFactor(value);
  factory BottomSheetStyler.alignment(AlignmentGeometry value) =>
      BottomSheetStyler().alignment(value);
  factory BottomSheetStyler.padding(EdgeInsetsGeometryMix value) =>
      BottomSheetStyler().padding(value);
  factory BottomSheetStyler.margin(EdgeInsetsGeometryMix value) =>
      BottomSheetStyler().margin(value);
  factory BottomSheetStyler.constraints(BoxConstraintsMix value) =>
      BottomSheetStyler().constraints(value);
  factory BottomSheetStyler.decoration(DecorationMix value) =>
      BottomSheetStyler().decoration(value);
  factory BottomSheetStyler.foregroundDecoration(DecorationMix value) =>
      BottomSheetStyler().foregroundDecoration(value);
  factory BottomSheetStyler.clipBehavior(Clip value) =>
      BottomSheetStyler().clipBehavior(value);
  factory BottomSheetStyler.color(Color value) =>
      BottomSheetStyler().color(value);
  factory BottomSheetStyler.gradient(GradientMix value) =>
      BottomSheetStyler().gradient(value);
  factory BottomSheetStyler.border(BoxBorderMix value) =>
      BottomSheetStyler().border(value);
  factory BottomSheetStyler.borderRadius(BorderRadiusGeometryMix value) =>
      BottomSheetStyler().borderRadius(value);
  factory BottomSheetStyler.elevation(ElevationShadow value) =>
      BottomSheetStyler().elevation(value);
  factory BottomSheetStyler.shadow(BoxShadowMix value) =>
      BottomSheetStyler().shadow(value);
  factory BottomSheetStyler.shadows(List<BoxShadowMix> value) =>
      BottomSheetStyler().shadows(value);
  factory BottomSheetStyler.width(double value) =>
      BottomSheetStyler().width(value);
  factory BottomSheetStyler.height(double value) =>
      BottomSheetStyler().height(value);
  factory BottomSheetStyler.size(double width, double height) =>
      BottomSheetStyler().size(width, height);
  factory BottomSheetStyler.minWidth(double value) =>
      BottomSheetStyler().minWidth(value);
  factory BottomSheetStyler.maxWidth(double value) =>
      BottomSheetStyler().maxWidth(value);
  factory BottomSheetStyler.minHeight(double value) =>
      BottomSheetStyler().minHeight(value);
  factory BottomSheetStyler.maxHeight(double value) =>
      BottomSheetStyler().maxHeight(value);
  factory BottomSheetStyler.scale(
    double scale, {
    Alignment alignment = .center,
  }) => BottomSheetStyler().scale(scale, alignment: alignment);
  factory BottomSheetStyler.rotate(
    double radians, {
    Alignment alignment = .center,
  }) => BottomSheetStyler().rotate(radians, alignment: alignment);
  factory BottomSheetStyler.translate(double x, double y, [double z = 0.0]) =>
      BottomSheetStyler().translate(x, y, z);
  factory BottomSheetStyler.skew(double skewX, double skewY) =>
      BottomSheetStyler().skew(skewX, skewY);
  factory BottomSheetStyler.textStyle(TextStyler value) =>
      BottomSheetStyler().textStyle(value);
  factory BottomSheetStyler.image(DecorationImageMix value) =>
      BottomSheetStyler().image(value);
  factory BottomSheetStyler.shape(ShapeBorderMix value) =>
      BottomSheetStyler().shape(value);
  factory BottomSheetStyler.backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => BottomSheetStyler().backgroundImage(
    image,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory BottomSheetStyler.backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => BottomSheetStyler().backgroundImageUrl(
    url,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory BottomSheetStyler.backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => BottomSheetStyler().backgroundImageAsset(
    path,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory BottomSheetStyler.linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => BottomSheetStyler().linearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory BottomSheetStyler.radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => BottomSheetStyler().radialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory BottomSheetStyler.sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => BottomSheetStyler().sweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory BottomSheetStyler.foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => BottomSheetStyler().foregroundLinearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory BottomSheetStyler.foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => BottomSheetStyler().foregroundRadialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory BottomSheetStyler.foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => BottomSheetStyler().foregroundSweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory BottomSheetStyler.transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) => BottomSheetStyler().transform(value, alignment: alignment);
  factory BottomSheetStyler.wrap(WidgetModifierConfig value) =>
      BottomSheetStyler().wrap(value);

  BottomSheetStyler alignment(AlignmentGeometry value) {
    return container(BoxStyler().alignment(value));
  }

  BottomSheetStyler padding(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().padding(value));
  }

  BottomSheetStyler margin(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().margin(value));
  }

  BottomSheetStyler constraints(BoxConstraintsMix value) {
    return container(BoxStyler().constraints(value));
  }

  BottomSheetStyler decoration(DecorationMix value) {
    return container(BoxStyler().decoration(value));
  }

  BottomSheetStyler foregroundDecoration(DecorationMix value) {
    return container(BoxStyler().foregroundDecoration(value));
  }

  BottomSheetStyler clipBehavior(Clip value) {
    return container(BoxStyler().clipBehavior(value));
  }

  BottomSheetStyler color(Color value) {
    return container(BoxStyler().color(value));
  }

  BottomSheetStyler gradient(GradientMix value) {
    return container(BoxStyler().gradient(value));
  }

  BottomSheetStyler border(BoxBorderMix value) {
    return container(BoxStyler().border(value));
  }

  BottomSheetStyler borderRadius(BorderRadiusGeometryMix value) {
    return container(BoxStyler().borderRadius(value));
  }

  BottomSheetStyler elevation(ElevationShadow value) {
    return container(BoxStyler().elevation(value));
  }

  BottomSheetStyler shadow(BoxShadowMix value) {
    return container(BoxStyler().shadow(value));
  }

  BottomSheetStyler shadows(List<BoxShadowMix> value) {
    return container(BoxStyler().shadows(value));
  }

  BottomSheetStyler width(double value) {
    return container(BoxStyler().width(value));
  }

  BottomSheetStyler height(double value) {
    return container(BoxStyler().height(value));
  }

  BottomSheetStyler size(double width, double height) {
    return container(BoxStyler().size(width, height));
  }

  BottomSheetStyler minWidth(double value) {
    return container(BoxStyler().minWidth(value));
  }

  BottomSheetStyler maxWidth(double value) {
    return container(BoxStyler().maxWidth(value));
  }

  BottomSheetStyler minHeight(double value) {
    return container(BoxStyler().minHeight(value));
  }

  BottomSheetStyler maxHeight(double value) {
    return container(BoxStyler().maxHeight(value));
  }

  BottomSheetStyler scale(double scale, {Alignment alignment = .center}) {
    return container(BoxStyler().scale(scale, alignment: alignment));
  }

  BottomSheetStyler rotate(double radians, {Alignment alignment = .center}) {
    return container(BoxStyler().rotate(radians, alignment: alignment));
  }

  BottomSheetStyler translate(double x, double y, [double z = 0.0]) {
    return container(BoxStyler().translate(x, y, z));
  }

  BottomSheetStyler skew(double skewX, double skewY) {
    return container(BoxStyler().skew(skewX, skewY));
  }

  BottomSheetStyler textStyle(TextStyler value) {
    return container(BoxStyler().textStyle(value));
  }

  BottomSheetStyler image(DecorationImageMix value) {
    return container(BoxStyler().image(value));
  }

  BottomSheetStyler shape(ShapeBorderMix value) {
    return container(BoxStyler().shape(value));
  }

  BottomSheetStyler backgroundImage(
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

  BottomSheetStyler backgroundImageUrl(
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

  BottomSheetStyler backgroundImageAsset(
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

  BottomSheetStyler linearGradient({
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

  BottomSheetStyler radialGradient({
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

  BottomSheetStyler sweepGradient({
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

  BottomSheetStyler foregroundLinearGradient({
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

  BottomSheetStyler foregroundRadialGradient({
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

  BottomSheetStyler foregroundSweepGradient({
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

  BottomSheetStyler transform(Matrix4 value, {Alignment alignment = .center}) {
    return container(BoxStyler().transform(value, alignment: alignment));
  }

  @override
  Set<String> get $stylerFieldNames => const {
    'container',
    'containerEffects',
    'handle',
    'header',
    'title',
    'description',
    'divider',
    'body',
    'closeButton',
    'minHeightFactor',
    'maxHeightFactor',
    'animation',
    'modifier',
    'variants',
  };

  /// Sets the container.
  BottomSheetStyler container(BoxStyler value) {
    return merge(BottomSheetStyler(container: value));
  }

  /// Sets the containerEffects.
  BottomSheetStyler containerEffects(RemixBoxEffectsMix value) {
    return merge(BottomSheetStyler(containerEffects: value));
  }

  /// Sets the handle.
  BottomSheetStyler handle(BoxStyler value) {
    return merge(BottomSheetStyler(handle: value));
  }

  /// Sets the header.
  BottomSheetStyler header(FlexBoxStyler value) {
    return merge(BottomSheetStyler(header: value));
  }

  /// Sets the title.
  BottomSheetStyler title(TextStyler value) {
    return merge(BottomSheetStyler(title: value));
  }

  /// Sets the description.
  BottomSheetStyler description(TextStyler value) {
    return merge(BottomSheetStyler(description: value));
  }

  /// Sets the divider.
  BottomSheetStyler divider(BoxStyler value) {
    return merge(BottomSheetStyler(divider: value));
  }

  /// Sets the body.
  BottomSheetStyler body(BoxStyler value) {
    return merge(BottomSheetStyler(body: value));
  }

  /// Sets the closeButton.
  BottomSheetStyler closeButton(Style<IconButtonSpec> value) {
    return merge(BottomSheetStyler(closeButton: value));
  }

  /// Sets the minHeightFactor.
  BottomSheetStyler minHeightFactor(double value) {
    return merge(BottomSheetStyler(minHeightFactor: value));
  }

  /// Sets the maxHeightFactor.
  BottomSheetStyler maxHeightFactor(double value) {
    return merge(BottomSheetStyler(maxHeightFactor: value));
  }

  /// Sets the animation configuration.
  @override
  BottomSheetStyler animate(AnimationConfig value) {
    return merge(BottomSheetStyler(animation: value));
  }

  /// Sets the style variants.
  @override
  BottomSheetStyler variants(List<VariantStyle<BottomSheetSpec>> value) {
    return merge(BottomSheetStyler(variants: value));
  }

  /// Wraps with a widget modifier.
  @override
  BottomSheetStyler wrap(WidgetModifierConfig value) {
    return merge(BottomSheetStyler(modifier: value));
  }

  /// Sets the widget modifier.
  BottomSheetStyler modifier(WidgetModifierConfig value) {
    return merge(BottomSheetStyler(modifier: value));
  }

  RemixBottomSheet call({
    Key? key,
    Widget? child,
    String? title,
    String? description,
    VoidCallback? onClose,
    String? closeLabel,
    bool showHandle = true,
    bool modal = true,
    String? semanticLabel,
  }) {
    return RemixBottomSheet(
      key: key,
      style: this,
      title: title,
      description: description,
      onClose: onClose,
      closeLabel: closeLabel,
      showHandle: showHandle,
      modal: modal,
      semanticLabel: semanticLabel,
      child: child,
    );
  }

  /// Merges with another [BottomSheetStyler].
  @override
  BottomSheetStyler merge(BottomSheetStyler? other) {
    return BottomSheetStyler.create(
      container: MixOps.merge($container, other?.$container),
      containerEffects: MixOps.merge(
        $containerEffects,
        other?.$containerEffects,
      ),
      handle: MixOps.merge($handle, other?.$handle),
      header: MixOps.merge($header, other?.$header),
      title: MixOps.merge($title, other?.$title),
      description: MixOps.merge($description, other?.$description),
      divider: MixOps.merge($divider, other?.$divider),
      body: MixOps.merge($body, other?.$body),
      closeButton: MixOps.merge($closeButton, other?.$closeButton),
      minHeightFactor: MixOps.merge($minHeightFactor, other?.$minHeightFactor),
      maxHeightFactor: MixOps.merge($maxHeightFactor, other?.$maxHeightFactor),
      variants: MixOps.mergeVariants($variants, other?.$variants),
      modifier: MixOps.mergeModifier($modifier, other?.$modifier),
      animation: MixOps.mergeAnimation($animation, other?.$animation),
    );
  }

  /// Resolves to [StyleSpec<BottomSheetSpec>] using [context].
  @override
  StyleSpec<BottomSheetSpec> resolve(BuildContext context) {
    final spec = BottomSheetSpec(
      container: MixOps.resolve(context, $container),
      containerEffects: MixOps.resolve(context, $containerEffects),
      handle: MixOps.resolve(context, $handle),
      header: MixOps.resolve(context, $header),
      title: MixOps.resolve(context, $title),
      description: MixOps.resolve(context, $description),
      divider: MixOps.resolve(context, $divider),
      body: MixOps.resolve(context, $body),
      closeButton: MixOps.resolve(context, $closeButton),
      minHeightFactor: MixOps.resolve(context, $minHeightFactor),
      maxHeightFactor: MixOps.resolve(context, $maxHeightFactor),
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
      ..add(DiagnosticsProperty('handle', $handle))
      ..add(DiagnosticsProperty('header', $header))
      ..add(DiagnosticsProperty('title', $title))
      ..add(DiagnosticsProperty('description', $description))
      ..add(DiagnosticsProperty('divider', $divider))
      ..add(DiagnosticsProperty('body', $body))
      ..add(DiagnosticsProperty('closeButton', $closeButton))
      ..add(DiagnosticsProperty('minHeightFactor', $minHeightFactor))
      ..add(DiagnosticsProperty('maxHeightFactor', $maxHeightFactor));
  }

  @override
  List<Object?> get props => [
    $container,
    $containerEffects,
    $handle,
    $header,
    $title,
    $description,
    $divider,
    $body,
    $closeButton,
    $minHeightFactor,
    $maxHeightFactor,
    $animation,
    $modifier,
    $variants,
  ];
}
