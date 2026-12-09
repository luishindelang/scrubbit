import 'dart:ui';

import 'package:flutter/material.dart' show DateTimeRange, TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/rhythmus_text.dart';
import 'package:scrubbit/core/aufgaben/termin.dart';
import 'package:scrubbit/core/aufgaben/wann_satz.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/l10n/l10n.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));
  final l10n = lookupAppLocalizations(const Locale('de'));

  DateTimeRange tag(int d, [int? bis]) => DateTimeRange(
    start: DateTime(2026, 12, d),
    end: DateTime(2026, 12, bis ?? d),
  );

  String einmalig(
    Wann wann, {
    List<DateTimeRange> tage = const [],
    Verknuepfung? v,
    TimeOfDay? von,
    TimeOfDay? bis,
  }) => wannSatz(
    l10n,
    Aufgabe(
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
      wann: wann,
      tage: tage,
      verknuepfung: v,
      uhrzeitVon: von,
      uhrzeitBis: bis,
    ),
    'de',
  );

  Aufgabe wieder({
    RhythmusEinheit einheit = RhythmusEinheit.monate,
    List<DateTime> kalendertage = const [],
    Verknuepfung? v,
    DateTime? beginnt,
    Endet endet = Endet.nie,
    int? anzahl,
    DateTime? endetAm,
    TimeOfDay? von,
    TimeOfDay? bis,
  }) => Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.wiederkehrend,
    rhythmusAnzahl: 1,
    rhythmusEinheit: einheit,
    kalendertage: kalendertage,
    verknuepfung: v,
    beginnt: beginnt,
    endet: endet,
    endetAnzahl: anzahl,
    endetAm: endetAm,
    uhrzeitVon: von,
    uhrzeitBis: bis,
  );

  String satz(Aufgabe a) => wannSatz(l10n, a, 'de');
  String rhythmus(Aufgabe a) => rhythmusText(l10n, a, 'de');

  test('wannSatz nennt bei verschobenem Termin den Zieltag statt Heute', () {
    final a = Aufgabe(
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
      wann: Wann.heute,
      tage: [tag(9)],
    );
    final t = Termin(
      spalte: Spalte.monat,
      tage: [tag(18)],
      von: DateTime(2026, 12, 9),
    );
    expect(wannSatz(l10n, a, 'de', termin: t), '18. Dez.');
    final unverschoben = Termin(spalte: Spalte.heute, tage: [tag(9)]);
    expect(wannSatz(l10n, a, 'de', termin: unverschoben), 'Heute');
  });

  test('wannSatz nennt bei verpasstem Termin den verpassten Tag', () {
    final a = Aufgabe(
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.einmalig,
      wann: Wann.heute,
      tage: [tag(9)],
    );
    final t = Termin(
      spalte: Spalte.heute,
      tage: [tag(9)],
      von: DateTime(2026, 12, 9),
      verpasst: true,
    );
    expect(wannSatz(l10n, a, 'de', termin: t), '9. Dez.');
  });

  test('wannSatz nennt bei verpasster Wiederholung den Tag statt Rhythmus', () {
    final t = Termin(
      spalte: Spalte.heute,
      tage: [tag(9)],
      von: DateTime(2026, 12, 9),
      verpasst: true,
    );
    expect(
      wannSatz(l10n, wieder(einheit: RhythmusEinheit.tage), 'de', termin: t),
      '9. Dez.',
    );
  });

  test('wannSatz einmalig nennt Heute, Morgen, Woche und Monat', () {
    expect(
      [
        einmalig(Wann.heute),
        einmalig(Wann.morgen),
        einmalig(Wann.woche),
        einmalig(Wann.monat),
      ],
      ['Heute', 'Morgen', 'Diese Woche', 'Diesen Monat'],
    );
  });

  test('wannSatz Woche nennt die Wochentage mit oder und und', () {
    final tage = [tag(12), tag(13)]; // Sa, So
    expect(
      [
        einmalig(Wann.woche, tage: tage, v: Verknuepfung.oder),
        einmalig(Wann.woche, tage: tage, v: Verknuepfung.und),
      ],
      ['Diese Woche, Samstag oder Sonntag', 'Diese Woche, Samstag und Sonntag'],
    );
  });

  test('wannSatz Datum nennt Tage und Spannen mit oder', () {
    expect(
      [
        einmalig(Wann.datum, tage: [tag(9)]),
        einmalig(Wann.datum, tage: [tag(9, 11)]),
        einmalig(Wann.datum, tage: [tag(7), tag(9, 11)], v: Verknuepfung.oder),
      ],
      ['9. Dez.', '9. Dez. – 11. Dez.', '7. Dez. oder 9. Dez. – 11. Dez.'],
    );
  });

  test('wannSatz hängt die Uhrzeit an', () {
    expect(
      einmalig(
        Wann.heute,
        von: const TimeOfDay(hour: 17, minute: 0),
        bis: const TimeOfDay(hour: 18, minute: 0),
      ),
      'Heute · 17:00–18:00',
    );
  });

  test('wannSatz wiederkehrend nennt Kalendertage, Beginn und Ende', () {
    final a = wieder(
      kalendertage: [DateTime(2026, 12, 3), DateTime(2026, 12, 15)],
      v: Verknuepfung.oder,
    );
    expect(satz(a), '${rhythmus(a)} · am 3. oder 15. · ab sofort · ohne Ende');
  });

  test('wannSatz wiederkehrend nennt Beginn-Datum und Ende nach Anzahl', () {
    final a = wieder(
      einheit: RhythmusEinheit.wochen,
      beginnt: DateTime(2026, 12, 9),
      endet: Endet.anzahl,
      anzahl: 10,
    );
    expect(satz(a), '${rhythmus(a)} · ab 9. Dez. · 10-mal');
  });

  test('wannSatz wiederkehrend nennt Enddatum und Uhrzeit', () {
    final a = wieder(
      einheit: RhythmusEinheit.tage,
      endet: Endet.datum,
      endetAm: DateTime(2026, 12, 31),
      von: const TimeOfDay(hour: 17, minute: 0),
      bis: const TimeOfDay(hour: 18, minute: 0),
    );
    expect(satz(a), '${rhythmus(a)} · ab sofort · bis 31. Dez. · 17:00–18:00');
  });
}
