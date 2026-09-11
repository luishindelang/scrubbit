import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../application/household_provider.dart';
import '../../data/household.dart';

/// Ohne eigenen Haushalt: per Code beitreten, neu anlegen oder aus der
/// Liste beitreten bzw. anfragen.
class JoinOrCreateView extends ConsumerStatefulWidget {
  const JoinOrCreateView({super.key, required this.households});

  final List<Household> households;

  @override
  ConsumerState<JoinOrCreateView> createState() => _JoinOrCreateViewState();
}

class _JoinOrCreateViewState extends ConsumerState<JoinOrCreateView> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  var _joinMode = HouseholdJoinMode.request;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(householdControllerProvider);
    final controller = ref.read(householdControllerProvider.notifier);
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    final busy = state.isLoading;

    // Column statt ListView: alles wird gebaut, auch was erst nach dem
    // Scrollen sichtbar ist. Der Inhalt ist kurz, die Lazy-Liste lohnt nicht.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.householdJoinByCodeTitle, style: titleStyle),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _code,
            decoration: InputDecoration(hintText: l10n.householdCodeHint),
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: busy ? null : () => controller.joinByCode(_code.text),
            child: Text(l10n.householdJoinButton),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.householdCreateTitle, style: titleStyle),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _name,
            decoration: InputDecoration(hintText: l10n.householdNameHint),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<HouseholdJoinMode>(
            segments: [
              ButtonSegment(
                value: HouseholdJoinMode.open,
                label: Text(l10n.householdJoinModeOpen),
              ),
              ButtonSegment(
                value: HouseholdJoinMode.request,
                label: Text(l10n.householdJoinModeRequest),
              ),
            ],
            selected: {_joinMode},
            onSelectionChanged: (selection) =>
                setState(() => _joinMode = selection.first),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: busy
                ? null
                : () => controller.create(_name.text, _joinMode),
            child: Text(l10n.householdCreateButton),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.householdJoinTitle, style: titleStyle),
          const SizedBox(height: AppSpacing.sm),
          if (widget.households.isEmpty)
            Text(l10n.householdsEmpty)
          else
            for (final h in widget.households)
              ListTile(
                title: Text(h.name),
                subtitle: Text(l10n.householdMembers(h.memberCount)),
                trailing: _JoinAction(household: h, busy: busy),
              ),
        ],
      ),
    );
  }
}

class _JoinAction extends ConsumerWidget {
  const _JoinAction({required this.household, required this.busy});

  final Household household;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(householdControllerProvider.notifier);

    if (household.myStatus == MembershipStatus.pending) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.householdRequested),
          TextButton(
            onPressed: busy
                ? null
                : () => controller.withdrawRequest(household.id),
            child: Text(l10n.householdWithdraw),
          ),
        ],
      );
    }
    return SizedBox(
      width: AppSpacing.tileActionWidth,
      child: household.joinMode == HouseholdJoinMode.open
          ? FilledButton.tonal(
              onPressed: busy ? null : () => controller.join(household.id),
              child: Text(l10n.householdJoinButton),
            )
          : OutlinedButton(
              onPressed: busy ? null : () => controller.request(household.id),
              child: Text(l10n.householdRequestButton),
            ),
    );
  }
}
