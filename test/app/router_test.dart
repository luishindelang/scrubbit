import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/app/app.dart';
import 'package:flutter_template/app/router/app_router.dart';

void main() {
  setUp(() => appRouter.go('/'));

  testWidgets('startet auf Home', (tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('Home'), findsWidgets);
  });

  testWidgets('Zahnrad öffnet Einstellungen', (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Einstellungen'), findsWidgets);
  });

  testWidgets('unbekannter Pfad zeigt NotFound', (tester) async {
    await tester.pumpWidget(const App());
    appRouter.go('/gibt-es-nicht');
    await tester.pumpAndSettle();
    expect(find.text('Seite nicht gefunden'), findsOneWidget);
  });
}
