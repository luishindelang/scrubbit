import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/core/punkte/punkte_verlauf.dart';

class FakePunkteRepository implements PunkteRepository {
  FakePunkteRepository({
    this.punkte = const {},
    this.verlauf = const [],
    this.error,
  });

  /// user_id -> Punkte; fehlende Personen stehen nicht drin.
  final Map<String, int> punkte;
  final List<Buchung> verlauf;
  final AppException? error;

  final abgefragt = <String>[];

  @override
  Future<Map<String, int>> stand(String householdId) async {
    abgefragt.add(householdId);
    if (error case final e?) throw e;
    return {...punkte};
  }

  @override
  Future<List<Buchung>> buchungen(String householdId) async {
    abgefragt.add(householdId);
    if (error case final e?) throw e;
    return [...verlauf];
  }
}
