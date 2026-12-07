import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/widgets/segment_schalter.dart';

void main() {
  Widget schalter(String? gewaehlt, ValueChanged<String> onGewaehlt) =>
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SegmentSchalter<String>(
            optionen: const {'a': 'Eins', 'b': 'Zwei'},
            gewaehlt: gewaehlt,
            onGewaehlt: onGewaehlt,
          ),
        ),
      );

  testWidgets('Antippen meldet den Wert', (tester) async {
    final gemeldet = <String>[];
    await tester.pumpWidget(schalter('a', gemeldet.add));

    await tester.tap(find.text('Zwei'));

    expect(gemeldet, ['b']);
  });

  testWidgets('gewaehlt null markiert nichts', (tester) async {
    await tester.pumpWidget(schalter(null, (_) {}));

    for (final text in ['Eins', 'Zwei']) {
      expect(
        tester.getSemantics(find.text(text)),
        isSemantics(isButton: true, isSelected: false),
        reason: text,
      );
    }
  });
}
