import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';

void main() {
  test('dunkles Theme: Texte ohne eigenen Stil sind hell', () {
    final text = AppTheme.dark.textTheme;
    for (final style in [text.bodyMedium, text.bodySmall, text.labelLarge]) {
      expect(style?.color, isNotNull);
      expect(style!.color!.computeLuminance(), greaterThan(0.5));
    }
  });

  test('helles Theme: Texte ohne eigenen Stil sind dunkel', () {
    final text = AppTheme.light.textTheme;
    expect(text.bodyMedium?.color, isNotNull);
    expect(text.bodyMedium!.color!.computeLuminance(), lessThan(0.5));
  });
}
