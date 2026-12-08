import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';

/// Eltern-PIN ändern, bestätigt durch einen Code an die Mail des Kontos.
class PinAendernRepository {
  const PinAendernRepository(this._client);

  final SupabaseClient _client;

  String get email => _client.auth.currentUser!.email!;

  Future<void> sendeCode() => guard(
    () => _client.auth.signInWithOtp(email: email, shouldCreateUser: false),
  );

  /// `false`, wenn der Code falsch oder abgelaufen ist.
  Future<bool> pruefeCode(String code) => guard(() async {
    try {
      await _client.auth.verifyOTP(
        type: OtpType.email,
        email: email,
        token: code,
      );
      return true;
    } on AuthApiException catch (e) {
      if (e.code == 'otp_expired') return false;
      rethrow;
    }
  });

  Future<void> aendern(String householdId, String altePin, String neuePin) =>
      guard(
        () => _client
            .schema('scrubbit')
            .rpc<void>(
              'eltern_pin_setzen',
              params: {
                'p_household_id': householdId,
                'p_neue_pin': neuePin,
                'p_alte_pin': altePin,
              },
            ),
      );
}

final pinAendernRepositoryProvider = Provider<PinAendernRepository>((ref) {
  return PinAendernRepository(ref.watch(supabaseProvider));
});
