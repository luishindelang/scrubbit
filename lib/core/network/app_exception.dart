import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/generated/app_localizations.dart';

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

/// Gibt es schon, oder wurde gleichzeitig geändert (409, Unique-Verstoß).
class ConflictException extends AppException {
  const ConflictException([
    super.message = 'Gibt es schon oder wurde gerade geändert.',
  ]);
}

/// Zu viele Anfragen, z. B. zwei Code-Mails innerhalb von 60 Sekunden.
class RateLimitException extends AppException {
  const RateLimitException([
    super.message = 'Zu viele Anfragen. Bitte kurz warten.',
  ]);
}

/// Text für den Nutzer in der gewählten Sprache. `message` ist nur Rückfall
/// und Log-Text: rohe Server-Meldungen sind englisch.
extension AppExceptionText on AppException {
  String text(AppLocalizations l10n) => switch (this) {
    NetworkException() => l10n.fehlerNetz,
    AuthenticationException() => l10n.fehlerAnmeldung,
    PermissionException() => l10n.fehlerKeineBerechtigung,
    NotFoundException() => l10n.fehlerNichtGefunden,
    ConflictException() => l10n.fehlerKonflikt,
    ServerException() => l10n.fehlerServer,
    RateLimitException() => l10n.fehlerZuVieleAnfragen,
    UnknownException() => l10n.fehlerUnbekannt,
    ValidationException(message: 'zu_wenig_punkte') => l10n.gutscheinZuWenig,
    ValidationException(message: 'kein_mitglied') =>
      l10n.fehlerGutscheinKeinMitglied,
    ValidationException(message: 'gutschein_geloescht') =>
      l10n.fehlerGutscheinGeloescht,
    ValidationException(:final message) => message,
  };
}

/// HTTP-Status (Auth, Storage) oder Postgrest-Code auf eine Art abbilden.
AppException _nachCode(String? code, AppException rest) => switch (code) {
  '401' || 'PGRST301' => const AuthenticationException(),
  '403' || '42501' => const PermissionException(),
  '404' || 'PGRST116' => const NotFoundException(),
  '409' || '23505' => const ConflictException(),
  _ when code != null && code.startsWith('5') => const ServerException(),
  _ => rest,
};

/// Übersetzt beliebige Fehler in eine [AppException].
AppException mapException(Object error) {
  return switch (error) {
    AppException e => e,
    SocketException() ||
    HttpException() ||
    http.ClientException() ||
    TimeoutException() ||
    AuthRetryableFetchException() => const NetworkException(),
    AuthException(statusCode: '429') ||
    AuthException(
      code: 'over_email_send_rate_limit',
    ) => const RateLimitException(),
    AuthException e => _nachCode(
      e.statusCode,
      AuthenticationException(e.message),
    ),
    PostgrestException(code: 'P0001', :final message) => ValidationException(
      message,
    ),
    PostgrestException e => _nachCode(e.code, ServerException(e.message)),
    StorageException e => _nachCode(e.statusCode, ServerException(e.message)),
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
