import 'dart:math';

import 'package:flutter/material.dart';

import '../datum/datums_auswahl.dart';
import 'aufgabe.dart';

enum Spalte { heute, woche, monat }

/// Wo eine Aufgabe ansteht und an welchen Tagen.
class Termin {
  const Termin({required this.spalte, this.tage = const [], this.verknuepfung});

  final Spalte spalte;

  /// Spannen (Ende inklusive), die die Spalte bestimmen; leer bei ganzer Woche/Monat.
  final List<DateTimeRange> tage;
  final Verknuepfung? verknuepfung;
}

/// Spalte und Tage einer Aufgabe, null = nichts Anstehendes.
Termin? terminFuer(Aufgabe aufgabe, DateTime heute) {
  final h = DateUtils.dateOnly(heute);
  final sonntag = DateTime(
    h.year,
    h.month,
    h.day + DateTime.sunday - h.weekday,
  );
  final monatsende = DateTime(h.year, h.month + 1, 0);

  Spalte? spalteFuer(DateTime tag) => tag == h
      ? Spalte.heute
      : tag.compareTo(sonntag) <= 0
      ? Spalte.woche
      : tag.compareTo(monatsende) <= 0
      ? Spalte.monat
      : null;

  Termin? ergebnis(Spalte spalte, List<DateTimeRange> tage) =>
      Termin(spalte: spalte, tage: tage, verknuepfung: aufgabe.verknuepfung);

  if (aufgabe.art == Art.wiederkehrend) {
    final bis = sonntag.isAfter(monatsende) ? sonntag : monatsende;
    final tage = vorkommen(aufgabe, von: h, bis: bis);
    if (tage.isEmpty) return null;
    final spalte = spalteFuer(tage.first)!;
    return ergebnis(spalte, [
      for (final t in tage)
        if (spalteFuer(t) == spalte) DateTimeRange(start: t, end: t),
    ]);
  }

  // „Ganz“ nur bei einer Spanne über die ganze Woche/den ganzen Monat; ein
  // einzelner Tag oder eine Teilspanne bleibt ein Termin mit Tagen.
  final ganz = switch ((aufgabe.wann, aufgabe.tage)) {
    (Wann.woche, [final t]) when _ganzeWoche(t) => Spalte.woche,
    (Wann.monat, [final t]) when _ganzerMonat(t) => Spalte.monat,
    _ => null,
  };
  if (ganz != null) {
    final ende = DateUtils.dateOnly(aufgabe.tage.single.end);
    return ende.isBefore(h) ? null : ergebnis(ganz, const []);
  }

  final offen = [
    for (final t in aufgabe.tage)
      if (!DateUtils.dateOnly(t.end).isBefore(h)) t,
  ]..sort((a, b) => a.start.compareTo(b.start));
  DateTime kandidat(DateTimeRange t) {
    final start = DateUtils.dateOnly(t.start);
    return start.isBefore(h) ? h : start;
  }

  if (offen.isEmpty) return null;
  final spalte = spalteFuer(kandidat(offen.first));
  if (spalte == null) return null;
  return ergebnis(spalte, [
    for (final t in offen)
      if (spalteFuer(kandidat(t)) == spalte) t,
  ]);
}

/// Vorkommen einer wiederkehrenden Aufgabe, nur Datum, aufsteigend, in [von, bis].
List<DateTime> vorkommen(
  Aufgabe aufgabe, {
  required DateTime von,
  required DateTime bis,
}) {
  final start = DateUtils.dateOnly(aufgabe.beginnt ?? aufgabe.angelegt ?? von);
  final ersterTag = DateUtils.dateOnly(von);
  final letzterTag = DateUtils.dateOnly(bis);
  final anzahl = max(1, aufgabe.rhythmusAnzahl ?? 1);
  final ergebnis = <DateTime>[];
  var gezaehlt = 0;
  // Ab dem Start laufen, weil „endet nach n“ ab dem Start zählt, nicht ab von.
  for (
    var tag = start;
    !tag.isAfter(letzterTag);
    tag = DateUtils.addDaysToDate(tag, 1)
  ) {
    if (aufgabe.endet == Endet.datum &&
        aufgabe.endetAm != null &&
        tag.isAfter(DateUtils.dateOnly(aufgabe.endetAm!))) {
      break;
    }
    // shortcut: ohne Erledigungen nicht berechenbar, Milestone 3 ersetzt das durch Rhythmus ab letzter Erledigung
    if (!aufgabe.abAbhaken && !_zaehlt(aufgabe, tag, start, anzahl)) continue;
    if (aufgabe.endet == Endet.anzahl &&
        aufgabe.endetAnzahl != null &&
        ++gezaehlt > aufgabe.endetAnzahl!) {
      break;
    }
    if (!tag.isBefore(ersterTag)) ergebnis.add(tag);
  }
  return ergebnis;
}

bool _zaehlt(Aufgabe a, DateTime tag, DateTime start, int n) {
  int tageZwischen(DateTime von, DateTime bis) => DateTime.utc(
    bis.year,
    bis.month,
    bis.day,
  ).difference(DateTime.utc(von.year, von.month, von.day)).inDays;
  DateTime montag(DateTime d) =>
      DateTime(d.year, d.month, d.day - d.weekday + 1);
  bool amTag(int d) =>
      tag.day == d.clamp(1, DateUtils.getDaysInMonth(tag.year, tag.month));

  switch (a.rhythmusEinheit) {
    case RhythmusEinheit.tage:
      return tageZwischen(start, tag) % n == 0;
    case RhythmusEinheit.wochen:
      final wochentage = a.wochentage.isEmpty ? [start.weekday] : a.wochentage;
      return tageZwischen(montag(start), montag(tag)) ~/ 7 % n == 0 &&
          wochentage.contains(tag.weekday);
    case RhythmusEinheit.monate:
      final tage = a.kalendertage.isEmpty
          ? [start.day]
          : [for (final k in a.kalendertage) k.day];
      return ((tag.year - start.year) * 12 + tag.month - start.month) % n ==
              0 &&
          tage.any(amTag);
    case RhythmusEinheit.jahre:
      final tage = a.kalendertage.isEmpty ? [start] : a.kalendertage;
      return (tag.year - start.year) % n == 0 &&
          tage.any((k) => k.month == tag.month && amTag(k.day));
    case null:
      return false;
  }
}

bool _ganzeWoche(DateTimeRange t) {
  final start = DateUtils.dateOnly(t.start);
  return start.weekday == DateTime.monday &&
      DateUtils.dateOnly(t.end) == DateUtils.addDaysToDate(start, 6);
}

bool _ganzerMonat(DateTimeRange t) {
  final start = DateUtils.dateOnly(t.start);
  return start.day == 1 &&
      DateUtils.dateOnly(t.end) == DateTime(start.year, start.month + 1, 0);
}
