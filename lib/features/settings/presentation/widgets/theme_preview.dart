import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';

/// Zeigt Knopf, Karte, Chip und Eingabefeld im Theme aus [spec].
class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.spec});

  final ThemeSpec spec;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Theme(
      data: AppTheme.fromSpec(spec, Theme.of(context).brightness),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {},
                      child: Text(l10n.themePreview),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: Text(l10n.themeSection),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Chip(label: Text(l10n.themePreview)),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                decoration: InputDecoration(hintText: l10n.themePreview),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
