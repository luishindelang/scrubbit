import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import '../network/network.dart';
import '../nutzer/member.dart';
import '../punkte/punkte_provider.dart';
import '../punkte/punkte_repository.dart';
import 'gutschein.dart';
import 'gutscheine_repository.dart';

final gutscheineProvider =
    AsyncNotifierProvider.autoDispose<GutscheineNotifier, List<Gutschein>>(
      GutscheineNotifier.new,
      retry: (_, _) => null,
    );

class GutscheineNotifier extends AsyncNotifier<List<Gutschein>> {
  @override
  Future<List<Gutschein>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Gutschein>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(gutscheineRepositoryProvider).alle(id);
  }

  Future<void> anlegen({
    required String emoji,
    required String titel,
    required int kosten,
    required String farbe,
  }) {
    final householdId = ref.read(currentHouseholdProvider).requireValue!.id;
    return _write(
      (repo) => repo.anlegen(
        householdId,
        emoji: emoji,
        titel: titel,
        kosten: kosten,
        farbe: farbe,
      ),
    );
  }

  Future<void> aendern(Gutschein gutschein) =>
      _write((repo) => repo.aendern(gutschein));

  Future<void> loeschen(String id) => _write((repo) => repo.loeschen(id));

  Future<void> _write(
    Future<void> Function(GutscheineRepository) action,
  ) async {
    await action(ref.read(gutscheineRepositoryProvider));
    // Das Sheet kann schon zu sein, bevor der Server geantwortet hat.
    if (!ref.mounted) return;
    // Der Verlauf zeigt Titel und Emoji der Gutscheine mit an.
    ref
      ..invalidate(einloesungenProvider)
      ..invalidateSelf();
  }
}

/// Alle Einlösungen des Haushalts, neueste zuerst.
final einloesungenProvider =
    AsyncNotifierProvider.autoDispose<EinloesungenNotifier, List<Einloesung>>(
      EinloesungenNotifier.new,
      retry: (_, _) => null,
    );

class EinloesungenNotifier extends AsyncNotifier<List<Einloesung>> {
  @override
  Future<List<Einloesung>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Einloesung>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(gutscheineRepositoryProvider).einloesungen(id);
  }

  /// Wirft `ValidationException('zu_wenig_punkte')`, wenn [person] zu wenig hat.
  Future<void> einloesen(Gutschein gutschein, Member person) async {
    final householdId = ref.read(currentHouseholdProvider).requireValue!.id;
    // shortcut: nur die App prüft das Guthaben (die DB nicht); bei Bedarf RPC per supabase-Auftrag.
    final stand = await ref.read(punkteRepositoryProvider).stand(householdId);
    if ((stand[person.userId] ?? 0) < gutschein.kosten) {
      throw const ValidationException('zu_wenig_punkte');
    }
    await ref
        .read(gutscheineRepositoryProvider)
        .einloesen(householdId, gutschein, person.userId);
    if (!ref.mounted) return;
    ref
      ..invalidate(punktestandProvider)
      ..invalidate(buchungenProvider)
      ..invalidateSelf();
  }
}
