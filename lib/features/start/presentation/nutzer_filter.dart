import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../application/start_filter_provider.dart';

/// Eine Person wählen oder Alle; am Tablet als Chips, am Handy als Kreise.
class NutzerFilter extends ConsumerWidget {
  const NutzerFilter({super.key, required this.handy});

  final bool handy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final farben = Theme.of(context).colorScheme;
    final members = ref.watch(membersProvider).value ?? const [];
    final gewaehlt = ref.watch(startFilterProvider);
    final filter = ref.read(startFilterProvider.notifier);

    // null steht für Alle.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          for (final m in [null, ...members])
            Builder(
              builder: (context) {
                final id = m?.userId;
                final name = m?.name ?? l10n.startFilterAlle;
                final farbe = m == null
                    ? null
                    : parseHexColor(m.farbe) ?? farben.primary;
                final key = ValueKey('filter-${id ?? 'alle'}');
                if (handy) {
                  return _PersonKreis(
                    key: key,
                    name: name,
                    farbe: farbe,
                    zeichen: m?.zeichen,
                    gewaehlt: gewaehlt == id,
                    onTap: () => filter.waehlen(id),
                  );
                }
                return ChoiceChip(
                  key: key,
                  tooltip: name,
                  avatar: farbe == null
                      ? null
                      : CircleAvatar(backgroundColor: farbe),
                  label: Text(name),
                  selected: gewaehlt == id,
                  onSelected: (_) => filter.waehlen(id),
                );
              },
            ),
        ],
      ),
    );
  }
}

// Maße aus V2HandyStart: Kreis 32, Ring 2 mit 2 Abstand.
const _kreis = 32.0;
const _ring = 2.0;

/// Runder Personen-Knopf am Handy (V2HandyStart); Alle hat kein [zeichen].
class _PersonKreis extends StatelessWidget {
  const _PersonKreis({
    super.key,
    required this.name,
    required this.farbe,
    required this.zeichen,
    required this.gewaehlt,
    required this.onTap,
  });

  final String name;
  final Color? farbe;
  final String? zeichen;
  final bool gewaehlt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final farben = Theme.of(context).colorScheme;
    final grund = farbe ?? farben.surfaceContainerLowest;
    return Tooltip(
      message: name,
      child: Semantics(
        button: true,
        selected: gewaehlt,
        label: name,
        excludeSemantics: true,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: gewaehlt ? farben.primary : Colors.transparent,
              width: _ring,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_ring),
            child: Material(
              color: grund,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox.square(
                  dimension: _kreis,
                  child: Center(
                    child: zeichen == null
                        ? Icon(
                            Icons.group_rounded,
                            size: AppSpacing.lg + AppSpacing.xs,
                            color: farben.primary,
                          )
                        : Text(
                            zeichen!,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: onDataColor(grund)),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
