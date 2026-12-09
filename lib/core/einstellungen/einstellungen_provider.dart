import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import '../network/network.dart';
import 'einstellungen.dart';
import 'einstellungen_repository.dart';

final einstellungenProvider =
    AsyncNotifierProvider.autoDispose<EinstellungenNotifier, Einstellungen>(
      EinstellungenNotifier.new,
      retry: (_, _) => null,
    );

class EinstellungenNotifier extends AsyncNotifier<Einstellungen> {
  @override
  Future<Einstellungen> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<Einstellungen>().future;
    final id = household.value?.id;
    if (id == null) return const Einstellungen();
    return ref.watch(einstellungenRepositoryProvider).laden(id);
  }

  Future<void> setStrafpunkte(bool wert) =>
      _save(state.requireValue.copyWith(strafpunkte: wert));

  Future<void> setVerpassteWichtig(bool wert) =>
      _save(state.requireValue.copyWith(verpassteWichtig: wert));

  Future<void> _save(Einstellungen neu) async {
    final previous = state;
    final householdId = ref.read(currentHouseholdProvider).requireValue!.id;
    state = AsyncData(neu);
    try {
      await ref
          .read(einstellungenRepositoryProvider)
          .speichern(householdId, neu);
    } on AppException {
      if (ref.mounted) state = previous;
      rethrow;
    }
  }
}
