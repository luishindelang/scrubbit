import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';

void main() {
  final zeit = DateTime.utc(2025, 7, 23, 8, 30);

  Erledigung bau({String? notiz, DateTimeRange? geplant, DateTime? am}) =>
      Erledigung(
        householdId: 'a',
        aufgabeId: 't1',
        wer: const ['u1', 'u2'],
        erledigtAm: am ?? zeit,
        punkte: 3,
        notiz: notiz,
        geplant: geplant,
      );

  test('toJson enthält alle Felder', () {
    final json = bau(
      notiz: 'unter dem Tisch',
      geplant: DateTimeRange(
        start: DateTime(2025, 7, 23),
        end: DateTime(2025, 7, 23),
      ),
    ).toJson();

    expect(json, {
      'household_id': 'a',
      'aufgabe_id': 't1',
      'wer': ['u1', 'u2'],
      'erledigt_am': '2025-07-23T08:30:00.000Z',
      'punkte': 3,
      'notiz': 'unter dem Tisch',
      'geplant': '[2025-07-23,2025-07-24)',
    });
  });

  test('toJson ohne geplant setzt geplant null', () {
    expect(bau().toJson()['geplant'], isNull);
  });

  test('toJson macht aus der inklusiven Spanne [start,end+1)', () {
    final json = bau(
      geplant: DateTimeRange(
        start: DateTime(2025, 7, 30),
        end: DateTime(2025, 7, 31),
      ),
    ).toJson();

    expect(json['geplant'], '[2025-07-30,2025-08-01)');
  });

  test('toJson schreibt erledigt_am in UTC', () {
    final lokal = DateTime(2025, 7, 23, 10);

    final json = bau(am: lokal).toJson();

    expect(json['erledigt_am'], lokal.toUtc().toIso8601String());
    expect(json['erledigt_am'], endsWith('Z'));
  });
}
