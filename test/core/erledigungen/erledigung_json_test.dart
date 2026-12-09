import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';

void main() {
  // Postgres-Text einer tstzrange, unabhängig von der Zeitzone der Maschine.
  String tz(DateTime lokal) =>
      '${DateFormat('yyyy-MM-dd HH:mm:ss').format(lokal.toUtc())}+00';

  Map<String, dynamic> zeile({Object? geplant}) => {
    'household_id': 'a',
    'aufgabe_id': 't1',
    'wer': ['u1', 'u2'],
    'erledigt_am': '2025-07-23T08:30:00+00:00',
    'punkte': 3,
    'notiz': 'unter dem Tisch',
    'geplant': geplant,
  };

  test('fromJson liest die einfachen Felder', () {
    final e = Erledigung.fromJson(zeile());

    expect(e.householdId, 'a');
    expect(e.aufgabeId, 't1');
    expect(e.wer, ['u1', 'u2']);
    expect(e.punkte, 3);
    expect(e.notiz, 'unter dem Tisch');
    expect(
      e.erledigtAm.isAtSameMomentAs(DateTime.utc(2025, 7, 23, 8, 30)),
      isTrue,
    );
  });

  test('fromJson ohne geplant setzt geplant null', () {
    expect(Erledigung.fromJson(zeile()).geplant, isNull);
  });

  test('fromJson: lokale Mitternacht als UTC-Wert ist genau dieser Tag', () {
    final start = DateTime(2026, 12, 9);
    final ende = DateTime(2026, 12, 10);
    final text = '["${tz(start)}","${tz(ende)}")';

    final e = Erledigung.fromJson(zeile(geplant: text));

    expect(
      e.geplant,
      DateTimeRange(start: DateTime(2026, 12, 9), end: DateTime(2026, 12, 9)),
    );
  });

  test('fromJson macht das exklusive Ende inklusive (minus ein Tag)', () {
    final text =
        '["${tz(DateTime(2026, 12, 7))}","${tz(DateTime(2026, 12, 10))}")';

    final e = Erledigung.fromJson(zeile(geplant: text));

    expect(
      e.geplant,
      DateTimeRange(start: DateTime(2026, 12, 7), end: DateTime(2026, 12, 9)),
    );
  });
}
