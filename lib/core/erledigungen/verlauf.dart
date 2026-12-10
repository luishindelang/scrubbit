import 'package:flutter/material.dart' show DateTimeRange, DateUtils;

import 'erledigung.dart';

enum VerlaufArt { erledigung, abzug }

/// Eine Zeile im Verlauf: Erledigung (`completions`) oder Punkteabzug (`penalties`).
class VerlaufEintrag {
  const VerlaufEintrag({
    required this.art,
    required this.personen,
    required this.punkte,
    required this.zeit,
    this.id,
    this.regulaer,
    this.aufgabeId,
    this.titel,
    this.emoji,
    this.kategorieId,
    this.wichtig = false,
    this.geloescht = false,
    this.geplant,
    this.notiz,
  });

  factory VerlaufEintrag.vonErledigung(Map<String, dynamic> json) =>
      VerlaufEintrag._(
        VerlaufArt.erledigung,
        json,
        personen: (json['wer'] as List).cast<String>(),
        zeit: json['erledigt_am'] as String,
      );

  factory VerlaufEintrag.vonAbzug(Map<String, dynamic> json) =>
      VerlaufEintrag._(
        VerlaufArt.abzug,
        json,
        personen: [json['user_id'] as String],
        zeit: json['am'] as String,
      );

  factory VerlaufEintrag._(
    VerlaufArt art,
    Map<String, dynamic> json, {
    required List<String> personen,
    required String zeit,
  }) {
    // Hart gelöschte Aufgabe: tasks fehlt.
    final tasks = json['tasks'] as Map<String, dynamic>?;
    return VerlaufEintrag(
      art: art,
      personen: personen,
      punkte: json['punkte'] as int,
      zeit: DateTime.parse(zeit),
      id: json['id'] as String?,
      regulaer: tasks?['punkte'] as int?,
      aufgabeId: json['aufgabe_id'] as String?,
      titel: tasks?['titel'] as String?,
      emoji: tasks?['emoji'] as String?,
      kategorieId: tasks?['kategorie_id'] as String?,
      wichtig: tasks?['wichtig'] as bool? ?? false,
      geloescht: tasks?['geloescht'] as bool? ?? false,
      geplant: switch (json['geplant']) {
        final String text => geplantAusText(text),
        _ => null,
      },
      notiz: json['notiz'] as String?,
    );
  }

  final VerlaufArt art;
  final List<String> personen;
  final int punkte;
  final DateTime zeit;
  final String? id;

  /// Punkte der Aufgabe ohne Abzug oder Änderung.
  final int? regulaer;
  final String? aufgabeId;
  final String? titel;
  final String? emoji;
  final String? kategorieId;
  final bool wichtig;
  final bool geloescht;

  /// Nur bei Erledigungen; Ende ist ein fertiger Kalendertag.
  final DateTimeRange? geplant;
  final String? notiz;

  bool get zuSpaet =>
      art == VerlaufArt.erledigung &&
      geplant != null &&
      DateUtils.dateOnly(zeit.toLocal()).isAfter(geplant!.end);

  bool get aufgabeGeloescht => aufgabeId == null || geloescht;
}

List<VerlaufEintrag> verlaufFiltern(
  List<VerlaufEintrag> eintraege, {
  String? person,
  String suche = '',
  String? kategorieId,
  bool neueste = true,
}) {
  final gesucht = suche.toLowerCase();
  final treffer = [
    for (final e in eintraege)
      if ((person == null || e.personen.contains(person)) &&
          (kategorieId == null || e.kategorieId == kategorieId) &&
          (gesucht.isEmpty ||
              (e.titel?.toLowerCase().contains(gesucht) ?? false)))
        e,
  ];
  treffer.sort(
    (a, b) => neueste ? b.zeit.compareTo(a.zeit) : a.zeit.compareTo(b.zeit),
  );
  return treffer;
}
