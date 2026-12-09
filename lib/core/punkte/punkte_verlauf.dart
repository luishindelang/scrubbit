/// Zeitraum der Punkte-Grafik.
enum PunkteZeitraum { woche, monat, gesamt }

/// Eine Punkte-Änderung einer Person: plus bei Erledigung, minus bei Gutschein oder Strafpunkt.
class Buchung {
  const Buchung(this.userId, this.am, this.delta);

  final String userId;
  final DateTime am;
  final int delta;
}

/// Macht aus den Zeilen von `completions`, `redemptions` und `penalties` Buchungen.
List<Buchung> buchungenAus({
  required List<Map<String, dynamic>> erledigungen,
  required List<Map<String, dynamic>> einloesungen,
  required List<Map<String, dynamic>> strafen,
}) => [
  for (final r in erledigungen)
    for (final u in (r['wer'] as List).cast<String>())
      Buchung(
        u,
        DateTime.parse(r['erledigt_am'] as String),
        r['punkte'] as int,
      ),
  for (final r in einloesungen)
    Buchung(
      r['user_id'] as String,
      DateTime.parse(r['am'] as String),
      -(r['kosten'] as int),
    ),
  for (final r in strafen)
    Buchung(
      r['user_id'] as String,
      DateTime.parse(r['am'] as String),
      -(r['punkte'] as int),
    ),
];

DateTime fensterStart(
  List<Buchung> buchungen,
  PunkteZeitraum zeitraum,
  DateTime jetzt,
) => switch (zeitraum) {
  PunkteZeitraum.woche => jetzt.subtract(const Duration(days: 7)),
  PunkteZeitraum.monat => jetzt.subtract(const Duration(days: 30)),
  PunkteZeitraum.gesamt =>
    buchungen.isEmpty
        ? jetzt.subtract(const Duration(days: 7))
        : buchungen.map((b) => b.am).reduce((a, b) => a.isBefore(b) ? a : b),
};

/// Eckpunkte der Stufen-Linie; der Startwert ist aus [endstand] zurückgerechnet.
List<({DateTime t, int wert})> stufenReihe(
  List<Buchung> buchungen,
  String userId,
  int endstand,
  DateTime von,
  DateTime jetzt,
) {
  final im = [
    for (final b in buchungen)
      if (b.userId == userId && b.am.isAfter(von)) b,
  ]..sort((a, b) => a.am.compareTo(b.am));
  var wert = endstand - im.fold<int>(0, (s, b) => s + b.delta);
  final punkte = <({DateTime t, int wert})>[(t: von, wert: wert)];
  for (final b in im) {
    final t = b.am.isAfter(jetzt) ? jetzt : b.am;
    punkte.add((t: t, wert: wert));
    wert += b.delta;
    punkte.add((t: t, wert: wert));
  }
  punkte.add((t: jetzt, wert: wert));
  return punkte;
}
