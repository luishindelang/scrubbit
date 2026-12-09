import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'aufgabe.dart';

/// Zugriff auf `scrubbit.tasks`.
class AufgabenRepository {
  AufgabenRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _table => _client.schema('scrubbit').from('tasks');

  Future<void> anlegen(Aufgabe aufgabe) => guard(() async {
    await _table.insert(aufgabe.toJson());
  });

  Future<void> aendern(Aufgabe aufgabe) => guard(() async {
    final id = aufgabe.id;
    assert(id != null, 'aendern braucht eine id');
    await _table.update(aufgabe.toJson()).eq('id', id!);
  });

  /// Weich: Verlauf und Punkte behalten ihre Verknüpfung zur Aufgabe.
  Future<void> loeschen(String id) => guard(() async {
    await _table.update({'geloescht': true}).eq('id', id);
  });

  /// Anzahl nicht gelöschter Aufgaben je Kategorie-id.
  // shortcut: der Server liefert höchstens 1000 Zeilen, bei größeren
  // Haushalten per RPC zählen.
  Future<Map<String, int>> kategorienZaehlen(String householdId) =>
      guard(() async {
        final rows = await _table
            .select('kategorie_id')
            .eq('household_id', householdId)
            .eq('geloescht', false)
            .not('kategorie_id', 'is', null);
        final anzahl = <String, int>{};
        for (final row in rows) {
          final id = row['kategorie_id'] as String;
          anzahl[id] = (anzahl[id] ?? 0) + 1;
        }
        return anzahl;
      });
}

final aufgabenRepositoryProvider = Provider<AufgabenRepository>((ref) {
  return AufgabenRepository(ref.watch(supabaseProvider));
});
