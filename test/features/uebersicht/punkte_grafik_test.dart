import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/core/punkte/punkte_verlauf.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/features/uebersicht/presentation/punkte_grafik.dart';

import '../../core/household/fake_household_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';
import '../../core/punkte/fake_punkte_repository.dart';

void main() {
  final jetzt = DateTime.utc(2026, 7, 23, 12);
  DateTime vor(int tage) => jetzt.subtract(Duration(days: tage));

  Future<void> pump(
    WidgetTester tester, {
    Map<String, int> stand = const {'u1': 36, 'u2': 52, 'u3': 21},
    List<Buchung> buchungen = const [],
    FakeMembersRepository? members,
    AppException? fehler,
    Size groesse = const Size(1000, 900),
  }) async {
    tester.view.physicalSize = groesse;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(child: PunkteGrafik(jetzt: jetzt)),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          membersRepositoryProvider.overrideWithValue(
            members ?? FakeMembersRepository(),
          ),
          punkteRepositoryProvider.overrideWithValue(
            FakePunkteRepository(
              punkte: stand,
              verlauf: buchungen,
              error: fehler,
            ),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            GlobalMaterialLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('zeigt je Person Avatar und Stand', (tester) async {
    await pump(tester);

    for (final stand in ['36', '52', '21']) {
      expect(find.text(stand), findsOneWidget, reason: stand);
    }
    // Avatare am Linienende: Anfangsbuchstabe bzw. Icon.
    expect(find.text('A'), findsOneWidget);
    expect(find.text('🐱'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('Krone nur für Platz 1', (tester) async {
    await pump(tester);

    expect(find.byIcon(Icons.workspace_premium_rounded), findsOneWidget);
  });

  testWidgets('Gleichstand an der Spitze: beide bekommen die Krone', (
    tester,
  ) async {
    await pump(tester, stand: const {'u1': 10, 'u2': 10, 'u3': 4});

    expect(find.byIcon(Icons.workspace_premium_rounded), findsNWidgets(2));
  });

  testWidgets('ohne Punkte keine Krone', (tester) async {
    await pump(tester, stand: const {});

    expect(find.byIcon(Icons.workspace_premium_rounded), findsNothing);
  });

  testWidgets('Umschalten Woche/Monat/Gesamt lässt den Stand stehen', (
    tester,
  ) async {
    await pump(tester, buchungen: [Buchung('u1', vor(20), 5)]);

    for (final zeitraum in ['Monat', 'Gesamt', 'Woche']) {
      await tester.tap(find.text(zeitraum));
      await tester.pumpAndSettle();
      expect(find.text('36'), findsOneWidget, reason: zeitraum);
    }
  });

  testWidgets('Fehler beim Laden zeigt Text statt Grafik', (tester) async {
    await pump(tester, fehler: const NetworkException('Kaputt'));

    expect(find.text('Punkte konnten nicht geladen werden'), findsOneWidget);
  });

  testWidgets('ohne Mitglieder steht ein Leertext da', (tester) async {
    await pump(tester, members: FakeMembersRepository(members: const []));

    expect(find.text('Noch keine Personen'), findsOneWidget);
  });

  testWidgets('Handy-Breite läuft ohne Überlauf', (tester) async {
    await pump(
      tester,
      groesse: const Size(390, 844),
      buchungen: [
        Buchung('u1', vor(2), 4),
        Buchung('u2', vor(1), -30),
        Buchung('u3', vor(3), 8),
      ],
    );

    expect(tester.takeException(), isNull);
  });
}
