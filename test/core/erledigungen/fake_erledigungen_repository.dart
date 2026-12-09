import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeErledigungenRepository implements ErledigungenRepository {
  FakeErledigungenRepository({this.error, this.vorhanden = const []});

  /// Wird bei `abhaken` und `liste` geworfen.
  final AppException? error;

  /// Was `liste` liefert (veränderbar, um ein Abhaken nachzustellen).
  final List<Erledigung> vorhanden;

  final abgehakt = <Erledigung>[];

  /// Haushalts-ids der `liste`-Aufrufe.
  final listed = <String>[];

  @override
  Future<void> abhaken(Erledigung erledigung) async {
    if (error case final e?) throw e;
    abgehakt.add(erledigung);
  }

  @override
  Future<List<Erledigung>> liste(String householdId) async {
    listed.add(householdId);
    if (error case final e?) throw e;
    return vorhanden;
  }
}
