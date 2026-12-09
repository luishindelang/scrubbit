import 'package:flutter/material.dart' show DateTimeRange, TimeOfDay;
import 'package:intl/intl.dart';

import '../datum/datums_auswahl.dart';
import '../l10n/l10n.dart';
import 'aufgabe.dart';
import 'rhythmus_text.dart';
import 'termin.dart';

/// Etwa „Diese Woche, Samstag oder Sonntag · 17:00–18:00“.
///
/// Mit [termin] zählt der verschobene Tag statt „Heute“ und Co.
String wannSatz(
  AppLocalizations l10n,
  Aufgabe aufgabe,
  String locale, {
  Termin? termin,
}) {
  final tag = DateFormat.MMMd(locale);
  String klein(String s) => s.replaceRange(0, 1, s[0].toLowerCase());
  final verbinder =
      (aufgabe.verknuepfung == Verknuepfung.und
              ? l10n.kalenderUnd
              : l10n.kalenderOder)
          .toLowerCase();
  String spanne(DateTimeRange t) => t.start == t.end
      ? tag.format(t.start)
      : '${tag.format(t.start)} – ${tag.format(t.end)}';

  final teile = <String>[];
  if (aufgabe.art == Art.einmalig || termin?.verpasst == true) {
    final verschoben =
        termin != null &&
        termin.tage.isNotEmpty &&
        (termin.verpasst || termin.tage.any((t) => !aufgabe.tage.contains(t)));
    final tage = verschoben ? termin.tage : aufgabe.tage;
    teile.add(switch (verschoben ? Wann.datum : aufgabe.wann) {
      Wann.morgen => l10n.aufgabeMorgen,
      Wann.woche =>
        // Ein einzelner Bereich heißt: keine Wochentage gewählt.
        tage.length > 1 || tage.any((t) => t.start == t.end)
            ? '${l10n.aufgabeWoche}, ${tage.map((t) => DateFormat.EEEE(locale).format(t.start)).join(' $verbinder ')}'
            : l10n.aufgabeWoche,
      Wann.monat => l10n.aufgabeMonat,
      Wann.datum => tage.map(spanne).join(' $verbinder '),
      _ => l10n.aufgabeHeute,
    });
  } else {
    teile.add(rhythmusText(l10n, aufgabe, locale));
    if (aufgabe.kalendertage.isNotEmpty) {
      final jahre = aufgabe.rhythmusEinheit == RhythmusEinheit.jahre;
      final tage = aufgabe.kalendertage
          .map((d) => jahre ? tag.format(d) : '${d.day}.')
          .join(' $verbinder ');
      teile.add('${l10n.wiederholungAm} $tage');
    }
    final beginnt = aufgabe.beginnt;
    teile.add(
      klein(
        beginnt == null
            ? l10n.wiederholungAbSofort
            : l10n.wiederholungAb(tag.format(beginnt)),
      ),
    );
    final endetAm = aufgabe.endetAm;
    teile.add(switch (aufgabe.endet) {
      Endet.anzahl => l10n.wiederholungMale(aufgabe.endetAnzahl ?? 0),
      Endet.datum when endetAm != null => l10n.wiederholungBis(
        tag.format(endetAm),
      ),
      _ => l10n.wiederholungOhneEnde,
    });
  }
  String zeit(TimeOfDay z) =>
      '${'${z.hour}'.padLeft(2, '0')}:${'${z.minute}'.padLeft(2, '0')}';
  final zeiten = [aufgabe.uhrzeitVon, aufgabe.uhrzeitBis].nonNulls.map(zeit);
  if (zeiten.isNotEmpty) teile.add(zeiten.join('–'));
  return teile.join(' · ');
}
