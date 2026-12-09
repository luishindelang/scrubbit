import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';

void main() {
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

  test('fromJson: UTC-Mitternacht ist genau dieser Tag', () {
    const text = '["2026-12-09 00:00:00+00","2026-12-10 00:00:00+00")';

    expect(
      Erledigung.fromJson(zeile(geplant: text)).geplant,
      DateTimeRange(start: DateTime(2026, 12, 9), end: DateTime(2026, 12, 9)),
    );
  });

  test('fromJson: Tag in UTC, nicht in der Geräte-Zone (23:00 UTC bleibt)', () {
    // Würde bei toLocal in UTC+1 oder mehr auf den Folgetag kippen.
    const text = '["2026-12-09 23:00:00+00","2026-12-10 23:00:00+00")';

    expect(
      Erledigung.fromJson(zeile(geplant: text)).geplant,
      DateTimeRange(start: DateTime(2026, 12, 9), end: DateTime(2026, 12, 9)),
    );
  });

  test('fromJson macht das exklusive Ende inklusive (minus ein Tag)', () {
    const text = '["2026-12-07 00:00:00+00","2026-12-10 00:00:00+00")';

    expect(
      Erledigung.fromJson(zeile(geplant: text)).geplant,
      DateTimeRange(start: DateTime(2026, 12, 7), end: DateTime(2026, 12, 9)),
    );
  });
}
