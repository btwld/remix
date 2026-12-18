import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:mix/mix.dart';

/// One resolved value of a component's style, such as `height 36` or
/// `backgroundColor #FAFAFA`.
@immutable
class ResolvedProp {
  const ResolvedProp(this.path, this.value, {this.swatch});

  /// Dotted path from the component's root box, such as `label.fontWeight`.
  final String path;

  /// The value as shown in the specs panel.
  final String value;

  /// The color to draw beside [value], for color props.
  final Color? swatch;

  @override
  bool operator ==(Object other) =>
      other is ResolvedProp &&
      other.path == path &&
      other.value == value &&
      other.swatch == swatch;

  @override
  int get hashCode => Object.hash(path, value, swatch);

  @override
  String toString() => '$path: $value';
}

/// Flattens a resolved Mix [spec] into the values a designer checks:
/// sizes, spacing, radii, colors and type.
///
/// It walks the spec's diagnostics, so any Remix or Mix spec works without
/// a per-component list. Layout plumbing (alignments, directions, flags) and
/// unset values are left out. Box names (`container`) and the wrappers
/// between a field and its value (`spec`, `box`, `flex`, `style`,
/// `decoration`, `constraints`) are dropped from paths, so
/// `container.box.padding` reads as `padding` and
/// `trigger.container.box.constraints.minHeight` as `trigger.minHeight`.
List<ResolvedProp> resolvedProps(Object spec) {
  final props = <ResolvedProp>[];
  _walkSpec(spec, '', props);

  return props;
}

/// Names that hold a spec's subparts rather than a visible value.
const _transparentSegments = {
  'spec',
  'box',
  'flex',
  'style',
  'decoration',
  'constraints',
};

/// The box of a Remix component spec or part, such as `trigger.container`.
const _boxSegment = 'container';

String _join(String path, String name) => path.isEmpty ? name : '$path.$name';

void _walkSpec(Object spec, String path, List<ResolvedProp> out) {
  if (spec is! Diagnosticable) return;

  for (final node in spec.toDiagnosticsNode().getProperties()) {
    final name = node.name;
    if (name == null || node is! DiagnosticsProperty) continue;
    final value = node.value;
    if (value == null) continue;

    final childPath =
        _transparentSegments.contains(name) ||
            (name == _boxSegment && value is StyleSpec)
        ? path
        : _join(path, name);
    _walkValue(value, childPath, out);
  }
}

void _walkValue(Object value, String path, List<ResolvedProp> out) {
  switch (value) {
    case StyleSpec(:final spec):
      _walkSpec(spec, path, out);
    case Spec():
      _walkSpec(value, path, out);
    case Color():
      out.add(ResolvedProp(path, formatColor(value), swatch: value));
    case BoxConstraints():
      _constraints(value, path, out);
    case EdgeInsetsGeometry():
      _insets(value, path, out);
    case BoxDecoration():
      _boxDecoration(value, path, out);
    case ShapeDecoration(:final color):
      if (color != null) {
        out.add(
          ResolvedProp(
            _join(path, 'backgroundColor'),
            formatColor(color),
            swatch: color,
          ),
        );
      }
    case BorderRadiusGeometry():
      out.add(ResolvedProp(path, _radius(value)));
    case Radius(:final x, :final y):
      out.add(ResolvedProp(path, x == y ? _num(x) : '${_num(x)} ${_num(y)}'));
    case TextStyle():
      _textStyle(value, path, out);
    case Duration():
      out.add(ResolvedProp(path, '${value.inMilliseconds}ms'));
    case num() when value.isFinite:
      out.add(ResolvedProp(path, _num(value)));
  }
}

void _constraints(BoxConstraints c, String path, List<ResolvedProp> out) {
  void axis(String size, double min, double max) {
    if (min == max && min.isFinite) {
      out.add(ResolvedProp(_join(path, size), _num(min)));

      return;
    }
    final capitalized = size[0].toUpperCase() + size.substring(1);
    if (min > 0) {
      out.add(ResolvedProp(_join(path, 'min$capitalized'), _num(min)));
    }
    if (max.isFinite) {
      out.add(ResolvedProp(_join(path, 'max$capitalized'), _num(max)));
    }
  }

  axis('height', c.minHeight, c.maxHeight);
  axis('width', c.minWidth, c.maxWidth);
}

void _insets(EdgeInsetsGeometry insets, String path, List<ResolvedProp> out) {
  final (start, top, end, bottom) = switch (insets) {
    EdgeInsets(:final left, :final top, :final right, :final bottom) => (
      left,
      top,
      right,
      bottom,
    ),
    EdgeInsetsDirectional(
      :final start,
      :final top,
      :final end,
      :final bottom,
    ) =>
      (start, top, end, bottom),
    _ => (
      insets.horizontal / 2,
      insets.vertical / 2,
      insets.horizontal / 2,
      insets.vertical / 2,
    ),
  };

  if (start == end && top == bottom) {
    if (start == top) {
      if (start != 0) out.add(ResolvedProp(path, _num(start)));

      return;
    }
    if (start != 0) out.add(ResolvedProp('$path.horizontal', _num(start)));
    if (top != 0) out.add(ResolvedProp('$path.vertical', _num(top)));

    return;
  }
  for (final (side, v) in [
    ('top', top),
    ('end', end),
    ('bottom', bottom),
    ('start', start),
  ]) {
    if (v != 0) out.add(ResolvedProp('$path.$side', _num(v)));
  }
}

void _boxDecoration(BoxDecoration d, String path, List<ResolvedProp> out) {
  if (d.color case final color?) {
    out.add(
      ResolvedProp(
        _join(path, 'backgroundColor'),
        formatColor(color),
        swatch: color,
      ),
    );
  }
  if (d.borderRadius case final radius?) {
    out.add(ResolvedProp(_join(path, 'borderRadius'), _radius(radius)));
  }
  if (d.border case final Border border? when border.isUniform) {
    final side = border.top;
    if (side.style != BorderStyle.none && side.width > 0 && side.color.a > 0) {
      out
        ..add(ResolvedProp(_join(path, 'border.width'), _num(side.width)))
        ..add(
          ResolvedProp(
            _join(path, 'border.color'),
            formatColor(side.color),
            swatch: side.color,
          ),
        );
    }
  }
  if (d.boxShadow case final shadows? when shadows.isNotEmpty) {
    out.add(
      ResolvedProp(
        _join(path, 'shadow'),
        shadows.map(_shadow).join(', '),
        swatch: shadows.first.color,
      ),
    );
  }
  if (d.gradient != null) {
    out.add(
      ResolvedProp(_join(path, 'gradient'), d.gradient!.runtimeType.toString()),
    );
  }
}

void _textStyle(TextStyle s, String path, List<ResolvedProp> out) {
  if (s.fontSize case final size?) {
    final family = s.fontFamily?.split('/').last;
    final line = s.height == null ? null : _num(size * s.height!);
    out.add(
      ResolvedProp(
        _join(path, 'textStyle'),
        [?family, line == null ? _num(size) : '${_num(size)}/$line'].join(' '),
      ),
    );
  }
  if (s.fontWeight case final weight?) {
    out.add(ResolvedProp(_join(path, 'fontWeight'), '${weight.value}'));
  }
  if (s.letterSpacing case final spacing? when spacing != 0) {
    out.add(ResolvedProp(_join(path, 'letterSpacing'), _num(spacing)));
  }
  if (s.color case final color?) {
    out.add(
      ResolvedProp(_join(path, 'color'), formatColor(color), swatch: color),
    );
  }
}

String _radius(BorderRadiusGeometry radius) {
  final r = radius.resolve(TextDirection.ltr);
  final corners = [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft];
  if (corners.every((c) => c.x == c.y && c.x == corners.first.x)) {
    return _num(corners.first.x);
  }

  return corners.map((c) => _num(c.x)).join(' ');
}

String _shadow(BoxShadow s) =>
    '${_num(s.offset.dx)} ${_num(s.offset.dy)} ${_num(s.blurRadius)}'
    '${s.spreadRadius == 0 ? '' : ' ${_num(s.spreadRadius)}'} '
    '${formatColor(s.color)}';

/// `#RRGGBB`, with the opacity after it when the color is not opaque
/// (`#000000 40%`).
String formatColor(Color color) {
  int channel(double v) => (v * 255).round().clamp(0, 255);
  final hex = [color.r, color.g, color.b]
      .map((v) => channel(v).toRadixString(16).padLeft(2, '0'))
      .join()
      .toUpperCase();
  final alpha = (color.a * 100).round();

  return alpha == 100 ? '#$hex' : '#$hex $alpha%';
}

/// Whole numbers without a decimal point; others to at most two places.
String _num(num value) {
  if (value == value.roundToDouble()) return '${value.round()}';

  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

/// A titled run of [props] in the inspector, such as `Layout` or `label`.
@immutable
class SpecGroup {
  const SpecGroup(this.label, this.props);

  final String label;
  final List<ResolvedProp> props;

  @override
  String toString() => '$label: $props';
}

/// The group of each property name of a component's own box.
const _ownGroups = {
  'padding': 'Layout',
  'margin': 'Layout',
  'height': 'Layout',
  'width': 'Layout',
  'minHeight': 'Layout',
  'maxHeight': 'Layout',
  'minWidth': 'Layout',
  'maxWidth': 'Layout',
  'spacing': 'Layout',
  'gap': 'Layout',
  'borderRadius': 'Border',
  'border': 'Border',
  'backgroundColor': 'Fill',
  'opacity': 'Fill',
  'shadow': 'Fill',
  'gradient': 'Fill',
  'textStyle': 'Text',
  'fontWeight': 'Text',
  'letterSpacing': 'Text',
  'color': 'Text',
};

const _ownOrder = ['Layout', 'Border', 'Fill', 'Text'];

/// Whether [prop] is a duration, which the Motion tab shows instead of the
/// inspector.
bool isMotionProp(ResolvedProp prop) => _duration.hasMatch(prop.value);

final _duration = RegExp(r'^\d+ms$');

/// Sorts [props] into the inspector's sections: the component's own box
/// first (Layout, Border, Fill, Text), then one section per part, named
/// after it (`label`, `icon`), in the order the spec lists them. Durations
/// are left out; see [isMotionProp].
List<SpecGroup> groupSpecProps(List<ResolvedProp> props) {
  final own = <String, List<ResolvedProp>>{};
  final parts = <String, List<ResolvedProp>>{};
  final other = <ResolvedProp>[];
  for (final prop in props) {
    if (isMotionProp(prop)) continue;
    final segments = prop.path.split('.');
    if (_ownGroups[segments.first] case final group?) {
      own.putIfAbsent(group, () => []).add(prop);
    } else if (segments.length > 1) {
      parts.putIfAbsent(segments.first, () => []).add(prop);
    } else {
      other.add(prop);
    }
  }

  return [
    for (final label in _ownOrder)
      if (own[label] case final props?) SpecGroup(label, props),
    for (final MapEntry(:key, :value) in parts.entries) SpecGroup(key, value),
    if (other.isNotEmpty) SpecGroup('Other', other),
  ];
}
