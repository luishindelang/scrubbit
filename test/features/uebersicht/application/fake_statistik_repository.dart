import 'package:scrubbit/features/uebersicht/data/statistik_repository.dart';
import 'package:scrubbit/features/uebersicht/domain/statistik.dart';

class FakeStatistikRepository implements StatistikRepository {
  FakeStatistikRepository({this.daten, this.error});

  final StatistikRohdaten? daten;
  final Object? error;
  final geladen = <String>[];

  @override
  Future<StatistikRohdaten> laden(String householdId) async {
    geladen.add(householdId);
    if (error case final e?) throw e;
    return daten!;
  }
}
