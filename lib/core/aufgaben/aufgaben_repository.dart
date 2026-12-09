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

  /// Frühere Aufgaben (auch gelöschte) deren Titel die Suche enthält, neueste zuerst.
  Future<List<Aufgabe>> vorlagen(String householdId, String suche) =>
      guard(() async {
        final rows = await _table
            .select()
            .eq('household_id', householdId)
            .ilike('titel', '%${escapeIlike(suche)}%')
            .order('created_at', ascending: false)
            .limit(50);
        return vorlagenDistinct(rows.map(Aufgabe.fromJson).toList());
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

String escapeIlike(String s) =>
    s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

/// Je Titel (ohne Groß-/Kleinschreibung) die erste Aufgabe.
List<Aufgabe> vorlagenDistinct(List<Aufgabe> liste) {
  final gesehen = <String>{};
  return [
    for (final a in liste)
      if (gesehen.add(a.titel.toLowerCase())) a,
  ];
}

final aufgabenRepositoryProvider = Provider<AufgabenRepository>((ref) {
  return AufgabenRepository(ref.watch(supabaseProvider));
});
