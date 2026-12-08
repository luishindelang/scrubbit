import 'package:flutter/material.dart';

enum Verknuepfung { und, oder }

/// Gewählte Tage und Zeitspannen, alle Werte nur Datum (00:00).
class DatumsAuswahl {
  const DatumsAuswahl({
    this.tage = const {},
    this.spannen = const [],
    this.verknuepfung,
  });

  final Set<DateTime> tage;
  final List<DateTimeRange> spannen;
  final Verknuepfung? verknuepfung;

  bool get vollstaendig =>
      (tage.isNotEmpty || spannen.isNotEmpty) && verknuepfung != null;
}
