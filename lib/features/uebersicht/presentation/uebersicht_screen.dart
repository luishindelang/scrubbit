import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/erledigungen/verlauf.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/segment_schalter.dart';
import 'punkte_grafik.dart';
import 'verlauf_eintrag.dart';
import 'verlauf_liste.dart';
import 'wiederkehrend_liste.dart';

enum _Handyliste { verlauf, wiederkehrend }

/// Übersicht: Wiederkehrend, Punkte-Grafik und Verlauf. Tablet zwei Spalten,
/// Handy untereinander mit Umschalter Verlauf / Wiederkehrend.
class UebersichtScreen extends ConsumerStatefulWidget {
  const UebersichtScreen({
    super.key,
    this.aufgabeOeffnen,
    this.neueWiederkehrend,
    this.zurueckholen,
  });

  /// Von der App hereingereicht, weil Features sich nicht importieren.
  final Future<void> Function(BuildContext, Aufgabe, Termin)? aufgabeOeffnen;
  final Future<void> Function(BuildContext)? neueWiederkehrend;
  final Future<void> Function(BuildContext, VerlaufEintrag)? zurueckholen;

  @override
  ConsumerState<UebersichtScreen> createState() => _UebersichtScreenState();
}

class _UebersichtScreenState extends ConsumerState<UebersichtScreen> {
  var _liste = _Handyliste.verlauf;

  Widget _verlauf(BuildContext context) => VerlaufListe(
    onEintrag: (e) => showVerlaufEintrag(context, e),
    onZurueckholen: (e) => widget.zurueckholen?.call(context, e),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eltern = ref.watch(modusProvider) == Modus.eltern;
    // Der Titel darf nie gekürzt werden (#69); die Knöpfe stehen in actions.
    return Scaffold(
      appBar: AppBar(
        // Zurück geht der Home-Knopf (Canvas); der Pfeil nähme dem Titel 56 px.
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: Row(
          children: [
            Flexible(
              child: Text(
                l10n.uebersichtTitle,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.calendar_month_rounded),
              tooltip: l10n.kalenderTitle,
              onPressed: () => context.goNamed(AppRoute.kalender.name),
            ),
          ],
        ),
        actions: [
          if (eltern)
            IconButton(
              icon: const Icon(Icons.insights_rounded),
              tooltip: l10n.statistikTitle,
              onPressed: () => context.goNamed(AppRoute.statistik.name),
            ),
          if (eltern)
            IconButton(
              icon: const Icon(Icons.group_rounded),
              tooltip: l10n.nutzerTitle,
              onPressed: () => context.goNamed(AppRoute.nutzer.name),
            ),
          IconButton(
            icon: const Icon(Icons.home_rounded),
            tooltip: l10n.homeTitle,
            onPressed: () => context.goNamed(AppRoute.home.name),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, box) {
          final wiederkehrend = WiederkehrendListe(
            aufgabeOeffnen: widget.aufgabeOeffnen,
            neueWiederkehrend: widget.neueWiederkehrend,
          );
          if (box.maxWidth >= AppSpacing.tabletMinWidth) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _Scroll(children: [wiederkehrend])),
                Expanded(
                  child: _Scroll(
                    children: [
                      const PunkteGrafik(),
                      const _GutscheineKachel(),
                      _verlauf(context),
                    ],
                  ),
                ),
              ],
            );
          }
          return _Scroll(
            children: [
              const PunkteGrafik(),
              const _GutscheineKachel(),
              Center(
                child: SegmentSchalter<_Handyliste>(
                  optionen: {
                    _Handyliste.verlauf: l10n.uebersichtVerlauf,
                    _Handyliste.wiederkehrend: l10n.uebersichtWiederkehrend,
                  },
                  gewaehlt: _liste,
                  onGewaehlt: (l) => setState(() => _liste = l),
                ),
              ),
              if (_liste == _Handyliste.verlauf)
                _verlauf(context)
              else
                wiederkehrend,
            ],
          );
        },
      ),
    );
  }
}

class _Scroll extends StatelessWidget {
  const _Scroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Column(spacing: AppSpacing.lg, children: children),
  );
}

class _GutscheineKachel extends StatelessWidget {
  const _GutscheineKachel();

  @override
  Widget build(BuildContext context) {
    final farben = Theme.of(context).colorScheme;
    final text = context.l10n.uebersichtGutscheineEinloesen;
    return Card(
      margin: EdgeInsets.zero,
      color: farben.secondaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.goNamed(AppRoute.gutscheine.name),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Icon(
                Icons.confirmation_number_rounded,
                color: farben.onSecondaryContainer,
              ),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: farben.onSecondaryContainer,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: farben.onSecondaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
