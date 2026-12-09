import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scrubbit/core/einstellungen/einstellungen.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Hält die Anfragen fest und antwortet mit [zeile] (null = keine Zeile); kein Netzwerk.
class _Http extends http.BaseClient {
  _Http({this.zeile});

  final Map<String, dynamic>? zeile;
  final anfragen = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    anfragen.add(request as http.Request);
    final einzeln =
        request.headers['Accept']?.contains('vnd.pgrst.object') ?? false;
    var status = 200;
    String body;
    if (request.method != 'GET') {
      status = 201;
      body = '';
    } else if (einzeln) {
      if (zeile == null) {
        status = 406;
        body = jsonEncode({
          'code': 'PGRST116',
          'message': 'The result contains 0 rows',
        });
      } else {
        body = jsonEncode(zeile);
      }
    } else {
      body = jsonEncode([?zeile]);
    }
    return http.StreamedResponse(
      Stream.value(utf8.encode(body)),
      status,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

void main() {
  EinstellungenRepository repo(_Http client) => EinstellungenRepository(
    SupabaseClient('http://localhost', 'key', httpClient: client),
  );

  test('laden liest die Zeile aus scrubbit.settings', () async {
    final client = _Http(
      zeile: {
        'household_id': 'a',
        'strafpunkte': false,
        'verpasste_wichtig': true,
      },
    );

    final e = await repo(client).laden('a');

    final anfrage = client.anfragen.single;
    expect(anfrage.url.path, endsWith('/settings'));
    expect(anfrage.headers['Accept-Profile'], 'scrubbit');
    expect(anfrage.url.queryParameters['household_id'], 'eq.a');
    expect(e, const Einstellungen(strafpunkte: false, verpassteWichtig: true));
  });

  test('laden ohne Zeile gibt die Standardwerte', () async {
    final e = await repo(_Http()).laden('a');

    expect(e, const Einstellungen());
  });

  test('speichern schickt ein upsert mit onConflict household_id', () async {
    final client = _Http();

    await repo(client).speichern(
      'a',
      const Einstellungen(strafpunkte: false, verpassteWichtig: true),
    );

    final anfrage = client.anfragen.single;
    expect(anfrage.method, 'POST');
    expect(anfrage.url.path, endsWith('/settings'));
    expect(anfrage.headers['Content-Profile'], 'scrubbit');
    expect(anfrage.headers['Prefer'], contains('resolution=merge-duplicates'));
    expect(anfrage.url.queryParameters['on_conflict'], 'household_id');
    final body = jsonDecode(anfrage.body);
    expect(body is List ? body.single : body, {
      'household_id': 'a',
      'strafpunkte': false,
      'verpasste_wichtig': true,
    });
  });
}
