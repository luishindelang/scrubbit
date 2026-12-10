import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/aufgaben/kalender_tage.dart';
import '../../../core/aufgaben/verschiebungen_provider.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/erledigungen/erledigungen_provider.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../application/kalender_provider.dart';
import 'kalender_jahr_ansicht.dart';

/// Jahresansicht des Kalenders: Daten aus den Providern, Anzeige in [KalenderJahrAnsicht].
class KalenderJahr extends ConsumerWidget {
  const KalenderJahr({super.key, this.onMonat});

  final void Function(DateTime monat)? onMonat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final z = ref.watch(kalenderProvider);
    final heute = DateUtils.dateOnly(ref.watch(uhrProvider)());
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final outline = Theme.of(context).colorScheme.outline;
    final eintraege = vorkommenProTag(
      kalenderAufgaben(z, ref.watch(aufgabenProvider).value ?? const []),
      von: DateTime(z.monat.year),
      bis: DateTime(z.monat.year, 12, 31),
      heute: heute,
      verschiebungen: ref.watch(verschiebungenProvider).value ?? const [],
      erledigungen: ref.watch(erledigungenProvider).value ?? const [],
    );
    // Punktfarbe wie die Pillen im Monat: Nutzerfarbe nur bei genau einer Person.
    Color farbe(TagesEintrag e) {
      final nutzer = e.aufgabe.nutzer;
      if (nutzer.length != 1) return outline;
      final m = members.where((m) => m.userId == nutzer.first).firstOrNull;
      return (m == null ? null : parseHexColor(m.farbe)) ?? outline;
    }

    return KalenderJahrAnsicht(
      jahr: z.monat.year,
      heute: heute,
      onMonat: onMonat,
      tage: {
        for (final MapEntry(:key, value: liste) in eintraege.entries)
          key: (
            anzahl: liste.length,
            wichtig: liste.any((e) => e.aufgabe.wichtig),
            farben: {for (final e in liste) farbe(e)}.toList(),
          ),
      },
    );
  }
}
