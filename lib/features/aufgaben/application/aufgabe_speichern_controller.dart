import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/aufgaben/aufgaben_repository.dart';

final aufgabeSpeichernProvider =
    NotifierProvider.autoDispose<AufgabeSpeichernController, AsyncValue<void>>(
      AufgabeSpeichernController.new,
    );

class AufgabeSpeichernController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> speichern(Aufgabe aufgabe) async {
    state = const AsyncLoading();
    final ergebnis = await AsyncValue.guard(
      () => ref.read(aufgabenRepositoryProvider).anlegen(aufgabe),
    );
    // Das Formular kann schon zu sein, bevor der Server geantwortet hat.
    if (ref.mounted) {
      state = ergebnis;
      if (!ergebnis.hasError) ref.invalidate(aufgabenProvider);
    }
    return !ergebnis.hasError;
  }
}
