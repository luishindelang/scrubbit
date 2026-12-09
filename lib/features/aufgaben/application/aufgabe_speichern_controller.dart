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

  Future<bool> speichern(Aufgabe aufgabe) => _ausfuehren(() {
    final repository = ref.read(aufgabenRepositoryProvider);
    return aufgabe.id == null
        ? repository.anlegen(aufgabe)
        : repository.aendern(aufgabe);
  });

  Future<bool> loeschen(String id) =>
      _ausfuehren(() => ref.read(aufgabenRepositoryProvider).loeschen(id));

  Future<bool> _ausfuehren(Future<void> Function() aktion) async {
    state = const AsyncLoading();
    final ergebnis = await AsyncValue.guard(aktion);
    // Das Formular kann schon zu sein, bevor der Server geantwortet hat.
    if (ref.mounted) {
      state = ergebnis;
      if (!ergebnis.hasError) ref.invalidate(aufgabenProvider);
    }
    return !ergebnis.hasError;
  }
}
