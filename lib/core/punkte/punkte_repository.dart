import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';

/// Zugriff auf die View `scrubbit.punktestand`.
class PunkteRepository {
  PunkteRepository(this._client);

  final SupabaseClient _client;

  /// user_id -> Punkte; wer noch keine hat, fehlt.
  Future<Map<String, int>> stand(String householdId) => guard(() async {
    final rows = await _client
        .schema('scrubbit')
        .from('punktestand')
        .select('user_id, punkte')
        .eq('household_id', householdId);
    return {for (final r in rows) r['user_id'] as String: r['punkte'] as int};
  });
}

final punkteRepositoryProvider = Provider<PunkteRepository>((ref) {
  return PunkteRepository(ref.watch(supabaseProvider));
});
