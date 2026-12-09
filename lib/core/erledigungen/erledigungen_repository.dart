import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';
import 'erledigung.dart';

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
}

final erledigungenRepositoryProvider = Provider<ErledigungenRepository>((ref) {
  return ErledigungenRepository(ref.watch(supabaseProvider));
});
