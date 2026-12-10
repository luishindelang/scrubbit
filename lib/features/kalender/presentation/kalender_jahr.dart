import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Jahresansicht; folgt in Issue #42.
class KalenderJahr extends ConsumerWidget {
  const KalenderJahr({super.key, this.onMonat});

  final void Function(DateTime monat)? onMonat;

  @override
  Widget build(BuildContext context, WidgetRef ref) => const SizedBox.shrink();
}
