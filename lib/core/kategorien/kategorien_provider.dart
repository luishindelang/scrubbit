import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../household/household_providers.dart';
import 'kategorie.dart';
import 'kategorien_repository.dart';

final kategorienProvider =
    AsyncNotifierProvider.autoDispose<KategorienNotifier, List<Kategorie>>(
      KategorienNotifier.new,
      retry: (_, _) => null,
    );

class KategorienNotifier extends AsyncNotifier<List<Kategorie>> {
  @override
  Future<List<Kategorie>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Kategorie>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    final list = await ref.watch(kategorienRepositoryProvider).list(id);
    return list
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<void> anlegen(String emoji, String name) {
    final householdId = ref.read(currentHouseholdProvider).requireValue!.id;
    return _write((repo) => repo.anlegen(householdId, emoji, name));
  }

  Future<void> aendern(Kategorie kategorie) =>
      _write((repo) => repo.aendern(kategorie));

  Future<void> loeschen(String id, {required bool auchErledigte}) =>
      _write((repo) => repo.loeschen(id, auchErledigte: auchErledigte));

  Future<void> _write(
    Future<void> Function(KategorienRepository) action,
  ) async {
    await action(ref.read(kategorienRepositoryProvider));
    // Der Dialog kann schon zu sein, bevor der Server geantwortet hat.
    if (ref.mounted) ref.invalidateSelf();
  }
}
