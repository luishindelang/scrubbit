import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/aufgaben/aufgaben_repository.dart';
import '../../../core/neuigkeiten/neuigkeit.dart';
import '../../../core/neuigkeiten/neuigkeiten_provider.dart';

final aufgabeSpeichernProvider =
    NotifierProvider.autoDispose<AufgabeSpeichernController, AsyncValue<void>>(
      AufgabeSpeichernController.new,
    );

class AufgabeSpeichernController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// [neuigkeiten] landen nach dem Ändern in der Glocke; beim Anlegen gibt es keine.
  Future<bool> speichern(
    Aufgabe aufgabe, {
    List<NeuigkeitEntwurf> neuigkeiten = const [],
  }) => _ausfuehren(() async {
    final repository = ref.read(aufgabenRepositoryProvider);
    final id = aufgabe.id;
    if (id == null) return repository.anlegen(aufgabe);
    await repository.aendern(aufgabe);
    if (neuigkeiten.isEmpty || !ref.mounted) return;
    await ref.read(neuigkeitenProvider.notifier).melden(id, neuigkeiten);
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
