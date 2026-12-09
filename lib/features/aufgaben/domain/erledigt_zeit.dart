import 'package:flutter/material.dart' show TimeOfDay;

enum ErledigtWahl { jetzt, vor30, vor60, vor120, gestern, genau }

/// Wann etwas erledigt wurde; [genau] ist heute, oder gestern, wenn es heute
/// noch nicht so spät ist.
DateTime erledigtZeit(
  ErledigtWahl wahl, {
  required DateTime jetzt,
  TimeOfDay? genau,
}) {
  DateTime um(int tagVersatz, int stunde, int minute) =>
      DateTime(jetzt.year, jetzt.month, jetzt.day + tagVersatz, stunde, minute);
  switch (wahl) {
    case ErledigtWahl.jetzt:
      return jetzt;
    case ErledigtWahl.vor30:
      return jetzt.subtract(const Duration(minutes: 30));
    case ErledigtWahl.vor60:
      return jetzt.subtract(const Duration(hours: 1));
    case ErledigtWahl.vor120:
      return jetzt.subtract(const Duration(hours: 2));
    case ErledigtWahl.gestern:
      return um(-1, jetzt.hour, jetzt.minute);
    case ErledigtWahl.genau:
      if (genau == null) throw ArgumentError.notNull('genau');
      final heute = um(0, genau.hour, genau.minute);
      return heute.isAfter(jetzt) ? um(-1, genau.hour, genau.minute) : heute;
  }
}
