import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'gutschein.dart';

/// Zugriff auf `scrubbit.vouchers` und `scrubbit.redemptions`.
class GutscheineRepository {
  GutscheineRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder _table(String name) =>
      _client.schema('scrubbit').from(name);

  Future<List<Gutschein>> alle(String householdId) => guard(() async {
    final rows = await _table('vouchers')
        .select('id, emoji, titel, kosten, farbe')
        .eq('household_id', householdId)
        .eq('geloescht', false)
        .order('kosten')
        .order('created_at');
    return rows.map(Gutschein.fromJson).toList();
  });

  Future<void> anlegen(
    String householdId, {
    required String emoji,
    required String titel,
    required int kosten,
    required String farbe,
  }) => guard(() async {
    await _table('vouchers').insert({
      'household_id': householdId,
      'emoji': emoji,
      'titel': titel,
      'kosten': kosten,
      'farbe': farbe,
    });
  });

  Future<void> aendern(Gutschein gutschein) => guard(() async {
    await _table('vouchers')
        .update({
          'emoji': gutschein.emoji,
          'titel': gutschein.titel,
          'kosten': gutschein.kosten,
          'farbe': gutschein.farbe,
        })
        .eq('id', gutschein.id);
  });

  // Weich, damit der Einlöse-Verlauf Titel und Emoji behält.
  Future<void> loeschen(String id) => guard(() async {
    await _table('vouchers').update({'geloescht': true}).eq('id', id);
  });

  // shortcut: lädt alle Einlösungen ohne Limit; bei großem Verlauf nach Datum begrenzen.
  Future<List<Einloesung>> einloesungen(String householdId) => guard(() async {
    final rows = await _table('redemptions')
        .select('id, user_id, gutschein_id, am, kosten, vouchers(titel, emoji)')
        .eq('household_id', householdId)
        .order('am', ascending: false);
    return rows.map(Einloesung.fromJson).toList();
  });

  Future<void> einloesen(
    String householdId,
    Gutschein gutschein,
    String userId,
  ) => guard(() async {
    await _table('redemptions').insert({
      'household_id': householdId,
      'user_id': userId,
      'gutschein_id': gutschein.id,
      'kosten': gutschein.kosten,
    });
  });
}

final gutscheineRepositoryProvider = Provider<GutscheineRepository>((ref) {
  return GutscheineRepository(ref.watch(supabaseProvider));
});
