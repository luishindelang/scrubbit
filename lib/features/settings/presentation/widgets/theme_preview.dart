import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';

/// Zeigt für jede Farbrolle und jeden Regler aus [spec] ein Element, an dem
/// die Änderung sichtbar wird.
class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.spec});

  final ThemeSpec spec;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = AppTheme.fromSpec(spec, Theme.of(context).brightness);
    final scheme = theme.colorScheme;

    return Theme(
      data: theme,
      // Die Vorschau bringt ihren eigenen Hintergrund mit, sonst sieht man
      // die Rolle "Hintergrund" nie: Sie läge auf der Fläche der Seite.
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.themePreview, style: theme.textTheme.titleMedium),
              Text(l10n.themePreviewBody, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {},
                      child: Text(l10n.themePreviewPrimary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () {},
                      child: Text(l10n.themePreviewSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: Text(l10n.themeSection),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Ohne eigenen heroTag fliegt der Vorschau-FAB beim
                  // Seitenwechsel per Hero-Animation zum FAB der Zielseite.
                  Expanded(
                    // Runder FAB: Der lange Text passte nicht hinein (#57).
                    child: Align(
                      child: FloatingActionButton(
                        onPressed: () {},
                        heroTag: null,
                        tooltip: l10n.themePreviewTertiary,
                        child: const Icon(Icons.add),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  Chip(label: Text(l10n.themePreview)),
                  ChoiceChip(
                    label: Text(l10n.themePreview),
                    selected: true,
                    onSelected: (_) {},
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                decoration: InputDecoration(
                  hintText: l10n.themePreview,
                  errorText: l10n.themePreviewError,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.palette_outlined),
                      title: Text(l10n.themePreview),
                      subtitle: Text(l10n.themePreviewSubtitle),
                      trailing: Switch(value: true, onChanged: (_) {}),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: LinearProgressIndicator(value: 0.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
