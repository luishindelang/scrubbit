import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeAufgabenRepository implements AufgabenRepository {
  FakeAufgabenRepository({
    this.error,
    this.aufgaben = const [],
    this.listError,
  });

  /// Wird beim Anlegen geworfen.
  final AppException? error;

  /// Alle Aufgaben aller Haushalte; `liste` filtert nach Haushalt.
  final List<Aufgabe> aufgaben;

  /// Wird bei `liste` geworfen.
  final AppException? listError;

  final angelegt = <Aufgabe>[];

  /// Haushalts-ids der `liste`-Aufrufe.
  final listed = <String>[];

  @override
  Future<void> anlegen(Aufgabe aufgabe) async {
    if (error case final e?) throw e;
    angelegt.add(aufgabe);
  }

  @override
  Future<List<Aufgabe>> liste(String householdId) async {
    listed.add(householdId);
    if (listError case final e?) throw e;
    return [
      for (final a in aufgaben)
        if (a.householdId == householdId && !a.geloescht) a,
    ];
  }

  @override
  Future<Map<String, int>> kategorienZaehlen(String householdId) async => {};
}
