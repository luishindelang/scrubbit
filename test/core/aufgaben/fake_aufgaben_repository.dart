import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeAufgabenRepository implements AufgabenRepository {
  FakeAufgabenRepository({this.error});

  /// Wird beim Anlegen geworfen.
  final AppException? error;

  final angelegt = <Aufgabe>[];

  @override
  Future<void> anlegen(Aufgabe aufgabe) async {
    if (error case final e?) throw e;
    angelegt.add(aufgabe);
  }

  @override
  Future<Map<String, int>> kategorienZaehlen(String householdId) async => {};
}
