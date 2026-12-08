import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Einheitlicher Fehler für die UI. Screens sehen nur diesen Typ,
/// nie die rohen Supabase- oder Socket-Fehler.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Text, der dem Nutzer gezeigt werden kann.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Keine Verbindung zum Server.']);
}

/// Heißt bewusst nicht `AuthException`, das ist schon von Supabase belegt.
class AuthenticationException extends AppException {
  const AuthenticationException([super.message = 'Anmeldung fehlgeschlagen.']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Nicht gefunden.']);
}

class PermissionException extends AppException {
  const PermissionException([super.message = 'Keine Berechtigung.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Serverfehler. Bitte später erneut.']);
}

class UnknownException extends AppException {
  const UnknownException([super.message = 'Unbekannter Fehler.']);
}

/// Bewusstes `raise exception` einer DB-Funktion. [message] ist dann ein
/// Code für die UI (z. B. `invalid_code`), kein Nutzertext.
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Zu viele Anfragen, z. B. zwei Code-Mails innerhalb von 60 Sekunden.
class RateLimitException extends AppException {
  const RateLimitException([
    super.message = 'Zu viele Anfragen. Bitte kurz warten.',
  ]);
}

/// Übersetzt beliebige Fehler in eine [AppException].
AppException mapException(Object error) {
  return switch (error) {
    AppException e => e,
    SocketException() || HttpException() => const NetworkException(),
    AuthException(statusCode: '429') ||
    AuthException(
      code: 'over_email_send_rate_limit',
    ) => const RateLimitException(),
    AuthException e => AuthenticationException(e.message),
    PostgrestException e => switch (e.code) {
      'PGRST116' => const NotFoundException(),
      '42501' => const PermissionException(),
      'P0001' => ValidationException(e.message),
      _ => ServerException(e.message),
    },
    StorageException e => ServerException(e.message),
    _ => const UnknownException(),
  };
}

/// Führt [action] aus und wandelt jeden Fehler in eine [AppException].
/// Repositories wickeln jeden Supabase-Aufruf hiermit ein.
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (e) {
    throw mapException(e);
  }
}
