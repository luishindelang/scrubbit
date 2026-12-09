import 'dart:math';

import 'package:flutter/material.dart';

import '../datum/datums_auswahl.dart';
import 'aufgabe.dart';
import '../erledigungen/erledigung.dart';
import 'verschiebung.dart';

enum Spalte { heute, woche, monat }

/// Wo eine Aufgabe ansteht und an welchen Tagen.
class Termin {
  const Termin({
    required this.spalte,
    this.tage = const [],
    this.von,
    this.verknuepfung,
    this.verpasst = false,
  });

  final Spalte spalte;

  /// Spannen (Ende inklusive), die die Spalte bestimmen; leer bei ganzer Woche/Monat.
  final List<DateTimeRange> tage;

  /// Ursprungstag, auch wenn der Termin verschoben ist; Schlüssel der Verschiebung.
  final DateTime? von;
  final Verknuepfung? verknuepfung;

  /// Der Termin liegt in der Vergangenheit und ist nicht erledigt.
  final bool verpasst;
}

/// Spalte und Tage einer Aufgabe, null = nichts Anstehendes.
Termin? terminFuer(
  Aufgabe aufgabe,
  DateTime heute, {
  List<Verschiebung> verschiebungen = const [],
  List<Erledigung> erledigungen = const [],
}) {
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

  Termin? ergebnis(Spalte spalte, List<DateTimeRange> tage, DateTime von) =>
      Termin(
        spalte: spalte,
        tage: tage,
        von: von,
        verknuepfung: aufgabe.verknuepfung,
      );

  // Ein Ziel in der Vergangenheit gilt nicht: Der Ursprungstag bleibt.
  Verschiebung? verschoben(DateTime von) => verschiebungen
      .where(
        (v) =>
            v.aufgabeId == aufgabe.id &&
            v.von == DateUtils.dateOnly(von) &&
            !v.auf.isBefore(h),
      )
      .firstOrNull;

  final eigeneErledigungen = [
    for (final e in erledigungen)
      if (e.aufgabeId == aufgabe.id) e,
  ];

  if (aufgabe.art == Art.wiederkehrend) {
    final bis = sonntag.isAfter(monatsende) ? sonntag : monatsende;
    final eigene = [
      for (final v in verschiebungen)
        if (v.aufgabeId == aufgabe.id && !v.auf.isBefore(h)) v,
    ];
    final tage =
        [
              for (final t in vorkommen(aufgabe, von: h, bis: bis))
                if (!eigene.any((v) => v.von == t)) (tag: t, von: t),
              for (final v in eigene) (tag: v.auf, von: v.von),
            ]
            .where(
              (e) =>
                  spalteFuer(e.tag) != null &&
                  !eigeneErledigungen.any((x) => x.geplant?.start == e.tag),
            )
            .toList()
          ..sort((a, b) => a.tag.compareTo(b.tag));
    if (tage.isEmpty) return null;
    final spalte = spalteFuer(tage.first.tag)!;
    return ergebnis(spalte, [
      for (final e in tage)
        if (spalteFuer(e.tag) == spalte)
          DateTimeRange(start: e.tag, end: e.tag),
    ], tage.first.von);
  }

  // Verschoben wird die ganze Spanne auf einen Einzeltag.
  final eintraege =
      [
            for (final t in aufgabe.tage)
              (
                range: switch (verschoben(t.start)) {
                  final v? => DateTimeRange(start: v.auf, end: v.auf),
                  null => t,
                },
                von: DateUtils.dateOnly(t.start),
              ),
          ]
          .where(
            (e) => !erledigt(
              e.range,
              eigeneErledigungen,
              aufgabe.verknuepfung == Verknuepfung.und,
            ),
          )
          .toList();

  // „Ganz“ nur bei einer Spanne über die ganze Woche/den ganzen Monat; ein
  // einzelner Tag oder eine Teilspanne bleibt ein Termin mit Tagen.
  final ganz = switch ((aufgabe.wann, eintraege)) {
    (Wann.woche, [final e]) when _ganzeWoche(e.range) => Spalte.woche,
    (Wann.monat, [final e]) when _ganzerMonat(e.range) => Spalte.monat,
    _ => null,
  };
  if (ganz != null) {
    final e = eintraege.single;
    return DateUtils.dateOnly(e.range.end).isBefore(h)
        ? null
        : ergebnis(ganz, const [], e.von);
  }

  final offen = [
    for (final e in eintraege)
      if (!DateUtils.dateOnly(e.range.end).isBefore(h)) e,
  ]..sort((a, b) => a.range.start.compareTo(b.range.start));
  DateTime kandidat(DateTimeRange t) {
    final start = DateUtils.dateOnly(t.start);
    return start.isBefore(h) ? h : start;
  }

  if (offen.isEmpty) return null;
  final spalte = spalteFuer(kandidat(offen.first.range));
  if (spalte == null) return null;
  return ergebnis(spalte, [
    for (final e in offen)
      if (spalteFuer(kandidat(e.range)) == spalte) e.range,
  ], offen.first.von);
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

// Bei UND steht je Abhaken nur ein Tag in geplant; er erledigt die Spanne, in der er liegt.
bool erledigt(DateTimeRange range, List<Erledigung> erledigungen, bool und) {
  final start = DateUtils.dateOnly(range.start);
  final ende = DateUtils.dateOnly(range.end);
  return erledigungen.any((e) {
    final g = e.geplant;
    if (g != null && und) {
      final tag = DateUtils.dateOnly(g.start);
      return !tag.isBefore(start) && !tag.isAfter(ende);
    }
    return g == null ||
        (!DateUtils.dateOnly(g.start).isAfter(start) &&
            !ende.isAfter(DateUtils.dateOnly(g.end)));
  });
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
