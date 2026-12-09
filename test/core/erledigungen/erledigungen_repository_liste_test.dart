import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Antwortet mit [status] und [zeilen]; kein Netzwerk.
class _Http extends http.BaseClient {
  _Http(this.status, [this.zeilen = const []]);

  final int status;
  final List<Map<String, dynamic>> zeilen;
  final anfragen = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    anfragen.add(request as http.Request);
    final body = status < 300
        ? jsonEncode(zeilen)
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
  ErledigungenRepository repo(_Http client) => ErledigungenRepository(
    SupabaseClient('http://localhost', 'key', httpClient: client),
  );

  test('liste liefert die Erledigungen des Haushalts', () async {
    final client = _Http(200, [
      {
        'household_id': 'a',
        'aufgabe_id': 't1',
        'wer': ['u1'],
        'erledigt_am': '2025-07-23T08:30:00+00:00',
        'punkte': 2,
        'notiz': null,
        'geplant': null,
      },
    ]);

    final liste = await repo(client).liste('a');

    expect(liste.single.aufgabeId, 't1');
    expect(liste.single.punkte, 2);
    final anfrage = client.anfragen.single;
    expect(anfrage.method, 'GET');
    expect(anfrage.url.path, endsWith('/completions'));
    expect(anfrage.headers['Accept-Profile'], 'scrubbit');
    expect(anfrage.url.queryParameters['household_id'], 'eq.a');
    expect(anfrage.url.queryParameters['erledigt_am'], startsWith('gte.'));
    // aufgabe_id ist nullable (hart gelöschte Aufgabe, ON DELETE SET NULL).
    expect(anfrage.url.queryParameters['aufgabe_id'], 'not.is.null');
  });

  test('liste mit Serverfehler wirft eine AppException', () async {
    expect(repo(_Http(403)).liste('a'), throwsA(isA<AppException>()));
  });
}
