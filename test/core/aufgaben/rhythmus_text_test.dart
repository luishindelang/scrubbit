import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/rhythmus_text.dart';
import 'package:scrubbit/core/l10n/l10n.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  String text(
    int anzahl,
    RhythmusEinheit einheit, {
    List<int> wochentage = const [],
    bool abAbhaken = false,
  }) => rhythmusText(
    lookupAppLocalizations(const Locale('de')),
    Aufgabe(
      householdId: 'a',
      emoji: '🧹',
      titel: 'Fegen',
      art: Art.wiederkehrend,
      rhythmusAnzahl: anzahl,
      rhythmusEinheit: einheit,
      wochentage: wochentage,
      abAbhaken: abAbhaken,
    ),
    'de',
  );

  test('rhythmusText nennt Einzahl, Mehrzahl, Wochentage und ab Abhaken', () {
    expect(
      [
        for (final einheit in RhythmusEinheit.values) text(1, einheit),
        text(3, RhythmusEinheit.tage),
        text(2, RhythmusEinheit.wochen, wochentage: [1, 4]),
        text(3, RhythmusEinheit.tage, abAbhaken: true),
      ],
      [
        'jeden Tag',
        'jede Woche',
        'jeden Monat',
        'jedes Jahr',
        'alle 3 Tage',
        'alle 2 Wochen · Mo, Do',
        'alle 3 Tage ab dem Abhaken',
      ],
    );
  });
}
