import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/app/router/app_router.dart';

import '../test_app.dart';

void main() {
  setUp(() => appRouter.go('/'));

  testWidgets('startet auf Home', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    expect(find.text('Home'), findsWidgets);
  });

  testWidgets('Zahnrad öffnet Einstellungen', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Einstellungen'), findsWidgets);
  });

  testWidgets('unbekannter Pfad zeigt NotFound', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    appRouter.go('/gibt-es-nicht');
    await tester.pumpAndSettle();
    expect(find.text('Seite nicht gefunden'), findsOneWidget);
  });
}
