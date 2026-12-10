import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../application/kalender_provider.dart';

/// Zeigt die gefilterte Aufgabe; das Kreuz hebt den Filter auf.
class KalenderAufgabeChip extends ConsumerWidget {
  const KalenderAufgabeChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aufgabe = ref.watch(kalenderAufgabeProvider);
    if (aufgabe == null) return const SizedBox.shrink();

    return InputChip(
      label: Text('${aufgabe.emoji} ${aufgabe.titel}'),
      deleteButtonTooltipMessage: context.l10n.kalenderFilterAufheben,
      onDeleted: () {
        ref.read(kalenderProvider.notifier).aufgabeWaehlen(null);
        // Ohne Parameter, sonst setzt ein Rebuild den Filter aus der URL wieder.
        context.goNamed(AppRoute.kalender.name);
      },
    );
  }
}
