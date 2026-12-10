import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_router.dart';
import '../auth/current_user_provider.dart';
import '../household/household_providers.dart';
import 'push_quelle.dart';
import 'push_repository.dart';
import 'push_ziel.dart';

/// [token] ist der gespeicherte Endpoint; [verteilerFehlt]: die ntfy-App fehlt.
class PushStand {
  const PushStand({this.token, this.verteilerFehlt = false});

  final String? token;
  final bool verteilerFehlt;
}

/// Öffnet einen Pfad der App; Tests überschreiben es.
final pushZielOeffnenProvider = Provider<void Function(String)>(
  (ref) => ref.read(routerProvider).go,
);

final pushProvider = NotifierProvider<PushNotifier, PushStand>(
  PushNotifier.new,
);

class PushNotifier extends Notifier<PushStand> {
  @override
  PushStand build() {
    final quelle = ref.watch(pushQuelleProvider);
    if (quelle == null) return const PushStand();
    final nutzer = ref.watch(currentUserProvider.select((u) => u?.id));
    final haushalt = ref.watch(currentHouseholdProvider).value?.id;
    if (nutzer == null || haushalt == null) return const PushStand();

    ref.onDispose(quelle.geoeffnet.listen(_oeffnen).cancel);
    unawaited(_start(quelle, haushalt));
    return const PushStand();
  }

  Future<void> _start(PushQuelle quelle, String haushalt) async {
    try {
      final start = await quelle.startNachricht();
      if (start != null) _oeffnen(start);
      if (!await quelle.berechtigungFragen()) return;
      if (!await quelle.verteilerBereit()) {
        if (ref.mounted) state = const PushStand(verteilerFehlt: true);
        return;
      }
      if (!ref.mounted) return;
      // Erst hören, dann registrieren: der Endpoint kommt als Antwort darauf.
      ref.onDispose(
        quelle.endpoint.listen((url) => _speichern(haushalt, url)).cancel,
      );
      await quelle.registrieren();
    } on Object {
      // Push ist nachrangig: die App läuft auch ohne.
    }
  }

  Future<void> _speichern(String householdId, String url) async {
    try {
      await ref.read(pushRepositoryProvider).tokenSpeichern(householdId, url);
      if (ref.mounted) state = PushStand(token: url);
    } on Object {
      // Nächster Start meldet den Endpoint erneut.
    }
  }

  void _oeffnen(Map<String, dynamic> daten) {
    final ziel = pushZiel(daten);
    if (ziel != null) ref.read(pushZielOeffnenProvider)(ziel);
  }

  /// Vor dem Abmelden aufrufen: danach darf der Nutzer seinen Token nicht mehr löschen.
  Future<void> abmelden() async {
    final token = state.token;
    try {
      if (token != null) {
        await ref.read(pushRepositoryProvider).tokenLoeschen(token);
      }
      await ref.read(pushQuelleProvider)?.abmelden();
    } on Object {
      // Ein toter Token wird beim nächsten Senden serverseitig entfernt.
    }
    if (ref.mounted) state = const PushStand();
  }
}
