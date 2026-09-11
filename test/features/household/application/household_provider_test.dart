import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/network/network.dart';
import 'package:flutter_template/features/household/application/household_provider.dart';
import 'package:flutter_template/features/household/data/household.dart';
import 'package:flutter_template/features/household/data/household_member.dart';
import 'package:flutter_template/features/household/data/join_request.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_household_repository.dart';

void main() {
  ProviderContainer buildContainer(FakeHouseholdRepository fake) {
    final container = ProviderContainer(
      overrides: [householdRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('myHouseholdProvider liefert den eigenen Haushalt oder null', () async {
    final own = Household(
      id: '1',
      name: 'WG Nord',
      joinMode: HouseholdJoinMode.open,
      memberCount: 2,
      myStatus: MembershipStatus.owner,
    );
    final other = Household(
      id: '2',
      name: 'WG Süd',
      joinMode: HouseholdJoinMode.open,
      memberCount: 4,
      myStatus: MembershipStatus.none,
    );
    final fake = FakeHouseholdRepository(households: [other, own]);
    final container = buildContainer(fake);
    final sub = container.listen(householdsProvider, (prev, next) {});
    addTearDown(sub.close);

    await container.read(householdsProvider.future);

    expect(container.read(myHouseholdProvider), own);

    final fakeWithoutOwn = FakeHouseholdRepository(households: [other]);
    final container2 = buildContainer(fakeWithoutOwn);
    final sub2 = container2.listen(householdsProvider, (prev, next) {});
    addTearDown(sub2.close);
    await container2.read(householdsProvider.future);

    expect(container2.read(myHouseholdProvider), isNull);
  });

  test(
    'create ruft Repository mit getrimmtem Namen und lädt Liste neu',
    () async {
      final fake = FakeHouseholdRepository();
      final container = buildContainer(fake);
      final sub = container.listen(householdsProvider, (prev, next) {});
      addTearDown(sub.close);
      await container.read(householdsProvider.future);

      await container
          .read(householdControllerProvider.notifier)
          .create('  WG West  ', HouseholdJoinMode.request);

      expect(fake.calls, contains('create:WG West'));
      expect(fake.calls.where((c) => c == 'list').length, 2);
    },
  );

  test('create mit leerem Namen tut nichts', () async {
    final fake = FakeHouseholdRepository();
    final container = buildContainer(fake);
    final sub = container.listen(householdsProvider, (prev, next) {});
    addTearDown(sub.close);
    await container.read(householdsProvider.future);

    await container
        .read(householdControllerProvider.notifier)
        .create('   ', HouseholdJoinMode.request);

    expect(fake.calls.any((c) => c.startsWith('create:')), isFalse);
  });

  test('join, request, leave rufen das Repository mit der id', () async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'abc',
          name: 'WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 1,
          myStatus: MembershipStatus.none,
        ),
      ],
    );
    final container = buildContainer(fake);
    final sub = container.listen(householdsProvider, (prev, next) {});
    addTearDown(sub.close);
    await container.read(householdsProvider.future);
    final controller = container.read(householdControllerProvider.notifier);

    await controller.join('abc');
    await controller.request('abc');
    await controller.leave('abc');

    expect(fake.calls, containsAll(['join:abc', 'request:abc', 'leave:abc']));
  });

  test('Fehler im Repository landet als AppException im State', () async {
    final fake = FakeHouseholdRepository(
      error: const ServerException('kaputt'),
    );
    final container = buildContainer(fake);

    await container.read(householdControllerProvider.notifier).join('abc');

    final state = container.read(householdControllerProvider);
    expect(state, isA<AsyncError<void>>());
    expect(state.error, isA<AppException>());
  });

  test('joinByCode normalisiert den Code und ruft das Repository', () async {
    final fake = FakeHouseholdRepository(codes: {'h1': 'ABCDEF12'});
    final container = buildContainer(fake);

    await container
        .read(householdControllerProvider.notifier)
        .joinByCode(' ab cd ef12 ');

    expect(fake.calls, contains('joinByCode:ABCDEF12'));
  });

  test('joinByCode mit leerem Code tut nichts', () async {
    final fake = FakeHouseholdRepository();
    final container = buildContainer(fake);

    await container
        .read(householdControllerProvider.notifier)
        .joinByCode('   ');

    expect(fake.calls.any((c) => c.startsWith('joinByCode:')), isFalse);
  });

  test(
    'approve, reject, removeMember, withdrawRequest rufen das Repository und laden neu',
    () async {
      final fake = FakeHouseholdRepository(
        members: {
          'h1': [
            const HouseholdMember(
              userId: 'u1',
              displayName: 'Anna',
              role: MembershipStatus.member,
            ),
          ],
        },
        requests: {
          'h1': [const JoinRequest(id: 'r1', householdId: 'h1', userId: 'u2')],
        },
      );
      final container = buildContainer(fake);
      final membersSub = container.listen(
        householdMembersProvider('h1'),
        (prev, next) {},
      );
      final requestsSub = container.listen(
        householdRequestsProvider('h1'),
        (prev, next) {},
      );
      addTearDown(membersSub.close);
      addTearDown(requestsSub.close);
      await container.read(householdMembersProvider('h1').future);
      await container.read(householdRequestsProvider('h1').future);

      final controller = container.read(householdControllerProvider.notifier);
      await controller.approve('r1');
      await controller.reject('r1');
      await controller.removeMember('h1', 'u1');
      await controller.withdrawRequest('h1');

      expect(
        fake.calls,
        containsAll([
          'approve:r1',
          'reject:r1',
          'removeMember:h1:u1',
          'withdrawRequest:h1',
        ]),
      );
      expect(fake.calls.where((c) => c == 'members:h1').length, greaterThan(1));
      expect(
        fake.calls.where((c) => c == 'pendingRequests:h1').length,
        greaterThan(1),
      );
    },
  );

  test(
    'regenerateCode liefert danach den neuen Code über householdCodeProvider',
    () async {
      final fake = FakeHouseholdRepository(codes: {'h1': 'OLDCODE1'});
      final container = buildContainer(fake);
      final sub = container.listen(
        householdCodeProvider('h1'),
        (prev, next) {},
      );
      addTearDown(sub.close);
      final before = await container.read(householdCodeProvider('h1').future);
      expect(before, 'OLDCODE1');

      await container
          .read(householdControllerProvider.notifier)
          .regenerateCode('h1');

      final after = await container.read(householdCodeProvider('h1').future);
      expect(after, isNot('OLDCODE1'));
    },
  );
}
