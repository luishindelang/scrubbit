import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/erledigungen/verlauf.dart';

void main() {
  DateTimeRange tag(int t) =>
      DateTimeRange(start: DateTime(2026, 12, t), end: DateTime(2026, 12, t));

  VerlaufEintrag erledigung({
    DateTime? zeit,
    DateTimeRange? geplant,
    List<String> personen = const ['u1'],
    String? titel,
    String? kategorieId,
    VerlaufArt art = VerlaufArt.erledigung,
  }) => VerlaufEintrag(
    art: art,
    personen: personen,
    punkte: 3,
    zeit: zeit ?? DateTime(2026, 12, 9, 12),
    aufgabeId: 't1',
    titel: titel,
    kategorieId: kategorieId,
    geplant: geplant,
  );

  group('zuSpaet', () {
    test('erledigt am Tag nach dem geplanten Ende ist zu spät', () {
      final e = erledigung(zeit: DateTime(2026, 12, 10, 8), geplant: tag(9));
      expect(e.zuSpaet, isTrue);
    });

    test('erledigt am Endtag ist nicht zu spät', () {
      final e = erledigung(zeit: DateTime(2026, 12, 9, 8), geplant: tag(9));
      expect(e.zuSpaet, isFalse);
    });

    test('ohne geplant ist nichts zu spät', () {
      expect(erledigung(zeit: DateTime(2026, 12, 20)).zuSpaet, isFalse);
    });

    test('ein Abzug ist nie zu spät', () {
      final e = erledigung(
        art: VerlaufArt.abzug,
        zeit: DateTime(2026, 12, 20),
        geplant: tag(9),
      );
      expect(e.zuSpaet, isFalse);
    });

    test('erledigt 23:30 lokal am geplanten Tag ist nicht zu spät', () {
      final e = erledigung(
        zeit: DateTime(2026, 12, 9, 23, 30),
        geplant: tag(9),
      );
      expect(e.zuSpaet, isFalse);
    });
  });

  group('verlaufFiltern', () {
    final fegen = erledigung(
      titel: 'Fegen',
      kategorieId: 'k1',
      zeit: DateTime(2026, 12, 1),
    );
    final wischen = erledigung(
      titel: 'Wischen',
      personen: const ['u2'],
      kategorieId: 'k2',
      zeit: DateTime(2026, 12, 3),
    );
    final abzug = erledigung(
      art: VerlaufArt.abzug,
      titel: 'Fegen',
      personen: const ['u2'],
      kategorieId: 'k1',
      zeit: DateTime(2026, 12, 2),
    );
    final ohneTitel = erledigung(zeit: DateTime(2026, 12, 4));
    final alle = [fegen, wischen, abzug, ohneTitel];

    test('Person zeigt Erledigung und Abzug dieser Person', () {
      expect(verlaufFiltern(alle, person: 'u2'), [wischen, abzug]);
    });

    test('Suche ignoriert Groß und Klein', () {
      expect(verlaufFiltern(alle, suche: 'FEG'), [abzug, fegen]);
    });

    test('Suche lässt Einträge ohne Titel weg', () {
      expect(verlaufFiltern([ohneTitel], suche: 'a'), isEmpty);
    });

    test('Kategorie filtert auf gleiche id', () {
      expect(verlaufFiltern(alle, kategorieId: 'k2'), [wischen]);
    });

    test('neueste sortiert absteigend nach Zeit', () {
      expect(verlaufFiltern(alle), [ohneTitel, wischen, abzug, fegen]);
    });

    test('älteste sortiert aufsteigend nach Zeit', () {
      expect(verlaufFiltern(alle, neueste: false), [
        fegen,
        abzug,
        wischen,
        ohneTitel,
      ]);
    });

    test('Person und Suche zusammen', () {
      expect(verlaufFiltern(alle, person: 'u2', suche: 'wisch'), [wischen]);
    });

    test('gibt eine neue Liste zurück', () {
      expect(identical(verlaufFiltern(alle), alle), isFalse);
    });
  });

  group('Fabriken', () {
    Map<String, dynamic> tasks({bool geloescht = false}) => {
      'titel': 'Fegen',
      'emoji': '🧹',
      'wichtig': true,
      'kategorie_id': 'k1',
      'geloescht': geloescht,
    };

    Map<String, dynamic> zeile({Object? aufgabe, Object? geplant}) => {
      'household_id': 'a',
      'aufgabe_id': 't1',
      'wer': ['u1', 'u2'],
      'erledigt_am': '2025-07-23T08:30:00+00:00',
      'punkte': 3,
      'notiz': 'unter dem Tisch',
      'geplant': geplant,
      'tasks': aufgabe,
    };

    test('vonErledigung liest Zeile und eingebettete Aufgabe', () {
      final e = VerlaufEintrag.vonErledigung(zeile(aufgabe: tasks()));

      expect(e.art, VerlaufArt.erledigung);
      expect(e.personen, ['u1', 'u2']);
      expect(e.punkte, 3);
      expect(e.notiz, 'unter dem Tisch');
      expect(e.aufgabeId, 't1');
      expect(e.titel, 'Fegen');
      expect(e.emoji, '🧹');
      expect(e.wichtig, isTrue);
      expect(e.kategorieId, 'k1');
      expect(e.aufgabeGeloescht, isFalse);
      expect(e.zeit.isAtSameMomentAs(DateTime.utc(2025, 7, 23, 8, 30)), isTrue);
    });

    test('vonErledigung liest id und regulaer aus tasks.punkte', () {
      final e = VerlaufEintrag.vonErledigung(
        zeile(aufgabe: {...tasks(), 'punkte': 5})..['id'] = 'c1',
      );
      expect(e.id, 'c1');
      expect(e.regulaer, 5);
    });

    test('vonErledigung ohne tasks: regulaer ist null', () {
      final e = VerlaufEintrag.vonErledigung(
        zeile(aufgabe: null)
          ..['aufgabe_id'] = null
          ..['id'] = 'c1',
      );
      expect(e.id, 'c1');
      expect(e.regulaer, isNull);
    });

    test('vonAbzug liest id und regulaer', () {
      final e = VerlaufEintrag.vonAbzug({
        'id': 'p1',
        'aufgabe_id': 't1',
        'user_id': 'u2',
        'punkte': 3,
        'am': '2025-07-24T10:00:00+00:00',
        'tasks': {...tasks(), 'punkte': 4},
      });
      expect(e.id, 'p1');
      expect(e.regulaer, 4);
    });

    test('vonErledigung ohne tasks: Aufgabe gilt als gelöscht', () {
      final e = VerlaufEintrag.vonErledigung(
        zeile(aufgabe: null)..['aufgabe_id'] = null,
      );
      expect(e.aufgabeGeloescht, isTrue);
      expect(e.titel, isNull);
    });

    test('vonErledigung mit geloescht true gilt als gelöscht', () {
      final e = VerlaufEintrag.vonErledigung(
        zeile(aufgabe: tasks(geloescht: true)),
      );
      expect(e.aufgabeGeloescht, isTrue);
    });

    test('vonErledigung liest geplant', () {
      const text = '["2026-12-09 00:00:00+00","2026-12-10 00:00:00+00")';
      final e = VerlaufEintrag.vonErledigung(
        zeile(aufgabe: tasks(), geplant: text),
      );
      expect(e.geplant, tag(9));
    });

    test('vonAbzug mappt user_id auf personen und am auf zeit', () {
      final e = VerlaufEintrag.vonAbzug({
        'aufgabe_id': 't1',
        'user_id': 'u2',
        'punkte': 3,
        'am': '2025-07-24T10:00:00+00:00',
        'tasks': tasks(),
      });

      expect(e.art, VerlaufArt.abzug);
      expect(e.personen, ['u2']);
      expect(e.punkte, 3);
      expect(e.zeit.isAtSameMomentAs(DateTime.utc(2025, 7, 24, 10)), isTrue);
      expect(e.titel, 'Fegen');
      expect(e.aufgabeGeloescht, isFalse);
    });
  });
}
