import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/aufgaben/ueberfaellig.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/aufgaben_karte.dart';
import '../domain/start_spalten.dart';

/// Eine anstehende Aufgabe; Tag, Datum und Uhrzeit hängen von der Spalte ab.
class StartKarte extends ConsumerWidget {
  const StartKarte({
    super.key,
    required this.eintrag,
    required this.members,
    required this.handy,
    this.aufgabeOeffnen,
  });

  final StartEintrag eintrag;
  final List<Member> members;
  final bool handy;
  final Future<void> Function(BuildContext, Aufgabe, Termin)? aufgabeOeffnen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aufgabe = eintrag.aufgabe;
    final termin = eintrag.termin;
    final farben = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final kurz = DateFormat('ccc', locale);

    String spanne(DateTimeRange t, DateFormat einzeln, DateFormat bereich) =>
        t.start == t.end
        ? einzeln.format(t.start)
        : '${bereich.format(t.start)} – ${bereich.format(t.end)}';
    String verbinden(List<String> teile) =>
        teile.join(' ${_wort(context, termin)} ');

    String? tag;
    final zeit = <String>[];
    switch (termin.spalte) {
      case Spalte.heute:
        zeit.addAll([
          for (final t in termin.tage)
            if (t.start != t.end) spanne(t, kurz, kurz),
        ]);
      case Spalte.woche:
        tag = termin.tage.isEmpty
            ? null
            : verbinden([
                for (final t in termin.tage)
                  spanne(t, DateFormat.EEEE(locale), kurz),
              ]);
      case Spalte.monat:
        if (termin.tage.isNotEmpty) {
          zeit.add(
            verbinden([
              for (final t in termin.tage)
                spanne(t, DateFormat.E(locale).add_Md(), DateFormat.Md(locale)),
            ]),
          );
        }
    }
    // Nur Karten mit Fenster hören auf den Minutentakt, die anderen brauchen keinen Timer.
    final hatFenster =
        termin.spalte == Spalte.heute && fensterEnde(aufgabe) != null;
    final jetzt = hatFenster
        ? ref.watch(jetztProvider).value ?? ref.read(uhrProvider)()
        : null;
    final ueberfaellig =
        jetzt != null && istUeberfaellig(aufgabe, termin, jetzt);
    final uhr = ueberfaellig
        ? context.l10n.startUeberfaellig(
            _formatiere(context, fensterEnde(aufgabe)!),
          )
        : _uhrzeit(context);
    if (uhr != null) zeit.add(uhr);

    return AufgabenKarte(
      titel: aufgabe.titel,
      emoji: aufgabe.emoji,
      nutzer: [
        for (final m in members)
          if (aufgabe.nutzer.isEmpty || aufgabe.nutzer.contains(m.userId))
            (name: m.name, farbe: parseHexColor(m.farbe) ?? farben.primary),
      ],
      zeit: zeit.isEmpty ? null : zeit.join(' · '),
      tag: tag,
      notiz: aufgabe.notiz?.isNotEmpty ?? false,
      wichtig: aufgabe.wichtig,
      ueberfaellig: ueberfaellig,
      handy: handy,
      onTap: aufgabeOeffnen == null
          ? null
          : () => aufgabeOeffnen!(context, aufgabe, termin),
    );
  }

  String _wort(BuildContext context, Termin termin) =>
      termin.verknuepfung == Verknuepfung.oder
      ? context.l10n.startOder
      : context.l10n.startUnd;

  String? _uhrzeit(BuildContext context) {
    final von = eintrag.aufgabe.uhrzeitVon;
    final bis = eintrag.aufgabe.uhrzeitBis;
    String zeit(TimeOfDay t) => _formatiere(context, t);
    if (von == null) {
      return bis == null ? null : context.l10n.startBisUhr(zeit(bis));
    }
    return bis == null
        ? context.l10n.startUhr(zeit(von))
        : context.l10n.startUhrBis(zeit(von), zeit(bis));
  }

  String _formatiere(BuildContext context, TimeOfDay t) =>
      MaterialLocalizations.of(
        context,
      ).formatTimeOfDay(t, alwaysUse24HourFormat: true);
}
