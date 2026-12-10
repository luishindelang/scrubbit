import 'dart:convert';

import '../aufgaben/aufgabe.dart';
import '../erledigungen/nicht_mitgemacht.dart';
import '../l10n/l10n.dart';
import '../nutzer/member.dart';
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
  // Leere Nutzerliste = „Alle“ = ganzer Haushalt.
  final an = neu.nutzer.isEmpty ? null : neu.nutzer;
  return [
    if (!alt.wichtig && neu.wichtig)
      (
        art: NeuigkeitArt.jetztWichtig,
        text: mit(l10n.neuigkeitTextWichtig),
        empfaenger: an,
      ),
    if (_inhalt(alt) != _inhalt(neu))
      (
        art: NeuigkeitArt.geaendert,
        text: mit(l10n.neuigkeitTextGeaendert),
        empfaenger: an,
      ),
    if (notiz != null && notiz.isNotEmpty && notiz != alt.notiz)
      (
        art: NeuigkeitArt.neueNotiz,
        text: mit(l10n.neuigkeitTextNotiz(notiz)),
        empfaenger: an,
      ),
  ];
}

/// Verschieben einer Aufgabe auf [datum] (schon formatiert).
NeuigkeitEntwurf neuigkeitVerschoben({
  required AppLocalizations l10n,
  required String datum,
  String? von,
  List<String>? empfaenger,
}) {
  return (
    art: NeuigkeitArt.geaendert,
    text: _mitVon(l10n, l10n.neuigkeitTextVerschoben(datum), von),
    empfaenger: empfaenger,
  );
}

// `beginnt` fehlt, weil das Formular es nicht setzt; Wichtig und Notiz haben eigene Arten.
const _nichtVergleichen = ['wichtig', 'notiz', 'beginnt', 'geloescht'];

String _inhalt(Aufgabe a) => jsonEncode(
  a.toJson()..removeWhere((k, _) => _nichtVergleichen.contains(k)),
);

String _mitVon(AppLocalizations l10n, String text, String? von) =>
    von == null ? text : l10n.neuigkeitMitVon(text, von);

/// Je Nicht-Mitmacher einer UND-Aufgabe eine Zeile: „Victor hat nicht mitgemacht · Maria +2 Punkte“.
List<NeuigkeitEntwurf> neuigkeitenNichtMitgemacht({
  required Aufgabe aufgabe,
  required List<Member> wer,
  required List<Member> members,
  required int punkte,
  required AppLocalizations l10n,
}) {
  final erledigt = wer.map((m) => m.name).join(', ');
  return [
    for (final id in nichtMitgemacht(
      aufgabe,
      [for (final m in wer) m.userId],
      [for (final m in members) m.userId],
    ))
      for (final m in members)
        if (m.userId == id)
          (
            art: NeuigkeitArt.nichtMitgemacht,
            text: l10n.neuigkeitTextNichtMitgemacht(m.name, erledigt, punkte),
            empfaenger: [m.userId],
          ),
  ];
}
