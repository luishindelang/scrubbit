import '../aufgaben/aufgabe.dart';

/// Eingetragene, die bei einer „Alle müssen mit“-Aufgabe nicht erledigt haben.
/// Leeres `nutzer` heißt „für alle“: dann zählen alle [mitglieder].
List<String> nichtMitgemacht(
  Aufgabe aufgabe,
  List<String> wer,
  List<String> mitglieder,
) => aufgabe.werModus == WerModus.alle
    ? [
        for (final id in aufgabe.nutzer.isEmpty ? mitglieder : aufgabe.nutzer)
          if (!wer.contains(id)) id,
      ]
    : const [];
