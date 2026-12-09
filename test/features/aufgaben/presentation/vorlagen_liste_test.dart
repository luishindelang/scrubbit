import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/features/aufgaben/presentation/vorlagen_liste.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/household/fake_household_repository.dart';

void main() {
  Aufgabe v(String titel) => Aufgabe(
    id: titel,
    householdId: 'a',
    emoji: '🧹',
    titel: titel,
    art: Art.einmalig,
  );

  Future<List<Aufgabe>> zeige(
    WidgetTester tester,
    List<Aufgabe> vorlagen, {
    String suche = 'Fe',
  }) async {
    final gewaehlt = <Aufgabe>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(vorlagenListe: vorlagen),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VorlagenListe(suche: suche, onWaehle: gewaehlt.add),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return gewaehlt;
  }

  testWidgets('zeigt Überschrift und eine Zeile je Treffer', (tester) async {
    await zeige(tester, [v('Fegen'), v('Feuer machen')]);

    expect(find.text('Schon mal angelegt'), findsOneWidget);
    expect(find.byKey(const ValueKey('vorlage-Fegen')), findsOneWidget);
    expect(find.byKey(const ValueKey('vorlage-Feuer machen')), findsOneWidget);
  });

  testWidgets('Antippen einer Zeile ruft onWaehle mit der Aufgabe', (
    tester,
  ) async {
    final fegen = v('Fegen');
    final gewaehlt = await zeige(tester, [fegen]);

    await tester.tap(find.byKey(const ValueKey('vorlage-Fegen')));

    expect(gewaehlt, [fegen]);
  });

  testWidgets('ohne Treffer ist nichts sichtbar', (tester) async {
    await zeige(tester, []);

    expect(find.text('Schon mal angelegt'), findsNothing);
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('bei zu kurzer Suche ist nichts sichtbar', (tester) async {
    await zeige(tester, [v('Fegen')], suche: 'F');

    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('bleibt bei vielen Treffern höchstens drei Zeilen hoch', (
    tester,
  ) async {
    await zeige(tester, [for (var i = 0; i < 8; i++) v('Fege $i')]);

    final zeile = tester.getSize(find.byType(ListTile).first).height;
    final liste = tester.getSize(find.byKey(const ValueKey('vorlagen-liste')));
    expect(liste.height, lessThanOrEqualTo(zeile * 3 + 80));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('vorlagen-liste')),
        matching: find.byType(Scrollable),
      ),
      findsOneWidget,
    );
  });
}
