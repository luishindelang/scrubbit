import 'package:flutter/material.dart';

import '../../../core/gutscheine/gutschein.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/widgets/app_sheet.dart';

/// Einlösen-Fenster für [person]. Platzhalter, Inhalt kommt mit #45.
Future<void> showGutscheinEinloesen(
  BuildContext context,
  Gutschein gutschein,
  Member person,
) => showAppSheet<void>(
  context,
  builder: (context) => const SizedBox(height: 200),
);
