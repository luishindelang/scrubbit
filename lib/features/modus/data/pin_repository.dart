import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';

/// Die Eltern-PIN eines Haushalts; geprüft wird nur auf dem Server.
class PinRepository {
  const PinRepository(this._client);

  final SupabaseClient _client;

  /// `null`, wenn der Haushalt noch keine PIN hat.
  Future<bool?> pruefen(String householdId, String pin) => guard(
    () => _client
        .schema('scrubbit')
        .rpc<bool?>(
          'eltern_pin_pruefen',
          params: {'p_household_id': householdId, 'p_pin': pin},
        ),
  );

  Future<void> setzen(String householdId, String neuePin) => guard(
    () => _client
        .schema('scrubbit')
        .rpc<void>(
          'eltern_pin_setzen',
          params: {'p_household_id': householdId, 'p_neue_pin': neuePin},
        ),
  );
}

final pinRepositoryProvider = Provider<PinRepository>((ref) {
  return PinRepository(ref.watch(supabaseProvider));
});
