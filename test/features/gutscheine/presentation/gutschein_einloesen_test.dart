import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/gutscheine/gutschein.dart';
import 'package:scrubbit/core/gutscheine/gutscheine_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/member.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/features/gutscheine/presentation/gutschein_einloesen.dart';

import '../../../core/gutscheine/fake_gutscheine_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';
import '../../../test_app.dart';

class _Kaputt extends FakeGutscheineRepository {
  @override
  Future<void> einloesen(Gutschein g, String u) =>
      throw const ValidationException('Server weg');
}

class _Wirft extends FakeGutscheineRepository {
  _Wirft(this.meldung);

  final String meldung;

  @override
  Future<void> einloesen(Gutschein g, String u) =>
      throw ValidationException(meldung);
}

void main() {
  const luis = Member(userId: 'u1', name: 'Luis', farbe: 'aa8b71');

  Future<void> oeffne(
    WidgetTester tester,
    FakeGutscheineRepository repo, {
    int punkte = 36,
  }) async {
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          gutscheineRepositoryProvider.overrideWithValue(repo),
          punkteRepositoryProvider.overrideWithValue(
            FakePunkteRepository(punkte: {'u1': punkte}),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    showGutscheinEinloesen(context, kaffee, luis);
    await tester.pumpAndSettle();
  }

  testWidgets('zeigt Gutschein und Guthaben der Person', (tester) async {
    await oeffne(tester, FakeGutscheineRepository());
    expect(find.text('Gutschein einlösen?'), findsOneWidget);
    expect(find.text('36'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
  });

  testWidgets('Einlösen bucht, schließt den Dialog', (tester) async {
    final repo = FakeGutscheineRepository();
    await oeffne(tester, repo);
    await tester.tap(find.text('Einlösen'));
    await tester.pumpAndSettle();
    expect(repo.eingeloest, [('g1', 'u1')]);
    expect(find.text('Gutschein einlösen?'), findsNothing);
  });

  testWidgets('Abbrechen schließt ohne zu buchen', (tester) async {
    final repo = FakeGutscheineRepository();
    await oeffne(tester, repo);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(repo.eingeloest, isEmpty);
    expect(find.text('Gutschein einlösen?'), findsNothing);
  });

  testWidgets('Fehler zeigt SnackBar, Dialog bleibt', (tester) async {
    await oeffne(tester, _Kaputt());
    await tester.tap(find.text('Einlösen'));
    await tester.pumpAndSettle();
    expect(find.text('Server weg'), findsOneWidget);
    expect(find.text('Gutschein einlösen?'), findsOneWidget);
  });

  for (final (schluessel, text) in [
    ('zu_wenig_punkte', 'Nicht genug Punkte'),
    ('kein_mitglied', 'Du bist kein Mitglied dieses Haushalts.'),
    ('gutschein_geloescht', 'Diesen Gutschein gibt es nicht mehr.'),
  ]) {
    testWidgets('Schlüssel $schluessel wird übersetzt', (tester) async {
      await oeffne(tester, _Wirft(schluessel));
      await tester.tap(find.text('Einlösen'));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(find.text(schluessel), findsNothing);
    });
  }

  testWidgets('zu wenig eigene Punkte: Einlösen gesperrt', (tester) async {
    final repo = FakeGutscheineRepository();
    await oeffne(tester, repo, punkte: 10);
    await tester.tap(find.text('Einlösen'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(repo.eingeloest, isEmpty);
  });
}
