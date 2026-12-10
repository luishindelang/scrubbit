import 'dart:convert';

import '../aufgaben/aufgabe.dart';
import '../l10n/l10n.dart';
import 'neuigkeit.dart';

// shortcut: „anstehend“ und „heute“ werden nicht geprüft, jede Änderung einer
// nicht gelöschten Aufgabe zählt; bei zu viel Rauschen nach Termin filtern.
/// Was ein Bearbeiten für die Glocke bedeutet; [von] ist der Bearbeiter, null lässt ihn weg.
List<NeuigkeitEntwurf> neuigkeitenFuerAenderung({
  required Aufgabe alt,
  required Aufgabe neu,
  required AppLocalizations l10n,
  String? von,
}) {
  if (alt.geloescht || neu.geloescht) return const [];
  String mit(String text) => _mitVon(l10n, text, von);
  final notiz = neu.notiz;
  return [
    if (!alt.wichtig && neu.wichtig)
      (art: NeuigkeitArt.jetztWichtig, text: mit(l10n.neuigkeitTextWichtig)),
    if (_inhalt(alt) != _inhalt(neu))
      (art: NeuigkeitArt.geaendert, text: mit(l10n.neuigkeitTextGeaendert)),
    if (notiz != null && notiz.isNotEmpty && notiz != alt.notiz)
      (art: NeuigkeitArt.neueNotiz, text: mit(l10n.neuigkeitTextNotiz(notiz))),
  ];
}

/// Verschieben einer Aufgabe auf [datum] (schon formatiert).
NeuigkeitEntwurf neuigkeitVerschoben({
  required AppLocalizations l10n,
  required String datum,
  String? von,
}) {
  return (
    art: NeuigkeitArt.geaendert,
    text: _mitVon(l10n, l10n.neuigkeitTextVerschoben(datum), von),
  );
}

// `beginnt` fehlt, weil das Formular es nicht setzt; Wichtig und Notiz haben eigene Arten.
const _nichtVergleichen = ['wichtig', 'notiz', 'beginnt', 'geloescht'];

String _inhalt(Aufgabe a) => jsonEncode(
  a.toJson()..removeWhere((k, _) => _nichtVergleichen.contains(k)),
);

String _mitVon(AppLocalizations l10n, String text, String? von) =>
    von == null ? text : l10n.neuigkeitMitVon(text, von);
