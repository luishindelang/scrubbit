import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/household/household_providers.dart';
import 'pin_dialog.dart';

/// Fragt die Eltern-PIN ab; `true`, wenn sie stimmt. Ohne Haushalt `false`.
Future<bool> elternPinAbfragen(BuildContext context) async {
  final id = ProviderScope.containerOf(
    context,
  ).read(currentHouseholdProvider).value?.id;
  if (id == null) return false;
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => PinDialog(householdId: id, neu: false),
  );
  return ok ?? false;
}
