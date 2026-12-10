import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

const _grau = ColorFilter.matrix([
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0,
  0.33, 0.33, 0.33, 0, 0,
  0, 0, 0, 1, 0,
]);

/// Ein Gutschein als Ticket; [guthaben] null = Vorschau ohne Knopf, sonst grau mit Schloss, wenn es nicht reicht.
class GutscheinTicket extends StatelessWidget {
  const GutscheinTicket({
    super.key,
    required this.emoji,
    required this.titel,
    required this.kosten,
    required this.farbe,
    this.guthaben,
    this.onEinloesen,
    this.onBearbeiten,
  });

  final String emoji;
  final String titel;
  final int kosten;

  /// Hex ohne `#`.
  final String farbe;
  final int? guthaben;
  final VoidCallback? onEinloesen;

  /// Zeigt den Stift; nur Eltern.
  final VoidCallback? onBearbeiten;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final oben = parseHexColor(farbe) ?? scheme.primaryContainer;
    final fehlt = guthaben == null ? 0 : kosten - guthaben!;
    final kannEinloesen = guthaben != null && fehlt <= 0;
    final ticket = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: oben,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.md,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 36)),
                    Expanded(
                      child: Text(
                        titel,
                        style: text.titleMedium?.copyWith(
                          color: onDataColor(oben),
                        ),
                      ),
                    ),
                    if (onBearbeiten != null)
                      InkResponse(
                        onTap: onBearbeiten,
                        child: Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: onDataColor(oben).withAlpha(100),
                          semanticLabel: l10n.gutscheineBearbeiten,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            height: 56,
            color: scheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.xs,
              children: [
                Icon(
                  Icons.stars_rounded,
                  size: 21,
                  color: context.extraColors[ExtraName.star],
                ),
                Text('$kosten', style: text.titleLarge),
                const Spacer(),
                if (kannEinloesen)
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.secondaryContainer,
                      shape: const StadiumBorder(),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      child: Text(
                        l10n.gutscheinEinloesen,
                        style: text.labelLarge?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  )
                else if (guthaben != null) ...[
                  const Icon(Icons.lock_outline_rounded, size: 16),
                  Text(l10n.gutscheinFehlen(fehlt), style: text.labelMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return SizedBox(
      height: 150,
      child: guthaben == null
          ? ticket
          : kannEinloesen
          ? InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: onEinloesen,
              child: ticket,
            )
          : Opacity(
              opacity: 0.6,
              child: ColorFiltered(colorFilter: _grau, child: ticket),
            ),
    );
  }
}
