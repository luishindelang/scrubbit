import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'neuigkeit.dart';

/// Zugriff auf `scrubbit.news`.
class NeuigkeitenRepository {
  NeuigkeitenRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _table => _client.schema('scrubbit').from('news');

  // shortcut: lädt alle Neuigkeiten ohne Limit; bei großem Bestand auf die letzten Wochen begrenzen.
  Future<List<Neuigkeit>> alle(String householdId) => guard(() async {
    final rows = await _table
        .select('id, art, aufgabe_id, text, am, gelesen, tasks(titel, emoji)')
        .eq('household_id', householdId)
        .order('am', ascending: false);
    return neuigkeitenAusJson(rows);
  });

  Future<void> anlegen(
    String householdId, {
    required NeuigkeitArt art,
    String? aufgabeId,
    required String text,
    List<String>? empfaenger,
  }) => guard(() async {
    await _table.insert({
      'household_id': householdId,
      'art': art.db,
      'aufgabe_id': aufgabeId,
      'text': text,
      'empfaenger': empfaenger,
    });
  });

  Future<void> gelesen(String id) => guard(() async {
    await _table.update({'gelesen': true}).eq('id', id);
  });

  Future<void> alleGelesen(String householdId) => guard(() async {
    await _table
        .update({'gelesen': true})
        .eq('household_id', householdId)
        .eq('gelesen', false);
  });
}

final neuigkeitenRepositoryProvider = Provider<NeuigkeitenRepository>((ref) {
  return NeuigkeitenRepository(ref.watch(supabaseProvider));
});
