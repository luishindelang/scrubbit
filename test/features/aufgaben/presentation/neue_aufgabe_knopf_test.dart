import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';

import '../../../core/household/fake_household_repository.dart';
import '../../../test_app.dart';

void main() {
  testWidgets('Start zeigt den Knopf Neue Aufgabe nur im Eltern-Modus', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Neue Aufgabe'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await container.read(modusProvider.notifier).sperren();
    await tester.pumpAndSettle();

    expect(find.byTooltip('Neue Aufgabe'), findsNothing);
  });
}
