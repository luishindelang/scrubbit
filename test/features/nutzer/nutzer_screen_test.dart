import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';

import '../../test_app.dart';

void main() {
  testWidgets('Route nutzer zeigt den Titel', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.nutzer.path),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Nutzer-Einstellungen'), findsOneWidget);
  });
}
