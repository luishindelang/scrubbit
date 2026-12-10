import 'package:flutter/material.dart';

import '../../../core/gutscheine/gutschein.dart';
import '../../../core/widgets/app_sheet.dart';

/// Gutschein anlegen ([gutschein] null) oder bearbeiten. Platzhalter, Inhalt kommt mit #44.
Future<void> showGutscheinFormular(
  BuildContext context, {
  Gutschein? gutschein,
}) => showAppSheet<void>(
  context,
  builder: (context) => const SizedBox(height: 200),
);
