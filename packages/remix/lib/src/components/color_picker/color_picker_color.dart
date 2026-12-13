part of 'color_picker.dart';

int _channel(double value) => (value * 255).round().clamp(0, 255);

/// Reads [color] into HSV without losing what a gray or black color cannot
/// carry: a gray keeps [previous]'s hue, and black keeps its saturation too.
HSVColor _hsvFromColor(Color color, HSVColor previous) {
  final next = HSVColor.fromColor(color);
  if (next.value == 0) {
    return next.withHue(previous.hue).withSaturation(previous.saturation);
  }
  if (next.saturation == 0) return next.withHue(previous.hue);

  return next;
}

bool _sameColor(Color a, Color b) => a.toARGB32() == b.toARGB32();

String _formatHex(Color color) {
  String pair(double value) =>
      _channel(value).toRadixString(16).padLeft(2, '0').toUpperCase();
  final alpha = _channel(color.a) == 255 ? '' : pair(color.a);

  return '#${pair(color.r)}${pair(color.g)}${pair(color.b)}$alpha';
}

Color? _tryParseHex(String text) {
  var digits = text.trim();
  if (digits.startsWith('#')) digits = digits.substring(1);
  if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(digits)) return null;
  if (digits.length == 3 || digits.length == 4) {
    digits = digits.split('').map((digit) => '$digit$digit').join();
  }
  if (digits.length != 6 && digits.length != 8) return null;
  int pair(int index) =>
      int.parse(digits.substring(index * 2, index * 2 + 2), radix: 16);

  return Color.fromARGB(
    digits.length == 8 ? pair(3) : 255,
    pair(0),
    pair(1),
    pair(2),
  );
}
