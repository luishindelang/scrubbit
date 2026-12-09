import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'punkte_verlauf.dart';

/// Zugriff auf die View `scrubbit.punktestand` und die Buchungen dahinter.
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

  /// Alle Punkte-Änderungen des Haushalts für die Grafik.
  // shortcut: drei Selects ohne Limit, rechnet der Client; bei großen Haushalten
  // RPC scrubbit.punkte_verlauf(household, von) -> (user_id, am, delta) per supabase-Auftrag (Issue #36).
  Future<List<Buchung>> buchungen(String householdId) => guard(() async {
    final db = _client.schema('scrubbit');
    final (erledigungen, einloesungen, strafen) = await (
      db
          .from('completions')
          .select('wer, punkte, erledigt_am')
          .eq('household_id', householdId),
      db
          .from('redemptions')
          .select('user_id, kosten, am')
          .eq('household_id', householdId),
      db
          .from('penalties')
          .select('user_id, punkte, am')
          .eq('household_id', householdId),
    ).wait;
    return buchungenAus(
      erledigungen: erledigungen,
      einloesungen: einloesungen,
      strafen: strafen,
    );
  });
}

final punkteRepositoryProvider = Provider<PunkteRepository>((ref) {
  return PunkteRepository(ref.watch(supabaseProvider));
});
