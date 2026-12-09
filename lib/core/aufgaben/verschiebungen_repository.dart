import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'verschiebung.dart';

/// Zugriff auf `scrubbit.postponements`.
class VerschiebungenRepository {
  VerschiebungenRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _table =>
      _client.schema('scrubbit').from('postponements');

  Future<void> verschieben(Verschiebung verschiebung) => guard(() async {
    try {
      await _table.upsert(
        verschiebung.toJson(),
        onConflict: 'household_id,aufgabe_id,von',
      );
    } catch (e) {
      throw uebersetze(e);
    }
  });

  Future<List<Verschiebung>> liste(String householdId) => guard(() async {
    final rows = await _table.select().eq('household_id', householdId);
    return rows.map(Verschiebung.fromJson).toList();
  });

  static AppException uebersetze(Object error) => switch (error) {
    PostgrestException(code: '23505') => const ValidationException(
      'Dieser Termin ist schon verschoben.',
    ),
    PostgrestException(code: '23514') => const ValidationException(
      'Bitte einen anderen Tag wählen.',
    ),
    _ => mapException(error),
  };
}

final verschiebungenRepositoryProvider = Provider<VerschiebungenRepository>((
  ref,
) {
  return VerschiebungenRepository(ref.watch(supabaseProvider));
});
