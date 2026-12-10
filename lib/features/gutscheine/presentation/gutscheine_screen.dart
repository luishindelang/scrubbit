import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/gutscheine/gutschein.dart';
import '../../../core/gutscheine/gutscheine_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/punkte_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/person_avatar.dart';
import '../domain/gutscheine_verlauf.dart';
import 'gutschein_einloesen.dart';
import 'gutschein_formular.dart';
import 'gutschein_ticket.dart';

/// Gutscheine als Tickets mit Einlöse-Verlauf.
class GutscheineScreen extends ConsumerStatefulWidget {
  const GutscheineScreen({super.key});

  @override
  ConsumerState<GutscheineScreen> createState() => _GutscheineScreenState();
}

class _GutscheineScreenState extends ConsumerState<GutscheineScreen> {
  String? _wer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eltern = ref.watch(modusProvider) == Modus.eltern;
    final alle = [
      ref.watch(membersProvider),
      ref.watch(punktestandProvider),
      ref.watch(gutscheineProvider),
      ref.watch(einloesungenProvider),
    ];
    final fehler = alle.where((a) => a.hasError).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gutscheineTitle),
        actions: [
          if (eltern)
            IconButton.filledTonal(
              icon: const Icon(Icons.add_rounded),
              tooltip: l10n.gutscheineNeu,
              onPressed: () => showGutscheinFormular(context),
            ),
        ],
      ),
      body: ContentWidth(
        maxWidth: 1600,
        child: fehler != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.md,
                  children: [
                    Text(mapException(fehler.error!).text(l10n)),
                    FilledButton(
                      onPressed: () => ref
                        ..invalidate(membersProvider)
                        ..invalidate(punktestandProvider)
                        ..invalidate(gutscheineProvider)
                        ..invalidate(einloesungenProvider),
                      child: Text(l10n.startNeuLaden),
                    ),
                  ],
                ),
              )
            : alle.any((a) => !a.hasValue)
            ? const Center(child: CircularProgressIndicator())
            : _inhalt(
                context,
                eltern: eltern,
                members: ref.watch(membersProvider).requireValue,
                stand: ref.watch(punktestandProvider).requireValue,
                gutscheine: ref.watch(gutscheineProvider).requireValue,
                einloesungen: ref.watch(einloesungenProvider).requireValue,
              ),
      ),
    );
  }

  Widget _inhalt(
    BuildContext context, {
    required bool eltern,
    required List<Member> members,
    required Map<String, int> stand,
    required List<Gutschein> gutscheine,
    required List<Einloesung> einloesungen,
  }) {
    if (members.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final person = members.firstWhere(
      (m) => m.userId == _wer,
      orElse: () => members.first,
    );
    final guthaben = stand[person.userId] ?? 0;
    final je = einloesungenJePerson(einloesungen);
    final beliebt = beliebteste(einloesungen);
    return LayoutBuilder(
      builder: (context, box) {
        // Spalten nach Breite wie im Jahreskalender; ab 2 gilt das Tablet-Layout.
        final spalten = switch (box.maxWidth) {
          >= 1200 => 4,
          >= 950 => 3,
          >= 650 => 2,
          _ => 1,
        };
        final tablet = spalten > 1;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _Schiebbar(
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  Text(l10n.gutscheineWerLoestEin, style: text.labelLarge),
                  for (final m in members)
                    ChoiceChip(
                      avatar: PersonAvatar(member: m),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppSpacing.xs,
                        children: [
                          Text(m.name),
                          Icon(
                            Icons.stars_rounded,
                            size: 15,
                            color: context.extraColors[ExtraName.star],
                          ),
                          Text('${stand[m.userId] ?? 0}'),
                        ],
                      ),
                      selected: m.userId == person.userId,
                      onSelected: (_) => setState(() => _wer = m.userId),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: spalten,
                mainAxisExtent: 150,
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
              ),
              itemCount: gutscheine.length,
              itemBuilder: (context, i) {
                final g = gutscheine[i];
                return GutscheinTicket(
                  emoji: g.emoji,
                  titel: g.titel,
                  kosten: g.kosten,
                  farbe: g.farbe,
                  guthaben: guthaben,
                  onEinloesen: () => showGutscheinEinloesen(context, g, person),
                  onBearbeiten: eltern
                      ? () => showGutscheinFormular(context, gutschein: g)
                      : null,
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(l10n.gutscheineVerlauf, style: text.titleLarge),
            const SizedBox(height: AppSpacing.md),
            if (tablet)
              _Schiebbar(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.md,
                  children: [
                    for (final m in members)
                      _Spalte(member: m, liste: je[m.userId] ?? const []),
                  ],
                ),
              )
            else
              _HandyVerlauf(members: members, liste: einloesungen),
            if (beliebt.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.gutscheineBeliebt, style: text.labelLarge),
                  for (final b in beliebt)
                    Chip(label: Text('${b.emoji} ${b.anzahl}×')),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Anzeige für Einlösungen, deren Gutschein hart gelöscht wurde.
const _ohneEmoji = '🎟️';

/// Seitlich ziehbar, auch mit der Maus (Flutter scrollt sonst am Desktop nur per Rad).
class _Schiebbar extends StatelessWidget {
  const _Schiebbar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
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

String _titel(BuildContext context, Einloesung e) =>
    e.titel ?? context.l10n.gutscheinGeloescht;

String _wann(BuildContext context, DateTime am) =>
    DateFormat.MMMd(Localizations.localeOf(context).toString()).format(am);

class _Spalte extends StatelessWidget {
  const _Spalte({required this.member, required this.liste});

  final Member member;
  final List<Einloesung> liste;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final summe = liste.fold<int>(0, (s, e) => s + e.kosten);
    return SizedBox(
      width: 300,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Row(
                spacing: AppSpacing.sm,
                children: [
                  PersonAvatar(member: member, radius: 14),
                  Expanded(child: Text(member.name, style: text.titleSmall)),
                  Icon(
                    Icons.stars_rounded,
                    size: 15,
                    color: context.extraColors[ExtraName.star],
                  ),
                  Text(summe == 0 ? '0' : '−$summe', style: text.labelMedium),
                ],
              ),
              if (liste.isEmpty)
                Text(
                  context.l10n.gutscheineNochNichts,
                  style: text.bodySmall?.copyWith(color: scheme.outline),
                ),
              for (final e in liste)
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Text(e.emoji ?? _ohneEmoji),
                    Expanded(
                      child: _Schiebbar(
                        child: Text(
                          _titel(context, e),
                          softWrap: false,
                          style: text.labelLarge,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.stars_rounded,
                      size: 13,
                      color: context.extraColors[ExtraName.star],
                    ),
                    Text('${e.kosten}', style: text.labelSmall),
                    Text(_wann(context, e.am), style: text.labelSmall),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HandyVerlauf extends StatelessWidget {
  const _HandyVerlauf({required this.members, required this.liste});

  final List<Member> members;
  final List<Einloesung> liste;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (liste.isEmpty) {
      return Text(
        context.l10n.gutscheineNochNichts,
        style: text.bodySmall?.copyWith(color: scheme.outline),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (final e in liste)
            ListTile(
              leading: PersonAvatar(
                member: members.firstWhere(
                  (m) => m.userId == e.userId,
                  orElse: () =>
                      Member(userId: e.userId, name: '?', farbe: 'ffffff'),
                ),
                radius: 15,
              ),
              title: Text('${e.emoji ?? _ohneEmoji} ${_titel(context, e)}'),
              subtitle: Text(
                '${members.where((m) => m.userId == e.userId).firstOrNull?.name ?? '?'} · ${_wann(context, e.am)}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  Icon(
                    Icons.stars_rounded,
                    size: 15,
                    color: context.extraColors[ExtraName.star],
                  ),
                  Text('−${e.kosten}'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
