import 'package:flutter/material.dart';

import '../../../core/aufgaben/kalender_tage.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/wichtig_zeichen.dart';

/// Deckkraft für Erledigtes und Tage ohne Treffer im Aufgabenfilter.
const kalenderGedimmt = 0.5;

/// Eine Aufgabe als Pille im Tag; [farbe] ist die Nutzerfarbe bei genau einer Person.
class KalenderPille extends StatelessWidget {
  const KalenderPille({super.key, required this.eintrag, this.farbe});

  final TagesEintrag eintrag;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = eintrag.aufgabe;
    final grund = a.wichtig
        ? scheme.tertiaryContainer
        : farbe ?? scheme.surfaceContainerHigh;
    final schrift = a.wichtig
        ? scheme.onTertiaryContainer
        : farbe != null
        ? onDataColor(farbe!)
        : scheme.onSurface;

    final text = Text(
      '${a.emoji} ${a.titel}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelSmall?.copyWith(
        color: schrift,
        decoration: eintrag.erledigt ? TextDecoration.lineThrough : null,
      ),
    );

    final pille = SizedBox(
      height: 22,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: grund,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.sm,
                right: a.wichtig ? AppSpacing.lg : AppSpacing.sm,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: eintrag.erledigt
                    ? Row(
                        spacing: AppSpacing.xs,
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: AppSpacing.md,
                            color: schrift,
                          ),
                          Flexible(child: text),
                        ],
                      )
                    : text,
              ),
            ),
          ),
          if (a.wichtig)
            const Positioned(
              top: 0,
              bottom: 0,
              right: AppSpacing.xs,
              child: IgnorePointer(
                // Viele pulsierende Zeichen im Raster wären unruhig und hielten die Frames an.
                child: Center(
                  child: _Ruhig(child: WichtigZeichen(klein: true)),
                ),
              ),
            ),
        ],
      ),
    );
    return eintrag.erledigt
        ? Opacity(
            opacity: kalenderGedimmt,
            child: Semantics(
              label: context.l10n.kalenderErledigt,
              child: pille,
            ),
          )
        : pille;
  }
}

class _Ruhig extends StatelessWidget {
  const _Ruhig({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  );
}
