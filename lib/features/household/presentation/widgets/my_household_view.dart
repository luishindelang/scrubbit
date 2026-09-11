import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../application/household_provider.dart';
import '../../data/household.dart';

/// Der eigene Haushalt: Karte mit Rolle, für den Owner Code, Mitglieder
/// und offene Anfragen, für Mitglieder nur die Mitgliederliste.
class MyHouseholdView extends ConsumerWidget {
  const MyHouseholdView({super.key, required this.household});

  final Household household;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(householdControllerProvider).isLoading;
    final isOwner = household.myStatus == MembershipStatus.owner;
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    // Column statt ListView: alles wird gebaut, auch was erst nach dem
    // Scrollen sichtbar ist. Der Inhalt ist kurz, die Lazy-Liste lohnt nicht.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    household.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    isOwner
                        ? l10n.householdRoleOwner
                        : l10n.householdRoleMember,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => ref
                              .read(householdControllerProvider.notifier)
                              .leave(household.id),
                    child: Text(l10n.householdLeaveButton),
                  ),
                ],
              ),
            ),
          ),
          if (isOwner) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.householdCodeTitle, style: titleStyle),
            const SizedBox(height: AppSpacing.sm),
            _CodeSection(householdId: household.id, busy: busy),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.householdMembersTitle, style: titleStyle),
          const SizedBox(height: AppSpacing.sm),
          _MembersSection(
            householdId: household.id,
            canRemove: isOwner,
            busy: busy,
          ),
          if (isOwner) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.householdRequestsTitle, style: titleStyle),
            const SizedBox(height: AppSpacing.sm),
            _RequestsSection(householdId: household.id, busy: busy),
          ],
        ],
      ),
    );
  }
}

class _CodeSection extends ConsumerWidget {
  const _CodeSection({required this.householdId, required this.busy});

  final String householdId;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final code = ref.watch(householdCodeProvider(householdId)).value;
    final controller = ref.read(householdControllerProvider.notifier);

    Future<void> copy() async {
      await Clipboard.setData(ClipboardData(text: code!));
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.householdCodeCopied)));
    }

    Future<void> regenerate() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l10n.householdCodeRegenerateConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.commonConfirm),
            ),
          ],
        ),
      );
      if (confirmed ?? false) await controller.regenerateCode(householdId);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                code ?? '',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              tooltip: l10n.householdCodeCopy,
              onPressed: code == null ? null : copy,
              icon: const Icon(Icons.copy),
            ),
          ],
        ),
        TextButton(
          onPressed: busy ? null : regenerate,
          child: Text(l10n.householdCodeRegenerate),
        ),
      ],
    );
  }
}

class _MembersSection extends ConsumerWidget {
  const _MembersSection({
    required this.householdId,
    required this.canRemove,
    required this.busy,
  });

  final String householdId;
  final bool canRemove;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = ref.watch(householdMembersProvider(householdId)).value;
    final controller = ref.read(householdControllerProvider.notifier);

    return Column(
      children: [
        for (final m in members ?? const [])
          ListTile(
            title: Text(
              m.displayName.isEmpty ? l10n.householdUnknownUser : m.displayName,
            ),
            subtitle: Text(
              m.role == MembershipStatus.owner
                  ? l10n.householdRoleOwner
                  : l10n.householdRoleMember,
            ),
            // Phase 1: genau ein Owner pro Haushalt, also ist "nicht Owner"
            // dasselbe wie "nicht ich selbst".
            trailing: canRemove && m.role != MembershipStatus.owner
                ? IconButton(
                    tooltip: l10n.householdRemoveMember,
                    onPressed: busy
                        ? null
                        : () => controller.removeMember(householdId, m.userId),
                    icon: const Icon(Icons.person_remove),
                  )
                : null,
          ),
      ],
    );
  }
}

class _RequestsSection extends ConsumerWidget {
  const _RequestsSection({required this.householdId, required this.busy});

  final String householdId;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final requests = ref.watch(householdRequestsProvider(householdId)).value;
    final controller = ref.read(householdControllerProvider.notifier);

    if (requests == null) return const SizedBox.shrink();
    if (requests.isEmpty) return Text(l10n.householdRequestsEmpty);
    return Column(
      children: [
        for (final r in requests)
          ListTile(
            title: Text(r.shortUserId),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.householdApprove,
                  onPressed: busy ? null : () => controller.approve(r.id),
                  icon: const Icon(Icons.check),
                ),
                IconButton(
                  tooltip: l10n.householdReject,
                  onPressed: busy ? null : () => controller.reject(r.id),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
