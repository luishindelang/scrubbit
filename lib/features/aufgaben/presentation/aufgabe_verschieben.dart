import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/neuigkeiten/neuigkeiten_provider.dart';
import '../../../core/neuigkeiten/neuigkeiten_regeln.dart';
import '../../../core/network/network.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/scrubbit_kalender.dart';
import '../application/aufgabe_verschieben_controller.dart';
import '../../../core/widgets/app_flaeche.dart';

/// Öffnet die Tagesauswahl zum Verschieben; true, wenn verschoben wurde.
/// Im Kinder-Modus öffnet sich nichts.
Future<bool> showVerschieben(
  BuildContext context,
  Aufgabe aufgabe,
  Termin termin,
) async {
  if (ProviderScope.containerOf(context).read(modusProvider) == Modus.kind) {
    return false;
  }
  return await zeigeFlaeche<bool>(
        context,
        AufgabeVerschieben(aufgabe: aufgabe, termin: termin),
      ) ??
      false;
}

class AufgabeVerschieben extends ConsumerWidget {
  const AufgabeVerschieben({
    super.key,
    required this.aufgabe,
    required this.termin,
  });

  final Aufgabe aufgabe;
  final Termin termin;

  Future<void> _verschiebe(
    BuildContext context,
    WidgetRef ref,
    DateTime auf,
  ) async {
    final controller = ref.read(aufgabeVerschiebenControllerProvider.notifier);
    final ok = await controller.verschieben(
      aufgabe: aufgabe,
      von: termin.von!,
      auf: auf,
      neuigkeit: neuigkeitVerschoben(
        l10n: context.l10n,
        datum: DateFormat.MMMEd(
          Localizations.localeOf(context).toString(),
        ).format(auf),
        von: ref.read(ichNameProvider),
        empfaenger: aufgabe.nutzer.isEmpty ? null : aufgabe.nutzer,
      ),
    );
    if (!context.mounted) return;
    if (ok) {
      Navigator.pop(context, true);
      return;
    }
    final fehler = ref.read(aufgabeVerschiebenControllerProvider).error ?? '';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mapException(fehler).message)));
  }

  Future<void> _waehleDatum(
    BuildContext context,
    WidgetRef ref,
    DateTime heute,
    DateTime ersterTag,
  ) async {
    final auswahl = await waehleDatum(
      context,
      einzeltag: true,
      heute: heute,
      ersterTag: ersterTag,
    );
    if (auswahl == null || !context.mounted) return;
    await _verschiebe(context, ref, auswahl.tage.single);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final heute = DateUtils.dateOnly(ref.watch(uhrProvider)());
    // Ein vergangener Ursprungstag lässt „heute“ zu, sonst beginnt es morgen.
    final ersterTag = termin.von!.isBefore(heute)
        ? heute
        : DateUtils.addDaysToDate(heute, 1);
    final laeuft = ref.watch(aufgabeVerschiebenControllerProvider).isLoading;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${aufgabe.emoji} ${aufgabe.titel}',
                  style: textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: l10n.commonClose,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
          Row(
            spacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < 7; i++)
                _tag(
                  context,
                  ref,
                  DateUtils.addDaysToDate(ersterTag, i),
                  locale,
                  erster: i == 0,
                  aktiv: !laeuft,
                ),
              Expanded(
                child: IconButton.filledTonal(
                  tooltip: l10n.verschiebenAnderesDatum,
                  icon: const Icon(Icons.calendar_month),
                  onPressed: laeuft
                      ? null
                      : () => _waehleDatum(context, ref, heute, ersterTag),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(
    BuildContext context,
    WidgetRef ref,
    DateTime tag,
    String locale, {
    required bool erster,
    required bool aktiv,
  }) {
    final inhalt = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(DateFormat.E(locale).format(tag).toUpperCase()),
        Text('${tag.day}'),
      ],
    );
    final onPressed = aktiv ? () => _verschiebe(context, ref, tag) : null;
    // Ohne Innenabstand, sonst bricht die Beschriftung am Handy (390) um.
    final stil = FilledButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
    );
    return Expanded(
      child: erster
          ? FilledButton(style: stil, onPressed: onPressed, child: inhalt)
          : FilledButton.tonal(
              style: stil,
              onPressed: onPressed,
              child: inhalt,
            ),
    );
  }
}
