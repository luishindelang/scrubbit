import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../application/household_provider.dart';
import 'widgets/join_or_create_view.dart';
import 'widgets/my_household_view.dart';

/// Alle eigenen Haushalte als Karten, darunter immer Anlegen/Beitreten.
class HouseholdScreen extends ConsumerWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final households = ref.watch(householdsProvider);

    // Fehler als SnackBar zeigen. Nur AppException hat einen Nutzer-Text;
    // bei ValidationException ist message ein Code, den die UI übersetzt.
    ref.listen(householdControllerProvider, (_, next) {
      final error = next.error;
      if (error is! AppException) return;
      final text = switch (error) {
        ValidationException(message: 'invalid_code') =>
          l10n.householdCodeInvalid,
        _ => error.message,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.householdTitle)),
      body: ContentWidth(
        child: households.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Text(
              error is AppException ? error.message : l10n.householdLoadError,
            ),
          ),
          data: (list) {
            final mine = ref.watch(myHouseholdsProvider);
            final others = [
              for (final h in list)
                if (!h.isMine) h,
            ];
            // Column statt ListView: alles wird gebaut, auch was erst nach
            // dem Scrollen sichtbar ist. Der Inhalt ist kurz, die Lazy-Liste
            // lohnt nicht.
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final h in mine) ...[
                    MyHouseholdView(household: h),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  JoinOrCreateView(households: others),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
