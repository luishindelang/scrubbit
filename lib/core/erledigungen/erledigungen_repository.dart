import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'erledigung.dart';
import 'verlauf.dart';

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

  // Nur diese Felder: geplant und aufgabe_id bleiben, wie sie sind.
  Future<void> verlaufAendern(
    String id, {
    required List<String> wer,
    required DateTime erledigtAm,
    required int punkte,
    String? notiz,
  }) => guard(() async {
    await _client
        .schema('scrubbit')
        .from('completions')
        .update({
          'wer': wer,
          'erledigt_am': erledigtAm.toUtc().toIso8601String(),
          'punkte': punkte,
          'notiz': notiz,
        })
        .eq('id', id);
  });

  Future<void> verlaufLoeschen(String id) => guard(() async {
    await _client.schema('scrubbit').from('completions').delete().eq('id', id);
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

  // shortcut: Filter/Suche nur auf geladenen Einträgen (Mehr laden bleibt auch bei Filter), wachsendes limit statt Cursor; bei sehr großem Verlauf serverseitig
  Future<List<VerlaufEintrag>> verlauf(String householdId, int limit) =>
      guard(() async {
        const aufgabe =
            '*, tasks(titel,emoji,wichtig,kategorie_id,geloescht,punkte)';
        final schema = _client.schema('scrubbit');
        final erledigt = await schema
            .from('completions')
            .select(aufgabe)
            .eq('household_id', householdId)
            .order('erledigt_am', ascending: false)
            .limit(limit);
        final abzuege = await schema
            .from('penalties')
            .select(aufgabe)
            .eq('household_id', householdId)
            .order('am', ascending: false)
            .limit(limit);
        return [
          ...erledigt.map(VerlaufEintrag.vonErledigung),
          ...abzuege.map(VerlaufEintrag.vonAbzug),
        ]..sort((a, b) => b.zeit.compareTo(a.zeit));
      }).then((l) => l.take(limit).toList());
}

final erledigungenRepositoryProvider = Provider<ErledigungenRepository>((ref) {
  return ErledigungenRepository(ref.watch(supabaseProvider));
});
