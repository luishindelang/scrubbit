import 'package:flutter/material.dart';

import '../datum/datums_auswahl.dart';
import '../erledigungen/erledigung.dart';
import 'aufgabe.dart';
import 'termin.dart';
import 'verschiebung.dart';

/// So weit zurück sucht [verpasstFuer] bei wiederkehrenden Aufgaben (Erledigungen laden nur 90 Tage).
const verpasstTageZurueck = 7;

/// Ein nicht erledigter Termin in der Vergangenheit.
class Verpasst {
  const Verpasst({required this.aufgabe, required this.termin});

  final Aufgabe aufgabe;
  final Termin termin;
}

/// Verpasste Termine vor [heute]: wichtige zuerst, dann der älteste Tag.
/// [alleWichtig] macht jedes Ergebnis wichtig (Einstellung des Haushalts).
List<Verpasst> verpasstFuer(
  List<Aufgabe> aufgaben,
  DateTime heute, {
  List<Verschiebung> verschiebungen = const [],
  List<Erledigung> erledigungen = const [],
  bool alleWichtig = false,
}) {
  final h = DateUtils.dateOnly(heute);
  final ergebnis = <Verpasst>[];

  for (final a in aufgaben) {
    if (a.id == null || a.geloescht) continue;
    final eigeneErledigungen = [
      for (final e in erledigungen)
        if (e.aufgabeId == a.id) e,
    ];
    DateTime? ziel(DateTime von) => verschiebungen
        .where((v) => v.aufgabeId == a.id && v.von == von)
        .firstOrNull
        ?.auf;

    void pruefen(List<DateTimeRange> ranges, DateTime von, bool erledigtFlag) {
      final ende = ranges
          .map((r) => DateUtils.dateOnly(r.end))
          .reduce((x, y) => x.isAfter(y) ? x : y);
      if (erledigtFlag || !ende.isBefore(h)) return;
      ergebnis.add(
        Verpasst(
          aufgabe: alleWichtig ? a.copyWith(wichtig: true) : a,
          termin: Termin(
            spalte: Spalte.heute,
            tage: ranges,
            von: von,
            verknuepfung: a.verknuepfung,
            verpasst: true,
          ),
        ),
      );
    }

    if (a.art == Art.wiederkehrend) {
      final tage = vorkommen(
        a,
        von: DateUtils.addDaysToDate(h, -verpasstTageZurueck),
        bis: DateUtils.addDaysToDate(h, -1),
      );
      for (final t in tage) {
        final tag = ziel(t) ?? t;
        pruefen(
          [DateTimeRange(start: tag, end: tag)],
          t,
          eigeneErledigungen.any((e) => e.geplant?.start == tag),
        );
      }
      continue;
    }

    final und = a.verknuepfung == Verknuepfung.und;
    final eintraege = [
      for (final t in a.tage)
        (
          von: DateUtils.dateOnly(t.start),
          range: switch (ziel(DateUtils.dateOnly(t.start))) {
            final auf? => DateTimeRange(start: auf, end: auf),
            null => t,
          },
        ),
    ];
    if (und || eintraege.length < 2) {
      for (final e in eintraege) {
        pruefen([e.range], e.von, erledigt(e.range, eigeneErledigungen, und));
      }
    } else {
      // ODER: ein Verpasst für die ganze Aufgabe, nach dem letzten Eintrag.
      pruefen(
        [for (final e in eintraege) e.range],
        eintraege.first.von,
        eintraege.any((e) => erledigt(e.range, eigeneErledigungen, false)),
      );
    }
  }

  return ergebnis..sort((a, b) {
    if (a.aufgabe.wichtig != b.aufgabe.wichtig) {
      return a.aufgabe.wichtig ? -1 : 1;
    }
    return a.termin.tage.first.start.compareTo(b.termin.tage.first.start);
  });
}
