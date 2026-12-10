import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';
import 'package:scrubbit/features/start/presentation/neuigkeiten_fenster.dart';

import '../../../core/household/fake_household_repository.dart';
import '../../../core/neuigkeiten/fake_neuigkeiten_repository.dart';

void main() {
  Future<FakeNeuigkeitenRepository> oeffne(
    WidgetTester tester,
    List<Neuigkeit> liste,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeNeuigkeitenRepository(liste: liste);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          neuigkeitenRepositoryProvider.overrideWithValue(repo),
          uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 12)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showNeuigkeiten(context),
              child: const Text('auf'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('auf'));
    await tester.pumpAndSettle();
    return repo;
  }

  final liste = [
    neuigkeit(
      '1',
      art: NeuigkeitArt.jetztWichtig,
      am: DateTime(2025, 7, 23, 11, 5),
      titel: 'Tanken',
      text: 'Als wichtig markiert · von Maria',
    ),
    neuigkeit(
      '2',
      art: NeuigkeitArt.nichtMitgemacht,
      am: DateTime(2025, 7, 22, 18, 20),
      gelesen: true,
      titel: 'Kochen',
    ),
  ];

  testWidgets('zeigt Gruppen, Art, Uhrzeit und Neu-Label', (tester) async {
    await oeffne(tester, liste);

    expect(find.text('Neuigkeiten'), findsOneWidget);
    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('Gestern'), findsOneWidget);
    expect(find.text('Jetzt wichtig'), findsOneWidget);
    expect(find.text('Nicht mitgemacht'), findsOneWidget);
    expect(find.text('Tanken'), findsOneWidget);
    expect(find.text('11:05'), findsOneWidget);
    expect(find.text('NEU'), findsOneWidget);
    expect(find.text('Als wichtig markiert · von Maria'), findsOneWidget);
  });

  testWidgets('neueste steht oben', (tester) async {
    await oeffne(tester, liste);

    expect(
      tester.getTopLeft(find.text('Tanken')).dy,
      lessThan(tester.getTopLeft(find.text('Kochen')).dy),
    );
  });

  testWidgets('Alle gelesen ruft das Repository', (tester) async {
    final repo = await oeffne(tester, liste);

    await tester.tap(find.text('Alle gelesen'));
    await tester.pumpAndSettle();

    expect(repo.alleGelesenAufrufe, 1);
  });

  testWidgets('Tipp auf Ungelesenes markiert es', (tester) async {
    final repo = await oeffne(tester, liste);

    await tester.tap(find.text('Tanken'));
    await tester.pumpAndSettle();

    expect(repo.gelesenIds, ['1']);
  });

  testWidgets('ohne Neuigkeiten steht ein Hinweis da', (tester) async {
    await oeffne(tester, []);

    expect(find.text('Noch keine Neuigkeiten'), findsOneWidget);
  });

  testWidgets('Jetzt wichtig steht in der Schrift der gelben Karte', (
    tester,
  ) async {
    await oeffne(tester, liste);

    final farben = Theme.of(tester.element(find.text('Tanken'))).colorScheme;
    final art = tester.widget<Text>(find.text('Jetzt wichtig'));
    expect(art.style?.color, farben.onTertiaryContainer);
  });
}
