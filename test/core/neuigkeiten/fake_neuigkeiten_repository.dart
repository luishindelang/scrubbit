import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_repository.dart';

Neuigkeit neuigkeit(
  String id, {
  NeuigkeitArt art = NeuigkeitArt.geaendert,
  DateTime? am,
  bool gelesen = false,
  String text = 'Aufgabe geändert · von Bea',
  String? titel = 'Fegen',
}) => Neuigkeit(
  id: id,
  art: art,
  text: text,
  am: am ?? DateTime(2025, 7, 23, 10, 12),
  gelesen: gelesen,
  aufgabeId: 't1',
  titel: titel,
  emoji: titel == null ? null : '🧹',
);

class FakeNeuigkeitenRepository implements NeuigkeitenRepository {
  FakeNeuigkeitenRepository({List<Neuigkeit> liste = const [], this.error})
    : liste = [...liste];

  final List<Neuigkeit> liste;

  /// Wird bei `anlegen` geworfen.
  final Object? error;

  final angelegt = <(String, NeuigkeitArt, String?, String)>[];

  /// Parallel zu [angelegt]: der `empfaenger` je Aufruf (null = ganzer Haushalt).
  final empfaenger = <List<String>?>[];
  final gelesenIds = <String>[];
  var alleGelesenAufrufe = 0;

  @override
  Future<List<Neuigkeit>> alle(String householdId) async => [...liste];

  @override
  Future<void> anlegen(
    String householdId, {
    required NeuigkeitArt art,
    String? aufgabeId,
    required String text,
    List<String>? empfaenger,
  }) async {
    if (error case final e?) throw e;
    angelegt.add((householdId, art, aufgabeId, text));
    this.empfaenger.add(empfaenger);
  }

  @override
  Future<void> gelesen(String id) async => gelesenIds.add(id);

  @override
  Future<void> alleGelesen(String householdId) async => alleGelesenAufrufe++;
}
