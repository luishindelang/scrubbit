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
