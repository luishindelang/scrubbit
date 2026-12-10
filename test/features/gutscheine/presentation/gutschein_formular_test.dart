import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/gutscheine/gutscheine_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';

import '../../../core/gutscheine/fake_gutscheine_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';
import '../../../test_app.dart';

class _KaputtesRepository extends FakeGutscheineRepository {
  @override
  Future<void> anlegen(
    String householdId, {
    required String emoji,
    required String titel,
    required int kosten,
    required String farbe,
  }) async => throw const NetworkException('Kein Netz');
}

void main() {
  Future<void> pump(WidgetTester tester, FakeGutscheineRepository repo) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.gutscheine.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          punkteRepositoryProvider.overrideWithValue(
            FakePunkteRepository(punkte: {'u1': 20}),
          ),
          gutscheineRepositoryProvider.overrideWithValue(repo),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> haken(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Speichern'));
    await tester.pumpAndSettle();
  }

  testWidgets('Neu legt an und schließt', (tester) async {
    final repo = FakeGutscheineRepository();
    await pump(tester, repo);
    await tester.tap(find.byTooltip('Neuer Gutschein'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('gutschein-name')), 'Eis');
    await tester.tap(find.text('+5'));
    await tester.pump();
    await haken(tester);
    expect(repo.angelegt.single.$3, 'Eis');
    expect(repo.angelegt.single.$4, 6);
    expect(find.byKey(const ValueKey('gutschein-name')), findsNothing);
  });

  testWidgets('Bearbeiten ändert denselben Gutschein', (tester) async {
    final repo = FakeGutscheineRepository();
    await pump(tester, repo);
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+10'));
    await tester.pump();
    await haken(tester);
    expect(repo.geaendert.single.id, kaffee.id);
    expect(repo.geaendert.single.kosten, kaffee.kosten + 10);
  });

  testWidgets('Löschen nach Rückfrage ruft loeschen', (tester) async {
    final repo = FakeGutscheineRepository();
    await pump(tester, repo);
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Löschen'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.geloescht, [kaffee.id]);
    expect(find.byKey(const ValueKey('gutschein-name')), findsNothing);
  });

  testWidgets('Fehler: SnackBar, Formular bleibt offen', (tester) async {
    await pump(tester, _KaputtesRepository());
    await tester.tap(find.byTooltip('Neuer Gutschein'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('gutschein-name')), 'Eis');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Speichern'));
    // Kein pumpAndSettle: Es würde die SnackBar wieder verschwinden lassen.
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.text(
        'Keine Verbindung zum Server. Bitte Internet prüfen und erneut versuchen.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('gutschein-name')), findsOneWidget);
  });
}
