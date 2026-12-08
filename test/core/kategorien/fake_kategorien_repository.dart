import 'package:scrubbit/core/kategorien/kategorie.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/network/network.dart';

const kueche = Kategorie(id: 'k1', name: 'Küche', emoji: '🍳');
const bad = Kategorie(id: 'k2', name: 'Bad', emoji: '🛁');

class FakeKategorienRepository implements KategorienRepository {
  FakeKategorienRepository({
    List<Kategorie> kategorien = const [kueche, bad],
    this.writeError,
  }) : kategorien = [...kategorien];

  final List<Kategorie> kategorien;

  /// Wird bei jedem Schreibzugriff geworfen.
  final AppException? writeError;

  final listed = <String>[];
  final angelegt = <(String, String, String)>[];
  final geaendert = <Kategorie>[];
  final geloescht = <(String, bool)>[];

  void _check() {
    if (writeError case final e?) throw e;
  }

  @override
  Future<List<Kategorie>> list(String householdId) async {
    listed.add(householdId);
    return [...kategorien];
  }

  @override
  Future<Kategorie> anlegen(
    String householdId,
    String emoji,
    String name,
  ) async {
    _check();
    angelegt.add((householdId, emoji, name));
    final neu = Kategorie(id: 'neu', name: name, emoji: emoji);
    kategorien.add(neu);
    return neu;
  }

  @override
  Future<void> aendern(Kategorie kategorie) async {
    _check();
    geaendert.add(kategorie);
    kategorien[kategorien.indexWhere((k) => k.id == kategorie.id)] = kategorie;
  }

  @override
  Future<void> loeschen(String id, {required bool auchErledigte}) async {
    _check();
    geloescht.add((id, auchErledigte));
    kategorien.removeWhere((k) => k.id == id);
  }
}
