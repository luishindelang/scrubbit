import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/erledigungen/verlauf.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/features/uebersicht/presentation/verlauf_liste.dart';

import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  VerlaufEintrag eintrag(
    String titel, {
    VerlaufArt art = VerlaufArt.erledigung,
    String person = 'u1',
    int stunde = 8,
    String? kategorieId,
    DateTimeRange? geplant,
    bool geloescht = false,
  }) => VerlaufEintrag(
    art: art,
    personen: [person],
    punkte: 3,
    zeit: DateTime(2026, 12, 9, stunde),
    aufgabeId: 't-$titel',
    titel: titel,
    emoji: '🧹',
    kategorieId: kategorieId,
    geplant: geplant,
    geloescht: geloescht,
  );

  VerlaufEintrag? angetippt;
  VerlaufEintrag? zurueckgeholt;

  Future<FakeErledigungenRepository> zeige(
    WidgetTester tester,
    List<VerlaufEintrag> liste, {
    bool kind = false,
  }) async {
    angetippt = null;
    zurueckgeholt = null;
    final repo = FakeErledigungenRepository(verlaufEintraege: liste);
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
          erledigungenRepositoryProvider.overrideWithValue(repo),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    if (kind) {
      await ProviderScope.containerOf(
        context,
      ).read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
    // ignore: unawaited_futures
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: SingleChildScrollView(
            child: VerlaufListe(
              onEintrag: (e) => angetippt = e,
              onZurueckholen: (e) => zurueckgeholt = e,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  double oben(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('Erledigung zeigt +3 und Stern', (tester) async {
    await zeige(tester, [eintrag('Fegen')]);

    expect(find.text('Fegen'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('Abzug zeigt −3 als eigenen Eintrag', (tester) async {
    await zeige(tester, [
      eintrag('Fegen'),
      eintrag('Fegen', art: VerlaufArt.abzug, stunde: 9),
    ]);

    expect(find.text('Fegen'), findsNWidgets(2));
    expect(find.text('−3'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
  });

  testWidgets('zu spät steht nur beim späten Eintrag', (tester) async {
    final geplant = DateTimeRange(
      start: DateTime(2026, 12, 8),
      end: DateTime(2026, 12, 8),
    );
    await zeige(tester, [
      eintrag('Spät', geplant: geplant),
      eintrag('Pünktlich', stunde: 7),
    ]);

    expect(find.text('zu spät'), findsOneWidget);
  });

  testWidgets('Filter Person blendet Einträge anderer aus', (tester) async {
    await zeige(tester, [eintrag('Fegen'), eintrag('Wischen', person: 'u2')]);

    await tester.tap(find.byTooltip('Bea').first);
    await tester.pumpAndSettle();

    expect(find.text('Wischen'), findsOneWidget);
    expect(find.text('Fegen'), findsNothing);
  });

  testWidgets('Sortierung Älteste dreht die Reihenfolge', (tester) async {
    await zeige(tester, [
      eintrag('Früh', stunde: 7),
      eintrag('Spät', stunde: 18),
    ]);
    expect(oben(tester, 'Spät'), lessThan(oben(tester, 'Früh')));

    await tester.tap(find.text('Älteste'));
    await tester.pumpAndSettle();

    expect(oben(tester, 'Früh'), lessThan(oben(tester, 'Spät')));
  });

  testWidgets('Lupe zu: kein Suchfeld und keine Kategorie-Chips', (
    tester,
  ) async {
    await zeige(tester, [eintrag('Fegen')]);

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Küche'), findsNothing);
  });

  testWidgets('Lupe auf: Suchfeld und Kategorie-Chips erscheinen', (
    tester,
  ) async {
    await zeige(tester, [eintrag('Fegen')]);

    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Küche'), findsOneWidget);
    expect(find.text('Bad'), findsOneWidget);
  });

  testWidgets('Suche filtert die Einträge', (tester) async {
    await zeige(tester, [eintrag('Fegen'), eintrag('Wischen')]);
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'wisch');
    await tester.pumpAndSettle();

    expect(find.text('Wischen'), findsOneWidget);
    expect(find.text('Fegen'), findsNothing);
  });

  testWidgets('gelöschte Aufgabe zeigt Streifen, Zurückholen ruft Callback', (
    tester,
  ) async {
    final e = eintrag('Fegen', geloescht: true);
    await zeige(tester, [e]);

    expect(find.text('Gelöscht – Punkte bleiben'), findsOneWidget);
    await tester.tap(find.text('Zurückholen'));
    await tester.pumpAndSettle();

    expect(zurueckgeholt, e);
  });

  testWidgets('Eintrag ohne Aufgabe zeigt „Gelöschte Aufgabe“ als Titel', (
    tester,
  ) async {
    await zeige(tester, [
      VerlaufEintrag(
        art: VerlaufArt.erledigung,
        personen: const ['u1'],
        punkte: 3,
        zeit: DateTime(2026, 12, 9, 8),
      ),
    ]);

    expect(find.text('Gelöschte Aufgabe'), findsOneWidget);
  });

  testWidgets('hart gelöschter Eintrag zeigt Streifen, aber kein Zurückholen', (
    tester,
  ) async {
    await zeige(tester, [
      VerlaufEintrag(
        art: VerlaufArt.erledigung,
        personen: const ['u1'],
        punkte: 3,
        zeit: DateTime(2026, 12, 9, 8),
        geloescht: true,
      ),
    ]);

    expect(find.text('Gelöscht – Punkte bleiben'), findsOneWidget);
    expect(find.text('Zurückholen'), findsNothing);
  });

  testWidgets('nicht gelöschte Aufgabe hat keinen Streifen', (tester) async {
    await zeige(tester, [eintrag('Fegen')]);

    expect(find.text('Gelöscht – Punkte bleiben'), findsNothing);
    expect(find.text('Zurückholen'), findsNothing);
  });

  testWidgets('Kinder-Modus zeigt kein Zurückholen', (tester) async {
    await zeige(tester, [eintrag('Fegen', geloescht: true)], kind: true);

    expect(find.text('Gelöscht – Punkte bleiben'), findsOneWidget);
    expect(find.text('Zurückholen'), findsNothing);
  });

  testWidgets('Tippen auf einen Eintrag ruft onEintrag', (tester) async {
    final e = eintrag('Fegen');
    await zeige(tester, [e]);

    await tester.tap(find.text('Fegen'));
    await tester.pumpAndSettle();

    expect(angetippt, e);
  });

  testWidgets('Mehr laden erscheint bei vollem Limit und lädt nach', (
    tester,
  ) async {
    final repo = await zeige(tester, [
      for (var i = 0; i < 40; i++) eintrag('Aufgabe $i', stunde: i % 24),
    ]);
    final mehr = find.text('Mehr laden');
    expect(mehr, findsOneWidget);

    await tester.ensureVisible(mehr);
    await tester.tap(mehr);
    await tester.pumpAndSettle();

    expect(repo.verlaufLimits, [30, 60]);
    expect(find.text('Mehr laden'), findsNothing);
  });

  testWidgets('Mehr laden fehlt, wenn weniger als das Limit kam', (
    tester,
  ) async {
    await zeige(tester, [eintrag('Fegen')]);

    expect(find.text('Mehr laden'), findsNothing);
  });

  testWidgets('leerer Verlauf zeigt den Leertext', (tester) async {
    await zeige(tester, []);

    expect(find.text('Noch nichts im Verlauf'), findsOneWidget);
  });
}
