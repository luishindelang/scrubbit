import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Hält die Anfragen fest und antwortet mit [status]; kein Netzwerk.
class _Http extends http.BaseClient {
  _Http(this.status);

  final int status;
  final anfragen = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    anfragen.add(request as http.Request);
    final body = status < 300
        ? ''
        : jsonEncode({'code': '42501', 'message': 'nein'});
    return http.StreamedResponse(
      Stream.value(utf8.encode(body)),
      status,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

void main() {
  final erledigung = Erledigung(
    householdId: 'a',
    aufgabeId: 't1',
    wer: const ['u1'],
    erledigtAm: DateTime.utc(2025, 7, 23, 8),
    punkte: 2,
  );

  ErledigungenRepository repo(_Http client) => ErledigungenRepository(
    SupabaseClient('http://localhost', 'key', httpClient: client),
  );

  test('abhaken schickt ein insert an scrubbit.completions', () async {
    final client = _Http(201);

    await repo(client).abhaken(erledigung);

    final anfrage = client.anfragen.single;
    expect(anfrage.method, 'POST');
    expect(anfrage.url.path, endsWith('/completions'));
    expect(anfrage.headers['Content-Profile'], 'scrubbit');
    expect(jsonDecode(anfrage.body), erledigung.toJson());
  });

  test('abhaken mit Serverfehler wirft eine AppException', () async {
    final client = _Http(403);

    expect(repo(client).abhaken(erledigung), throwsA(isA<AppException>()));
  });
}
