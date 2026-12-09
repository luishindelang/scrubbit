import 'dart:ui';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/theme.dart';
import 'wichtig_zeichen.dart';

/// Eine Aufgabe als Karte in Listen.
class AufgabenKarte extends StatelessWidget {
  const AufgabenKarte({
    super.key,
    required this.titel,
    required this.emoji,
    this.nutzer = const [],
    this.zeit,
    this.tag,
    this.notiz = false,
    this.wichtig = false,
    this.ueberfaellig = false,
    this.zuSpaet = false,
    this.pkt,
    this.pillen = const [],
    this.handy = false,
    this.onTap,
  });

  final String titel;
  final String emoji;
  final List<({String name, Color farbe})> nutzer;
  final String? zeit;
  final String? tag;
  final bool notiz;
  final bool wichtig;
  final bool ueberfaellig;
  final bool zuSpaet;
  final int? pkt;
  final List<({IconData icon, String text})> pillen;
  final bool handy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    final text = theme.textTheme;
    final infos = _infos(context);

    final karte = Card(
      color: wichtig
          ? farben.tertiaryContainer
          : ueberfaellig
          ? farben.errorContainer
          : null,
      shadowColor: wichtig
          ? context.extraColors[ExtraName.importantGlow]
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          handy ? AppRadius.sm : AppRadius.md,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: handy ? 60 : 68),
          child: Padding(
            padding: handy
                ? EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    // Sonst liegt das Ausrufezeichen auf dem Text.
                    wichtig ? AppSpacing.xl : AppSpacing.lg,
                    AppSpacing.sm,
                  )
                : const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.sm,
                  ),
            child: Row(
              children: [
                SizedBox(
                  width: handy ? 34 : 40,
                  child: ExcludeSemantics(
                    child: Text(
                      emoji,
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: text.bodyLarge?.copyWith(
                        fontSize: handy ? 26 : 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: _schiebbar(
                              context,
                              Text(
                                titel,
                                style: text.bodyLarge?.copyWith(
                                  fontSize: handy ? 16 : 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          if (notiz) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              Icons.sticky_note_2_outlined,
                              size: handy ? 16 : 18,
                              color: farben.primary,
                              semanticLabel: context.l10n.aufgabeNotiz,
                            ),
                          ],
                        ],
                      ),
                      if (infos.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        // Pillen brechen um, damit keine hinter dem Rand verschwindet.
                        if (pillen.isNotEmpty)
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: infos,
                          )
                        else
                          _schiebbar(
                            context,
                            Row(spacing: AppSpacing.sm, children: infos),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Damit der Screenreader „wichtig“ und Tag zur Aufgabe liest.
    return MergeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          karte,
          if (tag case final tag?)
            Positioned(
              top: -13,
              left: AppSpacing.lg,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: farben.secondaryContainer,
                  shape: StadiumBorder(
                    side: BorderSide(color: farben.surface, width: 3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    tag.toUpperCase(),
                    style: text.labelSmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: farben.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          if (wichtig)
            Positioned(
              top: 0,
              bottom: 0,
              right: AppSpacing.xs,
              child: IgnorePointer(
                child: Center(child: WichtigZeichen(klein: handy)),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _infos(BuildContext context) {
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    final stil = theme.textTheme.bodySmall?.copyWith(
      fontSize: handy ? 13 : 14,
      fontWeight: FontWeight.w600,
      color: farben.onSurfaceVariant,
    );
    return [
      if (nutzer.isNotEmpty)
        Semantics(
          label: nutzer.map((n) => n.name).join(', '),
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              for (final n in nutzer)
                // Hülle: zwei Nutzer dürfen gleich heißen, ohne doppelte Keys.
                Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Container(
                    key: ValueKey('nutzerpunkt-${n.name}'),
                    width: handy ? 9 : 10,
                    height: handy ? 9 : 10,
                    decoration: BoxDecoration(
                      color: n.farbe,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      if (pillen.isNotEmpty)
        for (final p in pillen)
          _pille(
            context,
            icon: p.icon,
            text: p.text,
            grund: farben.surfaceContainer,
            farbe: farben.onSurfaceVariant,
          )
      else if (zeit case final zeit?)
        Text(
          zeit,
          style: ueberfaellig
              ? stil?.copyWith(color: farben.error, fontWeight: FontWeight.w800)
              : stil,
        ),
      if (zuSpaet)
        _pille(
          context,
          text: context.l10n.aufgabeZuSpaet,
          grund: farben.errorContainer,
          farbe: farben.error,
        ),
      if (pkt case final pkt?)
        Semantics(
          label: context.l10n.aufgabePunkte(pkt),
          excludeSemantics: true,
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              Icon(
                Icons.stars_rounded,
                size: 15,
                color: context.extraColors[ExtraName.star],
              ),
              Text('+$pkt', style: stil),
            ],
          ),
        ),
    ];
  }

  Widget _pille(
    BuildContext context, {
    IconData? icon,
    required String text,
    required Color grund,
    required Color farbe,
  }) => DecoratedBox(
    decoration: ShapeDecoration(color: grund, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          if (icon != null) Icon(icon, size: 15, color: farbe),
          Flexible(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: farbe),
            ),
          ),
        ],
      ),
    ),
  );

  // Maus gehört dazu, weil Flutter am Desktop sonst nicht per Ziehen scrollt.
  Widget _schiebbar(BuildContext context, Widget child) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(
      scrollbars: false,
      dragDevices: PointerDeviceKind.values.toSet(),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: child,
    ),
  );
}
