import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/segment_schalter.dart';
import '../application/kalender_provider.dart';
import 'kalender_aufgabe_chip.dart';
import 'kalender_filter.dart';
import 'kalender_jahr.dart';
import 'kalender_monat.dart';
import 'kalender_tagesliste.dart';

// Breite der Tagesliste rechts (Canvas V2KalenderMonat).
const _listenBreite = 340.0;

/// Kalender: Monatsansicht; die Jahresansicht (#42) steckt in [KalenderJahr].
class KalenderScreen extends ConsumerStatefulWidget {
  const KalenderScreen({
    super.key,
    this.aufgabeId,
    this.aufgabeOeffnen,
    this.neueAufgabeAmTag,
  });

  /// Aus `?aufgabe=`: zeigt nur diese Aufgabe.
  final String? aufgabeId;

  /// Vom Router hereingereicht, weil Features sich nicht importieren.
  final Future<void> Function(BuildContext, Aufgabe, Termin)? aufgabeOeffnen;
  final Future<void> Function(BuildContext, DateTime)? neueAufgabeAmTag;

  @override
  ConsumerState<KalenderScreen> createState() => _KalenderScreenState();
}

class _KalenderScreenState extends ConsumerState<KalenderScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.aufgabeId != null) _filterSetzen();
  }

  @override
  void didUpdateWidget(KalenderScreen alt) {
    super.didUpdateWidget(alt);
    if (alt.aufgabeId != widget.aufgabeId) _filterSetzen();
  }

  // Riverpod verbietet Änderungen während des Builds.
  void _filterSetzen() => Future.microtask(() {
    if (mounted) {
      ref.read(kalenderProvider.notifier).aufgabeWaehlen(widget.aufgabeId);
    }
  });

  @override
  Widget build(BuildContext context) {
    final aufgabeOeffnen = widget.aufgabeOeffnen;
    final neueAufgabeAmTag = widget.neueAufgabeAmTag;
    final ansicht = ref.watch(kalenderProvider.select((z) => z.ansicht));
    final notifier = ref.read(kalenderProvider.notifier);
    final jahr = KalenderJahr(onMonat: notifier.monatOeffnen);
    final liste = KalenderTagesliste(
      handy: false,
      aufgabeOeffnen: aufgabeOeffnen,
      neueAufgabeAmTag: neueAufgabeAmTag,
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.kalenderTitle)),
      body: LayoutBuilder(
        builder: (context, box) {
          final handy = box.maxWidth < AppSpacing.tabletMinWidth;
          final kopf = _Kopf(handy: handy);
          if (handy) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  kopf,
                  if (ansicht == KalenderAnsicht.jahr)
                    jahr
                  else ...[
                    const KalenderMonat(handy: true),
                    KalenderTagesliste(
                      handy: true,
                      aufgabeOeffnen: aufgabeOeffnen,
                      neueAufgabeAmTag: neueAufgabeAmTag,
                    ),
                  ],
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              spacing: AppSpacing.md,
              children: [
                kopf,
                Expanded(
                  child: ansicht == KalenderAnsicht.jahr
                      ? SingleChildScrollView(child: jahr)
                      : Row(
                          spacing: AppSpacing.lg,
                          children: [
                            const Expanded(child: KalenderMonat(handy: false)),
                            SizedBox(
                              width: _listenBreite,
                              child: Card(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  child: liste,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Kopf extends ConsumerWidget {
  const _Kopf({required this.handy});

  final bool handy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final z = ref.watch(kalenderProvider);
    final notifier = ref.read(kalenderProvider.notifier);
    final locale = Localizations.localeOf(context).toString();
    final jahr = z.ansicht == KalenderAnsicht.jahr;
    final theme = Theme.of(context);
    // Die Jahreszahlen zählen alle Aufgaben, der Filter gilt nur im Monat.
    final gefiltert = !jahr && ref.watch(kalenderAufgabeProvider) != null;

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            Text(
              (jahr ? DateFormat.y(locale) : DateFormat.yMMMM(locale)).format(
                z.monat,
              ),
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded),
              tooltip: jahr
                  ? material.previousPageTooltip
                  : material.previousMonthTooltip,
              onPressed: () => notifier.blaettern(-1),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded),
              tooltip: jahr
                  ? material.nextPageTooltip
                  : material.nextMonthTooltip,
              onPressed: () => notifier.blaettern(1),
            ),
            ActionChip(
              label: Text(l10n.kalenderHeute),
              onPressed: notifier.heute,
            ),
          ],
        ),
        if (gefiltert)
          const KalenderAufgabeChip()
        else ...[
          KalenderFilter(handy: handy),
          FilterChip(
            label: Text(l10n.kalenderTaegliche),
            selected: z.taeglich,
            onSelected: (_) => notifier.taeglichUmschalten(),
          ),
        ],
        SegmentSchalter<KalenderAnsicht>(
          optionen: {
            KalenderAnsicht.monat: l10n.kalenderMonat,
            KalenderAnsicht.jahr: l10n.kalenderJahr,
          },
          gewaehlt: z.ansicht,
          onGewaehlt: notifier.ansichtWaehlen,
        ),
      ],
    );
  }
}
