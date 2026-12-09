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
                return ChoiceChip(
                  key: key,
                  tooltip: name,
                  avatar: farbe == null
                      ? null
                      : CircleAvatar(backgroundColor: farbe),
                  // Am Handy nur das Zeichen, der Name steht im Tooltip.
                  label: handy
                      ? (m == null
                            ? const Icon(Icons.group_rounded)
                            : Text(m.zeichen))
                      : Text(name),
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
