import 'package:flutter/material.dart' show DateTimeRange, DateUtils;
import 'package:intl/intl.dart';

/// Eine abgehakte Aufgabe, wie `scrubbit.completions` sie speichert.
class Erledigung {
  const Erledigung({
    required this.householdId,
    required this.aufgabeId,
    required this.wer,
    required this.erledigtAm,
    required this.punkte,
    this.notiz,
    this.geplant,
  });

  final String householdId;
  final String aufgabeId;
  final List<String> wer;
  final DateTime erledigtAm;
  final int punkte;
  final String? notiz;

  /// Der Termin, der abgehakt wurde, Ende inklusive.
  final DateTimeRange? geplant;

  factory Erledigung.fromJson(Map<String, dynamic> json) => Erledigung(
    householdId: json['household_id'] as String,
    aufgabeId: json['aufgabe_id'] as String,
    wer: (json['wer'] as List).cast<String>(),
    erledigtAm: DateTime.parse(json['erledigt_am'] as String),
    punkte: json['punkte'] as int,
    notiz: json['notiz'] as String?,
    geplant: switch (json['geplant']) {
      final String text => geplantAusText(text),
      _ => null,
    },
  );

  Map<String, dynamic> toJson() {
    final tag = DateFormat('yyyy-MM-dd');
    return {
      'household_id': householdId,
      'aufgabe_id': aufgabeId,
      'wer': wer,
      'erledigt_am': erledigtAm.toUtc().toIso8601String(),
      'punkte': punkte,
      'notiz': notiz,
      // Postgres-Bereich: Ende exklusiv, daher ein Tag dazu.
      'geplant': switch (geplant) {
        final g? =>
          '[${tag.format(g.start)},${tag.format(DateUtils.addDaysToDate(g.end, 1))})',
        null => null,
      },
    };
  }
}

/// tstzrange-Text, z. B. `["2026-12-09 00:00:00+00","2026-12-10 00:00:00+00")`.
/// #26 schreibt das Datum ohne Zone (= UTC-Mitternacht), also zählt der UTC-Tag.
DateTimeRange geplantAusText(String text) {
  DateTime tag(String s) {
    final t = DateTime.parse(
      s.replaceAll('"', '').trim().replaceFirst(' ', 'T'),
    ).toUtc();
    return DateTime(t.year, t.month, t.day);
  }

  final [von, bis] = text.substring(1, text.length - 1).split(',');
  return DateTimeRange(
    start: tag(von),
    end: DateUtils.addDaysToDate(tag(bis), -1),
  );
}
