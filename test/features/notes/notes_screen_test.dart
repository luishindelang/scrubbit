import 'package:flutter/material.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

/// Legt über die UI eine Notiz mit [title] und [body] an. Danach ist die
/// Liste wieder sichtbar.
Future<void> _createNote(
  WidgetTester tester, {
  required String title,
  required String body,
}) async {
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();

  await tester.enterText(find.widgetWithText(TextFormField, 'Titel'), title);
  await tester.enterText(find.widgetWithText(TextFormField, 'Text'), body);

  await tester.tap(find.text('Speichern'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('leere Liste zeigt Hinweis', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.notes.path),
    );
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Notizen'), findsOneWidget);
  });

  testWidgets('Plus öffnet Formular, Speichern zeigt Notiz in Liste', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.notes.path),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Neue Notiz'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Titel'),
      'Einkaufen',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Text'),
      'Milch, Brot',
    );
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Neue Notiz'), findsNothing);
    expect(find.text('Einkaufen'), findsOneWidget);
  });

  testWidgets('leerer Titel zeigt Validierungsfehler', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.notes.path),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Titel darf nicht leer sein'), findsOneWidget);
    expect(find.text('Neue Notiz'), findsOneWidget);
  });

  testWidgets('Antippen zeigt Text der Notiz', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.notes.path),
    );
    await tester.pumpAndSettle();

    await _createNote(tester, title: 'Einkaufen', body: 'Milch, Brot');

    await tester.tap(find.widgetWithText(ListTile, 'Einkaufen'));
    await tester.pumpAndSettle();

    expect(find.text('Milch, Brot'), findsOneWidget);
  });

  testWidgets('Löschen im Detail entfernt Notiz aus Liste', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.notes.path),
    );
    await tester.pumpAndSettle();

    await _createNote(tester, title: 'Einkaufen', body: 'Milch, Brot');

    await tester.tap(find.widgetWithText(ListTile, 'Einkaufen'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Notizen'), findsOneWidget);
  });
}
