import 'household.dart';

/// Eine Zeile aus `household_members` mit dem Namen aus `profiles`.
class HouseholdMember {
  const HouseholdMember({
    required this.userId,
    required this.displayName,
    required this.role,
  });

  // Name flach (`display_name`) oder verschachtelt (`profiles`); fehlt er,
  // ist das Profil für diesen Nutzer nicht sichtbar.
  factory HouseholdMember.fromJson(Map<String, Object?> json) =>
      HouseholdMember(
        userId: json['user_id'] as String,
        displayName: switch (json) {
          {'display_name': final String name} => name,
          {'profiles': {'display_name': final String name}} => name,
          _ => '',
        },
        role: MembershipStatus.values.byName(json['role'] as String),
      );

  final String userId;
  final String displayName;
  final MembershipStatus role;
}
