import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import 'erledigungen_repository.dart';
import 'verlauf.dart';

const _schritt = 30;

final verlaufProvider =
    AsyncNotifierProvider.autoDispose<VerlaufNotifier, List<VerlaufEintrag>>(
      VerlaufNotifier.new,
      retry: (_, _) => null,
    );

class VerlaufNotifier extends AsyncNotifier<List<VerlaufEintrag>> {
  var _limit = _schritt;

  /// Das Limit war voll, also gibt es vielleicht noch mehr.
  bool get hatMehr => _voll;
  var _voll = false;

  @override
  Future<List<VerlaufEintrag>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<VerlaufEintrag>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    final limit = _limit;
    final liste = await ref
        .watch(erledigungenRepositoryProvider)
        .verlauf(id, limit);
    _voll = liste.length >= limit;
    return liste;
  }

  Future<void> mehrLaden() async {
    _limit += _schritt;
    // Die alte Liste bleibt sichtbar, bis die neue da ist.
    ref.invalidateSelf();
    await future;
  }
}
