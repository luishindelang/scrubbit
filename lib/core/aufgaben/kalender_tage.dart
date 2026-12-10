import 'package:flutter/material.dart';

import '../datum/datums_auswahl.dart';
import '../erledigungen/erledigung.dart';
import 'aufgabe.dart';
import 'termin.dart';
import 'verschiebung.dart';

typedef TagesEintrag = ({Aufgabe aufgabe, Termin termin, bool erledigt});

bool istTaeglich(Aufgabe a) =>
    a.art == Art.wiederkehrend &&
    a.rhythmusAnzahl == 1 &&
    a.rhythmusEinheit == RhythmusEinheit.tage;

/// Aufgaben je Tag in [von, bis] samt Vergangenheit; Erledigtes fehlt (mit [mitErledigten]: markiert), Verschobenes steht am Zieltag.
Map<DateTime, List<TagesEintrag>> vorkommenProTag(
  List<Aufgabe> aufgaben, {
  required DateTime von,
  required DateTime bis,
  required DateTime heute,
  List<Verschiebung> verschiebungen = const [],
  List<Erledigung> erledigungen = const [],
  bool mitErledigten = false,
}) {
  final erster = DateUtils.dateOnly(von);
  final letzter = DateUtils.dateOnly(bis);
  final h = DateUtils.dateOnly(heute);
  final sonntag = DateTime(
    h.year,
    h.month,
    h.day + DateTime.sunday - h.weekday,
  );
  final ergebnis = <DateTime, List<TagesEintrag>>{};

  Spalte spalteFuer(DateTime tag) => !tag.isAfter(h)
      ? Spalte.heute
      : !tag.isAfter(sonntag)
      ? Spalte.woche
      : Spalte.monat;

  for (final aufgabe in aufgaben) {
    final eigeneVerschiebungen = [
      for (final v in verschiebungen)
        if (v.aufgabeId == aufgabe.id) v,
    ];
    final eigeneErledigungen = [
      for (final e in erledigungen)
        if (e.aufgabeId == aufgabe.id) e,
    ];
    DateTime? ziel(DateTime vonTag) => eigeneVerschiebungen
        .where((v) => DateUtils.dateOnly(v.von) == DateUtils.dateOnly(vonTag))
        .firstOrNull
        ?.auf;

    void eintragen(DateTime tag, DateTime ursprung, {bool erledigt = false}) {
      final t = DateUtils.dateOnly(tag);
      if (t.isBefore(erster) || t.isAfter(letzter)) return;
      ergebnis.putIfAbsent(t, () => []).add((
        aufgabe: aufgabe,
        termin: Termin(
          spalte: spalteFuer(t),
          tage: [DateTimeRange(start: t, end: t)],
          von: DateUtils.dateOnly(ursprung),
          verknuepfung: aufgabe.verknuepfung,
        ),
        erledigt: erledigt,
      ));
    }

    if (aufgabe.art == Art.wiederkehrend) {
      final tage = [
        for (final t in vorkommen(aufgabe, von: erster, bis: letzter))
          if (ziel(t) == null) (tag: t, von: t),
        for (final v in eigeneVerschiebungen)
          (tag: DateUtils.dateOnly(v.auf), von: DateUtils.dateOnly(v.von)),
      ];
      for (final e in tage) {
        final erledigtTag = eigeneErledigungen.any(
          (x) =>
              x.geplant != null &&
              DateUtils.dateOnly(x.geplant!.start) == e.tag,
        );
        if (!erledigtTag || mitErledigten) {
          eintragen(e.tag, e.von, erledigt: erledigtTag);
        }
      }
      continue;
    }

    final alle = [
      for (final t in aufgabe.tage)
        (
          range: switch (ziel(t.start)) {
            final auf? => DateTimeRange(start: auf, end: auf),
            null => t,
          },
          von: t.start,
        ),
    ];
    bool istErledigt(DateTimeRange r) => erledigt(
      r,
      eigeneErledigungen,
      aufgabe.verknuepfung == Verknuepfung.und,
    );
    final eintraege = mitErledigten
        ? alle
        : alle.where((e) => !istErledigt(e.range)).toList();

    final ganz = switch ((aufgabe.wann, eintraege)) {
      (Wann.woche, [final e]) => ganzeWoche(e.range),
      (Wann.monat, [final e]) => ganzerMonat(e.range),
      _ => false,
    };
    for (final e in eintraege) {
      if (ganz) {
        eintragen(e.range.end, e.von, erledigt: istErledigt(e.range));
        continue;
      }
      final ende = DateUtils.dateOnly(e.range.end);
      for (
        var tag = DateUtils.dateOnly(e.range.start);
        !tag.isAfter(ende) && !tag.isAfter(letzter);
        tag = DateUtils.addDaysToDate(tag, 1)
      ) {
        eintragen(tag, e.von, erledigt: istErledigt(e.range));
      }
    }
  }

  for (final liste in ergebnis.values) {
    liste.sort(_vergleich);
  }
  return ergebnis;
}

// Wie die Start-Spalten: wichtig zuerst, dann Uhrzeit, dann Titel.
int _vergleich(TagesEintrag a, TagesEintrag b) {
  if (a.aufgabe.wichtig != b.aufgabe.wichtig) return a.aufgabe.wichtig ? -1 : 1;
  final von = a.aufgabe.uhrzeitVon;
  final bisher = b.aufgabe.uhrzeitVon;
  if (von != null && bisher != null) {
    final c = (von.hour * 60 + von.minute).compareTo(
      bisher.hour * 60 + bisher.minute,
    );
    if (c != 0) return c;
  } else if (von != null || bisher != null) {
    return von != null ? -1 : 1;
  }
  return a.aufgabe.titel.toLowerCase().compareTo(b.aufgabe.titel.toLowerCase());
}
