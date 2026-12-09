import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platz für den Verlauf (#37); das Gerüst ruft nur diesen Namen auf.
/// Keine eigene Scroll-Fläche: das Gerüst scrollt.
class VerlaufListe extends ConsumerWidget {
  const VerlaufListe({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const SizedBox.shrink(key: Key('verlaufListePlatz'));
}
