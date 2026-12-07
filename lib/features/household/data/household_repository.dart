import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';
import 'household_model.dart';

/// Die Haushalte, in denen der angemeldete Nutzer Mitglied ist.
class HouseholdRepository {
  const HouseholdRepository(this._client);

  final SupabaseClient _client;

  Future<List<Household>> list() => guard(() async {
    // Join auf die eigene Mitgliedschaft: Die RLS-Policy zeigt sonst auch
    // selbst erstellte, verlassene Haushalte.
    final rows = await _client
        .from('households')
        .select('id, name, household_members!inner(user_id)')
        .eq('household_members.user_id', _client.auth.currentUser!.id)
        .order('name', ascending: true);
    return rows.map(Household.fromJson).toList();
  });
}

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  return HouseholdRepository(ref.watch(supabaseProvider));
});
