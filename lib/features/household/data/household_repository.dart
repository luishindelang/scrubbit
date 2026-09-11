import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';
import 'household.dart';
import 'household_member.dart';
import 'join_request.dart';

/// Haushalte lesen, anlegen, beitreten, verlassen und als Owner verwalten.
/// Fehler kommen als [AppException].
class HouseholdRepository {
  const HouseholdRepository(this._client);

  final SupabaseClient _client;

  Future<List<Household>> list() => guard(() async {
    final rows = await _client.rpc('list_households') as List<dynamic>;
    return [
      for (final row in rows) Household.fromJson(row as Map<String, Object?>),
    ];
  });

  Future<void> create(String name, HouseholdJoinMode joinMode) => guard(
    () => _client.from('households').insert({
      'name': name,
      'join_mode': joinMode.name,
    }),
  );

  Future<void> join(String householdId) =>
      guard(() => _client.rpc('join_household', params: {'hid': householdId}));

  Future<void> request(String householdId) => guard(
    () => _client.rpc('request_household', params: {'hid': householdId}),
  );

  // Nur die eigene Zeile; die Policy erlaubt nichts anderes.
  Future<void> leave(String householdId) => guard(
    () => _client.from('household_members').delete().match({
      'household_id': householdId,
      'user_id': _client.auth.currentUser!.id,
    }),
  );

  Future<String> joinByCode(String code) => guard(
    () async =>
        await _client.rpc('join_by_code', params: {'code': code}) as String,
  );

  Future<String?> myCode(String householdId) => guard(
    () async =>
        await _client.rpc('my_household_code', params: {'hid': householdId})
            as String?,
  );

  Future<String> regenerateCode(String householdId) => guard(
    () async =>
        await _client.rpc(
              'regenerate_household_code',
              params: {'hid': householdId},
            )
            as String,
  );

  // Zwei Abfragen statt Join: household_members und profiles zeigen beide
  // nur auf auth.users, PostgREST kennt keine Verbindung zwischen ihnen.
  Future<List<HouseholdMember>> members(String householdId) => guard(() async {
    final rows = await _client
        .from('household_members')
        .select('user_id, role')
        .eq('household_id', householdId);
    final ids = [for (final row in rows) row['user_id'] as String];
    final profiles = ids.isEmpty
        ? const <Map<String, dynamic>>[]
        : await _client
              .from('profiles')
              .select('id, display_name')
              .inFilter('id', ids);
    final names = {
      for (final p in profiles) p['id'] as String: p['display_name'] as String,
    };
    return [
      for (final row in rows)
        HouseholdMember.fromJson({
          ...row,
          'display_name': names[row['user_id']],
        }),
    ];
  });

  Future<void> removeMember(String householdId, String userId) => guard(
    () => _client.from('household_members').delete().match({
      'household_id': householdId,
      'user_id': userId,
    }),
  );

  Future<List<JoinRequest>> pendingRequests(String householdId) =>
      guard(() async {
        final rows = await _client
            .from('household_requests')
            .select('id, household_id, user_id')
            .eq('household_id', householdId)
            .eq('status', 'pending');
        return [for (final row in rows) JoinRequest.fromJson(row)];
      });

  Future<void> approve(String requestId) => guard(
    () => _client.rpc('approve_request', params: {'request_id': requestId}),
  );

  Future<void> reject(String requestId) => guard(
    () => _client.rpc('reject_request', params: {'request_id': requestId}),
  );

  Future<void> withdrawRequest(String householdId) => guard(
    () => _client.from('household_requests').delete().match({
      'household_id': householdId,
      'user_id': _client.auth.currentUser!.id,
    }),
  );
}
