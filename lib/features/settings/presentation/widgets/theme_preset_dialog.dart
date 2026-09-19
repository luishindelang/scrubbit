import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/theme_preset.dart';
import 'color_swatch_picker.dart';

/// Dialog für Name und Farbe eines Designs, zum Anlegen und Bearbeiten.
class ThemePresetDialog extends StatefulWidget {
  const ThemePresetDialog({super.key, this.initial});

  final ThemePreset? initial;

  static Future<({String name, Color seed})?> show(
    BuildContext context, {
    ThemePreset? initial,
  }) => showDialog<({String name, Color seed})>(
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
  late Color _seed = widget.initial?.seed ?? AppTheme.seedColor;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (name: _nameController.text.trim(), seed: _seed));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      content: SingleChildScrollView(
        child: SizedBox(
          width: AppSpacing.formMaxWidth,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  decoration: InputDecoration(hintText: l10n.themeNameHint),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l10n.themeNameRequired : null,
                ),
                const SizedBox(height: AppSpacing.md),
                ColorSwatchPicker(
                  value: _seed,
                  onChanged: (color) => setState(() => _seed = color),
                ),
              ],
            ),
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
    );
  }
}
