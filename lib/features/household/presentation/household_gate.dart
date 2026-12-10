import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/household/household_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/portal/portal_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';

/// Zeigt [child] erst, wenn feststeht, welcher Haushalt gemeint ist.
class HouseholdGate extends ConsumerStatefulWidget {
  const HouseholdGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HouseholdGate> createState() => _HouseholdGateState();
}

class _HouseholdGateState extends ConsumerState<HouseholdGate> {
  // Beitreten und Austreten passieren im Portal: beim Zurückkommen neu laden.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (ref.read(hasSupabaseProvider)) ref.invalidate(householdsProvider);
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (!ref.watch(hasSupabaseProvider)) return child;

    final l10n = context.l10n;
    final current = ref.watch(currentHouseholdProvider);
    if (current.value != null) return child;

    final loaded = ref.watch(householdsProvider);
    final households = loaded.fresh;
    final empty = households == null || households.isEmpty;
    final reload = TextButton(
      onPressed: () => ref.invalidate(householdsProvider),
      child: Text(l10n.householdReload),
    );
    final Widget body;
    if (!empty) {
      body = ListView(
        children: [
          for (final household in households)
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: Text(household.name),
              onTap: () => ref
                  .read(selectedHouseholdIdProvider.notifier)
                  .select(household.id),
            ),
        ],
      );
    } else if (loaded.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (loaded.hasError) {
      body = _Message(
        text: mapException(loaded.error!).text(l10n),
        actions: [reload],
      );
    } else {
      body = _Message(
        text: l10n.householdNoneText,
        actions: [
          FilledButton(
            onPressed: _openPortal,
            child: Text(l10n.householdOpenPortal),
          ),
          reload,
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: empty ? null : Text(l10n.householdChooseTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: l10n.settingsTooltip,
            onPressed: () => context.goNamed(AppRoute.settings.name),
          ),
        ],
      ),
      body: ContentWidth(child: body),
    );
  }

  Future<void> _openPortal() async {
    final opened = await ref.read(portalOpenerProvider)(
      portalUri(PortalPage.household),
    );
    if (opened || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.portalOpenError)));
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.actions});

  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            ...actions,
          ],
        ),
      ),
    );
  }
}
