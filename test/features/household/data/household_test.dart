import 'package:flutter_template/features/household/data/household.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Household.fromJson', () {
    test('mappt join_mode und my_status', () {
      final open = Household.fromJson({
        'id': '1',
        'name': 'WG Nord',
        'join_mode': 'open',
        'member_count': 3,
        'my_status': 'owner',
      });
      expect(open.joinMode, HouseholdJoinMode.open);
      expect(open.myStatus, MembershipStatus.owner);

      final request = Household.fromJson({
        'id': '2',
        'name': 'WG Süd',
        'join_mode': 'request',
        'member_count': 2,
        'my_status': null,
      });
      expect(request.joinMode, HouseholdJoinMode.request);
      expect(request.myStatus, MembershipStatus.none);
    });
  });

  group('isMine', () {
    test('nur bei member oder owner', () {
      Household withStatus(MembershipStatus status) => Household(
        id: '1',
        name: 'WG',
        joinMode: HouseholdJoinMode.open,
        memberCount: 1,
        myStatus: status,
      );

      expect(withStatus(MembershipStatus.member).isMine, isTrue);
      expect(withStatus(MembershipStatus.owner).isMine, isTrue);
      expect(withStatus(MembershipStatus.pending).isMine, isFalse);
      expect(withStatus(MembershipStatus.none).isMine, isFalse);
    });
  });
}
