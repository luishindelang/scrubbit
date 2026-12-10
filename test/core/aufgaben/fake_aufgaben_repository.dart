import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeAufgabenRepository implements AufgabenRepository {
  FakeAufgabenRepository({
    this.error,
    this.vorlagenListe = const [],
    this.aufgaben = const [],
    this.listError,
  });

  /// Wird beim Anlegen, Ändern und Löschen geworfen.
  final AppException? error;

  /// Antwort von [vorlagen], egal welche Suche.
  final List<Aufgabe> vorlagenListe;

  /// Alle Aufgaben aller Haushalte; `liste` filtert nach Haushalt.
  final List<Aufgabe> aufgaben;

  /// Wird bei `liste` geworfen.
  final AppException? listError;

  final angelegt = <Aufgabe>[];
  final vorlagenAufrufe = <(String, String)>[];

  @override
  Future<List<Aufgabe>> vorlagen(String householdId, String suche) async {
    vorlagenAufrufe.add((householdId, suche));
    return vorlagenListe;
  }

  final geaendert = <Aufgabe>[];
  final geloescht = <String>[];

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
  Future<void> aendern(Aufgabe aufgabe) async {
    if (error case final e?) throw e;
    geaendert.add(aufgabe);
  }

  @override
  Future<void> loeschen(String id) async {
    if (error case final e?) throw e;
    geloescht.add(id);
  }

  @override
  Future<Aufgabe?> nachId(String id) async {
    if (error case final e?) throw e;
    for (final a in aufgaben) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Future<Map<String, int>> kategorienZaehlen(String householdId) async => {};
}
