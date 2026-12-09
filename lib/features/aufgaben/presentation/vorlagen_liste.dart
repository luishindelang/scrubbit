import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../application/vorlagen_provider.dart';

/// Frühere Aufgaben zum Antippen, höchstens drei Zeilen hoch.
class VorlagenListe extends ConsumerWidget {
  const VorlagenListe({super.key, required this.suche, required this.onWaehle});

  final String suche;
  final ValueChanged<Aufgabe> onWaehle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = ref.watch(vorlagenProvider(suche)).value ?? const [];
    if (liste.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('vorlagen-liste'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          context.l10n.aufgabeVorlagenTitel,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        ConstrainedBox(
          // Drei Standard-ListTiles (je 56) sichtbar, der Rest scrollt.
          constraints: const BoxConstraints(maxHeight: 3 * 56),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final a in liste)
                ListTile(
                  key: ValueKey('vorlage-${a.titel}'),
                  leading: Text(a.emoji),
                  title: Text(a.titel),
                  onTap: () => onWaehle(a),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
