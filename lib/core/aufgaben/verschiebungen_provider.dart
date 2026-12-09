import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import 'verschiebung.dart';
import 'verschiebungen_repository.dart';

final verschiebungenProvider =
    AsyncNotifierProvider.autoDispose<
      VerschiebungenNotifier,
      List<Verschiebung>
    >(VerschiebungenNotifier.new, retry: (_, _) => null);

class VerschiebungenNotifier extends AsyncNotifier<List<Verschiebung>> {
  @override
  Future<List<Verschiebung>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Verschiebung>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(verschiebungenRepositoryProvider).liste(id);
  }
}
