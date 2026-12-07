import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/storage/preferences_provider.dart';
import 'package:scrubbit/features/auth/application/auth_provider.dart';
import 'package:scrubbit/features/household/application/household_providers.dart';
import 'package:scrubbit/features/household/data/household_model.dart';
import 'package:scrubbit/features/household/data/household_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../test_app.dart';
import '../fake_household_repository.dart';

void main() {
  late SharedPreferencesWithCache prefs;

  setUp(() async => prefs = await buildTestPrefs());

  Future<ProviderContainer> load(List<Household> households) async {
    final container = ProviderContainer.test(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        hasSupabaseProvider.overrideWithValue(true),
        currentUserProvider.overrideWithValue(null),
        householdRepositoryProvider.overrideWithValue(
          FakeHouseholdRepository(households),
        ),
      ],
    );
    container.listen(currentHouseholdProvider, (_, _) {});
    await container.read(householdsProvider.future);
    return container;
  }

  String? currentId(ProviderContainer container) =>
      container.read(currentHouseholdProvider).requireValue?.id;

  test('der einzige Haushalt wird gewählt', () async {
    expect(currentId(await load([anna])), 'a');
  });

  test('mehrere Haushalte ohne Wahl ergeben null', () async {
    expect(currentId(await load([anna, wg])), isNull);
  });

  test('die Wahl wird gemerkt und neu gelesen', () async {
    final first = await load([anna, wg]);
    await first.read(selectedHouseholdIdProvider.notifier).select('b');

    expect(currentId(await load([anna, wg])), 'b');
  });

  test('gemerkter, fehlender Haushalt fällt auf den einzigen zurück', () async {
    final first = await load([anna, wg]);
    await first.read(selectedHouseholdIdProvider.notifier).select('b');

    expect(currentId(await load([anna])), 'a');
  });
}
