import 'package:flutter/material.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_template/core/network/network.dart';
import 'package:flutter_template/features/settings/application/portal_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  Future<void> pumpSettings(
    WidgetTester tester, {
    required List<Uri> opened,
    bool hasSupabase = true,
    bool openerResult = true,
  }) async {
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.settings.path,
        overrides: [
          hasSupabaseProvider.overrideWithValue(hasSupabase),
          portalOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return openerResult;
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('Tippen auf Haushalt öffnet Portal /household', (tester) async {
    final opened = <Uri>[];
    await pumpSettings(tester, opened: opened);

    await tapText(tester, 'Haushalt');

    expect(opened, [Uri.parse('https://auth.mlhomeit.de/household')]);
  });

  testWidgets('Tippen auf Konto verwalten öffnet Portal /settings', (
    tester,
  ) async {
    final opened = <Uri>[];
    await pumpSettings(tester, opened: opened);

    await tapText(tester, 'Konto verwalten');

    expect(opened, [Uri.parse('https://auth.mlhomeit.de/settings')]);
  });

  testWidgets('Opener gibt false: SnackBar zeigt Fehlermeldung', (
    tester,
  ) async {
    final opened = <Uri>[];
    await pumpSettings(tester, opened: opened, openerResult: false);

    await tapText(tester, 'Konto verwalten');

    expect(find.text('Portal konnte nicht geöffnet werden.'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('Opener gibt true: keine Fehlermeldung', (tester) async {
    final opened = <Uri>[];
    await pumpSettings(tester, opened: opened);

    await tapText(tester, 'Haushalt');

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('ohne Backend gibt es keinen Konto-Abschnitt', (tester) async {
    final opened = <Uri>[];
    await pumpSettings(tester, opened: opened, hasSupabase: false);

    expect(find.text('Haushalt', skipOffstage: false), findsNothing);
    expect(find.text('Konto verwalten', skipOffstage: false), findsNothing);
  });
}
