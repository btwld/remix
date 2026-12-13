// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'color_picker.dart';

// **************************************************************************
// SpecGenerator
// **************************************************************************

mixin _$ColorPickerSpec implements Spec<ColorPickerSpec>, Diagnosticable {
  StyleSpec<FlexBoxSpec> get container;
  StyleSpec<BoxSpec> get area;
  StyleSpec<BoxSpec> get track;
  StyleSpec<BoxSpec> get thumb;
  StyleSpec<BoxSpec> get input;
  StyleSpec<TextSpec> get inputText;
  StyleSpec<FlexBoxSpec> get swatches;
  StyleSpec<BoxSpec> get swatch;
  StyleSpec<BoxSpec> get swatchChip;
  Color? get checkerColor;
  Color? get checkerBackground;
  double? get checkerSize;

  @override
  Type get type => ColorPickerSpec;

  @override
  ColorPickerSpec copyWith({
    StyleSpec<FlexBoxSpec>? container,
    StyleSpec<BoxSpec>? area,
    StyleSpec<BoxSpec>? track,
    StyleSpec<BoxSpec>? thumb,
    StyleSpec<BoxSpec>? input,
    StyleSpec<TextSpec>? inputText,
    StyleSpec<FlexBoxSpec>? swatches,
    StyleSpec<BoxSpec>? swatch,
    StyleSpec<BoxSpec>? swatchChip,
    Color? checkerColor,
    Color? checkerBackground,
    double? checkerSize,
  }) {
    return ColorPickerSpec(
      container: container ?? this.container,
      area: area ?? this.area,
      track: track ?? this.track,
      thumb: thumb ?? this.thumb,
      input: input ?? this.input,
      inputText: inputText ?? this.inputText,
      swatches: swatches ?? this.swatches,
      swatch: swatch ?? this.swatch,
      swatchChip: swatchChip ?? this.swatchChip,
      checkerColor: checkerColor ?? this.checkerColor,
      checkerBackground: checkerBackground ?? this.checkerBackground,
      checkerSize: checkerSize ?? this.checkerSize,
    );
  }

  @override
  ColorPickerSpec lerp(ColorPickerSpec? other, double t) {
    return ColorPickerSpec(
      container: container.lerp(other?.container, t),
      area: area.lerp(other?.area, t),
      track: track.lerp(other?.track, t),
      thumb: thumb.lerp(other?.thumb, t),
      input: input.lerp(other?.input, t),
      inputText: inputText.lerp(other?.inputText, t),
      swatches: swatches.lerp(other?.swatches, t),
      swatch: swatch.lerp(other?.swatch, t),
      swatchChip: swatchChip.lerp(other?.swatchChip, t),
      checkerColor: MixOps.lerp(checkerColor, other?.checkerColor, t),
      checkerBackground: MixOps.lerp(
        checkerBackground,
        other?.checkerBackground,
        t,
      ),
      checkerSize: MixOps.lerp(checkerSize, other?.checkerSize, t),
    );
  }

  @override
  List<Object?> get props => [
    container,
    area,
    track,
    thumb,
    input,
    inputText,
    swatches,
    swatch,
    swatchChip,
    checkerColor,
    checkerBackground,
    checkerSize,
  ];

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ColorPickerSpec &&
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
      ..add(DiagnosticsProperty('area', area))
      ..add(DiagnosticsProperty('track', track))
      ..add(DiagnosticsProperty('thumb', thumb))
      ..add(DiagnosticsProperty('input', input))
      ..add(DiagnosticsProperty('inputText', inputText))
      ..add(DiagnosticsProperty('swatches', swatches))
      ..add(DiagnosticsProperty('swatch', swatch))
      ..add(DiagnosticsProperty('swatchChip', swatchChip))
      ..add(ColorProperty('checkerColor', checkerColor))
      ..add(ColorProperty('checkerBackground', checkerBackground))
      ..add(DoubleProperty('checkerSize', checkerSize));
  }
}

@Deprecated(
  'Rename to `_\$ColorPickerSpec` and migrate the class declaration to `class ColorPickerSpec with _\$ColorPickerSpec`. The `_\$ColorPickerSpecMethods` alias will be removed in mix_generator 3.0.',
)
typedef _$ColorPickerSpecMethods = _$ColorPickerSpec; // ignore: unused_element

// **************************************************************************
// SpecStylerGenerator
// **************************************************************************

class ColorPickerStyler extends MixStyler<ColorPickerStyler, ColorPickerSpec>
    with RemixBoxStylerMixin<ColorPickerStyler>
    implements StylerFieldMetadata {
  final Prop<StyleSpec<FlexBoxSpec>>? $container;
  final Prop<StyleSpec<BoxSpec>>? $area;
  final Prop<StyleSpec<BoxSpec>>? $track;
  final Prop<StyleSpec<BoxSpec>>? $thumb;
  final Prop<StyleSpec<BoxSpec>>? $input;
  final Prop<StyleSpec<TextSpec>>? $inputText;
  final Prop<StyleSpec<FlexBoxSpec>>? $swatches;
  final Prop<StyleSpec<BoxSpec>>? $swatch;
  final Prop<StyleSpec<BoxSpec>>? $swatchChip;
  final Prop<Color>? $checkerColor;
  final Prop<Color>? $checkerBackground;
  final Prop<double>? $checkerSize;

  const ColorPickerStyler.create({
    Prop<StyleSpec<FlexBoxSpec>>? container,
    Prop<StyleSpec<BoxSpec>>? area,
    Prop<StyleSpec<BoxSpec>>? track,
    Prop<StyleSpec<BoxSpec>>? thumb,
    Prop<StyleSpec<BoxSpec>>? input,
    Prop<StyleSpec<TextSpec>>? inputText,
    Prop<StyleSpec<FlexBoxSpec>>? swatches,
    Prop<StyleSpec<BoxSpec>>? swatch,
    Prop<StyleSpec<BoxSpec>>? swatchChip,
    Prop<Color>? checkerColor,
    Prop<Color>? checkerBackground,
    Prop<double>? checkerSize,
    super.variants,
    super.modifier,
    super.animation,
  }) : $container = container,
       $area = area,
       $track = track,
       $thumb = thumb,
       $input = input,
       $inputText = inputText,
       $swatches = swatches,
       $swatch = swatch,
       $swatchChip = swatchChip,
       $checkerColor = checkerColor,
       $checkerBackground = checkerBackground,
       $checkerSize = checkerSize;

  ColorPickerStyler({
    FlexBoxStyler? container,
    BoxStyler? area,
    BoxStyler? track,
    BoxStyler? thumb,
    BoxStyler? input,
    TextStyler? inputText,
    FlexBoxStyler? swatches,
    BoxStyler? swatch,
    BoxStyler? swatchChip,
    Color? checkerColor,
    Color? checkerBackground,
    double? checkerSize,
    AnimationConfig? animation,
    WidgetModifierConfig? modifier,
    List<VariantStyle<ColorPickerSpec>>? variants,
  }) : this.create(
         container: Prop.maybeMix(container),
         area: Prop.maybeMix(area),
         track: Prop.maybeMix(track),
         thumb: Prop.maybeMix(thumb),
         input: Prop.maybeMix(input),
         inputText: Prop.maybeMix(inputText),
         swatches: Prop.maybeMix(swatches),
         swatch: Prop.maybeMix(swatch),
         swatchChip: Prop.maybeMix(swatchChip),
         checkerColor: Prop.maybe(checkerColor),
         checkerBackground: Prop.maybe(checkerBackground),
         checkerSize: Prop.maybe(checkerSize),
         variants: variants,
         modifier: modifier,
         animation: animation,
       );

  factory ColorPickerStyler.container(FlexBoxStyler value) =>
      ColorPickerStyler().container(value);
  factory ColorPickerStyler.area(BoxStyler value) =>
      ColorPickerStyler().area(value);
  factory ColorPickerStyler.track(BoxStyler value) =>
      ColorPickerStyler().track(value);
  factory ColorPickerStyler.thumb(BoxStyler value) =>
      ColorPickerStyler().thumb(value);
  factory ColorPickerStyler.input(BoxStyler value) =>
      ColorPickerStyler().input(value);
  factory ColorPickerStyler.inputText(TextStyler value) =>
      ColorPickerStyler().inputText(value);
  factory ColorPickerStyler.swatches(FlexBoxStyler value) =>
      ColorPickerStyler().swatches(value);
  factory ColorPickerStyler.swatch(BoxStyler value) =>
      ColorPickerStyler().swatch(value);
  factory ColorPickerStyler.swatchChip(BoxStyler value) =>
      ColorPickerStyler().swatchChip(value);
  factory ColorPickerStyler.checkerColor(Color value) =>
      ColorPickerStyler().checkerColor(value);
  factory ColorPickerStyler.checkerBackground(Color value) =>
      ColorPickerStyler().checkerBackground(value);
  factory ColorPickerStyler.checkerSize(double value) =>
      ColorPickerStyler().checkerSize(value);
  factory ColorPickerStyler.color(Color value) =>
      ColorPickerStyler().color(value);
  factory ColorPickerStyler.gradient(GradientMix value) =>
      ColorPickerStyler().gradient(value);
  factory ColorPickerStyler.border(BoxBorderMix value) =>
      ColorPickerStyler().border(value);
  factory ColorPickerStyler.borderRadius(BorderRadiusGeometryMix value) =>
      ColorPickerStyler().borderRadius(value);
  factory ColorPickerStyler.elevation(ElevationShadow value) =>
      ColorPickerStyler().elevation(value);
  factory ColorPickerStyler.shadow(BoxShadowMix value) =>
      ColorPickerStyler().shadow(value);
  factory ColorPickerStyler.shadows(List<BoxShadowMix> value) =>
      ColorPickerStyler().shadows(value);
  factory ColorPickerStyler.width(double value) =>
      ColorPickerStyler().width(value);
  factory ColorPickerStyler.height(double value) =>
      ColorPickerStyler().height(value);
  factory ColorPickerStyler.size(double width, double height) =>
      ColorPickerStyler().size(width, height);
  factory ColorPickerStyler.minWidth(double value) =>
      ColorPickerStyler().minWidth(value);
  factory ColorPickerStyler.maxWidth(double value) =>
      ColorPickerStyler().maxWidth(value);
  factory ColorPickerStyler.minHeight(double value) =>
      ColorPickerStyler().minHeight(value);
  factory ColorPickerStyler.maxHeight(double value) =>
      ColorPickerStyler().maxHeight(value);
  factory ColorPickerStyler.scale(
    double scale, {
    Alignment alignment = .center,
  }) => ColorPickerStyler().scale(scale, alignment: alignment);
  factory ColorPickerStyler.rotate(
    double radians, {
    Alignment alignment = .center,
  }) => ColorPickerStyler().rotate(radians, alignment: alignment);
  factory ColorPickerStyler.translate(double x, double y, [double z = 0.0]) =>
      ColorPickerStyler().translate(x, y, z);
  factory ColorPickerStyler.skew(double skewX, double skewY) =>
      ColorPickerStyler().skew(skewX, skewY);
  factory ColorPickerStyler.textStyle(TextStyler value) =>
      ColorPickerStyler().textStyle(value);
  factory ColorPickerStyler.image(DecorationImageMix value) =>
      ColorPickerStyler().image(value);
  factory ColorPickerStyler.shape(ShapeBorderMix value) =>
      ColorPickerStyler().shape(value);
  factory ColorPickerStyler.backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ColorPickerStyler().backgroundImage(
    image,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ColorPickerStyler.backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ColorPickerStyler().backgroundImageUrl(
    url,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ColorPickerStyler.backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ColorPickerStyler().backgroundImageAsset(
    path,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ColorPickerStyler.linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ColorPickerStyler().linearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory ColorPickerStyler.radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ColorPickerStyler().radialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory ColorPickerStyler.sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ColorPickerStyler().sweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory ColorPickerStyler.foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ColorPickerStyler().foregroundLinearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory ColorPickerStyler.foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ColorPickerStyler().foregroundRadialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory ColorPickerStyler.foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ColorPickerStyler().foregroundSweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory ColorPickerStyler.row() => ColorPickerStyler().row();
  factory ColorPickerStyler.column() => ColorPickerStyler().column();
  factory ColorPickerStyler.alignment(AlignmentGeometry value) =>
      ColorPickerStyler().alignment(value);
  factory ColorPickerStyler.padding(EdgeInsetsGeometryMix value) =>
      ColorPickerStyler().padding(value);
  factory ColorPickerStyler.margin(EdgeInsetsGeometryMix value) =>
      ColorPickerStyler().margin(value);
  factory ColorPickerStyler.constraints(BoxConstraintsMix value) =>
      ColorPickerStyler().constraints(value);
  factory ColorPickerStyler.decoration(DecorationMix value) =>
      ColorPickerStyler().decoration(value);
  factory ColorPickerStyler.foregroundDecoration(DecorationMix value) =>
      ColorPickerStyler().foregroundDecoration(value);
  factory ColorPickerStyler.clipBehavior(Clip value) =>
      ColorPickerStyler().clipBehavior(value);
  factory ColorPickerStyler.direction(Axis value) =>
      ColorPickerStyler().direction(value);
  factory ColorPickerStyler.mainAxisAlignment(MainAxisAlignment value) =>
      ColorPickerStyler().mainAxisAlignment(value);
  factory ColorPickerStyler.crossAxisAlignment(CrossAxisAlignment value) =>
      ColorPickerStyler().crossAxisAlignment(value);
  factory ColorPickerStyler.mainAxisSize(MainAxisSize value) =>
      ColorPickerStyler().mainAxisSize(value);
  factory ColorPickerStyler.spacing(double value) =>
      ColorPickerStyler().spacing(value);
  factory ColorPickerStyler.verticalDirection(VerticalDirection value) =>
      ColorPickerStyler().verticalDirection(value);
  factory ColorPickerStyler.textDirection(TextDirection value) =>
      ColorPickerStyler().textDirection(value);
  factory ColorPickerStyler.textBaseline(TextBaseline value) =>
      ColorPickerStyler().textBaseline(value);
  factory ColorPickerStyler.transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) => ColorPickerStyler().transform(value, alignment: alignment);
  factory ColorPickerStyler.wrap(WidgetModifierConfig value) =>
      ColorPickerStyler().wrap(value);

  ColorPickerStyler color(Color value) {
    return container(FlexBoxStyler().color(value));
  }

  ColorPickerStyler gradient(GradientMix value) {
    return container(FlexBoxStyler().gradient(value));
  }

  ColorPickerStyler border(BoxBorderMix value) {
    return container(FlexBoxStyler().border(value));
  }

  ColorPickerStyler borderRadius(BorderRadiusGeometryMix value) {
    return container(FlexBoxStyler().borderRadius(value));
  }

  ColorPickerStyler elevation(ElevationShadow value) {
    return container(FlexBoxStyler().elevation(value));
  }

  ColorPickerStyler shadow(BoxShadowMix value) {
    return container(FlexBoxStyler().shadow(value));
  }

  ColorPickerStyler shadows(List<BoxShadowMix> value) {
    return container(FlexBoxStyler().shadows(value));
  }

  ColorPickerStyler width(double value) {
    return container(FlexBoxStyler().width(value));
  }

  ColorPickerStyler height(double value) {
    return container(FlexBoxStyler().height(value));
  }

  ColorPickerStyler size(double width, double height) {
    return container(FlexBoxStyler().size(width, height));
  }

  ColorPickerStyler minWidth(double value) {
    return container(FlexBoxStyler().minWidth(value));
  }

  ColorPickerStyler maxWidth(double value) {
    return container(FlexBoxStyler().maxWidth(value));
  }

  ColorPickerStyler minHeight(double value) {
    return container(FlexBoxStyler().minHeight(value));
  }

  ColorPickerStyler maxHeight(double value) {
    return container(FlexBoxStyler().maxHeight(value));
  }

  ColorPickerStyler scale(double scale, {Alignment alignment = .center}) {
    return container(FlexBoxStyler().scale(scale, alignment: alignment));
  }

  ColorPickerStyler rotate(double radians, {Alignment alignment = .center}) {
    return container(FlexBoxStyler().rotate(radians, alignment: alignment));
  }

  ColorPickerStyler translate(double x, double y, [double z = 0.0]) {
    return container(FlexBoxStyler().translate(x, y, z));
  }

  ColorPickerStyler skew(double skewX, double skewY) {
    return container(FlexBoxStyler().skew(skewX, skewY));
  }

  ColorPickerStyler textStyle(TextStyler value) {
    return container(FlexBoxStyler().textStyle(value));
  }

  ColorPickerStyler image(DecorationImageMix value) {
    return container(FlexBoxStyler().image(value));
  }

  ColorPickerStyler shape(ShapeBorderMix value) {
    return container(FlexBoxStyler().shape(value));
  }

  ColorPickerStyler backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      FlexBoxStyler().backgroundImage(
        image,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  ColorPickerStyler backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      FlexBoxStyler().backgroundImageUrl(
        url,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  ColorPickerStyler backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) {
    return container(
      FlexBoxStyler().backgroundImageAsset(
        path,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
      ),
    );
  }

  ColorPickerStyler linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      FlexBoxStyler().linearGradient(
        colors: colors,
        stops: stops,
        begin: begin,
        end: end,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  ColorPickerStyler radialGradient({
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
      FlexBoxStyler().radialGradient(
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

  ColorPickerStyler sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      FlexBoxStyler().sweepGradient(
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

  ColorPickerStyler foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      FlexBoxStyler().foregroundLinearGradient(
        colors: colors,
        stops: stops,
        begin: begin,
        end: end,
        tileMode: tileMode,
        transform: transform,
      ),
    );
  }

  ColorPickerStyler foregroundRadialGradient({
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
      FlexBoxStyler().foregroundRadialGradient(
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

  ColorPickerStyler foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) {
    return container(
      FlexBoxStyler().foregroundSweepGradient(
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

  ColorPickerStyler row() {
    return container(FlexBoxStyler().row());
  }

  ColorPickerStyler column() {
    return container(FlexBoxStyler().column());
  }

  ColorPickerStyler alignment(AlignmentGeometry value) {
    return container(FlexBoxStyler().alignment(value));
  }

  ColorPickerStyler padding(EdgeInsetsGeometryMix value) {
    return container(FlexBoxStyler().padding(value));
  }

  ColorPickerStyler margin(EdgeInsetsGeometryMix value) {
    return container(FlexBoxStyler().margin(value));
  }

  ColorPickerStyler constraints(BoxConstraintsMix value) {
    return container(FlexBoxStyler().constraints(value));
  }

  ColorPickerStyler decoration(DecorationMix value) {
    return container(FlexBoxStyler().decoration(value));
  }

  ColorPickerStyler foregroundDecoration(DecorationMix value) {
    return container(FlexBoxStyler().foregroundDecoration(value));
  }

  ColorPickerStyler clipBehavior(Clip value) {
    return container(FlexBoxStyler().clipBehavior(value));
  }

  ColorPickerStyler direction(Axis value) {
    return container(FlexBoxStyler().direction(value));
  }

  ColorPickerStyler mainAxisAlignment(MainAxisAlignment value) {
    return container(FlexBoxStyler().mainAxisAlignment(value));
  }

  ColorPickerStyler crossAxisAlignment(CrossAxisAlignment value) {
    return container(FlexBoxStyler().crossAxisAlignment(value));
  }

  ColorPickerStyler mainAxisSize(MainAxisSize value) {
    return container(FlexBoxStyler().mainAxisSize(value));
  }

  ColorPickerStyler spacing(double value) {
    return container(FlexBoxStyler().spacing(value));
  }

  ColorPickerStyler verticalDirection(VerticalDirection value) {
    return container(FlexBoxStyler().verticalDirection(value));
  }

  ColorPickerStyler textDirection(TextDirection value) {
    return container(FlexBoxStyler().textDirection(value));
  }

  ColorPickerStyler textBaseline(TextBaseline value) {
    return container(FlexBoxStyler().textBaseline(value));
  }

  ColorPickerStyler transform(Matrix4 value, {Alignment alignment = .center}) {
    return container(FlexBoxStyler().transform(value, alignment: alignment));
  }

  @override
  Set<String> get $stylerFieldNames => const {
    'container',
    'area',
    'track',
    'thumb',
    'input',
    'inputText',
    'swatches',
    'swatch',
    'swatchChip',
    'checkerColor',
    'checkerBackground',
    'checkerSize',
    'animation',
    'modifier',
    'variants',
  };

  /// Sets the container.
  ColorPickerStyler container(FlexBoxStyler value) {
    return merge(ColorPickerStyler(container: value));
  }

  /// Sets the area.
  ColorPickerStyler area(BoxStyler value) {
    return merge(ColorPickerStyler(area: value));
  }

  /// Sets the track.
  ColorPickerStyler track(BoxStyler value) {
    return merge(ColorPickerStyler(track: value));
  }

  /// Sets the thumb.
  ColorPickerStyler thumb(BoxStyler value) {
    return merge(ColorPickerStyler(thumb: value));
  }

  /// Sets the input.
  ColorPickerStyler input(BoxStyler value) {
    return merge(ColorPickerStyler(input: value));
  }

  /// Sets the inputText.
  ColorPickerStyler inputText(TextStyler value) {
    return merge(ColorPickerStyler(inputText: value));
  }

  /// Sets the swatches.
  ColorPickerStyler swatches(FlexBoxStyler value) {
    return merge(ColorPickerStyler(swatches: value));
  }

  /// Sets the swatch.
  ColorPickerStyler swatch(BoxStyler value) {
    return merge(ColorPickerStyler(swatch: value));
  }

  /// Sets the swatchChip.
  ColorPickerStyler swatchChip(BoxStyler value) {
    return merge(ColorPickerStyler(swatchChip: value));
  }

  /// Sets the checkerColor.
  ColorPickerStyler checkerColor(Color value) {
    return merge(ColorPickerStyler(checkerColor: value));
  }

  /// Sets the checkerBackground.
  ColorPickerStyler checkerBackground(Color value) {
    return merge(ColorPickerStyler(checkerBackground: value));
  }

  /// Sets the checkerSize.
  ColorPickerStyler checkerSize(double value) {
    return merge(ColorPickerStyler(checkerSize: value));
  }

  /// Sets the animation configuration.
  @override
  ColorPickerStyler animate(AnimationConfig value) {
    return merge(ColorPickerStyler(animation: value));
  }

  /// Sets the style variants.
  @override
  ColorPickerStyler variants(List<VariantStyle<ColorPickerSpec>> value) {
    return merge(ColorPickerStyler(variants: value));
  }

  /// Wraps with a widget modifier.
  @override
  ColorPickerStyler wrap(WidgetModifierConfig value) {
    return merge(ColorPickerStyler(modifier: value));
  }

  /// Sets the widget modifier.
  ColorPickerStyler modifier(WidgetModifierConfig value) {
    return merge(ColorPickerStyler(modifier: value));
  }

  RemixColorPicker call({
    Key? key,
    HSVColor? value,
    HSVColor initialValue = const HSVColor.fromAHSV(1, 223, 0.82, 1),
    ValueChanged<HSVColor>? onChanged,
    bool enabled = true,
    bool showAlpha = true,
    bool showInput = true,
    List<Color> swatches = const [],
    RemixColorPickerPartBuilder? header,
    RemixColorPickerPartBuilder? details,
    RemixColorPickerPartBuilder? swatchesLeading,
    RemixColorPickerLabels labels = const RemixColorPickerLabels(),
    String? semanticLabel,
  }) {
    return RemixColorPicker(
      key: key,
      style: this,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      enabled: enabled,
      showAlpha: showAlpha,
      showInput: showInput,
      swatches: swatches,
      header: header,
      details: details,
      swatchesLeading: swatchesLeading,
      labels: labels,
      semanticLabel: semanticLabel,
    );
  }

  /// Merges with another [ColorPickerStyler].
  @override
  ColorPickerStyler merge(ColorPickerStyler? other) {
    return ColorPickerStyler.create(
      container: MixOps.merge($container, other?.$container),
      area: MixOps.merge($area, other?.$area),
      track: MixOps.merge($track, other?.$track),
      thumb: MixOps.merge($thumb, other?.$thumb),
      input: MixOps.merge($input, other?.$input),
      inputText: MixOps.merge($inputText, other?.$inputText),
      swatches: MixOps.merge($swatches, other?.$swatches),
      swatch: MixOps.merge($swatch, other?.$swatch),
      swatchChip: MixOps.merge($swatchChip, other?.$swatchChip),
      checkerColor: MixOps.merge($checkerColor, other?.$checkerColor),
      checkerBackground: MixOps.merge(
        $checkerBackground,
        other?.$checkerBackground,
      ),
      checkerSize: MixOps.merge($checkerSize, other?.$checkerSize),
      variants: MixOps.mergeVariants($variants, other?.$variants),
      modifier: MixOps.mergeModifier($modifier, other?.$modifier),
      animation: MixOps.mergeAnimation($animation, other?.$animation),
    );
  }

  /// Resolves to [StyleSpec<ColorPickerSpec>] using [context].
  @override
  StyleSpec<ColorPickerSpec> resolve(BuildContext context) {
    final spec = ColorPickerSpec(
      container: MixOps.resolve(context, $container),
      area: MixOps.resolve(context, $area),
      track: MixOps.resolve(context, $track),
      thumb: MixOps.resolve(context, $thumb),
      input: MixOps.resolve(context, $input),
      inputText: MixOps.resolve(context, $inputText),
      swatches: MixOps.resolve(context, $swatches),
      swatch: MixOps.resolve(context, $swatch),
      swatchChip: MixOps.resolve(context, $swatchChip),
      checkerColor: MixOps.resolve(context, $checkerColor),
      checkerBackground: MixOps.resolve(context, $checkerBackground),
      checkerSize: MixOps.resolve(context, $checkerSize),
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
      ..add(DiagnosticsProperty('area', $area))
      ..add(DiagnosticsProperty('track', $track))
      ..add(DiagnosticsProperty('thumb', $thumb))
      ..add(DiagnosticsProperty('input', $input))
      ..add(DiagnosticsProperty('inputText', $inputText))
      ..add(DiagnosticsProperty('swatches', $swatches))
      ..add(DiagnosticsProperty('swatch', $swatch))
      ..add(DiagnosticsProperty('swatchChip', $swatchChip))
      ..add(DiagnosticsProperty('checkerColor', $checkerColor))
      ..add(DiagnosticsProperty('checkerBackground', $checkerBackground))
      ..add(DiagnosticsProperty('checkerSize', $checkerSize));
  }

  @override
  List<Object?> get props => [
    $container,
    $area,
    $track,
    $thumb,
    $input,
    $inputText,
    $swatches,
    $swatch,
    $swatchChip,
    $checkerColor,
    $checkerBackground,
    $checkerSize,
    $animation,
    $modifier,
    $variants,
  ];
}
