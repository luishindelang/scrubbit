import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';

import '../../test_app.dart';

void main() {
  for (final (tooltip, title) in [
    ('Gutscheine', 'Gutscheine'),
    ('Nutzer-Einstellungen', 'Nutzer-Einstellungen'),
    ('Zuverlässigkeit', 'Zuverlässigkeit'),
  ]) {
    testWidgets('Übersicht führt zu $title', (tester) async {
      await tester.pumpWidget(
        await buildTestApp(initialLocation: AppRoute.uebersicht.path),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Übersicht & Punkte'), findsOneWidget);

      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
    });
  }
}
