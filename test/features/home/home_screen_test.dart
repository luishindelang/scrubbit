import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  testWidgets('Sekundär-Knopf nutzt den Tonal-Stil', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Sekundär'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Sekundär'), findsNothing);
  });
}
