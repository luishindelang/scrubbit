import 'package:flutter_template/features/household/data/household.dart';
import 'package:flutter_template/features/household/data/household_member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HouseholdMember.fromJson', () {
    test('nimmt display_name aus profiles, leer ohne Profil', () {
      final withProfile = HouseholdMember.fromJson({
        'user_id': 'u1',
        'role': 'owner',
        'profiles': {'display_name': 'Anna'},
      });
      expect(withProfile.userId, 'u1');
      expect(withProfile.displayName, 'Anna');
      expect(withProfile.role, MembershipStatus.owner);

      final withoutProfile = HouseholdMember.fromJson({
        'user_id': 'u2',
        'role': 'member',
        'profiles': null,
      });
      expect(withoutProfile.displayName, '');
      expect(withoutProfile.role, MembershipStatus.member);
    });
  });
}
