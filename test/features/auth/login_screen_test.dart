import 'package:flutter/material.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  testWidgets(
    'Login-Screen zeigt Felder, Anmelde-Knopf und Einladungs-Hinweis',
    (tester) async {
      await tester.pumpWidget(
        await buildTestApp(initialLocation: AppRoute.login.path),
      );
      await tester.pumpAndSettle();

      expect(find.text('E-Mail'), findsOneWidget);
      expect(find.text('Passwort'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Anmelden'), findsOneWidget);
      expect(find.text('Konto erstellen'), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.text('Noch kein Konto? Lass dich einladen.'), findsOneWidget);
    },
  );

  testWidgets('leere Eingaben zeigen Validierungsfehler', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.login.path),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Anmelden'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte eine gültige E-Mail eingeben.'), findsOneWidget);
    expect(find.text('Mindestens 6 Zeichen.'), findsOneWidget);
  });
}
