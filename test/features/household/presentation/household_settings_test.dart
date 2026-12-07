import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/auth/application/auth_provider.dart';
import 'package:scrubbit/features/household/application/household_providers.dart';
import 'package:scrubbit/features/household/data/household_repository.dart';

import '../../../test_app.dart';
import '../fake_household_repository.dart';

void main() {
  testWidgets('Einstellungen: Tipp auf einen Haushalt merkt die Wahl', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.settings.path,
        overrides: [
          hasSupabaseProvider.overrideWithValue(true),
          currentUserProvider.overrideWithValue(null),
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository([anna, wg]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final name = find.text('WG Nord');
    await tester.scrollUntilVisible(
      name,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(name);
    await tester.pumpAndSettle();
    await tester.tap(name);
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(name));
    expect(container.read(selectedHouseholdIdProvider), 'b');
  });
}
