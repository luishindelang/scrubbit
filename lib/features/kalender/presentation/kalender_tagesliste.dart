import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/kalender_tage.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/aufgaben/ueberfaellig.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/aufgaben_karte.dart';
import '../application/kalender_provider.dart';
import 'kalender_pille.dart';

/// Die Aufgaben des gewählten Tages als Karten.
class KalenderTagesliste extends ConsumerWidget {
  const KalenderTagesliste({
    super.key,
    required this.handy,
    this.aufgabeOeffnen,
    this.neueAufgabeAmTag,
  });

  final bool handy;
  final Future<void> Function(BuildContext, Aufgabe, Termin)? aufgabeOeffnen;
  final Future<void> Function(BuildContext, DateTime)? neueAufgabeAmTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tag = ref.watch(kalenderProvider.select((z) => z.tag));
    final eintraege = ref.watch(kalenderTageProvider)[tag] ?? const [];
    final heute = DateUtils.dateOnly(ref.watch(uhrProvider)());
    final eltern = ref.watch(modusProvider) == Modus.eltern;
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    final anzahl = l10n.kalenderAnzahl(eintraege.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(DateFormat.MMMMEEEEd(locale).format(tag), style: text.titleMedium),
        Text(
          tag == heute ? '${l10n.kalenderHeute} · $anzahl' : anzahl,
          style: text.bodySmall,
        ),
        if (eintraege.isEmpty)
          Text(l10n.kalenderNichts, style: text.bodyLarge)
        else
          for (final e in eintraege)
            _Eintrag(eintrag: e, handy: handy, aufgabeOeffnen: aufgabeOeffnen),
        if (eltern && neueAufgabeAmTag != null)
          OutlinedButton(
            onPressed: () => neueAufgabeAmTag!(context, tag),
            child: Text(l10n.kalenderAufgabeAnTag),
          ),
      ],
    );
  }
}

class _Eintrag extends ConsumerWidget {
  const _Eintrag({
    required this.eintrag,
    required this.handy,
    this.aufgabeOeffnen,
  });

  final TagesEintrag eintrag;
  final bool handy;
  final Future<void> Function(BuildContext, Aufgabe, Termin)? aufgabeOeffnen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = eintrag.aufgabe;
    final termin = eintrag.termin;
    final l10n = context.l10n;
    final farben = Theme.of(context).colorScheme;
    final members = ref.watch(membersProvider).value ?? const [];
    String zeit(TimeOfDay t) => MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(t, alwaysUse24HourFormat: true);

    // Nur Karten mit Fenster hören auf den Minutentakt.
    final hatFenster = termin.spalte == Spalte.heute && fensterEnde(a) != null;
    final jetzt = hatFenster
        ? ref.watch(jetztProvider).value ?? ref.read(uhrProvider)()
        : null;
    final ueberfaellig = jetzt != null && istUeberfaellig(a, termin, jetzt);
    final von = a.uhrzeitVon;
    final bis = a.uhrzeitBis;
    final uhr = ueberfaellig
        ? l10n.startUeberfaellig(zeit(fensterEnde(a)!))
        : von == null
        ? (bis == null ? null : l10n.startBisUhr(zeit(bis)))
        : bis == null
        ? l10n.startUhr(zeit(von))
        : l10n.startUhrBis(zeit(von), zeit(bis));

    final karte = AufgabenKarte(
      titel: a.titel,
      emoji: a.emoji,
      nutzer: [
        for (final m in members)
          if (a.nutzer.isEmpty || a.nutzer.contains(m.userId))
            (name: m.name, farbe: parseHexColor(m.farbe) ?? farben.primary),
      ],
      zeit: uhr,
      notiz: a.notiz?.isNotEmpty ?? false,
      wichtig: a.wichtig,
      ueberfaellig: ueberfaellig,
      handy: handy,
      onTap: aufgabeOeffnen == null || eintrag.erledigt
          ? null
          : () => aufgabeOeffnen!(context, a, termin),
    );
    return eintrag.erledigt
        ? Opacity(opacity: kalenderGedimmt, child: karte)
        : karte;
  }
}
