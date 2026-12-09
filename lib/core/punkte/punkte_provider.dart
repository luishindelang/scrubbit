import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import 'punkte_repository.dart';
import 'punkte_verlauf.dart';

final punktestandProvider =
    AsyncNotifierProvider.autoDispose<PunktestandNotifier, Map<String, int>>(
      PunktestandNotifier.new,
      retry: (_, _) => null,
    );

class PunktestandNotifier extends AsyncNotifier<Map<String, int>> {
  @override
  Future<Map<String, int>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<Map<String, int>>().future;
    final id = household.value?.id;
    if (id == null) return const {};
    return ref.watch(punkteRepositoryProvider).stand(id);
  }
}

/// Alle Buchungen des Haushalts, Grundlage der Punkte-Grafik.
final buchungenProvider =
    AsyncNotifierProvider.autoDispose<BuchungenNotifier, List<Buchung>>(
      BuchungenNotifier.new,
      retry: (_, _) => null,
    );

class BuchungenNotifier extends AsyncNotifier<List<Buchung>> {
  @override
  Future<List<Buchung>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Buchung>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(punkteRepositoryProvider).buchungen(id);
  }
}
