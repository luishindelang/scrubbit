import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import 'aufgabe.dart';
import 'aufgaben_repository.dart';

final aufgabenProvider =
    AsyncNotifierProvider.autoDispose<AufgabenNotifier, List<Aufgabe>>(
      AufgabenNotifier.new,
      retry: (_, _) => null,
    );

class AufgabenNotifier extends AsyncNotifier<List<Aufgabe>> {
  @override
  Future<List<Aufgabe>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Aufgabe>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(aufgabenRepositoryProvider).liste(id);
  }
}
