import 'package:scrubbit/core/einstellungen/einstellungen.dart';
import 'package:scrubbit/core/einstellungen/einstellungen_repository.dart';

class FakeEinstellungenRepository implements EinstellungenRepository {
  FakeEinstellungenRepository({
    this.start = const Einstellungen(),
    this.saveError,
  });

  /// Antwort von `laden`.
  final Einstellungen start;

  /// Wird bei `speichern` geworfen.
  final Object? saveError;

  final geladen = <String>[];
  final gespeichert = <(String, Einstellungen)>[];

  @override
  Future<Einstellungen> laden(String householdId) async {
    geladen.add(householdId);
    return start;
  }

  @override
  Future<void> speichern(String householdId, Einstellungen e) async {
    if (saveError case final err?) throw err;
    gespeichert.add((householdId, e));
  }
}
