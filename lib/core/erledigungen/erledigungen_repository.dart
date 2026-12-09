import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'erledigung.dart';

/// Zugriff auf `scrubbit.completions`.
class ErledigungenRepository {
  ErledigungenRepository(this._client);

  final SupabaseClient _client;

  Future<void> abhaken(Erledigung erledigung) => guard(() async {
    await _client
        .schema('scrubbit')
        .from('completions')
        .insert(erledigung.toJson());
  });

  // shortcut: nur die letzten 90 Tage, älter erledigte einmalige Termine mit Zieltag in der Zukunft tauchen wieder auf; bei Bedarf nach geplant filtern
  Future<List<Erledigung>> liste(String householdId) => guard(() async {
    final seit = DateTime.now().subtract(const Duration(days: 90));
    final rows = await _client
        .schema('scrubbit')
        .from('completions')
        .select()
        .eq('household_id', householdId)
        // Hart gelöschte Aufgabe: aufgabe_id wird NULL (ON DELETE SET NULL).
        .not('aufgabe_id', 'is', null)
        .gte('erledigt_am', seit.toUtc().toIso8601String());
    return rows.map(Erledigung.fromJson).toList();
  });
}

final erledigungenRepositoryProvider = Provider<ErledigungenRepository>((ref) {
  return ErledigungenRepository(ref.watch(supabaseProvider));
});
