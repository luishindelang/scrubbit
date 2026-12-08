import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/nutzer/application/members_provider.dart';
import 'package:scrubbit/features/nutzer/data/members_repository.dart';

import '../../../core/household/fake_household_repository.dart';
import '../fake_members_repository.dart';

void main() {
  Future<ProviderContainer> load(
    FakeMembersRepository repository, {
    Household? household = anna,
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        currentHouseholdProvider.overrideWithValue(AsyncData(household)),
        membersRepositoryProvider.overrideWithValue(repository),
      ],
    );
    container.listen(membersProvider, (_, _) {});
    await container.read(membersProvider.future);
    return container;
  }

  List<String> ids(ProviderContainer container) => [
    for (final m in container.read(membersProvider).requireValue) m.userId,
  ];

  test('lädt die Mitglieder des aktuellen Haushalts', () async {
    final repository = FakeMembersRepository();
    final container = await load(repository);

    expect(repository.listed, ['a']);
    expect(ids(container), ['u1', 'u2', 'u3']);
  });

  test('ohne Haushalt leere Liste und kein Aufruf', () async {
    final repository = FakeMembersRepository();
    final container = await load(repository, household: null);

    expect(ids(container), isEmpty);
    expect(repository.listed, isEmpty);
  });

  test('setColor speichert die neue Farbe', () async {
    final repository = FakeMembersRepository();
    final container = await load(repository);

    await container.read(membersProvider.notifier).setColor('u2', '9482b8');

    final (householdId, saved) = repository.saved.single;
    expect(householdId, 'a');
    expect(saved.map((m) => m.farbe), ['ffc342', '9482b8', '2596c7']);
    expect(container.read(membersProvider).requireValue[1].farbe, '9482b8');
  });

  test('setIcon speichert das Icon', () async {
    final repository = FakeMembersRepository();
    final container = await load(repository);

    await container.read(membersProvider.notifier).setIcon('u1', '🦊');

    expect(repository.saved.single.$2.first.icon, '🦊');
    expect(container.read(membersProvider).requireValue.first.icon, '🦊');
  });

  test('setIcon mit null entfernt das Icon', () async {
    final repository = FakeMembersRepository();
    final container = await load(repository);

    await container.read(membersProvider.notifier).setIcon('u2', null);

    expect(repository.saved.single.$2[1].icon, isNull);
    expect(container.read(membersProvider).requireValue[1].icon, isNull);
  });

  test('reorder speichert die neue Reihenfolge', () async {
    final repository = FakeMembersRepository();
    final container = await load(repository);

    await container.read(membersProvider.notifier).reorder(0, 2);

    expect(repository.saved.single.$2.map((m) => m.userId), ['u2', 'u3', 'u1']);
    expect(ids(container), ['u2', 'u3', 'u1']);
  });

  test('Speicherfehler stellt den alten Stand her und wirft', () async {
    final container = await load(
      FakeMembersRepository(saveError: const NetworkException()),
    );

    await expectLater(
      container.read(membersProvider.notifier).reorder(0, 2),
      throwsA(isA<AppException>()),
    );

    expect(ids(container), ['u1', 'u2', 'u3']);
  });
}
