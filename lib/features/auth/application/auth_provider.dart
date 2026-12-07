import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';

export '../../../core/auth/current_user_provider.dart';

/// Login-Aktionen. Fehler kommen als [AppException].
class AuthRepository {
  const AuthRepository(this._client);

  final SupabaseClient _client;

  Future<void> signInWithPassword(String email, String password) => guard(
    () => _client.auth.signInWithPassword(email: email, password: password),
  );

  Future<void> signOut() => guard(() => _client.auth.signOut());
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseProvider));
});
