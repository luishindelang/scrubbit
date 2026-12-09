import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/erledigungen/verlauf.dart';
import '../../../core/erledigungen/verlauf_provider.dart';
import '../../../core/kategorien/kategorien_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/person_avatar.dart';
import '../../../core/widgets/segment_schalter.dart';

/// Verlauf der Erledigungen und Abzüge; scrollt nicht selbst.
class VerlaufListe extends ConsumerStatefulWidget {
  const VerlaufListe({super.key, this.onEintrag, this.onZurueckholen});

  final ValueChanged<VerlaufEintrag>? onEintrag;
  final ValueChanged<VerlaufEintrag>? onZurueckholen;

  @override
  ConsumerState<VerlaufListe> createState() => _VerlaufListeState();
}

class _VerlaufListeState extends ConsumerState<VerlaufListe> {
  String? _person;
  String? _kategorie;
  var _suche = '';
  var _sucheOffen = false;
  var _neueste = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final verlauf = ref.watch(verlaufProvider);
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final kategorien = ref.watch(kategorienProvider).value ?? const [];
    final eltern = ref.watch(modusProvider) == Modus.eltern;

    final liste = verlauf.value;
    if (liste == null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: verlauf.hasError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.md,
                  children: [
                    Text(mapException(verlauf.error!).message),
                    FilledButton(
                      onPressed: () => ref.invalidate(verlaufProvider),
                      child: Text(l10n.startNeuLaden),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    final sichtbar = verlaufFiltern(
      liste,
      person: _person,
      suche: _suche,
      kategorieId: _kategorie,
      neueste: _neueste,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final m in [null, ...members])
                        _PersonKreis(
                          member: m,
                          name: m?.name ?? l10n.startFilterAlle,
                          gewaehlt: _person == m?.userId,
                          onTap: () => setState(() => _person = m?.userId),
                        ),
                    ],
                  ),
                ),
              ),
              SegmentSchalter<bool>(
                klein: true,
                optionen: {
                  true: l10n.verlaufNeueste,
                  false: l10n.verlaufAelteste,
                },
                gewaehlt: _neueste,
                onGewaehlt: (v) => setState(() => _neueste = v),
              ),
              IconButton(
                icon: const Icon(Icons.search_rounded),
                tooltip: l10n.verlaufSuchen,
                isSelected: _sucheOffen,
                onPressed: () => setState(() => _sucheOffen = !_sucheOffen),
              ),
            ],
          ),
        ),
        if (_sucheOffen) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.verlaufSuchen,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _suche = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                for (final k in kategorien)
                  FilterChip(
                    avatar: Text(k.emoji),
                    label: Text(k.name),
                    selected: _kategorie == k.id,
                    onSelected: (an) =>
                        setState(() => _kategorie = an ? k.id : null),
                  ),
              ],
            ),
          ),
        ],
        if (sichtbar.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Center(child: Text(l10n.verlaufLeer)),
          )
        else
          for (final e in sichtbar)
            _Karte(
              eintrag: e,
              members: members,
              zurueckholen: eltern && e.aufgabeGeloescht
                  ? widget.onZurueckholen
                  : null,
              onTap: widget.onEintrag,
            ),
        if (ref.read(verlaufProvider.notifier).hatMehr)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: verlauf.isLoading
                ? const Center(child: CircularProgressIndicator())
                : OutlinedButton(
                    onPressed: ref.read(verlaufProvider.notifier).mehrLaden,
                    child: Text(l10n.verlaufMehrLaden),
                  ),
          ),
      ],
    );
  }
}

class _PersonKreis extends StatelessWidget {
  const _PersonKreis({
    required this.member,
    required this.name,
    required this.gewaehlt,
    required this.onTap,
  });

  final Member? member;
  final String name;
  final bool gewaehlt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final farben = Theme.of(context).colorScheme;
    return Tooltip(
      message: name,
      child: Semantics(
        button: true,
        selected: gewaehlt,
        label: name,
        excludeSemantics: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: gewaehlt ? farben.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: SizedBox.square(
                dimension: 32,
                child: member == null
                    ? Icon(Icons.group_rounded, color: farben.primary)
                    : PersonAvatar(member: member!, radius: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Karte extends StatelessWidget {
  const _Karte({
    required this.eintrag,
    required this.members,
    required this.zurueckholen,
    required this.onTap,
  });

  final VerlaufEintrag eintrag;
  final List<Member> members;
  final ValueChanged<VerlaufEintrag>? zurueckholen;
  final ValueChanged<VerlaufEintrag>? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    final e = eintrag;
    final abzug = e.art == VerlaufArt.abzug;
    final stil = theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: farben.onSurfaceVariant,
    );
    final locale = Localizations.localeOf(context).toString();
    final zeit = DateFormat.MMMd(locale).add_Hm().format(e.zeit.toLocal());
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Card(
        color: e.wichtig ? farben.tertiaryContainer : null,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onTap == null ? null : () => onTap!(e),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        e.emoji ?? '',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xs,
                        children: [
                          Text(
                            e.titel ?? '',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Wrap(
                            spacing: AppSpacing.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final id in e.personen)
                                _Punkt(
                                  member: members
                                      .where((m) => m.userId == id)
                                      .firstOrNull,
                                ),
                              Text(zeit, style: stil),
                              if (e.zuSpaet)
                                Text(
                                  l10n.aufgabeZuSpaet,
                                  style: stil?.copyWith(color: farben.error),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      spacing: AppSpacing.xs,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: context.extraColors[ExtraName.star],
                        ),
                        Text(
                          abzug ? '−${e.punkte}' : '+${e.punkte}',
                          style: stil?.copyWith(
                            color: abzug ? farben.error : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (e.aufgabeGeloescht)
              ColoredBox(
                color: farben.surfaceContainerHigh,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(l10n.verlaufGeloescht, style: stil)),
                      if (zurueckholen != null)
                        TextButton(
                          onPressed: () => zurueckholen!(e),
                          child: Text(l10n.verlaufZurueckholen),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Punkt extends StatelessWidget {
  const _Punkt({required this.member});

  final Member? member;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color:
          parseHexColor(member?.farbe ?? '') ??
          Theme.of(context).colorScheme.outline,
      shape: BoxShape.circle,
    ),
  );
}
