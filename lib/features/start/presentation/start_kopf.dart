import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/punkte_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/person_avatar.dart';

// Maß aus V2Start: Kreis 34.
const _kreis = 17.0;

/// Wochentag, Datum, Kalender-Knopf und Punktestand.
class StartKopf extends ConsumerWidget {
  const StartKopf({super.key, required this.heute});

  final DateTime heute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final farben = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final members = ref.watch(membersProvider).value ?? const [];
    final stand = ref.watch(punktestandProvider).value ?? const {};
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      // Schrumpft statt mitten im Wort umzubrechen.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          DateFormat.EEEE(locale).format(heute),
                          style: text.headlineSmall?.copyWith(
                            color: farben.primary,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_month_rounded),
                      tooltip: l10n.kalenderTitle,
                      onPressed: () => context.goNamed(AppRoute.kalender.name),
                    ),
                  ],
                ),
                Text(
                  DateFormat.yMMMMd(locale).format(heute),
                  style: text.bodyMedium?.copyWith(
                    color: farben.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ActionChip(
            backgroundColor: farben.surfaceContainerLowest,
            tooltip: l10n.uebersichtTitle,
            onPressed: () => context.goNamed(AppRoute.uebersicht.name),
            label: Wrap(
              spacing: AppSpacing.md,
              children: [
                for (final m in members)
                  Semantics(
                    label: l10n.startPunkteLabel(m.name, stand[m.userId] ?? 0),
                    excludeSemantics: true,
                    container: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.xs,
                      children: [
                        PersonAvatar(member: m, radius: _kreis),
                        Text('${stand[m.userId] ?? 0}', style: text.labelLarge),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
