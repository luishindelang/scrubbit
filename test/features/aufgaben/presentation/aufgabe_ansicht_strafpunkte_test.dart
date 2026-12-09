import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/einstellungen/einstellungen.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_repository.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_ansicht.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/einstellungen/fake_einstellungen_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';
import '../../../test_app.dart';

void main() {
  // jetzt = Mo 7.12.2026 10:00; verpasst = Vortag 6.12.
  final jetzt = DateTime(2026, 12, 7, 10);
  DateTimeRange tag(int t) =>
      DateTimeRange(start: DateTime(2026, 12, t), end: DateTime(2026, 12, t));

  Aufgabe aufgabe({int punkte = 3, bool wichtig = true}) => Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
    punkte: punkte,
    wichtig: wichtig,
    nutzer: const ['u1'],
  );
  Termin verpasst() => Termin(
    spalte: Spalte.heute,
    tage: [tag(6)],
    von: DateTime(2026, 12, 6),
    verpasst: true,
  );
  Termin heuteTermin() => Termin(spalte: Spalte.heute, tage: [tag(7)]);

  late FakeErledigungenRepository repo;

  Future<void> oeffne(
    WidgetTester tester,
    Aufgabe a,
    Termin t, {
    Einstellungen einstellungen = const Einstellungen(),
  }) async {
    repo = FakeErledigungenRepository();
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Das wichtige Zeichen pulsiert endlos, pumpAndSettle käme sonst nie zur Ruhe.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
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
            FakeAufgabenRepository(aufgaben: [a]),
          ),
          punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
          erledigungenRepositoryProvider.overrideWithValue(repo),
          einstellungenRepositoryProvider.overrideWithValue(
            FakeEinstellungenRepository(start: einstellungen),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    showAufgabe(
      tester.element(find.byType(Scaffold).first),
      a,
      t,
      pinAbfrage: (_) async => true,
    );
    await tester.pumpAndSettle();
  }

  final ansicht = find.byType(AufgabeAnsicht);
  Finder im(Finder f) => find.descendant(of: ansicht, matching: f);
  final notiz = find.byKey(const Key('punkteStatt'));
  final geschafft = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Geschafft!',
  );

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.ensureVisible(ziel);
    await tester.pumpAndSettle();
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  Future<void> abhaken(WidgetTester tester) async {
    await tippe(tester, im(find.text('alex')));
    await tippe(tester, geschafft);
  }

  group('Strafpunkte in der Ansicht', () {
    testWidgets('wichtig + verpasst, 3 Punkte: 1 Punkt gespeichert', (
      tester,
    ) async {
      await oeffne(tester, aufgabe(), verpasst());
      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 1);
    });

    testWidgets(
      'wichtig + verpasst zeigt die Notiz „statt 3 Punkten · verpasst“',
      (tester) async {
        await oeffne(tester, aufgabe(), verpasst());

        expect(im(notiz), findsOneWidget);
        expect(
          find.descendant(
            of: notiz,
            matching: find.text('statt 3 Punkten · verpasst'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('halbierte Punktzahl steht in der Fehlerfarbe', (tester) async {
      await oeffne(tester, aufgabe(), verpasst());

      final zahl = tester.widget<Text>(im(find.text('1')).first);
      final farben = Theme.of(tester.element(ansicht)).colorScheme;
      expect(zahl.style?.color, farben.error);
    });

    testWidgets('wichtig + verpasst, 5 Punkte: 2 gespeichert', (tester) async {
      await oeffne(tester, aufgabe(punkte: 5), verpasst());
      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 2);
    });

    testWidgets('wichtig + verpasst, 1 Punkt: 1 gespeichert, keine Notiz', (
      tester,
    ) async {
      await oeffne(tester, aufgabe(punkte: 1), verpasst());
      expect(notiz, findsNothing);

      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 1);
    });

    testWidgets('nicht wichtig + verpasst: volle Punkte, keine Notiz', (
      tester,
    ) async {
      await oeffne(tester, aufgabe(wichtig: false), verpasst());
      expect(notiz, findsNothing);

      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 3);
    });

    testWidgets('wichtig + verpasst, Erledigt „gestern“: volle Punkte', (
      tester,
    ) async {
      await oeffne(tester, aufgabe(), verpasst());
      await tippe(tester, im(find.byType(ActionChip)).first);
      await tippe(tester, im(find.widgetWithText(ActionChip, 'Gestern')));

      expect(notiz, findsNothing);
      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 3);
    });

    testWidgets('wichtig am Tag selbst: volle Punkte, keine Notiz', (
      tester,
    ) async {
      await oeffne(tester, aufgabe(), heuteTermin());
      expect(notiz, findsNothing);

      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 3);
    });

    testWidgets('Strafpunkte aus: wichtig + verpasst gibt volle Punkte', (
      tester,
    ) async {
      await oeffne(
        tester,
        aufgabe(),
        verpasst(),
        einstellungen: const Einstellungen(strafpunkte: false),
      );
      expect(notiz, findsNothing);

      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 3);
    });

    testWidgets('verpasste_wichtig an: unwichtig + verpasst wird halbiert', (
      tester,
    ) async {
      await oeffne(
        tester,
        aufgabe(wichtig: false),
        verpasst(),
        einstellungen: const Einstellungen(verpassteWichtig: true),
      );
      expect(im(notiz), findsOneWidget);

      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 1);
    });

    testWidgets('verpasste_wichtig an + Strafpunkte aus: volle Punkte', (
      tester,
    ) async {
      await oeffne(
        tester,
        aufgabe(wichtig: false),
        verpasst(),
        einstellungen: const Einstellungen(
          strafpunkte: false,
          verpassteWichtig: true,
        ),
      );

      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 3);
    });

    testWidgets('Eltern stellen + : der gewählte Wert wird gespeichert', (
      tester,
    ) async {
      await oeffne(tester, aufgabe(), verpasst());
      await tippe(tester, find.byTooltip('mehr Punkte'));

      await abhaken(tester);

      expect(repo.abgehakt.single.punkte, 2);
    });
  });
}
