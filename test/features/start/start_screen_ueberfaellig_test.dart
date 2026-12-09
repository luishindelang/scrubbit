import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';
import '../../core/punkte/fake_punkte_repository.dart';
import '../../test_app.dart';

void main() {
  const vierzehn = TimeOfDay(hour: 14, minute: 0);
  var uhr = DateTime(2025, 7, 23, 15);

  Aufgabe heute(
    String titel, {
    TimeOfDay? bis,
    TimeOfDay? nurBis,
    bool wichtig = false,
  }) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: titel,
    art: Art.einmalig,
    tage: [
      DateTimeRange(start: DateTime(2025, 7, 23), end: DateTime(2025, 7, 23)),
    ],
    uhrzeitVon: bis,
    uhrzeitBis: nurBis,
    wichtig: wichtig,
  );

  Future<void> pumpStart(WidgetTester tester, Aufgabe a) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.home.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: [a]),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
          uhrProvider.overrideWithValue(() => uhr),
        ],
      ),
    );
    // Die Wichtig-Animation endet nie, pumpAndSettle würde hängen.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  // Baum abbauen, damit der Minuten-Timer nicht offen bleibt.
  Future<void> abbauen(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  ColorScheme farben(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).colorScheme;

  Color? kartenfarbe(WidgetTester tester, String titel) => tester
      .widget<Card>(
        find.ancestor(of: find.text(titel), matching: find.byType(Card)).first,
      )
      .color;

  Color? textfarbe(WidgetTester tester, String text) => tester
      .widget<RichText>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      )
      .text
      .style
      ?.color;

  const ueberfaellig = 'bis 14:00 Uhr · überfällig';

  testWidgets('nur "bis" zeigt vor dem Ende eine Zeitzeile', (tester) async {
    uhr = DateTime(2025, 7, 23, 13);
    await pumpStart(tester, heute('Fegen', nurBis: vierzehn));

    expect(find.text('bis 14:00 Uhr'), findsOneWidget);
    await abbauen(tester);
  });

  testWidgets('vorbeigegangenes Fenster zeigt überfällig und rote Karte', (
    tester,
  ) async {
    uhr = DateTime(2025, 7, 23, 15);
    await pumpStart(tester, heute('Fegen', bis: vierzehn));

    expect(find.text(ueberfaellig), findsOneWidget);
    expect(kartenfarbe(tester, 'Fegen'), farben(tester).errorContainer);
    await abbauen(tester);
  });

  testWidgets('wichtige überfällige Karte bleibt gelb, Infozeile rot', (
    tester,
  ) async {
    uhr = DateTime(2025, 7, 23, 15);
    await pumpStart(tester, heute('Fegen', bis: vierzehn, wichtig: true));

    expect(kartenfarbe(tester, 'Fegen'), farben(tester).tertiaryContainer);
    expect(textfarbe(tester, ueberfaellig), farben(tester).error);
    await abbauen(tester);
  });

  testWidgets('Karte ohne Uhrzeit ist nicht überfällig', (tester) async {
    uhr = DateTime(2025, 7, 23, 23, 59);
    await pumpStart(tester, heute('Fegen'));

    expect(find.textContaining('überfällig'), findsNothing);
    expect(kartenfarbe(tester, 'Fegen'), isNot(farben(tester).errorContainer));
    await abbauen(tester);
  });

  testWidgets('offenes Fenster zeigt Normaltext und keine rote Karte', (
    tester,
  ) async {
    uhr = DateTime(2025, 7, 23, 13);
    await pumpStart(tester, heute('Fegen', bis: vierzehn));

    expect(find.text('14:00 Uhr'), findsOneWidget);
    expect(find.textContaining('überfällig'), findsNothing);
    expect(kartenfarbe(tester, 'Fegen'), isNot(farben(tester).errorContainer));
    await abbauen(tester);
  });

  testWidgets('Karte wird rot, wenn die Uhr über das Ende läuft', (
    tester,
  ) async {
    uhr = DateTime(2025, 7, 23, 13, 59);
    await pumpStart(tester, heute('Fegen', bis: vierzehn));
    expect(find.textContaining('überfällig'), findsNothing);

    uhr = DateTime(2025, 7, 23, 14, 1);
    await tester.pump(const Duration(minutes: 1));

    expect(find.text(ueberfaellig), findsOneWidget);
    expect(kartenfarbe(tester, 'Fegen'), farben(tester).errorContainer);
    await abbauen(tester);
  });
}
