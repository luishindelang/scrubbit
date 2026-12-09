import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/punkte/punkte_verlauf.dart';
import 'package:scrubbit/features/uebersicht/domain/statistik.dart';

void main() {
  final jetzt = DateTime(2026, 12, 9, 12);
  const mitglieder = ['u1', 'u2', 'u3'];

  Aufgabe aufgabe(String id, {List<String> nutzer = const []}) => Aufgabe(
    id: id,
    householdId: 'a',
    emoji: '🧹',
    titel: 'Aufgabe $id',
    art: Art.wiederkehrend,
    nutzer: nutzer,
  );

  String tag(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  DateTime vor(int tage) => DateTime(jetzt.year, jetzt.month, jetzt.day - tage);

  Map<String, dynamic> missed(
    String id, {
    String? aufgabe = 'a1',
    int faelligVor = 2,
    String art = 'verpasst',
    bool wichtig = false,
    int? tagVor,
  }) => {
    'id': id,
    'aufgabe_id': aufgabe,
    'tag': tag(vor(tagVor ?? faelligVor)),
    'faellig': tag(vor(faelligVor)),
    'art': art,
    'wichtig': wichtig,
    'punkte': 1,
  };

  Map<String, dynamic> strafe(
    String user,
    int punkte, {
    int vorTagen = 2,
    String? missedId,
    String? aufgabe,
  }) => {
    'user_id': user,
    'punkte': punkte,
    'am': vor(vorTagen).toIso8601String(),
    'missed_id': missedId,
    'aufgabe_id': aufgabe,
  };

  Map<String, dynamic> verschiebung(String? aufgabe, {int vorTagen = 2}) => {
    'aufgabe_id': aufgabe,
    'von': tag(vor(vorTagen)),
    'auf': tag(vor(vorTagen - 1)),
    'created_at': vor(vorTagen).toIso8601String(),
  };

  // Ende ist der letzte geplante Tag (inklusive), Postgres-Bereich exklusiv.
  String geplant(DateTime von, DateTime bis) {
    final ende = DateTime(bis.year, bis.month, bis.day + 1);
    return '["${tag(von)} 00:00:00+00","${tag(ende)} 00:00:00+00")';
  }

  Map<String, dynamic> erledigung(
    List<String> wer,
    DateTime erledigtAm, {
    String aufgabe = 'a1',
    String? geplantText,
  }) => {
    'aufgabe_id': aufgabe,
    'wer': wer,
    'erledigt_am': erledigtAm.toIso8601String(),
    'geplant': geplantText,
  };

  Map<String, PersonStatistik> rechne({
    List<Map<String, dynamic>> erledigungen = const [],
    List<Map<String, dynamic>> missed = const [],
    List<Map<String, dynamic>> strafen = const [],
    List<Map<String, dynamic>> verschiebungen = const [],
    List<Aufgabe>? aufgaben,
    PunkteZeitraum zeitraum = PunkteZeitraum.gesamt,
  }) => statistikBerechnen(
    daten: StatistikRohdaten(
      erledigungen: erledigungen,
      missed: missed,
      strafen: strafen,
      verschiebungen: verschiebungen,
    ),
    aufgaben: aufgaben ?? [aufgabe('a1')],
    mitglieder: mitglieder,
    zeitraum: zeitraum,
    jetzt: jetzt,
  );

  Map<String, int> verpasst(Map<String, PersonStatistik> s) => {
    for (final e in s.entries) e.key: e.value.anzahl(StatistikArt.verpasst),
  };

  test('verpasst ohne Eingetragene zählt für jedes Mitglied +1', () {
    final s = rechne(missed: [missed('m1')]);
    expect(verpasst(s), {'u1': 1, 'u2': 1, 'u3': 1});
  });

  test('verpasst mit Eingetragener zählt nur für diese Person', () {
    final s = rechne(
      aufgaben: [
        aufgabe('a1', nutzer: ['u1']),
      ],
      missed: [missed('m1')],
    );
    expect(verpasst(s), {'u1': 1, 'u2': 0, 'u3': 0});
  });

  test('teilweise verpasst mit Strafe zählt nur die bestrafte Person', () {
    final s = rechne(
      missed: [missed('m1', art: 'teilweise')],
      strafen: [strafe('u2', 1, missedId: 'm1')],
    );
    expect(verpasst(s), {'u1': 0, 'u2': 1, 'u3': 0});
  });

  test(
    'teilweise verpasst ohne Strafe zählt Eingetragene ohne Erledigende',
    () {
      final s = rechne(
        aufgaben: [
          aufgabe('a1', nutzer: ['u1', 'u2']),
        ],
        missed: [missed('m1', art: 'teilweise', faelligVor: 6, tagVor: 8)],
        erledigungen: [
          erledigung(['u1'], vor(7), geplantText: geplant(vor(7), vor(7))),
        ],
      );
      expect(verpasst(s), {'u1': 0, 'u2': 1, 'u3': 0});
    },
  );

  test(
    'teilweise ohne Strafe: Erledigung mit geplant außerhalb zählt nicht',
    () {
      final s = rechne(
        aufgaben: [
          aufgabe('a1', nutzer: ['u1', 'u2']),
        ],
        missed: [missed('m1', art: 'teilweise', faelligVor: 6, tagVor: 8)],
        erledigungen: [
          erledigung(['u1'], vor(1), geplantText: geplant(vor(1), vor(1))),
        ],
      );
      expect(verpasst(s), {'u1': 1, 'u2': 1, 'u3': 0});
    },
  );

  test('Wichtige verpasst zählt nur wichtige und zusätzlich zu Verpasst', () {
    final s = rechne(missed: [missed('m1', wichtig: true), missed('m2')]);
    expect(s['u1']!.anzahl(StatistikArt.verpasst), 2);
    expect(s['u1']!.anzahl(StatistikArt.wichtigVerpasst), 1);
  });

  test('Strafpunkte sind je Person die positive Summe', () {
    final s = rechne(
      strafen: [strafe('u1', 2), strafe('u1', 3), strafe('u2', 4)],
    );
    expect(s['u1']!.strafpunkte, 5);
    expect(s['u2']!.strafpunkte, 4);
    expect(s['u3']!.strafpunkte, 0);
  });

  test('Verschoben zählt für Eingetragene, aufgabe_id null wird ignoriert', () {
    final s = rechne(
      aufgaben: [
        aufgabe('a1', nutzer: ['u1']),
      ],
      verschiebungen: [verschiebung('a1'), verschiebung(null)],
    );
    expect(s['u1']!.anzahl(StatistikArt.verschoben), 1);
    expect(s['u2']!.anzahl(StatistikArt.verschoben), 0);
  });

  test('Zu spät zählt je Person nach dem Ende, nicht am letzten Tag', () {
    final s = rechne(
      erledigungen: [
        // zwei Tage nach dem Ende: zu spät für u1 und u2
        erledigung(
          ['u1', 'u2'],
          vor(2).add(const Duration(hours: 9)),
          geplantText: geplant(vor(5), vor(4)),
        ),
        // am letzten geplanten Tag: pünktlich
        erledigung(
          ['u3'],
          vor(3).add(const Duration(hours: 9)),
          geplantText: geplant(vor(5), vor(3)),
        ),
        // ohne geplant: nie zu spät
        erledigung(['u3'], vor(3)),
      ],
    );
    expect(
      {for (final e in s.entries) e.key: e.value.anzahl(StatistikArt.zuSpaet)},
      {'u1': 1, 'u2': 1, 'u3': 0},
    );
  });

  group('Zeitraum', () {
    Map<String, dynamic> spaet(int vorTagen) => erledigung(
      ['u1'],
      vor(vorTagen),
      geplantText: geplant(vor(vorTagen + 3), vor(vorTagen + 2)),
    );

    Map<StatistikArt, int> zaehle(PunkteZeitraum z) {
      final s = rechne(
        zeitraum: z,
        missed: [
          missed('m1', faelligVor: 2),
          missed('m2', faelligVor: 10, wichtig: true),
          missed('m3', faelligVor: 40, wichtig: true),
        ],
        verschiebungen: [
          verschiebung('a1', vorTagen: 2),
          verschiebung('a1', vorTagen: 10),
          verschiebung('a1', vorTagen: 40),
        ],
        erledigungen: [spaet(2), spaet(10), spaet(40)],
        strafen: [
          strafe('u1', 1, vorTagen: 2),
          strafe('u1', 10, vorTagen: 10),
          strafe('u1', 100, vorTagen: 40),
        ],
      );
      final u = s['u1']!;
      return {
        for (final a in StatistikArt.values) a: u.anzahl(a),
        // Strafpunkte unter einem Schlüssel außerhalb des Enums nicht möglich.
      };
    }

    int strafpunkte(PunkteZeitraum z) => rechne(
      zeitraum: z,
      strafen: [
        strafe('u1', 1, vorTagen: 2),
        strafe('u1', 10, vorTagen: 10),
        strafe('u1', 100, vorTagen: 40),
      ],
    )['u1']!.strafpunkte;

    test('Woche zählt nur Ereignisse der letzten 7 Tage', () {
      expect(zaehle(PunkteZeitraum.woche), {
        StatistikArt.verpasst: 1,
        StatistikArt.verschoben: 1,
        StatistikArt.wichtigVerpasst: 0,
        StatistikArt.zuSpaet: 1,
      });
      expect(strafpunkte(PunkteZeitraum.woche), 1);
    });

    test('Monat zählt nur Ereignisse der letzten 30 Tage', () {
      expect(zaehle(PunkteZeitraum.monat), {
        StatistikArt.verpasst: 2,
        StatistikArt.verschoben: 2,
        StatistikArt.wichtigVerpasst: 1,
        StatistikArt.zuSpaet: 2,
      });
      expect(strafpunkte(PunkteZeitraum.monat), 11);
    });

    test('Gesamt zählt alles', () {
      expect(zaehle(PunkteZeitraum.gesamt), {
        StatistikArt.verpasst: 3,
        StatistikArt.verschoben: 3,
        StatistikArt.wichtigVerpasst: 2,
        StatistikArt.zuSpaet: 3,
      });
      expect(strafpunkte(PunkteZeitraum.gesamt), 111);
    });
  });

  test(
    'betroffene Aufgaben enthalten aufgabeId und Datum je Person und Art',
    () {
      final s = rechne(
        aufgaben: [
          aufgabe('a1', nutzer: ['u1']),
          aufgabe('a2', nutzer: ['u2']),
        ],
        missed: [missed('m1', aufgabe: 'a1', faelligVor: 2)],
        verschiebungen: [verschiebung('a2', vorTagen: 3)],
      );
      final verpasstU1 = s['u1']!.ereignisse[StatistikArt.verpasst]!;
      expect(verpasstU1, hasLength(1));
      expect(verpasstU1.single.aufgabeId, 'a1');
      expect(verpasstU1.single.tag, vor(2));
      final verschobenU2 = s['u2']!.ereignisse[StatistikArt.verschoben]!;
      expect(verschobenU2.single.aufgabeId, 'a2');
      expect(s['u1']!.ereignisse[StatistikArt.verschoben] ?? [], isEmpty);
    },
  );
}
