import '../aufgaben/aufgabe.dart';

/// Eingetragene, die bei einer „Alle müssen mit“-Aufgabe nicht erledigt haben.
List<String> nichtMitgemacht(Aufgabe aufgabe, List<String> wer) =>
    aufgabe.werModus == WerModus.alle
    ? [
        for (final id in aufgabe.nutzer)
          if (!wer.contains(id)) id,
      ]
    : const [];
