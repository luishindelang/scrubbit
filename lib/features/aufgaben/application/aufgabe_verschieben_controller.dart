import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/verschiebung.dart';
import '../../../core/aufgaben/verschiebungen_provider.dart';
import '../../../core/aufgaben/verschiebungen_repository.dart';
import '../../../core/household/household_providers.dart';
import '../../../core/neuigkeiten/neuigkeit.dart';
import '../../../core/neuigkeiten/neuigkeiten_provider.dart';

final aufgabeVerschiebenControllerProvider =
    NotifierProvider.autoDispose<
      AufgabeVerschiebenController,
      AsyncValue<void>
    >(AufgabeVerschiebenController.new);

class AufgabeVerschiebenController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> verschieben({
    required Aufgabe aufgabe,
    required DateTime von,
    required DateTime auf,
    NeuigkeitEntwurf? neuigkeit,
  }) async {
    state = const AsyncLoading();
    final ergebnis = await AsyncValue.guard(
      () => ref
          .read(verschiebungenRepositoryProvider)
          .verschieben(
            Verschiebung(
              householdId: ref.read(currentHouseholdProvider).requireValue!.id,
              aufgabeId: aufgabe.id!,
              von: von,
              auf: auf,
            ),
          ),
    );
    // Die Fläche kann schon zu sein, bevor der Server geantwortet hat.
    if (ref.mounted) {
      state = ergebnis;
      if (!ergebnis.hasError) ref.invalidate(verschiebungenProvider);
    }
    if (!ergebnis.hasError && neuigkeit != null && ref.mounted) {
      await ref.read(neuigkeitenProvider.notifier).melden(aufgabe.id!, [
        neuigkeit,
      ]);
    }
    return !ergebnis.hasError;
  }
}
