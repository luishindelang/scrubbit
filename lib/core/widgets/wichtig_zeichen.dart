import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Pulsierendes Ausrufezeichen für wichtige Aufgaben.
class WichtigZeichen extends StatefulWidget {
  const WichtigZeichen({super.key, this.klein = false});

  final bool klein;

  @override
  State<WichtigZeichen> createState() => _WichtigZeichenState();
}

class _WichtigZeichenState extends State<WichtigZeichen>
    with SingleTickerProviderStateMixin {
  late final _puls = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final _groesse = Tween<double>(
    begin: 1,
    end: 1.07,
  ).animate(CurvedAnimation(parent: _puls, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _puls.reset();
    } else if (!_puls.isAnimating) {
      _puls.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _puls.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _groesse,
    alignment: const Alignment(0, 0.7),
    child: Transform.rotate(
      angle: 12 * pi / 180,
      child: Image.asset(
        'assets/knoepfe/wichtig.png',
        width: widget.klein ? 15 : 18,
        height: widget.klein ? 38 : 46,
        fit: BoxFit.contain,
        semanticLabel: context.l10n.aufgabeWichtig,
      ),
    ),
  );
}
