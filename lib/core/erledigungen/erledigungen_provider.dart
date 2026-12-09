import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import 'erledigung.dart';
import 'erledigungen_repository.dart';

final erledigungenProvider =
    AsyncNotifierProvider.autoDispose<ErledigungenNotifier, List<Erledigung>>(
      ErledigungenNotifier.new,
      retry: (_, _) => null,
    );

class ErledigungenNotifier extends AsyncNotifier<List<Erledigung>> {
  @override
  Future<List<Erledigung>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Erledigung>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(erledigungenRepositoryProvider).liste(id);
  }
}
