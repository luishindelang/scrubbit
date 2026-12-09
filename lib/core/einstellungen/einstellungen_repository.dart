import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'einstellungen.dart';

/// `scrubbit.settings`: eine Zeile je Haushalt.
class EinstellungenRepository {
  EinstellungenRepository(this._client);

  final SupabaseClient _client;

  Future<Einstellungen> laden(String householdId) => guard(() async {
    final row = await _client
        .schema('scrubbit')
        .from('settings')
        .select('strafpunkte, verpasste_wichtig')
        .eq('household_id', householdId)
        .maybeSingle();
    return row == null ? const Einstellungen() : Einstellungen.fromJson(row);
  });

  Future<void> speichern(String householdId, Einstellungen e) =>
      guard(() async {
        await _client.schema('scrubbit').from('settings').upsert({
          'household_id': householdId,
          'strafpunkte': e.strafpunkte,
          'verpasste_wichtig': e.verpassteWichtig,
        }, onConflict: 'household_id');
      });
}

final einstellungenRepositoryProvider = Provider<EinstellungenRepository>((
  ref,
) {
  return EinstellungenRepository(ref.watch(supabaseProvider));
});
