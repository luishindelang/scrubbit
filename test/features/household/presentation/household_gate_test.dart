import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/auth/application/auth_provider.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/portal/portal_provider.dart';

import '../../../test_app.dart';
import '../../../core/household/fake_household_repository.dart';

class _DauerFehler extends FakeHouseholdRepository {
  _DauerFehler() : super([]);
  int calls = 0;

  @override
  Future<List<Household>> list() async {
    calls++;
    throw const NetworkException();
  }
}

void main() {
  final startPage = find.widgetWithText(AppBar, 'Start');

  Future<void> pumpGate(
    WidgetTester tester,
    FakeHouseholdRepository repository, {
    bool hasSupabase = true,
    List<Uri>? opened,
  }) async {
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          hasSupabaseProvider.overrideWithValue(hasSupabase),
          currentUserProvider.overrideWithValue(null),
          householdRepositoryProvider.overrideWithValue(repository),
          portalOpenerProvider.overrideWithValue((uri) async {
            opened?.add(uri);
            return true;
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mehrere Haushalte: Tipp auf einen zeigt die Startseite', (
    tester,
  ) async {
    await pumpGate(tester, FakeHouseholdRepository([anna, wg]));
    expect(find.text('Haushalt wählen'), findsOneWidget);
    expect(find.text('Familie Anna'), findsOneWidget);
    expect(startPage, findsNothing);

    await tester.tap(find.text('WG Nord'));
    await tester.pumpAndSettle();

    expect(startPage, findsOneWidget);
  });

  testWidgets('kein Haushalt: Hinweis und Knopf zum Portal', (tester) async {
    final opened = <Uri>[];
    await pumpGate(tester, FakeHouseholdRepository([]), opened: opened);
    expect(find.text('Du bist noch in keinem Haushalt.'), findsOneWidget);

    await tester.tap(find.text('Portal öffnen'));
    await tester.pumpAndSettle();

    expect(opened, [portalUri(PortalPage.household)]);
  });

  testWidgets('nach Ladefehler holt Neu laden erneut', (tester) async {
    await pumpGate(
      tester,
      FakeHouseholdRepository([anna], error: const NetworkException()),
    );
    expect(startPage, findsNothing);

    await tester.tap(find.text('Neu laden'));
    await tester.pumpAndSettle();

    expect(startPage, findsOneWidget);
  });

  testWidgets('beim Zurückkommen in die App wird neu geladen', (tester) async {
    final repository = FakeHouseholdRepository([]);
    await pumpGate(tester, repository);
    repository.households.add(anna);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(startPage, findsOneWidget);
  });

  testWidgets('ohne Backend erscheint die Seite direkt', (tester) async {
    await pumpGate(tester, FakeHouseholdRepository([]), hasSupabase: false);

    expect(startPage, findsOneWidget);
  });

  testWidgets('Server weg: Ladefehler löst keine Anfrageschleife aus', (
    tester,
  ) async {
    final repository = _DauerFehler();
    await pumpGate(tester, repository);
    await tester.pump(const Duration(seconds: 30));

    expect(repository.calls, 1);
  });
}
