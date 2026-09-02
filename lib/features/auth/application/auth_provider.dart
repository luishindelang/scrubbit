import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/network.dart';

/// Login-Status als Stream. Feuert bei Login, Logout, Token-Refresh.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseProvider).auth.onAuthStateChange;
});

/// Der eingeloggte Nutzer oder null.
final currentUserProvider = Provider<User?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(supabaseProvider).auth.currentUser;
});

/// True, wenn jemand eingeloggt ist. Für Router-Redirects und UI.
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

/// Login-Aktionen. Fehler kommen als [AppException].
class AuthRepository {
  const AuthRepository(this._client);

  final SupabaseClient _client;

  Future<void> signInWithPassword(String email, String password) => guard(
    () => _client.auth.signInWithPassword(email: email, password: password),
  );

  Future<void> signUp(String email, String password) =>
      guard(() => _client.auth.signUp(email: email, password: password));

  Future<void> signOut() => guard(() => _client.auth.signOut());
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseProvider));
});
