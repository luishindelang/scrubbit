import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';
import '../domain/member.dart';

/// [userIds] in Beitritts-Reihenfolge; Mitglieder ohne Stil-Zeile stehen hinten.
List<Member> buildMembers({
  required List<String> userIds,
  required Map<String, String> names,
  required List<Map<String, dynamic>> styleRows,
}) {
  final styles = {for (final row in styleRows) row['user_id'] as String: row};
  final styled = userIds.where(styles.containsKey).toList()
    ..sort(
      (a, b) => (styles[a]!['reihenfolge'] as int).compareTo(
        styles[b]!['reihenfolge'] as int,
      ),
    );
  return [
    for (final id in [
      ...styled,
      ...userIds.where((id) => !styles.containsKey(id)),
    ])
      Member(
        userId: id,
        name: names[id] ?? '',
        farbe:
            styles[id]?['farbe'] as String? ??
            memberColors[userIds.indexOf(id) % memberColors.length],
        icon: styles[id]?['icon'] as String?,
      ),
  ];
}

/// Mitglieder aus den Portal-Tabellen, ihre Darstellung aus `scrubbit.members`.
class MembersRepository {
  MembersRepository(this._client);

  final SupabaseClient _client;

  Future<List<Member>> list(String householdId) => guard(() async {
    final memberships = await _client
        .from('household_members')
        .select('user_id')
        .eq('household_id', householdId)
        .order('joined_at', ascending: true);
    final userIds = [for (final row in memberships) row['user_id'] as String];
    final profiles = await _client
        .from('profiles')
        .select('id, display_name')
        .inFilter('id', userIds);
    final styleRows = await _client
        .schema('scrubbit')
        .from('members')
        .select('user_id, farbe, icon, reihenfolge')
        .eq('household_id', householdId);
    return buildMembers(
      userIds: userIds,
      names: {
        for (final row in profiles)
          row['id'] as String: row['display_name'] as String? ?? '',
      },
      styleRows: styleRows,
    );
  });

  Future<void> save(String householdId, List<Member> members) =>
      guard(() async {
        await _client.schema('scrubbit').from('members').upsert([
          for (final (index, member) in members.indexed)
            {
              'household_id': householdId,
              'user_id': member.userId,
              'farbe': member.farbe,
              'icon': member.icon,
              'reihenfolge': index,
            },
        ], onConflict: 'household_id,user_id');
      });
}

final membersRepositoryProvider = Provider<MembersRepository>((ref) {
  return MembersRepository(ref.watch(supabaseProvider));
});
