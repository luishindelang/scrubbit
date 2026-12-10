import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/erledigungen/erledigung.dart';
import '../../../core/erledigungen/erledigungen_provider.dart';
import '../../../core/erledigungen/erledigungen_repository.dart';
import '../../../core/household/household_providers.dart';
import '../../../core/neuigkeiten/neuigkeit.dart';
import '../../../core/neuigkeiten/neuigkeiten_provider.dart';
import '../../../core/punkte/punkte_provider.dart';

final aufgabeAbhakenControllerProvider =
    NotifierProvider.autoDispose<AufgabeAbhakenController, AsyncValue<void>>(
      AufgabeAbhakenController.new,
    );

class AufgabeAbhakenController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> abhaken({
    required Aufgabe aufgabe,
    required List<String> wer,
    required int punkte,
    required DateTime erledigtAm,
    String? notiz,
    DateTimeRange? geplant,
    List<NeuigkeitEntwurf> neuigkeiten = const [],
  }) async {
    state = const AsyncLoading();
    final ergebnis = await AsyncValue.guard(
      () => ref
          .read(erledigungenRepositoryProvider)
          .abhaken(
            Erledigung(
              householdId: ref.read(currentHouseholdProvider).requireValue!.id,
              aufgabeId: aufgabe.id!,
              wer: wer,
              erledigtAm: erledigtAm,
              punkte: punkte,
              notiz: notiz,
              geplant: geplant,
            ),
          ),
    );
    if (!ergebnis.hasError && neuigkeiten.isNotEmpty && ref.mounted) {
      await ref
          .read(neuigkeitenProvider.notifier)
          .melden(aufgabe.id!, neuigkeiten);
    }
    // Die Ansicht kann schon zu sein, bevor der Server geantwortet hat.
    if (ref.mounted) {
      state = ergebnis;
      if (!ergebnis.hasError) {
        ref
          ..invalidate(aufgabenProvider)
          ..invalidate(punktestandProvider)
          ..invalidate(erledigungenProvider);
      }
    }
    return !ergebnis.hasError;
  }
}
