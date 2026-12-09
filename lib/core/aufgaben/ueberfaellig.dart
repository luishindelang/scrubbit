import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datum/datums_auswahl.dart';
import 'aufgabe.dart';
import 'termin.dart';

TimeOfDay? fensterEnde(Aufgabe a) => a.uhrzeitBis ?? a.uhrzeitVon;

/// Überfällig: heutiger Termin, dessen Uhrzeit-Fenster vorbei ist.
bool istUeberfaellig(Aufgabe a, Termin t, DateTime jetzt) {
  final ende = fensterEnde(a);
  if (t.spalte != Spalte.heute || ende == null) return false;
  final heute = DateUtils.dateOnly(jetzt);
  final fensterEndeJetzt = DateTime(
    heute.year,
    heute.month,
    heute.day,
    ende.hour,
    ende.minute,
  );
  return jetzt.isAfter(fensterEndeJetzt) &&
      !t.tage.any((r) => DateUtils.dateOnly(r.end).isAfter(heute));
}

/// Tickt jede Minute, damit Karten ohne Neuladen überfällig werden.
final jetztProvider = StreamProvider.autoDispose<DateTime>((ref) async* {
  final uhr = ref.watch(uhrProvider);
  yield uhr();
  yield* Stream.periodic(const Duration(minutes: 1), (_) => uhr());
});
