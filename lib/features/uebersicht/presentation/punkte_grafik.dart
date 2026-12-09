import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platz für die Punkte-Grafik (#36); das Gerüst ruft nur diesen Namen auf.
class PunkteGrafik extends ConsumerWidget {
  const PunkteGrafik({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const SizedBox.shrink(key: Key('punkteGrafikPlatz'));
}
