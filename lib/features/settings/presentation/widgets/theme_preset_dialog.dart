import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/theme_preset.dart';
import 'color_swatch_picker.dart';
import 'theme_preview.dart';

/// Dialog für Name und Design-Optionen, zum Anlegen und Bearbeiten.
class ThemePresetDialog extends StatefulWidget {
  const ThemePresetDialog({super.key, this.initial});

  final ThemePreset? initial;

  static Future<({String name, ThemeSpec spec})?> show(
    BuildContext context, {
    ThemePreset? initial,
  }) => showDialog<({String name, ThemeSpec spec})>(
    context: context,
    builder: (context) => ThemePresetDialog(initial: initial),
  );

  @override
  State<ThemePresetDialog> createState() => _ThemePresetDialogState();
}

class _ThemePresetDialogState extends State<ThemePresetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  late ThemeSpec _spec = widget.initial?.spec ?? ThemeSpec.standard;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (name: _nameController.text.trim(), spec: _spec));
  }

  void _toggleAccent(bool enabled) => setState(
    () => _spec = enabled
        ? _spec.copyWith(accent: _spec.seed)
        : _spec.copyWith(clearAccent: true),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = _spec.accent;

    // Das Namensfeld liegt im Titel, also außerhalb des Scrollbereichs: Ein
    // fokussiertes Textfeld im Scrollbereich zieht den Inhalt zu sich zurück,
    // sobald es den Cursor sichtbar machen will. So bleibt der Name außerdem
    // beim Scrollen durch die Optionen sichtbar.
    return Form(
      key: _formKey,
      child: AlertDialog(
        title: TextFormField(
          controller: _nameController,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.themeNameHint),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.themeNameRequired : null,
        ),
        content: SingleChildScrollView(
          child: SizedBox(
            width: AppSpacing.formMaxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ColorSwatchPicker(
                  value: _spec.seed,
                  onChanged: (color) =>
                      setState(() => _spec = _spec.copyWith(seed: color)),
                ),
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  title: Text(l10n.themeAccentColor),
                  contentPadding: EdgeInsets.zero,
                  value: accent != null,
                  onChanged: _toggleAccent,
                ),
                if (accent != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ColorSwatchPicker(
                    value: accent,
                    onChanged: (color) =>
                        setState(() => _spec = _spec.copyWith(accent: color)),
                  ),
                ],
                _OptionGroup<ThemeRadius>(
                  title: l10n.themeRadiusLabel,
                  values: ThemeRadius.values,
                  selected: _spec.radius,
                  label: (v) => switch (v) {
                    ThemeRadius.square => l10n.themeRadiusSquare,
                    ThemeRadius.small => l10n.themeRadiusSmall,
                    ThemeRadius.medium => l10n.themeRadiusMedium,
                    ThemeRadius.large => l10n.themeRadiusLarge,
                  },
                  onSelected: (v) =>
                      setState(() => _spec = _spec.copyWith(radius: v)),
                ),
                _OptionGroup<ThemeVariant>(
                  title: l10n.themeVariantLabel,
                  values: ThemeVariant.values,
                  selected: _spec.variant,
                  label: (v) => switch (v) {
                    ThemeVariant.classic => l10n.themeVariantClassic,
                    ThemeVariant.vibrant => l10n.themeVariantVibrant,
                    ThemeVariant.expressive => l10n.themeVariantExpressive,
                    ThemeVariant.neutral => l10n.themeVariantNeutral,
                    ThemeVariant.monochrome => l10n.themeVariantMonochrome,
                  },
                  onSelected: (v) =>
                      setState(() => _spec = _spec.copyWith(variant: v)),
                ),
                _OptionGroup<ThemeContrast>(
                  title: l10n.themeContrastLabel,
                  values: ThemeContrast.values,
                  selected: _spec.contrast,
                  label: (v) => switch (v) {
                    ThemeContrast.normal => l10n.themeContrastNormal,
                    ThemeContrast.medium => l10n.themeContrastMedium,
                    ThemeContrast.high => l10n.themeContrastHigh,
                  },
                  onSelected: (v) =>
                      setState(() => _spec = _spec.copyWith(contrast: v)),
                ),
                _OptionGroup<ThemeDensity>(
                  title: l10n.themeDensityLabel,
                  values: ThemeDensity.values,
                  selected: _spec.density,
                  label: (v) => switch (v) {
                    ThemeDensity.compact => l10n.themeDensityCompact,
                    ThemeDensity.standard => l10n.themeDensityStandard,
                    ThemeDensity.comfortable => l10n.themeDensityComfortable,
                  },
                  onSelected: (v) =>
                      setState(() => _spec = _spec.copyWith(density: v)),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.themePreview,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                ThemePreview(spec: _spec),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
          SizedBox(
            width: AppSpacing.tileActionWidth,
            child: FilledButton(onPressed: _save, child: Text(l10n.themeSave)),
          ),
        ],
      ),
    );
  }
}

class _OptionGroup<T> extends StatelessWidget {
  const _OptionGroup({
    required this.title,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final value in values)
              ChoiceChip(
                label: Text(label(value)),
                selected: value == selected,
                onSelected: (_) => onSelected(value),
              ),
          ],
        ),
      ],
    );
  }
}
