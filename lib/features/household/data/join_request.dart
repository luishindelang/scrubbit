/// Eine offene Beitrittsanfrage aus `household_requests`.
class JoinRequest {
  const JoinRequest({
    required this.id,
    required this.householdId,
    required this.userId,
  });

  factory JoinRequest.fromJson(Map<String, Object?> json) => JoinRequest(
    id: json['id'] as String,
    householdId: json['household_id'] as String,
    userId: json['user_id'] as String,
  );

  final String id;
  final String householdId;
  final String userId;

  // Das Profil Anfragender ist per RLS unsichtbar; die Kurz-ID ist alles,
  // was der Owner zur Unterscheidung sieht.
  String get shortUserId => userId.substring(0, 8);
}
