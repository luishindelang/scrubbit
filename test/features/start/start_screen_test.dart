import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  testWidgets('Start zeigt Titel und führt zu Kalender und Übersicht', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Start'), findsOneWidget);

    await tester.tap(find.byTooltip('Kalender'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Kalender'), findsOneWidget);
  });

  testWidgets('Punkte-Knopf öffnet die Übersicht', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Übersicht & Punkte'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Übersicht & Punkte'), findsOneWidget);
  });
}
