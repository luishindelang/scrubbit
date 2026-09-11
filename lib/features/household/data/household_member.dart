import 'household.dart';

/// Eine Zeile aus `household_members` mit dem Profilnamen per Join.
class HouseholdMember {
  const HouseholdMember({
    required this.userId,
    required this.displayName,
    required this.role,
  });

  // `profiles` ist null, wenn das Profil (noch) nicht sichtbar ist.
  factory HouseholdMember.fromJson(Map<String, Object?> json) =>
      HouseholdMember(
        userId: json['user_id'] as String,
        displayName: switch (json['profiles']) {
          {'display_name': final String name} => name,
          _ => '',
        },
        role: MembershipStatus.values.byName(json['role'] as String),
      );

  final String userId;
  final String displayName;
  final MembershipStatus role;
}
