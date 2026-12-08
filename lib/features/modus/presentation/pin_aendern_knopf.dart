import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/household/household_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../data/pin_aendern_repository.dart';
import '../data/pin_repository.dart';
import 'pin_code_dialog.dart';
import 'pin_dialog.dart';

/// Ändert die Eltern-PIN: alte PIN, Code aus der Mail, neue PIN.
class PinAendernKnopf extends ConsumerWidget {
  const PinAendernKnopf({super.key});

  Future<void> _aendern(
    BuildContext context,
    WidgetRef ref,
    String householdId,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final pins = ref.read(pinRepositoryProvider);
    final repository = ref.read(pinAendernRepositoryProvider);
    var altePin = '';

    // Nicht am Knopf hängen: Beim Zurückkommen aus der Mail-App lädt die Seite
    // neu und baut ihn ab, der Ablauf soll trotzdem weitergehen.
    final navigator = Navigator.of(context, rootNavigator: true);
    // Kein Schließen durch Danebentippen: Eine neue Mail geht erst nach 60 s.
    Future<bool> zeige(Widget dialog) async =>
        await showDialog<bool>(
          context: navigator.context,
          barrierDismissible: false,
          builder: (_) => dialog,
        ) ??
        false;

    final geprueft = await zeige(
      PinDialog(
        householdId: householdId,
        neu: false,
        titel: l10n.pinAendernTitle,
        hinweis: l10n.pinAendernHint,
        aktion: (pin) async {
          final ok = await pins.pruefen(householdId, pin);
          if (ok == null) throw ValidationException(l10n.pinAendernKeine);
          if (!ok) return false;
          await repository.sendeCode();
          altePin = pin;
          return true;
        },
      ),
    );
    if (!geprueft || !navigator.mounted) return;
    if (!await zeige(const PinCodeDialog()) || !navigator.mounted) return;
    final geaendert = await zeige(
      PinDialog(
        householdId: householdId,
        neu: true,
        aktion: (pin) async {
          await repository.aendern(householdId, altePin, pin);
          return true;
        },
      ),
    );
    if (!geaendert) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.pinGeaendert)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(modusProvider) == Modus.kind) return const SizedBox.shrink();
    final id = ref.watch(currentHouseholdProvider).value?.id;
    return OutlinedButton(
      onPressed: id == null ? null : () => _aendern(context, ref, id),
      child: Text(context.l10n.pinAendernKnopf),
    );
  }
}
