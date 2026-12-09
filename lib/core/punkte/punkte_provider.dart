import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import 'punkte_repository.dart';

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
