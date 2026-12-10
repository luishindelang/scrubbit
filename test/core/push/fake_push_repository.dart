import 'package:scrubbit/core/push/push_repository.dart';

class FakePushRepository implements PushRepository {
  FakePushRepository({this.speicherFehler = false});

  final bool speicherFehler;

  final gespeichert = <(String, String)>[];
  final geloescht = <String>[];

  @override
  Future<void> tokenSpeichern(String householdId, String token) async {
    if (speicherFehler) throw Exception('Speichern fehlgeschlagen');
    gespeichert.add((householdId, token));
  }

  @override
  Future<void> tokenLoeschen(String token) async {
    geloescht.add(token);
  }
}
