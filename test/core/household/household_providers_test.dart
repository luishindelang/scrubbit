import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/storage/preferences_provider.dart';
import 'package:scrubbit/features/auth/application/auth_provider.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import '../../test_app.dart';
import 'fake_household_repository.dart';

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

  test('Nutzerwechsel zeigt nicht den Haushalt des vorigen Nutzers', () async {
    final userId = NotifierProvider<_UserId, String>(_UserId.new);
    final container = ProviderContainer.test(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        hasSupabaseProvider.overrideWithValue(true),
        currentUserProvider.overrideWith((ref) => _user(ref.watch(userId))),
        householdRepositoryProvider.overrideWithValue(
          FakeHouseholdRepository([anna]),
        ),
      ],
    );
    container.listen(currentHouseholdProvider, (_, _) {});
    container.listen(householdsProvider, (_, _) {});
    await container.read(householdsProvider.future);
    expect(currentId(container), 'a');

    container.read(userId.notifier).state = 'zweiter';

    expect(container.read(currentHouseholdProvider).value, isNull);
    expect(container.read(householdsProvider).fresh, isNull);
  });

  test('Nutzerwechsel zeigt keinen alten Haushaltsnamen', () async {
    final userId = NotifierProvider<_UserId, String>(_UserId.new);
    final container = ProviderContainer.test(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        hasSupabaseProvider.overrideWithValue(true),
        currentUserProvider.overrideWith((ref) => _user(ref.watch(userId))),
        householdRepositoryProvider.overrideWithValue(
          FakeHouseholdRepository([anna]),
        ),
      ],
    );
    container.listen(currentHouseholdProvider, (_, _) {});
    container.listen(householdsProvider, (_, _) {});
    await container.read(householdsProvider.future);
    expect(
      container.read(currentHouseholdProvider).value?.name,
      'Familie Anna',
    );

    container.read(userId.notifier).state = 'zweiter';

    expect(container.read(currentHouseholdProvider).value?.name, isNull);
    final names = (container.read(householdsProvider).fresh ?? []).map(
      (h) => h.name,
    );
    expect(names, isNot(contains('Familie Anna')));
  });
}

class _UserId extends Notifier<String> {
  @override
  String build() => 'erster';
}

User _user(String id) =>
    User(id: id, appMetadata: {}, userMetadata: {}, aud: '', createdAt: '');
