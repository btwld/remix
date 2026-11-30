part of 'color_picker.dart';

const _hueStops = <Color>[
  Color(0xFFFF0000),
  Color(0xFFFFFF00),
  Color(0xFF00FF00),
  Color(0xFF00FFFF),
  Color(0xFF0000FF),
  Color(0xFFFF00FF),
  Color(0xFFFF0000),
];

@immutable
class _Checker {
  const _Checker(this.color, this.background, this.size);

  _Checker.of(ColorPickerSpec spec)
    : color = spec.checkerColor ?? const Color(0xFFE0E0E0),
      background = spec.checkerBackground ?? const Color(0xFFFFFFFF),
      size = math.max(spec.checkerSize ?? 5, 1);

  final Color color;
  final Color background;
  final double size;

  void paint(Canvas canvas, Size area) {
    canvas.drawRect(Offset.zero & area, Paint()..color = background);
    final paint = Paint()..color = color;
    for (var row = 0; row * size < area.height; row++) {
      for (
        var column = row.isEven ? 1 : 0;
        column * size < area.width;
        column += 2
      ) {
        canvas.drawRect(
          Rect.fromLTWH(column * size, row * size, size, size),
          paint,
        );
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _Checker &&
      other.color == color &&
      other.background == background &&
      other.size == size;

  @override
  int get hashCode => Object.hash(color, background, size);
}

/// The outline a fill is clipped to, read from the box that surrounds it.
RRect _clipOf(BoxSpec box, Size size, TextDirection direction) {
  final rect = Offset.zero & size;
  final decoration = box.decoration;
  if (decoration is BoxDecoration) {
    if (decoration.shape == BoxShape.circle) {
      return RRect.fromRectAndRadius(
        Rect.fromCircle(center: rect.center, radius: size.shortestSide / 2),
        Radius.circular(size.shortestSide / 2),
      );
    }
    final radius = decoration.borderRadius?.resolve(direction);
    if (radius != null) return radius.toRRect(rect);
  }

  return RRect.fromRectAndRadius(rect, Radius.zero);
}

abstract class _ClippedPainter extends CustomPainter {
  const _ClippedPainter(this.box, this.direction);

  final BoxSpec box;
  final TextDirection direction;

  void paintFill(Canvas canvas, Size size);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRRect(_clipOf(box, size, direction));
    paintFill(canvas, size);
    canvas.restore();
  }
}

/// Saturation grows from the start edge, brightness from the bottom edge,
/// over the pure hue.
class _AreaPainter extends _ClippedPainter {
  const _AreaPainter(super.box, super.direction, this.hue);

  final double hue;

  @override
  void paintFill(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rtl = direction == TextDirection.rtl;
    canvas
      ..drawRect(
        rect,
        Paint()..color = HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
            end: rtl ? Alignment.centerLeft : Alignment.centerRight,
            colors: const [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xFF000000), Color(0x00000000)],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_AreaPainter old) =>
      old.hue != hue || old.box != box || old.direction != direction;
}

/// A bar whose gradient starts and ends where the thumb's center can reach,
/// so the color under the thumb is the value it reports.
class _TrackPainter extends _ClippedPainter {
  const _TrackPainter(
    super.box,
    super.direction, {
    required this.colors,
    required this.inset,
    this.checker,
  });

  final List<Color> colors;
  final double inset;
  final _Checker? checker;

  @override
  void paintFill(Canvas canvas, Size size) {
    checker?.paint(canvas, size);
    final rtl = direction == TextDirection.rtl;
    final travel = Rect.fromLTRB(inset, 0, size.width - inset, size.height);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
          end: rtl ? Alignment.centerLeft : Alignment.centerRight,
          colors: colors,
        ).createShader(travel),
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      !listEquals(old.colors, colors) ||
      old.inset != inset ||
      old.checker != checker ||
      old.box != box ||
      old.direction != direction;
}

/// One color, over the checker when it is not opaque.
class _FillPainter extends _ClippedPainter {
  const _FillPainter(super.box, super.direction, this.color, this.checker);

  final Color color;
  final _Checker checker;

  @override
  void paintFill(Canvas canvas, Size size) {
    if (color.a < 1) checker.paint(canvas, size);
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FillPainter old) =>
      old.color != color ||
      old.checker != checker ||
      old.box != box ||
      old.direction != direction;
}
