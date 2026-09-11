enum HouseholdJoinMode { open, request }

enum MembershipStatus { none, pending, member, owner }

/// Eine Zeile aus der RPC `list_households()`.
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.joinMode,
    required this.memberCount,
    required this.myStatus,
  });

  // `my_status` ist null, wenn der Nutzer nichts mit dem Haushalt zu tun hat.
  factory Household.fromJson(Map<String, Object?> json) => Household(
    id: json['id'] as String,
    name: json['name'] as String,
    joinMode: HouseholdJoinMode.values.byName(json['join_mode'] as String),
    memberCount: json['member_count'] as int,
    myStatus: switch (json['my_status']) {
      final String s => MembershipStatus.values.byName(s),
      _ => MembershipStatus.none,
    },
  );

  final String id;
  final String name;
  final HouseholdJoinMode joinMode;
  final int memberCount;
  final MembershipStatus myStatus;

  bool get isMine =>
      myStatus == MembershipStatus.member || myStatus == MembershipStatus.owner;
}
