import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.settingsTooltip,
            onPressed: () => context.goNamed(AppRoute.settings.name),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(l10n.demoHeadline, style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.demoBody, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(l10n.demoCard),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(decoration: InputDecoration(hintText: l10n.demoInputHint)),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: () {}, child: Text(l10n.demoPrimary)),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(onPressed: () {}, child: Text(l10n.demoSecondary)),
        ],
      ),
    );
  }
}
