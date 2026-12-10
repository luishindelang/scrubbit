import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/neuigkeiten/neuigkeit.dart';
import '../../../core/neuigkeiten/neuigkeiten_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_flaeche.dart';
import '../domain/neuigkeiten_gruppen.dart';

/// Öffnet die Glocke: Neuigkeiten zu Aufgaben, Handy als Sheet, sonst als Leiste.
Future<void> showNeuigkeiten(BuildContext context) =>
    zeigeFlaeche<void>(context, const NeuigkeitenFenster());

class NeuigkeitenFenster extends ConsumerWidget {
  const NeuigkeitenFenster({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final neuigkeiten = ref.watch(neuigkeitenProvider);
    final liste = neuigkeiten.value ?? const <Neuigkeit>[];
    final ungelesen = ref.watch(ungeleseneProvider);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.startGlocke,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              TextButton(
                onPressed: ungelesen == 0
                    ? null
                    : () => _schreibe(
                        context,
                        () => ref
                            .read(neuigkeitenProvider.notifier)
                            .alleGelesen(),
                      ),
                child: Text(l10n.neuigkeitenAlleGelesen),
              ),
              IconButton(
                tooltip: l10n.commonClose,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          if (neuigkeiten.hasError && liste.isEmpty)
            Text(mapException(neuigkeiten.error!).text(l10n))
          else if (neuigkeiten.isLoading && liste.isEmpty)
            const Center(child: CircularProgressIndicator())
          else if (liste.isEmpty)
            Text(l10n.neuigkeitenLeer)
          else
            Flexible(child: _gruppen(context, ref, liste)),
        ],
      ),
    );
  }

  Widget _gruppen(BuildContext context, WidgetRef ref, List<Neuigkeit> liste) {
    final text = Theme.of(context).textTheme;
    final heute = DateUtils.dateOnly(ref.watch(uhrProvider)());
    return ListView(
      shrinkWrap: true,
      children: [
        for (final g in neuigkeitenNachTag(liste)) ...[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              _tagName(context, g.tag, heute),
              style: text.labelLarge,
            ),
          ),
          for (final n in g.eintraege)
            _Eintrag(
              neuigkeit: n,
              onTap: () => _schreibe(
                context,
                () => ref.read(neuigkeitenProvider.notifier).gelesen(n.id),
              ),
            ),
        ],
      ],
    );
  }

  String _tagName(BuildContext context, DateTime tag, DateTime heute) {
    final l10n = context.l10n;
    if (tag == heute) return l10n.startHeute;
    if (tag == DateUtils.addDaysToDate(heute, -1)) {
      return l10n.aufgabeZeitGestern;
    }
    return DateFormat.yMMMMEEEEd(
      Localizations.localeOf(context).toString(),
    ).format(tag);
  }

  Future<void> _schreibe(
    BuildContext context,
    Future<void> Function() aktion,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await aktion();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.text(l10n))));
    }
  }
}

class _Eintrag extends StatelessWidget {
  const _Eintrag({required this.neuigkeit, required this.onTap});

  final Neuigkeit neuigkeit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final farben = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (name, icon, farbe) = switch (neuigkeit.art) {
      NeuigkeitArt.jetztWichtig => (
        l10n.neuigkeitArtWichtig,
        Icons.priority_high_rounded,
        // Gelb auf der gelben Karte war im hellen Modus nicht lesbar.
        farben.onTertiaryContainer,
      ),
      NeuigkeitArt.geaendert => (
        l10n.neuigkeitArtGeaendert,
        Icons.edit_rounded,
        farben.primary,
      ),
      NeuigkeitArt.neueNotiz => (
        l10n.neuigkeitArtNotiz,
        Icons.sticky_note_2_rounded,
        farben.primary,
      ),
      NeuigkeitArt.nichtMitgemacht => (
        l10n.neuigkeitArtNichtMitgemacht,
        Icons.person_off_rounded,
        farben.error,
      ),
    };
    final titel = neuigkeit.titel;
    return Card(
      color: neuigkeit.art == NeuigkeitArt.jetztWichtig
          ? farben.tertiaryContainer
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: neuigkeit.gelesen ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              if (neuigkeit.emoji != null)
                Text(neuigkeit.emoji!, style: text.headlineSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: AppSpacing.xs,
                      children: [
                        Icon(
                          icon,
                          size: text.labelMedium?.fontSize,
                          color: farbe,
                        ),
                        Text(
                          name,
                          style: text.labelMedium?.copyWith(color: farbe),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      spacing: AppSpacing.sm,
                      children: [
                        if (titel != null)
                          Expanded(child: Text(titel, style: text.titleMedium))
                        else
                          const Spacer(),
                        Text(
                          DateFormat.Hm().format(neuigkeit.am),
                          style: text.labelMedium?.copyWith(
                            color: farben.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      neuigkeit.text,
                      style: text.bodyMedium?.copyWith(
                        color: farben.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!neuigkeit.gelesen)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: farben.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      l10n.neuigkeitNeu.toUpperCase(),
                      style: text.labelSmall?.copyWith(
                        color: farben.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
