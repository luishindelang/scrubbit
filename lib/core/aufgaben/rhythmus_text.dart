import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import 'aufgabe.dart';

/// Etwa „alle 2 Wochen · Mo, Do“.
String rhythmusText(AppLocalizations l10n, Aufgabe aufgabe, String locale) {
  if (aufgabe.art == Art.einmalig) return l10n.rhythmusEinmalig;
  final anzahl = aufgabe.rhythmusAnzahl!;
  var text = switch (aufgabe.rhythmusEinheit!) {
    RhythmusEinheit.tage => l10n.rhythmusTage(anzahl),
    RhythmusEinheit.wochen => l10n.rhythmusWochen(anzahl),
    RhythmusEinheit.monate => l10n.rhythmusMonate(anzahl),
    RhythmusEinheit.jahre => l10n.rhythmusJahre(anzahl),
  };
  if (aufgabe.wochentage.isNotEmpty) {
    // 2024 beginnt mit einem Montag.
    final tage = aufgabe.wochentage
        .map((t) => DateFormat('ccc', locale).format(DateTime(2024, 1, t)))
        .join(', ');
    text = '$text · $tage';
  }
  return aufgabe.abAbhaken ? l10n.rhythmusAbAbhaken(text) : text;
}
