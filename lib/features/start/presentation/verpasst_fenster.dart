import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/aufgaben/verpasst.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/bild_knopf.dart';
import '../application/verpasst_provider.dart';

/// Öffnet die verpassten Aufgaben; Einträge gehen nur durch Erledigen oder
/// Verschieben. Beide Callbacks kommen von außen, weil Features sich nicht
/// importieren.
Future<void> showVerpasst(
  BuildContext context, {
  required Future<void> Function(BuildContext, Aufgabe, Termin) aufgabeOeffnen,
  required Future<bool> Function(BuildContext, Aufgabe, Termin) verschieben,
}) => showDialog<void>(
  context: context,
  builder: (_) => Dialog(
    insetPadding: const EdgeInsets.all(AppSpacing.md),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 780),
      child: VerpasstFenster(
        aufgabeOeffnen: aufgabeOeffnen,
        verschieben: verschieben,
      ),
    ),
  ),
);

class VerpasstFenster extends ConsumerWidget {
  const VerpasstFenster({
    super.key,
    required this.aufgabeOeffnen,
    required this.verschieben,
  });

  final Future<void> Function(BuildContext, Aufgabe, Termin) aufgabeOeffnen;
  final Future<bool> Function(BuildContext, Aufgabe, Termin) verschieben;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = ref.watch(verpassteProvider) ?? const <Verpasst>[];
    if (liste.isEmpty && ref.read(verpassteProvider) != null) {
      // Nicht pop: Oben kann gerade die Aufgabe-Ansicht liegen.
      final route = ModalRoute.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route != null && route.isActive && context.mounted) {
          Navigator.of(context).removeRoute(route);
        }
      });
    }
    final l10n = context.l10n;
    final farben = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColoredBox(
          color: farben.error,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Icon(Icons.event_busy, color: farben.onError),
                Expanded(
                  child: Text(
                    l10n.verpasstTitel(liste.length),
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: farben.onError),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  icon: Icon(Icons.close_rounded, color: farben.onError),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              for (final v in liste)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _Zeile(
                    verpasst: v,
                    aufgabeOeffnen: aufgabeOeffnen,
                    verschieben: verschieben,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// Ab dieser Zeilenbreite stehen die Knöpfe neben dem Text (Canvas V2Verpasst).
const _breitAb = 520.0;

class _Zeile extends ConsumerWidget {
  const _Zeile({
    required this.verpasst,
    required this.aufgabeOeffnen,
    required this.verschieben,
  });

  final Verpasst verpasst;
  final Future<void> Function(BuildContext, Aufgabe, Termin) aufgabeOeffnen;
  final Future<bool> Function(BuildContext, Aufgabe, Termin) verschieben;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    final a = verpasst.aufgabe;
    final termin = verpasst.termin;
    final eltern = ref.watch(modusProvider) == Modus.eltern;
    final heute = DateUtils.dateOnly(ref.watch(uhrProvider)());
    final faellig = DateUtils.dateOnly(termin.tage.first.end);
    final wann = faellig == DateUtils.addDaysToDate(heute, -1)
        ? l10n.verpasstFaelligGestern
        : l10n.verpasstWarWochentag(
            DateFormat.EEEE(
              Localizations.localeOf(context).toString(),
            ).format(faellig),
          );
    void oeffnen() => aufgabeOeffnen(context, a, termin);
    return Material(
      color: a.wichtig ? farben.tertiaryContainer : farben.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: oeffnen,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(
            builder: (context, box) {
              final breit = box.maxWidth >= _breitAb;
              final info = [
                Text(a.emoji, style: theme.textTheme.headlineMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.titel,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        wann,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: farben.error,
                        ),
                      ),
                    ],
                  ),
                ),
                if (a.wichtig)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xs,
                    children: [
                      Icon(
                        Icons.stars_rounded,
                        color: farben.onTertiaryContainer,
                      ),
                      Text(
                        l10n.verpasstAbzug(a.punkte),
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
              ];
              final knoepfe = Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.md,
                children: [
                  if (eltern)
                    TextButton(
                      onPressed: () => verschieben(context, a, termin),
                      child: Text(l10n.aufgabeVerschieben),
                    ),
                  InkWell(
                    onTap: oeffnen,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.aufgabeGeschafft),
                        BildKnopf(
                          bild: 'assets/knoepfe/geschafft.png',
                          bildAus: 'assets/knoepfe/geschafft-inaktiv.png',
                          label: l10n.aufgabeGeschafft,
                          groesse: 48,
                          onTap: oeffnen,
                        ),
                      ],
                    ),
                  ),
                ],
              );
              // Schmal (Handy) stehen die Knöpfe unter dem Text.
              return breit
                  ? Row(spacing: AppSpacing.md, children: [...info, knoepfe])
                  : Column(
                      spacing: AppSpacing.sm,
                      children: [
                        Row(spacing: AppSpacing.md, children: info),
                        Align(alignment: Alignment.centerRight, child: knoepfe),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}
