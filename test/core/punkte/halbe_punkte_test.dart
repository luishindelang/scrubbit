import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/punkte/halbe_punkte.dart';

void main() {
  DateTime juli(int t, [int h = 0, int m = 0]) => DateTime(2025, 7, t, h, m);
  DateTimeRange spanne(int a, int b) =>
      DateTimeRange(start: juli(a), end: juli(b));

  group('halbePunkte', () {
    for (final (p, h) in [(1, 1), (2, 1), (3, 1), (4, 2), (5, 2), (10, 5)]) {
      test('halbePunkte($p) ist $h (abgerundet, mindestens 1)', () {
        expect(halbePunkte(p), h);
      });
    }
  });

  group('spaetErledigt', () {
    test('Erledigt am Endtag ist nicht spät', () {
      expect(
        spaetErledigt(geplant: spanne(22, 22), erledigtAm: juli(22, 18)),
        isFalse,
      );
    });

    test('Erledigt am Tag nach dem Ende ist spät', () {
      expect(
        spaetErledigt(geplant: spanne(22, 22), erledigtAm: juli(23, 0, 1)),
        isTrue,
      );
    });

    test('Spanne Mo–So, Erledigt Mi in der Spanne, ist nicht spät', () {
      expect(
        spaetErledigt(geplant: spanne(21, 27), erledigtAm: juli(23)),
        isFalse,
      );
    });

    test(
      'Erledigt-Zeit vor Mitternacht des Endtags (23:30) ist nicht spät',
      () {
        expect(
          spaetErledigt(geplant: spanne(22, 22), erledigtAm: juli(22, 23, 30)),
          isFalse,
        );
      },
    );
  });

  group('strafeGilt', () {
    test('wichtig mit Standard gilt', () {
      expect(strafeGilt(wichtig: true), isTrue);
    });

    test('nicht wichtig gilt nicht', () {
      expect(strafeGilt(wichtig: false), isFalse);
    });

    test('Strafpunkte aus gilt nicht, auch wenn wichtig', () {
      expect(strafeGilt(wichtig: true, strafpunkte: false), isFalse);
    });

    test('verpasstWichtig macht eine nicht wichtige Aufgabe strafbar', () {
      expect(strafeGilt(wichtig: false, verpasstWichtig: true), isTrue);
    });

    test('verpasstWichtig ohne Strafpunkte gilt nicht', () {
      expect(
        strafeGilt(wichtig: false, strafpunkte: false, verpasstWichtig: true),
        isFalse,
      );
    });
  });

  group('punkteFuer', () {
    int punkte({
      int p = 3,
      bool wichtig = true,
      DateTimeRange? geplant,
      DateTime? am,
      bool strafpunkte = true,
      bool verpasstWichtig = false,
    }) => punkteFuer(
      punkte: p,
      wichtig: wichtig,
      geplant: geplant ?? spanne(22, 22),
      erledigtAm: am ?? juli(23, 10),
      strafpunkte: strafpunkte,
      verpasstWichtig: verpasstWichtig,
    );

    test('wichtig und spät gibt die Hälfte', () {
      expect(punkte(), 1);
      expect(punkte(p: 5), 2);
    });

    test('wichtig und spät mit 1 Punkt bleibt 1', () {
      expect(punkte(p: 1), 1);
    });

    test('wichtig, aber rechtzeitig gibt volle Punkte', () {
      expect(punkte(am: juli(22, 20)), 3);
    });

    test('nicht wichtig und spät gibt volle Punkte', () {
      expect(punkte(wichtig: false), 3);
    });

    test('Strafpunkte aus gibt volle Punkte', () {
      expect(punkte(strafpunkte: false), 3);
    });

    test(
      'verpasstWichtig an, nicht wichtige Aufgabe, spät gibt die Hälfte',
      () {
        expect(punkte(p: 4, wichtig: false, verpasstWichtig: true), 2);
      },
    );

    test('ohne geplant gibt volle Punkte', () {
      expect(
        punkteFuer(
          punkte: 3,
          wichtig: true,
          geplant: null,
          erledigtAm: juli(23),
        ),
        3,
      );
    });
  });
}
