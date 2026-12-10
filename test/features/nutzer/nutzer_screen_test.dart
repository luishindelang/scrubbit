import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/einstellungen/einstellungen.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/portal/portal_provider.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';

import '../../core/einstellungen/fake_einstellungen_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../test_app.dart';
import '../../core/nutzer/fake_members_repository.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    FakeMembersRepository repository, {
    List<Uri>? opened,
    bool portalOpens = true,
    FakeEinstellungenRepository? einstellungen,
    bool kind = false,
  }) async {
    // Hoch genug, damit alle Karten und der Knopf darunter gebaut sind.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.nutzer.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          membersRepositoryProvider.overrideWithValue(repository),
          einstellungenRepositoryProvider.overrideWithValue(
            einstellungen ?? FakeEinstellungenRepository(),
          ),
          portalOpenerProvider.overrideWithValue((uri) async {
            opened?.add(uri);
            return portalOpens;
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();
    if (kind) {
      await ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      ).read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
  }

  Finder schalter(String text) => find.widgetWithText(SwitchListTile, text);
  const strafpunkte = 'Strafpunkte bei wichtigen Aufgaben';
  const verpasste = 'Verpasste automatisch wichtig machen';

  Finder inCard(String userId, Finder matching) =>
      find.descendant(of: find.byKey(ValueKey(userId)), matching: matching);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Route nutzer zeigt den Titel', (tester) async {
    await pumpScreen(tester, FakeMembersRepository());

    expect(find.widgetWithText(AppBar, 'Nutzer-Einstellungen'), findsOneWidget);
  });

  testWidgets('zeigt je Mitglied Namen und Anfangsbuchstaben oder Icon', (
    tester,
  ) async {
    await pumpScreen(tester, FakeMembersRepository());

    expect(inCard('u1', find.text('alex')), findsOneWidget);
    expect(inCard('u1', find.text('A')), findsOneWidget);
    expect(inCard('u2', find.text('🐱')), findsOneWidget);
  });

  testWidgets('Nutzer-Karten haben Abstand zueinander', (tester) async {
    await pumpScreen(tester, FakeMembersRepository());

    Rect card(String userId) =>
        tester.getRect(inCard(userId, find.byType(Card)));
    final gap = card('u2').top - card('u1').bottom;

    expect(gap, AppSpacing.md);
  });

  testWidgets('Farbe antippen speichert sie für dieses Mitglied', (
    tester,
  ) async {
    final repository = FakeMembersRepository();
    await pumpScreen(tester, repository);

    await tap(tester, inCard('u2', find.byTooltip('Farbe 4')));

    expect(repository.saved.single.$2.map((m) => m.farbe), [
      'ffc342',
      '9482b8',
      '2596c7',
    ]);
  });

  testWidgets('Icon entfernen speichert und zeigt den Anfangsbuchstaben', (
    tester,
  ) async {
    final repository = FakeMembersRepository();
    await pumpScreen(tester, repository);

    await tap(tester, inCard('u2', find.byTooltip('Icon entfernen')));

    expect(repository.saved.single.$2[1].icon, isNull);
    expect(inCard('u2', find.text('B')), findsOneWidget);
  });

  testWidgets('Icon wählen übernimmt nur das erste Zeichen', (tester) async {
    final repository = FakeMembersRepository();
    await pumpScreen(tester, repository);

    await tap(tester, inCard('u1', find.byTooltip('Icon wählen')));
    await tester.enterText(find.byType(TextField), '🦊x');
    await tap(tester, find.text('Übernehmen'));

    expect(repository.saved.single.$2.first.icon, '🦊');
    expect(inCard('u1', find.text('🦊')), findsOneWidget);
  });

  testWidgets('leeres Icon-Feld ändert nichts', (tester) async {
    final repository = FakeMembersRepository();
    await pumpScreen(tester, repository);

    await tap(tester, inCard('u2', find.byTooltip('Icon wählen')));
    await tester.enterText(find.byType(TextField), '');
    await tap(tester, find.text('Übernehmen'));

    expect(repository.saved, isEmpty);
    expect(inCard('u2', find.text('🐱')), findsOneWidget);
  });

  testWidgets('Nutzer hinzufügen öffnet im Portal den Haushalt', (
    tester,
  ) async {
    final opened = <Uri>[];
    await pumpScreen(tester, FakeMembersRepository(), opened: opened);

    await tap(tester, find.text('Nutzer hinzufügen'));

    expect(opened, [portalUri(PortalPage.household)]);
  });

  testWidgets('Nutzer entfernen öffnet im Portal den Haushalt', (tester) async {
    final opened = <Uri>[];
    await pumpScreen(tester, FakeMembersRepository(), opened: opened);

    await tap(tester, inCard('u1', find.byTooltip('Nutzer entfernen')));

    expect(opened, [portalUri(PortalPage.household)]);
  });

  testWidgets('öffnet das Portal nicht, erscheint eine Meldung', (
    tester,
  ) async {
    await pumpScreen(tester, FakeMembersRepository(), portalOpens: false);

    await tap(tester, find.text('Nutzer hinzufügen'));

    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('leere Liste zeigt Hinweis und den Hinzufügen-Knopf', (
    tester,
  ) async {
    await pumpScreen(tester, FakeMembersRepository(members: const []));

    expect(find.text('Noch keine Nutzer'), findsOneWidget);
    expect(find.text('Nutzer hinzufügen'), findsOneWidget);
  });

  testWidgets('Ladefehler zeigt die Meldung der AppException', (tester) async {
    await pumpScreen(
      tester,
      FakeMembersRepository(listError: const NetworkException()),
    );

    expect(
      find.text(
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('anderer Ladefehler zeigt den allgemeinen Text', (tester) async {
    await pumpScreen(
      tester,
      FakeMembersRepository(listError: StateError('kaputt')),
    );

    expect(find.text('Nutzer konnten nicht geladen werden'), findsOneWidget);
  });

  testWidgets('Eltern sehen die Schalter mit dem Anfangszustand', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      FakeMembersRepository(),
      einstellungen: FakeEinstellungenRepository(
        start: const Einstellungen(strafpunkte: true, verpassteWichtig: false),
      ),
    );

    expect(find.text('Verpasste Aufgaben'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(schalter(strafpunkte)).value, isTrue);
    expect(tester.widget<SwitchListTile>(schalter(verpasste)).value, isFalse);
  });

  testWidgets('Schalter zeigen umgekehrten Anfangszustand', (tester) async {
    await pumpScreen(
      tester,
      FakeMembersRepository(),
      einstellungen: FakeEinstellungenRepository(
        start: const Einstellungen(strafpunkte: false, verpassteWichtig: true),
      ),
    );

    expect(tester.widget<SwitchListTile>(schalter(strafpunkte)).value, isFalse);
    expect(tester.widget<SwitchListTile>(schalter(verpasste)).value, isTrue);
  });

  testWidgets('Strafpunkte-Schalter speichert strafpunkte', (tester) async {
    final einstellungen = FakeEinstellungenRepository();
    await pumpScreen(
      tester,
      FakeMembersRepository(),
      einstellungen: einstellungen,
    );

    await tap(tester, schalter(strafpunkte));

    expect(einstellungen.gespeichert.single, (
      'a',
      const Einstellungen(strafpunkte: false),
    ));
  });

  testWidgets('Verpasste-Schalter speichert verpassteWichtig', (tester) async {
    final einstellungen = FakeEinstellungenRepository();
    await pumpScreen(
      tester,
      FakeMembersRepository(),
      einstellungen: einstellungen,
    );

    await tap(tester, schalter(verpasste));

    expect(einstellungen.gespeichert.single, (
      'a',
      const Einstellungen(verpassteWichtig: true),
    ));
  });

  testWidgets('Speicherfehler beim Schalter zeigt eine SnackBar', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      FakeMembersRepository(),
      einstellungen: FakeEinstellungenRepository(
        saveError: const NetworkException(),
      ),
    );

    await tap(tester, schalter(strafpunkte));

    expect(
      find.widgetWithText(
        SnackBar,
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Kinder-Modus leitet die Nutzer-Seite auf die Übersicht um', (
    tester,
  ) async {
    await pumpScreen(tester, FakeMembersRepository(), kind: true);

    expect(find.text('Übersicht'), findsWidgets);
    expect(find.byTooltip('Farbe 4'), findsNothing);
    expect(find.byType(SwitchListTile), findsNothing);
  });

  testWidgets('Sperren auf der Nutzer-Seite leitet auf die Übersicht um', (
    tester,
  ) async {
    await pumpScreen(tester, FakeMembersRepository());
    expect(find.byTooltip('Farbe 4'), findsWidgets);

    await ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(modusProvider.notifier).sperren();
    await tester.pumpAndSettle();

    expect(find.byTooltip('Farbe 4'), findsNothing);
    expect(find.text('Übersicht'), findsWidgets);
  });

  testWidgets('Speicherfehler zeigt eine SnackBar mit der Meldung', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      FakeMembersRepository(saveError: const NetworkException()),
    );

    await tap(tester, inCard('u1', find.byTooltip('Farbe 4')));

    expect(
      find.widgetWithText(
        SnackBar,
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
  });
}
