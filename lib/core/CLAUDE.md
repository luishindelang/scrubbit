# lib/core

Alles, was mehr als ein Feature braucht. Kein Feature-Wissen hier drin. Wenn etwas nur ein Feature nutzt, gehört es in dessen Ordner.

- `config/env.dart` – `--dart-define`-Werte. Neue Env-Variable: hier ein `String.fromEnvironment`, nirgends sonst.
- `l10n/l10n.dart` – `context.l10n`. Nicht anfassen.
- `network/` – `supabaseProvider`, `hasSupabaseProvider` (statt `Env.hasSupabase` in Widgets, damit Tests ihn überschreiben), `AppException`, `mapException`, `guard()`. Neue Fehlerart: Subklasse von `AppException` plus Zweig in `mapException` plus Test.
- `storage/preferences_provider.dart` – `SharedPreferencesWithCache`. Persistenz läuft immer hierüber.
- `theme/` – `AppTheme` (`fromSpec` baut das Theme aus einem `ThemeSpec`: Seed, exakte DS-Rollen je Helligkeit (`lightRoles`/`darkRoles`, `SchemeRole`), Editor-Farben gehen vor, Kontrast, Regler 0..1, Schatten), `AppColors` (`context.appColors`, trägt die `extra-*`-Farben des DS), `hex_color.dart`, `AppSpacing`, `AppRadius`. Sieht ein Widget falsch aus, wird HIER das Component-Theme geändert, nicht der Screen.
  Falle: Buttons haben laut Theme volle Breite (`minimumSize`). In einer `Row` in `Expanded` oder `SizedBox(width:)` wickeln, sonst "infinite width".
- `widgets/content_width.dart` – `ContentWidth` begrenzt den Body auf `AppSpacing.contentMaxWidth` (Formulare: `formMaxWidth`). Jeder Screen wickelt seinen Body darin ein, sonst läuft der Inhalt auf Desktop und Web über die volle Breite.

Eigene Widgets (`core/widgets/`) nur, wenn Material nichts dafür hat und mindestens zwei Features es brauchen. Keine Wrapper um Standard-Widgets.
