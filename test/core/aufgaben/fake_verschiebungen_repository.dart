import 'package:scrubbit/core/aufgaben/verschiebung.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeVerschiebungenRepository implements VerschiebungenRepository {
  FakeVerschiebungenRepository({this.error, this.vorhanden = const []});

  /// Wird bei `verschieben` geworfen.
  final AppException? error;

  /// Alle Verschiebungen aller Haushalte; `liste` filtert nach Haushalt.
  final List<Verschiebung> vorhanden;

  final verschoben = <Verschiebung>[];

  /// Haushalts-ids der `liste`-Aufrufe.
  final listed = <String>[];

  @override
  Future<void> verschieben(Verschiebung verschiebung) async {
    if (error case final e?) throw e;
    verschoben.add(verschiebung);
  }

  @override
  Future<List<Verschiebung>> liste(String householdId) async {
    listed.add(householdId);
    return [
      for (final v in vorhanden)
        if (v.householdId == householdId) v,
    ];
  }
}
