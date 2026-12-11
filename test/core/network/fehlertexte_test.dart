import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

void main() {
  final de = lookupAppLocalizations(const Locale('de'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('mapException: Netzfehler (#65)', () {
    test('Verbindungsfehler und Timeout werden NetworkException', () {
      for (final error in <Object>[
        http.ClientException('Failed to fetch'),
        TimeoutException('x'),
        AuthRetryableFetchException(message: 'x'),
      ]) {
        expect(mapException(error), isA<NetworkException>(), reason: '$error');
      }
    });

    test('NetworkException hat einen verständlichen Text', () {
      final e = mapException(const SocketException('x'));
      expect(e.text(de), contains('Verbindung'));
      expect(e.text(en), contains('connection'));
    });
  });

  group('mapException: Server-, Auth- und Storage-Fehler (#63)', () {
    test('Auth: 401, 403, 404, 409, 5xx', () {
      expect(
        mapException(const AuthApiException('x', statusCode: '401')),
        isA<AuthenticationException>(),
      );
      expect(
        mapException(const AuthApiException('x', statusCode: '403')),
        isA<PermissionException>(),
      );
      expect(
        mapException(const AuthApiException('x', statusCode: '404')),
        isA<NotFoundException>(),
      );
      expect(
        mapException(const AuthApiException('x', statusCode: '409')),
        isA<ConflictException>(),
      );
      expect(
        mapException(const AuthApiException('x', statusCode: '503')),
        isA<ServerException>(),
      );
    });

    test('Postgrest: HTTP-Codes und 23505', () {
      for (final (code, typ) in <(String, Type)>[
        ('401', AuthenticationException),
        ('PGRST301', AuthenticationException),
        ('403', PermissionException),
        ('404', NotFoundException),
        ('409', ConflictException),
        ('23505', ConflictException),
        ('500', ServerException),
        ('PGRST000', ServerException),
      ]) {
        final e = mapException(PostgrestException(message: 'raw', code: code));
        expect(e.runtimeType, typ, reason: code);
      }
    });

    test('Storage: 401, 403, 404, 409, Rest', () {
      for (final (code, typ) in <(String, Type)>[
        ('401', AuthenticationException),
        ('403', PermissionException),
        ('404', NotFoundException),
        ('409', ConflictException),
        ('500', ServerException),
      ]) {
        final e = mapException(StorageException('raw', statusCode: code));
        expect(e.runtimeType, typ, reason: code);
      }
    });

    test('rohe englische Texte kommen nicht beim Nutzer an', () {
      for (final error in <Object>[
        const AuthApiException('Invalid login credentials', statusCode: '400'),
        const PostgrestException(message: 'JWT expired', code: '500'),
        const StorageException('Bucket not found', statusCode: '500'),
      ]) {
        final e = mapException(error);
        expect(e.text(de), isNot(contains('Invalid')));
        expect(e.text(de), isNot(contains('JWT')));
        expect(e.text(de), isNot(contains('Bucket')));
      }
    });

    test('jede Art hat einen Text in de und en', () {
      for (final e in <AppException>[
        const NetworkException(),
        const AuthenticationException(),
        const PermissionException(),
        const NotFoundException(),
        const ConflictException(),
        const ServerException(),
        const RateLimitException(),
        const UnknownException(),
      ]) {
        expect(e.text(de), isNotEmpty);
        expect(e.text(en), isNot(e.text(de)), reason: '${e.runtimeType}');
      }
    });

    test('ValidationException zeigt ihre eigene Meldung', () {
      expect(const ValidationException('eigen').text(de), 'eigen');
    });

    test('Einlöse-Schlüssel werden in de und en übersetzt (#115)', () {
      for (final k in [
        'zu_wenig_punkte',
        'kein_mitglied',
        'gutschein_geloescht',
      ]) {
        final e = ValidationException(k);
        expect(e.text(de), isNot(k));
        expect(e.text(en), isNot(k));
        expect(e.text(en), isNot(e.text(de)));
      }
    });
  });
}
