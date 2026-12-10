import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/household/household_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../data/pin_aendern_repository.dart';
import '../data/pin_repository.dart';
import 'pin_dialog.dart';
import 'pin_vergessen.dart';

/// Schloss in der AppBar: startet den Kinder-Modus oder entsperrt ihn.
class SchlossKnopf extends ConsumerStatefulWidget {
  const SchlossKnopf({super.key});

  @override
  ConsumerState<SchlossKnopf> createState() => _SchlossKnopfState();
}

class _SchlossKnopfState extends ConsumerState<SchlossKnopf> {
  bool _laeuft = false;

  Future<void> _sperren(String householdId) async {
    setState(() => _laeuft = true);
    try {
      final vorhanden = await ref
          .read(pinRepositoryProvider)
          .pruefen(householdId, '');
      if (!mounted) return;
      if (vorhanden == null && !await _zeigeDialog(householdId, neu: true)) {
        return;
      }
      if (mounted) await ref.read(modusProvider.notifier).sperren();
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.text(context.l10n))));
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  Future<bool> _zeigeDialog(
    String householdId, {
    required bool neu,
    Future<void> Function()? vergessen,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) =>
          PinDialog(householdId: householdId, neu: neu, vergessen: vergessen),
    );
    return ok ?? false;
  }

  Future<void> _entsperren(String householdId) async {
    final modus = ref.read(modusProvider.notifier);
    // Vorab lesen: Der Knopf kann abgebaut sein, wenn man aus der Mail-App
    // zurückkommt.
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    // Erst bei Bedarf lesen; `ref` ginge nach dem Abbau nicht mehr.
    final container = ProviderScope.containerOf(context);
    PinAendernRepository repository() =>
        container.read(pinAendernRepositoryProvider);
    var vergessen = false;
    final ok = await _zeigeDialog(
      householdId,
      neu: false,
      vergessen: () async {
        await sendeResetCode(repository(), householdId, l10n);
        vergessen = true;
      },
    );
    if (ok) return modus.entsperren();
    if (!vergessen || !navigator.mounted) return;
    final neu = await pinNachCode(
      navigator,
      householdId,
      (pin) => repository().zuruecksetzen(householdId, pin),
    );
    if (!neu) return;
    await modus.entsperren();
    messenger.showSnackBar(SnackBar(content: Text(l10n.pinGeaendert)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final id = ref.watch(currentHouseholdProvider).value?.id;
    final aktiv = id != null && !_laeuft;

    if (ref.watch(modusProvider) == Modus.kind) {
      return IconButton.filled(
        // Ausnahme von „Styling ins Theme“: In der AppBar übermalt die
        // Icon-Farbe der Leiste die Vordergrundfarbe gefüllter Knöpfe.
        style: IconButton.styleFrom(foregroundColor: colors.onPrimary),
        icon: const Icon(Icons.lock_rounded),
        tooltip: l10n.modusEntsperren,
        onPressed: aktiv ? () => _entsperren(id) : null,
      );
    }
    return IconButton(
      style: IconButton.styleFrom(
        backgroundColor: colors.tertiary,
        foregroundColor: colors.onTertiary,
      ),
      icon: const Icon(Icons.lock_open_rounded),
      tooltip: l10n.modusSperren,
      onPressed: aktiv ? () => _sperren(id) : null,
    );
  }
}
