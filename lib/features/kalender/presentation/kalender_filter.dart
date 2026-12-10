import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/person_avatar.dart';
import '../application/kalender_provider.dart';

// Ring und Abstand der Personen-Kreise am Handy (V2HandyKalender).
const _ring = 2.0;

/// Eine Person wählen oder Alle; am Tablet als Chips, am Handy als Kreise.
class KalenderFilter extends ConsumerWidget {
  const KalenderFilter({super.key, required this.handy});

  final bool handy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider).value ?? const [];
    final gewaehlt = ref.watch(kalenderProvider.select((z) => z.nutzerId));
    final notifier = ref.read(kalenderProvider.notifier);
    final farben = Theme.of(context).colorScheme;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // null steht für Alle.
        for (final m in [null, ...members])
          if (!handy)
            ChoiceChip(
              avatar: m == null ? null : PersonAvatar(member: m),
              label: Text(m?.name ?? context.l10n.startFilterAlle),
              selected: gewaehlt == m?.userId,
              onSelected: (_) => notifier.nutzerWaehlen(m?.userId),
            )
          else
            Tooltip(
              message: m?.name ?? context.l10n.startFilterAlle,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => notifier.nutzerWaehlen(m?.userId),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: gewaehlt == m?.userId
                          ? farben.primary
                          : Colors.transparent,
                      width: _ring,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_ring),
                    child: m == null
                        ? CircleAvatar(
                            radius: AppSpacing.lg,
                            backgroundColor: farben.surfaceContainerLowest,
                            child: Icon(
                              Icons.group_rounded,
                              color: farben.primary,
                            ),
                          )
                        : PersonAvatar(member: m, radius: AppSpacing.lg),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
