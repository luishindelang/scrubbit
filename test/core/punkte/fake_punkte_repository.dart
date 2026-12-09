import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';

class FakePunkteRepository implements PunkteRepository {
  FakePunkteRepository({this.punkte = const {}, this.error});

  /// user_id -> Punkte; fehlende Personen stehen nicht drin.
  final Map<String, int> punkte;
  final AppException? error;

  final abgefragt = <String>[];

  @override
  Future<Map<String, int>> stand(String householdId) async {
    abgefragt.add(householdId);
    if (error case final e?) throw e;
    return {...punkte};
  }
}
