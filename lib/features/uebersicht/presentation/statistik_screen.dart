import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

/// Eltern-Statistik „Zuverlässigkeit“ je Person. Noch leer (Grundgerüst).
class StatistikScreen extends StatelessWidget {
  const StatistikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.statistikTitle)),
      body: const SizedBox.shrink(),
    );
  }
}
