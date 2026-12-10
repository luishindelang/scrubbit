import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_provider.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_provider.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_provider.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/features/kalender/application/kalender_provider.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/aufgaben/fake_verschiebungen_repository.dart';
import '../../core/erledigungen/fake_erledigungen_repository.dart';
import '../../core/household/fake_household_repository.dart';

void main() {
  DateTime juli(int tag) => DateTime(2025, 7, tag);

  Aufgabe einmalig(String id, int tag, {List<String> nutzer = const []}) =>
      Aufgabe(
        id: id,
        householdId: 'a',
        emoji: '🧹',
        titel: id,
        art: Art.einmalig,
        nutzer: nutzer,
        tage: [DateTimeRange(start: juli(tag), end: juli(tag))],
      );

  final taeglich = Aufgabe(
    id: 'd',
    householdId: 'a',
    emoji: '🧹',
    titel: 'd',
    art: Art.wiederkehrend,
    rhythmusAnzahl: 1,
    rhythmusEinheit: RhythmusEinheit.tage,
    beginnt: juli(1),
  );

  // Mittwoch 23.07.2025.
  ProviderContainer baue([List<Aufgabe> aufgaben = const []]) {
    final c = ProviderContainer(
      overrides: [
        currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
        aufgabenRepositoryProvider.overrideWithValue(
          FakeAufgabenRepository(aufgaben: aufgaben),
        ),
        verschiebungenRepositoryProvider.overrideWithValue(
          FakeVerschiebungenRepository(),
        ),
        erledigungenRepositoryProvider.overrideWithValue(
          FakeErledigungenRepository(),
        ),
        uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
      ],
    );
    addTearDown(c.dispose);
    // autoDispose-Provider am Leben halten.
    c.listen(kalenderProvider, (_, _) {});
    c.listen(kalenderTageProvider, (_, _) {});
    return c;
  }

  Future<void> laden(ProviderContainer c) async {
    await c.read(aufgabenProvider.future);
    await c.read(verschiebungenProvider.future);
    await c.read(erledigungenProvider.future);
  }

  KalenderNotifier notifier(ProviderContainer c) =>
      c.read(kalenderProvider.notifier);

  test('Startzustand: Monat, heute gewählt, Alle, Tägliche an', () {
    final z = baue().read(kalenderProvider);

    expect(z.ansicht, KalenderAnsicht.monat);
    expect(z.monat, juli(1));
    expect(z.tag, juli(23));
    expect(z.nutzerId, isNull);
    expect(z.taeglich, isTrue);
  });

  test('blättern geht um einen Monat, auch über den Jahreswechsel', () {
    final c = baue();

    notifier(c).blaettern(1);
    expect(c.read(kalenderProvider).monat, DateTime(2025, 8));
    notifier(c).blaettern(-8);
    expect(c.read(kalenderProvider).monat, DateTime(2024, 12));
    notifier(c).blaettern(1);
    expect(c.read(kalenderProvider).monat, DateTime(2025, 1));
  });

  test('blättern wählt den 1. des neuen Monats, im Heute-Monat heute', () {
    final c = baue();

    notifier(c).blaettern(1);
    expect(c.read(kalenderProvider).tag, DateTime(2025, 8));
    notifier(c).blaettern(-1);
    expect(c.read(kalenderProvider).tag, juli(23));
  });

  test('blättern im Jahr geht um ein Jahr', () {
    final c = baue();
    notifier(c).ansichtWaehlen(KalenderAnsicht.jahr);

    notifier(c).blaettern(1);
    expect(c.read(kalenderProvider).monat, DateTime(2026, 7));
    notifier(c).blaettern(-2);
    expect(c.read(kalenderProvider).monat, DateTime(2024, 7));
  });

  test('heute springt zurück auf den aktuellen Monat und Tag', () {
    final c = baue();
    notifier(c).blaettern(5);
    notifier(c).tagWaehlen(DateTime(2025, 12, 2));

    notifier(c).heute();

    final z = c.read(kalenderProvider);
    expect(z.monat, juli(1));
    expect(z.tag, juli(23));
  });

  test('monatOeffnen setzt Monat, Tag auf den 1. und Ansicht Monat', () {
    final c = baue();
    notifier(c).ansichtWaehlen(KalenderAnsicht.jahr);

    notifier(c).monatOeffnen(DateTime(2025, 9, 14));

    final z = c.read(kalenderProvider);
    expect(z.monat, DateTime(2025, 9));
    expect(z.tag, DateTime(2025, 9));
    expect(z.ansicht, KalenderAnsicht.monat);
  });

  test('Nutzer-Filter lässt Aufgaben ohne Nutzer durch', () async {
    final c = baue([
      einmalig('a', 23, nutzer: ['u1']),
      einmalig('b', 23, nutzer: ['u2']),
      einmalig('c', 23),
    ]);
    await laden(c);

    notifier(c).nutzerWaehlen('u1');

    final titel = [
      for (final e in c.read(kalenderTageProvider)[juli(23)]!) e.aufgabe.id,
    ]..sort();
    expect(titel, ['a', 'c']);
  });

  test('taeglichUmschalten blendet tägliche Aufgaben aus', () async {
    final c = baue([einmalig('e', 23), taeglich]);
    await laden(c);
    expect(c.read(kalenderTageProvider)[juli(24)], isNotNull);

    notifier(c).taeglichUmschalten();

    final tage = c.read(kalenderTageProvider);
    expect(c.read(kalenderProvider).taeglich, isFalse);
    expect(tage[juli(24)], isNull);
    expect([for (final e in tage[juli(23)]!) e.aufgabe.id], ['e']);
  });

  group('Aufgabenfilter', () {
    ProviderContainer baueMit(
      List<Aufgabe> aufgaben, {
      List<Erledigung> erledigt = const [],
    }) {
      final c = ProviderContainer(
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          aufgabenRepositoryProvider.overrideWithValue(
            FakeAufgabenRepository(aufgaben: aufgaben),
          ),
          verschiebungenRepositoryProvider.overrideWithValue(
            FakeVerschiebungenRepository(),
          ),
          erledigungenRepositoryProvider.overrideWithValue(
            FakeErledigungenRepository(vorhanden: erledigt),
          ),
          uhrProvider.overrideWithValue(() => DateTime(2025, 7, 23, 10)),
        ],
      );
      addTearDown(c.dispose);
      c.listen(kalenderProvider, (_, _) {});
      c.listen(kalenderTageProvider, (_, _) {});
      return c;
    }

    Erledigung fertig(String id, int tag) => Erledigung(
      householdId: 'a',
      aufgabeId: id,
      wer: const ['u1'],
      erledigtAm: DateTime.utc(2025, 7, 23, 8),
      punkte: 1,
      geplant: DateTimeRange(start: juli(tag), end: juli(tag)),
    );

    Set<String?> ids(ProviderContainer c) => {
      for (final l in c.read(kalenderTageProvider).values)
        for (final e in l) e.aufgabe.id,
    };

    test('aufgabeWaehlen setzt und löscht, Monat, Tag und Person bleiben', () {
      final c = baue();
      notifier(c).blaettern(1);
      notifier(c).nutzerWaehlen('u1');
      notifier(c).taeglichUmschalten();
      final vorher = c.read(kalenderProvider);

      notifier(c).aufgabeWaehlen('x');
      var z = c.read(kalenderProvider);
      expect(z.aufgabeId, 'x');
      expect(z.monat, vorher.monat);
      expect(z.tag, vorher.tag);
      expect(z.nutzerId, 'u1');
      expect(z.taeglich, isFalse);

      notifier(c).aufgabeWaehlen(null);
      z = c.read(kalenderProvider);
      expect(z.aufgabeId, isNull);
      expect(z.monat, vorher.monat);
      expect(z.nutzerId, 'u1');
    });

    test('blättern behält aufgabeId', () {
      final c = baue();
      notifier(c).aufgabeWaehlen('x');

      notifier(c).blaettern(1);

      expect(c.read(kalenderProvider).aufgabeId, 'x');
    });

    test(
      'mit aufgabeId zeigt kalenderTageProvider nur diese Aufgabe',
      () async {
        final c = baueMit([einmalig('a', 24), einmalig('b', 24), taeglich]);
        await laden(c);

        notifier(c).aufgabeWaehlen('d');

        final tage = c.read(kalenderTageProvider);
        expect(ids(c), {'d'});
        // Alle Vorkommen im Raster: 01.07. (Beginn) bis 03.08.
        expect(tage.length, 34);
      },
    );

    test('Aufgabenfilter ignoriert Personenfilter und Täglich aus', () async {
      final c = baueMit([
        einmalig('a', 24, nutzer: ['u2']),
        taeglich,
      ]);
      await laden(c);
      notifier(c).nutzerWaehlen('u1');
      notifier(c).taeglichUmschalten();

      notifier(c).aufgabeWaehlen('d');
      expect(ids(c), {'d'});

      notifier(c).aufgabeWaehlen('a');
      expect(ids(c), {'a'});
    });

    test('mit aufgabeId sind Erledigte da mit erledigt = true', () async {
      final c = baueMit([einmalig('e', 23)], erledigt: [fertig('e', 23)]);
      await laden(c);

      notifier(c).aufgabeWaehlen('e');

      expect(c.read(kalenderTageProvider)[juli(23)]!.single.erledigt, isTrue);
    });

    test('ohne aufgabeId bleiben Erledigte weg', () async {
      final c = baueMit([einmalig('e', 23)], erledigt: [fertig('e', 23)]);
      await laden(c);

      expect(c.read(kalenderTageProvider)[juli(23)], isNull);
    });

    test('unbekannte aufgabeId zeigt ungefiltert', () async {
      final c = baueMit([einmalig('a', 24), einmalig('b', 25)]);
      await laden(c);

      notifier(c).aufgabeWaehlen('gibt-es-nicht');

      expect(ids(c), {'a', 'b'});
    });
  });
}
