import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/datum/datums_auswahl.dart';

/// Die Eingaben zu „Wiederholen“; behält auch, was gerade nicht passt.
class Wiederholung {
  const Wiederholung({
    this.anzahl = 1,
    this.einheit = RhythmusEinheit.tage,
    this.anWochentagen = false,
    this.wochentage = const {},
    this.wochenVerknuepfung,
    this.kalender = const DatumsAuswahl(),
    this.abAbhaken = false,
    this.beginnt,
    this.endet = Endet.nie,
    this.endetAnzahl = 10,
    this.endetAm,
  });

  /// Die Umkehrung von [wendeAn] für eine gespeicherte wiederkehrende Aufgabe.
  factory Wiederholung.vonAufgabe(Aufgabe a) {
    final einheit = a.rhythmusEinheit ?? RhythmusEinheit.tage;
    final kalender =
        einheit == RhythmusEinheit.monate || einheit == RhythmusEinheit.jahre;
    return Wiederholung(
      anzahl: a.rhythmusAnzahl ?? 1,
      einheit: einheit,
      anWochentagen:
          einheit == RhythmusEinheit.wochen && a.wochentage.isNotEmpty,
      wochentage: a.wochentage.toSet(),
      wochenVerknuepfung: einheit == RhythmusEinheit.wochen
          ? a.verknuepfung
          : null,
      kalender: DatumsAuswahl(
        tage: a.kalendertage.toSet(),
        verknuepfung: kalender ? a.verknuepfung : null,
      ),
      abAbhaken: a.abAbhaken,
      beginnt: a.beginnt,
      endet: a.endet,
      endetAnzahl: a.endetAnzahl ?? 10,
      endetAm: a.endetAm,
    );
  }

  final int anzahl;
  final RhythmusEinheit einheit;
  final bool anWochentagen;
  final Set<int> wochentage;
  final Verknuepfung? wochenVerknuepfung;
  final DatumsAuswahl kalender;
  final bool abAbhaken;

  /// null = sofort.
  final DateTime? beginnt;
  final Endet endet;
  final int endetAnzahl;
  final DateTime? endetAm;

  Wiederholung copyWith({
    int? anzahl,
    RhythmusEinheit? einheit,
    bool? anWochentagen,
    Set<int>? wochentage,
    Verknuepfung? wochenVerknuepfung,
    DatumsAuswahl? kalender,
    bool? abAbhaken,
    DateTime? Function()? beginnt,
    Endet? endet,
    int? endetAnzahl,
    DateTime? endetAm,
  }) => Wiederholung(
    anzahl: anzahl ?? this.anzahl,
    einheit: einheit ?? this.einheit,
    anWochentagen: anWochentagen ?? this.anWochentagen,
    wochentage: wochentage ?? this.wochentage,
    wochenVerknuepfung: wochenVerknuepfung ?? this.wochenVerknuepfung,
    kalender: kalender ?? this.kalender,
    abAbhaken: abAbhaken ?? this.abAbhaken,
    beginnt: beginnt == null ? this.beginnt : beginnt(),
    endet: endet ?? this.endet,
    endetAnzahl: endetAnzahl ?? this.endetAnzahl,
    endetAm: endetAm ?? this.endetAm,
  );

  bool get _nachWochentagen =>
      einheit == RhythmusEinheit.wochen && anWochentagen;

  bool get _nachKalender =>
      einheit == RhythmusEinheit.monate || einheit == RhythmusEinheit.jahre;

  // Es zählt nur der Tag im Monat (Jahre: Tag und Monat), sonst stünde
  // derselbe Termin doppelt in der Zeile.
  List<DateTime> get _termine => {
    for (final t in kalender.tage.toList()..sort())
      (einheit == RhythmusEinheit.jahre ? t.month : 0, t.day): t,
  }.values.toList();

  int get _eintraege => _nachWochentagen
      ? wochentage.length
      : _nachKalender
      ? _termine.length
      : 0;

  Verknuepfung? get _verknuepfung => _eintraege < 2
      ? null
      : _nachWochentagen
      ? wochenVerknuepfung
      : kalender.verknuepfung;

  bool get endeVorBeginn =>
      endet == Endet.datum &&
      beginnt != null &&
      endetAm != null &&
      endetAm!.isBefore(beginnt!);

  bool get vollstaendig =>
      anzahl >= 1 &&
      !(_nachWochentagen && wochentage.isEmpty) &&
      (_eintraege < 2 || _verknuepfung != null) &&
      (endet != Endet.datum || endetAm != null) &&
      !endeVorBeginn;

  Aufgabe wendeAn(Aufgabe basis) => Aufgabe(
    id: basis.id,
    householdId: basis.householdId,
    emoji: basis.emoji,
    titel: basis.titel,
    art: Art.wiederkehrend,
    wichtig: basis.wichtig,
    kategorieId: basis.kategorieId,
    punkte: basis.punkte,
    nutzer: basis.nutzer,
    werModus: basis.werModus,
    notiz: basis.notiz,
    uhrzeitVon: basis.uhrzeitVon,
    uhrzeitBis: basis.uhrzeitBis,
    rhythmusAnzahl: anzahl,
    rhythmusEinheit: einheit,
    wochentage: _nachWochentagen ? (wochentage.toList()..sort()) : const [],
    kalendertage: _nachKalender ? _termine : const [],
    // Gilt hier für mehrere Wochentage bzw. Kalendertage statt für `tage`.
    verknuepfung: _verknuepfung,
    abAbhaken: abAbhaken,
    beginnt: beginnt,
    endet: endet,
    endetAnzahl: endet == Endet.anzahl ? endetAnzahl : null,
    endetAm: endet == Endet.datum ? endetAm : null,
  );
}
