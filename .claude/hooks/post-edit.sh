#!/bin/sh
# Läuft nach jedem Edit/Write von Claude Code (siehe .claude/settings.json).
# .dart  -> dart format auf die Datei
# .arb   -> flutter gen-l10n
# Alles andere: nichts tun. Fehler brechen die Arbeit nie ab (exit 0).

input=$(cat)
file=$(printf '%s' "$input" | sed -n 's/.*"file_path":"\([^"]*\)".*/\1/p' | head -n 1)
file=$(printf '%s' "$file" | sed 's#\\\\#/#g')

case "$file" in
  *.dart)
    dart format "$file" >/dev/null 2>&1
    ;;
  *.arb)
    flutter gen-l10n >/dev/null 2>&1
    ;;
esac

exit 0
