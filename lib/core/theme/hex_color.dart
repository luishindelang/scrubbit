import 'dart:ui';

/// Akzeptiert sechs Hex-Zeichen, optional mit führendem `#`; sonst null.
Color? parseHexColor(String input) {
  final hex = input.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex, radix: 16));
}

/// Schrift auf einer Farbe aus Daten; die ist in Hell und Dunkel gleich.
Color onDataColor(Color background) => background.computeLuminance() > 0.18
    ? const Color(0xFF000000)
    : const Color(0xFFFFFFFF);

String toHexColor(Color color) => (color.toARGB32() & 0xFFFFFF)
    .toRadixString(16)
    .padLeft(6, '0')
    .toUpperCase();
