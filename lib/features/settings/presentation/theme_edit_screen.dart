import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../application/theme_presets_provider.dart';
import '../domain/theme_preset.dart';
import 'widgets/color_row.dart';
import 'widgets/theme_preview.dart';

/// Editor für ein Design; ohne [presetId] wird ein neues angelegt.
class ThemeEditScreen extends ConsumerStatefulWidget {
  const ThemeEditScreen({super.key, this.presetId});

  final String? presetId;

  @override
  ConsumerState<ThemeEditScreen> createState() => _ThemeEditScreenState();
}

class _ThemeEditScreenState extends ConsumerState<ThemeEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late ThemeSpec _spec;
  ThemePreset? _existing;

  @override
  void initState() {
    super.initState();
    final presets = ref.read(themePresetsProvider).presets;
    _existing = presets
        .where((p) => p.id == widget.presetId && !p.isDefault)
        .firstOrNull;
    _nameController = TextEditingController(text: _existing?.name ?? '');
    _spec = _existing?.spec ?? ThemeSpec.standard;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _update(ThemeSpec Function(ThemeSpec) change) =>
      setState(() => _spec = change(_spec));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(themePresetsProvider.notifier);
    final name = _nameController.text.trim();
    final existing = _existing;
    if (existing == null) {
      await notifier.add(name, _spec);
    } else {
      await notifier.update(existing.copyWith(name: name, spec: _spec));
    }
    if (mounted) context.goNamed(AppRoute.themes.name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final derived = AppTheme.fromSpec(
      _spec,
      Theme.of(context).brightness,
    ).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.themeEditTitle),
        actions: [TextButton(onPressed: _save, child: Text(l10n.themeSave))],
      ),
      body: ContentWidth(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ThemePreview(spec: _spec),
              ),
              Expanded(
                // Ein einziges Kind statt lazy gebauter Einträge: So bleibt
                // der Formular-Zustand (Name) beim Scrollen erhalten und
                // `validate()` sieht das Feld auch, wenn es oben raus ist.
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: l10n.themeNameHint,
                          ),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? l10n.themeNameRequired
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SectionTitle(l10n.themeColorsSection),
                        ColorRow(
                          label: l10n.themeColorSeed,
                          value: null,
                          derived: _spec.seed,
                          onChanged: (c) => _update((s) => s.copyWith(seed: c)),
                        ),
                        for (final role in ThemeColorRole.values)
                          ColorRow(
                            label: _roleLabel(l10n, role),
                            value: _spec.colorFor(role),
                            derived: _derivedColor(derived, role),
                            onChanged: (c) =>
                                _update((s) => _withRole(s, role, c)),
                            onReset: () =>
                                _update((s) => s.copyWith(clear: {role})),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        _SliderRow(
                          label: l10n.themeRadiusLabel,
                          valueLabel: l10n.themeRadiusPercent(
                            (_spec.radius * 100).round(),
                          ),
                          value: _spec.radius,
                          onChanged: (v) =>
                              _update((s) => s.copyWith(radius: v)),
                        ),
                        _SectionTitle(l10n.themeContrastLabel),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final contrast in ThemeContrast.values)
                              ChoiceChip(
                                label: Text(_contrastLabel(l10n, contrast)),
                                selected: contrast == _spec.contrast,
                                onSelected: (_) => _update(
                                  (s) => s.copyWith(contrast: contrast),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SliderRow(
                          label: l10n.themeDensityLabel,
                          value: _spec.density,
                          onChanged: (v) =>
                              _update((s) => s.copyWith(density: v)),
                        ),
                        ExpansionTile(
                          title: Text(l10n.themeFineTuning),
                          children: [
                            _SliderRow(
                              label: l10n.themePaddingButtons,
                              value: _spec.buttonPadding,
                              onChanged: (v) =>
                                  _update((s) => s.copyWith(buttonPadding: v)),
                            ),
                            _SliderRow(
                              label: l10n.themePaddingInputs,
                              value: _spec.inputPadding,
                              onChanged: (v) =>
                                  _update((s) => s.copyWith(inputPadding: v)),
                            ),
                            _SliderRow(
                              label: l10n.themePaddingLists,
                              value: _spec.listPadding,
                              onChanged: (v) =>
                                  _update((s) => s.copyWith(listPadding: v)),
                            ),
                          ],
                        ),
                        _SliderRow(
                          label: l10n.themeTextScale,
                          value: _spec.textScale,
                          min: 0.8,
                          max: 1.3,
                          onChanged: (v) =>
                              _update((s) => s.copyWith(textScale: v)),
                        ),
                        SwitchListTile(
                          title: Text(l10n.themeShadows),
                          value: _spec.shadows,
                          onChanged: (v) =>
                              _update((s) => s.copyWith(shadows: v)),
                        ),
                      ],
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

  static Color _derivedColor(ColorScheme scheme, ThemeColorRole role) =>
      switch (role) {
        ThemeColorRole.primary => scheme.primary,
        ThemeColorRole.secondary => scheme.secondary,
        ThemeColorRole.tertiary => scheme.tertiary,
        ThemeColorRole.surface => scheme.surface,
        ThemeColorRole.error => scheme.error,
      };

  static ThemeSpec _withRole(ThemeSpec spec, ThemeColorRole role, Color c) =>
      switch (role) {
        ThemeColorRole.primary => spec.copyWith(primary: c),
        ThemeColorRole.secondary => spec.copyWith(secondary: c),
        ThemeColorRole.tertiary => spec.copyWith(tertiary: c),
        ThemeColorRole.surface => spec.copyWith(surface: c),
        ThemeColorRole.error => spec.copyWith(error: c),
      };

  static String _roleLabel(AppLocalizations l10n, ThemeColorRole role) =>
      switch (role) {
        ThemeColorRole.primary => l10n.themeColorPrimary,
        ThemeColorRole.secondary => l10n.themeColorSecondary,
        ThemeColorRole.tertiary => l10n.themeColorTertiary,
        ThemeColorRole.surface => l10n.themeColorSurface,
        ThemeColorRole.error => l10n.themeColorError,
      };

  static String _contrastLabel(AppLocalizations l10n, ThemeContrast c) =>
      switch (c) {
        ThemeContrast.normal => l10n.themeContrastNormal,
        ThemeContrast.medium => l10n.themeContrastMedium,
        ThemeContrast.high => l10n.themeContrastHigh,
      };
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.valueLabel,
    this.min = 0,
    this.max = 1,
  });

  final String label;
  final String? valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: style),
            if (valueLabel != null) Text(valueLabel!, style: style),
          ],
        ),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
