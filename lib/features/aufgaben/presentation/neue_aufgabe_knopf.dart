import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import 'aufgabe_formular.dart';

/// Öffnet das Formular für eine neue Aufgabe, nur im Eltern-Modus.
class NeueAufgabeKnopf extends ConsumerWidget {
  const NeueAufgabeKnopf({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(modusProvider) == Modus.kind) return const SizedBox.shrink();
    return FloatingActionButton.large(
      tooltip: context.l10n.aufgabeNeu,
      onPressed: () => showAufgabeFormular(context),
      child: const Icon(Icons.add_rounded),
    );
  }
}
