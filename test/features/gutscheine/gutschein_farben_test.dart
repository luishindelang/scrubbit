import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/hex_color.dart';
import 'package:scrubbit/features/gutscheine/domain/gutschein_farben.dart';

void main() {
  test('zwölf verschiedene, gültige Farben', () {
    expect(gutscheinFarben, hasLength(12));
    expect(gutscheinFarben.toSet(), hasLength(12));
    for (final hex in gutscheinFarben) {
      expect(parseHexColor(hex), isNotNull, reason: hex);
    }
  });

  test('beginnt bei Gelb und endet bei Creme (Farbkreis)', () {
    expect(gutscheinFarben.first, 'f6e7a6');
    expect(gutscheinFarben.last, 'f4e6cf');
  });
}
