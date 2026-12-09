import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Eine Person im „Geschafft!“-Overlay; ohne [icon] steht der Anfangsbuchstabe im Kreis.
class GeschafftPerson {
  const GeschafftPerson({
    required this.name,
    required this.farbe,
    required this.punkte,
    this.icon,
  });

  final String name;
  final Color farbe;
  final String? icon;
  final int punkte;
}

const _dauer = Duration(milliseconds: 2500);
// Maße aus dem Canvas (Avatar 58, Stern 34, Pillen-Höhe samt Rand), keine Tokens dafür.
const _avatarRadius = 29.0;
const _sternGroesse = 32.0;
const _pillenPlatz = 160.0;

/// Zeigt die Feier über dem aktuellen Screen; schließt per Tipp oder nach 2,5 s.
Future<void> zeigeGeschafft(
  BuildContext context,
  List<GeschafftPerson> personen,
) async {
  if (personen.isEmpty) return;
  final ohneAnimation = MediaQuery.disableAnimationsOf(context);
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.55),
    transitionDuration: ohneAnimation
        ? Duration.zero
        : const Duration(milliseconds: 200),
    transitionBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (_, _, _) =>
        _Geschafft(personen: personen, animiert: !ohneAnimation),
  );
}

class _Geschafft extends StatefulWidget {
  const _Geschafft({required this.personen, required this.animiert});

  final List<GeschafftPerson> personen;
  final bool animiert;

  @override
  State<_Geschafft> createState() => _GeschafftState();
}

class _GeschafftState extends State<_Geschafft>
    with SingleTickerProviderStateMixin {
  late final Timer _timer;
  late final AnimationController _konfetti;
  final _wahl = Random().nextInt(2);

  @override
  void initState() {
    super.initState();
    _konfetti = AnimationController(vsync: this, duration: _dauer);
    if (widget.animiert && _wahl == 1) _konfetti.forward();
    _timer = Timer(_dauer, () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _konfetti.dispose();
    super.dispose();
  }

  Widget _animation() => _wahl == 0
      ? Image.asset('assets/knoepfe/frosch-yay.gif', fit: BoxFit.contain)
      : CustomPaint(
          painter: _KonfettiPainter(
            _konfetti,
            widget.personen.map((p) => p.farbe).toList(),
          ),
        );

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {
      // Sonst schließt der Timer während des Ausblendens die Route darunter.
      _timer.cancel();
      Navigator.of(context).pop();
    },
    child: Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Stack(
          children: [
            if (widget.animiert)
              Positioned.fill(
                bottom: _pillenPlatz,
                child: Padding(
                  key: const Key('geschafft-animation'),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ExcludeSemantics(child: _animation()),
                ),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final pillen = [
                      for (final p in widget.personen) _Pille(person: p),
                    ];
                    return c.maxWidth >= AppSpacing.contentMaxWidth
                        ? Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpacing.lg,
                            runSpacing: AppSpacing.md,
                            children: pillen,
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: AppSpacing.sm,
                            children: pillen,
                          );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Pille extends StatelessWidget {
  const _Pille({required this.person});

  final GeschafftPerson person;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '${person.name} +${person.punkte}',
      excludeSemantics: true,
      child: Material(
        color: theme.colorScheme.surface,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              CircleAvatar(
                radius: _avatarRadius,
                backgroundColor: person.farbe,
                child: Text(
                  person.icon ?? person.name.characters.first.toUpperCase(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: onDataColor(person.farbe),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                person.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Icon(
                Icons.stars_rounded,
                size: _sternGroesse,
                color: context.extraColors[ExtraName.star],
              ),
              Text('+${person.punkte}', style: theme.textTheme.headlineMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fallende Konfetti-Stücke in den Farben der Personen.
class _KonfettiPainter extends CustomPainter {
  _KonfettiPainter(this.t, this.farben) : super(repaint: t);

  final Animation<double> t;
  final List<Color> farben;
  final _stuecke = List.generate(
    60,
    (_) => (
      x: Random().nextDouble(),
      start: Random().nextDouble() * 0.4,
      tempo: 0.7 + Random().nextDouble() * 0.6,
      groesse: 8 + Random().nextDouble() * 8,
      dreh: Random().nextDouble() * pi,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _stuecke.length; i++) {
      final s = _stuecke[i];
      final fall = (t.value - s.start) * s.tempo * 1.6;
      if (fall < 0) continue;
      canvas
        ..save()
        ..translate(s.x * size.width, fall * size.height - s.groesse)
        ..rotate(s.dreh + t.value * 6)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: s.groesse,
            height: s.groesse * 0.5,
          ),
          Paint()..color = farben[i % farben.length],
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_KonfettiPainter old) => false;
}
