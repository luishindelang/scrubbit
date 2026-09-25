import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';

/// Lade- und Fehlerzustand des Login-Formulars.
///
/// `AsyncValue<void>`: `loading` während der Anfrage, `error` mit
/// [AppException] bei Fehlschlag, `data` nach Erfolg.
final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, AsyncValue<void>>(
      LoginController.new,
    );

class LoginController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () =>
          ref.read(authRepositoryProvider).signInWithPassword(email, password),
    );
  }
}
