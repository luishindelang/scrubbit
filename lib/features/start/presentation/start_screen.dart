import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/aufgaben/verschiebungen_provider.dart';
import '../../../core/erledigungen/erledigungen_provider.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/neuigkeiten/neuigkeiten_provider.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/punkte_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/segment_schalter.dart';
import '../application/start_filter_provider.dart';
import '../domain/start_spalten.dart';
import 'neuigkeiten_fenster.dart';
import 'nutzer_filter.dart';
import 'start_kopf.dart';
import 'start_spalte.dart';
import 'verpasst_fenster.dart';
import 'verpasst_streifen.dart';

// Frosch am Handy unten, etwas links der Mitte (Canvas V2HandyStart).
const _froschStelle = Alignment(-0.3, 1);
const _froschHoehe = 38.0;

/// Startseite mit den anstehenden Aufgaben: Tablet drei Spalten, Handy Umschalter.
class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({
    super.key,
    this.schloss,
    this.neueAufgabe,
    this.aufgabeOeffnen,
    this.verschieben,
  });

  /// Von der App hereingereicht, weil Features sich nicht importieren.
  final Widget? schloss;
  final Widget? neueAufgabe;
  final Future<void> Function(BuildContext, Aufgabe, Termin)? aufgabeOeffnen;
  final Future<bool> Function(BuildContext, Aufgabe, Termin)? verschieben;

  @override
  ConsumerState<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends ConsumerState<StartScreen> {
  late final AppLifecycleListener _lifecycle;
  var _spalte = Spalte.heute;

  @override
  void initState() {
    super.initState();
    // Der Filter wird nicht gespeichert: wer zurückkommt, sieht wieder Alle.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(startFilterProvider.notifier).zuruecksetzen(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _neuLaden() async {
    ref.read(startFilterProvider.notifier).zuruecksetzen();
    ref
      ..invalidate(punktestandProvider)
      ..invalidate(membersProvider)
      ..invalidate(aufgabenProvider)
      ..invalidate(verschiebungenProvider)
      ..invalidate(erledigungenProvider);
    try {
      await ref.read(aufgabenProvider.future);
    } on Object {
      // Der Fehler steht im Provider und wird in der Liste gezeigt.
    }
  }

  void _verpasstOeffnen() {
    final oeffnen = widget.aufgabeOeffnen;
    final verschieben = widget.verschieben;
    if (oeffnen == null || verschieben == null) return;
    showVerpasst(context, aufgabeOeffnen: oeffnen, verschieben: verschieben);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final heute = DateUtils.dateOnly(ref.watch(uhrProvider)());
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final ungelesen = ref.watch(ungeleseneProvider);
              return IconButton(
                icon: Badge(
                  isLabelVisible: ungelesen > 0,
                  label: Text('$ungelesen'),
                  child: const Icon(Icons.notifications_rounded),
                ),
                tooltip: l10n.startGlocke,
                onPressed: () => showNeuigkeiten(context),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: l10n.settingsTooltip,
            onPressed: () => context.goNamed(AppRoute.settings.name),
          ),
          ?widget.schloss,
        ],
      ),
      floatingActionButton: widget.neueAufgabe,
      body: LayoutBuilder(
        builder: (context, box) {
          final handy = box.maxWidth < AppSpacing.tabletMinWidth;
          return Column(
            children: [
              StartKopf(heute: heute),
              VerpasstStreifen(handy: handy, onTap: _verpasstOeffnen),
              NutzerFilter(handy: handy),
              Expanded(child: _inhalt(context, heute, handy)),
            ],
          );
        },
      ),
    );
  }

  Widget _inhalt(BuildContext context, DateTime heute, bool handy) {
    final aufgaben = ref.watch(aufgabenProvider);
    final members = ref.watch(membersProvider).value ?? const [];
    final nutzerId = ref.watch(startFilterProvider);
    // Start darf nicht an Verschiebungen hängen bleiben.
    final verschiebungen = ref.watch(verschiebungenProvider).value ?? const [];
    final erledigungen = ref.watch(erledigungenProvider).value ?? const [];
    return aufgaben.when(
      // Auch beim Neuladen den Fortschritt zeigen, nicht die alte Liste.
      skipLoadingOnRefresh: false,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (fehler, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            Text(mapException(fehler).text(context.l10n)),
            FilledButton(
              onPressed: () => ref.invalidate(aufgabenProvider),
              child: Text(context.l10n.startNeuLaden),
            ),
          ],
        ),
      ),
      data: (liste) {
        final spalten = startSpalten(
          liste,
          heute: heute,
          nutzerId: nutzerId,
          verschiebungen: verschiebungen,
          erledigungen: erledigungen,
        );
        StartSpalte spalte(Spalte s) => StartSpalte(
          spalte: s,
          eintraege: spalten[s]!,
          members: members,
          handy: handy,
          onRefresh: _neuLaden,
          aufgabeOeffnen: widget.aufgabeOeffnen,
        );
        if (!handy) {
          return Row(
            children: [
              for (final s in Spalte.values) Expanded(child: spalte(s)),
            ],
          );
        }
        final l10n = context.l10n;
        String name(Spalte s) =>
            '${switch (s) {
              Spalte.heute => l10n.startHeute,
              Spalte.woche => l10n.startWocheKurz,
              Spalte.monat => l10n.startMonatKurz,
            }} ${spalten[s]!.length}';
        return Column(
          children: [
            SegmentSchalter<Spalte>(
              optionen: {for (final s in Spalte.values) s: name(s)},
              gewaehlt: _spalte,
              onGewaehlt: (s) => setState(() => _spalte = s),
            ),
            Expanded(
              child: Stack(
                children: [
                  spalte(_spalte),
                  // Hinter den Karten antippbar bleiben, deshalb ohne Berührung.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: _froschStelle,
                        child: Image.asset(
                          'assets/logos/frosch-kopf.png',
                          height: _froschHoehe,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
