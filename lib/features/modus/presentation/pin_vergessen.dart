import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../data/pin_aendern_repository.dart';
import 'pin_code_dialog.dart';
import 'pin_dialog.dart';

/// Schickt den Code zum Zurücksetzen, aber nur an einen Owner.
Future<void> sendeResetCode(
  PinAendernRepository repository,
  String householdId,
  AppLocalizations l10n,
) async {
  if (!await repository.istOwner(householdId)) {
    throw ValidationException(l10n.pinVergessenNurOwner);
  }
  await repository.sendeCode();
}

/// Kein Schließen durch Danebentippen: Eine neue Mail geht erst nach 60 s.
Future<bool> zeigeFestenDialog(NavigatorState navigator, Widget dialog) async =>
    await showDialog<bool>(
      context: navigator.context,
      barrierDismissible: false,
      builder: (_) => dialog,
    ) ??
    false;

/// Code aus der Mail, dann neue PIN; `true`, wenn sie gespeichert ist.
Future<bool> pinNachCode(
  NavigatorState navigator,
  String householdId,
  Future<void> Function(String pin) speichern,
) async {
  if (!await zeigeFestenDialog(navigator, const PinCodeDialog()) ||
      !navigator.mounted) {
    return false;
  }
  return zeigeFestenDialog(
    navigator,
    PinDialog(
      householdId: householdId,
      neu: true,
      aktion: (pin) async {
        await speichern(pin);
        return true;
      },
    ),
  );
}
