import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/network/network.dart';
import '../../../../core/theme/theme.dart';
import '../../application/household_provider.dart';
import '../../data/household.dart';
import '../../data/household_member.dart';

/// Ein eigener Haushalt als eine Karte: Name und Rolle, für den Owner Code
/// und offene Anfragen, für alle die Mitgliederliste und Verlassen.
class MyHouseholdView extends ConsumerWidget {
  const MyHouseholdView({super.key, required this.household});

  final Household household;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(householdControllerProvider).isLoading;
    final isOwner = household.myStatus == MembershipStatus.owner;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(household.name, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(isOwner ? l10n.householdRoleOwner : l10n.householdRoleMember),
            if (isOwner) ...[
              const Divider(height: AppSpacing.lg),
              Text(l10n.householdAddMemberTitle, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              _CodeSection(householdId: household.id, busy: busy),
            ],
            const Divider(height: AppSpacing.lg),
            Text(l10n.householdMembersTitle, style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            _MembersSection(
              householdId: household.id,
              canRemove: isOwner,
              busy: busy,
            ),
            if (isOwner) ...[
              const Divider(height: AppSpacing.lg),
              Text(l10n.householdRequestsTitle, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              _RequestsSection(householdId: household.id, busy: busy),
            ],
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

    return Row(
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
    final controller = ref.read(householdControllerProvider.notifier);

    // hasError statt when(): Riverpod 3 versucht es nach einem Fehler erneut
    // und meldet solange "loading"; der Fehler soll trotzdem sofort stehen.
    final state = ref.watch(householdMembersProvider(householdId));
    final error = state.error;
    if (error != null) {
      return Text(
        error is AppException ? error.message : l10n.householdLoadError,
      );
    }
    return Column(
      children: [
        for (final m in state.value ?? const <HouseholdMember>[])
          ListTile(
            title: Text(
              m.displayName.isEmpty ? l10n.householdUnknownUser : m.displayName,
            ),
            subtitle: Text(
              m.role == MembershipStatus.owner
                  ? l10n.householdRoleOwner
                  : l10n.householdRoleMember,
            ),
            // Genau ein Owner pro Haushalt, also ist "nicht Owner"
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
