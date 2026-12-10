import 'package:scrubbit/core/gutscheine/gutschein.dart';
import 'package:scrubbit/core/gutscheine/gutscheine_repository.dart';

const kaffee = Gutschein(
  id: 'g1',
  emoji: '☕',
  titel: 'Kaffee',
  kosten: 15,
  farbe: 'f6e0c9',
);
const zocken = Gutschein(
  id: 'g2',
  emoji: '🎮',
  titel: 'Zocken',
  kosten: 20,
  farbe: 'cfe9f5',
);

class FakeGutscheineRepository implements GutscheineRepository {
  FakeGutscheineRepository({
    List<Gutschein> gutscheine = const [kaffee, zocken],
    List<Einloesung> einloesungen = const [],
  }) : gutscheine = [...gutscheine],
       einloesungenListe = [...einloesungen];

  final List<Gutschein> gutscheine;
  final List<Einloesung> einloesungenListe;

  final angelegt = <(String, String, String, int, String)>[];
  final geaendert = <Gutschein>[];
  final geloescht = <String>[];
  final eingeloest = <(String, String, String)>[];

  @override
  Future<List<Gutschein>> alle(String householdId) async => [...gutscheine];

  @override
  Future<void> anlegen(
    String householdId, {
    required String emoji,
    required String titel,
    required int kosten,
    required String farbe,
  }) async {
    angelegt.add((householdId, emoji, titel, kosten, farbe));
    gutscheine.add(
      Gutschein(
        id: 'neu',
        emoji: emoji,
        titel: titel,
        kosten: kosten,
        farbe: farbe,
      ),
    );
  }

  @override
  Future<void> aendern(Gutschein gutschein) async {
    geaendert.add(gutschein);
    gutscheine[gutscheine.indexWhere((g) => g.id == gutschein.id)] = gutschein;
  }

  @override
  Future<void> loeschen(String id) async {
    geloescht.add(id);
    gutscheine.removeWhere((g) => g.id == id);
  }

  @override
  Future<List<Einloesung>> einloesungen(String householdId) async => [
    ...einloesungenListe,
  ];

  @override
  Future<void> einloesen(
    String householdId,
    Gutschein gutschein,
    String userId,
  ) async {
    eingeloest.add((householdId, gutschein.id, userId));
    einloesungenListe.insert(
      0,
      Einloesung(
        id: 'e${eingeloest.length}',
        userId: userId,
        am: DateTime.now(),
        kosten: gutschein.kosten,
        gutscheinId: gutschein.id,
        titel: gutschein.titel,
        emoji: gutschein.emoji,
      ),
    );
  }
}
