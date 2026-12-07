#!/bin/sh
# Läuft vor jedem Edit/Write von Claude Code (siehe .claude/settings.json).
# Liegt die Sperrdatei .claude/.tests-locked, sind test/ und integration_test/
# schreibgeschützt. Die Skills new-feature und fix-bug setzen die Sperre,
# solange der implementer-Agent baut. Exit 2 blockiert den Schreibzugriff.

[ -f .claude/.tests-locked ] || exit 0

input=$(cat)
file=$(printf '%s' "$input" | sed -n 's/.*"file_path":"\([^"]*\)".*/\1/p' | head -n 1)
file=$(printf '%s' "$file" | tr '\\' '/')

case "$file" in
  test/*|*/test/*|integration_test/*|*/integration_test/*)
    echo "Blockiert: Tests sind gesperrt, solange gebaut wird ($file)." >&2
    echo "Code unter lib/ anpassen, bis der Test grün ist. Ist der Test falsch, melden statt ändern." >&2
    exit 2
    ;;
esac
exit 0
