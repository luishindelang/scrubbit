import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/auth/current_user_provider.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/push/push_provider.dart';
import 'package:scrubbit/core/push/push_quelle.dart';
import 'package:scrubbit/core/push/push_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import '../household/fake_household_repository.dart';
import 'fake_push_quelle.dart';
import 'fake_push_repository.dart';

const _url = 'https://ntfy.example/up1';

final _nutzer = User(
  id: 'u1',
  appMetadata: {},
  userMetadata: {},
  aud: '',
  createdAt: '',
);

Future<void> _warten() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final geoeffnet = <String>[];
  setUp(geoeffnet.clear);

  Future<ProviderContainer> start(
    FakePushQuelle? quelle,
    FakePushRepository repo, {
    User? nutzer,
    bool haushalt = true,
  }) async {
    final c = ProviderContainer.test(
      overrides: [
        pushQuelleProvider.overrideWithValue(quelle),
        pushRepositoryProvider.overrideWithValue(repo),
        currentUserProvider.overrideWithValue(nutzer),
        currentHouseholdProvider.overrideWithValue(
          haushalt ? const AsyncData(anna) : const AsyncData(null),
        ),
        pushZielOeffnenProvider.overrideWithValue(geoeffnet.add),
      ],
    );
    c.listen(pushProvider, (_, _) {});
    await _warten();
    return c;
  }

  test('registrieren wird aufgerufen, wenn alles bereit ist', () async {
    final quelle = FakePushQuelle();
    await start(quelle, FakePushRepository(), nutzer: _nutzer);
    expect(quelle.registrierenAufrufe, 1);
  });

  test('Endpoint-Ereignis speichert Haushalt-id und URL', () async {
    final quelle = FakePushQuelle();
    final repo = FakePushRepository();
    await start(quelle, repo, nutzer: _nutzer);
    quelle.endpointController.add(_url);
    await _warten();
    expect(repo.gespeichert, [('a', _url)]);
  });

  test('Endpoint-Ereignis setzt State.token auf die URL', () async {
    final quelle = FakePushQuelle();
    final c = await start(quelle, FakePushRepository(), nutzer: _nutzer);
    quelle.endpointController.add(_url);
    await _warten();
    expect(c.read(pushProvider).token, _url);
  });

  test('verweigerte Berechtigung fragt den Verteiler nicht', () async {
    final quelle = FakePushQuelle(berechtigt: false);
    await start(quelle, FakePushRepository(), nutzer: _nutzer);
    expect(quelle.verteilerAufrufe, 0);
  });

  test('verweigerte Berechtigung registriert und speichert nichts', () async {
    final quelle = FakePushQuelle(berechtigt: false);
    final repo = FakePushRepository();
    final c = await start(quelle, repo, nutzer: _nutzer);
    quelle.endpointController.add(_url);
    await _warten();
    expect(quelle.registrierenAufrufe, 0);
    expect(repo.gespeichert, isEmpty);
    expect(c.read(pushProvider).token, isNull);
  });

  test('fehlender Verteiler setzt verteilerFehlt', () async {
    final c = await start(
      FakePushQuelle(verteiler: false),
      FakePushRepository(),
      nutzer: _nutzer,
    );
    expect(c.read(pushProvider).verteilerFehlt, isTrue);
  });

  test('fehlender Verteiler registriert und speichert nichts', () async {
    final quelle = FakePushQuelle(verteiler: false);
    final repo = FakePushRepository();
    await start(quelle, repo, nutzer: _nutzer);
    quelle.endpointController.add(_url);
    await _warten();
    expect(quelle.registrierenAufrufe, 0);
    expect(repo.gespeichert, isEmpty);
  });

  test('bereiter Verteiler lässt verteilerFehlt auf false', () async {
    final c = await start(
      FakePushQuelle(),
      FakePushRepository(),
      nutzer: _nutzer,
    );
    expect(c.read(pushProvider).verteilerFehlt, isFalse);
  });

  test('ohne Quelle wird nichts gespeichert, State leer', () async {
    final repo = FakePushRepository();
    final c = await start(null, repo, nutzer: _nutzer);
    expect(repo.gespeichert, isEmpty);
    expect(c.read(pushProvider).token, isNull);
    expect(c.read(pushProvider).verteilerFehlt, isFalse);
  });

  test('ohne Login wird die Berechtigung nie gefragt', () async {
    final quelle = FakePushQuelle();
    final repo = FakePushRepository();
    await start(quelle, repo);
    expect(quelle.berechtigungAufrufe, 0);
    expect(repo.gespeichert, isEmpty);
  });

  test('ohne Haushalt wird nichts registriert oder gespeichert', () async {
    final quelle = FakePushQuelle();
    final repo = FakePushRepository();
    final c = await start(quelle, repo, nutzer: _nutzer, haushalt: false);
    quelle.endpointController.add(_url);
    await _warten();
    expect(quelle.registrierenAufrufe, 0);
    expect(repo.gespeichert, isEmpty);
    expect(c.read(pushProvider).token, isNull);
  });

  test(
    'zweiter Endpoint wird neu gespeichert und aktualisiert State',
    () async {
      final quelle = FakePushQuelle();
      final repo = FakePushRepository();
      final c = await start(quelle, repo, nutzer: _nutzer);
      quelle.endpointController.add(_url);
      await _warten();
      quelle.endpointController.add('https://ntfy.example/up2');
      await _warten();
      expect(repo.gespeichert.last, ('a', 'https://ntfy.example/up2'));
      expect(c.read(pushProvider).token, 'https://ntfy.example/up2');
    },
  );

  test('abmelden löscht den Token per Repository', () async {
    final quelle = FakePushQuelle();
    final repo = FakePushRepository();
    final c = await start(quelle, repo, nutzer: _nutzer);
    quelle.endpointController.add(_url);
    await _warten();
    await c.read(pushProvider.notifier).abmelden();
    expect(repo.geloescht, [_url]);
  });

  test('abmelden ruft quelle.abmelden auf', () async {
    final quelle = FakePushQuelle();
    final c = await start(quelle, FakePushRepository(), nutzer: _nutzer);
    await c.read(pushProvider.notifier).abmelden();
    expect(quelle.abmeldenAufrufe, 1);
  });

  test('abmelden setzt State zurück', () async {
    final quelle = FakePushQuelle();
    final c = await start(quelle, FakePushRepository(), nutzer: _nutzer);
    quelle.endpointController.add(_url);
    await _warten();
    await c.read(pushProvider.notifier).abmelden();
    expect(c.read(pushProvider).token, isNull);
    expect(c.read(pushProvider).verteilerFehlt, isFalse);
  });

  test('abmelden ohne Token ruft kein Löschen auf', () async {
    final quelle = FakePushQuelle();
    final repo = FakePushRepository();
    final c = await start(quelle, repo, nutzer: _nutzer);
    await c.read(pushProvider.notifier).abmelden();
    expect(repo.geloescht, isEmpty);
  });

  test('geoeffnet mit aufgabe_id öffnet das Ziel', () async {
    final quelle = FakePushQuelle();
    await start(quelle, FakePushRepository(), nutzer: _nutzer);
    quelle.geoeffnetController.add({'aufgabe_id': 'x1'});
    await _warten();
    expect(geoeffnet, ['/kalender?aufgabe=x1']);
  });

  test('geoeffnet ohne aufgabe_id öffnet nichts', () async {
    final quelle = FakePushQuelle();
    await start(quelle, FakePushRepository(), nutzer: _nutzer);
    quelle.geoeffnetController.add({'anderes': 'x'});
    await _warten();
    expect(geoeffnet, isEmpty);
  });

  test('startNachricht mit aufgabe_id öffnet das Ziel', () async {
    await start(
      FakePushQuelle(start: {'aufgabe_id': 'x2'}),
      FakePushRepository(),
      nutzer: _nutzer,
    );
    expect(geoeffnet, ['/kalender?aufgabe=x2']);
  });

  test('Fehler beim Speichern stürzt nicht ab, State.token null', () async {
    final quelle = FakePushQuelle();
    final c = await start(
      quelle,
      FakePushRepository(speicherFehler: true),
      nutzer: _nutzer,
    );
    quelle.endpointController.add(_url);
    await _warten();
    expect(c.read(pushProvider).token, isNull);
  });
}
