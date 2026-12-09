import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/household/household_providers.dart';
import '../data/statistik_repository.dart';
import '../domain/statistik.dart';

final statistikProvider =
    AsyncNotifierProvider.autoDispose<StatistikNotifier, StatistikRohdaten>(
      StatistikNotifier.new,
      retry: (_, _) => null,
    );

class StatistikNotifier extends AsyncNotifier<StatistikRohdaten> {
  @override
  Future<StatistikRohdaten> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<StatistikRohdaten>().future;
    final id = household.value?.id;
    if (id == null) {
      return const StatistikRohdaten(
        erledigungen: [],
        missed: [],
        strafen: [],
        verschiebungen: [],
      );
    }
    return ref.watch(statistikRepositoryProvider).laden(id);
  }
}
