import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../application/theme_presets_provider.dart';
import '../domain/theme_preset.dart';
import 'widgets/theme_preset_dialog.dart';

class ThemesScreen extends ConsumerWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(themePresetsProvider);
    final notifier = ref.read(themePresetsProvider.notifier);

    Future<void> create() async {
      final result = await ThemePresetDialog.show(context);
      if (result != null) await notifier.add(result.name, result.seed);
    }

    Future<void> edit(ThemePreset preset) async {
      final result = await ThemePresetDialog.show(context, initial: preset);
      if (result != null) {
        await notifier.update(
          preset.copyWith(name: result.name, seed: result.seed),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.themesTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            for (final preset in state.presets)
              ListTile(
                leading: CircleAvatar(backgroundColor: preset.seed),
                title: Text(
                  preset.isDefault ? l10n.themeDefaultName : preset.name,
                ),
                selected: preset.id == state.activeId,
                onTap: () => notifier.select(preset.id),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (preset.id == state.activeId) const Icon(Icons.check),
                    if (!preset.isDefault) ...[
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: l10n.themeEdit,
                        onPressed: () => edit(preset),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.themeDelete,
                        onPressed: () => notifier.remove(preset.id),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l10n.themeNew),
              onPressed: create,
            ),
          ],
        ),
      ),
    );
  }
}
