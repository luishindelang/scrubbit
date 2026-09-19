import 'dart:ui';

import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseHexColor wandelt einen Hex-String in eine Farbe um', () {
    expect(parseHexColor('#d32f2f'), const Color(0xFFD32F2F));
  });

  test('toHexColor ist die Umkehrung von parseHexColor', () {
    final color = parseHexColor('#d32f2f')!;

    expect(toHexColor(color), 'D32F2F');
  });

  test('parseHexColor liefert null bei ungültigem Eingabewert', () {
    expect(parseHexColor('ZZZ'), isNull);
  });
}
