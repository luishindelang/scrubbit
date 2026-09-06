import 'package:flutter/material.dart';
import 'package:flutter_template/app/router/app_router.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_app.dart';

void main() {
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

  testWidgets('Notiz-Icon öffnet Notizen', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.tap(find.byIcon(Icons.notes));
    await tester.pumpAndSettle();
    expect(find.text('Notizen'), findsWidgets);
  });

  testWidgets('unbekannter Pfad zeigt NotFound', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: '/gibt-es-nicht'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Seite nicht gefunden'), findsOneWidget);
  });

  group('authRedirect', () {
    String? call({required bool loggedIn, required String location}) =>
        authRedirect(hasSupabase: true, loggedIn: loggedIn, location: location);

    test('ohne Backend nie umleiten', () {
      expect(
        authRedirect(hasSupabase: false, loggedIn: false, location: '/'),
        isNull,
      );
    });

    test('nicht eingeloggt: alles außer Login geht zum Login', () {
      expect(call(loggedIn: false, location: '/'), AppRoute.login.path);
      expect(call(loggedIn: false, location: '/settings'), AppRoute.login.path);
      expect(call(loggedIn: false, location: '/login'), isNull);
    });

    test('eingeloggt: Login geht zu Home, Rest bleibt', () {
      expect(call(loggedIn: true, location: '/login'), AppRoute.home.path);
      expect(call(loggedIn: true, location: '/'), isNull);
      expect(call(loggedIn: true, location: '/settings'), isNull);
    });
  });
}
