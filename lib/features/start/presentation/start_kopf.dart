import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/punkte_provider.dart';
import '../../../core/theme/theme.dart';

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
                      child: Text(
                        DateFormat.EEEE(locale).format(heute),
                        style: text.headlineSmall?.copyWith(
                          color: farben.primary,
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
          Tooltip(
            message: l10n.uebersichtTitle,
            child: Material(
              color: farben.surfaceContainerHigh,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => context.goNamed(AppRoute.uebersicht.name),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Wrap(
                    spacing: AppSpacing.md,
                    children: [
                      for (final m in members)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: AppSpacing.xs,
                          children: [
                            Text(m.zeichen),
                            Text(
                              '${stand[m.userId] ?? 0}',
                              style: text.labelLarge,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
