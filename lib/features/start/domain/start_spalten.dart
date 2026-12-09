import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/aufgaben/verschiebung.dart';
import '../../../core/erledigungen/erledigung.dart';

class StartEintrag {
  const StartEintrag(this.aufgabe, this.termin);

  final Aufgabe aufgabe;
  final Termin termin;
}

/// Sortiert die anstehenden Aufgaben in Heute, Woche und Monat; [nutzerId] null = alle.
Map<Spalte, List<StartEintrag>> startSpalten(
  List<Aufgabe> aufgaben, {
  required DateTime heute,
  String? nutzerId,
  List<Verschiebung> verschiebungen = const [],
  List<Erledigung> erledigungen = const [],
}) {
  final spalten = {for (final s in Spalte.values) s: <StartEintrag>[]};
  for (final aufgabe in aufgaben) {
    if (nutzerId != null &&
        aufgabe.nutzer.isNotEmpty &&
        !aufgabe.nutzer.contains(nutzerId)) {
      continue;
    }
    if (terminFuer(
          aufgabe,
          heute,
          verschiebungen: verschiebungen,
          erledigungen: erledigungen,
        )
        case final termin?) {
      spalten[termin.spalte]!.add(StartEintrag(aufgabe, termin));
    }
  }
  for (final liste in spalten.values) {
    liste.sort(_vergleich);
  }
  return spalten;
}

int _vergleich(StartEintrag a, StartEintrag b) {
  if (a.aufgabe.wichtig != b.aufgabe.wichtig) return a.aufgabe.wichtig ? -1 : 1;
  final von = a.aufgabe.uhrzeitVon;
  final bisher = b.aufgabe.uhrzeitVon;
  if (von != null && bisher != null) {
    final c = (von.hour * 60 + von.minute).compareTo(
      bisher.hour * 60 + bisher.minute,
    );
    if (c != 0) return c;
  } else if (von != null || bisher != null) {
    return von != null ? -1 : 1;
  }
  return a.aufgabe.titel.toLowerCase().compareTo(b.aufgabe.titel.toLowerCase());
}
