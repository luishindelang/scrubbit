import 'package:flutter/material.dart';

import '../datum/datums_auswahl.dart';
import 'aufgabe.dart';

/// Konkrete Tage und Spannen (Ende inklusive) zur Wahl bei „Wann“.
List<DateTimeRange> tageFuer(
  Wann wann, {
  required DateTime heute,
  Set<int> wochentage = const {},
  DatumsAuswahl auswahl = const DatumsAuswahl(),
}) {
  final tag = DateUtils.dateOnly(heute);
  DateTimeRange einTag(DateTime d) => DateTimeRange(start: d, end: d);
  DateTime plus(DateTime d, int n) => DateUtils.addDaysToDate(d, n);
  final montag = plus(tag, DateTime.monday - tag.weekday);
  final gewaehlt = [...auswahl.tage.map(einTag), ...auswahl.spannen]
    ..sort((a, b) => a.start.compareTo(b.start));

  return switch (wann) {
    Wann.heute => [einTag(tag)],
    Wann.morgen => [einTag(plus(tag, 1))],
    Wann.woche when wochentage.isEmpty => [
      DateTimeRange(start: montag, end: plus(montag, 6)),
    ],
    Wann.woche => [
      for (final w in wochentage.toList()..sort())
        einTag(plus(montag, w - DateTime.monday)),
    ],
    Wann.monat when gewaehlt.isEmpty => [
      DateTimeRange(
        start: DateTime(tag.year, tag.month),
        end: DateTime(tag.year, tag.month + 1, 0),
      ),
    ],
    Wann.monat || Wann.datum => gewaehlt,
  };
}
