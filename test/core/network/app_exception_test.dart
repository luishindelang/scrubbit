import 'dart:io';

import 'package:scrubbit/core/network/network.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

void main() {
  group('mapException', () {
    test('SocketException wird NetworkException', () {
      expect(mapException(const SocketException('x')), isA<NetworkException>());
    });

    test('Supabase AuthException wird AuthenticationException mit Text', () {
      final e = mapException(const AuthApiException('Falsches Passwort'));
      expect(e, isA<AuthenticationException>());
      expect(e.message, 'Falsches Passwort');
    });

    test('Mail-Rate-Limit von Auth wird RateLimitException', () {
      for (final error in const [
        AuthApiException('wait', statusCode: '429'),
        AuthApiException('wait', code: 'over_email_send_rate_limit'),
      ]) {
        expect(mapException(error), isA<RateLimitException>());
      }
    });

    test('Postgrest PGRST116 wird NotFound', () {
      final e = mapException(
        const PostgrestException(message: 'no rows', code: 'PGRST116'),
      );
      expect(e, isA<NotFoundException>());
    });

    test('Postgrest 42501 wird Permission', () {
      final e = mapException(
        const PostgrestException(message: 'rls', code: '42501'),
      );
      expect(e, isA<PermissionException>());
    });

    test(
      'PostgrestException P0001 wird ValidationException mit Code als message',
      () {
        final e = mapException(
          const PostgrestException(message: 'invalid_code', code: 'P0001'),
        );
        expect(e, isA<ValidationException>());
        expect(e.message, 'invalid_code');
      },
    );

    test('Sonstiges wird Unknown', () {
      expect(mapException(StateError('x')), isA<UnknownException>());
    });

    test('AppException bleibt wie sie ist', () {
      const e = NotFoundException('eigen');
      expect(mapException(e), same(e));
    });
  });

  test('guard wirft AppException', () async {
    expect(
      () => guard(() async => throw const SocketException('x')),
      throwsA(isA<NetworkException>()),
    );
  });
}
