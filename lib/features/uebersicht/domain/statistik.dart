import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/erledigungen/erledigung.dart';
import '../../../core/punkte/halbe_punkte.dart';
import '../../../core/punkte/punkte_verlauf.dart';

enum StatistikArt { verpasst, verschoben, wichtigVerpasst, zuSpaet }

/// Ein gezähltes Ereignis: welche Aufgabe, an welchem Tag.
class StatistikEreignis {
  const StatistikEreignis(this.aufgabeId, this.tag);

  final String aufgabeId;
  final DateTime tag;
}

class PersonStatistik {
  const PersonStatistik({required this.ereignisse, required this.strafpunkte});

  final Map<StatistikArt, List<StatistikEreignis>> ereignisse;

  /// Positive Summe der Abzüge.
  final int strafpunkte;

  int anzahl(StatistikArt art) => ereignisse[art]?.length ?? 0;
}

/// Rohe Zeilen aus `completions`, `missed`, `penalties`, `postponements`.
class StatistikRohdaten {
  const StatistikRohdaten({
    required this.erledigungen,
    required this.missed,
    required this.strafen,
    required this.verschiebungen,
  });

  final List<Map<String, dynamic>> erledigungen;
  final List<Map<String, dynamic>> missed;
  final List<Map<String, dynamic>> strafen;
  final List<Map<String, dynamic>> verschiebungen;
}

Map<String, PersonStatistik> statistikBerechnen({
  required StatistikRohdaten daten,
  required List<Aufgabe> aufgaben,
  required List<String> mitglieder,
  required PunkteZeitraum zeitraum,
  required DateTime jetzt,
}) {
  final von = switch (zeitraum) {
    PunkteZeitraum.woche => jetzt.subtract(const Duration(days: 7)),
    PunkteZeitraum.monat => jetzt.subtract(const Duration(days: 30)),
    PunkteZeitraum.gesamt => null,
  };
  bool imZeitraum(DateTime t) => von == null || !t.isBefore(von);
  DateTime zeit(Object? s) => DateTime.parse(s! as String).toLocal();

  final ereignisse = {
    for (final u in mitglieder)
      u: {for (final a in StatistikArt.values) a: <StatistikEreignis>[]},
  };
  final strafpunkte = {for (final u in mitglieder) u: 0};
  void zaehle(String u, StatistikArt art, String aufgabeId, DateTime tag) =>
      ereignisse[u]?[art]!.add(StatistikEreignis(aufgabeId, tag));

  final nutzerJe = {
    for (final a in aufgaben) a.id: a.nutzer.isEmpty ? mitglieder : a.nutzer,
  };

  for (final m in daten.missed) {
    final id = m['aufgabe_id'] as String?;
    final eingetragene = nutzerJe[id];
    if (id == null || eingetragene == null) continue;
    final faellig = zeit(m['faellig']);
    if (!imZeitraum(faellig)) continue;
    final strafen = [
      for (final s in daten.strafen)
        if (s['missed_id'] == m['id']) s['user_id'] as String,
    ];
    // shortcut: Eingetragene können sich nachträglich ändern; speichert der Job später missed.user_ids, hier darauf umstellen
    final personen = switch (m['art']) {
      'teilweise' when strafen.isNotEmpty => strafen,
      'teilweise' => () {
        final tag = zeit(m['tag']);
        final erledigt = {
          for (final e in daten.erledigungen)
            if (e['aufgabe_id'] == id && e['geplant'] != null)
              if (geplantAusText(e['geplant'] as String).start case final start
                  when !start.isBefore(tag) && !start.isAfter(faellig))
                ...(e['wer'] as List).cast<String>(),
        };
        return eingetragene.where((u) => !erledigt.contains(u));
      }(),
      _ => eingetragene,
    };
    for (final u in personen) {
      zaehle(u, StatistikArt.verpasst, id, faellig);
      if (m['wichtig'] == true) {
        zaehle(u, StatistikArt.wichtigVerpasst, id, faellig);
      }
    }
  }

  for (final v in daten.verschiebungen) {
    final id = v['aufgabe_id'] as String?;
    final eingetragene = nutzerJe[id];
    final t = zeit(v['created_at']);
    if (id == null || eingetragene == null || !imZeitraum(t)) continue;
    for (final u in eingetragene) {
      zaehle(u, StatistikArt.verschoben, id, t);
    }
  }

  for (final e in daten.erledigungen) {
    final text = e['geplant'] as String?;
    final t = zeit(e['erledigt_am']);
    if (text == null || !imZeitraum(t)) continue;
    if (!spaetErledigt(geplant: geplantAusText(text), erledigtAm: t)) continue;
    for (final u in (e['wer'] as List).cast<String>()) {
      zaehle(u, StatistikArt.zuSpaet, e['aufgabe_id'] as String, t);
    }
  }

  for (final s in daten.strafen) {
    final u = s['user_id'] as String;
    if (imZeitraum(zeit(s['am'])) && strafpunkte.containsKey(u)) {
      strafpunkte[u] = strafpunkte[u]! + (s['punkte'] as int).abs();
    }
  }

  return {
    for (final u in mitglieder)
      u: PersonStatistik(
        ereignisse: ereignisse[u]!,
        strafpunkte: strafpunkte[u]!,
      ),
  };
}
