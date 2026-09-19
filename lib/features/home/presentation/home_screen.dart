import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';

/// Demo-Seite. Zeigt die wichtigsten Widgets so, wie sie aus dem Theme kommen.
/// In einer echten App durch die eigene Startseite ersetzen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _switchOn = true;
  bool _chipSelected = false;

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
      body: ContentWidth(
        child: ListView(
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
            TextField(
              decoration: InputDecoration(hintText: l10n.demoInputHint),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: () {}, child: Text(l10n.demoPrimary)),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.tonal(
              onPressed: () {},
              child: Text(l10n.demoSecondary),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(onPressed: () {}, child: Text(l10n.demoTertiary)),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                FilterChip(
                  label: Text(l10n.demoChip),
                  selected: _chipSelected,
                  onSelected: (value) => setState(() => _chipSelected = value),
                ),
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: Text(l10n.demoChip),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SwitchListTile(
              title: Text(l10n.demoSwitch),
              value: _switchOn,
              onChanged: (value) => setState(() => _switchOn = value),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.demoListTitle),
              subtitle: Text(l10n.demoListSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            const LinearProgressIndicator(value: 0.6),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () => _showDialog(context),
              child: Text(l10n.demoDialog),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => _showSheet(context),
              child: Text(l10n.demoSheet),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.demoSnackBar))),
              child: Text(l10n.demoSnackBar),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: l10n.demoPrimary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showDialog(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.demoDialog),
        content: Text(l10n.demoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.demoClose),
          ),
        ],
      ),
    );
  }

  Future<void> _showSheet(BuildContext context) {
    final l10n = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.demoSheet, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.demoBody),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.demoClose),
            ),
          ],
        ),
      ),
    );
  }
}
