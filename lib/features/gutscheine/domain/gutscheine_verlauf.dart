import '../../../core/gutscheine/gutschein.dart';

/// Einlösungen je Person (user_id), neueste zuerst.
Map<String, List<Einloesung>> einloesungenJePerson(List<Einloesung> liste) {
  final sortiert = [...liste]..sort((a, b) => b.am.compareTo(a.am));
  final je = <String, List<Einloesung>>{};
  for (final e in sortiert) {
    (je[e.userId] ??= []).add(e);
  }
  return je;
}

/// Die [max] am häufigsten eingelösten Gutscheine; Einlösungen ohne Gutschein zählen nicht.
List<({String emoji, int anzahl})> beliebteste(
  List<Einloesung> liste, {
  int max = 5,
}) {
  final anzahl = <String, int>{};
  for (final e in liste) {
    if (e.emoji case final emoji?) {
      anzahl.update(emoji, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final sortiert = anzahl.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return [for (final e in sortiert.take(max)) (emoji: e.key, anzahl: e.value)];
}
