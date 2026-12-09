import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../application/verpasst_provider.dart';

/// Hellroter Hinweis „N verpasste Aufgaben“ unter dem Kopf; nur bei mindestens einer.
class VerpasstStreifen extends ConsumerWidget {
  const VerpasstStreifen({super.key, required this.handy, required this.onTap});

  final bool handy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anzahl = ref.watch(verpassteProvider)?.length ?? 0;
    if (anzahl == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Material(
          color: farben.errorContainer,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: handy ? AppSpacing.sm : AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.verpasstTitel(anzahl),
                    style:
                        (handy
                                ? theme.textTheme.labelMedium
                                : theme.textTheme.labelLarge)
                            ?.copyWith(color: farben.onErrorContainer),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: farben.onErrorContainer,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
