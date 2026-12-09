import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeAufgabenRepository implements AufgabenRepository {
  FakeAufgabenRepository({this.error, this.vorlagenListe = const []});

  /// Wird beim Anlegen, Ändern und Löschen geworfen.
  final AppException? error;

  /// Antwort von [vorlagen], egal welche Suche.
  final List<Aufgabe> vorlagenListe;

  final angelegt = <Aufgabe>[];
  final vorlagenAufrufe = <(String, String)>[];

  @override
  Future<List<Aufgabe>> vorlagen(String householdId, String suche) async {
    vorlagenAufrufe.add((householdId, suche));
    return vorlagenListe;
  }

  final geaendert = <Aufgabe>[];
  final geloescht = <String>[];

  @override
  Future<void> anlegen(Aufgabe aufgabe) async {
    if (error case final e?) throw e;
    angelegt.add(aufgabe);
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
  Future<Map<String, int>> kategorienZaehlen(String householdId) async => {};
}
