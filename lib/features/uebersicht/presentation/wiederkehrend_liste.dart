import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/aufgaben/rhythmus_text.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/aufgaben/verschiebungen_provider.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/erledigungen/erledigungen_provider.dart';
import '../../../core/kategorien/kategorien_dialog.dart';
import '../../../core/kategorien/kategorien_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/aufgaben_karte.dart';

/// Alle wiederkehrenden Aufgaben nach Kategorie, mit Suche und Filter.
/// Keine eigene Scroll-Fläche: das Gerüst scrollt.
class WiederkehrendListe extends ConsumerStatefulWidget {
  const WiederkehrendListe({
    super.key,
    this.aufgabeOeffnen,
    this.neueWiederkehrend,
  });

  final Future<void> Function(BuildContext, Aufgabe, Termin)? aufgabeOeffnen;
  final Future<void> Function(BuildContext)? neueWiederkehrend;

  @override
  ConsumerState<WiederkehrendListe> createState() => _WiederkehrendListeState();
}

class _WiederkehrendListeState extends ConsumerState<WiederkehrendListe> {
  final _suche = TextEditingController();
  String? _kategorieId;

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final eltern = ref.watch(modusProvider) == Modus.eltern;
    final aufgaben = ref.watch(aufgabenProvider);
    final alle = [
      for (final a in aufgaben.value ?? const <Aufgabe>[])
        if (a.art == Art.wiederkehrend && !a.geloescht) a,
    ];
    final kategorien = ref.watch(kategorienProvider).value ?? const [];
    final suche = _suche.text.trim().toLowerCase();
    final sichtbar = [
      for (final a in alle)
        if ((_kategorieId == null || a.kategorieId == _kategorieId) &&
            a.titel.toLowerCase().contains(suche))
          a,
    ]..sort((a, b) => a.titel.toLowerCase().compareTo(b.titel.toLowerCase()));

    final gruppen = <(String, List<Aufgabe>)>[
      for (final k in kategorien)
        (
          '${k.emoji} ${k.name}',
          [
            for (final a in sichtbar)
              if (a.kategorieId == k.id) a,
          ],
        ),
      (
        l10n.uebersichtOhneKategorie,
        [
          for (final a in sichtbar)
            if (!kategorien.any((k) => k.id == a.kategorieId)) a,
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  Flexible(
                    child: Text(
                      l10n.uebersichtWiederkehrend,
                      style: text.titleLarge,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                  Text('${alle.length}', style: text.titleMedium),
                ],
              ),
            ),
            if (eltern && widget.neueWiederkehrend != null)
              IconButton.filledTonal(
                tooltip: l10n.uebersichtNeuWiederkehrend,
                icon: const Icon(Icons.add_rounded),
                onPressed: () => widget.neueWiederkehrend!(context),
              ),
          ],
        ),
        TextField(
          controller: _suche,
          onChanged: (_) => setState(() => _kategorieId = null),
          decoration: InputDecoration(
            hintText: l10n.uebersichtSuche,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _suche.text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.uebersichtSucheLeeren,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(_suche.clear),
                  ),
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: Text(l10n.startFilterAlle),
              selected: _kategorieId == null,
              onSelected: (_) => setState(() => _kategorieId = null),
            ),
            for (final k in kategorien)
              ChoiceChip(
                label: Text('${k.emoji} ${k.name}'),
                selected: _kategorieId == k.id,
                onSelected: (_) => setState(() => _kategorieId = k.id),
              ),
            if (eltern)
              ActionChip(
                avatar: const Icon(Icons.edit_rounded),
                label: Text(l10n.kategorienTitle),
                onPressed: () => showKategorien(context),
              ),
          ],
        ),
        if (aufgaben.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (aufgaben.hasError)
          Text(mapException(aufgaben.error!).text(l10n))
        else if (sichtbar.isEmpty)
          Text(l10n.uebersichtLeer)
        else
          for (final (titel, liste) in gruppen)
            if (liste.isNotEmpty) ...[
              Text(titel, style: text.titleMedium),
              for (final a in liste) _karte(context, a),
            ],
      ],
    );
  }

  Widget _karte(BuildContext context, Aufgabe a) {
    final l10n = context.l10n;
    final farben = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final members = ref.watch(membersProvider).value ?? const [];
    String zeit(TimeOfDay t) => MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(t, alwaysUse24HourFormat: true);
    final von = a.uhrzeitVon;
    final bis = a.uhrzeitBis;
    final uhr = von != null
        ? (bis == null
              ? l10n.startUhr(zeit(von))
              : l10n.startUhrBis(zeit(von), zeit(bis)))
        : (bis == null ? null : l10n.startBisUhr(zeit(bis)));
    return AufgabenKarte(
      titel: a.titel,
      emoji: a.emoji,
      nutzer: [
        for (final m in members)
          if (a.nutzer.isEmpty || a.nutzer.contains(m.userId))
            (name: m.name, farbe: parseHexColor(m.farbe) ?? farben.primary),
      ],
      notiz: a.notiz?.isNotEmpty ?? false,
      wichtig: a.wichtig,
      pillen: [
        (icon: Icons.repeat_rounded, text: rhythmusText(l10n, a, locale)),
        if (uhr != null) (icon: Icons.schedule_rounded, text: uhr),
      ],
      handy: MediaQuery.sizeOf(context).width < AppSpacing.tabletMinWidth,
      onTap: widget.aufgabeOeffnen == null
          ? null
          : () => widget.aufgabeOeffnen!(context, a, _termin(a)),
    );
  }

  /// Nächster Termin; ohne Anstehendes zählt die Aufgabe als „Monat“.
  Termin _termin(Aufgabe a) =>
      terminFuer(
        a,
        ref.read(uhrProvider)(),
        verschiebungen: ref.read(verschiebungenProvider).value ?? const [],
        erledigungen: ref.read(erledigungenProvider).value ?? const [],
      ) ??
      const Termin(spalte: Spalte.monat);
}
