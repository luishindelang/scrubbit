import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/aufgaben/kalender_tage.dart';
import '../../../core/aufgaben/verschiebungen_provider.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/erledigungen/erledigungen_provider.dart';

enum KalenderAnsicht { monat, jahr }

class KalenderZustand {
  const KalenderZustand({
    required this.ansicht,
    required this.monat,
    required this.tag,
    this.nutzerId,
    this.taeglich = true,
    this.aufgabeId,
  });

  final KalenderAnsicht ansicht;

  /// Erster Tag des gezeigten Monats.
  final DateTime monat;
  final DateTime tag;

  /// Null = Alle.
  final String? nutzerId;
  final bool taeglich;

  /// Gesetzt = Kalender zeigt nur diese Aufgabe.
  final String? aufgabeId;

  KalenderZustand kopie({
    KalenderAnsicht? ansicht,
    DateTime? monat,
    DateTime? tag,
    bool? taeglich,
  }) => KalenderZustand(
    ansicht: ansicht ?? this.ansicht,
    monat: monat ?? this.monat,
    tag: tag ?? this.tag,
    nutzerId: nutzerId,
    taeglich: taeglich ?? this.taeglich,
    aufgabeId: aufgabeId,
  );
}

/// Ansicht, Monat, gewählter Tag und Filter des Kalenders; wird nicht gespeichert.
final kalenderProvider =
    NotifierProvider.autoDispose<KalenderNotifier, KalenderZustand>(
      KalenderNotifier.new,
    );

class KalenderNotifier extends Notifier<KalenderZustand> {
  DateTime get _heute => DateUtils.dateOnly(ref.read(uhrProvider)());

  @override
  KalenderZustand build() {
    final heute = _heute;
    return KalenderZustand(
      ansicht: KalenderAnsicht.monat,
      monat: DateTime(heute.year, heute.month),
      tag: heute,
    );
  }

  void blaettern(int schritte) {
    final m = state.monat;
    final neu = state.ansicht == KalenderAnsicht.jahr
        ? DateTime(m.year + schritte, m.month)
        : DateTime(m.year, m.month + schritte);
    final heute = _heute;
    // Der gewählte Tag muss im gezeigten Monat liegen, sonst findet die Liste ihn nicht.
    state = state.kopie(
      monat: neu,
      tag: heute.year == neu.year && heute.month == neu.month ? heute : neu,
    );
  }

  void ansichtWaehlen(KalenderAnsicht ansicht) =>
      state = state.kopie(ansicht: ansicht);

  void tagWaehlen(DateTime tag) => state = state.kopie(tag: tag);

  void heute() {
    final heute = _heute;
    state = state.kopie(monat: DateTime(heute.year, heute.month), tag: heute);
  }

  void monatOeffnen(DateTime monat) {
    final erster = DateTime(monat.year, monat.month);
    state = state.kopie(
      ansicht: KalenderAnsicht.monat,
      monat: erster,
      tag: erster,
    );
  }

  // Von Hand statt kopie(): kopie() kann nutzerId nicht auf null (= Alle) setzen.
  void nutzerWaehlen(String? nutzerId) => state = KalenderZustand(
    ansicht: state.ansicht,
    monat: state.monat,
    tag: state.tag,
    nutzerId: nutzerId,
    taeglich: state.taeglich,
    aufgabeId: state.aufgabeId,
  );

  // Von Hand statt kopie(): null muss setzbar sein.
  void aufgabeWaehlen(String? aufgabeId) => state = KalenderZustand(
    ansicht: state.ansicht,
    monat: state.monat,
    tag: state.tag,
    nutzerId: state.nutzerId,
    taeglich: state.taeglich,
    aufgabeId: aufgabeId,
  );

  void taeglichUmschalten() => state = state.kopie(taeglich: !state.taeglich);
}

/// Die Aufgabe des Filters; null ohne Filter oder wenn es sie nicht (mehr) gibt.
final kalenderAufgabeProvider = Provider.autoDispose<Aufgabe?>((ref) {
  final id = ref.watch(kalenderProvider.select((z) => z.aufgabeId));
  final aufgaben = ref.watch(aufgabenProvider).value ?? const [];
  return aufgaben.where((a) => a.id == id).firstOrNull;
});

/// Aufgaben, die der Nutzer-Filter und „Tägliche“ stehen lassen; ohne Nutzer bleiben sichtbar.
List<Aufgabe> kalenderAufgaben(KalenderZustand z, List<Aufgabe> aufgaben) => [
  for (final a in aufgaben)
    if ((z.nutzerId == null ||
            a.nutzer.isEmpty ||
            a.nutzer.contains(z.nutzerId)) &&
        (z.taeglich || !istTaeglich(a)))
      a,
];

/// Aufgaben je Tag des Monatsrasters (Montag bis Sonntag), gefiltert.
final kalenderTageProvider =
    Provider.autoDispose<Map<DateTime, List<TagesEintrag>>>((ref) {
      final z = ref.watch(kalenderProvider);
      final heute = ref.watch(uhrProvider)();
      final aufgaben = ref.watch(aufgabenProvider).value ?? const [];
      final verschiebungen =
          ref.watch(verschiebungenProvider).value ?? const [];
      final erledigungen = ref.watch(erledigungenProvider).value ?? const [];
      final ersterTag = DateTime(z.monat.year, z.monat.month);
      final letzterTag = DateTime(z.monat.year, z.monat.month + 1, 0);
      final eine = ref.watch(kalenderAufgabeProvider);
      return vorkommenProTag(
        eine != null ? [eine] : kalenderAufgaben(z, aufgaben),
        von: DateUtils.addDaysToDate(ersterTag, 1 - ersterTag.weekday),
        bis: DateUtils.addDaysToDate(letzterTag, 7 - letzterTag.weekday),
        heute: heute,
        verschiebungen: verschiebungen,
        erledigungen: erledigungen,
        mitErledigten: eine != null,
      );
    });
