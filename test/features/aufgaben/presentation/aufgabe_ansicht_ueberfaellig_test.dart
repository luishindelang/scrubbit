import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_ansicht.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';
import '../../../test_app.dart';

void main() {
  final tag = DateTime(2026, 12, 7);
  final termin = Termin(
    spalte: Spalte.heute,
    tage: [DateTimeRange(start: tag, end: tag)],
  );
  final aufgabe = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
    tage: [DateTimeRange(start: tag, end: tag)],
    uhrzeitBis: const TimeOfDay(hour: 9, minute: 0),
  );

  Future<void> oeffne(WidgetTester tester, DateTime jetzt) async {
    tester.view.physicalSize = const Size(800, 2000);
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
          punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
          erledigungenRepositoryProvider.overrideWithValue(
            FakeErledigungenRepository(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    showAufgabe(
      tester.element(find.byType(Scaffold).first),
      aufgabe,
      termin,
      pinAbfrage: (_) async => true,
    );
    await tester.pumpAndSettle();
  }

  // Box mit errorContainer-Hintergrund innerhalb der Ansicht.
  Finder fehlerBox(ColorScheme farben) => find.descendant(
    of: find.byType(AufgabeAnsicht),
    matching: find.byWidgetPredicate(
      (w) =>
          (w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color ==
                  farben.errorContainer) ||
          (w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == farben.errorContainer),
    ),
  );

  ColorScheme farben(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(AufgabeAnsicht))).colorScheme;

  testWidgets('überfällig: Wann-Zeile in errorContainer mit roter Schrift', (
    tester,
  ) async {
    await oeffne(tester, DateTime(2026, 12, 7, 10));
    final f = farben(tester);

    final box = fehlerBox(f);
    expect(box, findsOneWidget);
    final text = tester.widget<Text>(
      find.descendant(of: box, matching: find.byType(Text)).first,
    );
    expect(text.style?.color, f.error);
  });

  testWidgets('nicht überfällig: keine errorContainer-Box', (tester) async {
    await oeffne(tester, DateTime(2026, 12, 7, 8));

    expect(fehlerBox(farben(tester)), findsNothing);
  });
}
