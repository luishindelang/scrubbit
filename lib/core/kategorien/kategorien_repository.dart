import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'kategorie.dart';

/// Zugriff auf `scrubbit.categories`.
class KategorienRepository {
  KategorienRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _table =>
      _client.schema('scrubbit').from('categories');

  Future<List<Kategorie>> list(String householdId) => guard(() async {
    final rows = await _table
        .select('id, name, emoji')
        .eq('household_id', householdId)
        .eq('geloescht', false);
    return rows.map(Kategorie.fromJson).toList();
  });

  Future<Kategorie> anlegen(String householdId, String emoji, String name) =>
      guard(() async {
        final row = await _table
            .insert({'household_id': householdId, 'emoji': emoji, 'name': name})
            .select()
            .single();
        return Kategorie.fromJson(row);
      });

  Future<void> aendern(Kategorie kategorie) => guard(() async {
    await _table
        .update({'emoji': kategorie.emoji, 'name': kategorie.name})
        .eq('id', kategorie.id);
  });

  Future<void> loeschen(String id, {required bool auchErledigte}) =>
      guard(() async {
        if (auchErledigte) {
          // Der Fremdschlüssel setzt `tasks.kategorie_id` auf null.
          await _table.delete().eq('id', id);
        } else {
          // Nur markieren, damit erledigte Aufgaben ihre Kategorie behalten.
          await _table.update({'geloescht': true}).eq('id', id);
        }
      });
}

final kategorienRepositoryProvider = Provider<KategorienRepository>((ref) {
  return KategorienRepository(ref.watch(supabaseProvider));
});
