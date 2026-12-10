import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/network.dart';

/// Zugriff auf `scrubbit.push_tokens`; `token` ist die UnifiedPush-Endpoint-URL.
class PushRepository {
  PushRepository(this._client);

  final SupabaseClient _client;

  Future<void> tokenSpeichern(String householdId, String token) =>
      guard(() async {
        await _client
            .schema('scrubbit')
            .rpc(
              'push_token_speichern',
              params: {'p_household': householdId, 'p_token': token},
            );
      });

  Future<void> tokenLoeschen(String token) => guard(() async {
    await _client
        .schema('scrubbit')
        .from('push_tokens')
        .delete()
        .eq('token', token);
  });
}

final pushRepositoryProvider = Provider<PushRepository>(
  (ref) => PushRepository(ref.watch(supabaseProvider)),
);
