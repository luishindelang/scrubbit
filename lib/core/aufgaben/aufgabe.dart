import 'package:flutter/material.dart';

import '../datum/datums_auswahl.dart';

enum Art { einmalig, wiederkehrend }

enum Wann { heute, morgen, woche, monat, datum }

enum WerModus { einer, alle }

enum RhythmusEinheit { tage, wochen, monate, jahre }

enum Endet { nie, anzahl, datum }

/// Eine Zeile aus `scrubbit.tasks`.
class Aufgabe {
  const Aufgabe({
    this.id,
    required this.householdId,
    required this.emoji,
    required this.titel,
    required this.art,
    this.wichtig = false,
    this.kategorieId,
    this.punkte = 1,
    this.nutzer = const [],
    this.werModus = WerModus.einer,
    this.notiz,
    this.wann,
    this.tage = const [],
    this.verknuepfung,
    this.rhythmusAnzahl,
    this.rhythmusEinheit,
    this.wochentage = const [],
    this.kalendertage = const [],
    this.abAbhaken = false,
    this.beginnt,
    this.endet = Endet.nie,
    this.endetAnzahl,
    this.endetAm,
    this.uhrzeitVon,
    this.uhrzeitBis,
    this.geloescht = false,
    this.angelegt,
  });

  factory Aufgabe.fromJson(Map<String, dynamic> json) => Aufgabe(
    id: json['id'] as String?,
    householdId: json['household_id'] as String,
    emoji: json['emoji'] as String,
    titel: json['titel'] as String,
    art: Art.values.byName(json['art'] as String),
    wichtig: json['wichtig'] as bool,
    kategorieId: json['kategorie_id'] as String?,
    punkte: json['punkte'] as int,
    nutzer: List<String>.from(json['nutzer'] as List),
    werModus: WerModus.values.byName(json['wer_modus'] as String),
    notiz: json['notiz'] as String?,
    wann: Wann.values.asNameMap()[json['wann']],
    tage: [for (final t in json['tage'] as List) _spanne(t as String)],
    verknuepfung: Verknuepfung.values.asNameMap()[json['verknuepfung']],
    rhythmusAnzahl: json['rhythmus_anzahl'] as int?,
    rhythmusEinheit: RhythmusEinheit.values
        .asNameMap()[json['rhythmus_einheit']],
    wochentage: List<int>.from(json['wochentage'] as List),
    kalendertage: [
      for (final t in json['kalendertage'] as List) DateTime.parse(t as String),
    ],
    abAbhaken: json['ab_abhaken'] as bool,
    beginnt: _datum(json['beginnt']),
    endet: Endet.values.byName(json['endet'] as String),
    endetAnzahl: json['endet_anzahl'] as int?,
    endetAm: _datum(json['endet_am']),
    uhrzeitVon: _uhrzeit(json['uhrzeit_von']),
    uhrzeitBis: _uhrzeit(json['uhrzeit_bis']),
    geloescht: json['geloescht'] as bool,
    // timestamptz: das lokale Datum zählt, nicht das UTC-Datum.
    angelegt: json['created_at'] == null
        ? null
        : DateTime.parse(json['created_at'] as String).toLocal(),
  );

  final String? id;
  final String householdId;
  final String emoji;
  final String titel;
  final Art art;
  final bool wichtig;
  final String? kategorieId;
  final int punkte;
  final List<String> nutzer;
  final WerModus werModus;
  final String? notiz;
  final Wann? wann;

  /// Ende inklusive; die DB speichert `[von,bis)`.
  final List<DateTimeRange> tage;
  final Verknuepfung? verknuepfung;
  final int? rhythmusAnzahl;
  final RhythmusEinheit? rhythmusEinheit;
  final List<int> wochentage;
  final List<DateTime> kalendertage;
  final bool abAbhaken;
  final DateTime? beginnt;
  final Endet endet;
  final int? endetAnzahl;
  final DateTime? endetAm;
  final TimeOfDay? uhrzeitVon;
  final TimeOfDay? uhrzeitBis;
  final bool geloescht;

  /// `created_at`; zählt als Beginn, wenn `beginnt` fehlt. Wird nicht geschrieben.
  final DateTime? angelegt;

  // shortcut: nur `wichtig` ist änderbar; weitere Felder ergänzen, wenn jemand sie braucht.
  Aufgabe copyWith({bool? wichtig}) => Aufgabe(
    id: id,
    householdId: householdId,
    emoji: emoji,
    titel: titel,
    art: art,
    wichtig: wichtig ?? this.wichtig,
    kategorieId: kategorieId,
    punkte: punkte,
    nutzer: nutzer,
    werModus: werModus,
    notiz: notiz,
    wann: wann,
    tage: tage,
    verknuepfung: verknuepfung,
    rhythmusAnzahl: rhythmusAnzahl,
    rhythmusEinheit: rhythmusEinheit,
    wochentage: wochentage,
    kalendertage: kalendertage,
    abAbhaken: abAbhaken,
    beginnt: beginnt,
    endet: endet,
    endetAnzahl: endetAnzahl,
    endetAm: endetAm,
    uhrzeitVon: uhrzeitVon,
    uhrzeitBis: uhrzeitBis,
    geloescht: geloescht,
    angelegt: angelegt,
  );

  Map<String, dynamic> toJson() => {
    'household_id': householdId,
    'emoji': emoji,
    'titel': titel,
    'art': art.name,
    'wichtig': wichtig,
    'kategorie_id': kategorieId,
    'punkte': punkte,
    'nutzer': nutzer,
    'wer_modus': werModus.name,
    'notiz': notiz,
    'wann': wann?.name,
    'tage': [
      for (final t in tage)
        '[${_text(t.start)},${_text(DateUtils.addDaysToDate(t.end, 1))})',
    ],
    'verknuepfung': verknuepfung?.name,
    'rhythmus_anzahl': rhythmusAnzahl,
    'rhythmus_einheit': rhythmusEinheit?.name,
    'wochentage': wochentage,
    'kalendertage': [for (final t in kalendertage) _text(t)],
    'ab_abhaken': abAbhaken,
    'beginnt': _text(beginnt),
    'endet': endet.name,
    'endet_anzahl': endetAnzahl,
    'endet_am': _text(endetAm),
    'uhrzeit_von': _zeit(uhrzeitVon),
    'uhrzeit_bis': _zeit(uhrzeitBis),
    'geloescht': geloescht,
  };
}

// Ohne intl-Locale, damit das Modell ohne Initialisierung läuft.
String? _text(DateTime? datum) => datum?.toIso8601String().substring(0, 10);

DateTime? _datum(Object? text) =>
    text == null ? null : DateTime.parse(text as String);

DateTimeRange _spanne(String range) {
  final [von, bis] = range.substring(1, range.length - 1).split(',');
  return DateTimeRange(
    start: DateTime.parse(von),
    end: DateUtils.addDaysToDate(DateTime.parse(bis), -1),
  );
}

String? _zeit(TimeOfDay? zeit) => zeit == null
    ? null
    : '${'${zeit.hour}'.padLeft(2, '0')}:'
          '${'${zeit.minute}'.padLeft(2, '0')}:00';

TimeOfDay? _uhrzeit(Object? text) {
  if (text == null) return null;
  final teile = (text as String).split(':');
  return TimeOfDay(hour: int.parse(teile[0]), minute: int.parse(teile[1]));
}
