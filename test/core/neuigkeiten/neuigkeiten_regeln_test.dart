import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_regeln.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('de'));
  const alt = Aufgabe(
    id: 't1',
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );

  List<NeuigkeitArt> arten(Aufgabe neu, {Aufgabe von = alt}) => [
    for (final e in neuigkeitenFuerAenderung(alt: von, neu: neu, l10n: l10n))
      e.art,
  ];

  test('normal → wichtig = jetzt wichtig', () {
    expect(arten(alt.copyWith(wichtig: true)), [NeuigkeitArt.jetztWichtig]);
  });

  test('wichtig bleibt wichtig = nichts', () {
    final wichtig = alt.copyWith(wichtig: true);
    expect(arten(wichtig, von: wichtig), isEmpty);
  });

  test('anderer Titel = geändert', () {
    expect(arten(_mit(alt, titel: 'Saugen')), [NeuigkeitArt.geaendert]);
  });

  test('beginnt allein zählt nicht als Änderung', () {
    expect(arten(_mit(alt, beginnt: DateTime(2025, 7, 1))), isEmpty);
  });

  test('neue Notiz = neue Notiz, mit Text und Namen', () {
    final e = neuigkeitenFuerAenderung(
      alt: alt,
      neu: _mit(alt, notiz: 'Nur Trockenfutter'),
      l10n: l10n,
      von: 'Maria',
    );
    expect(e.single.art, NeuigkeitArt.neueNotiz);
    expect(e.single.text, '„Nur Trockenfutter“ · von Maria');
  });

  test('gleiche oder gelöschte Notiz = nichts', () {
    final mit = _mit(alt, notiz: 'x');
    expect(arten(mit, von: mit), isEmpty);
    expect(arten(alt, von: mit), isEmpty);
  });

  test('mehrere Änderungen = mehrere Einträge', () {
    final neu = _mit(alt.copyWith(wichtig: true), titel: 'Saugen', notiz: 'n');
    expect(arten(neu), [
      NeuigkeitArt.jetztWichtig,
      NeuigkeitArt.geaendert,
      NeuigkeitArt.neueNotiz,
    ]);
  });

  test('gelöschte Aufgabe = nichts', () {
    final weg = _mit(alt, geloescht: true, titel: 'x');
    expect(arten(weg), isEmpty);
  });

  test('Verschieben = geändert mit Datum', () {
    final e = neuigkeitVerschoben(
      l10n: l10n,
      datum: 'Do., 12. Dez.',
      von: 'Maria',
    );
    expect(e.art, NeuigkeitArt.geaendert);
    expect(e.text, 'Verschoben auf Do., 12. Dez. · von Maria');
  });
}

Aufgabe _mit(
  Aufgabe a, {
  String? titel,
  String? notiz,
  DateTime? beginnt,
  bool geloescht = false,
}) => Aufgabe(
  id: a.id,
  householdId: a.householdId,
  emoji: a.emoji,
  titel: titel ?? a.titel,
  art: a.art,
  wichtig: a.wichtig,
  notiz: notiz ?? a.notiz,
  beginnt: beginnt ?? a.beginnt,
  geloescht: geloescht,
);
