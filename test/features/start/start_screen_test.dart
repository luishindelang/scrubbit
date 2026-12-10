import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_provider.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/storage/preferences_provider.dart';
import 'package:scrubbit/features/start/presentation/start_screen.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/core/widgets/aufgaben_karte.dart';
import 'package:scrubbit/core/widgets/person_avatar.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../core/neuigkeiten/fake_neuigkeiten_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';
import '../../core/punkte/fake_punkte_repository.dart';
import '../../test_app.dart';

void main() {
  // Mittwoch 23.07.2025; Woche bis So 27.07., Monatsende 31.07.
  DateTimeRange spanne(int von, int bis) =>
      DateTimeRange(start: DateTime(2025, 7, von), end: DateTime(2025, 7, bis));

  Aufgabe einmalig(
    String titel,
    int von, {
    int? bis,
    List<String> nutzer = const [],
    List<DateTimeRange>? tage,
    Verknuepfung? verknuepfung,
    TimeOfDay? uhrVon,
    TimeOfDay? uhrBis,
  }) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: titel,
    art: Art.einmalig,
    nutzer: nutzer,
    tage: tage ?? [spanne(von, bis ?? von)],
    verknuepfung: verknuepfung,
    uhrzeitVon: uhrVon,
    uhrzeitBis: uhrBis,
  );

  // Heute 2 (Fegen, Kochen), Woche 3 (Saugen, Giessen, Muell), Monat 1.
  final aufgaben = [
    einmalig('Fegen', 23, nutzer: ['u1']),
    einmalig('Kochen', 23),
    einmalig('Saugen', 25, nutzer: ['u1']),
    einmalig('Giessen', 26, nutzer: ['u2']),
    einmalig('Muell', 27, nutzer: ['u2']),
    einmalig('Putzen', 30, nutzer: ['u2']),
  ];

  late FakeAufgabenRepository aufgabenRepo;
  late FakeMembersRepository membersRepo;
  late FakePunkteRepository punkteRepo;

  Future<void> pumpStart(
    WidgetTester tester, {
    required Size size,
    List<Aufgabe>? liste,
    AppException? listError,
    Map<String, int> punkte = const {'u1': 36, 'u2': 12},
    DateTime? jetzt,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    aufgabenRepo = FakeAufgabenRepository(
      aufgaben: liste ?? aufgaben,
      listError: listError,
    );
    membersRepo = FakeMembersRepository();
    punkteRepo = FakePunkteRepository(punkte: punkte);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.home.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(aufgabenRepo),
          membersRepositoryProvider.overrideWithValue(membersRepo),
          punkteRepositoryProvider.overrideWithValue(punkteRepo),
          uhrProvider.overrideWithValue(
            () => jetzt ?? DateTime(2025, 7, 23, 10),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  const tablet = Size(1440, 960);
  const handy = Size(390, 844);

  Future<void> pumpTablet(WidgetTester tester) =>
      pumpStart(tester, size: tablet);
  Future<void> pumpHandy(WidgetTester tester) => pumpStart(tester, size: handy);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> wischen(WidgetTester tester) async {
    await tester.drag(find.byType(AufgabenKarte).first, const Offset(0, 400));
    await tester.pumpAndSettle();
  }

  Future<Widget> standardApp() => buildTestApp(
    overrides: [
      currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
      aufgabenRepositoryProvider.overrideWithValue(
        FakeAufgabenRepository(aufgaben: aufgaben),
      ),
      membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
      punkteRepositoryProvider.overrideWithValue(
        FakePunkteRepository(punkte: const {'u1': 36, 'u2': 12}),
      ),
      uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
    ],
  );

  testWidgets('Start zeigt Titel und führt zu Kalender und Übersicht', (
    tester,
  ) async {
    await tester.pumpWidget(await standardApp());
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Start'), findsOneWidget);

    await tester.tap(find.byTooltip('Kalender'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Kalender'), findsOneWidget);
  });

  testWidgets('Punkte-Knopf öffnet die Übersicht', (tester) async {
    await tester.pumpWidget(await standardApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Übersicht'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Übersicht'), findsOneWidget);
  });

  group('Kopf', () {
    testWidgets('zeigt Wochentag und Datum aus der Uhr', (tester) async {
      await pumpTablet(tester);

      expect(find.text('Mittwoch'), findsOneWidget);
      expect(find.text('23. Juli 2025'), findsOneWidget);
    });

    testWidgets('Donnerstag bleibt am Handy einzeilig', (tester) async {
      await pumpStart(tester, size: handy, jetzt: DateTime(2025, 7, 24, 10));

      // Eine Zeile headlineSmall ist unter 40 hoch; zwei Zeilen wären 64.
      expect(tester.getSize(find.text('Donnerstag')).height, lessThan(40));
    });

    testWidgets('Kalender-Icon führt zum Kalender', (tester) async {
      await pumpTablet(tester);

      await tap(tester, find.byTooltip('Kalender'));

      expect(find.widgetWithText(AppBar, 'Kalender'), findsOneWidget);
    });

    testWidgets('Punktestand-Pille zeigt Punkte je Person, fehlende 0', (
      tester,
    ) async {
      await pumpTablet(tester);

      expect(find.text('36'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('Punktestand-Pille: Kreis mit Zeichen und Label je Person', (
      tester,
    ) async {
      await pumpTablet(tester);

      expect(find.byType(PersonAvatar), findsWidgets);
      expect(find.bySemanticsLabel('alex: 36 Punkte'), findsOneWidget);
      expect(find.bySemanticsLabel('Bea: 12 Punkte'), findsOneWidget);
      expect(find.bySemanticsLabel('Cem: 0 Punkte'), findsOneWidget);
    });

    testWidgets('Tippen auf die Punktestand-Pille öffnet die Übersicht', (
      tester,
    ) async {
      await pumpTablet(tester);

      await tap(tester, find.byTooltip('Übersicht'));

      expect(find.widgetWithText(AppBar, 'Übersicht'), findsOneWidget);
    });

    testWidgets(
      'Glocke zeigt die Zahl der Ungelesenen und öffnet das Fenster',
      (tester) async {
        await tester.binding.setSurfaceSize(tablet);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          await buildTestApp(
            overrides: [
              currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
              aufgabenRepositoryProvider.overrideWithValue(
                FakeAufgabenRepository(aufgaben: aufgaben),
              ),
              membersRepositoryProvider.overrideWithValue(
                FakeMembersRepository(),
              ),
              punkteRepositoryProvider.overrideWithValue(
                FakePunkteRepository(),
              ),
              neuigkeitenRepositoryProvider.overrideWithValue(
                FakeNeuigkeitenRepository(
                  liste: [
                    neuigkeit('1'),
                    neuigkeit('2'),
                    neuigkeit('3', gelesen: true),
                  ],
                ),
              ),
              uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: find.byType(Badge), matching: find.text('2')),
          findsOneWidget,
        );

        await tap(tester, find.byTooltip('Neuigkeiten'));

        expect(find.text('Alle gelesen'), findsOneWidget);
      },
    );
  });

  group('Tablet', () {
    testWidgets('zeigt drei Spalten mit Titel und Anzahl', (tester) async {
      await pumpTablet(tester);

      expect(find.text('Heute'), findsOneWidget);
      expect(find.text('Diese Woche'), findsOneWidget);
      expect(find.text('Diesen Monat'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('Karten stehen in der Spalte ihres Termins', (tester) async {
      await pumpTablet(tester);

      double x(String titel) => tester.getTopLeft(find.text(titel)).dx;
      final heute = x('Fegen');
      final woche = x('Saugen');
      final monat = x('Putzen');

      expect(x('Kochen'), heute);
      expect(x('Giessen'), woche);
      expect(x('Muell'), woche);
      expect(heute, lessThan(woche));
      expect(woche, lessThan(monat));
    });

    testWidgets('kein Umschalter, alle Karten zugleich sichtbar', (
      tester,
    ) async {
      await pumpTablet(tester);

      expect(find.text('Heute 2'), findsNothing);
      expect(find.byType(AufgabenKarte), findsNWidgets(6));
    });

    testWidgets('Mehrtägige Spanne zeigt Mi – Fr', (tester) async {
      await pumpStart(
        tester,
        size: tablet,
        liste: [einmalig('Reise', 23, bis: 25)],
      );

      expect(find.text('Mi – Fr'), findsOneWidget);
    });

    testWidgets('Uhrzeit steht als 16:00 Uhr und 17:00 – 20:30 Uhr', (
      tester,
    ) async {
      await pumpStart(
        tester,
        size: tablet,
        liste: [
          einmalig('A', 23, uhrVon: const TimeOfDay(hour: 16, minute: 0)),
          einmalig(
            'B',
            23,
            uhrVon: const TimeOfDay(hour: 17, minute: 0),
            uhrBis: const TimeOfDay(hour: 20, minute: 30),
          ),
        ],
      );

      expect(find.text('16:00 Uhr'), findsOneWidget);
      expect(find.text('17:00 – 20:30 Uhr'), findsOneWidget);
    });

    testWidgets('Woche zeigt Wochentage verbunden mit oder', (tester) async {
      await pumpStart(
        tester,
        size: tablet,
        liste: [
          einmalig(
            'Wandern',
            26,
            tage: [spanne(26, 26), spanne(27, 27)],
            verknuepfung: Verknuepfung.oder,
          ),
        ],
      );

      expect(find.text('SAMSTAG ODER SONNTAG'), findsOneWidget);
    });

    testWidgets('Monat zeigt das Datum mit Wochentag', (tester) async {
      await pumpStart(tester, size: tablet, liste: [einmalig('Steuer', 29)]);

      expect(find.text('Di 29.7.'), findsOneWidget);
    });

    testWidgets('Karte mit Nutzern zeigt deren Farbpunkte', (tester) async {
      await pumpStart(
        tester,
        size: tablet,
        liste: [
          einmalig('Fegen', 23, nutzer: ['u1']),
        ],
      );

      expect(find.byKey(const ValueKey('nutzerpunkt-alex')), findsOneWidget);
      expect(find.byKey(const ValueKey('nutzerpunkt-Bea')), findsNothing);
    });

    testWidgets('Karte ohne Nutzer zeigt alle Mitglieder', (tester) async {
      await pumpStart(tester, size: tablet, liste: [einmalig('Kochen', 23)]);

      for (final name in ['alex', 'Bea', 'Cem']) {
        expect(find.byKey(ValueKey('nutzerpunkt-$name')), findsOneWidget);
      }
    });
  });

  group('Handy', () {
    testWidgets('Umschalter zeigt Anzahl nach Filter', (tester) async {
      await pumpHandy(tester);

      expect(find.text('Heute 2'), findsOneWidget);
      expect(find.text('Woche 3'), findsOneWidget);
      expect(find.text('Monat 1'), findsOneWidget);
    });

    testWidgets('startet mit der Liste Heute', (tester) async {
      await pumpHandy(tester);

      expect(find.text('Fegen'), findsOneWidget);
      expect(find.text('Kochen'), findsOneWidget);
      expect(find.text('Saugen'), findsNothing);
    });

    testWidgets('Umschalter wechselt die Liste', (tester) async {
      await pumpHandy(tester);

      await tap(tester, find.text('Woche 3'));
      expect(find.text('Giessen'), findsOneWidget);
      expect(find.text('Fegen'), findsNothing);

      await tap(tester, find.text('Monat 1'));
      expect(find.text('Putzen'), findsOneWidget);
      expect(find.text('Giessen'), findsNothing);
    });

    testWidgets('Zahl im Umschalter folgt dem Filter', (tester) async {
      await pumpHandy(tester);

      await tap(tester, find.byKey(const ValueKey('filter-u2')));

      expect(find.text('Heute 1'), findsOneWidget);
      expect(find.text('Woche 2'), findsOneWidget);
      expect(find.text('Monat 1'), findsOneWidget);
    });
  });

  group('Filter', () {
    testWidgets('Tablet: Person blendet fremde aus, Alle zeigt wieder', (
      tester,
    ) async {
      await pumpTablet(tester);

      await tap(tester, find.byKey(const ValueKey('filter-u2')));
      expect(find.text('Fegen'), findsNothing);
      expect(find.text('Saugen'), findsNothing);
      expect(find.text('Kochen'), findsOneWidget);
      expect(find.text('Giessen'), findsOneWidget);

      await tap(tester, find.byKey(const ValueKey('filter-alle')));
      expect(find.text('Fegen'), findsOneWidget);
      expect(find.text('Saugen'), findsOneWidget);
    });

    testWidgets('Tablet: gewählte Person ist als ChoiceChip markiert', (
      tester,
    ) async {
      await pumpTablet(tester);

      await tap(tester, find.byKey(const ValueKey('filter-u1')));

      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const ValueKey('filter-u1')))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const ValueKey('filter-alle')))
            .selected,
        isFalse,
      );
    });

    testWidgets('Handy: Knöpfe tragen Name bzw. Alle als Tooltip', (
      tester,
    ) async {
      await pumpHandy(tester);

      expect(find.byTooltip('alex'), findsOneWidget);
      expect(find.byTooltip('Bea'), findsOneWidget);
      expect(find.byTooltip('Alle'), findsOneWidget);
    });

    testWidgets('Handy: Person blendet fremde aus, Alle zeigt wieder', (
      tester,
    ) async {
      await pumpHandy(tester);

      await tap(tester, find.byKey(const ValueKey('filter-u2')));
      expect(find.text('Fegen'), findsNothing);
      expect(find.text('Kochen'), findsOneWidget);

      await tap(tester, find.byKey(const ValueKey('filter-alle')));
      expect(find.text('Fegen'), findsOneWidget);
    });

    testWidgets('Person ohne Aufgaben zeigt Nichts zu tun in der Spalte', (
      tester,
    ) async {
      await pumpTablet(tester);

      await tap(tester, find.byKey(const ValueKey('filter-u1')));

      // u1 hat keine Aufgabe im Monat.
      expect(find.text('Nichts zu tun'), findsOneWidget);
    });
  });

  group('Neu laden und Wiederkehr', () {
    testWidgets('Wischen nach unten lädt Aufgaben, Punkte, Mitglieder neu', (
      tester,
    ) async {
      await pumpHandy(tester);
      expect(aufgabenRepo.listed, hasLength(1));
      expect(punkteRepo.abgefragt, hasLength(1));
      expect(membersRepo.listed, hasLength(1));

      await wischen(tester);

      expect(aufgabenRepo.listed, hasLength(2));
      expect(punkteRepo.abgefragt, hasLength(2));
      expect(membersRepo.listed, hasLength(2));
    });

    testWidgets('Wischen nach unten setzt den Filter auf Alle', (tester) async {
      await pumpHandy(tester);
      await tap(tester, find.byKey(const ValueKey('filter-u2')));
      expect(find.text('Fegen'), findsNothing);

      await wischen(tester);

      expect(find.text('Fegen'), findsOneWidget);
    });

    testWidgets('App wieder sichtbar setzt den Filter auf Alle', (
      tester,
    ) async {
      await pumpHandy(tester);
      await tap(tester, find.byKey(const ValueKey('filter-u2')));
      expect(find.text('Fegen'), findsNothing);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Fegen'), findsOneWidget);
    });
  });

  group('Rechte', () {
    testWidgets('Eltern-Modus zeigt Neue Aufgabe', (tester) async {
      await pumpTablet(tester);

      expect(find.byTooltip('Neue Aufgabe'), findsOneWidget);
    });

    testWidgets('Kinder-Modus zeigt kein Neue Aufgabe', (tester) async {
      await pumpTablet(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );

      await container.read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();

      expect(find.byTooltip('Neue Aufgabe'), findsNothing);
    });
  });

  group('Zustände', () {
    testWidgets('Laden zeigt einen Fortschrittsanzeiger', (tester) async {
      await pumpStart(tester, size: handy);
      // Zweiter Aufbau ohne Settle: erster Frame ist noch im Laden.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      container.invalidate(aufgabenProvider);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('Tablet ohne Aufgaben zeigt je Spalte Nichts zu tun', (
      tester,
    ) async {
      await pumpStart(tester, size: tablet, liste: const []);

      expect(find.text('Nichts zu tun'), findsNWidgets(3));
    });

    testWidgets('Handy ohne Aufgaben zeigt Nichts zu tun', (tester) async {
      await pumpStart(tester, size: handy, liste: const []);

      expect(find.text('Nichts zu tun'), findsOneWidget);
    });

    testWidgets('Fehler zeigt die Meldung und Neu laden lädt erneut', (
      tester,
    ) async {
      await pumpStart(
        tester,
        size: handy,
        listError: const NetworkException('Kaputt'),
      );

      expect(
        find.text(
          'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
        ),
        findsOneWidget,
      );
      expect(aufgabenRepo.listed, hasLength(1));

      await tap(tester, find.text('Neu laden'));

      expect(aufgabenRepo.listed, hasLength(2));
    });
  });

  group('Aufgabe öffnen', () {
    testWidgets('Tipp auf Karte ruft aufgabeOeffnen mit Aufgabe und Termin', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final geoeffnet = <(Aufgabe, Termin)>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesProvider.overrideWithValue(await buildTestPrefs()),
            currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
            aufgabenRepositoryProvider.overrideWithValue(
              FakeAufgabenRepository(aufgaben: [aufgaben[1]]),
            ),
            membersRepositoryProvider.overrideWithValue(
              FakeMembersRepository(),
            ),
            punkteRepositoryProvider.overrideWithValue(FakePunkteRepository()),
            uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('de'),
            home: StartScreen(
              aufgabeOeffnen: (_, a, t) async => geoeffnet.add((a, t)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tap(tester, find.byType(AufgabenKarte));

      expect(geoeffnet, hasLength(1));
      expect(geoeffnet.single.$1.titel, 'Kochen');
      expect(geoeffnet.single.$2.spalte, Spalte.heute);
    });
  });
}
