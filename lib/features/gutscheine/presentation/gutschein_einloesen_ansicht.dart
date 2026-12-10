import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/person_avatar.dart';

/// Inhalt des Einlöse-Dialogs: Gutschein-Karte, Guthaben vorher → nachher, Knöpfe.
class GutscheinEinloesenAnsicht extends StatelessWidget {
  const GutscheinEinloesenAnsicht({
    super.key,
    required this.titel,
    required this.emoji,
    required this.farbe,
    required this.preis,
    required this.person,
    required this.guthaben,
    required this.onEinloesen,
    required this.onAbbrechen,
    this.laeuft = false,
  });

  final String titel;
  final String emoji;
  final Color farbe;
  final int preis;
  final Member person;
  final int guthaben;
  final VoidCallback onEinloesen;
  final VoidCallback onAbbrechen;
  final bool laeuft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stern = Icon(
      Icons.stars_rounded,
      color: context.extraColors[ExtraName.star],
    );
    final reicht = guthaben >= preis;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            context.l10n.gutscheinEinloesenTitel,
            style: theme.textTheme.titleSmall,
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: farbe,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: onDataColor(farbe)),
              textAlign: TextAlign.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.md,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 64)),
                  Text(titel, style: theme.textTheme.headlineMedium),
                  Chip(
                    avatar: stern,
                    label: Text('$preis'),
                    backgroundColor: theme.colorScheme.surface,
                    labelStyle: theme.textTheme.titleLarge,
                    side: BorderSide.none,
                  ),
                ],
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  PersonAvatar(member: person, radius: 20),
                  Expanded(
                    child: Text(
                      person.name,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  stern,
                  Text(
                    '$guthaben',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Icon(Icons.arrow_forward),
                  Text(
                    '${guthaben - preis}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: TextButton(
                  onPressed: onAbbrechen,
                  child: Text(context.l10n.gutscheinEinloesenAbbrechen),
                ),
              ),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: reicht && !laeuft ? onEinloesen : null,
                  icon: const Icon(Icons.confirmation_number_rounded),
                  label: Text(context.l10n.gutscheinEinloesenKnopf),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
