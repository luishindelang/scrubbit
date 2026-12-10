import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/core/widgets/scrubbit_kalender.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_verschieben.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/aufgaben/fake_verschiebungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  // Montag 07.12.2026; erster wählbarer Tag ist Dienstag 08.12.
  final jetzt = DateTime(2026, 12, 7, 10);
  const aufgabe = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );

  Termin terminVon(DateTime von) => Termin(spalte: Spalte.heute, von: von);

  late FakeVerschiebungenRepository repo;
  late Future<bool> ergebnis;
  var fertig = false;

  Future<void> oeffne(
    WidgetTester tester, {
    DateTime? von,
    bool kind = false,
    double breite = 800,
    FakeVerschiebungenRepository? verschiebungen,
  }) async {
    repo = verschiebungen ?? FakeVerschiebungenRepository();
    fertig = false;
    tester.view.physicalSize = Size(breite, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          uhrProvider.overrideWithValue(() => jetzt),
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: [aufgabe]),
          ),
          verschiebungenRepositoryProvider.overrideWithValue(repo),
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
    ergebnis = showVerschieben(
      context,
      aufgabe,
      terminVon(von ?? DateTime(2026, 12, 7)),
    );
    ergebnis.whenComplete(() => fertig = true);
    await tester.pumpAndSettle();
  }

  final leiste = find.byType(AufgabeVerschieben);
  Finder tagZahl(int t) =>
      find.descendant(of: leiste, matching: find.text('$t'));

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.ensureVisible(ziel);
    await tester.pumpAndSettle();
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  testWidgets('Leiste zeigt sieben Tage ab morgen', (tester) async {
    await oeffne(tester);

    for (var t = 8; t <= 14; t++) {
      expect(tagZahl(t), findsOneWidget, reason: 'Tag $t');
    }
    expect(tagZahl(7), findsNothing);
    expect(tagZahl(15), findsNothing);
  });

  testWidgets('Leiste beginnt heute, wenn der Ursprungstag vergangen ist', (
    tester,
  ) async {
    await oeffne(tester, von: DateTime(2026, 12, 5));

    for (var t = 7; t <= 13; t++) {
      expect(tagZahl(t), findsOneWidget, reason: 'Tag $t');
    }
    expect(tagZahl(14), findsNothing);
  });

  testWidgets('Tipp auf einen Tag speichert ihn und schließt mit true', (
    tester,
  ) async {
    await oeffne(tester);

    await tippe(tester, tagZahl(10));

    final v = repo.verschoben.single;
    expect(v.householdId, 'a');
    expect(v.aufgabeId, 't1');
    expect(v.von, DateTime(2026, 12, 7));
    expect(v.auf, DateTime(2026, 12, 10));
    expect(leiste, findsNothing);
    expect(await ergebnis, isTrue);
  });

  testWidgets('Tipp bei vergangenem Ursprungstag speichert heute als Ziel', (
    tester,
  ) async {
    await oeffne(tester, von: DateTime(2026, 12, 5));

    await tippe(tester, tagZahl(7));

    expect(repo.verschoben.single.von, DateTime(2026, 12, 5));
    expect(repo.verschoben.single.auf, DateTime(2026, 12, 7));
  });

  testWidgets('Kalender-Symbol öffnet die Datumswahl ab morgen', (
    tester,
  ) async {
    await oeffne(tester);

    await tippe(tester, find.byTooltip('Anderes Datum wählen'));

    expect(find.text('Datum wählen'), findsOneWidget);
    expect(find.byType(ScrubbitKalender), findsOneWidget);
    expect(
      tester.widget<ScrubbitKalender>(find.byType(ScrubbitKalender)).ersterTag,
      DateTime(2026, 12, 8),
    );
  });

  testWidgets('Handy 390: Wochentag und Zahl brechen nicht um', (tester) async {
    await oeffne(tester, breite: 390);

    for (var t = 8; t <= 14; t++) {
      expect(
        tester.getSize(tagZahl(t)).height,
        lessThan(30),
        reason: 'Zahl $t',
      );
    }
    final wochentag = find.descendant(of: leiste, matching: find.text('DI'));
    expect(tester.getSize(wochentag).height, lessThan(30));
  });

  testWidgets('Kalender wählt genau einen Tag, ohne UND/ODER und Zeitspanne', (
    tester,
  ) async {
    await oeffne(tester);
    await tippe(tester, find.byTooltip('Anderes Datum wählen'));

    expect(find.text('Zeitspanne'), findsNothing);
    expect(find.text('UND'), findsNothing);
    final kalender = find.byType(ScrubbitKalender);
    await tippe(
      tester,
      find.descendant(of: kalender, matching: find.text('20')),
    );
    await tippe(
      tester,
      find.descendant(of: kalender, matching: find.text('21')),
    );
    await tippe(
      tester,
      find.byWidgetPredicate((w) => w is BildKnopf && w.label == 'Übernehmen'),
    );

    expect(repo.verschoben.single.auf, DateTime(2026, 12, 21));
  });

  testWidgets('gewählter Kalendertag wird gespeichert', (tester) async {
    await oeffne(tester);
    await tippe(tester, find.byTooltip('Anderes Datum wählen'));

    await tippe(
      tester,
      find.descendant(
        of: find.byType(ScrubbitKalender),
        matching: find.text('20'),
      ),
    );
    await tippe(
      tester,
      find.byWidgetPredicate((w) => w is BildKnopf && w.label == 'Übernehmen'),
    );

    final v = repo.verschoben.single;
    expect(v.von, DateTime(2026, 12, 7));
    expect(v.auf, DateTime(2026, 12, 20));
    expect(await ergebnis, isTrue);
  });

  testWidgets('Fehler zeigt SnackBar und das Sheet bleibt offen', (
    tester,
  ) async {
    await oeffne(
      tester,
      verschiebungen: FakeVerschiebungenRepository(
        error: const NetworkException('Kaputt'),
      ),
    );

    await tippe(tester, tagZahl(10));

    expect(
      find.widgetWithText(
        SnackBar,
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
    expect(leiste, findsOneWidget);
    expect(fertig, isFalse);
  });

  testWidgets('Kind-Modus: es öffnet sich nichts', (tester) async {
    await oeffne(tester, kind: true);

    expect(leiste, findsNothing);
    expect(await ergebnis, isFalse);
  });
}
