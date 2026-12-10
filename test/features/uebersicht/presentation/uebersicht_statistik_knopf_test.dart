import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/app.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/features/uebersicht/data/statistik_repository.dart';
import 'package:scrubbit/features/uebersicht/domain/statistik.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/kategorien/fake_kategorien_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../test_app.dart';
import '../application/fake_statistik_repository.dart';

void main() {
  Future<void> pump(WidgetTester tester, {bool kind = false}) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.uebersicht.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(),
          ),
          kategorienRepositoryProvider.overrideWithValue(
            FakeKategorienRepository(),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          erledigungenRepositoryProvider.overrideWithValue(
            FakeErledigungenRepository(),
          ),
          statistikRepositoryProvider.overrideWithValue(
            FakeStatistikRepository(
              daten: const StatistikRohdaten(
                erledigungen: [],
                missed: [],
                strafen: [],
                verschiebungen: [],
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    if (kind) {
      await ProviderScope.containerOf(
        tester.element(find.byType(App)),
      ).read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
  }

  testWidgets('Eltern: Zuverlässigkeits-Knopf öffnet die Statistik', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byTooltip('Zuverlässigkeit'), findsOneWidget);

    await tester.tap(find.byTooltip('Zuverlässigkeit'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Zuverlässigkeit'), findsOneWidget);
  });

  testWidgets('Kind: Zuverlässigkeits-Knopf fehlt', (tester) async {
    await pump(tester, kind: true);

    expect(find.byTooltip('Zuverlässigkeit'), findsNothing);
  });
}
