import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/storage/preferences_provider.dart';
import 'package:scrubbit/core/widgets/aufgaben_karte.dart';
import 'package:scrubbit/core/widgets/segment_schalter.dart';
import 'package:scrubbit/core/widgets/wichtig_zeichen.dart';
import 'package:scrubbit/features/kalender/application/kalender_provider.dart';
import 'package:scrubbit/features/kalender/presentation/kalender_jahr.dart';
import 'package:scrubbit/features/kalender/presentation/kalender_screen.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/aufgaben/fake_verschiebungen_repository.dart';
import '../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';
import '../../test_app.dart';

void main() {
  testWidgets('Route kalender zeigt den Titel', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.kalender.path),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Kalender'), findsOneWidget);
  });

  // Heute Mittwoch 23.07.2025.
  DateTime juli(int tag) => DateTime(2025, 7, tag);

  Aufgabe einmalig(
    String id,
    int tag, {
    List<String> nutzer = const [],
    bool wichtig = false,
  }) => Aufgabe(
    id: id,
    householdId: 'a',
    emoji: '🧹',
    titel: 'Titel $id',
    art: Art.einmalig,
    nutzer: nutzer,
    wichtig: wichtig,
    tage: [DateTimeRange(start: juli(tag), end: juli(tag))],
  );

  final taeglich = Aufgabe(
    id: 'd',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Titel d',
    art: Art.wiederkehrend,
    rhythmusAnzahl: 1,
    rhythmusEinheit: RhythmusEinheit.tage,
    beginnt: juli(1),
  );

  const tablet = Size(1440, 960);
  const handy = Size(390, 1600);

  Finder tagKey(int tag) =>
      find.byKey(ValueKey('tag-2025-07-${'$tag'.padLeft(2, '0')}'));
  Finder pille(String id, int tag) =>
      find.byKey(ValueKey('pille-$id-2025-07-${'$tag'.padLeft(2, '0')}'));
  Finder punkt(String id, int tag) =>
      find.byKey(ValueKey('punkt-$id-2025-07-${'$tag'.padLeft(2, '0')}'));

  Future<void> pumpKalender(
    WidgetTester tester,
    List<Aufgabe> aufgaben, {
    Size size = tablet,
    Future<void> Function(BuildContext, Aufgabe, Termin)? oeffnen,
    Future<void> Function(BuildContext, DateTime)? neu,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(await buildTestPrefs()),
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: aufgaben),
          ),
          verschiebungenRepositoryProvider.overrideWithValue(
            FakeVerschiebungenRepository(),
          ),
          erledigungenRepositoryProvider.overrideWithValue(
            FakeErledigungenRepository(),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: KalenderScreen(aufgabeOeffnen: oeffnen, neueAufgabeAmTag: neu),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Farbe der ersten Hintergrund-Dekoration in der Pille.
  Color? pillenFarbe(WidgetTester tester, Finder pille) {
    final boxen = find.descendant(
      of: pille,
      matching: find.byType(DecoratedBox),
      matchRoot: true,
    );
    for (final w in tester.widgetList<DecoratedBox>(boxen)) {
      final d = w.decoration;
      if (d is BoxDecoration && d.color != null) return d.color;
    }
    return null;
  }

  testWidgets('zeigt den Monatstitel und eine Pille am richtigen Tag', (
    tester,
  ) async {
    await pumpKalender(tester, [einmalig('a', 24)]);

    expect(find.text('Juli 2025'), findsOneWidget);
    expect(
      find.descendant(
        of: pille('a', 24),
        matching: find.textContaining('Titel a'),
      ),
      findsOneWidget,
    );
    expect(pille('a', 23), findsNothing);
  });

  testWidgets('nur der Tag mit mehr als drei Einträgen zeigt +1 weitere', (
    tester,
  ) async {
    await pumpKalender(tester, [
      for (final id in ['a', 'b', 'c', 'd']) einmalig(id, 24),
      for (final id in ['e', 'f', 'g']) einmalig(id, 25),
    ]);

    expect(find.text('+1 weitere'), findsOneWidget);
    expect(
      find.descendant(of: tagKey(24), matching: find.text('+1 weitere')),
      findsOneWidget,
    );
  });

  testWidgets('Pille mit einer Person trägt deren Farbe, mit zwei nicht', (
    tester,
  ) async {
    await pumpKalender(tester, [
      einmalig('eine', 24, nutzer: ['u1']),
      einmalig('zwei', 25, nutzer: ['u1', 'u2']),
    ]);

    final eine = pillenFarbe(tester, pille('eine', 24));
    final zwei = pillenFarbe(tester, pille('zwei', 25));

    expect(eine, isNotNull);
    expect(eine!.toARGB32() & 0xFFFFFF, 0xffc342); // Member alex
    expect(zwei?.toARGB32() ?? 0, isNot(eine.toARGB32()));
  });

  testWidgets('wichtige Pille zeigt das WichtigZeichen', (tester) async {
    await pumpKalender(tester, [
      einmalig('w', 24, wichtig: true),
      einmalig('n', 25),
    ]);

    expect(
      find.descendant(
        of: pille('w', 24),
        matching: find.byType(WichtigZeichen),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: pille('n', 25),
        matching: find.byType(WichtigZeichen),
      ),
      findsNothing,
    );
  });

  testWidgets('Tag antippen zeigt die Liste, Karte antippen öffnet Aufgabe', (
    tester,
  ) async {
    final geoeffnet = <(Aufgabe, Termin)>[];
    await pumpKalender(tester, [
      einmalig('a', 24),
    ], oeffnen: (_, a, t) async => geoeffnet.add((a, t)));
    expect(find.byType(AufgabenKarte), findsNothing);

    await tap(tester, tagKey(24));
    expect(find.byType(AufgabenKarte), findsOneWidget);
    await tap(tester, find.byType(AufgabenKarte));

    expect(geoeffnet, hasLength(1));
    expect(geoeffnet.single.$1.id, 'a');
    expect(geoeffnet.single.$2.spalte, Spalte.woche);
  });

  testWidgets('Tag ohne Einträge zeigt Nichts geplant', (tester) async {
    await pumpKalender(tester, [einmalig('a', 24)]);

    await tap(tester, tagKey(25));

    expect(find.text('Nichts geplant 🎉'), findsOneWidget);
  });

  testWidgets('Aufgabe an diesem Tag ruft neueAufgabeAmTag mit dem Tag', (
    tester,
  ) async {
    final tage = <DateTime>[];
    await pumpKalender(tester, [], neu: (_, tag) async => tage.add(tag));

    await tap(tester, tagKey(24));
    await tap(tester, find.text('Aufgabe an diesem Tag'));

    expect(tage, [juli(24)]);
  });

  testWidgets('im Kinder-Modus fehlt der Knopf Aufgabe an diesem Tag', (
    tester,
  ) async {
    await pumpKalender(tester, [], neu: (_, _) async {});
    final container = ProviderScope.containerOf(
      tester.element(find.byType(KalenderScreen)),
    );

    await container.read(modusProvider.notifier).sperren();
    await tester.pumpAndSettle();

    expect(find.text('Aufgabe an diesem Tag'), findsNothing);
  });

  testWidgets('Umschalter Jahr zeigt KalenderJahr', (tester) async {
    await pumpKalender(tester, []);
    expect(find.byType(KalenderJahr), findsNothing);

    await tap(tester, find.text('Jahr'));

    expect(find.byType(KalenderJahr), findsOneWidget);
  });

  testWidgets('onMonat wechselt aus dem Jahr in den Monat', (tester) async {
    await pumpKalender(tester, []);
    await tap(tester, find.text('Jahr'));

    tester.widget<KalenderJahr>(find.byType(KalenderJahr)).onMonat!(
      DateTime(2025, 8),
    );
    await tester.pumpAndSettle();

    expect(find.text('August 2025'), findsOneWidget);
    expect(find.byType(KalenderJahr), findsNothing);
    expect(
      tester
          .widget<SegmentSchalter<KalenderAnsicht>>(
            find.byType(SegmentSchalter<KalenderAnsicht>),
          )
          .gewaehlt,
      KalenderAnsicht.monat,
    );
  });

  testWidgets('Personen-Chip blendet fremde Aufgaben aus', (tester) async {
    await pumpKalender(tester, [
      einmalig('a', 24, nutzer: ['u1']),
      einmalig('b', 24, nutzer: ['u2']),
    ]);

    await tap(tester, find.widgetWithText(ChoiceChip, 'Bea'));

    expect(pille('a', 24), findsNothing);
    expect(pille('b', 24), findsOneWidget);

    await tap(tester, find.widgetWithText(ChoiceChip, 'Alle'));
    expect(pille('a', 24), findsOneWidget);
  });

  testWidgets('Schalter Tägliche blendet tägliche Aufgaben aus', (
    tester,
  ) async {
    await pumpKalender(tester, [einmalig('e', 24), taeglich]);
    expect(pille('d', 24), findsOneWidget);

    await tap(tester, find.text('Tägliche'));

    expect(pille('d', 24), findsNothing);
    expect(pille('e', 24), findsOneWidget);
  });

  testWidgets(
    'Handy: höchstens 4 Farbpunkte je Tag, Liste unter dem Kalender',
    (tester) async {
      await pumpKalender(tester, [
        for (final id in ['a', 'b', 'c', 'd', 'e', 'f']) einmalig(id, 24),
      ], size: handy);

      final punkte = find.byWidgetPredicate((w) {
        final k = w.key;
        return k is ValueKey<String> &&
            k.value.startsWith('punkt-') &&
            k.value.endsWith('-2025-07-24');
      });
      expect(punkte, findsNWidgets(4));
      // Eine Reihe: ein Umbruch würde den vierten Punkt abschneiden.
      final oben = {
        for (final e in punkte.evaluate())
          tester.getTopLeft(find.byElementPredicate((x) => x == e)).dy,
      };
      expect(oben, hasLength(1));
      expect(pille('a', 24), findsNothing);
      expect(punkt('a', 24), findsOneWidget);

      await tap(tester, tagKey(24));
      final karte = tester.getTopLeft(find.byType(AufgabenKarte).first).dy;
      expect(karte, greaterThanOrEqualTo(tester.getBottomLeft(tagKey(31)).dy));
    },
  );
}
