import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/erledigungen/verlauf.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeErledigungenRepository implements ErledigungenRepository {
  FakeErledigungenRepository({
    this.error,
    this.vorhanden = const [],
    this.verlaufEintraege = const [],
  });

  /// Wird bei `abhaken`, `liste` und `verlauf` geworfen.
  final AppException? error;

  /// Was `verlauf` liefert (die ersten `limit`).
  final List<VerlaufEintrag> verlaufEintraege;

  /// Limits der `verlauf`-Aufrufe.
  final verlaufLimits = <int>[];

  @override
  Future<List<VerlaufEintrag>> verlauf(String householdId, int limit) async {
    verlaufLimits.add(limit);
    if (error case final e?) throw e;
    return verlaufEintraege.take(limit).toList();
  }

  /// Was `liste` liefert (veränderbar, um ein Abhaken nachzustellen).
  final List<Erledigung> vorhanden;

  final abgehakt = <Erledigung>[];

  /// Haushalts-ids der `liste`-Aufrufe.
  final listed = <String>[];

  /// Aufrufe von `verlaufAendern`.
  final geaendert =
      <
        ({
          String id,
          List<String> wer,
          DateTime erledigtAm,
          int punkte,
          String? notiz,
        })
      >[];

  /// ids der `verlaufLoeschen`-Aufrufe.
  final geloescht = <String>[];

  @override
  Future<void> verlaufAendern(
    String id, {
    required List<String> wer,
    required DateTime erledigtAm,
    required int punkte,
    String? notiz,
  }) async {
    if (error case final e?) throw e;
    geaendert.add((
      id: id,
      wer: wer,
      erledigtAm: erledigtAm,
      punkte: punkte,
      notiz: notiz,
    ));
  }

  @override
  Future<void> verlaufLoeschen(String id) async {
    if (error case final e?) throw e;
    geloescht.add(id);
  }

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
