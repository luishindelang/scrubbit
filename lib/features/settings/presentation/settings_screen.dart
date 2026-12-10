import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router/routes.dart';
import '../../../core/household/household_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/portal/portal_provider.dart';
import '../../../core/push/push_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../../auth/application/auth_provider.dart';
import '../application/locale_provider.dart';
import '../application/theme_mode_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(l10n.themeSection, style: titleStyle),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.themeSystem),
                  icon: const Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.themeLight),
                  icon: const Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.themeDark),
                  icon: const Icon(Icons.dark_mode),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) =>
                  ref.read(themeModeProvider.notifier).set(selection.first),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: Text(l10n.themesTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed(AppRoute.themes.name),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.languageSection, style: titleStyle),
            const SizedBox(height: AppSpacing.sm),
            // `null` steht für Systemsprache.
            SegmentedButton<Locale?>(
              segments: [
                ButtonSegment(value: null, label: Text(l10n.languageSystem)),
                ButtonSegment(
                  value: const Locale('de'),
                  label: Text(l10n.languageDe),
                ),
                ButtonSegment(
                  value: const Locale('en'),
                  label: Text(l10n.languageEn),
                ),
              ],
              selected: {locale},
              onSelectionChanged: (selection) =>
                  ref.read(localeProvider.notifier).set(selection.first),
            ),
            // Nur mit Backend gibt es ein Konto im Portal und eine Sitzung.
            if (ref.watch(hasSupabaseProvider)) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.accountSection, style: titleStyle),
              const SizedBox(height: AppSpacing.sm),
              const _HouseholdChoice(),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: Text(l10n.householdTitle),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _openPortal(context, ref, PortalPage.household),
              ),
              ListTile(
                leading: const Icon(Icons.manage_accounts_outlined),
                title: Text(l10n.portalAccountTitle),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _openPortal(context, ref, PortalPage.account),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (ref.watch(pushProvider.select((s) => s.verteilerFehlt)))
                ListTile(
                  leading: const Icon(Icons.notifications_off_outlined),
                  title: Text(l10n.pushVerteilerTitel),
                  subtitle: Text(l10n.pushVerteilerText),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => launchUrl(
                    Uri.parse('https://f-droid.org/packages/io.heckel.ntfy/'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: Text(l10n.logoutButton),
                onPressed: () async {
                  // Der Token muss weg, solange die Sitzung noch gilt.
                  await ref.read(pushProvider.notifier).abmelden();
                  await ref.read(authRepositoryProvider).signOut();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openPortal(
    BuildContext context,
    WidgetRef ref,
    PortalPage page,
  ) async {
    final opened = await ref.read(portalOpenerProvider)(portalUri(page));
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.portalOpenError)));
  }
}

/// Wechsel zwischen Haushalten; unsichtbar, solange es nichts zu wählen gibt.
class _HouseholdChoice extends ConsumerWidget {
  const _HouseholdChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final households = ref.watch(householdsProvider).fresh ?? const [];
    if (households.length < 2) return const SizedBox.shrink();
    return RadioGroup<String>(
      groupValue: ref.watch(currentHouseholdProvider).value?.id,
      onChanged: (id) =>
          ref.read(selectedHouseholdIdProvider.notifier).select(id!),
      child: Column(
        children: [
          for (final household in households)
            RadioListTile(value: household.id, title: Text(household.name)),
        ],
      ),
    );
  }
}
