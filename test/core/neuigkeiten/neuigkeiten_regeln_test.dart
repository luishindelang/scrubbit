import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/l10n/l10n.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeit.dart';
import 'package:scrubbit/core/neuigkeiten/neuigkeiten_regeln.dart';
import 'package:scrubbit/core/nutzer/member.dart';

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

  group('nichtMitgemacht', () {
    const maria = Member(userId: 'a', name: 'Maria', farbe: '#ff0000');
    const victor = Member(userId: 'b', name: 'Victor', farbe: '#00ff00');
    Aufgabe aufgabe(WerModus modus) => Aufgabe(
      id: 't1',
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
      nutzer: const ['a', 'b'],
      werModus: modus,
    );
    final und = aufgabe(WerModus.alle);

    List<NeuigkeitEntwurf> e(Aufgabe a, int punkte) =>
        neuigkeitenNichtMitgemacht(
          aufgabe: a,
          wer: const [maria],
          members: const [maria, victor],
          punkte: punkte,
          l10n: l10n,
        );

    test('eine Zeile je Nicht-Mitmacher, mit Erledigenden und Punkten', () {
      final r = e(und, 2);
      expect(r.single.art, NeuigkeitArt.nichtMitgemacht);
      expect(r.single.text, 'Victor hat nicht mitgemacht · Maria +2 Punkte');
    });

    test('für alle (nutzer leer): alle anderen Mitglieder', () {
      final r = e(
        Aufgabe(
          id: 't1',
          householdId: 'a',
          emoji: '🧹',
          titel: 'Fegen',
          art: Art.einmalig,
          werModus: WerModus.alle,
        ),
        2,
      );
      expect(r.single.text, 'Victor hat nicht mitgemacht · Maria +2 Punkte');
    });

    test('Empfänger ist je Nicht-Mitmacher nur dessen userId', () {
      expect(e(und, 2).single.empfaenger, ['b']);
    });

    test('ein Punkt im Singular', () {
      expect(e(und, 1).single.text, endsWith('+1 Punkt'));
    });

    test('ohne UND keine Neuigkeit', () {
      expect(e(aufgabe(WerModus.einer), 2), isEmpty);
    });
  });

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

  test('Verschieben ohne empfaenger = null (ganzer Haushalt)', () {
    final e = neuigkeitVerschoben(l10n: l10n, datum: 'Do., 12. Dez.');
    expect(e.empfaenger, isNull);
  });

  test('Verschieben mit empfaenger reicht ihn durch', () {
    final e = neuigkeitVerschoben(
      l10n: l10n,
      datum: 'Do., 12. Dez.',
      empfaenger: ['a', 'b'],
    );
    expect(e.empfaenger, ['a', 'b']);
  });

  group('Empfänger bei Änderung', () {
    List<NeuigkeitEntwurf> alle(Aufgabe neu) =>
        neuigkeitenFuerAenderung(alt: alt, neu: neu, l10n: l10n);

    test('Wichtig, Änderung und Notiz gehen an die Nutzer der Aufgabe', () {
      final r = alle(
        _mit(
          alt.copyWith(wichtig: true),
          titel: 'Saugen',
          notiz: 'n',
          nutzer: ['a', 'b'],
        ),
      );
      expect(r.length, 3);
      expect(
        [for (final x in r) x.empfaenger],
        [
          ['a', 'b'],
          ['a', 'b'],
          ['a', 'b'],
        ],
      );
    });

    test('leere Nutzerliste = null (Alle)', () {
      final r = alle(
        _mit(alt.copyWith(wichtig: true), titel: 'Saugen', notiz: 'n'),
      );
      expect(r.length, 3);
      expect([for (final x in r) x.empfaenger], [null, null, null]);
    });
  });
}

Aufgabe _mit(
  Aufgabe a, {
  String? titel,
  String? notiz,
  DateTime? beginnt,
  bool geloescht = false,
  List<String> nutzer = const [],
}) => Aufgabe(
  nutzer: nutzer,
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
