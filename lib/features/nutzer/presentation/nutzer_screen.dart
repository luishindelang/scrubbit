import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/einstellungen/einstellungen_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/portal/portal_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/nutzer/member.dart';

/// Mitglieder des Haushalts mit Farbe, Icon und Reihenfolge.
class NutzerScreen extends ConsumerWidget {
  const NutzerScreen({super.key, this.pinAendern});

  /// Kommt vom Router, weil Features sich nicht importieren.
  final Widget? pinAendern;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (ref.watch(modusProvider) != Modus.eltern) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.goNamed(AppRoute.uebersicht.name);
      });
      return const Scaffold();
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.nutzerTitle),
        actions: [
          // Änderungen im Portal und Ladefehler kommen sonst nicht an.
          IconButton(
            tooltip: l10n.householdReload,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(membersProvider),
          ),
        ],
      ),
      body: ContentWidth(
        child: ref
            .watch(membersProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Text(
                  error is AppException
                      ? error.text(l10n)
                      : l10n.nutzerLoadError,
                  textAlign: TextAlign.center,
                ),
              ),
              data: (members) => _list(context, ref, members),
            ),
      ),
    );
  }

  Widget _list(BuildContext context, WidgetRef ref, List<Member> members) {
    final l10n = context.l10n;
    final einstellungen = ref.watch(einstellungenProvider).value;
    final notifier = ref.read(einstellungenProvider.notifier);
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      buildDefaultDragHandles: false,
      itemCount: members.length,
      onReorderItem: (oldIndex, newIndex) => _save(
        context,
        ref.read(membersProvider.notifier).reorder(oldIndex, newIndex),
      ),
      itemBuilder: (context, index) => Padding(
        key: ValueKey(members[index].userId),
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: _MemberCard(index: index, member: members[index]),
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (members.isEmpty)
            Text(l10n.nutzerEmpty, textAlign: TextAlign.center),
          OutlinedButton(
            onPressed: () => _openPortal(context, ref),
            child: Text(l10n.nutzerAdd),
          ),
          ?pinAendern,
          if (einstellungen != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.nutzerVerpasstTitel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l10n.nutzerVerpasstErklaerung),
            SwitchListTile(
              title: Text(l10n.nutzerStrafpunkte),
              subtitle: Text(l10n.nutzerStrafpunkteHinweis),
              value: einstellungen.strafpunkte,
              onChanged: (v) => _save(context, notifier.setStrafpunkte(v)),
            ),
            SwitchListTile(
              title: Text(l10n.nutzerVerpassteWichtig),
              subtitle: Text(l10n.nutzerVerpassteWichtigHinweis),
              value: einstellungen.verpassteWichtig,
              onChanged: (v) => _save(context, notifier.setVerpassteWichtig(v)),
            ),
          ],
        ],
      ),
    );
  }
}

class _MemberCard extends ConsumerWidget {
  const _MemberCard({required this.index, required this.member});

  final int index;
  final Member member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final color =
        parseHexColor(member.farbe) ?? Theme.of(context).colorScheme.primary;
    final notifier = ref.read(membersProvider.notifier);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Row(
              children: [
                ReorderableDelayedDragStartListener(
                  index: index,
                  child: const Icon(Icons.drag_indicator_rounded),
                ),
                IconButton(
                  tooltip: l10n.nutzerIconChoose,
                  onPressed: () => _chooseIcon(context, ref),
                  icon: CircleAvatar(
                    backgroundColor: color,
                    foregroundColor: onDataColor(color),
                    child: Text(member.zeichen),
                  ),
                ),
                if (member.icon != null)
                  IconButton(
                    tooltip: l10n.nutzerIconRemove,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () =>
                        _save(context, notifier.setIcon(member.userId, null)),
                  ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(member.name)),
                IconButton(
                  tooltip: l10n.nutzerRemove,
                  icon: const Icon(Icons.person_remove_outlined),
                  onPressed: () => _openPortal(context, ref),
                ),
              ],
            ),
            Wrap(
              children: [
                for (final (i, farbe) in memberColors.indexed)
                  IconButton(
                    tooltip: l10n.nutzerColor(i + 1),
                    isSelected: farbe == member.farbe,
                    color: parseHexColor(farbe),
                    icon: const Icon(Icons.circle),
                    selectedIcon: const Icon(Icons.check_circle),
                    onPressed: () =>
                        _save(context, notifier.setColor(member.userId, farbe)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseIcon(BuildContext context, WidgetRef ref) async {
    var input = '';
    final l10n = context.l10n;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.nutzerIconChoose),
        content: TextField(autofocus: true, onChanged: (v) => input = v),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, input),
            child: Text(l10n.nutzerIconSave),
          ),
        ],
      ),
    );
    final icon = result?.trim() ?? '';
    if (icon.isEmpty || !context.mounted) return;
    await _save(
      context,
      ref
          .read(membersProvider.notifier)
          .setIcon(member.userId, icon.characters.first),
    );
  }
}

Future<void> _save(BuildContext context, Future<void> saving) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await saving;
  } on AppException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.text(l10n))));
  }
}

Future<void> _openPortal(BuildContext context, WidgetRef ref) async {
  final opened = await ref.read(portalOpenerProvider)(
    portalUri(PortalPage.household),
  );
  if (opened || !context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.l10n.portalOpenError)));
}
