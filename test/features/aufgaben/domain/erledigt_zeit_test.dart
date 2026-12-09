import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/features/aufgaben/domain/erledigt_zeit.dart';

void main() {
  final jetzt = DateTime(2025, 7, 23, 10, 15);

  test('jetzt liefert jetzt', () {
    expect(erledigtZeit(ErledigtWahl.jetzt, jetzt: jetzt), jetzt);
  });

  test('vor30 liefert 30 Minuten früher', () {
    expect(
      erledigtZeit(ErledigtWahl.vor30, jetzt: jetzt),
      DateTime(2025, 7, 23, 9, 45),
    );
  });

  test('vor60 liefert eine Stunde früher', () {
    expect(
      erledigtZeit(ErledigtWahl.vor60, jetzt: jetzt),
      DateTime(2025, 7, 23, 9, 15),
    );
  });

  test('vor120 liefert zwei Stunden früher', () {
    expect(
      erledigtZeit(ErledigtWahl.vor120, jetzt: jetzt),
      DateTime(2025, 7, 23, 8, 15),
    );
  });

  test('gestern liefert einen Tag früher', () {
    expect(
      erledigtZeit(ErledigtWahl.gestern, jetzt: jetzt),
      DateTime(2025, 7, 22, 10, 15),
    );
  });

  test('genau früher als jetzt liefert heute zu dieser Uhrzeit', () {
    expect(
      erledigtZeit(
        ErledigtWahl.genau,
        jetzt: jetzt,
        genau: const TimeOfDay(hour: 8, minute: 0),
      ),
      DateTime(2025, 7, 23, 8),
    );
  });

  test('genau in der Zukunft liefert gestern zu dieser Uhrzeit', () {
    expect(
      erledigtZeit(
        ErledigtWahl.genau,
        jetzt: jetzt,
        genau: const TimeOfDay(hour: 18, minute: 30),
      ),
      DateTime(2025, 7, 22, 18, 30),
    );
  });

  test('genau ohne Uhrzeit wirft ArgumentError', () {
    expect(
      () => erledigtZeit(ErledigtWahl.genau, jetzt: jetzt),
      throwsArgumentError,
    );
  });
}
