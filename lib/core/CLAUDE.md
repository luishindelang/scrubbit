# lib/core

Alles, was mehr als ein Feature braucht. Kein Feature-Wissen hier drin. Wenn etwas nur ein Feature nutzt, gehört es in dessen Ordner.

- `aufgaben/` – Modell, Repository und `aufgabenProvider` für `scrubbit.tasks`, `tageFuer`, `terminFuer` (Spalte Heute/Woche/Monat, `vorkommen`, mit `Verschiebung`en aus `scrubbit.postponements` und `Erledigung`en, die Erledigtes ausblenden (`vorkommenProTag` mit `mitErledigten`: markieren); `Termin.von` = Ursprungstag), `verpasstFuer` (Vergangenes, nicht Erledigtes, wiederkehrend max. 7 Tage; einmalig ODER mit mehreren Tagen = ein Eintrag nach dem letzten); hier, weil Start und Kalender sie brauchen. Falle: `kalender_tage.dart` (`vorkommenProTag`) rechnet Spalten und Verschiebungen selbst, nicht über `terminFuer`; Regeländerungen an beiden Stellen nachziehen.
- `erledigungen/` – `Erledigung` und Repository für `scrubbit.completions` und `VerlaufEintrag` (Erledigung oder Abzug aus `penalties`); hier, weil Start und Übersicht sie brauchen.
- `einstellungen/` – Haushalts-Schalter aus `scrubbit.settings` (`einstellungenProvider`); hier, weil Start und der Nutzer-Screen sie brauchen.
- `punkte/` – `punktestandProvider` (View `punktestand`) und `buchungenProvider` (Zeitreihe für die Grafik, Client rechnet; Falle: lädt alle Buchungen ohne Limit), hier, weil Start und Übersicht sie zeigen; `halbe_punkte.dart` ist rein, damit Ansicht und Einstellungen (#33) dieselbe Regel nutzen.
- `gutscheine/` – `Gutschein`, `Einloesung`, Repository für `scrubbit.vouchers`/`redemptions` und `gutscheineProvider`, `einloesungenProvider` (`einloesen` prüft das Guthaben nur in der App; Löschen ist weich über `geloescht`); hier, weil Liste, Formular und Einlösen sie teilen.
- `neuigkeiten/` – `Neuigkeit`, Repository für `scrubbit.news`, `neuigkeitenProvider` (`melden` legt best-effort an: Fehler kippen nie die Aktion davor), `ungeleseneProvider`, `neuigkeitenFuerAenderung`; `gelesen` gilt für den ganzen Haushalt.
- `auth/current_user_provider.dart` – Login-Status (`currentUserProvider`); Anmelden/Abmelden bleibt in `features/auth`. `household/` – Board = Haushalt: alle Features lesen `currentHouseholdProvider`.
- `kategorien/` – Aufgaben-Kategorien samt Dialog (`showKategorien`), hier, weil mehrere Seiten sie brauchen. `push/` – Push über ntfy/UnifiedPush, nur Android (`pushQuelleProvider` ist sonst null); `pushStarten` in `main` (UnifiedPush startet die App auch ohne Oberfläche), `pushProvider` meldet den Endpoint per RPC an, `abmelden` VOR `signOut`. Falle: `unifiedpush_linux` ist in `pubspec.yaml` durch `tool/stubs/` ersetzt (sonst baut `webcrypto` nativ und braucht NASM).
- `modus/` – Eltern-/Kinder-Modus (`modusProvider`; PIN in `features/modus`). `portal/` – Portal-Seiten öffnen (`portalOpenerProvider`, `portalUri`).
- `config/env.dart` – `--dart-define`-Werte. Neue Env-Variable: hier ein `String.fromEnvironment`, nirgends sonst.
- `l10n/l10n.dart` – `context.l10n`. Nicht anfassen.
- `network/` – `supabaseProvider`, `hasSupabaseProvider` (statt `Env.hasSupabase` in Widgets, damit Tests ihn überschreiben), `AppException`, `mapException`, `guard()`. Neue Fehlerart: Subklasse von `AppException` plus Zweig in `mapException` plus Test.
- `storage/preferences_provider.dart` – `SharedPreferencesWithCache`. Persistenz läuft immer hierüber.
- `theme/` – `AppTheme` (`fromSpec` baut das Theme aus einem `ThemeSpec`), `hex_color.dart`, `AppSpacing`, `AppRadius`. Sieht ein Widget falsch aus, wird HIER das Component-Theme geändert, nicht der Screen.
  Falle: Buttons haben laut Theme volle Breite (`minimumSize`). In einer `Row` in `Expanded` oder `SizedBox(width:)` wickeln, sonst "infinite width".
  App-DS 1:1: jede `ColorScheme`-Rolle (`SchemeRole`) und jeder TextTheme-Stil (`TextRole`) lässt sich exakt setzen, Seed ist nur Rückfall, Editor-Farben gehen vor. `extra-*`-Tokens ohne Präfix als Extras, gelesen mit `context.extraColors['name']` (wirft bei Tippfehler); die Template-Platzhalter bleiben Rückfall.
- `widgets/content_width.dart` – `ContentWidth` begrenzt den Body auf `AppSpacing.contentMaxWidth` (Formulare: `formMaxWidth`). Jeder Screen wickelt seinen Body darin ein, sonst läuft der Inhalt auf Desktop und Web über die volle Breite.
- `widgets/app_sheet.dart` – jedes Bottom-Sheet über `showAppSheet`, nicht `showModalBottomSheet`. `app_flaeche.dart`: `zeigeFlaeche` = Sheet (Handy) oder Leiste rechts (Tablet) für Formulare.
- `widgets/segment_schalter.dart` – `SegmentSchalter` für die Pillen-Umschalter des Designs, statt `SegmentedButton`.
- `widgets/scrubbit_kalender.dart` – `ScrubbitKalender` (inline) und `waehleDatum`, für mehrere Tage und Spannen; nur ein einzelner Tag: `showDatePicker`.
- `widgets/bild_knopf.dart` – `BildKnopf` für die Bild-Knöpfe aus `assets/knoepfe/`.
- `widgets/geschafft_overlay.dart` – `zeigeGeschafft(context, personen)`: Feier-Overlay nach dem Abhaken (Frosch oder Konfetti, zufällig; Tipp oder 2,5 s schließt).
- `widgets/aufgaben_karte.dart` – jede Aufgabe in Listen darüber; nimmt einfache Werte, kein Aufgaben-Modell. Dazu `widgets/wichtig_zeichen.dart`.
- `assets/` (Wurzel): Schriften sind variable Fonts, `FontWeight` genügt; neue Schrift braucht ihren OFL-Text in `main.dart`.

Eigene Widgets (`core/widgets/`) nur, wenn Material nichts dafür hat und mindestens zwei Features es brauchen. Keine Wrapper um Standard-Widgets.
