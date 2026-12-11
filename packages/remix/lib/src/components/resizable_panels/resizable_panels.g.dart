// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resizable_panels.dart';

// **************************************************************************
// SpecGenerator
// **************************************************************************

mixin _$ResizablePanelsSpec
    implements Spec<ResizablePanelsSpec>, Diagnosticable {
  StyleSpec<BoxSpec> get container;
  Style<ResizableHandleSpec>? get handle;
  double? get handleExtent;
  double? get handleHitExtent;
  AnimationConfig? get resizeMotion;
  AnimationConfig? get collapseMotion;

  @override
  Type get type => ResizablePanelsSpec;

  @override
  ResizablePanelsSpec copyWith({
    StyleSpec<BoxSpec>? container,
    Style<ResizableHandleSpec>? handle,
    double? handleExtent,
    double? handleHitExtent,
    AnimationConfig? resizeMotion,
    AnimationConfig? collapseMotion,
  }) {
    return ResizablePanelsSpec(
      container: container ?? this.container,
      handle: handle ?? this.handle,
      handleExtent: handleExtent ?? this.handleExtent,
      handleHitExtent: handleHitExtent ?? this.handleHitExtent,
      resizeMotion: resizeMotion ?? this.resizeMotion,
      collapseMotion: collapseMotion ?? this.collapseMotion,
    );
  }

  @override
  ResizablePanelsSpec lerp(ResizablePanelsSpec? other, double t) {
    return ResizablePanelsSpec(
      container: container.lerp(other?.container, t),
      handle: MixOps.lerpSnap(handle, other?.handle, t),
      handleExtent: MixOps.lerp(handleExtent, other?.handleExtent, t),
      handleHitExtent: MixOps.lerp(handleHitExtent, other?.handleHitExtent, t),
      resizeMotion: MixOps.lerpSnap(resizeMotion, other?.resizeMotion, t),
      collapseMotion: MixOps.lerpSnap(collapseMotion, other?.collapseMotion, t),
    );
  }

  @override
  List<Object?> get props => [
    container,
    handle,
    handleExtent,
    handleHitExtent,
    resizeMotion,
    collapseMotion,
  ];

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ResizablePanelsSpec &&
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
      ..add(DiagnosticsProperty('handle', handle))
      ..add(DoubleProperty('handleExtent', handleExtent))
      ..add(DoubleProperty('handleHitExtent', handleHitExtent))
      ..add(DiagnosticsProperty('resizeMotion', resizeMotion))
      ..add(DiagnosticsProperty('collapseMotion', collapseMotion));
  }
}

@Deprecated(
  'Rename to `_\$ResizablePanelsSpec` and migrate the class declaration to `class ResizablePanelsSpec with _\$ResizablePanelsSpec`. The `_\$ResizablePanelsSpecMethods` alias will be removed in mix_generator 3.0.',
)
typedef _$ResizablePanelsSpecMethods = _$ResizablePanelsSpec; // ignore: unused_element

mixin _$ResizableHandleSpec
    implements Spec<ResizableHandleSpec>, Diagnosticable {
  StyleSpec<BoxSpec> get container;
  RemixBoxEffectsSpec? get containerEffects;
  StyleSpec<BoxSpec> get grip;
  StyleSpec<BoxSpec> get restore;
  double? get restoreGap;
  StyleSpec<IconSpec> get restoreIcon;

  @override
  Type get type => ResizableHandleSpec;

  @override
  ResizableHandleSpec copyWith({
    StyleSpec<BoxSpec>? container,
    RemixBoxEffectsSpec? containerEffects,
    StyleSpec<BoxSpec>? grip,
    StyleSpec<BoxSpec>? restore,
    double? restoreGap,
    StyleSpec<IconSpec>? restoreIcon,
  }) {
    return ResizableHandleSpec(
      container: container ?? this.container,
      containerEffects: containerEffects ?? this.containerEffects,
      grip: grip ?? this.grip,
      restore: restore ?? this.restore,
      restoreGap: restoreGap ?? this.restoreGap,
      restoreIcon: restoreIcon ?? this.restoreIcon,
    );
  }

  @override
  ResizableHandleSpec lerp(ResizableHandleSpec? other, double t) {
    return ResizableHandleSpec(
      container: container.lerp(other?.container, t),
      containerEffects: MixOps.lerpSnap(
        containerEffects,
        other?.containerEffects,
        t,
      ),
      grip: grip.lerp(other?.grip, t),
      restore: restore.lerp(other?.restore, t),
      restoreGap: MixOps.lerp(restoreGap, other?.restoreGap, t),
      restoreIcon: restoreIcon.lerp(other?.restoreIcon, t),
    );
  }

  @override
  List<Object?> get props => [
    container,
    containerEffects,
    grip,
    restore,
    restoreGap,
    restoreIcon,
  ];

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ResizableHandleSpec &&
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
      ..add(DiagnosticsProperty('grip', grip))
      ..add(DiagnosticsProperty('restore', restore))
      ..add(DoubleProperty('restoreGap', restoreGap))
      ..add(DiagnosticsProperty('restoreIcon', restoreIcon));
  }
}

@Deprecated(
  'Rename to `_\$ResizableHandleSpec` and migrate the class declaration to `class ResizableHandleSpec with _\$ResizableHandleSpec`. The `_\$ResizableHandleSpecMethods` alias will be removed in mix_generator 3.0.',
)
typedef _$ResizableHandleSpecMethods = _$ResizableHandleSpec; // ignore: unused_element

// **************************************************************************
// SpecStylerGenerator
// **************************************************************************

class ResizablePanelsStyler
    extends MixStyler<ResizablePanelsStyler, ResizablePanelsSpec>
    with RemixBoxStylerMixin<ResizablePanelsStyler>
    implements StylerFieldMetadata {
  final Prop<StyleSpec<BoxSpec>>? $container;
  final Prop<Style<ResizableHandleSpec>>? $handle;
  final Prop<double>? $handleExtent;
  final Prop<double>? $handleHitExtent;
  final Prop<AnimationConfig>? $resizeMotion;
  final Prop<AnimationConfig>? $collapseMotion;

  const ResizablePanelsStyler.create({
    Prop<StyleSpec<BoxSpec>>? container,
    Prop<Style<ResizableHandleSpec>>? handle,
    Prop<double>? handleExtent,
    Prop<double>? handleHitExtent,
    Prop<AnimationConfig>? resizeMotion,
    Prop<AnimationConfig>? collapseMotion,
    super.variants,
    super.modifier,
    super.animation,
  }) : $container = container,
       $handle = handle,
       $handleExtent = handleExtent,
       $handleHitExtent = handleHitExtent,
       $resizeMotion = resizeMotion,
       $collapseMotion = collapseMotion;

  ResizablePanelsStyler({
    BoxStyler? container,
    Style<ResizableHandleSpec>? handle,
    double? handleExtent,
    double? handleHitExtent,
    AnimationConfig? resizeMotion,
    AnimationConfig? collapseMotion,
    AnimationConfig? animation,
    WidgetModifierConfig? modifier,
    List<VariantStyle<ResizablePanelsSpec>>? variants,
  }) : this.create(
         container: Prop.maybeMix(container),
         handle: Prop.maybe(handle),
         handleExtent: Prop.maybe(handleExtent),
         handleHitExtent: Prop.maybe(handleHitExtent),
         resizeMotion: Prop.maybe(resizeMotion),
         collapseMotion: Prop.maybe(collapseMotion),
         variants: variants,
         modifier: modifier,
         animation: animation,
       );

  factory ResizablePanelsStyler.container(BoxStyler value) =>
      ResizablePanelsStyler().container(value);
  factory ResizablePanelsStyler.handle(Style<ResizableHandleSpec> value) =>
      ResizablePanelsStyler().handle(value);
  factory ResizablePanelsStyler.handleExtent(double value) =>
      ResizablePanelsStyler().handleExtent(value);
  factory ResizablePanelsStyler.handleHitExtent(double value) =>
      ResizablePanelsStyler().handleHitExtent(value);
  factory ResizablePanelsStyler.resizeMotion(AnimationConfig value) =>
      ResizablePanelsStyler().resizeMotion(value);
  factory ResizablePanelsStyler.collapseMotion(AnimationConfig value) =>
      ResizablePanelsStyler().collapseMotion(value);
  factory ResizablePanelsStyler.alignment(AlignmentGeometry value) =>
      ResizablePanelsStyler().alignment(value);
  factory ResizablePanelsStyler.padding(EdgeInsetsGeometryMix value) =>
      ResizablePanelsStyler().padding(value);
  factory ResizablePanelsStyler.margin(EdgeInsetsGeometryMix value) =>
      ResizablePanelsStyler().margin(value);
  factory ResizablePanelsStyler.constraints(BoxConstraintsMix value) =>
      ResizablePanelsStyler().constraints(value);
  factory ResizablePanelsStyler.decoration(DecorationMix value) =>
      ResizablePanelsStyler().decoration(value);
  factory ResizablePanelsStyler.foregroundDecoration(DecorationMix value) =>
      ResizablePanelsStyler().foregroundDecoration(value);
  factory ResizablePanelsStyler.clipBehavior(Clip value) =>
      ResizablePanelsStyler().clipBehavior(value);
  factory ResizablePanelsStyler.color(Color value) =>
      ResizablePanelsStyler().color(value);
  factory ResizablePanelsStyler.gradient(GradientMix value) =>
      ResizablePanelsStyler().gradient(value);
  factory ResizablePanelsStyler.border(BoxBorderMix value) =>
      ResizablePanelsStyler().border(value);
  factory ResizablePanelsStyler.borderRadius(BorderRadiusGeometryMix value) =>
      ResizablePanelsStyler().borderRadius(value);
  factory ResizablePanelsStyler.elevation(ElevationShadow value) =>
      ResizablePanelsStyler().elevation(value);
  factory ResizablePanelsStyler.shadow(BoxShadowMix value) =>
      ResizablePanelsStyler().shadow(value);
  factory ResizablePanelsStyler.shadows(List<BoxShadowMix> value) =>
      ResizablePanelsStyler().shadows(value);
  factory ResizablePanelsStyler.width(double value) =>
      ResizablePanelsStyler().width(value);
  factory ResizablePanelsStyler.height(double value) =>
      ResizablePanelsStyler().height(value);
  factory ResizablePanelsStyler.size(double width, double height) =>
      ResizablePanelsStyler().size(width, height);
  factory ResizablePanelsStyler.minWidth(double value) =>
      ResizablePanelsStyler().minWidth(value);
  factory ResizablePanelsStyler.maxWidth(double value) =>
      ResizablePanelsStyler().maxWidth(value);
  factory ResizablePanelsStyler.minHeight(double value) =>
      ResizablePanelsStyler().minHeight(value);
  factory ResizablePanelsStyler.maxHeight(double value) =>
      ResizablePanelsStyler().maxHeight(value);
  factory ResizablePanelsStyler.scale(
    double scale, {
    Alignment alignment = .center,
  }) => ResizablePanelsStyler().scale(scale, alignment: alignment);
  factory ResizablePanelsStyler.rotate(
    double radians, {
    Alignment alignment = .center,
  }) => ResizablePanelsStyler().rotate(radians, alignment: alignment);
  factory ResizablePanelsStyler.translate(
    double x,
    double y, [
    double z = 0.0,
  ]) => ResizablePanelsStyler().translate(x, y, z);
  factory ResizablePanelsStyler.skew(double skewX, double skewY) =>
      ResizablePanelsStyler().skew(skewX, skewY);
  factory ResizablePanelsStyler.textStyle(TextStyler value) =>
      ResizablePanelsStyler().textStyle(value);
  factory ResizablePanelsStyler.image(DecorationImageMix value) =>
      ResizablePanelsStyler().image(value);
  factory ResizablePanelsStyler.shape(ShapeBorderMix value) =>
      ResizablePanelsStyler().shape(value);
  factory ResizablePanelsStyler.backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ResizablePanelsStyler().backgroundImage(
    image,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ResizablePanelsStyler.backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ResizablePanelsStyler().backgroundImageUrl(
    url,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ResizablePanelsStyler.backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ResizablePanelsStyler().backgroundImageAsset(
    path,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ResizablePanelsStyler.linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizablePanelsStyler().linearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizablePanelsStyler.radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizablePanelsStyler().radialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizablePanelsStyler.sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizablePanelsStyler().sweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizablePanelsStyler.foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizablePanelsStyler().foregroundLinearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizablePanelsStyler.foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizablePanelsStyler().foregroundRadialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizablePanelsStyler.foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizablePanelsStyler().foregroundSweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizablePanelsStyler.transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) => ResizablePanelsStyler().transform(value, alignment: alignment);
  factory ResizablePanelsStyler.wrap(WidgetModifierConfig value) =>
      ResizablePanelsStyler().wrap(value);

  ResizablePanelsStyler alignment(AlignmentGeometry value) {
    return container(BoxStyler().alignment(value));
  }

  ResizablePanelsStyler padding(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().padding(value));
  }

  ResizablePanelsStyler margin(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().margin(value));
  }

  ResizablePanelsStyler constraints(BoxConstraintsMix value) {
    return container(BoxStyler().constraints(value));
  }

  ResizablePanelsStyler decoration(DecorationMix value) {
    return container(BoxStyler().decoration(value));
  }

  ResizablePanelsStyler foregroundDecoration(DecorationMix value) {
    return container(BoxStyler().foregroundDecoration(value));
  }

  ResizablePanelsStyler clipBehavior(Clip value) {
    return container(BoxStyler().clipBehavior(value));
  }

  ResizablePanelsStyler color(Color value) {
    return container(BoxStyler().color(value));
  }

  ResizablePanelsStyler gradient(GradientMix value) {
    return container(BoxStyler().gradient(value));
  }

  ResizablePanelsStyler border(BoxBorderMix value) {
    return container(BoxStyler().border(value));
  }

  ResizablePanelsStyler borderRadius(BorderRadiusGeometryMix value) {
    return container(BoxStyler().borderRadius(value));
  }

  ResizablePanelsStyler elevation(ElevationShadow value) {
    return container(BoxStyler().elevation(value));
  }

  ResizablePanelsStyler shadow(BoxShadowMix value) {
    return container(BoxStyler().shadow(value));
  }

  ResizablePanelsStyler shadows(List<BoxShadowMix> value) {
    return container(BoxStyler().shadows(value));
  }

  ResizablePanelsStyler width(double value) {
    return container(BoxStyler().width(value));
  }

  ResizablePanelsStyler height(double value) {
    return container(BoxStyler().height(value));
  }

  ResizablePanelsStyler size(double width, double height) {
    return container(BoxStyler().size(width, height));
  }

  ResizablePanelsStyler minWidth(double value) {
    return container(BoxStyler().minWidth(value));
  }

  ResizablePanelsStyler maxWidth(double value) {
    return container(BoxStyler().maxWidth(value));
  }

  ResizablePanelsStyler minHeight(double value) {
    return container(BoxStyler().minHeight(value));
  }

  ResizablePanelsStyler maxHeight(double value) {
    return container(BoxStyler().maxHeight(value));
  }

  ResizablePanelsStyler scale(double scale, {Alignment alignment = .center}) {
    return container(BoxStyler().scale(scale, alignment: alignment));
  }

  ResizablePanelsStyler rotate(
    double radians, {
    Alignment alignment = .center,
  }) {
    return container(BoxStyler().rotate(radians, alignment: alignment));
  }

  ResizablePanelsStyler translate(double x, double y, [double z = 0.0]) {
    return container(BoxStyler().translate(x, y, z));
  }

  ResizablePanelsStyler skew(double skewX, double skewY) {
    return container(BoxStyler().skew(skewX, skewY));
  }

  ResizablePanelsStyler textStyle(TextStyler value) {
    return container(BoxStyler().textStyle(value));
  }

  ResizablePanelsStyler image(DecorationImageMix value) {
    return container(BoxStyler().image(value));
  }

  ResizablePanelsStyler shape(ShapeBorderMix value) {
    return container(BoxStyler().shape(value));
  }

  ResizablePanelsStyler backgroundImage(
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

  ResizablePanelsStyler backgroundImageUrl(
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

  ResizablePanelsStyler backgroundImageAsset(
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

  ResizablePanelsStyler linearGradient({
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

  ResizablePanelsStyler radialGradient({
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

  ResizablePanelsStyler sweepGradient({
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

  ResizablePanelsStyler foregroundLinearGradient({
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

  ResizablePanelsStyler foregroundRadialGradient({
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

  ResizablePanelsStyler foregroundSweepGradient({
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

  ResizablePanelsStyler transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) {
    return container(BoxStyler().transform(value, alignment: alignment));
  }

  @override
  Set<String> get $stylerFieldNames => const {
    'container',
    'handle',
    'handleExtent',
    'handleHitExtent',
    'resizeMotion',
    'collapseMotion',
    'animation',
    'modifier',
    'variants',
  };

  /// Sets the container.
  ResizablePanelsStyler container(BoxStyler value) {
    return merge(ResizablePanelsStyler(container: value));
  }

  /// Sets the handle.
  ResizablePanelsStyler handle(Style<ResizableHandleSpec> value) {
    return merge(ResizablePanelsStyler(handle: value));
  }

  /// Sets the handleExtent.
  ResizablePanelsStyler handleExtent(double value) {
    return merge(ResizablePanelsStyler(handleExtent: value));
  }

  /// Sets the handleHitExtent.
  ResizablePanelsStyler handleHitExtent(double value) {
    return merge(ResizablePanelsStyler(handleHitExtent: value));
  }

  /// Sets the resizeMotion.
  ResizablePanelsStyler resizeMotion(AnimationConfig value) {
    return merge(ResizablePanelsStyler(resizeMotion: value));
  }

  /// Sets the collapseMotion.
  ResizablePanelsStyler collapseMotion(AnimationConfig value) {
    return merge(ResizablePanelsStyler(collapseMotion: value));
  }

  /// Sets the animation configuration.
  @override
  ResizablePanelsStyler animate(AnimationConfig value) {
    return merge(ResizablePanelsStyler(animation: value));
  }

  /// Sets the style variants.
  @override
  ResizablePanelsStyler variants(
    List<VariantStyle<ResizablePanelsSpec>> value,
  ) {
    return merge(ResizablePanelsStyler(variants: value));
  }

  /// Wraps with a widget modifier.
  @override
  ResizablePanelsStyler wrap(WidgetModifierConfig value) {
    return merge(ResizablePanelsStyler(modifier: value));
  }

  /// Sets the widget modifier.
  ResizablePanelsStyler modifier(WidgetModifierConfig value) {
    return merge(ResizablePanelsStyler(modifier: value));
  }

  /// Merges with another [ResizablePanelsStyler].
  @override
  ResizablePanelsStyler merge(ResizablePanelsStyler? other) {
    return ResizablePanelsStyler.create(
      container: MixOps.merge($container, other?.$container),
      handle: MixOps.merge($handle, other?.$handle),
      handleExtent: MixOps.merge($handleExtent, other?.$handleExtent),
      handleHitExtent: MixOps.merge($handleHitExtent, other?.$handleHitExtent),
      resizeMotion: MixOps.merge($resizeMotion, other?.$resizeMotion),
      collapseMotion: MixOps.merge($collapseMotion, other?.$collapseMotion),
      variants: MixOps.mergeVariants($variants, other?.$variants),
      modifier: MixOps.mergeModifier($modifier, other?.$modifier),
      animation: MixOps.mergeAnimation($animation, other?.$animation),
    );
  }

  /// Resolves to [StyleSpec<ResizablePanelsSpec>] using [context].
  @override
  StyleSpec<ResizablePanelsSpec> resolve(BuildContext context) {
    final spec = ResizablePanelsSpec(
      container: MixOps.resolve(context, $container),
      handle: MixOps.resolve(context, $handle),
      handleExtent: MixOps.resolve(context, $handleExtent),
      handleHitExtent: MixOps.resolve(context, $handleHitExtent),
      resizeMotion: MixOps.resolve(context, $resizeMotion),
      collapseMotion: MixOps.resolve(context, $collapseMotion),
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
      ..add(DiagnosticsProperty('handle', $handle))
      ..add(DiagnosticsProperty('handleExtent', $handleExtent))
      ..add(DiagnosticsProperty('handleHitExtent', $handleHitExtent))
      ..add(DiagnosticsProperty('resizeMotion', $resizeMotion))
      ..add(DiagnosticsProperty('collapseMotion', $collapseMotion));
  }

  @override
  List<Object?> get props => [
    $container,
    $handle,
    $handleExtent,
    $handleHitExtent,
    $resizeMotion,
    $collapseMotion,
    $animation,
    $modifier,
    $variants,
  ];
}

class ResizableHandleStyler
    extends MixStyler<ResizableHandleStyler, ResizableHandleSpec>
    with RemixBoxStylerMixin<ResizableHandleStyler>
    implements StylerFieldMetadata {
  final Prop<StyleSpec<BoxSpec>>? $container;
  final Prop<RemixBoxEffectsSpec>? $containerEffects;
  final Prop<StyleSpec<BoxSpec>>? $grip;
  final Prop<StyleSpec<BoxSpec>>? $restore;
  final Prop<double>? $restoreGap;
  final Prop<StyleSpec<IconSpec>>? $restoreIcon;

  const ResizableHandleStyler.create({
    Prop<StyleSpec<BoxSpec>>? container,
    Prop<RemixBoxEffectsSpec>? containerEffects,
    Prop<StyleSpec<BoxSpec>>? grip,
    Prop<StyleSpec<BoxSpec>>? restore,
    Prop<double>? restoreGap,
    Prop<StyleSpec<IconSpec>>? restoreIcon,
    super.variants,
    super.modifier,
    super.animation,
  }) : $container = container,
       $containerEffects = containerEffects,
       $grip = grip,
       $restore = restore,
       $restoreGap = restoreGap,
       $restoreIcon = restoreIcon;

  ResizableHandleStyler({
    BoxStyler? container,
    RemixBoxEffectsMix? containerEffects,
    BoxStyler? grip,
    BoxStyler? restore,
    double? restoreGap,
    IconStyler? restoreIcon,
    AnimationConfig? animation,
    WidgetModifierConfig? modifier,
    List<VariantStyle<ResizableHandleSpec>>? variants,
  }) : this.create(
         container: Prop.maybeMix(container),
         containerEffects: Prop.maybeMix(containerEffects),
         grip: Prop.maybeMix(grip),
         restore: Prop.maybeMix(restore),
         restoreGap: Prop.maybe(restoreGap),
         restoreIcon: Prop.maybeMix(restoreIcon),
         variants: variants,
         modifier: modifier,
         animation: animation,
       );

  factory ResizableHandleStyler.container(BoxStyler value) =>
      ResizableHandleStyler().container(value);
  factory ResizableHandleStyler.containerEffects(RemixBoxEffectsMix value) =>
      ResizableHandleStyler().containerEffects(value);
  factory ResizableHandleStyler.grip(BoxStyler value) =>
      ResizableHandleStyler().grip(value);
  factory ResizableHandleStyler.restore(BoxStyler value) =>
      ResizableHandleStyler().restore(value);
  factory ResizableHandleStyler.restoreGap(double value) =>
      ResizableHandleStyler().restoreGap(value);
  factory ResizableHandleStyler.restoreIcon(IconStyler value) =>
      ResizableHandleStyler().restoreIcon(value);
  factory ResizableHandleStyler.alignment(AlignmentGeometry value) =>
      ResizableHandleStyler().alignment(value);
  factory ResizableHandleStyler.padding(EdgeInsetsGeometryMix value) =>
      ResizableHandleStyler().padding(value);
  factory ResizableHandleStyler.margin(EdgeInsetsGeometryMix value) =>
      ResizableHandleStyler().margin(value);
  factory ResizableHandleStyler.constraints(BoxConstraintsMix value) =>
      ResizableHandleStyler().constraints(value);
  factory ResizableHandleStyler.decoration(DecorationMix value) =>
      ResizableHandleStyler().decoration(value);
  factory ResizableHandleStyler.foregroundDecoration(DecorationMix value) =>
      ResizableHandleStyler().foregroundDecoration(value);
  factory ResizableHandleStyler.clipBehavior(Clip value) =>
      ResizableHandleStyler().clipBehavior(value);
  factory ResizableHandleStyler.color(Color value) =>
      ResizableHandleStyler().color(value);
  factory ResizableHandleStyler.gradient(GradientMix value) =>
      ResizableHandleStyler().gradient(value);
  factory ResizableHandleStyler.border(BoxBorderMix value) =>
      ResizableHandleStyler().border(value);
  factory ResizableHandleStyler.borderRadius(BorderRadiusGeometryMix value) =>
      ResizableHandleStyler().borderRadius(value);
  factory ResizableHandleStyler.elevation(ElevationShadow value) =>
      ResizableHandleStyler().elevation(value);
  factory ResizableHandleStyler.shadow(BoxShadowMix value) =>
      ResizableHandleStyler().shadow(value);
  factory ResizableHandleStyler.shadows(List<BoxShadowMix> value) =>
      ResizableHandleStyler().shadows(value);
  factory ResizableHandleStyler.width(double value) =>
      ResizableHandleStyler().width(value);
  factory ResizableHandleStyler.height(double value) =>
      ResizableHandleStyler().height(value);
  factory ResizableHandleStyler.size(double width, double height) =>
      ResizableHandleStyler().size(width, height);
  factory ResizableHandleStyler.minWidth(double value) =>
      ResizableHandleStyler().minWidth(value);
  factory ResizableHandleStyler.maxWidth(double value) =>
      ResizableHandleStyler().maxWidth(value);
  factory ResizableHandleStyler.minHeight(double value) =>
      ResizableHandleStyler().minHeight(value);
  factory ResizableHandleStyler.maxHeight(double value) =>
      ResizableHandleStyler().maxHeight(value);
  factory ResizableHandleStyler.scale(
    double scale, {
    Alignment alignment = .center,
  }) => ResizableHandleStyler().scale(scale, alignment: alignment);
  factory ResizableHandleStyler.rotate(
    double radians, {
    Alignment alignment = .center,
  }) => ResizableHandleStyler().rotate(radians, alignment: alignment);
  factory ResizableHandleStyler.translate(
    double x,
    double y, [
    double z = 0.0,
  ]) => ResizableHandleStyler().translate(x, y, z);
  factory ResizableHandleStyler.skew(double skewX, double skewY) =>
      ResizableHandleStyler().skew(skewX, skewY);
  factory ResizableHandleStyler.textStyle(TextStyler value) =>
      ResizableHandleStyler().textStyle(value);
  factory ResizableHandleStyler.image(DecorationImageMix value) =>
      ResizableHandleStyler().image(value);
  factory ResizableHandleStyler.shape(ShapeBorderMix value) =>
      ResizableHandleStyler().shape(value);
  factory ResizableHandleStyler.backgroundImage(
    ImageProvider image, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ResizableHandleStyler().backgroundImage(
    image,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ResizableHandleStyler.backgroundImageUrl(
    String url, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ResizableHandleStyler().backgroundImageUrl(
    url,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ResizableHandleStyler.backgroundImageAsset(
    String path, {
    BoxFit? fit,
    AlignmentGeometry? alignment,
    ImageRepeat repeat = .noRepeat,
  }) => ResizableHandleStyler().backgroundImageAsset(
    path,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
  );
  factory ResizableHandleStyler.linearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizableHandleStyler().linearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizableHandleStyler.radialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizableHandleStyler().radialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizableHandleStyler.sweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizableHandleStyler().sweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizableHandleStyler.foregroundLinearGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? begin,
    AlignmentGeometry? end,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizableHandleStyler().foregroundLinearGradient(
    colors: colors,
    stops: stops,
    begin: begin,
    end: end,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizableHandleStyler.foregroundRadialGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? radius,
    AlignmentGeometry? focal,
    double? focalRadius,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizableHandleStyler().foregroundRadialGradient(
    colors: colors,
    stops: stops,
    center: center,
    radius: radius,
    focal: focal,
    focalRadius: focalRadius,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizableHandleStyler.foregroundSweepGradient({
    required List<Color> colors,
    List<double>? stops,
    AlignmentGeometry? center,
    double? startAngle,
    double? endAngle,
    TileMode? tileMode,
    GradientTransform? transform,
  }) => ResizableHandleStyler().foregroundSweepGradient(
    colors: colors,
    stops: stops,
    center: center,
    startAngle: startAngle,
    endAngle: endAngle,
    tileMode: tileMode,
    transform: transform,
  );
  factory ResizableHandleStyler.transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) => ResizableHandleStyler().transform(value, alignment: alignment);
  factory ResizableHandleStyler.wrap(WidgetModifierConfig value) =>
      ResizableHandleStyler().wrap(value);

  ResizableHandleStyler alignment(AlignmentGeometry value) {
    return container(BoxStyler().alignment(value));
  }

  ResizableHandleStyler padding(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().padding(value));
  }

  ResizableHandleStyler margin(EdgeInsetsGeometryMix value) {
    return container(BoxStyler().margin(value));
  }

  ResizableHandleStyler constraints(BoxConstraintsMix value) {
    return container(BoxStyler().constraints(value));
  }

  ResizableHandleStyler decoration(DecorationMix value) {
    return container(BoxStyler().decoration(value));
  }

  ResizableHandleStyler foregroundDecoration(DecorationMix value) {
    return container(BoxStyler().foregroundDecoration(value));
  }

  ResizableHandleStyler clipBehavior(Clip value) {
    return container(BoxStyler().clipBehavior(value));
  }

  ResizableHandleStyler color(Color value) {
    return container(BoxStyler().color(value));
  }

  ResizableHandleStyler gradient(GradientMix value) {
    return container(BoxStyler().gradient(value));
  }

  ResizableHandleStyler border(BoxBorderMix value) {
    return container(BoxStyler().border(value));
  }

  ResizableHandleStyler borderRadius(BorderRadiusGeometryMix value) {
    return container(BoxStyler().borderRadius(value));
  }

  ResizableHandleStyler elevation(ElevationShadow value) {
    return container(BoxStyler().elevation(value));
  }

  ResizableHandleStyler shadow(BoxShadowMix value) {
    return container(BoxStyler().shadow(value));
  }

  ResizableHandleStyler shadows(List<BoxShadowMix> value) {
    return container(BoxStyler().shadows(value));
  }

  ResizableHandleStyler width(double value) {
    return container(BoxStyler().width(value));
  }

  ResizableHandleStyler height(double value) {
    return container(BoxStyler().height(value));
  }

  ResizableHandleStyler size(double width, double height) {
    return container(BoxStyler().size(width, height));
  }

  ResizableHandleStyler minWidth(double value) {
    return container(BoxStyler().minWidth(value));
  }

  ResizableHandleStyler maxWidth(double value) {
    return container(BoxStyler().maxWidth(value));
  }

  ResizableHandleStyler minHeight(double value) {
    return container(BoxStyler().minHeight(value));
  }

  ResizableHandleStyler maxHeight(double value) {
    return container(BoxStyler().maxHeight(value));
  }

  ResizableHandleStyler scale(double scale, {Alignment alignment = .center}) {
    return container(BoxStyler().scale(scale, alignment: alignment));
  }

  ResizableHandleStyler rotate(
    double radians, {
    Alignment alignment = .center,
  }) {
    return container(BoxStyler().rotate(radians, alignment: alignment));
  }

  ResizableHandleStyler translate(double x, double y, [double z = 0.0]) {
    return container(BoxStyler().translate(x, y, z));
  }

  ResizableHandleStyler skew(double skewX, double skewY) {
    return container(BoxStyler().skew(skewX, skewY));
  }

  ResizableHandleStyler textStyle(TextStyler value) {
    return container(BoxStyler().textStyle(value));
  }

  ResizableHandleStyler image(DecorationImageMix value) {
    return container(BoxStyler().image(value));
  }

  ResizableHandleStyler shape(ShapeBorderMix value) {
    return container(BoxStyler().shape(value));
  }

  ResizableHandleStyler backgroundImage(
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

  ResizableHandleStyler backgroundImageUrl(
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

  ResizableHandleStyler backgroundImageAsset(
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

  ResizableHandleStyler linearGradient({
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

  ResizableHandleStyler radialGradient({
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

  ResizableHandleStyler sweepGradient({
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

  ResizableHandleStyler foregroundLinearGradient({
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

  ResizableHandleStyler foregroundRadialGradient({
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

  ResizableHandleStyler foregroundSweepGradient({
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

  ResizableHandleStyler transform(
    Matrix4 value, {
    Alignment alignment = .center,
  }) {
    return container(BoxStyler().transform(value, alignment: alignment));
  }

  @override
  Set<String> get $stylerFieldNames => const {
    'container',
    'containerEffects',
    'grip',
    'restore',
    'restoreGap',
    'restoreIcon',
    'animation',
    'modifier',
    'variants',
  };

  /// Sets the container.
  ResizableHandleStyler container(BoxStyler value) {
    return merge(ResizableHandleStyler(container: value));
  }

  /// Sets the containerEffects.
  ResizableHandleStyler containerEffects(RemixBoxEffectsMix value) {
    return merge(ResizableHandleStyler(containerEffects: value));
  }

  /// Sets the grip.
  ResizableHandleStyler grip(BoxStyler value) {
    return merge(ResizableHandleStyler(grip: value));
  }

  /// Sets the restore.
  ResizableHandleStyler restore(BoxStyler value) {
    return merge(ResizableHandleStyler(restore: value));
  }

  /// Sets the restoreGap.
  ResizableHandleStyler restoreGap(double value) {
    return merge(ResizableHandleStyler(restoreGap: value));
  }

  /// Sets the restoreIcon.
  ResizableHandleStyler restoreIcon(IconStyler value) {
    return merge(ResizableHandleStyler(restoreIcon: value));
  }

  /// Sets the animation configuration.
  @override
  ResizableHandleStyler animate(AnimationConfig value) {
    return merge(ResizableHandleStyler(animation: value));
  }

  /// Sets the style variants.
  @override
  ResizableHandleStyler variants(
    List<VariantStyle<ResizableHandleSpec>> value,
  ) {
    return merge(ResizableHandleStyler(variants: value));
  }

  /// Wraps with a widget modifier.
  @override
  ResizableHandleStyler wrap(WidgetModifierConfig value) {
    return merge(ResizableHandleStyler(modifier: value));
  }

  /// Sets the widget modifier.
  ResizableHandleStyler modifier(WidgetModifierConfig value) {
    return merge(ResizableHandleStyler(modifier: value));
  }

  /// Merges with another [ResizableHandleStyler].
  @override
  ResizableHandleStyler merge(ResizableHandleStyler? other) {
    return ResizableHandleStyler.create(
      container: MixOps.merge($container, other?.$container),
      containerEffects: MixOps.merge(
        $containerEffects,
        other?.$containerEffects,
      ),
      grip: MixOps.merge($grip, other?.$grip),
      restore: MixOps.merge($restore, other?.$restore),
      restoreGap: MixOps.merge($restoreGap, other?.$restoreGap),
      restoreIcon: MixOps.merge($restoreIcon, other?.$restoreIcon),
      variants: MixOps.mergeVariants($variants, other?.$variants),
      modifier: MixOps.mergeModifier($modifier, other?.$modifier),
      animation: MixOps.mergeAnimation($animation, other?.$animation),
    );
  }

  /// Resolves to [StyleSpec<ResizableHandleSpec>] using [context].
  @override
  StyleSpec<ResizableHandleSpec> resolve(BuildContext context) {
    final spec = ResizableHandleSpec(
      container: MixOps.resolve(context, $container),
      containerEffects: MixOps.resolve(context, $containerEffects),
      grip: MixOps.resolve(context, $grip),
      restore: MixOps.resolve(context, $restore),
      restoreGap: MixOps.resolve(context, $restoreGap),
      restoreIcon: MixOps.resolve(context, $restoreIcon),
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
      ..add(DiagnosticsProperty('grip', $grip))
      ..add(DiagnosticsProperty('restore', $restore))
      ..add(DiagnosticsProperty('restoreGap', $restoreGap))
      ..add(DiagnosticsProperty('restoreIcon', $restoreIcon));
  }

  @override
  List<Object?> get props => [
    $container,
    $containerEffects,
    $grip,
    $restore,
    $restoreGap,
    $restoreIcon,
    $animation,
    $modifier,
    $variants,
  ];
}
