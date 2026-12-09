import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';
import '../domain/statistik.dart';

/// Liest die Zeilen für die Eltern-Statistik.
class StatistikRepository {
  StatistikRepository(this._client);

  final SupabaseClient _client;

  // shortcut: lädt alles ohne Limit, bei sehr großem Verlauf serverseitig zählen
  Future<StatistikRohdaten> laden(String householdId) => guard(() async {
    final schema = _client.schema('scrubbit');
    Future<List<Map<String, dynamic>>> lies(String tabelle, String spalten) =>
        schema.from(tabelle).select(spalten).eq('household_id', householdId);
    final erledigungen = await schema
        .from('completions')
        .select('aufgabe_id, wer, erledigt_am, geplant')
        .eq('household_id', householdId)
        .not('aufgabe_id', 'is', null);
    return StatistikRohdaten(
      erledigungen: erledigungen,
      missed: await lies(
        'missed',
        'id, aufgabe_id, tag, faellig, art, wichtig, punkte',
      ),
      strafen: await lies(
        'penalties',
        'user_id, punkte, am, missed_id, aufgabe_id',
      ),
      verschiebungen: await lies(
        'postponements',
        'aufgabe_id, von, auf, created_at',
      ),
    );
  });
}

final statistikRepositoryProvider = Provider<StatistikRepository>((ref) {
  return StatistikRepository(ref.watch(supabaseProvider));
});
