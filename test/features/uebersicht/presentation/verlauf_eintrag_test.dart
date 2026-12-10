import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/erledigungen/verlauf.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/features/uebersicht/presentation/verlauf_eintrag.dart';

import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';

void main() {
  // geplant 18.07. (Samstag), erledigt 20.07. 15:20 lokal.
  final geplant18 = DateTimeRange(
    start: DateTime(2026, 7, 18),
    end: DateTime(2026, 7, 18),
  );
  final zeit = DateTime(2026, 7, 20, 15, 20);

  VerlaufEintrag eintrag({
    VerlaufArt art = VerlaufArt.erledigung,
    int punkte = 4,
    int? regulaer = 3,
    DateTimeRange? geplant,
    DateTime? erledigt,
    String? notiz,
    List<String> personen = const ['u1'],
  }) => VerlaufEintrag(
    art: art,
    id: 'c1',
    personen: personen,
    punkte: punkte,
    regulaer: regulaer,
    zeit: erledigt ?? zeit,
    aufgabeId: 't1',
    titel: 'Fegen',
    emoji: '🧹',
    geplant: geplant,
    notiz: notiz,
  );

  late FakeErledigungenRepository repo;

  Future<void> oeffne(
    WidgetTester tester,
    VerlaufEintrag e, {
    bool kind = false,
  }) async {
    repo = FakeErledigungenRepository(verlaufEintraege: [e]);
    tester.view.physicalSize = const Size(800, 2000);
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
    showVerlaufEintrag(context, e);
    await tester.pumpAndSettle();
  }

  Future<void> tippe(WidgetTester tester, Finder ziel) async {
    await tester.ensureVisible(ziel);
    await tester.pumpAndSettle();
    await tester.tap(ziel);
    await tester.pumpAndSettle();
  }

  final speichern = find.byWidgetPredicate(
    (w) => w is BildKnopf && w.label == 'Speichern',
  );
  bool speichernAktiv(WidgetTester tester) =>
      tester.widget<BildKnopf>(speichern).onTap != null;

  Future<void> bearbeiten(WidgetTester tester, VerlaufEintrag e) async {
    await oeffne(tester, e);
    await tippe(tester, find.text('Bearbeiten'));
  }

  group('Einzelheiten', () {
    testWidgets('Geplant zeigt den UTC-Kalendertag, Erledigt die Uhrzeit', (
      tester,
    ) async {
      await oeffne(tester, eintrag(geplant: geplant18));

      expect(find.textContaining('Geplant: Sa, 18.07.'), findsOneWidget);
      expect(find.textContaining('17.07.'), findsNothing);
      expect(find.textContaining('19.07.'), findsNothing);
      expect(find.text('Erledigt: Mo, 20.07. um 15:20'), findsOneWidget);
    });

    testWidgets('Geplant mit Spanne zeigt Anfang – Ende', (tester) async {
      await oeffne(
        tester,
        eintrag(
          geplant: DateTimeRange(
            start: DateTime(2026, 7, 18),
            end: DateTime(2026, 7, 19),
          ),
        ),
      );

      expect(
        find.textContaining('Geplant: Sa, 18.07. – So, 19.07.'),
        findsOneWidget,
      );
    });

    testWidgets('2 Tage nach geplant zeigt „erst 2 Tage später“', (
      tester,
    ) async {
      await oeffne(tester, eintrag(geplant: geplant18));

      expect(
        find.text('erst 2 Tage später erledigt (war verpasst)'),
        findsOneWidget,
      );
    });

    testWidgets('1 Tag nach geplant steht im Singular', (tester) async {
      await oeffne(
        tester,
        eintrag(geplant: geplant18, erledigt: DateTime(2026, 7, 19, 9)),
      );

      expect(
        find.text('erst 1 Tag später erledigt (war verpasst)'),
        findsOneWidget,
      );
    });

    testWidgets('pünktlich erledigt zeigt keinen Später-Text', (tester) async {
      await oeffne(
        tester,
        eintrag(geplant: geplant18, erledigt: DateTime(2026, 7, 18, 9)),
      );

      expect(find.textContaining('später erledigt'), findsNothing);
    });

    testWidgets('Punkte 4 und regulär 3 zeigen beide', (tester) async {
      await oeffne(tester, eintrag());

      expect(find.text('4 Punkte'), findsOneWidget);
      expect(find.text('regulär: 3'), findsOneWidget);
    });

    testWidgets('regulär gleich den Punkten fehlt', (tester) async {
      await oeffne(tester, eintrag(regulaer: 4));

      expect(find.text('4 Punkte'), findsOneWidget);
      expect(find.textContaining('regulär'), findsNothing);
    });

    testWidgets('regulär null fehlt', (tester) async {
      await oeffne(tester, eintrag(regulaer: null));

      expect(find.textContaining('regulär'), findsNothing);
    });

    testWidgets('Notiz steht als Klartext im Fenster', (tester) async {
      await oeffne(tester, eintrag(notiz: 'unter dem Tisch'));

      expect(find.text('unter dem Tisch'), findsOneWidget);
    });

    testWidgets('ohne Notiz und ohne geplant fehlen beide Zeilen', (
      tester,
    ) async {
      await oeffne(tester, eintrag(notiz: ''));

      expect(find.textContaining('Geplant'), findsNothing);
      expect(find.text('unter dem Tisch'), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('Abzug zeigt „−4 Punkte“ mit Unicode-Minus', (tester) async {
      await oeffne(tester, eintrag(art: VerlaufArt.abzug));

      expect(find.text('−4 Punkte'), findsOneWidget);
    });
  });

  group('Bearbeiten-Knopf', () {
    testWidgets('Kinder-Modus zeigt kein Bearbeiten', (tester) async {
      await oeffne(tester, eintrag(), kind: true);

      expect(find.text('Bearbeiten'), findsNothing);
    });

    testWidgets('Eltern-Modus zeigt Bearbeiten', (tester) async {
      await oeffne(tester, eintrag());

      expect(find.text('Bearbeiten'), findsOneWidget);
    });

    testWidgets('Abzug zeigt auch Eltern kein Bearbeiten', (tester) async {
      await oeffne(tester, eintrag(art: VerlaufArt.abzug));

      expect(find.text('−4 Punkte'), findsOneWidget);
      expect(find.text('Bearbeiten'), findsNothing);
    });

    testWidgets(
      'Abzug fragt „Wer bekam den Abzug?“ statt „Wer hat’s erledigt?“',
      (tester) async {
        await oeffne(tester, eintrag(art: VerlaufArt.abzug));

        expect(find.text('Wer bekam den Abzug?'), findsOneWidget);
        expect(find.text('Wer hat’s erledigt?'), findsNothing);
      },
    );
  });

  group('Bearbeiten', () {
    testWidgets('Personen zeigen ihre Namen unter „Wer hat’s erledigt?“', (
      tester,
    ) async {
      await bearbeiten(tester, eintrag());

      expect(find.text('Wer hat’s erledigt?'), findsOneWidget);
      for (final name in ['alex', 'Bea', 'Cem']) {
        expect(find.text(name), findsOneWidget);
      }
    });

    testWidgets('ohne gewählte Person ist Speichern deaktiviert', (
      tester,
    ) async {
      await bearbeiten(tester, eintrag());
      expect(speichernAktiv(tester), isTrue);

      await tippe(tester, find.text('alex'));

      expect(speichernAktiv(tester), isFalse);
      await tester.tap(speichern, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(repo.geaendert, isEmpty);
    });

    testWidgets('Speichern schickt die Änderung, lädt neu und schließt', (
      tester,
    ) async {
      await bearbeiten(tester, eintrag(notiz: 'alt'));
      final limitsVorher = repo.verlaufLimits.length;

      await tippe(tester, find.text('Bea'));
      await tippe(tester, find.byTooltip('mehr Punkte'));
      await tester.enterText(find.byType(TextField), 'neu');
      await tester.pumpAndSettle();
      await tippe(tester, speichern);

      expect(repo.geaendert, hasLength(1));
      final g = repo.geaendert.single;
      expect(g.id, 'c1');
      expect(g.wer, unorderedEquals(['u1', 'u2']));
      expect(g.punkte, 5);
      expect(g.notiz, 'neu');
      expect(g.erledigtAm.isAtSameMomentAs(zeit), isTrue);
      expect(repo.verlaufLimits.length, greaterThan(limitsVorher));
      expect(find.text('Bearbeiten'), findsNothing);
      expect(find.text('Eintrag löschen'), findsNothing);
    });

    testWidgets('„Eintrag löschen“ öffnet die Rückfrage', (tester) async {
      await bearbeiten(tester, eintrag());

      await tippe(tester, find.text('Eintrag löschen'));

      expect(find.text('Abbrechen'), findsOneWidget);
      expect(find.text('Löschen'), findsOneWidget);
      expect(repo.geloescht, isEmpty);
    });

    testWidgets('Löschen bestätigen löscht und schließt das Fenster', (
      tester,
    ) async {
      await bearbeiten(tester, eintrag());
      await tippe(tester, find.text('Eintrag löschen'));

      await tippe(tester, find.text('Löschen'));

      expect(repo.geloescht, ['c1']);
      expect(find.text('Eintrag löschen'), findsNothing);
      expect(find.text('Bearbeiten'), findsNothing);
    });

    testWidgets('Abbrechen in der Rückfrage löscht nichts', (tester) async {
      await bearbeiten(tester, eintrag());
      await tippe(tester, find.text('Eintrag löschen'));

      await tippe(tester, find.text('Abbrechen'));

      expect(repo.geloescht, isEmpty);
      expect(find.text('Löschen'), findsNothing);
    });
  });
}
